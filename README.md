# omarchy-autohide-bar
A lightweight Quickshell plugin that automatically hides your bar when not in use and reveals it on-demand. Supports all bar positions (top, bottom, left, right) with per-screen detection (displays the bars on all screens when any of them are hovered).

### Installation
```omarchy plugin add https://github.com/CarmeloRositano/omarchy-autohide-bar.git --enable```

### Core Behavior
- Hidden by default - Bar starts hidden when Quickshell loads
- Hover trigger - Hover over the edge (1px) to show the bar
    - Top bar: hover top 1px of screen
    - Bottom bar: hover bottom 1px of screen
    - Left bar: hover left 1px of screen
    - Right bar: hover right 1px of screen
- Auto-hide - Bar hides when you leave both the trigger edge AND the bar itself
- Popout aware - Bar stays open when menus are displayed
