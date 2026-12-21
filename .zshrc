alias dotgit='/usr/bin/git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME' 
alias repven='echo 'Nulled' | sudo -S vencord -repair -location "/opt/discord"'
alias bt="bluetuith"
alias wf="nmtui"
alias lock="hyprlock"
alias die="systemctl suspend"
alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias ascrec='asciinema rec --idle-time-limit 3'
alias bl='bootdev-local'
alias removeorphans='pacman -Qtdq |sudo pacman -Rns -'
alias ..="cd .."
alias ping="ping -c 5"
alias :wq=exit
alias wlc='wl-copy'
alias yeet='git push '
alias ani='viu anilist'
# Bluetooth management
alias bt='bluetuith'
alias bluetooth='bluetuith'
alias bt-gui='blueman-manager'
export PATH="$PATH:/sbin:/home/nullproj/.config/composer/vendor/bin:/home/nullproj/go/bin:/home/nullproj/.local/bin:/home/nullproj/.npm-global/bin"
# Basic auto/tab complete:
autoload -U compinit 
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' menu select
setopt MENU_COMPLETE
compinit

please() {
  if [ "$1" = "install" ]; then
    shift
    sudo pacman -S "$@"
  elif [ "$1" = "update" ]; then
    yay
  else
    echo "Unknown command: please $@"
    echo "Try: please install [package_name] or please update"
  fi
}

#Generate a paste for any command 
paste() {
    if [ "$#" -eq 0 ]; then
        curl --data-binary @- https://paste.rs | tee >(wl-copy)
    else
        "$@" 2>&1 | curl --data-binary @- https://paste.rs | tee >(wl-copy)
    fi
}
jview() {
    local id=$(joplin ls -l| fzf | awk '{print $1}')
    [[ -z "$id" ]] && return
    joplin cat "$id" | glow -p
}
#yazi with cwd function
function yy() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}

gooseup() {
  cd sql/schema
  goose "${DB_TYPE:-postgres}" "$DB_URL" up
  cd .. && cd ..
}
colorscript random
eval "$(starship init zsh)"
eval "$(atuin init zsh)"
eval "$(zoxide init zsh)"
#syntax-highlighting
source /usr/share/zsh/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh
# Environment Variables
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk
export NODE_NO_WARNINGS=1
export EDITOR=nvim

[[ "$TERM_PROGRAM" == "kiro" ]] && . "$(kiro --locate-shell-integration-path zsh)"
# Force Qt and Chromium-based apps to use software/safer rendering to prevent segmentation faults
export QTWEBENGINE_CHROMIUM_FLAGS="--disable-gpu"
export QT_QUICK_BACKEND=software

# Added by Antigravity CLI installer
export PATH="/home/nullproj/.local/bin:$PATH"
