# Tmux Conf

```conf
set-option -g default-command "arch -arch arm64 /bin/bash"

set-option -g history-limit 10000
set -g default-terminal "tmux-256color"
set-option -g renumber-windows on
set-window-option -g mode-keys vi
set-option -g status-interval 1
set-option -g automatic-rename on
set-option -g automatic-rename-format '#{b:pane_current_path}'

bind-key -T copy-mode-vi v send -X begin-selection
bind-key -T copy-mode-vi V send -X select-line
bind-key -T copy-mode-vi y send -X copy-pipe-and-cancel "pbcopy"
bind-key t swap-window -t 0

bind P paste-buffer

# bind -n M-H resize-pane -L 2
# bind -n M-L resize-pane -R 2
# bind -n M-K resize-pane -U 2
# bind -n M-J resize-pane -D 2

set -sg escape-time 0

bind c new-window -c "#{pane_current_path}"
bind '"' split-window -c "#{pane_current_path}"
bind % split-window -h -c "#{pane_current_path}"

# Layout: current pane to left (main), others stacked on right, left at 60%
bind L run-shell "tmux swap-pane -s . -t 0 && tmux select-layout main-vertical && tmux resize-pane -t 0 -x 60%"

bind-key t command-prompt -p "Swap with index:" "swap-window -t %1"

# set -g window-active-style 'fg=terminal,bg=terminal'
# set -g window-style 'fg=colour247,bg=colour236'

# Remove the bg-based lines, replace with:
set -g pane-active-border-style 'fg=colour51,bold'
set -g pane-border-style 'fg=colour238'

set -g pane-border-status top
set -g pane-border-format " #{pane_index} #{pane_title} "

# Status bar: explicit everforest colors (default bg=green,fg=black has poor
# contrast with the Everforest Dark Hard palette)
set -g status-style 'bg=#2d353b,fg=#d3c6aa'
set -g status-left-style 'bg=#2d353b,fg=#d3c6aa'
set -g status-right-style 'bg=#2d353b,fg=#859289'
set -g window-status-style 'bg=#2d353b,fg=#859289'
set -g window-status-current-style 'bg=#a7c080,fg=#1e2326,bold'
set -g window-status-activity-style 'bg=#2d353b,fg=#dbbc7f'
set -g window-status-bell-style 'bg=#2d353b,fg=#e67e80'
set -g window-status-separator ''
set -g window-status-format ' #I:#W#{?window_flags,#{window_flags}, } '
set -g window-status-current-format ' #I:#W#{?window_flags,#{window_flags}, } '
set -g status-left-length 20
set -g status-left ' #[fg=#a7c080,bold]#S #[default]'
set -g status-right ' #[fg=#859289]%H:%M '


set -g mouse on
```