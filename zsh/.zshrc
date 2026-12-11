# User binaries (nvim, fd, uv and others live here). zsh does not read ~/.profile,
# so the path has to be added here; typeset -U drops duplicate entries.
typeset -U path
path=("$HOME/.local/bin" $path)

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="robbyrussell"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git zsh-autosuggestions zsh-syntax-highlighting python)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
command -v starship >/dev/null && eval "$(starship init zsh)"
bindkey -v
# Wait 0.2 s after Esc (default 0.4 s); still long enough for ESCAPE_ALIAS below
KEYTIMEOUT=20
bindkey '^R' history-incremental-search-backward

# Vim-style key settings shared with Neovim and tmux: keys/keys.conf.
# Sets the insert-mode escape alias and gives every Latin key in the vi command,
# operator and visual keymaps a twin on the Cyrillic key in the same position.
() {
  local conf=${${(%):-%x}:A:h:h}/keys/keys.conf line seq widget km
  [[ -r $conf ]] || return
  local -A k
  while IFS= read -r line; do
    [[ $line == [A-Z]*=* ]] && k[${line%%=*}]=${line#*=}
  done <$conf
  local -a lat cyr
  lat=(${(s::)k[LATIN]}) cyr=(${(s::)k[CYRILLIC]})
  if (( $#lat != $#cyr )); then
    print -u2 "keys.conf: LATIN and CYRILLIC differ in length, Cyrillic twins skipped"
    return
  fi

  # REPLY = $1 typed on the Russian layout; fails if a character has no twin.
  to_ru() {
    local c i
    REPLY=
    for c in ${(s::)1}; do
      i=${lat[(ie)$c]}
      (( i <= $#lat )) || return 1
      REPLY+=$cyr[i]
    done
  }

  if [[ -n $k[ESCAPE_ALIAS] ]]; then
    bindkey -M viins -- $k[ESCAPE_ALIAS] vi-cmd-mode
    [[ $k[ESCAPE_ALIAS_RU] == yes ]] && to_ru $k[ESCAPE_ALIAS] && bindkey -M viins -- $REPLY vi-cmd-mode
  fi

  for km in vicmd viopp visual; do
    bindkey -M $km | while read -r seq widget; do
      [[ $widget == \"* || $widget == undefined-key ]] && continue
      to_ru ${(Q)seq} && bindkey -M $km -- $REPLY $widget
    done
  done
  unfunction to_ru
}


# Курсор меняет форму: блок в normal, черта в insert
function zle-keymap-select {
  if [[ $KEYMAP == vicmd ]]; then
    echo -ne '\e[1 q'  # блок
  else
    echo -ne '\e[5 q'  # черта
  fi
}
zle -N zle-keymap-select

# Черта при старте новой строки
echo -ne '\e[5 q'
preexec() { echo -ne '\e[5 q'; }

[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

export NVM_DIR="$HOME/.config/nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
command -v pyenv >/dev/null && eval "$(pyenv init - zsh)"


# Local secrets (API keys etc.) — kept out of this tracked repo, see ~/.zshrc.local
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
alias orange-canvas=~/orange-venv/bin/orange-canvas

# Автозапуск tmux в каждом новом терминале
if command -v tmux >/dev/null && [[ -o interactive ]] && [[ -z "$TMUX" ]] && [[ "$TERM_PROGRAM" != "vscode" ]]; then
  exec tmux new-session -A -s main   # одна общая сессия "main"
  # exec tmux                        # новая сессия в каждом окне
fi
