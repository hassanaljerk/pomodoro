#!/usr/bin/env node
/**
 * Prepares the Flutter-generated android/ folder for a professional release.
 *
 * Why this exists: `android/` is not committed (it contains a binary Gradle
 * wrapper and is regenerated from the Flutter template on every CI run), so the
 * app label, permissions, signing config and shrinking rules are applied here
 * instead of living in a checked-in build.gradle.
 *
 * Usage:
 *   node tool/configure_android.mjs [projectRoot]
 *
 * Signing is driven by environment variables (CI secrets):
 *   ANDROID_KEYSTORE_BASE64     base64 of the .jks file
 *   ANDROID_KEYSTORE_PASSWORD   store password
 *   ANDROID_KEY_ALIAS           key alias
 *   ANDROID_KEY_PASSWORD        key password (defaults to the store password)
 *
 * When the keystore is absent the release build falls back to the debug key so
 * forks and pull requests still produce an installable APK.
 */
import { cpSync, existsSync, readFileSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import process from 'node:process';

const root = path.resolve(process.argv[2] ?? process.cwd());
const androidDir = path.join(root, 'android');
const appDir = path.join(androidDir, 'app');
const manifestPath = path.join(appDir, 'src', 'main', 'AndroidManifest.xml');
const brandingRes = path.join(root, 'branding', 'android', 'res');

// The launcher label comes from values/strings.xml (QIMMAH / قمة), so the
// device language decides which name is shown.
const LABEL = '@string/app_name';
const PERMISSIONS = ['POST_NOTIFICATIONS', 'VIBRATE', 'RECEIVE_BOOT_COMPLETED'];

/** Fails the build with an actionable message instead of a silent misconfig. */
function fail(message) {
  console.error(`error: ${message}`);
  process.exit(1);
}

function info(message) {
  console.log(`  ${message}`);
}

// ---------------------------------------------------------------------------
// 1. Manifest: launcher label + permissions
// ---------------------------------------------------------------------------
function patchManifest() {
  if (!existsSync(manifestPath)) {
    fail(`${path.relative(root, manifestPath)} not found — run "flutter create --platforms=android" first`);
  }

  let xml = readFileSync(manifestPath, 'utf8');
  const before = xml;

  xml = xml.replace(/android:label="[^"]*"/, `android:label="${LABEL}"`);

  // Round icons are optional in the Flutter template; add the resource so
  // launchers that ask for one get the same approved artwork.
  if (!xml.includes('android:roundIcon=')) {
    xml = xml.replace(
      /android:icon="@mipmap\/ic_launcher"/,
      'android:icon="@mipmap/ic_launcher"\n        android:roundIcon="@mipmap/ic_launcher_round"',
    );
  }

  const missing = PERMISSIONS.filter((name) => !xml.includes(`android.permission.${name}`));
  if (missing.length > 0) {
    // Insert before <application>, reusing its indentation. The tag is unique.
    xml = xml.replace(/([ \t]*)<application/, (match, indent) => {
      const block = missing
        .map((name) => `${indent}<uses-permission android:name="android.permission.${name}"/>`)
        .join('\n');
      return `${block}\n\n${indent}<application`;
    });
  }

  if (xml !== before) {
    writeFileSync(manifestPath, xml);
    info(`manifest: label="${LABEL}", permissions: ${PERMISSIONS.join(', ')}`);
  } else {
    info('manifest: already configured');
  }
}

// ---------------------------------------------------------------------------
// 2. Branding: launcher icons, adaptive icon, splash and the app name
// ---------------------------------------------------------------------------
// The generated android/ folder starts with Flutter's default icon and a blank
// splash. The approved QIMMAH artwork lives in branding/android/res and is
// copied over it. The master file in branding/original is never touched.
function applyBranding() {
  if (!existsSync(brandingRes)) {
    fail('branding/android/res is missing — run "node tool/branding/generate_branding.mjs" first');
  }

  const target = path.join(appDir, 'src', 'main', 'res');
  cpSync(brandingRes, target, { recursive: true, force: true });
  info('branding: launcher icon, adaptive icon, splash and app name applied');
}

// ---------------------------------------------------------------------------
// 3. Signing material from secrets
// ---------------------------------------------------------------------------
function writeSigningMaterial() {
  const base64 = (process.env.ANDROID_KEYSTORE_BASE64 ?? '').trim();

  if (base64 === '') {
    console.log('::warning::ANDROID_KEYSTORE_BASE64 is not set — the release APK will be debug-signed');
    info('signing: skipped (no keystore secret)');
    return;
  }

  const storePassword = process.env.ANDROID_KEYSTORE_PASSWORD ?? '';
  const keyAlias = process.env.ANDROID_KEY_ALIAS ?? '';
  const keyPassword = process.env.ANDROID_KEY_PASSWORD || storePassword;

  if (storePassword === '' || keyAlias === '') {
    fail('ANDROID_KEYSTORE_BASE64 is set but ANDROID_KEYSTORE_PASSWORD / ANDROID_KEY_ALIAS are missing');
  }

  const keystorePath = path.join(appDir, 'upload-keystore.jks');
  const bytes = Buffer.from(base64, 'base64');
  if (bytes.length < 100) {
    fail('ANDROID_KEYSTORE_BASE64 does not decode to a keystore — check the secret');
  }

  writeFileSync(keystorePath, bytes, { mode: 0o600 });
  writeFileSync(
    path.join(androidDir, 'key.properties'),
    [
      '# Generated at build time from CI secrets. Never commit this file.',
      'storeFile=upload-keystore.jks',
      `storePassword=${storePassword}`,
      `keyAlias=${keyAlias}`,
      `keyPassword=${keyPassword}`,
      // keytool on JDK 9+ produces PKCS12 unless told otherwise.
      `storeType=${process.env.ANDROID_KEYSTORE_TYPE || 'PKCS12'}`,
      '',
    ].join('\n'),
  );

  info(`signing: keystore decoded (${bytes.length} bytes) and key.properties written`);
}

// ---------------------------------------------------------------------------
// 3. Maven Central mirror
// ---------------------------------------------------------------------------
// GitHub's shared runners share a small pool of IPs and Maven Central answers
// with HTTP 429 (Too Many Requests) often enough to break releases. Google's
// mirror serves the same artifacts; it is listed first, and the default
// endpoint stays as a fallback.
const MAVEN_MIRROR = 'https://maven-central.storage-download.googleapis.com/maven2/';
const MIRROR_MARKER = 'maven-central.storage-download.googleapis.com';

function addMirrorTo(filePath, label) {
  if (!existsSync(filePath)) {
    info(`repositories: ${label} not found, skipped`);
    return;
  }

  const text = readFileSync(filePath, 'utf8');
  if (text.includes(MIRROR_MARKER)) {
    info(`repositories: ${label} already has the mirror`);
    return;
  }

  const lines = text.split('\n');
  const idx = lines.findIndex((line) => /^\s*mavenCentral\(\)\s*$/.test(line));
  if (idx === -1) {
    info(`repositories: no mavenCentral() anchor in ${label}, skipped`);
    return;
  }

  const indent = (lines[idx].match(/^\s*/) ?? [''])[0];
  lines.splice(
    idx,
    0,
    `${indent}// Maven Central mirror — the default endpoint rate-limits CI IPs.`,
    `${indent}maven("${MAVEN_MIRROR}")`,
  );
  writeFileSync(filePath, lines.join('\n'));
  info(`repositories: mirror added to ${label}`);
}

function patchRepositories() {
  addMirrorTo(path.join(androidDir, 'settings.gradle.kts'), 'settings.gradle.kts');
  addMirrorTo(path.join(androidDir, 'build.gradle.kts'), 'build.gradle.kts');
}

// ---------------------------------------------------------------------------
// 4. Gradle: release signing config + shrinking
// ---------------------------------------------------------------------------
// Imports must precede the plugins block in a .kts script. Fully qualified
// `java.util.Properties` does NOT work here: Gradle's Kotlin DSL binds `java`
// to the Java plugin extension, so the package path fails to resolve.
const IMPORTS = [
  'import java.io.FileInputStream',
  'import java.util.Properties',
  '',
];

const PRELUDE = [
  '// --- release signing: written by tool/configure_android.mjs ---',
  'val keystoreProperties = Properties()',
  'val keystorePropertiesFile = rootProject.file("key.properties")',
  'if (keystorePropertiesFile.exists()) {',
  '    keystoreProperties.load(FileInputStream(keystorePropertiesFile))',
  '}',
  '',
];

const SIGNING_CONFIGS = [
  '    signingConfigs {',
  '        create("release") {',
  '            if (keystorePropertiesFile.exists()) {',
  '                storeFile = file(keystoreProperties.getProperty("storeFile"))',
  '                storePassword = keystoreProperties.getProperty("storePassword")',
  '                keyAlias = keystoreProperties.getProperty("keyAlias")',
  '                keyPassword = keystoreProperties.getProperty("keyPassword")',
  '                storeType = keystoreProperties.getProperty("storeType", "PKCS12")',
  '            }',
  '        }',
  '    }',
  '',
];

function patchGradle() {
  const ktsPath = path.join(appDir, 'build.gradle.kts');
  const groovyPath = path.join(appDir, 'build.gradle');

  if (!existsSync(ktsPath)) {
    fail(
      existsSync(groovyPath)
        ? 'found android/app/build.gradle (Groovy) but this script patches build.gradle.kts. ' +
          'Update tool/configure_android.mjs for the Groovy template.'
        : 'android/app/build.gradle.kts not found — run "flutter create --platforms=android" first',
    );
  }

  const source = readFileSync(ktsPath, 'utf8');
  if (source.includes('keystorePropertiesFile')) {
    info('gradle: already configured');
    return;
  }

  const lines = source.split('\n');

  // 3a. Imports, then the keystore properties loader before `android {`.
  lines.splice(0, 0, ...IMPORTS);

  const androidIdx = lines.findIndex((line) => /^android\s*\{\s*$/.test(line));
  if (androidIdx === -1) fail('could not find the top-level `android {` block in build.gradle.kts');
  lines.splice(androidIdx, 0, ...PRELUDE);

  // 3b. signingConfigs block, immediately before `buildTypes {`.
  const buildTypesIdx = lines.findIndex((line) => /^\s*buildTypes\s*\{\s*$/.test(line));
  if (buildTypesIdx === -1) fail('could not find `buildTypes {` in build.gradle.kts');
  lines.splice(buildTypesIdx, 0, ...SIGNING_CONFIGS);

  // 3c. Shrinking inside the release build type.
  const releaseIdx = lines.findIndex(
    (line, i) => i > buildTypesIdx && /^\s*release\s*\{\s*$/.test(line),
  );
  if (releaseIdx === -1) fail('could not find the `release {` block inside buildTypes');
  const inner = `${(lines[releaseIdx].match(/^\s*/) ?? [''])[0]}    `;
  lines.splice(
    releaseIdx + 1,
    0,
    `${inner}isMinifyEnabled = true`,
    `${inner}isShrinkResources = true`,
    `${inner}proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")`,
  );

  // 3d. Use the release key when available, otherwise keep debug signing.
  const signingIdx = lines.findIndex(
    (line, i) => i > releaseIdx && /signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)/.test(line),
  );
  if (signingIdx === -1) {
    fail(
      'could not find `signingConfig = signingConfigs.getByName("debug")` in the release block — ' +
        'the Flutter template changed, update tool/configure_android.mjs',
    );
  }
  const indent = (lines[signingIdx].match(/^\s*/) ?? [''])[0];
  lines.splice(
    signingIdx,
    1,
    `${indent}signingConfig = if (keystorePropertiesFile.exists()) {`,
    `${indent}    signingConfigs.getByName("release")`,
    `${indent}} else {`,
    `${indent}    // No keystore secret: keep the build usable for forks and PRs.`,
    `${indent}    signingConfigs.getByName("debug")`,
    `${indent}}`,
  );

  writeFileSync(ktsPath, lines.join('\n'));
  info('gradle: release signing config, minify and resource shrinking enabled');
}

// ---------------------------------------------------------------------------
// 4b. Core library desugaring
// ---------------------------------------------------------------------------
// flutter_local_notifications uses java.time, which does not exist on older
// Android releases. Desugaring backports it; without this the release build
// fails at :app:minifyReleaseWithR8 or at runtime on API < 26.
const DESUGAR_DEPENDENCY = 'com.android.tools:desugar_jdk_libs:2.1.4';
const DESUGAR_MARKER = 'desugar_jdk_libs';

function patchDesugaring() {
  const ktsPath = path.join(appDir, 'build.gradle.kts');
  if (!existsSync(ktsPath)) {
    fail('android/app/build.gradle.kts not found — run "flutter create --platforms=android" first');
  }

  const text = readFileSync(ktsPath, 'utf8');
  if (text.includes(DESUGAR_MARKER)) {
    info('desugaring: already enabled');
    return;
  }

  const lines = text.split('\n');
  const compileIdx = lines.findIndex((line) => /^\s*compileOptions\s*\{\s*$/.test(line));
  if (compileIdx === -1) {
    fail(
      'could not find `compileOptions {` in build.gradle.kts — the Flutter template changed, ' +
        'update tool/configure_android.mjs',
    );
  }

  const indent = `${(lines[compileIdx].match(/^\s*/) ?? [''])[0]}    `;
  lines.splice(compileIdx + 1, 0, `${indent}isCoreLibraryDesugaringEnabled = true`);

  const patched = `${lines.join('\n').trimEnd()}

dependencies {
    coreLibraryDesugaring("${DESUGAR_DEPENDENCY}")
}
`;

  writeFileSync(ktsPath, patched);
  info(`desugaring: enabled with ${DESUGAR_DEPENDENCY}`);
}

// ---------------------------------------------------------------------------
// 5. ProGuard rules
// ---------------------------------------------------------------------------
const PROGUARD_RULES = `# R8 keep rules for Flutter.
# The engine ships its own consumer rules for most classes; these cover the
# reflection-based plugin registration path, which R8 cannot see.
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.embedding.engine.** { *; }
-dontwarn io.flutter.embedding.**
`;

function writeProguardRules() {
  const target = path.join(appDir, 'proguard-rules.pro');
  if (existsSync(target)) {
    info('proguard: rules already present');
    return;
  }
  writeFileSync(target, PROGUARD_RULES);
  info('proguard: rules written');
}

// ---------------------------------------------------------------------------
console.log('Configuring Android release build:');
patchManifest();
applyBranding();
writeSigningMaterial();
patchRepositories();
patchGradle();
patchDesugaring();
writeProguardRules();
console.log('Android configuration complete.');
