# Prompt
PROMPT='%(!.%F{red}.%F{green})%c%f $(git_prompt_info)%(?.%F{green}.%F{red})➤%f '
RPROMPT=''

# Git
ZSH_THEME_GIT_PROMPT_PREFIX="%F{green}["
ZSH_THEME_GIT_PROMPT_SUFFIX="]%f "
ZSH_THEME_GIT_PROMPT_DIRTY="%F{yellow}*%F{green}"
ZSH_THEME_GIT_PROMPT_CLEAN=""

# Directory listing colors
# https://geoff.greer.fm/lscolors/
export LSCOLORS="exfxcxdxbxbxbxbxbxbxbx"
export LS_COLORS="di=34;40:ln=35;40:so=32;40:pi=33;40:ex=31;40:bd=31;40:cd=31;40:su=31;40:sg=31;40:tw=31;40:ow=31;40:"
