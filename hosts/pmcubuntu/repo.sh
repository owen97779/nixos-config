cd ~
repos=(*/.git worktrees/*/.git)
repo=$(printf '%s\n' "${repos[@]%/.git}" | fzf) || exit 0
session=${repo//./_} # tmux doesn't allow dots in names

if ! tmux has-session -t "=$session" 2>/dev/null; then
  tmux new-session -d -s "$session" -c "$HOME/$repo" -n nvim
  for window in claude shell; do
    tmux new-window -d -t "=$session:" -c "$HOME/$repo" -n "$window"
  done
  for tool in nvim claude; do
    tmux send-keys -t "=$session:$tool" "$tool" Enter
  done
fi

if [[ -v TMUX ]]; then
  tmux switch-client -t "=$session"
else
  tmux attach-session -t "=$session"
fi
