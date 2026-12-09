import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Which tab the shell is showing: 0 home, 1 tasks, 2 review, 3 history.
///
/// It lives in a provider rather than in the shell's `State` so a task row can
/// send the user to the timer after tapping play, and a review can open the
/// timer in review mode.
class SelectedTab extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) {
    if (index == state) return;
    state = index;
  }
}

final NotifierProvider<SelectedTab, int> selectedTabProvider =
    NotifierProvider<SelectedTab, int>(SelectedTab.new);
