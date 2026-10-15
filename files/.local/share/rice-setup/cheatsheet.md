# Keyboard-first cheat sheet   (type `keys` in the terminal to see this)

## Launch and switch
Super+L            launcher: type an app name, a file name, or maths (2*48), Enter
                   (Alt+Space also works)   Super+Space  switch English / Nepali typing
Super+Shift+L      lock the screen (Ctrl+Alt+L too)
Super+Return       terminal (kitty)
Super+E            files        Super+C   VS Code
Alt+Tab            switch app   Super+W   see every window at once
Alt+F4             close window

## Windows and workspaces
Super+Left/Right   snap to half the screen
Super+Up           maximize     Super+Down   minimize
Super+Q            next workspace (wraps 4 -> 1)   Super+Shift+Q   previous
Ctrl+1..4          go straight to workspace 1-4  (Super+Ctrl+1..4 also works)
                   Note: this overrides Ctrl+1..4 inside browsers and VS Code. Use Super+Ctrl+N there.
Super (alone)      full-screen app dashboard: apps, search, log out / shutdown
Super+Ctrl+Shift+1..4   send this window to workspace 1-4
Move the mouse to the very top edge: the bar slides in.

Suggested layout: workspace 1 = browser, 2 = VS Code, 3 = terminal(s), 4 = chat/music.

## Terminal (kitty)
Ctrl+Shift+T       new tab (same folder)
Ctrl+Shift+Enter   split right       Ctrl+Shift+-   split down
Alt+arrows         move between splits
Ctrl+Shift+Z       zoom one split (again to undo)
Ctrl+Shift+W       close split   Ctrl+Shift+Q   close tab
Ctrl+Shift+A then M / L   more / less transparent
Ctrl+Shift+F       search the scrollback (fuzzy)    Ctrl+Shift+G   show last command's output
Ctrl+Shift+[ / ]   jump to previous / next prompt
F12                dropdown terminal from the top of the screen

## Shell
ls  ll  lt         list files (pretty / detailed / tree)
cd folder   cd ..  z name   (z jumps to folders you used before)
Ctrl+R             search command history     Ctrl+T   find a file (fzf, with preview)
Alt+C              jump to any folder (fzf)   Ctrl+Space   accept grey suggestion
p / pc             fuzzy-jump to a project in ~/Projects / ...and open it in VS Code
mkcd dir           make a folder and enter it   serve   web server for this folder
killport 3000      free a port   extract file.zip   gcl <url>   clone and enter
ssh host           (kitty-aware)   icat img.png   show an image   d   kitten diff
code .             open this folder in VS Code
gs gd ga gc gp gl  git status / diff / add / commit / push / log
lg                 lazygit (full git UI)
nd nb ni           npm run dev / build / install
mkvenv             make and activate a python venv
ff  viz  matrix  bonsai   system info / audio bars / matrix / bonsai tree

## VS Code
Ctrl+P             open a file by name        Ctrl+Shift+P   run any command
Ctrl+`             terminal                   Ctrl+B         sidebar
Ctrl+Shift+F       search in project          F2             rename symbol
Ctrl+D             select next match          Alt+Up/Down    move line
Ctrl+Alt+L         format file                Ctrl+Alt+O     organize imports
Alt+Left/Right     back / forward             Ctrl+Alt+Z     zen mode
