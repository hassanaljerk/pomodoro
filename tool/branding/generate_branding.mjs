#!/usr/bin/env node
/**
 * Generates the Android branding resources from the official master logo.
 *
 * The master is `branding/original/qimmah_logo_1080.png` (1080×1080, PNG). It is
 * read-only: this script never writes to it. Every generated file is a scaled
 * copy, so the approved artwork, colours, flag, trail and Arabic wordmark are
 * never redrawn or altered.
 *
 * No image library is available in Termux, so the PNG decoder/encoder below is
 * built on Node's zlib. It supports the format the master uses (8-bit, non-
 * interlaced, RGB or RGBA) and fails loudly on anything else.
 *
 * Usage:
 *   node tool/branding/generate_branding.mjs
 *
 * Outputs:
 *   branding/generated/launcher/mipmap-<density>/ic_launcher.png
 *   branding/generated/adaptive/ic_launcher_foreground.png
 *   branding/generated/splash/qimmah_splash.png
 *   branding/generated/playstore/icon_512.png
 *   branding/android/res/**            (copied into android/app/src/main/res)
 */
import fs from 'node:fs';
import path from 'node:path';
import zlib from 'node:zlib';

const root = path.resolve(import.meta.dirname, '..', '..');
const masterPath = path.join(root, 'branding', 'original', 'qimmah_logo_1080.png');
const generated = path.join(root, 'branding', 'generated');
const resRoot = path.join(root, 'branding', 'android', 'res');

// ---------------------------------------------------------------------------
// PNG decode (8-bit, non-interlaced, RGB or RGBA)
// ---------------------------------------------------------------------------
const SIGNATURE = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);

function readPng(file) {
  const buffer = fs.readFileSync(file);
  if (!buffer.subarray(0, 8).equals(SIGNATURE)) {
    throw new Error(`${file} is not a PNG`);
  }

  let offset = 8;
  let width = 0;
  let height = 0;
  let bitDepth = 0;
  let colorType = 0;
  let interlace = 0;
  const idat = [];

  while (offset < buffer.length) {
    const length = buffer.readUInt32BE(offset);
    const type = buffer.toString('ascii', offset + 4, offset + 8);
    const data = buffer.subarray(offset + 8, offset + 8 + length);
    offset += 12 + length;

    if (type === 'IHDR') {
      width = data.readUInt32BE(0);
      height = data.readUInt32BE(4);
      bitDepth = data[8];
      colorType = data[9];
      interlace = data[12];
    } else if (type === 'IDAT') {
      idat.push(data);
    } else if (type === 'IEND') {
      break;
    }
  }

  if (bitDepth !== 8 || interlace !== 0 || (colorType !== 2 && colorType !== 6)) {
    throw new Error(
      `unsupported PNG: bitDepth=${bitDepth} colorType=${colorType} interlace=${interlace}`,
    );
  }

  const bpp = colorType === 6 ? 4 : 3;
  const raw = zlib.inflateSync(Buffer.concat(idat));
  const stride = width * bpp;
  const pixels = Buffer.alloc(width * height * bpp);

  let src = 0;
  let prev = Buffer.alloc(stride);
  for (let y = 0; y < height; y++) {
    const filter = raw[src++];
    const line = Buffer.from(raw.subarray(src, src + stride));
    src += stride;

    for (let x = 0; x < stride; x++) {
      const a = x >= bpp ? line[x - bpp] : 0;
      const b = prev[x];
      const c = x >= bpp ? prev[x - bpp] : 0;
      let value = line[x];

      switch (filter) {
        case 0:
          break;
        case 1:
          value = (value + a) & 0xff;
          break;
        case 2:
          value = (value + b) & 0xff;
          break;
        case 3:
          value = (value + ((a + b) >> 1)) & 0xff;
          break;
        case 4:
          value = (value + paeth(a, b, c)) & 0xff;
          break;
        default:
          throw new Error(`unknown PNG filter ${filter}`);
      }
      line[x] = value;
    }

    line.copy(pixels, y * stride);
    prev = line;
  }

  // Normalise to RGBA.
  const rgba = Buffer.alloc(width * height * 4);
  for (let i = 0, j = 0; i < pixels.length; i += bpp, j += 4) {
    rgba[j] = pixels[i];
    rgba[j + 1] = pixels[i + 1];
    rgba[j + 2] = pixels[i + 2];
    rgba[j + 3] = bpp === 4 ? pixels[i + 3] : 255;
  }

  return { width, height, rgba };
}

function paeth(a, b, c) {
  const p = a + b - c;
  const pa = Math.abs(p - a);
  const pb = Math.abs(p - b);
  const pc = Math.abs(p - c);
  if (pa <= pb && pa <= pc) return a;
  if (pb <= pc) return b;
  return c;
}

// ---------------------------------------------------------------------------
// PNG encode (RGBA, filter 0)
// ---------------------------------------------------------------------------
const CRC_TABLE = (() => {
  const table = new Uint32Array(256);
  for (let n = 0; n < 256; n++) {
    let c = n;
    for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
    table[n] = c >>> 0;
  }
  return table;
})();

function crc32(buffer) {
  let c = 0xffffffff;
  for (const byte of buffer) c = CRC_TABLE[(c ^ byte) & 0xff] ^ (c >>> 8);
  return (c ^ 0xffffffff) >>> 0;
}

function chunk(type, data) {
  const out = Buffer.alloc(12 + data.length);
  out.writeUInt32BE(data.length, 0);
  out.write(type, 4, 'ascii');
  data.copy(out, 8);
  out.writeUInt32BE(crc32(Buffer.concat([Buffer.from(type, 'ascii'), data])), 8 + data.length);
  return out;
}

function writePng(file, width, height, rgba) {
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(width, 0);
  ihdr.writeUInt32BE(height, 4);
  ihdr[8] = 8; // bit depth
  ihdr[9] = 6; // RGBA
  ihdr[10] = 0;
  ihdr[11] = 0;
  ihdr[12] = 0;

  const stride = width * 4;
  const raw = Buffer.alloc((stride + 1) * height);
  for (let y = 0; y < height; y++) {
    raw[y * (stride + 1)] = 0; // filter none
    rgba.copy(raw, y * (stride + 1) + 1, y * stride, (y + 1) * stride);
  }

  const png = Buffer.concat([
    SIGNATURE,
    chunk('IHDR', ihdr),
    chunk('IDAT', zlib.deflateSync(raw, { level: 9 })),
    chunk('IEND', Buffer.alloc(0)),
  ]);

  fs.mkdirSync(path.dirname(file), { recursive: true });
  fs.writeFileSync(file, png);
}

// ---------------------------------------------------------------------------
// Resampling and composition
// ---------------------------------------------------------------------------
function resize(source, dw, dh) {
  const { width: sw, height: sh, rgba: src } = source;
  const out = Buffer.alloc(dw * dh * 4);

  for (let y = 0; y < dh; y++) {
    const sy = ((y + 0.5) * sh) / dh - 0.5;
    const y0 = Math.max(0, Math.floor(sy));
    const y1 = Math.min(sh - 1, y0 + 1);
    const fy = Math.max(0, Math.min(1, sy - y0));

    for (let x = 0; x < dw; x++) {
      const sx = ((x + 0.5) * sw) / dw - 0.5;
      const x0 = Math.max(0, Math.floor(sx));
      const x1 = Math.min(sw - 1, x0 + 1);
      const fx = Math.max(0, Math.min(1, sx - x0));

      const i00 = (y0 * sw + x0) * 4;
      const i10 = (y0 * sw + x1) * 4;
      const i01 = (y1 * sw + x0) * 4;
      const i11 = (y1 * sw + x1) * 4;

      const o = (y * dw + x) * 4;
      for (let c = 0; c < 4; c++) {
        const top = src[i00 + c] * (1 - fx) + src[i10 + c] * fx;
        const bottom = src[i01 + c] * (1 - fx) + src[i11 + c] * fx;
        out[o + c] = Math.round(top * (1 - fy) + bottom * fy);
      }
    }
  }
  return out;
}

/** Places the logo, at `contentRatio` of the canvas, on an opaque white square. */
function compose(source, size, contentRatio, background = [255, 255, 255, 255]) {
  const content = Math.max(1, Math.round(size * contentRatio));
  const scaled = resize(source, content, content);
  const canvas = Buffer.alloc(size * size * 4);
  for (let i = 0; i < size * size; i++) {
    canvas[i * 4] = background[0];
    canvas[i * 4 + 1] = background[1];
    canvas[i * 4 + 2] = background[2];
    canvas[i * 4 + 3] = background[3];
  }

  const offset = Math.floor((size - content) / 2);
  for (let y = 0; y < content; y++) {
    scaled.copy(
      canvas,
      ((offset + y) * size + offset) * 4,
      y * content * 4,
      (y + 1) * content * 4,
    );
  }
  return canvas;
}

// ---------------------------------------------------------------------------
// Android resource files
// ---------------------------------------------------------------------------
const ADAPTIVE_ICON = `<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
`;

const LAUNCH_BACKGROUND = `<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="@android:color/white" />
    <item>
        <bitmap
            android:gravity="center"
            android:src="@drawable/qimmah_splash" />
    </item>
</layer-list>
`;

const COLORS = `<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#FFFFFF</color>
</resources>
`;

const STRINGS_EN = `<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">QIMMAH</string>
</resources>
`;

const STRINGS_AR = `<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">قمة</string>
</resources>
`;

const SPLASH_V31 = `<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="LaunchTheme" parent="@android:style/Theme.Light.NoTitleBar">
        <item name="android:windowSplashScreenBackground">@android:color/white</item>
        <item name="android:windowSplashScreenAnimatedIcon">@drawable/qimmah_splash</item>
        <item name="android:windowSplashScreenIconBackgroundColor">@android:color/white</item>
        <item name="android:windowBackground">@drawable/launch_background</item>
        <item name="android:windowLightStatusBar">true</item>
        <item name="android:statusBarColor">@android:color/white</item>
    </style>
</resources>
`;

function writeText(file, text) {
  fs.mkdirSync(path.dirname(file), { recursive: true });
  fs.writeFileSync(file, text);
}

// ---------------------------------------------------------------------------
// Main
// ---------------------------------------------------------------------------
if (!fs.existsSync(masterPath)) {
  console.error(
    `error: the official master logo is missing.\n` +
      `Expected: ${path.relative(root, masterPath)}\n` +
      `Place the approved 1080×1080 PNG there; do not generate a replacement.`,
  );
  process.exit(1);
}

const master = readPng(masterPath);
if (master.width !== 1080 || master.height !== 1080) {
  console.error(
    `error: master is ${master.width}×${master.height}; the approved asset is 1080×1080.`,
  );
  process.exit(1);
}

console.log(`Master: ${master.width}×${master.height} (read-only)`);

const densities = [
  ['mdpi', 48],
  ['hdpi', 72],
  ['xhdpi', 96],
  ['xxhdpi', 144],
  ['xxxhdpi', 192],
];

for (const [density, size] of densities) {
  const pixels = compose(master, size, 0.86);
  writePng(path.join(generated, 'launcher', `mipmap-${density}`, 'ic_launcher.png'), size, size, pixels);
  writePng(path.join(resRoot, `mipmap-${density}`, 'ic_launcher.png'), size, size, pixels);
  writePng(path.join(resRoot, `mipmap-${density}`, 'ic_launcher_round.png'), size, size, pixels);
  console.log(`launcher ${density}: ${size}×${size}`);
}

// Adaptive foreground: 432×432 with the artwork inside the 66% safe zone.
const foreground = compose(master, 432, 0.60);
writePng(path.join(generated, 'adaptive', 'ic_launcher_foreground.png'), 432, 432, foreground);
writePng(path.join(resRoot, 'drawable-nodpi', 'ic_launcher_foreground.png'), 432, 432, foreground);
console.log('adaptive foreground: 432×432 at 60% (safe zone respected)');

// Splash: a calm, centred logo on white.
const splash = compose(master, 512, 0.70);
writePng(path.join(generated, 'splash', 'qimmah_splash.png'), 512, 512, splash);
writePng(path.join(resRoot, 'drawable-nodpi', 'qimmah_splash.png'), 512, 512, splash);
console.log('splash: 512×512 at 70%');

const play = compose(master, 512, 0.88);
writePng(path.join(generated, 'playstore', 'icon_512.png'), 512, 512, play);
console.log('play store: 512×512 at 88%');

writeText(path.join(resRoot, 'mipmap-anydpi-v26', 'ic_launcher.xml'), ADAPTIVE_ICON);
writeText(path.join(resRoot, 'mipmap-anydpi-v26', 'ic_launcher_round.xml'), ADAPTIVE_ICON);
writeText(path.join(resRoot, 'drawable', 'launch_background.xml'), LAUNCH_BACKGROUND);
writeText(path.join(resRoot, 'values', 'colors.xml'), COLORS);
writeText(path.join(resRoot, 'values', 'strings.xml'), STRINGS_EN);
writeText(path.join(resRoot, 'values-ar', 'strings.xml'), STRINGS_AR);
writeText(path.join(resRoot, 'values-v31', 'styles.xml'), SPLASH_V31);

console.log('Android resource tree written to branding/android/res');
