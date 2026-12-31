enum AppTab {
  home(0, 'Home'),
  schedule(1, 'Schedule'),
  tasks(2, 'Tasks'),
  team(3, 'Team'),
  updates(4, 'Updates');

  const AppTab(this.tabIndex, this.label);

  final int tabIndex;
  final String label;
}
