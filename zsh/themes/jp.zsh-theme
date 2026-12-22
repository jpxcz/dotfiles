# Accent color: red over SSH, green locally
if [[ -n $SSH_CONNECTION || -n $SSH_CLIENT || -n $SSH_TTY ]]; then
  JP_ACCENT=red
  JP_ERROR=yellow
else
  JP_ACCENT=green
  JP_ERROR=red
fi

# Prompt
PROMPT="%(!.%F{red}.%F{$JP_ACCENT})%c%f \$(git_prompt_info)%(?.%F{$JP_ACCENT}.%F{$JP_ERROR})➤%f "
RPROMPT=''

# Git
ZSH_THEME_GIT_PROMPT_PREFIX="%F{$JP_ACCENT}["
ZSH_THEME_GIT_PROMPT_SUFFIX="]%f "
ZSH_THEME_GIT_PROMPT_DIRTY="%F{yellow}*%F{$JP_ACCENT}"
ZSH_THEME_GIT_PROMPT_CLEAN=""

# Directory listing colors
# https://geoff.greer.fm/lscolors/
export LSCOLORS="exfxcxdxbxbxbxbxbxbxbx"
export LS_COLORS="di=34;40:ln=35;40:so=32;40:pi=33;40:ex=31;40:bd=31;40:cd=31;40:su=31;40:sg=31;40:tw=31;40:ow=31;40:"
