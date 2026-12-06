# chatgpt.sh(1) completion                                 -*- shell-script -*-
# v0.138

# System Wide: /usr/share/bash-completion/completions/         #pkg manager
#              /usr/local/share/bash-completion/completions/   #manually
# User-Specific: ~/.local/share/bash-completion/completions/

#list session names
__session_listf()
{
  local REPLY

  chatgpt.sh -EE /list 2>/dev/null | while read -r
    do
      printf '%s\n'  "${1}${REPLY%%.[Tt][Ss][Vv]}";
    done
}

#list custom prompts
__pr_listf()
{
  local REPLY

  chatgpt.sh -EE -S .list 2>/dev/null | while read -r
    do
      printf '%s\n' "${1}${REPLY%%.[Pp][Rr]}";
    done
}

#list models
__model_listf()
{
  chatgpt.sh -EE -lll 2>/dev/null
}

#list awesome-prompts
__awesome_listf()
{
  local var
  var=${2:-${1:-/}}

  set -- "${1:0:1}"
  chatgpt.sh -EE -S ${1:-/}list 2>&1 \
    | sed -n '/^ *[0-9][0-9]*/,$ p' \
    | sed "s/[0-9][0-9]*:/${var//\//\\\/}/g"
}

#main fun
_chatgptsh()
{
  local cur prev opts ifs models op var
  COMPREPLY=()
  cur="${COMP_WORDS[COMP_CWORD]}"
  prev="${COMP_WORDS[COMP_CWORD-1]}"

  models=( 'davinci-002' 'chat-latest' 'gpt-5.5' 'o4-mini'
           'codestral-latest' 'mistral-large-latest'
           'grok-4.5' 'gemini-pro-latest' 'gemini-3.5-flash'
           'meta-llama/llama-4-maverick' )

  opts="-Nill -M --max --max-tokens
        -N --modmax --mod-max
        -a --presence-penalty --presence --pre
        -A --frequency-penalty --frequency --freq
        -b --responses --resp
        -j --seed
        -K --top-k --topk
        --keep-alive --ka
        --min-p  --minp
        -m --model --mod
        --multimodal
        --vision
        --audio
        -n --results
        -p --top-p --topp
        --repetition-penalty --repeat
        -r --restart --restart-seq --restart-sequence
        -R --start --start-seq --start-sequence
        -s --stop
        -S --instruction
        -. -, -,,
        -t --temperature --temp
        --time --date --no-time --no-date
        -c --chat
        -cd --text-chat
        -C --continue --resume
        -d -dd --text
        --effort --budget
        -e -eex --edit
        -E --exit -EE
        -g --stream
        -G --no-stream
        --think
        -X --media
        -q -qq --insert
        --awesome --awesome-zh
        -T --tiktoken -TT -TTT
        -w --transcribe --stt -ww -www
        -W --translate -WW -WWW
        --api-key
        --cache-disable cache-enable 
        -f --no-conf
        -F -FF
        --fold --wrap --no-fold --no-wrap
        --google --goo --groq --anthropic --ant --openai
        --xai --grok --deepseek --deep --openrouter --open
        -h --help
        -H --hist -HH -P -PP --print
        -k --no-colour --no-color
        -l --list-models
        -L --log
        --source
        --tmp
        --localai --local-ai --local
        --mistral
        --md --markdown --md= --markdown=
        --no-md --no-markdown
        -o --clipboard --clip
        -O --ollama
        -u --multi --multiline
        -U --cat
        -v -vv
        -V -VV
        -x -xx --editor
        -y --tik
        -Y --no-tik
        -z --tts --speech
        --format
        --no-truncation
        --verb --verbosity --no-verbosity
        --voice
        -Z -ZZ --last
        --info
        --version
  "

  # Main
  # If the previous word is '=', the real previous flag is two steps back.
  [[ $prev = "=" ]] && prev=${COMP_WORDS[COMP_CWORD-2]:-$prev};  #--foo=bar hack

  case "${prev}" in
    --api-key)
      ((${#cur})) || COMPREPLY=( '[key]' )
      ;;
    -[aApt]|-[!-]*[aApt]|--presence*|--pre|--frequency*|--freq|--repetition*|--repeat*|--top-p|--topp|--min-p|--minp|--temperature|--temp)
      ((${#cur})) || COMPREPLY=( '[float]' )
      ;;
    --keep-alive|--ka)
      ((${#cur})) || COMPREPLY=( '[seconds]' )
      ;;
    -[NbBKn]|-[!-]*[NbBKn]|--modmax*|--top-k|--topk|--keep-alive|--ka|--results|--seed)
      ((${#cur})) || COMPREPLY=( '[integer]' )
      ;;
    -M|-[!-]*M|--max|--max-tokens)
      ((${#cur})) || COMPREPLY=( '[integer]' '[integer-integer]' )
      ;;
    -r|-[!-]*r|--restart*)
      ((${#cur})) || COMPREPLY=( '[restart-sequence]' '"\\nQ: "' )
      ;;
    -R|-[!-]*R|--start*)
      ((${#cur})) || COMPREPLY=( '[start-sequence]' '"\\nA:"' )
      ;;
    -s|-[!-]*s|--stop*)
      ((${#cur})) || COMPREPLY=( '[stop-sequence]' '"\\nQ: "' '"\\nA:"' )
      ;;
    --effort|--budget)
      ((${#cur})) || COMPREPLY=( 'none' 'minimal' 'low' 'medium' 'high' 'xhigh' 'max' )
      ;;
    --think)
      ((${#cur})) || COMPREPLY=( 'TOKEN_NUM' '16000' )
      ;;
    --md|--markdown)
      COMPREPLY=( $(compgen -W "bat pygmentize glow mdcat mdless" -- "${cur##*=}") )
      ;;
    -m|-[!-]*m|--model|--mod|-l)
      COMPREPLY=( $(compgen -W "$(chatgpt.sh -EE -lll 2>/dev/null)" -- "${cur}") )
      ((${#COMPREPLY[@]})) || COMPREPLY=( "${models[@]}" )
      ;;
    --format)
      COMPREPLY=( mp3 opus aac flac wav pcm16  mulaw ogg )
      ;;
    --verb|--verbosity)
      ((${#cur})) || COMPREPLY=( 'low' 'medium' 'high' )
      ;;
    --voice)
      COMPREPLY=( alloy echo fable onyx nova shimmer  ash ballad coral sage verse  daniel autumn diana hannah austin troy )
      ;;
    -[.,]|-[.,][.,]|\
    -[!S.,-][.,]|-[!S.,-][.,][.,]|\
    -[!-]*[!S.,][.,]|\
    -S|-[!-]*S|--instruction)
      if [[ ${cur} = [/%]* ]]
      then
          COMPREPLY=( $(compgen -W "$(__awesome_listf "${cur:0:1}")
            ${cur:0:1}list /[awesome_prompt_act] %[awesome_prompt_act_ch]" -- "${cur}") )
      else
          ifs=$IFS IFS=$'\t\n'
          COMPREPLY=( $(compgen -W "$(
            [[ ${prev} = *[.,]* ]] || op=${cur%%[!.,]*} op=${op:0:2} op=${op:-.}
            __pr_listf "${op}")" -- "${cur}") )
          IFS=$ifs
      fi
      ((${#cur})) || COMPREPLY=( "${COMPREPLY[@]}" $(compgen -W "[text_file] [pdf_file] [text_prompt] .[prompt_name] ,[prompt_name] /[awesome_prompt_act] %[awesome_prompt_act_ch]" -- "${cur}") )
      ;;
    *)
      case "${cur}" in
        -S[/%]*|-[!-]*S[/%]*)
          COMPREPLY=( $(compgen -W "$(var=${cur##*[/%]}
            __awesome_listf "${cur//[!\/%]}" "${cur%%"${var}"}")
            ${cur:0:1}list /[awesome_prompt_act] %[awesome_prompt_act_ch]" -- "${cur}") )
          ;;
        #options -S. and -. hacks (custom prompt files)
        -S[.,]*|\
        -S[.,][.,]*|\
        -[.,]*|-[!-]*[.,]*|\
        [.,] | [.,][.,] | [.,][!/.,]* | [.,][.,][!/]*)  #first positional argument
          ifs=$IFS IFS=$'\t\n'
          var=${cur%[.,][a-zA-Z0-9]*}
          var=${cur:0:${#var}+1}
          COMPREPLY=( $(compgen -W "$(__pr_listf "${var}") .[prompt_name]" -- "${cur}") )
          IFS=$ifs
          ;;
        -m*|-[!-]*m*)
          COMPREPLY=( $(compgen -W "$(printf -- "${cur%%m*}m%s\n" $(__model_listf) )" -- "${cur}") )
          ((${#COMPREPLY[@]})) || COMPREPLY=( "${models[@]}" )
          ;;
        [/!]*)  #user history files
          ifs=$IFS IFS=$'\t\n'
          COMPREPLY=( $(compgen -W "$(__session_listf "${cur:0:1}") ${cur:0:1}[history_file]" -- "${cur}") )
          IFS=$ifs
          ;;
        -[1-9]*|-[!-][0-9]*)  #max response tokens (e.g. -4000)
          COMPREPLY=( "${cur}" "${cur}1" "${cur}2" "${cur}3" "${cur}4" "${cur}5" "${cur}6" "${cur}7" "${cur}8" "${cur}9" "${cur}0" )
          ;;
        -|-[!-]*)  #agglutinated short options (e.g. -vcd)
          COMPREPLY=( $(compgen -W "$(sed -e 's/--[^ ]*//g' <<<"${opts}")" -- "${cur}") )  #sed -e "s/-/${cur}/g"
          ((${#COMPREPLY[@]})) || COMPREPLY=( "${cur}" )
          ;;
        -*)  #short and long options
          COMPREPLY=( $(compgen -W "${opts}" -- "${cur}") )
          ;;
        '')  #first suggestion when no input + list files
          ((${#COMP_WORDS[@]}==2)) && COMPREPLY=( '-c' )
          ((${#COMP_WORDS[@]}<5)) && COMPREPLY=( '/[session_name]' '.[prompt_name]' "${COMPREPLY[@]}" )
          ;&
        *)  #filetype filter
          COMPREPLY=( $(compgen -f -X '!*.@([Jj][Pp][Gg]|[Jj][Pp][Ee][Gg]|[Pp][Nn][Gg]|[Ww][Ee][Bb][Pp]|[Gg][Ii][Ff]|[Mm][Pp][34]|[Oo][Pp][Uu][Ss]|[Aa][Aa][Cc]|[Ff][Ll][Aa][Cc]|[Ww][Aa][Vv]|[Mm][Oo][Vv]|[Mm][Pp][Ee][Gg]|[Mm][Pp][Gg]|[Aa][Vv][Ii]|[Ww][Mm][Vv]|[Ff][Ll][Vv]|[Tt][Xx][Tt]|[Hh][Tt][Mm][Ll]|[Pp][Rr]|[Tt][Ss][Vv]|[Pp][Dd][Ff])' -- "${cur}") "${COMPREPLY[@]}")
          #https://www.linux.org/threads/custom-autocomplete-in-bash-zsh-functions.45561/
          ;;
      esac
      ;;
    esac
} &&
    complete -o default -F _chatgptsh chatgpt.sh

# ex: filetype=sh
