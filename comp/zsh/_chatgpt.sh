#compdef chatgpt.sh
# Zsh Completion Script for ``chatgpt.sh''
# v0.138

# System Wide:  /usr/share/zsh/site-functions/
#               /usr/local/share/zsh/site-functions/
# User-Specific: under $fpath


#list session names
__session_listf()
{
  case "${words[CURRENT]}" in
    [!/]|[!/][!/]*|*/*[!/]*/*|[.~]/*|.*)
      _files
      ;;
    *)
      local REPLY options ifs
      ifs=$IFS IFS=$'\t\n'

      options=( $(chatgpt.sh -EE /list 2>/dev/null | while read -r
        do
          printf '%s\n' "/${REPLY%%.[Tt][Ss][Vv]}"
        done) )
      IFS=$ifs
      compadd -a options "$@"  #pass args from _arguments to compadd!
      ((${#options[@]})) || _files
      ;;
  esac
}
__session_or_pr_listf()
{
  case "${words[CURRENT]}" in
    [,]*|[.][,]*|\
    [.,]|[.,][.,]|\
    [.][.][!/]*)
      __pr_list2f
      ;;
    [.,]*|[.,][.,]*)
      _files
      __pr_list2f
      ;;
    *)
      __session_listf
      ;;
  esac
}

#list prompt names
__pr_listf()
{
  local REPLY options ifs
  ifs=$IFS IFS=$'\t\n'

  options=( $(chatgpt.sh -EE -S .list 2>/dev/null | while read -r
    do
      printf '%s\n' "${operator}${REPLY%%.[Pp][Rr]}"
    done) )
  IFS=$ifs
  ((${#options[@]})) || options=( 'prompt_name' )
  compadd -a options "$@"
  ((${#options[@]})) || _files
}
#list prompt names plus operators
__pr_list2f()
{
  typeset operator
  operator=${words[CURRENT]:0:2}
  operator=${operator//[!.,]}
  operator=${operator:-.}
  __pr_listf
}
__pr_list3f()
{
  local options
  __pr_list2f
  case "${words[CURRENT]}" in /*/*|../*|[.~]/*) _files; return;; /*) __awesome_list1f "$@";; %*) __awesome_list3f "$@";; esac
  options=( "." "," ",," "/" "%" "/awesome_prompt_act" "%awesome_prompt_act_ch" "text_file" "text_prompt" "pdf_file" )
  compadd -a options "$@"
  ((compstate[nmatches])) || _files
}

#list models from cache
__mod_listf()
{
  local options

  options=( $(chatgpt.sh -EE -lll 2>/dev/null) )
  ((${#options[@]})) || options=( 'davinci-002' 'chat-latest'
           'gpt-5.5' 'o4-mini' 'codestral-latest' 'mistral-large-latest'
           'grok-4.5' 'gemini-pro-latest' 'gemini-3.5-flash'
           'meta-llama/llama-4-maverick' )
  compadd -Q -a options "$@"
}

#list awesome-prompts
__awesome_listf()
{
  local options

  options=( $( chatgpt.sh -EE -S ${operator:-/}list 2>&1 \
      | sed -n '/^ *[0-9][0-9]*/,$ p' \
      | sed "s/[0-9][0-9]*:/${operator2//\//\\/}/g" ) )
  compadd -a options "$@"
}
__awesome_list1f() { 	operator="/" operator2="/" __awesome_listf "$@" ;}
__awesome_list2f() { 	operator="/" operator2=""  __awesome_listf "$@" ;}
__awesome_list3f() { 	operator="%" operator2="%" __awesome_listf "$@" ;}
__awesome_list4f() { 	operator="%" operator2=""  __awesome_listf "$@" ;}

#main fun
_chatgpt.sh()
{
  local options ifs

  _arguments -s -S : \
    '-Nill[Unset model max response]' \
    {-M,--max,--max-tokens}'[Maximum response tokens]:max response -- [integer[-integer]]' \
    {-N,--modmax,--mod-max}'[Model capacity tokens]:model capacity -- [integer]' \
    {-a,--presence-penalty,--presence,--pre}'[Presence penalty]:presence-penalty -- [float]' \
    {-A,--frequency-penalty,--frequency,--freq}'[Frequency penalty]:frequency-penalty -- [float]' \
    {--repetition-penalty,--repeat}'[Repeat penalty]:repetition-penalty -- [float]' \
    {-b,--responses,--resp}'[Use Responses API]' \
    {-j,--seed}'[Seed number]:seed -- [integer]' \
    {-K,--top-k,--topk}'[Top_k value]:top_k -- [integer]' \
    {--ka,--keep-alive}'[Keep-alive seconds]:keep-alive -- [integer]' \
    {-m+,--model,--mod}'[Set language model]:model name:__mod_listf' \
    '--multimodal[Enable multimodal mode]' \
    '--vision[Enable vision mode]' \
    '--audio[Enable audio mode]' \
    {-n,--results}'[Number of results]:results -- [integer]' \
    {-p,--top-p,--topp}'[Top_p value]:top_p -- [float]' \
    {--min-p,--minp}'[Min_p value]:min_p -- [float]' \
    {-r,--restart,--restart-seq,--restart-sequence}'[Restart sequence]:restart-sequence:(sequence \\nQ\:\ )' \
    {-R,--start,--start-seq,--start-sequence}'[Start sequence]:start-sequence:(sequence \\nA\:)' \
    {-s,--stop}'[Stop sequences]:stop-sequence:(sequence \\nQ\:\  \\nA\:)' \
    {-t,--temperature,--temp}'[Temperature]:temperature -- [float]' \
    {-cd,--text-chat}'[Pure text chat completions]' \
    {-c,--chat}'[Native chat completions]' \
    {-C,--continue,--resume}'[Continue from last session]' \
    '--cache-disable[Disable Anthropic cache]' \
    '--cache-enable[Enable Anthropic upstream cache]' \
    {-d,-dd,--text}'[Text completions]' \
    {--effort,--budget}'[Reasoning effort]:effort:(none minimal low medium high xhigh max)' \
    --think'[Thinking budget]:effort:(TOKEN_NUM 16000)' \
    {-e,-eex,--edit}'[Edit input (eex: edit last '"${VISUAL:-${EDITOR:-text editor}}"' buffer)]' \
    {-E,-EE,--exit}'[Exit on first run]' \
    {-g,--stream}'[Stream response on]' \
    {-G,--no-stream}'[Stream response off]' \
    {-X,--media}'[Media file]:media file:_files' \
    {-q,-qq,--insert}'[Insert text mode (two for multiturn)]' \
    {-S,--instruction}'[Instruction prompt]:instruction:__pr_list3f' \
    {-S.-,-.+}'[Load custom prompt]:name:__pr_listf' \
    {-S\,-,-\,+}'[One-shot edit custom prompt]:name:__pr_listf' \
    {-S\,\,-,-\,\,+}'[Edit template of custom prompt]:name:__pr_listf' \
    -S/-'[Awesome-prompts]:act:__awesome_list2f' \
    -S%-'[Awesome-prompts]:act:__awesome_list4f' \
    '--awesome[Awesome-prompts]' \
    '--awesome-zh[Awesome-prompts (Chinese)]' \
    {-T,--tiktoken}'[Count input tokens]' \
    '-TT[Print input tokens]' \
    '-TTT[List available encodings]' \
    {-w,--transcribe,--stt}'[Transcribe audio]' \
    {-ww,-www}'[Transcribe audio (phrase and word-level timestamps)]' \
    {-W,--translate}'[Translate audio to English]' \
    {-WW,-WWW}'[Translate audio to English (phrase and word-level timestamps)]' \
    '--api-key[API key]:key' \
    {-f,--no-conf}'[Ignore configuration file]' \
    {-F,-FF}'[Edit configuration or dump template]' \
    {--fold,--wrap}'[Response folding on]' \
    {--no-fold,--no-wrap}'[Response folding off]' \
    {-h,--help}'[Print help page]' \
    {-H,--hist}'[Edit history file]' \
    {-HH,-P,-PP,--print}'[Print out last session from history]' \
    {-k,--no-colour,--no-color}'[Disable color output]' \
    {-l,--list-models}'[List models or model specs]:model name:__mod_listf' \
    {-L,--log}'[Log file]:log filepath:_files' \
    '--source[Source this script (debug)]:source file:_files' \
    '--tmp[Use temporary directory]' \
    {-O,--ollama}'[Ollama integration]' \
    {--localai,--local-ai,--local}'[LocalAI integration]' \
    '--mistral[Mistral AI integration]' \
    {--google,--goo}'[GoogleAI integration]' \
    '--groq[Groq integration]' \
    {--anthropic,--ant}'[Anthropic integration]' \
    {--xai,--grok}'[xAI integration]' \
    {--deepseek,--deep}'[DeepSeek integration]' \
    {--openrouter,--open}'[OpenRouter API integration]' \
    '--openai[Reset defaults to OpenAI]' \
    {--time,--date}'[Instruction timestamp]' \
    {--no-time,--no-date}'[Unset instruction timestamp]' \
    {--md,--markdown}'[Enable markdown rendering]' \
    {--md=-,--markdown=-}'[Set markdown software (=cmd)]:markdown command:(bat pygmentize glow mdcat mdless)' \
    {--no-md,--no-markdown}'[Disable markdown rendering]' \
    {-o,--clipboard,--clip}'[Copy to clipboard]' \
    {-u,--multi,--multiline}'[Multiline prompter (ctrl-d)]' \
    {-U,--cat}'[Cat prompter (ctrl-d)]' \
    --no-truncation'[Disable context truncation (Responses API)]' \
    --verb{,osity}'[Model response verbosity]:mode:(low medium high)' \
    --no-verbosity'[Model response verbosity off]' \
    {-v,-vv}'[Less interface verbosity]' \
    '-V[Pretty-print context]' \
    '-VV[Dump raw request (debug)]' \
    {-x,-xx,--editor}'[Edit prompt in '"${VISUAL:-${EDITOR:-text editor}}"' (xx: single-shot)]' \
    {-y,--tik}'[Set tiktoken for chat]' \
    {-Y,--no-tik}'[Unset tiktoken for chat]' \
    {-z,--tts,--speech}'[Synthesize speech]' \
    --format'[TTS out-format]:format:(mp3 opus aac flac wav pcm16  mulaw ogg)' \
    --voice'[TTS voice]:voice:(alloy echo fable onyx nova shimmer  ash ballad coral sage verse  daniel autumn diana hannah austin troy)' \
    {-Z,-ZZ,--last}'[Print data from last JSON responses]' \
    '--info[Print info]' \
    --version'[Print script version]' \
    '1:session/file:__session_or_pr_listf' '*:file:_files'
    #-{0..9}'[Maximum response tokens]:max response -- integer [0-9]'
}

_chatgpt.sh "$@"

# ex: filetype=zsh
