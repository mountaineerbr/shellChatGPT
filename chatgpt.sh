#!/usr/bin/env bash
# chatgpt.sh -- Shell Wrapper for ChatGPT/STT/TTS and LLM Providers
# v0.138.2  dec/2026  by mountaineerbr  GPL+3
set -o pipefail; shopt -s extglob checkwinsize cmdhist lithist histappend;
((COLUMNS>8)) || COLUMNS=80; ((LINES>4)) || LINES=24; export COLUMNS LINES;

# API keys
#OPENAI_API_KEY=
#GOOGLE_API_KEY=
#MISTRAL_API_KEY=
#GROQ_API_KEY=
#ANTHROPIC_API_KEY=
#DEEPSEEK_API_KEY=
#OPENROUTER_API_KEY=
#XAI_API_KEY=

# DEFAULTS
# Text cmpls model
MOD="gpt-3.5-turbo-instruct"
# Chat cmpls model
MOD_CHAT="${MOD_CHAT:-gpt-6.3-astra}"
MOD_CHAT_DEF=$MOD_CHAT
MOD_AUDIO="${MOD_AUDIO:-gpt-transcribe}"
# Speech model (TTS)
MOD_SPEECH="${MOD_SPEECH:-gpt-4o-mini-tts}"  #deprecated, wont support gpt-realtime-2.1-mini
# TTS model instruction
#INSTRUCTION_SPEECH=
# LocalAI model
MOD_LOCALAI="${MOD_LOCALAI:-${LOCALAI_MODEL:-phi-4}}"
# Ollama model
MOD_OLLAMA="${MOD_OLLAMA:-${OLLAMA_MODEL:-llama4}}"
# Google AI model
MOD_GOOGLE="${MOD_GOOGLE:-${GEMINI_MODEL:-gemini-4-hydrogen}}"  #gemini-flash-latest
# Mistral AI model
MOD_MISTRAL="${MOD_MISTRAL:-${MISTRAL_MODEL:-mistral-large-latest}}"
MOD_AUDIO_MISTRAL="${MOD_AUDIO_MISTRAL:-voxtral-mini-latest}"
# Prefer Mistral Whisper (chat mode)
#WHISPER_MISTRAL=0
# Groq models
MOD_GROQ="${MOD_GROQ:-${GROQ_MODEL:-openai/gpt-oss-120b}}"
MOD_AUDIO_GROQ="${MOD_AUDIO_GROQ:-whisper-large-v3}"
MOD_SPEECH_GROQ="${MOD_SPEECH_GROQ:-canopylabs/orpheus-v1-english}"
# Prefer Groq Whisper (chat mode)
#WHISPER_GROQ=0
# Prefer Groq TTS (chat mode)
#SPEECH_GROQ=0
# Groq TTS voice
OPTZ_VOICE_GROQ="daniel"  #autumn diana hannah austin troy
# Anthropic model
MOD_ANTHROPIC="${MOD_ANTHROPIC:-${ANTHROPIC_MODEL:-claude-sonnet-5-5}}"
# OpenRouter API model
MOD_OPENROUTER="${MOD_OPENROUTER:-${OPENROUTER_MODEL:-moonshotai/kimi-k3.1-pro}}"  #~moonshotai/kimi-latest
# xAI model
MOD_XAI="${MOD_XAI:-${XAI_MODEL:-grok-latest}}"
# DeepSeek model
MOD_DEEPSEEK="${MOD_DEEPSEEK:-${DEEPSEEK_MODEL:-deepseek-flash}}"
# Bash readline mode
READLINEOPT="emacs"  #"vi"
# Stream response
STREAM=1
# Prompter flush with <CTRL-D>
#OPTCTRD=
# Temperature
#OPTT=
# Transcription model temperature
OPTTW=0
# Top_p probability mass (nucleus sampling)
#OPTP=1
# Min_p (dynamic sampling)
#OPT_MINP=
# Maximum response tokens (unset with 0)
OPTMAX=4096  #IPC
OPTMAX_DEF=$OPTMAX
# Model capacity (auto)
#MODMAX=
MODMAX_DEF=16000
# Presence penalty
#OPTA=
# Frequency penalty
#OPTAA=
# Repetition penalty
#OPT_REPEAT=
# Number of responses
#OPTN=
# Keep Alive (seconds, Ollama)
#OPT_KEEPALIVE=
# Seed (integer)
#OPTSEED=
# Set python tiktoken
#OPTTIK=
OPTTIK_ENC="o200k_base"
# TTS voice
OPTZ_VOICE=echo  #alloy, echo, fable, onyx, nova, and shimmer
# TTS voice speed
#OPTZ_SPEED=   #0.25 - 4.0
# TTS out file format
OPTZ_FMT=mp3   #mp3, wav, flac, opus, aac, pcm
# TTS max input chars
#OPTZ_MAX=4096
# Recorder command, e.g. "sox -d"
#REC_CMD=""
# Media player command, e.g. "cvlc"
#PLAY_CMD=""
# Clipboard set command, e.g. "xsel -b", "pbcopy"
#CLIP_CMD=""
# Markdown renderer, e.g. "pygmentize -s -lmd", "glow", "mdless", "mdcat"
#MD_CMD="bat"
# Fold response (wrap at white spaces)
OPTFOLD=1
# Avoid using `dialog'
#NO_DIALOG=
# Inject restart text
#RESTART=""
# Inject   start text
#START=""
#  Chat mode of text cmpls sets "\nQ: " and "\nA:"
# Reasoning effort
# OpenAI: effort -- none, minimal, low, medium, high, xhigh
# Anthropic: {sonnet,opus}-4-6+ -- low, medium, high, or max
# Anthropic: reasoning budget -- tokens
# Gemini: thinking budget -- tokens
#REASON_EFFORT=
# OpenAI model verbosity
#VERBOSITY=""  #low, medium, or high
#Whisper text context max chars
WCONTEXT_MAX=490
# API provider model specs lookup
MODEL_SPECS_DISABLE=0  #-1, 0, or 1
# LiteLLM model specs lookup
LITELLM_MODEL_SPECS_DISABLE=0  #-1, 0, or 1
# Anthropic cache control (5min cache)
ANTHROPICAI_CACHE_CONTROL_DISABLE=1  #0 or 1
# Anthropic cache minimum lifetime (TTL, at 1.25x and 2x the price)
#ANTHROPICAI_CACHE_CONTROL_TTL="5m"  #5m or 1h
# Mistral reasoning control
MISTRALAI_REASONING_CONTROL_DISABLE=1  #-1, 0, or 1
# xAI Grok custom moderation guidelines
XAI_GUIDELINES_DISABLE=1  #0=add, 1=omit
# Keep shared cache files and skip cache cleanup
# (unsafe with concurrent instances)
#LEGACY_CACHE_NAMES=0

# INSTRUCTION
# Chat completions, chat mode only
# INSTRUCTION=""
INSTRUCTION_CHAT_EN="The following is a conversation with an AI assistant. The assistant is helpful, creative, clever, and friendly."
INSTRUCTION_CHAT_PT="A seguinte é uma conversa com um assistente de IA. O assistente é prestativo, criativo, sagaz e amigável."
INSTRUCTION_CHAT_ES="Lo siguiente es una conversación con un asistente de IA. El asistente es servicial, creativo, listo y amigable."
INSTRUCTION_CHAT_IT="La seguente è una conversazione con un assistente AI. L'assistente è utile, creativo, sveglio e amichevole."
INSTRUCTION_CHAT_FR="Ce qui suit est une conversation avec un assistant d'IA. L'assistant est prévenant, créatif, astucieux et amical."
INSTRUCTION_CHAT_DE="Das Folgende ist ein Gespräch mit einem KI-Assistenten. Der Assistent ist hilfsbereit, kreativ, klug und freundlich."
INSTRUCTION_CHAT_RU="Далее приводится разговор с ИИ-ассистентом. Ассистент полезный, креативный, сообразительный и дружелюбный."
INSTRUCTION_CHAT_JA="以下は、AIアシスタントとの会話です。アシスタントは、親切で、創造的で、賢く、そしてフレンドリーです。"
INSTRUCTION_CHAT_ZH="以下是与一位人工智能助手的对话。该助手乐于助人、富有创造力、聪明且友好。"
INSTRUCTION_CHAT_ZH_TW="以下是與一位人工智慧助手的對話。該助手樂於助人、富有創造力、聰明且友善。"
INSTRUCTION_CHAT_HI="निम्न एक एआई सहायक के साथ एक वार्तालाप है। सहायक मददगार, रचनात्मक, चतुर और मित्रवत है।"
# Prepend timestamp to instruction prompt
# Always: 1, Instruction-Chat-Only: 0, Disable: -1
INST_TIME=0

# Awesome-chatgpt-prompts URL
AWEURL="https://raw.githubusercontent.com/f/awesome-chatgpt-prompts/main/prompts.csv"
AWEURLZH="https://raw.githubusercontent.com/PlexPt/awesome-chatgpt-prompts-zh/main/prompts-zh.json"  #prompts-zh-TW.json

# CACHE AND OUTPUT DIRECTORIES
CACHEDIR="${CACHEDIR:-${XDG_CACHE_HOME:-$HOME/.cache}}/chatgptsh"
OUTDIR="${OUTDIR:-${XDG_DOWNLOAD_DIR:-$HOME/Downloads}}"

# Colour palette
# Normal Colours       # Bold                  # Background
Black='\u001b[0;30m'   BBlack='\u001b[1;30m'   On_Black='\u001b[40m'  \
Red='\u001b[0;31m'     BRed='\u001b[1;31m'     On_Red='\u001b[41m'    \
Green='\u001b[0;32m'   BGreen='\u001b[1;32m'   On_Green='\u001b[42m'  \
Yellow='\u001b[0;33m'  BYellow='\u001b[1;33m'  On_Yellow='\u001b[43m' \
Blue='\u001b[0;34m'    BBlue='\u001b[1;34m'    On_Blue='\u001b[44m'   \
Purple='\u001b[0;35m'  BPurple='\u001b[1;35m'  On_Purple='\u001b[45m' \
Cyan='\u001b[0;36m'    BCyan='\u001b[1;36m'    On_Cyan='\u001b[46m'   \
White='\u001b[0;37m'   BWhite='\u001b[1;37m'   On_White='\u001b[47m'  \
Inv='\u001b[0;7m'      Nc='\u001b[m'           Alert=$BWhite$On_Red   \
Bold='\u001b[0;1m';
HISTSIZE=256;

# Load user defaults
((${#CHATGPTRC})) || CHATGPTRC="$HOME/.chatgpt.conf"
[[ -f "${OPTF}${CHATGPTRC}" ]] && . "$CHATGPTRC";

# Set file paths
function set_pathsf {
FILE="${CACHEDIR%/}/chatgpt.json"
FILESTREAM="${CACHEDIR%/}/chatgpt_stream.json"
FILECHAT="${FILECHAT:-${CACHEDIR%/}/chatgpt.tsv}"
FILEWHISPER="${CACHEDIR%/}/whisper.json"
FILEWHISPERLOG="${OUTDIR%/}/whisper_log.txt"
FILETXT="${CACHEDIR%/}/chatgpt.md"
FILEOUT_TTS="${OUTDIR%/}/tts.${OPTZ_FMT:=mp3}"
FILEINW="${CACHEDIR%/}/whisper_in.${REC_FMT:=mp3}"
FILEAWE="${CACHEDIR%/}/awesome-prompts.csv"
FILEFIFO="${CACHEDIR%/}/fifo.buff"
FILEMODEL="${CACHEDIR%/}/models.txt"
FILELITELLM="${CACHEDIR%/}/model_prices_and_context_window.json"
FILESPECS="${CACHEDIR%/}/model_specs.tsv"

FILE_DEF=$FILE
FILESTREAM_DEF=$FILESTREAM
FILEFIFO_DEF=$FILEFIFO
FILETXT_DEF=$FILETXT
FILEINW_DEF=$FILEINW
FILEOUT_TTS_DEF=$FILEOUT_TTS

USRLOG="${OUTDIR%/}/${FILETXT##*/}"
HISTFILE="${CACHEDIR%/}/history_bash"
HISTCONTROL=erasedups:ignoredups
HISTTIMEFORMAT='%F %T '

}
set_pathsf;

# API URL / endpoint
OPENAI_BASE_URL_DEF="https://api.openai.com/v1";
OLLAMA_BASE_URL_DEF="http://localhost:11434";
LOCALAI_BASE_URL_DEF="http://127.0.0.1:8080/v1";
MISTRAL_BASE_URL_DEF="https://api.mistral.ai/v1";
GOOGLE_BASE_URL_DEF="https://generativelanguage.googleapis.com/v1beta";
GROQ_BASE_URL_DEF="https://api.groq.com/openai/v1";
ANTHROPIC_BASE_URL_DEF="https://api.anthropic.com/v1";
OPENROUTER_BASE_URL_DEF="https://openrouter.ai/api/v1";
XAI_BASE_URL_DEF="https://api.x.ai/v1";
DEEPSEEK_BASE_URL_DEF="https://api.deepseek.com/beta";
OPENAI_API_KEY_DEF=$OPENAI_API_KEY;
BASE_URL=$OPENAI_BASE_URL_DEF;

# Def hist, txt chat types
Q_TYPE="\\nQ: "
A_TYPE="\\nA:"
S_TYPE="\\n\\nSYSTEM: "
I_TYPE_STR="[insert]"
I_TYPE="\\[[Ii][Nn][Ss][Ee][Rr][Tt]\\]"

# Globs
SPC="*([$IFS])"
SPC1="*(\\\\[ntrvf]|[$IFS])"
NL=$'\n' BS=$'\b' CR=$'\r' EC=$'\e' TAB=$'\t' BEL=$'\a'

UAG='user-agent: Mozilla/5.0 (Linux; Android 16; Pixel 10) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/154.0.0.0 Mobile Safari/537.36'  #Chrome on Android
PLACEHOLDER='sk-CbCCb0CC0bbbCbb0CCCbC0CbbbCC00bC00bbCbbCbbbCbb0C'

TIME_ISO8601_FMT='%Y-%m-%dT%H:%M:%S%z'
TIME_RFC5322_FMT='%a, %d %b %Y %H:%M:%S %z'
((EXPIRY>0)) || ((EXPIRY= (7*24*60*60) + (RANDOM * (RANDOM%2 ? -1 : 1) ) )) || ((EXPIRY= 7*24*60*60 ))  #stale cache files (secs)

SCRIPT_NAME="${0##*/}"

HELP="Name
	${0##*/} -- Wrapper for ChatGPT / STT / TTS


Synopsis
	${0##*/} [-bb|-c|-cd|-dd|-qq] [opt..] [PROMPT|TEXT_FILE|PDF_FILE]
	${0##*/} -w [opt..] [AUDIO_FILE|.] [LANG] [PROMPT]
	${0##*/} -W [opt..] [AUDIO_FILE|.] [PROMPT-EN]
	${0##*/} -z [OUTFILE|FORMAT|-] [VOICE] [SPEED] [PROMPT]
	${0##*/} -bcdWwz [opt..] -- [PROMPT] -- [stt_arg..] -- [tts_arg..]

	${0##*/} -l [MODEL]
	${0##*/} -TTT [-v] [-m[MODEL|ENCODING]] [INPUT|TEXT_FILE|PDF_FILE]
	${0##*/} -HPP [/HIST_NAME|.]
	${0##*/} -HPw


Description
	Wraps OpenAI's ChatGPT and other LLM API providers.

	Defaults to single-turn native chat completions. Handles multi-turn
	chat, text completions, speech-to-text, and text-to-speech models.

	Positional arguments are read as a single text PROMPT. Text files
	and stdin are appended to the prompt from the command line.

	Users can craft model instructions and reuse them, as well as
	manage and print out chat sessions.

	Speech-to-text (STT, Whisper) and text-to-speech (TTS) endpoints
	are available to use as stand-alone functions or set to work with
	multi-turn chat modes. STT and TTS endpoint functionalities are
	modestly available.


Chat Completion Mode
	Native chat completions in multi-turn mode and interactive history
	support can be set option -c or --chat.

	For multi-turn chat mode via text completions (instruct models),
	set option -cd or --text-chat.

	In chat mode, some options are automatically set to un-lobotomise
	the bot.

	Option -C resumes last history session. To exit on first response,
	set option -E.


Responses API
	The responses endpoint can be accessed with option -b or --responses
	for single-turn mode, and with -bb for multi-turn mode.

	The responses API is a superset of Chat Completions API. Currently,
	we offer limited support for this endpoint.


Text Completion Mode (legacy)
	Option -d initiates a single-turn session of plain text completions.
	Further options (e.g., instructions, temperature, stop sequences)
	must be set explicitly at the command line.

	Text completions in multi-turn mode with history support is set
	with options -dd. Use models as gpt-3.5-turbo-instruct.

	When set as options -cd, or --text-chat, it initiates chat mode
	of pure text completions.


Insert Mode (FIM)
	Set option -qq for multi turn insert mode, and add tag \`[insert]'
	to the prompt at the location to be filled in (instruct models).


Instruction Prompts
	The SYSTEM INSTRUCTION prompt may be set with option -S or via
	envars \`\$INSTRUCTION' and \`\$INSTRUCTION_CHAT'.

	If a plain text or PDF file path is set as the argument to \`-S',
	the text of the file is loaded as the INSTRUCTION.

	To create and reuse a custom prompt, set the prompt name you wish
	as the option argument preceded by a dot (silent load), a single
	comma (one-shot edit), or a double comma (template edit), such as
	\`-S .[prompt_name]' or \`-S ,[prompt_name]'.

	Alternatively, set the first positional argument with the operator
	dot \`.' and the prompt name, such as \`${0##*/} -c .[prompt]'.

	To prepend the current date and time to the instruction prompt,
	set command line option \`--time'.

	For TTS gpt-4o-tts model instructions, set envar \`\$INSTRUCTION_SPEECH'
	or command line option \`-S [instruction]' when invoking the script
	with \`option -z' only (stand-alone TTS mode).

	To control tone and accent of the rendered voice output of chat
	audio models, set a robust \`INSTRUCTION' parameter as usual.


Speech-To-Text (STT, Whisper)
	Option -w transcribes audio to any language, and option -W translates
	audio to English text. Set these options twice to have phrasal-
	level timestamps, options -ww, and -WW. Set thrice for word-level
	timestamps.


Text-To-Speech (TTS)
	Option -z synthesises voice from text (TTS models). Set a voice as
	the first positional parameter (\`alloy', \`echo', \`fable', \`onyx',
	\`nova', or \`shimmer'). Set the second positional parameter as the
	speed (0.25 - 4.0), and, finally the output file name or the format,
	such as \`./new_audio.mp3' (\`mp3', \`wav', \`flac', \`opus', \`aac',
	or \`pcm'); or set \`-' for stdout.

	Groq's Orpheus outputs only in \`wav' and supports specific voices,
	default=daniel.

	Pass options -zv to not play received output in the stand-alone
	TTS-only mode (no chat mode).


Service Providers
	Other service providers can be wrapped by this script. Manually set
	and export environment variable \`\$OPENAI_BASE_URL'. See examples
	under section \`Service Providers' in the project repository docs.


Environment
	BLOCK_USR
	BLOCK_USR_TTS 	Extra options for the request JSON block
			(e.g. \`\"seed\": 33, \"dimensions\": 1024').

	CACHEDIR 	Script cache directory base.

	CHATGPTRC 	Path to the user configuration file.
			Defaults=${CHATGPTRC/"$HOME"/"~"}

	FILECHAT 	Path to a history / session TSV file.

	INSTRUCTION 	Initial instruction message.

	INSTRUCTION_CHAT
			Initial instruction or system message (chat mode).

	INSTRUCTION_SPEECH
			TTS model instruction (gpt-4o-tts).

	LC_ALL
	LANG 		Default instruction language (chat mode).

	MOD_CHAT           MOD_AUDIO         MOD_SPEECH
	MOD_LOCALAI        MOD_OLLAMA        MOD_MISTRAL
	MOD_AUDIO_MISTRAL  MOD_GOOGLE        MOD_GROQ
	MOD_AUDIO_GROQ     MOD_SPEECH_GROQ   MOD_ANTHROPIC
	MOD_OPENROUTER     MOD_XAI           MOD_DEEPSEEK
			Set default model for each endpoint / provider.

	OPENAI_BASE_URL
	OPENAI_URL_PATH Main Base URL setting. LOCALAI and OLLAMA use this.
			Provide the OPENAI_URL_PATH parameter to disable
			endpoint auto-selection.

	[PROVIDER]_BASE_URL
			Base URLs for providers: MISTRAL, GOOGLE, GROQ,
			ANTHROPIC, OPENROUTER, XAI, and DEEPSEEK.

	OPENAI_API_KEY  [PROVIDER]_API_KEY
			Keys for OpenAI, Gemini, Mistral, Groq, Anthropic,
			OpenRouter, xAI, and DeepSeek APIs.

	OUTDIR 		Output directory for received audio / files.

	RESTART
	START           Restart and start sequences. May be set to null.

	VISUAL
	EDITOR 		Text editor for external prompt editing.
			Defaults=\"${VISUAL:-${EDITOR:-vim}}\"

	CLIP_CMD 	Clipboard set command, e.g. \`xsel -b', \`pbcopy'.

	PLAY_CMD 	Audio player command, e.g. \`mpv --no-video --vo=null'.

	REC_CMD 	Audio recorder command, e.g. \`sox -d'.


Keybindings
      Press <CTRL-X CTRL-E> to edit command line in text editor (readline).
      Press <CTRL-J> or <CTRL-V CTRL-J> for newline (readline).
      Press <CTRL-L> to redraw readline buffer (user input) on screen.
      Press <CTRL-C> during cURL requests to interrupt the call.
      Press <CTRL-\\> to terminate the script at any time (QUIT signal),
      or \`Q' in user confirmation menus.
      Press \`?' at prompt menus to list the available option keys.


Notes
	Run concurrent chats with separate history files. Stand-alone calls
	such as -w and -l write to shared cache files and may overlap under
	heavy simultaneous use; set option --tmp for separate working cache.

	Prompt caching may render (havoc) seemingly higher token counts
	recorded in the local session history database due to automatic
	cached system tokens (e.g. xAI reasoning).

	Prompt caching is manually enabled for Anthropic API and models.

	Input sequences \`\\n' and \`\\t' are only treated specially in
	restart, start and stop sequences.

	Image and audio file paths can be set at the end of the prompt with
	multimodal and reasoning models. All models work with PDF, DOC, and
	URL text dumps (see required software). Make sure file paths
	containing spaces are backslash-escaped.

	Online documentation and usage examples:
	<https://gitlab.com/fenixdragao/shellchatgpt>.


Command List
	In chat mode, commands are invoked with either \`!' or \`/' as
	operators. The following modify settings and manage sessions.

   -------   ----------------   -----------------------------------------
   --- Misc Commands ------------------------------------------------
      -S              [PROMPT]  Set (overwrite) or unset system instruction.
      -S:     :       [PROMPT]  Prepend to current \`user' prompt.
     -S::     ::      [PROMPT]  Prepend to system instruction.
     -S:::    :::               Restore previous system instruction.
      -S.     -.       [NAME]   Load and edit custom instruction prompt.
      -S/    !awe      [NAME]   Load and edit awesome prompt (en).
      -S%    !awe-zh   [NAME]   Load and edit awesome prompt (zh).
      -Z      !last             Print last raw JSON or processed response.
      !#      !save   [PROMPT]  Save current prompt to shell history. ‡
       !      !r, !regen        Regenerate last response.
      !!      !rr               Regenerate response, edit prompt first.
      !g:    !!g:     [PROMPT]  Ground with web search, insert results. ‡
      !i      !info   [REGEX]   Info on model and session settings.
     !!i     !!info             Monthly usage stats (OpenAI).
      !j      !jump             Jump to request, append response primer.
     !!j     !!jump             Jump to request, no response priming.
    !cache    -                 Cycle prompt cache 5m/1h/off (Anthropic).
     !cat     -                 Cat prompter (one-shot, ctrl-d). ‡
     !cat     !cat: [TXT|URL|PDF] Cat text or PDF file, dump URL.
     !clot   !!clot             Flood TTY with patterns (visual separator).
    !dialog   -                 Toggle the \`dialog' interface.
     !img     !media [FILE|URL] Add image, media, or URL to prompt.
     !md      !markdown [SOFTW] Toggle markdown support in response.
    !!md     !!markdown [SOFTW] Render last response in markdown.
     !rep     !replay           Replay last TTS audio response.
     !res     !resubmit         Resubmit last STT recorded audio input.
      !p      !pick  [PROMPT]   File picker, appends filepath to prompt. ‡
     !pdf     !pdf:    [FILE]   Dump PDF text.
    !photo   !!photo   [INDEX]  Take a photo, camera index (Termux). ‡
     !sh      !shell    [CMD]   Run shell cmd, edit stdout (make request). ‡
     !sh:     !shell:   [CMD]   Same as !sh, insert into current prompt.
    !!sh     !!shell    [CMD]   Run interactive shell cmd and return.
     !time    !date             Add timestamp to the start of user prompt. ‡
     !url     !url:     [URL]   Dump URL text or YouTube transcript.
   --- Script Settings and UX ---------------------------------------
    !fold     !wrap             Toggle response wrapping.
      -F      !conf             Runtime configuration form TUI.
      -g      !stream           Toggle response streaming.
      -h      !help   [REGEX]   Print help, optionally set regex.
      -l      !models  [NAME]   List language models or model details.
      -o      !clip             Copy responses to clipboard.
      -u      !multi            Toggle multiline, ctrl-d flush.
      -uu    !!multi            Multiline, one-shot, ctrl-d flush.
      -U      -UU               Toggle cat prompter or set one-shot.
      -V      !debug            Dump raw request block and confirm.
      -v      -                 Toggle interface verbose modes.
      -x      !ed               Toggle text editor interface.
      -xx    !!ed               Single-shot text editor.
      -y      !tik              Toggle python tiktoken use.
      !q      !quit             Exit. Bye.
   --- Model Settings -----------------------------------------------
     !Nill    -Nill             Unset max response tokens (chat cmpls).
      !NUM    -M        [NUM]   Max response tokens.
     !!NUM    -N        [NUM]   Model token capacity.
      -NN     -NNN              Auto-set model capacity / update cache.
      -a      !pre    [[-]VAL]  Presence penalty.
      -A      !freq   [[-]VAL]  Frequency penalty.
      -b      !responses [MOD]  Responses API request (experimental).
      -j      !seed     [NUM]   Seed number (integer).
      -K      !topk     [NUM]   Top_k.
      -m      !mod      [MOD]   Model by name or pick from list.
      -n      !results  [NUM]   Number of results.
      -p      !topp     [VAL]   Top_p.
      -r      !restart  [SEQ]   Restart sequence.
      -R      !start    [SEQ]   Start sequence.
      -s      !stop     [SEQ]   One stop sequence.
      -t      !temp     [VAL]   Temperature.
      -w      !rec     [ARGS]   Toggle voice-in chat mode (STT, Whisper).
      -z      !tts     [ARGS]   Toggle TTS chat mode (speech out).
     !blk     !block   [ARGS]   Set and add options to JSON request.
    !effort   -        [MODE]   Mode: xhigh, high, medium, low, minimal, none.
    !think    -         [NUM]   Budget: token value (Anthropic/Google).
     !ka      !keep-alive [NUM] Set duration of model load in memory.
    !minp     -         [VAL]   Min_p.
    !repeat   -         [VAL]   Repetition penalty.
    !verb     !verbosity [MODE] Model verbosity (high, medium, or low).
    !vision   !audio            Toggle model multimodality type.
   --- Session Management -------------------------------------------
      -C      -                 Continue current session, see !break.
      -H      !hist     [NUM]   Edit raw history file in editor or
                                print last n history entries.
      -P      -HH, !print       Print session history (see also !last).
      -L      !log  [FILEPATH]  Save to log file (pretty-print).
      !c      !copy [SRC_HIST] [DEST_HIST]
                                Copy session from source to destination.
      !f      !fork [DEST_HIST] Fork current session, continue from destination.
      !k      !kill     [NUM]   Comment out n last entries in hist file.
     !!k     !!kill  [[0]NUM]   Dry-run of command !kill.
      !s      !session [HIST]   Change to, search for, or create hist file.
     !!s     !!session [HIST]   Same as !session, break session.
      !u      !unkill   [NUM]   Uncomment n last entries in hist file.
     !!u     !!unkill [[0]NUM]  Dry-run of command !unkill.
     !br      !break, !new      Start new session (session break).
     !ls      !list    [GLOB]   List session/history files with glob in name;
                                Files: \`.'; Prompts: \`pr'; Awesome: \`awe'.
    !grep    !!grep   [REGEX]   Search sessions and copy to tail; dead lines.
     !tmp    !!tmp              Fork session to a temporary cache.
   -------   ----------------   -----------------------------------------

      : Commands with colons add their output to the current prompt buffer.

      ‡ Double daggers indicate end-of-prompt commands when preceded by space.

      Examples
        \`/temp 0.7',  \`!modgpt-4',  \`-p 0.2',  \`[PROMPT] /pick',
	\`[PROMPT] /sh',  \`Translate this to French /sh'

      To unset eligible runtime options, provide the argument of \`-0'
	\`/temp -0', \`!min-p -0',  \`-p -0'


      Session Commands
      On script invocation, when the first positional argument starts with
      the command operator \`/', the command \`/session [HIST_NAME]' is
      assumed. This changes to or creates a history file (with -bcdCPP).

      To change to a specific history file, run \`/session [HIST_NAME]',
      or simply \`/[HIST_NAME]' at script invocation.

      In order to resume an old session, execute command \`sub' or the
      alias \`/.'. On script invocation, resuming is aliased to \`.'
      when a dot is set as the first positional parameter.


      Interactive Use
      To regenerate a response, type in the command \`!regen' or a single
      exclamation mark or forward slash in the new empty prompt. In order
      to edit the prompt before the request, try \`!!' (or \`//').

      Any \`!CMD' not matching a chat command is executed by the shell
      as shortcut for \`!sh CMD' and the output appended to the prompt.
      Conversely, \`!!sh CMD' does not append the command dump. This
      feature is activated with the exclamation mark operator only.


Options
	Miscellaneous Settings
	--api-key  [KEY]
		The API key to use (OpenAI only).
	--cache-enable
		Enable Anthropic prompt caching (TTL 5m).
	--cache-disable
		Disable upstream prompt caching for Anthropic API (default).
	--fold (defaults), --no-fold
		Set or unset response folding (wrap at white spaces).
	-h, --help
		Print this help page.
	--info  Print OpenAI usage status (envar \`\$OPENAI_ADMIN_KEY').
	-k, --no-colour, --no-color
		Disable colour output. Def=auto.
	-l, --list-models  [MOD]
		List models or print details of MODEL.
	-L, --log   [FILEPATH]
		Log file. FILEPATH is required.
	--md, --markdown, --markdown=[SOFTWARE]
		Enable markdown rendering in response. Software is optional:
		\`bat', \`pygmentize', \`glow', \`mdcat', or \`mdless'.
	--no-md, --no-markdown
		Disable markdown rendering.
	-o, --clipboard
		Copy response to clipboard.
	-v, -vv
		Less interface verbosity. With -bcdwv, sleep after response.
		With -bcdwzvv, stop recording voice input on silence and
		play TTS response right away. May be set multiple times.
	-V  	Dump raw request block to stderr (debug).
	--version
		Print script version.
	-y, --tik
		Tiktoken for token count (cmpls/chat).
	-Y, --no-tik  (defaults)
		Unset tiktoken use (cmpls/chat).
	-Z, -ZZ, -ZZZ, --last
		Dump last response: this chat (-Z), shared (-ZZ), raw stream (-ZZZ).

	Service Providers
	--anthropic
		Anthropic integration (cmpls/chat). See --think.
	--deepseek
		DeepSeek API integration (cmpls/chat).
	--google
		Google Gemini integration (cmpls/chat).
	--groq  Groq AI integration (chat).
	--localai
		LocalAI integration (cmpls/chat).
	--mistral
		Mistral AI integration (chat).
	--openrouter
		OpenRouter API integration (cmpls/chat).
	--openai
		Reset service integrations.
	-O, --ollama
		Ollama server integration (cmpls/chat).
	--xai 	xAI's Grok integration (cmpls/chat).

	Configuration File
	-f, --no-conf
		Ignore user configuration file.
	-F 	Edit configuration file, if it exists.
		\$CHATGPTRC=${CHATGPTRC/"$HOME"/"~"}.
	-FF 	Dump template configuration file to stdout.

	Sessions and History Files
	-H, --hist  [/HIST_NAME]
		Edit history file with text editor or pipe to stdout.
		A hist file name can be optionally set as argument.
	-P, -PP, --print  [/HIST_NAME]    (aliases to -HH and -HHH)
		Print out last history session. Set twice to print
		commented out entries, too. Heeds -bcdrR.
	--tmp 	Temporary cache (defaults to \`\$CACHEDIR' or \`\$TMPDIR').

	Input Modes
	-u, --multiline
		Toggle multiline prompter, <CTRL-D> flush.
	-U, --cat
		Cat prompter, <CTRL-D> flush.
	-x, -xx, --editor
		Edit prompt in text editor. Set twice for single-shot.
		Options -eex to edit last text buffer from cache.

	Model Settings
	-Nill
		Unset model max response tokens (chat cmpls only).
	-NUM
	-M, --max  [NUM[-NUM]]
		Maximum number of \`response tokens'. Def=$OPTMAX.
		A second number in the argument sets model capacity.
	-N, --modmax    [NUM]
		Model capacity token value. Def=auto, Fallback=${MODMAX_DEF}.
		Set -Nn to disable using model specs.
		Set -NN to force use provider or LiteLLM model specs.
		Set -NNN to update provider and LiteLLM cached model specs.
	-a, --presence-penalty   [[-]VAL]
		Presence penalty  (cmpls/chat, -2.0 - 2.0).
	-A, --frequency-penalty  [[-]VAL]
		Frequency penalty (cmpls/chat, -2.0 - 2.0).
	--effort  [ xhigh | high | medium | low | minimal | none ]  (OpenAI)
	          [ max | high | medium | low ]  (Anthropic {sonnet,opus}-4-6+)
	--think   [ token_num ]                  (Anthropic/Google)
		Amount of effort in reasoning models.
		These flags can be used interchangeably.
	--format  [ mp3 | wav | flac | opus | aac | pcm | mulaw | ogg ]
		TTS output format. Def=mp3.
	-j, --seed  [NUM]
		Seed for deterministic sampling (integer).
	-K, --top-k     [NUM]
		Top_k value (local-ai, ollama, google).
	--keep-alive, --ka [NUM]
		How long the model will stay loaded into memory (Ollama).
	-m, --model     [MOD]
		Language MODEL name or set it as \`.' to pick
		from the list. Def=$MOD, $MOD_CHAT.
	--min-p         [VAL]
		Min_p value, dynamic sampling (cmpls/chat, 0.0 - 1.0).
	--multimodal, --vision, --audio
		Model multimodal mode.
	-n, --results   [NUM]
		Number of results. Def=${OPTN:-unset}.
	-p, --top-p     [VAL]
		Top_p value, nucleus sampling (cmpls/chat, 0.0 - 1.0).
	--repetition-penalty  [VAL]
		Repetition penalty (cmpls/chat, around 1.0).
	-r, --restart   [SEQ]
		Restart sequence string (cmpls).
	-R, --start     [SEQ]
		Start sequence string (cmpls).
	-s, --stop      [SEQ]
		Stop sequences, up to 4. Def=\"<|endoftext|>\".
	-S, --instruction  [INSTRUCTION|FILE]
		Set an instruction prompt. It may be a text file.
	--time, --no-time, --date, --no-date
		Prepend current date and time to the instruction prompt.
	-t, --temperature  [VAL]
		Temperature value (cmpls/chat/stt),
		Def=${OPTT:-0} (0.0 - 2.0), STT=${OPTTW:-0} (0.0 - 1.0).
	--no-truncation
		Unset context truncation parameter (Responses API).
	--no-verbosity
	--verbosity, --verb  [ high | medium | low ]
		Model response verbosity level (OpenAI).
	--voice   [ alloy | fable | onyx | nova | shimmer ]
		  [ ash | ballad | coral | sage | verse ]
		  Groq's Orpheus:
		  [ autumn | diana | hannah | austin | troy ]
		TTS voice name (OpenAI, Groq). Def=echo, daniel.

	Interface Modes
	-b, -bb, --responses
		Responses API calls. May be used with option -c.
		Set twice for multi-turn sessions.
	-c, -cc, --chat
		Chat mode in native chat completions (used with -wzvv).
	-cd, --text-chat
		Chat mode in pure text completions (used with -wzvv).
	-C, --continue, --resume
		Continue from (resume) last session (cmpls/chat).
	-d, --text
		Single-turn session of plain text completions.
	-dd 	Same as -d, multi-turn and history support.
	-e, --edit
		Edit the first input before request. (cmpls/chat).
		With options -eex, edit the last text editor buffer.
	-E, -EE, --exit
		Exit on first run (even with -bcd).
	-g, --stream  (defaults)
		Response streaming.
	-G, --no-stream
		Unset response streaming.
	-q, -qq, --insert
		Insert text mode. Use \`[insert]' tag within the prompt.
		Set twice for multi-turn (\`instruct', Mistral \`code' models).
	-S .[PROMPT_NAME],  -.[PROMPT_NAME]
	-S ,[PROMPT_NAME],  -,[PROMPT_NAME]
		Load, search for, or create custom prompt.
		Set -S\`.[prompt]' to load prompt silently.
		Set -S\`,[prompt]' to single-shot edit prompt.
		Set -S\`,,[prompt]' to edit the prompt template.
		Set -S\`.?' to list all prompt template files.
	-S, --awesome  /[AWESOME_PROMPT_NAME]
	-S, --awesome-zh  %[AWESOME_PROMPT_NAME_ZH]
		Set or search an awesome-chatgpt-prompt(-zh).
		Set \`//' or \`%%' to refresh cache.
	-T, -TT, -TTT, --tiktoken
		Count input tokens with Tiktoken. Set twice to print
		tokens, thrice to available encodings. Set the model
		or encoding with option -m. It heeds options -bcdm.
	-w, --transcribe  [AUD] [LANG] [PROMPT]
		Transcribe audio file into text (whisper models, STT).
		LANG is optional. A prompt that matches the audio language
		is optional. Set twice to phrase or thrice for word-level
		timestamps (-www). With -vv, stop voice recorder on silence.
	-W, --translate   [AUD] [PROMPT-EN]
		Translate audio file into English text (whisper models).
		Set twice to phrase or thrice for word-level timestamps (-WWW).
	-z, --tts   [OUTFILE|FORMAT|-] [VOICE] [SPEED] [PROMPT]
		Synthesise speech from text prompt, set -v to not play."

ENDPOINTS=(
	/completions               #0
	/moderations               #1
	/edits                     #2  -> chat/completions [openai]
	/images/generations        #3  -> dropped [v123]
	/images/variations         #4  -> dropped [v123]
	/embeddings                #5  -> dropped [v123]
	/chat/completions          #6
	/audio/transcriptions      #7
	/audio/translations        #8
	/images/edits              #9  -> dropped [v123]
	/audio/speech              #10
	/models                    #11
	/responses                 #12
	/organization              #13
	/videos                    #14
)
#https://platform.openai.com/docs/{deprecations/,models/,model-index-for-researchers/}
#https://help.openai.com/en/articles/{6779149,6643408}

#set model endpoint based on its name
function set_model_epnf
{
	unset OPTEMBED TKN_ADJ MULTIMODAL
	#undo auto-set by a previous exclusive model
	((RESPONSES_AUTO)) && RESPONSES_API= RESPONSES_AUTO=;

	typeset -l model; model=${1##*/};
	model=${model%%:@(free|batch|thinking|reasoning)};
	set -- "${model##@(ft:|[~])}"; model=;

	#responses-api exclusive models
	if ((OPENAI)) && case "$1" in
		o[1-9]*-pro*|*-deep-research*|computer-use*|codex-mini*|codex*)
			:;;
		*) 	((RESPONSES_API));
			;;
		esac
	then
		((RESPONSES_API)) || RESPONSES_AUTO=1;
		EPN=12 OPTCMPL= RESPONSES_API=1;
		((OPTC)) && OPTC=2;
		((TKN_ADJ=3+1));
		[[ -n $OPTMM ]] || ((OPTMAX>1024*5)) || OPTMAX_NILL=1;
		return 0;
	fi

	case "$1" in
		tts-*|*-tts-*|*-tts) 	EPN=10;;
		*whisper*|*transcribe*|*transcription*|stt-*|*-stt-*|*-stt|\
		*voxtral-mini${OPTC}${OPTCMPL}${MTURN}*)  #K#
			((OPTWW)) && EPN=8 || EPN=7;;
		code-*) 	EPN=0;;
		text-*|*turbo-instruct*|*davinci*|*babbage*|ada|*moderation*)
			set_modalf "$1";
			case "$1" in
				*moderation*) 	EPN=1 OPTEMBED=1;;
				*) 		EPN=0;;
			esac;;
		gpt-[5-9]*|o[1-9]*|chatgpt-*|gpt-[4-9]*|gpt-3.5*|gpt-*|*turbo*|*vision*|*audio*|*voxtral*)
			set_modalf "$1";
			EPN=6 OPTCMPL=;
			((OPTC)) && OPTC=2
			#set token adjustment per message
			case "$1" in
				gpt-3.5-turbo-0301) 	((TKN_ADJ=4+1));;
				gpt-3.5-turbo*|gpt-4*|*) 	((TKN_ADJ=3+1));;
			esac #https://github.com/openai/openai-cookbook/blob/main/examples/How_to_count_tokens_with_tiktoken.ipynb
			#also: <https://tiktokenizer.vercel.app/>
				;;
		*) 		#fallback
			if ((OPTZ && !(MTURN+CHAT_ENV) ))
			then 	OPTCMPL= OPTC= EPN=10;
			elif ((OPTW && !(MTURN+CHAT_ENV) ))
			then 	OPTCMPL= OPTC= EPN=7;
			elif ((OPTCMPL || OPTSUFFIX))
			then 	set_modalf "$1";
				OPTC= EPN=0;
			elif ((OPTC>1 || GROQAI || MISTRALAI || GOOGLEAI || OPENROUTER ||XAI || DEEPSEEK || (ANTHROPICAI && STURN) ))
			then 	set_modalf "$1";
				OPTCMPL= EPN=6;
			elif ((OPTC))
			then 	set_modalf "$1";
				OPTCMPL= EPN=0;
			else 	set_modalf "$1";
				EPN=0;  #defaults
			fi;

			#enable vision features generically (2006)
			((EPN!=6 && EPN!=12)) || ((MULTIMODAL)) || MULTIMODAL=1;
			return 1;;
	esac
}

#set ``model capacity''
function model_capf
{
	typeset -l model;
	model=${1##*[/]} model=${model##@(ft:|[~])};
	model=${model%%:@(free|batch|thinking|reasoning)};

	if [[ $EPN != @(0|6|12) ]] ||  #only text models
		(( (OPTW || OPTZ) && !MTURN && !CHAT_ENV ))
	then 	: "${MODMAX:=$MODMAX_DEF}";
		return 0;
	fi

	#force use litellm model specs, opt -N N[NN]
 	((MODEL_SPECS_DISABLE<0 || LITELLM_MODEL_SPECS_DISABLE<0)) && model="";

	case "${model}" in
		open-codestral-mamba*|codestral-mamba*|ai21-jamba-1.5*|\
		ai21-jamba-instruct|*-256k*|grok-code*|*kimi-k[12]*)
			MODMAX=256000;;
		open-mixtral-8x22b|text-davinci-002-render-sha|*-64k*)
			MODMAX=64000;;
		compound-beta*|gemma2-9b-it|llama-guard*|jais-30b-chat|\
		llama-3-*-instruct|hermes-2-pro-llama*|l3*) MODMAX=8192;;
		meta-llama-3-70b-instruct|meta-llama-3-8b-instruct|\
		code-davinci-00[2-9]*|*-8k*)
			MODMAX=8001;;
		*llama-3-8b-instruct|*llama-3-70b-instruct|*gemma-2-9b-it|\
		*hermes-2-pro-llama-3-8b|llama3*|grok-vision-beta)
			MODMAX=8191;;  #8192
		aqa) MODMAX=7168;;
		davinci|curie|babbage|ada) MODMAX=2049;;
		learnlm-2.0-flash*|gemini-exp*|gemini-*|*kimi-k[34]*|*kimi-latest|gpt-5.[6-9]*|*ox-alpha*)  #*#
			MODMAX=1048576;;  #2097152
		qwen-2.5-*-instruct|qwen2.5-*-instruct|glm-*-0414|glm-z1-rumination-32b-0414|\
		learnlm-1.5-pro*|*qwen-2.5-72b-instruct|*-32k*) MODMAX=32000;;
		*l3-70b-euryale-v2.1|*l31-70b-euryale-v2.2|*dolphin-mixtral-8x22b)
			MODMAX=16000;;
		*llama-3.1-8b-instruct|davinci-00[2-9]|babbage-00[2-9]|gpt-3.5*16k*|\
		phi-4|*turbo*16k*|gpt-3.5-turbo-1106|*-16k*)
			MODMAX=16384;;
		*llama-3.1-70b-instruct|*mistral-7b-instruct|*wizardlm-2-7b|*qwen-2-7*b-instruct*|\
		gpt-4*32k*|*32k|mistral-small|*mathstral*|*moderation*|grok-2-vision*|\
		gemma-3-[14]*|phi-4-reasoning|*voxtral-mini*|*voxtral-small*)
			MODMAX=32768;;
		gpt-[5].1*) ((MOD_REASON || ${REASON_EFFORT:+1}0)) && MODMAX=196000 || MODMAX=400000;;
		gpt-[5]*) MODMAX=400000;;  #*#
		grok-4.20*) MODMAX=2000000;;
		gpt-[6-9]*|deepseek-v[4-9]*|deepseek-flash|grok-[4-9][.-]*|grok-latest) MODMAX=1000000;;  #*#
		gpt-[4-9].[1-9]*|gpt-[5-9][!.a-z]*) MODMAX=1047576;;  #*#
		o1-*preview*|o1-*mini*|gpt-[4-9].[1-9]*|gpt-[4-9][a-z]*|chatgpt-*|gpt-[5-9]*|\
		gpt-4-*preview*|gpt-4-vision*|gpt-4-turbo|gpt-4-turbo-202[4-9]-*|gpt-4-1106*|\
		mistral-3b*|open-mistral-nemo*|*mistral-nemo*|*mistral-large*|\
		phi-3.5-mini-instruct|phi-3.5-moe-instruct|phi-3.5-vision-instruct|\
		*llama-[3-9].[1-9]*|*llama[4-9]-*|*llama[4-9]*|*ministral*|*pixtral*|\
		phi-4-mini*|phi-4-multimodal*|mai-ds-r1|qwen3-[48]b-fp8|\
		gpt-oss*|deepseek*|*-128k*)  #*#
			MODMAX=128000;;
		*-turbo*|*davinci*|openhermes-2.5-mistral-7b|openchat-7b|\
		phi-3-*4k-instruct|allam-2-7b|chat-bison-001|*-4k*) MODMAX=4096;;
		*llama-3.1-405b-instruct|cohere-command-r*|grok*|grok-beta|\
		devstral-small*|cohere-command-*|phi-3.5-*|phi-3-*instruct|\
		qwen-qwq-32b|grok-2-1212|grok-2*|gemma-3-27b*|gemma-*)  #*#
			MODMAX=131072;;
		claude*-[3-9]*|claude*-2.1*|claude-*latest|claude-*[fm][ay][bt][lh][eo]*|o[1-9]*|codex-mini*|codex*)  #*#
			MODMAX=200000;  #204800
			((ANTHROPICAI)) && [[ $model = *claude-sonnet-[4-9]* || $model = *claude-opus-[5-9]* || $model = *claude-opus-4-[6-9]* ]] && MODMAX=1000000;;  #T#
		claude*-2.0*|claude-instant*)
			MODMAX=100000;;
		*openchat-7b|*mythomax-l2-13b|*airoboros-l2-70b|*lzlv_70b|*nous-hermes-llama2-13b|\
		*openhermes-2.5-mistral-7b|*midnight-rose-70b|\
		gpt-4*|*-bison*|*-unicorn|*wizardlm-2-8x22b)
			MODMAX=65535;;
		*mi[sx]tral*|*codestral*) MODMAX=32768;;
		qwen2.5-vl-72b-instruct) MODMAX=96000;;
		magistral-small*|magistral-medium*|magistral*|\
		qwen3-*-a*-fp8|qwen3-32b-fp8) MODMAX=40960;;  #*#
		#fallback
		''|*)
			if ((MODEL_SPECS_DISABLE>0 && LITELLM_MODEL_SPECS_DISABLE>0)) ||
				! MODMAX=$(get_model_context_limit "${1}")
			then
				[[ $MODMAX = $MODMAX_DEF ]] ||
				_warmsgf "Please set model capacity manually with \`--modmax [NUM]' or \`-N [NUM]'!" >&2;

				MODMAX=$MODMAX_DEF;  #16000
			fi;
		;;
	esac
}

# File modification epoch time
function get_file_mtime
{
	typeset file ts
	file="$1" ts=""
	[[ -f "$file" ]] || return 1

	# GNU stat or BSD stat
	if ts=$(stat -c %Y "$file" 2>/dev/null) ||
		ts=$(stat -f %m "$file" 2>/dev/null)
	then 	:
	elif command -v perl >/dev/null 2>&1
	then 	ts=$(perl -e 'print((stat shift)[9])' "$file")
	elif command -v python3 >/dev/null 2>&1
	then 	ts=$(python3 -c 'import os,sys;print(int(os.path.getmtime(sys.argv[1])))' "$file")
	else 	ts=0
	fi
	echo "${ts:-0}"
}

# Redownload stale LiteLLM json resource
function update_litellm_specs
{
	typeset cache_file="$1"
	typeset now ts url tmp
	now=$(timef)
	ts=$(get_file_mtime "$cache_file")
	tmp="${cache_file}.tmp.$$.${BASHPID:-$$}"
	url="https://raw.githubusercontent.com/BerriAI/litellm/refs/heads/main/model_prices_and_context_window.json"

	if [[ ! -s "$cache_file" ]] || (( now - ts > EXPIRY ))
	then 	_warmsgf "Updating LiteLLM model specs cache..." >&2

		curl -sfSL --compressed --connect-timeout 5 --max-time 16 "$url" -o "$tmp" &&
		[[ -s "$tmp" ]] && mv -f -- "$tmp" "${cache_file}" || {
			[[ ! -f "$tmp" ]] || rm -- "$tmp";
			return 1;
		}
	fi
}

get_model_context_limit_helper()
{
 	((MODEL_SPECS_DISABLE<1)) || return;
 	((MODEL_SPECS_DISABLE<=0 && LITELLM_MODEL_SPECS_DISABLE>=0)) || return;
	set -f;

	if [[ -s "$FILESPECS" ]] &&
		t=( $(grep -F -i -e "${1}"$'\t'"${2}"$'\t' -- "$FILESPECS" | sed -n '$ p') ) && ((${#t[@]}))
	then
		tkn=${t[${#t[@]}-1]};
		skip_rec=1;
		set +f; :;
	else
		set +f;
		! :;
	fi
}

#select model capacity automagically
function get_model_context_limit
{
	typeset FILE="${FILE%.*}.$$.${BASHPID:-$$}.${FILE##*.}"  #caught by cleanupf()
	typeset model modeld skip_rec skip_get provider tkn OPTL
	typeset -a t; model=$1 OPTL=1;

	((${#model})) || return;
	[[ -d "$CACHEDIR" ]] || mkdir -p -- "$CACHEDIR" || return;

	# Determine provider prefix
	if ((OPENAI))
	then 	provider="openai"
		skip_get=1
		false                 #model specs not provided
	elif ((MISTRALAI))  #mistralai
	then 	provider="mistral"    #max_context_length
	elif ((GROQAI))
	then 	provider="groq"       #context_window,context_length
	elif ((GOOGLEAI))   #google, vertex_ai
	then 	provider="gemini"     #inputTokenLimit
	elif ((XAI))
	then 	provider="xai"        #long_context_threshold
	elif ((ANTHROPICAI))
	then 	provider="anthropic"  #max_input_tokens
	elif ((OPENROUTER))
	then 	provider="openrouter" #context_length
	elif ((DEEPSEEK))
	then 	provider="deepseek"
		skip_get=1
		false
	else 	provider="other"
		skip_get=1
		false
	fi;

 	((MODEL_SPECS_DISABLE>0)) ||
 	((MODEL_SPECS_DISABLE>=0 && LITELLM_MODEL_SPECS_DISABLE<0)) ||
	get_model_context_limit_helper "${provider}" "${model}" || ((skip_get)) ||
	tkn=$(list_modelsf "$model" 2>/dev/null | jq -e -r '(.max_input_tokens//.input_tokens)//(.long_context_threshold//.context_threshold)//(.context_window)//((.top_provider.context_length)//.context_length)//(.max_context_length)//(.inputTokenLimit)//empty')
	[[ ! -f "$FILE" ]] || rm -- "$FILE";

	#fallback
	if ((LITELLM_MODEL_SPECS_DISABLE<=0)) &&
	{ 	((!${#tkn})) || [[ $tkn = *[!0-9]* ]] ;}
	then
		model=${1##@(ft:|[~])};
		model=${model%%:@(free|batch|thinking|reasoning)};
		modeld=${model##*[/~]} modeld=${modeld##@(ft:|[~])};

		# Ensure cache freshness (1 week = 604800s)
		update_litellm_specs "$FILELITELLM";
		[[ -s "$FILELITELLM" ]] || return 1;

		tkn=$(jq -er --arg prov "$provider" --arg mod "$model" --arg modd "$modeld" '
  def tok:
    .max_input_tokens // .max_tokens;

  def find_match(term; prov; lc):
    if term == "" then
      empty
    else
      # 1. Exact Match: "provider/model"
      (if prov != "" then
         lc[prov + "/" + term] | tok
       else empty end),

      # 2. Fuzzy Match: key contains "provider/model"
      (if prov != "" then
         lc | to_entries[]
            | select(.key | contains(prov + "/" + term))
            | .value | tok
       else empty end),

      # 3. Fuzzy Match: key contains both provider and model
      (if prov != "" then
         lc | to_entries[]
            | select(
                (.key | contains(prov)) and
                (.key | contains(term))
              )
            | .value | tok
       else empty end),

      # 4. Exact Match: "model"
      (lc[term] | tok),

      # 5. Suffix Match: key ends with "/model"
      (lc | to_entries[]
          | select(.key | endswith("/" + term))
          | .value | tok),

      # 6. Loose Match: key contains model name
      (lc | to_entries[]
          | select(.key | contains(term))
          | .value | tok)
    end;

  ($prov | ascii_downcase) as $prov |
  ($mod  | ascii_downcase) as $mod |
  ($modd | ascii_downcase) as $modd |
  (with_entries(.key |= ascii_downcase)) as $lc |

  first(
    (
      find_match($mod; $prov; $lc),
      (if $modd != $mod then
         find_match($modd; $prov; $lc)
       else empty end)
    )
    | select(type == "number")
    | select(. > 0)
  ) // empty
' "$FILELITELLM" 2>/dev/null)

		#skip_rec=1;
	fi

	#only last entry for the record file
	[[ $tkn = *$'\n'?* ]] && tkn=${tkn##${tkn%$'\n'*}$'\n'};

	if [[ -n "$tkn" && "$tkn" != *[!0-9]* && "$tkn" -gt 0 ]]
	then
		printf '%d\n' "$tkn" || skip_rec=1;

		((skip_rec)) ||
		printf '%s\t%s\t%d\n' "$provider" "${1:-$model}" "$tkn" >>"$FILESPECS";

		return 0
	else 	return 1
	fi
}

#publish one complete file at its common path
function cache_copyf
{
	typeset ret=$?; typeset tmp;
	[[ -n "$1" && -n "$2" && -f "$1" ]] || return ${ret:-0};
	[[ ! "$1" -ef "$2" ]] || return ${ret:-0};
	[[ -s "$1" ]] || return ${ret:-0};

	tmp=$(mktemp "${2}.tmp.$$.XXXXXX") || tmp="${2}.tmp.$$.${BASHPID:-$$}.${RANDOM:0:5}";

	cp -f -- "$1" "$tmp" && mv -f -- "$tmp" "$2" || rm -f -- "$tmp";

	return ${ret:-0};
}

#make cmpls request
function __promptf
{
	((MISTRALAI)) || typeset MISTRAL_API_KEY
	#improve grok cached token hit chance
	((XAI)) && ((${#UUID})) && set -- "$@" -H "x-grok-conv-id: $UUID";

	if curl "$@" ${FAIL} -L "${BASE_URL}${ENDPOINTS[EPN]}" \
		-X POST \
		-H "Content-Type: application/json" \
		-H "Authorization: Bearer ${MISTRAL_API_KEY:-$OPENAI_API_KEY}" \
		-d "$BLOCK";
	then 	[[ \ $*\  = *\ -s\ * ]] || _clr_lineupf;
	else 	return $?;  #E#
	fi
}

function _promptf
{
	typeset str ret
	json_minif;

	if ((STREAM))
	then 	set -- -s "$@" -S --no-buffer;
		: >"$FILE"  #clear buffer asap

		if ((OPTC))
		then 	str='"text"'; ((GOOGLEAI)) ||
			if ((EPN==0)) && ((OLLAMA))
			then 	str='"response"';
			elif ((EPN==6||EPN==12))
			then 	str='"content"';
			fi;
		fi

		if ((GOOGLEAI))
		then 	__promptf "$@" | { tee -- "$FILESTREAM" "$FILE" || cat ;}
		else
			__promptf "$@" | { tee -- "$FILESTREAM" || cat ;} |
			if ((ANTHROPICAI))
			then 	sed -n -e 's/^[[:space:]]*//' \
				-e 's/^[[:space:]]*[Dd][Aa][Tt][Aa]:[[:space:]]*//p' \
				-e '/^[[:space:]]*\[[A-Za-z_][A-Za-z_]*\]/d' \
				-e '/^[[:space:]]*:/d' \
				-e '/^[[:space:]]*$/d';
			else 	sed -e 's/^[[:space:]]*//' \
				-e 's/^[[:space:]]*[Dd][Aa][Tt][Aa]:[[:space:]]*//' \
				-e '/^[[:space:]]*[A-Za-z_][A-Za-z_]*:/d' \
				-e '/^[[:space:]]*\[[A-Za-z_][A-Za-z_]*\]/d' \
				-e '/^[[:space:]]*:/d' \
				-e '/^[[:space:]]*$/d';
			fi |
			if ((OPTC))
			then 	sed -e "1s/${str}:[[:space:]]*\"[[:space:]]*/${str}: \"/" | tee -- "$FILE";
			else 	tee -- "$FILE";
			fi;

		fi; ret=$?;  #preserve HTTP error body:
		((ret && ret!=22)) || cache_copyf "$FILESTREAM" "$FILESTREAM_DEF";
	else
		{ test_cmplsf || ((OPTV>1)) ;} && set -- -s "$@"
		set -- -\# "$@" -o "$FILE"
		: >"$FILE";
		__promptf "$@"; ret=$?;
	fi

	cache_copyf "$FILE" "$FILE_DEF";
	return ${ret:-0};
}

function promptf
{
	typeset pid ret

	if ((OPTVV))
	then 	block_printf || {
		  ((REGEN)) && cmdmsgf 'Regenerate' "OFF";
		  REPLY=${REPLY_CMD:-$REPLY} REGEN= JUMP= PSKIP=;
		  REPLY_CMD_DUMP= SKIP_SH_HIST= WSKIP= XSKIP= SKIP=;  #E#
		  return 200 ;}
	fi

	#update COLUMNS before forking
	"${WINSIZE_REFRESH_CMD:-:}";

	if ((STREAM))
	then
		trap '-' INT;
		: >"$FILEFIFO"; RET_APRF=;
		#colorise response
		if test_cmplsf || ((OPTV>1))
		then 	printf "${BYELLOW}" >&2;
		else 	[[ ! -t 1 ]] || printf "${BYELLOW}%s\\b" "C" >&2;
		fi

		{ _promptf || exit ;} |  #!#
		{ prompt_printf; ret=$?; printf '%s' "${RET_APRF##0}" >"$FILEFIFO"; exit $ret ;}
	else
		trap '-' INT;
		if test_cmplsf || ((OPTV>1))
		then 	printf "${BYELLOW}" >&2;
		else 	[[ ! -t 1 ]] || printf "${BYELLOW}%*s\\r" "$COLUMNS" "C" >&2;
		fi

		COLUMNS=$((COLUMNS-1)) _promptf || { 	! printf "${NC}" >&2; exit 1 ;}  #!#
		prompt_printf;

	fi & pid=$! PIDS+=($!)  #catch <CTRL-C>

	trap "trap 'exit 130' INT; kill -- $pid 2>/dev/null; echo >&2; TRAP_WEDIT=1 EDIT=1; ((MTURN)) || tty_sanityf || exit 130; ((!OPTEXIT)) || exit 130;" INT;
	wait $pid; printf "${NC}\\n" >&2;
	trap 'exit 130' INT; RET_APRF=;
	((STREAM)) && [[ -s $FILEFIFO ]] && {
	  RET_APRF=$(<$FILEFIFO); : >"$FILEFIFO";
	  #dont remove file as recreating it costs time!
	}

	if ((OPTCLIP)) || [[ ! -t 1 ]]
	then 	typeset out; out=$(
			((STREAM)) && set -- -j "$@"
			prompt_pf -r "$@" "$FILE"
		)
		((!OPTCLIP)) || (${CLIP_CMD:-false} <<<"$out" &)  #clipboard
		[[ -t 1 ]] || printf '%s\n' "$out" >&2  #pipe + stderr
	fi
	wait $pid;  #curl exit code
}

#clogged or orphaned pipe check
function tty_sanityf
{
	if [[ ! -t 1 ]]
	then
		#exit at single-turn mode
		((STURN+OPTEXIT==0)) || return 2;

		#controlling terminal is still responsive
		stty </dev/tty >/dev/tty >/dev/null 2>&2 || return 2;
	else 	:;  #skip check
	fi;
}

#print tokens from response
function response_tknf
{
	if ((EPN==12)) && ((STREAM))
	then
		jq 'select(.type == "response.completed")' "$@" | EPN= response_tknf;
	else
		jq -r '((.usage//(.response.usage))|(.prompt_tokens//.input_tokens))//"0",
		((.usage//(.response.usage))|(.completion_tokens//.output_tokens))//"0",
		((.usage//(.response.usage))|(.completion_tokens_details//.output_tokens_details)|(.reasoning_tokens//.audio_tokens))//"0",
		((.created//.created_at//(.response.created_at)//now//empty)|strflocaltime("%Y-%m-%dT%H:%M:%S%Z"))//"1970-01-01",
		"0",
		"0",
		((.usage//(.response.usage))|((.prompt_tokens_details.cached_tokens)//(.cache_read_input_tokens+.cache_creation_input_tokens)))//"0"' "$@";

		#[0]input_tkn  [1]output_tkn  [2]reason_tkn
		#[3]time       [4]cmpl_time   [5]tkn_rate    [6]cached_tkn
	fi
}
#https://community.openai.com/t/usage-stats-now-available-when-using-streaming-with-the-chat-completions-api-or-completions-api/738156

#position cursor at end of screen
function _clr_dialogf
{
	printf "${NC}\\033[${LINES};1H\\n" >&2;
}
function __clr_dialogf { 	((DIALOG_CLR)) && _clr_dialogf ;}

#clear impending stream (tty)
function _clr_ttystf
{
	typeset REPLY n;
	while IFS= read -r -n 1 -t 0.002;
	do 	((++n)); ((n<8192)) || break;
	done </dev/tty;
}

#clear n lines up as needed (assumes one `new line').
function _clr_lineupf
{
	typeset chars n
	chars="${1:-1}" ;((COLUMNS))||COLUMNS=80
	for ((n=0;n<((chars+(COLUMNS-1))/COLUMNS);++n))
	do 	printf '\e[A\e[K' >&2
	done
}
#https://www.zsh.org/mla/workers//1999/msg01550.html
#https://superchlorine.com/2013/08/kill-winch-to-fix-bash-prompt-wrapping-to-the-same-line/

# spin.bash -- provide a `spinning wheel' to show progress
#  Copyright 1997 Chester Ramey (adapted)
SPIN_CHARS8=(⣟ ⣯ ⣷ ⣾ ⣽ ⣻ ⢿ ⡿)
SPIN_CHARS0=(. o O @ \*)
SPIN_CHARS=(\| \\ - /)
function _spinf
{
	((++SPIN_INDEX)); ((SPIN_INDEX%=${#SPIN_CHARS[@]}));
	printf "%s\\b" "${SPIN_CHARS[SPIN_INDEX]}" >&2;
}
#avoid animations on pipelines
[[ -t 1 ]] || function _spinf { : ;}

#print input and backspaces for all chars
function _printbf { 	printf "%s${1//?/\\b}" "${1}" >&2; };

#hello message
#usage: hellof [printf_char] [substring_offset]
function hellof
{
  typeset fg bg;

  ((OPTK)) ||
  while
    fg=${SGR_FG_COLORS[RANDOM % ${#SGR_FG_COLORS[@]}]}
    bg=${SGR_BG_COLORS[RANDOM % ${#SGR_BG_COLORS[@]}]}
    [[ ${bg} = *${fg:1} ]]
  do  :;
  done;

  printf "\\e[%s;%s;%sm%s\\e[0m${1-\\n}" \
    "${SGR_ATTRS[RANDOM % ${#SGR_ATTRS[@]}]}" \
    "$fg" "$bg" "${MSG[${RANDOM} % ${#MSG[@]}]:${2:-0}}";
}
MSG=(
  '**#--#**  ChatGPT.sh  **#--#**'  '++=@=++   ChatGPT.sh  ++=@=++ '
  ' <>...<>  ChatGPT.sh  <>...<> '  ' |*-_-*|  ChatGPT.sh  ||*-_-*|'
  ' <<**>>   ChatGPT.sh   <<**>> '  '=-0oOo=-  ChatGPT.sh  -=oOo0-='
  ' >>---->  ChatGPT.sh  <----<< '  ' (~-~-~)  ChatGPT.sh  (~-~-~) '
  '<|> <|>>> ChatGPT.sh <<<|> <|>'  '[[ ------ ChatGPT.sh  ----- ]]'
)
#primary text attributes
SGR_ATTRS=(0 1 2 3 4 5   7   9)  #poorly supported: 2 6 8 9
#standard and high-intensity foreground colors
SGR_FG_COLORS=(30 31 32 33 34 35 36 37  90 91 92 93 94 95 96 97)
#standard and high-intensity background colors
SGR_BG_COLORS=(40 41 42 43 44 45 46 47  100 101 102 103 104 105 106 107)
#https://stackoverflow.com/questions/4842424/list-of-ansi-color-escape-sequences

#trim left (leading) glob
#usage: trim_lf [string] [glob]
function trim_lf
{
	typeset ind sub
	ind=${INDEX:-320}
	sub="${1:0:$ind}"
	((SMALLEST)) && sub="${sub#$2}" || sub="${sub##$2}"
	TRIM="${sub}${1:$ind}"
}
#trim right (trailing) glob
#usage: trim_rf [string] [glob]
function trim_rf
{
	typeset ind sub
	ind=${INDEX:-320}
	if ((${#1}>ind))
	then 	sub="${1:$((${#1}-${ind}))}"
		((SMALLEST)) && sub="${sub%$2}" || sub="${sub%%$2}"
		TRIM="${1:0:$((${#1}-${ind}))}${sub}"
	else 	((SMALLEST)) && TRIM="${1%$2}" || TRIM="${1%%$2}"
	fi;
}
#fast shell glob trimmer
#usage: trim_lrf [string] [left_glob] [right_glob]
#usage example:
#  trim_lrf "$var"
#  var="$TRIM"
#TRIM: trimmed output
#INDEX: target length (integer)
#SMALLEST: non-greedy glob (0 or 1)
function trim_lrf
{
	trim_lf "$1" "$2"
	trim_rf "$TRIM" "${3:-$2}"
}

#pretty print request body or dump and exit
function block_printf
{
	typeset REPLY; OPTAWE= SKIP= ;
	[[ ${BLOCK:0:32} = @* ]] && cat -- "${BLOCK##@}" | less >&2
	printf '\n%s\n%s\n' "${ENDPOINTS[EPN]}" "$BLOCK" >&2
	printf '\n%s\n' '<Enter> continue, <Ctrl-D> redo, <Ctrl-C> exit' >&2
	_clr_ttystf; read </dev/tty || return 200;
}

#prompt confirmation prompter
function new_prompt_confirmf
{
	typeset REPLY extra opth
	case \ $*\  in 	*\ ed\ *) extra=", te[x]t_ed";; esac;
	case \ $*\  in 	*\ whisper\ *) 	((OPTW)) && extra="${extra}, [W]hsp_append, [w]hsp_off, w[h]sp_retry";; esac;
	case \ $*\  in 	*\ abort\ *) extra="${extra}, [a]bort";; esac;
	((COLUMNS>80 || 8+1+39+${#extra}+16+1>COLUMNS)) && opth=", [?]"  #!# #hints

	_sysmsgf 'Confirm?' "[Y]es, [n]o, [e]dit, m[u]ltiline, [c]at${extra}, [r]edo, [/]cmd${opth} " ''
	REPLY=$(read_charf); _clr_lineupf $((8+1+39+${#extra}+16+${#opth}+1+${#REPLY}))  #!#
	case "$REPLY" in
		[Q]) 	return 202;;  #exit
		[aq]) 	return 201;;  #abort
		[Rr]) 	return 200;;  #redo
		[Ee]|$'\e') ((CATPR)) && CATPR=;
			return 199;;  #edit in readline
		[VvXx]) return 198;;  #text editor
		[CcU]) 	return 192;;  #cat prompter
		[uMm]) 	return 197;;  #readline multiline
		[w]) 	return 196;;  #whisper off
		[WAPp]) return 195;;  #whisper append
		[HhTt]) return 194;;  #whisper retry request
		[NnOo]) REC_OUT=; return 1;;  #no
		[?\;:]) printf "\n${BWHITE}--- %s ---${NC}\n" "Confirm Prompt" >&2;
			printf "  ${BWHITE}%-15s${NC} %s\n" \
				"[Y]es"         "Send prompt" \
				"[n]o"          "Discard prompt buffer" \
				"[e]dit"        "Edit in readline" \
				"m[u]ltiline"   "Readline multiline (<Ctrl-D> flush)" \
				"[c]at"         "Cat prompter (<Ctrl-D> flush)" \
				"te[x]t_ed"     "Edit in \$EDITOR (one-shot)" \
				"[r]edo"        "Redo input" \
				"[W]hsp_append" "Append new STT recording" \
				"[w]hsp_off"    "Disable STT voice mode" \
				"w[h]sp_retry"  "Resubmit cached STT audio" \
				"[/]cmd"        "Run chat command" \
				"[a]bort / [Q]" "Abort edit / Quit script" >&2;
			echo >&2;
			new_prompt_confirmf "$@";;
		[-/!]) 	echo $'\ncommand:' >&2;
			OPTCTRD= readf -i "$REPLY" REPLY </dev/tty; echo >&2;
			rcmdf "$REPLY"; echo >&2;
			new_prompt_confirmf "$@";;
	esac  #yes
}

#read one char from user
function read_charf
{
	typeset REPLY ret
	((NO_CLR)) || _clr_ttystf;
	IFS=$'\n' read -r -n 1 "$@" </dev/tty; ret=$?;
	printf '%.1s\n' "$REPLY";
	[[ -n $REPLY ]] && echo >&2;
	return $ret
}

#main user input read command
#usage: readf [read_opt].. VARIABLE_NAME
function readf
{
	IFS= read -r -e -d $'\r' ${OPTCTRD:+-d $'\04'} "$@"
}
#warning: `read -e -d $'\r'` may mess up terminal input handling and readline!
#https://www.reddit.com/r/bash/comments/ppp6a2/is_there_a_way_to_paste_multiple_lines_where_read/

#audio-model player
#play from an appending pcm audio file
function splayerf
{
  (
	trap 'exit 130' INT; trap 'exit 143' TERM;
	: > "${1}" || exit;

	((${#TERMUX_VERSION})) && sleep 0.8;
	for ((n=0;n<12;n++))  #wait for buffer
	do 	sleep 0.6; [[ -s "${1}" ]] &&
		(( $(wc -c <${1}) > 64000)) && break;
	done

	if command -v ffplay
	then 	ffplay -autoexit -nodisp -hide_banner -f s16le -ar 24000 -i "${1}";
	elif command -v sox
	then 	sox -t raw -b 16 -e signed-integer -L -r 24000 -c 1 "${1}" -d;
	elif command -v mpv
	then 	mpv --demuxer=rawaudio --demuxer-rawaudio-format=s16le --demuxer-rawaudio-rate=24000 --demuxer-rawaudio-channels=1 "${1}";
	elif command -v cvlc
	then 	cvlc --play-and-exit --no-loop --no-repeat -I dummy --demux rawaud --rawaud-channels 1 --rawaud-samplerate 24000 --rawaud-fourcc s16l "${1}";
	else 	false;
	fi >/dev/null 2>&1;
  )
}

#print response
function prompt_printf
{
	typeset pid ret

	if ((STREAM))
	then 	typeset OPTC OPTV;
	else 	set -- "$FILE"; unset STREAM;
	fi

	if ((OPTMD)) && ((MD_CMD_UNBUFF))
	then
		JQCOL= prompt_prettyf "$@" | mdf;
	else
		#audio-models
		if ((MULTIMODAL>1)) && ((OPTZ)) && ((STREAM)) && if [[ -n $TERMUX_VERSION ]]
			then 	OPTV=2 set_termuxpulsef;
			else 	:; fi;
		then
			splayerf "$FILEFIFO" & pid=$! PIDS+=($!);
			tee >(
				jq -r '(.choices|.[]?|.delta.audio.data)//empty' |
				{ 	base64 -d || base64 -D ;} >"$FILEFIFO";
				) | prompt_prettyf "$@" | foldf; ret=$?;

			wait $pid;
			kill -0 $pid >/dev/null 2>&1 && kill -9 -- $pid >/dev/null 2>&1;
		else
			prompt_prettyf "$@" | foldf; ret=$?;
		fi

		if ((OPTMD))
		then 	printf "${NC}\\n" >&2;
			prompt_pf -r ${STREAM:+-j --unbuffered} "${FILE:-${@}}" 2>/dev/null | mdf >&2 2>/dev/null;
		fi; ((!ret));
	fi || prompt_pf -r ${STREAM:+-j --unbuffered} "${FILE:-${@}}" 2>/dev/null;
	return $ret;
}
function prompt_prettyf
{
	((STREAM)) || unset STREAM;

	if ((EPN==12))  #responses api hack
	then 	prompt_pf -r ${STREAM:+-j --unbuffered} "$@";
		return;
	fi

	jq -r ${STREAM:+-j --unbuffered} \
	"((.choices?|.[1].index)//null) as \$sep | if ((.choices?)//null) != null then .choices[] else (if (${GOOGLEAI:+1}0>0) then (if (${STREAM:-0}>0) then .[] else . end) else . end) end | ( (
	    (.delta.reasoning_details|.[]?|.text)
	    //(if (.delta.content | .[]? | has(\"thinking\")) then ( (.delta.content[].thinking | .[]? | .text)//\"\") else null end)
	    //(.delta.content${xMISTRALAI:+skip})//(.delta.reasoning)//(.delta.reasoning_content)//(.delta.text)//(.delta.thinking)//(.delta.audio.transcript)
	    //.text//.response//.completion//.reasoning
	    //( (.content // []) | .[]? | (.text // .thinking) )
	    //(.message|.content|.[]?|((.thinking|.[]?|.text)//.text))
	    //(if (.message.content${ANTHROPICAI:+skip}?) then (if (.message.reasoning_content?) then ((.message.reasoning_content,\"</think>\\n\"),.message.content) else .message.content end) else null end)
	    //(if (.message.reasoning_content?) then (.message.reasoning_content,\"</think>\\n\") else null end)
	    //(.message.reasoning)
	    //(if (.reasoning|.summary?) then (((.reasoning.summary | if type == \"array\" then [(.[]?|.text)] | join(\"\\n\\n\") else . end)) + \"\\n</summary>\\n\\n\") else null end)
	    //(.candidates[]?|.content | if ((${MOD_THINK:+1}0>0) and (.parts?|.[1]?|.text?)) then (.parts[0].text?,\"\\n\\nANSWER:\\n\",.parts[1].text?) else (.parts[]?|.text?) end)
	    //(.message.audio.transcript)
	    //\"\" ) |
	  if ( (${OPTC:-0}>0) and (${STREAM:-0}==0) ) then (gsub(\"^[\\\\n\\\\t ]\"; \"\") |  gsub(\"[\\\\n\\\\t ]+$\"; \"\")) else . end)
	  + if any( (.finish_reason//.stop_reason//\"\")?; . != \"stop\" and . != \"stop_sequence\" and . != \"end_turn\" and . != \"\") then
	      \"(\"+(.finish_reason//.stop_reason)+\")\" else null end,
	  if \$sep then \"---\" else empty end" "$@" && _p_suffixf;
}  #finish_reason: length, max_tokens
function prompt_pf
{
	typeset var
	typeset -a opt; opt=();
	for var
	do 	[[ -f $var ]] || { 	opt=("${opt[@]}" "$var"); shift ;}
	done

	if ((EPN==12))
	then 	typeset SUFFIX
		if ((STREAM))
		then 	set -- '(select(.type == "response.reasoning_text_part.added" and (.content_index > 0 or .text_index > 0)) | "\n\n"),
			(select(.type == "response.reasoning_text.delta") | .delta),
			(select(.type == "response.reasoning_text.done") | "\n</raw_reasoning>\n\n"),

			(select(.type == "response.reasoning_summary_part.added" and .summary_index > 0) | "\n\n"),
			(select(.type == "response.reasoning_summary_text.delta") | .delta),
			(select(.type == "response.reasoning_summary_text.done") | "\n</summary>\n\n"),

			(select(.type == "response.output_text.delta") | .delta)' "$@";
		else
			set -- '.output[] | if .type == "reasoning" then
			((if .content and (.content|length > 0) then (([.content[]?.text] | join("\n\n")) + "\n</raw_reasoning>\n\n") else empty end),
			 (if .summary and (.summary|length > 0) then (([.summary[]?.text] | join("\n\n")) + "\n</summary>\n\n") else empty end))
			else (.content[]?.text) end' "$@";
		fi
		#https://cookbook.openai.com/articles/gpt-oss/handle-raw-cot
		#missing: thinking and audio transcriptions (responses api)
	else
		set -- "(if ((.choices?)//null) != null then (.choices[$INDEX]) else (if (${GOOGLEAI:+1}0>0) then (if (${STREAM:-0}>0) then .[] else . end) else . end) end |
		(.delta.reasoning_details|.[]?|.text)
		//(if (.delta.content | .[]? | has(\"thinking\")) then ( (.delta.content[].thinking | .[]? | .text)//\"\") else null end)
		//(.delta.content${xMISTRALAI:+skip})//(.delta.reasoning)//(.delta.reasoning_content)
		//(.delta.text)//(.delta.thinking)//(.delta.audio.transcript)
		//.text//.response//.completion//.reasoning
		//( (.content // []) | .[]? | (.text//.thinking))
		//(.message|.content|.[]?|((.thinking|.[]?|.text)//.text))
		//(if (.message.content${ANTHROPICAI:+skip}?) then (if (.message.reasoning_content?) then ((.message.reasoning_content,\"</think>\\n\"),.message.content) else .message.content end) else null end)
		//(.message.reasoning_content)//(.message.reasoning)
		//(.candidates[]?|.content.parts[]?|.text?)
		//(.message.audio.transcript)//(.data?))//empty" "$@";
	fi

	jq "${opt[@]}" "$@" && _p_suffixf || ! _warmsgf 'Err';
}
#https://stackoverflow.com/questions/57298373/print-colored-raw-output-with-jq-on-terminal
#https://stackoverflow.com/questions/40321035/

#print suffix string
function _p_suffixf { 	((!${#SUFFIX} )) || printf '%s' "${SUFFIX}" ;}

#check if model is responses-api-compatible
function is_responses_apif
{
	typeset -l model;
	model=${1##*/} model=${model##@(ft:|[~])};
	model=${model%%:@(free|batch|thinking|reasoning)};

	case "${model:-${MOD##*[/]}}" in
	gpt-[5-9]*|o[1-9]*|gpt-[4-9]o*|gpt-[4-9][.-][0-9]*|chatgpt*-[4-9]o*|chatgpt*-[4-9][.-][0-9]o*|\
	*gpt*-search*|*-deep-research*|computer-use*|codex-mini*|codex*)
		case "${model:-${MOD##*[/]}}" in
		o1-mini|gpt-4o*-search-preview|gpt-4o*-audio-preview)
			! :;;
		*) 	:;;
		esac;
		;;
	*) 	((RESPONSES_API));
		;;
	esac

	#!#sync globs with is_visionf()!  #N#
}
#These tools are available across our GPT‑4o series, GPT‑4.1 series, and OpenAI o-series reasoning models.
#https://platform.openai.com/docs/models

#print last line of input that is within $columns range
#usage: _p_linerf [string]
function _p_linerf
{
	typeset var
	var=$(sed -n '$p' <<<$1);
	var=$((${#var} % COLUMNS));
	((var)) && printf '\n%s' "${1: ${#1}-${var}}" >&2;
}

#open image with sys defaults
function _openf
{
	if command -v xdg-open >/dev/null 2>&1
	then 	xdg-open "$1"
	elif command -v open >/dev/null 2>&1
	then 	open "$1"
	elif command -v feh >/dev/null 2>&1
	then 	feh "$1"
	elif command -v sxiv >/dev/null 2>&1
	then 	sxiv "$1"
	elif command -v firefox >/dev/null 2>&1
	then 	firefox "$1"
	elif command -v google-chrome-stable >/dev/null 2>&1
	then 	google-chrome-stable "$1"
	elif command -v google-chrome >/dev/null 2>&1
	then 	google-chrome "$1"
	else 	false
	fi
}
#https://budts.be/weblog/2011/07/xdf-open-vs-exo-open/

function prompt_audiof
{
	if ((OPTVV))
	then 	_warmsgf "Transcription:" "BaseURL: ${BASE_URL}${ENDPOINTS[EPN]}";
		_warmsgf "Transcription:" "Model: ${MOD_AUDIO:-unset},  Temp: ${OPTTW:-${OPTT:-unset}}";
		_warmsgf "Transcription:" "Args[$#]: ${*:-unset}";
	fi

	if curl -\# ${OPTV:+-Ss} ${FAIL} -L "${BASE_URL}${ENDPOINTS[EPN]}" \
		-X POST \
		-H "Authorization: Bearer $OPENAI_API_KEY" \
		-H 'Content-Type: multipart/form-data' \
		-F file="@$1" \
		-F model="${MOD_AUDIO}" \
		-F temperature="${OPTTW:-${OPTT:-0}}" \
		-o "$FILE"  "${@:2}"
	then
		[[ -d $CACHEDIR ]] && printf '%s\n\n' "$(<"$FILE")" >> "$FILEWHISPER";
		((OPTV)) || _clr_lineupf; ((CHAT_ENV)) || echo >&2;
	else 	return $?;
	fi
}

function list_modelsf
{
	if ((XAI)) && ((${#1}))
	then 	typeset ENDPOINTS;
		ENDPOINTS[11]="/language-models";
	fi;

	curl -\# ${FAIL} -L "${BASE_URL}${ENDPOINTS[11]}${1:+/}${1}" \
		-H "Authorization: Bearer $OPENAI_API_KEY" -o "$FILE" &&

	if [[ -n $1 ]]
	then  	jq . "$FILE" || ! _warmsgf 'Err';
	else 	{   jq -r '.data[].id' "$FILE" | sort && {
		    ((!MISTRALAI)) || printf '%s\n' mistral-moderation-latest;
		  }
		} | tee -- "$FILEMODEL" || ! _warmsgf 'Err' || return;
		[[ ! -t 1 ]] || printf "${BWHITE}%s:${NC} %d\\n" "models" "$(wc -l <"$FILEMODEL")" >&2;
	fi;
}
function list_models_errf
{
	_warmsgf 'Err:' "Model ${1:+-- }${1:-list}";
	((${#1})) && list_modelsf; return 1;
}

function pick_modelf
{
	typeset REPLY mod options ret
	set -- "${1// }"; set -- "${1##*(0)}";
	((${#1}<2)) || [[ $1 != *[!0-9]* ]] || return  #mind o1 models
	((${#MOD_LIST[@]})) || MOD_LIST=($(list_modelsf))
	if [[ ${REPLY:=$1} = +([0-9]) ]] && ((REPLY && REPLY <= ${#MOD_LIST[@]}))
	then 	mod=${MOD_LIST[REPLY-1]}  #pick model by number from the model list
	else 	_clr_ttystf; REPLY=${REPLY//[!0-9]};
		while ! ((REPLY && REPLY <= ${#MOD_LIST[@]}))
		do
			if test_dialogf
			then 	options=( $(_dialog_optf ${MOD_LIST[@]:-err}) )
				REPLY=$(
				  dialog --backtitle "Model Picker" --title "Selection Menu" \
				    --menu "Choose a model:" 0 40 0 \
				    -- "${options[@]}"  2>&1 >/dev/tty;
				)
				ret=${?}; _clr_dialogf;
				case "${ret}" in 255) 	typeset NO_DIALOG=1;; 1) 	return 0;; esac
			else
				echo $'\nPick model:' >&2;
				select mod in ${MOD_LIST[@]:-err} '[a]bort'
				do 	break;
				done </dev/tty;
				REPLY=${REPLY//[$' \t\b\r']};
				[[ $mod = '[a]bort' ]] && REPLY=abort;
			fi;
			case "$REPLY" in ''|[AaEeQq]|[Aa]bort|[Cc]ancel|[Ee]xit|[Qq]uit|[$'\e\t ']*|[Ee]rr) 	echo '[abort]' >&2; return 0;; esac;
			[[ \ ${MOD_LIST[*]:-err}\  = *\ "$REPLY"\ * ]] && mod=$REPLY && break;
		done;  #pick model by number or name
	fi; MOD=${mod:-$MOD};
}

#get usage stats from *start of month* to *now*
function get_infof
{
	typeset unix BASE_URL
	BASE_URL="$OPENAI_BASE_URL_DEF";  #make sure its openai

	# 1:Y 2:m 3:d 4:h 5:min 6:s  7:Y 8:m 9:d 10:h 11:min 12:s  # now  month_start
	set -- $(printf '%(%Y %m %d %H %M %S)T' -1) $(printf '%(%Y %m 01 00 00 00)T' -1);
	set -- $(( ( (10#${3}-10#${9}) * 24*60*60) + ( (10#${4}-10#${10}) * 60*60) + ( (10#${5}-10#${11}) * 60) + 10#${6}));
	set -- $(printf '%(%s)T' -1) "$@";
	unix=$(printf '%(%s)T' $((${1} - ${2})) );

	: >"$FILE"

	curl ${FAIL} -\# -L "${BASE_URL}${ENDPOINTS[13]}/costs?start_time=${unix}&limit=31" \
	  -H "Authorization: Bearer ${OPENAI_ADMIN_KEY:?required}" -H "Content-Type: application/json" -o "$FILE" &&

	  { printf 'date\tprice\tsubtotal\n'
	  jq -r '.data | map({start_time: (.start_time | strftime("%Y-%m-%d")), value: (.results[0].amount.value // 0)}) | reduce .[] as $item ({sum: 0, results: []}; .sum += $item.value | .results += [{start_time: $item.start_time, value: $item.value, sum: .sum}]) | .results[] | [.start_time, .value, .sum] | @tsv' "$FILE"
	  } | column -t;

	curl ${FAIL} -\# -L "${BASE_URL}${ENDPOINTS[13]}/usage/completions?start_time=${unix}&limit=31" \
	  -H "Authorization: Bearer ${OPENAI_ADMIN_KEY:?required}" -H "Content-Type: application/json" -o "$FILE" &&

	  jq -r '"date    \treqs\tinput\toutput\tsubtotal",(.data | map({start_time: (.start_time | strftime("%Y-%m-%d")), num_model_requests: (.results[0].num_model_requests // 0), input_tokens: (.results[0].input_tokens // 0), output_tokens: (.results[0].output_tokens // 0)}) | reduce .[] as $item ({sum: 0, results: []}; .sum += $item.input_tokens + $item.output_tokens | .results += [{start_time: $item.start_time, num_model_requests: $item.num_model_requests, input_tokens: $item.input_tokens, output_tokens: $item.output_tokens, sum: .sum}]) | .results[] | [.start_time, .num_model_requests, .input_tokens, .output_tokens, .sum] | @tsv)' "$FILE" ||
	  jq . "$FILE" >&2 || cat -- "$FILE" >&2;
}

function lastjsonf
{
	typeset file stream
	file=$FILE
	stream=$FILESTREAM

	#plain -Z: prefer this chat's raw body to another chat's response
	((OPTZZ<2)) && [[ ! -s $file && -s $stream ]] && file=$stream;
	[[ -s $file ]] || file=$FILE_DEF;
	[[ -s $stream ]] || stream=$FILESTREAM_DEF;

	if ((OPTZZ>2)) && [[ -s $stream ]]
	then 	file=$stream;
	elif ((OPTZZ>1)) && [[ -s $FILE_DEF ]]
	then 	file=$FILE_DEF;
	elif [[ -s $file ]]
	then 	:;
	elif [[ -s $stream ]]
	then 	file=$stream;
	else 	return 0;
	fi

	jq . "$file" 2>/dev/null || cat -- "$file";
	[[ ! -t 1 ]] || printf "${BWHITE}%s${NC}\\n" "$file" >&2;
}

#set up context from history file ($HIST and $HIST_C)
function set_histf
{
	typeset time token string stringc stringd max_prev total_old q_type a_type role role_last rest com sub ind herr nl x r n;
	time= token= string= stringc= stringd= max_prev= total_old= role= role_last= rest= sub= ind= nl=;
        typeset ANTHROPICAI_CACHE_CONTROL_DISABLE=1;  #cache breakpoints only on system + last user msg (max 4)
	typeset -a MEDIA MEDIA_CMD; MEDIA=(); MEDIA_CMD=();
	HIST_LOOP=0 MAX_PREV= HIST= HIST_C=;

	[[ -s $FILECHAT ]] || return;
	((BREAK_SET)) && return;

	total_old=$TOTAL_OLD
	#when $REGEN is -1, avoid adding retained history tokens to the existing global total
	if ! ((MAIN_LOOP && REGEN>=0 && total_old>0))
	then 	TOTAL_OLD=0
	fi
	((OPTTIK)) && herr=1 || herr=4;  #context limit error pc
	q_type=${Q_TYPE##$SPC1} a_type=${A_TYPE##$SPC1}
	((OPTC>1 || EPN==6 || EPN==12)) && typeset A_TYPE="${A_TYPE} "  #pretty-print seq "\\nA: " ($rest)
	((OPTMAX_NILL)) && ((OPTMAX<1)) && typeset OPTMAX=$OPTMAX_DEF;  #keep space for llm reply  #IPC#
	((${#1}+${#2})) && token_prevf "${*}"

	while _spinf
		IFS=$'\t' read -r time token string
	do
		[[ ${time:0:128}${token:0:128} = *([$' \t'])\#* ]] && { ((OPTHH>2)) && com=1 || continue ;}
		[[ ${time:(${#time}>128?${#time}-128:0)}${token:(${#token}>128?${#token}-128:0)} = *[Bb][Rr][Ee][Aa][Kk]*([$' \t']) ]] && break;

		((${#time}+${#token}+${#string})) || continue;
		if ((!${#string}))
		then 	((${#token})) && string=$token token=$time time=
			((${#time})) && string=$time token= time=
		fi

		((${#string}>1)) && string=${string:1:${#string}-2}  #del lead and trail ""
		#improve bash globbing speed with substring manipulation
		sub="${string:0:32}" sub="${sub##@("${q_type}"|"${a_type}"|":")}"
		stringc="${sub}${string:32}"  #del lead seqs `\nQ: ' and `\nA:'

		((MOD_REASON)) && case "${MOD##*[/]}" in o1-mini*|o1-mini-2024-09-12|o1-preview*|o1-preview-2024-09-12)
			[[ "${string:0:32}" = :* ]] && continue;;
		esac;

		if ((OPTTIK || token<1))
		then 	((token<1 && OPTVV)) && _warmsgf "Warning:" "Zero/Neg token in history"
			start_tiktokenf
			INDEX=32 trim_lf "$stringc" ":"
			((EPN==6||EPN==12)) || TRIM="\\n$TRIM"
			token=$(OPTV=97 __tiktokenf "$TRIM" )
			((token+=TKN_ADJ))
		fi # every message follows <|start|>{role/name}\n{content}<|end|>\n (gpt-3.5-turbo-0301)
		#trail nls are rm in (text) chat modes, so actual request prompt token count may be *less*
		#we currently ignore (re)start seq tkns, always consider +3 tkns from $[QA]_TYPE

		if (( ( ( (max_prev+token+TKN_PREV)*(100+herr) )/100 ) < MODMAX-OPTMAX)) || {
			#history shortened: rebuild the retained-history baseline
			TOTAL_OLD=$max_prev total_old=0;
			#truncate input to fit most of the model capacity
			if 	(( x = ( (MODMAX-OPTMAX-max_prev-TKN_PREV)*(100-(herr*2) ) )/100 )); ((x>20));
			then 	(( r = ( ( ( ( ( (x*100)/token) * x) / 100) ) * ${#stringc}) / token ));
				(( token = ( ( ( (x*100)/token) * x) / 100) + 1 ));
				stringc=${stringc:${#stringc}-r};
			fi
		   (( ( ( (max_prev+token+TKN_PREV)*(100+herr) )/100 ) < MODMAX-OPTMAX))
		}
		then 	((++HIST_LOOP))
			((max_prev+=token))
			#rebuild total_old when zeroed or on "regen mode -1"
			((MAIN_LOOP && REGEN>=0 && total_old>0)) || ((TOTAL_OLD+=token))

			MAX_PREV=$((max_prev+TKN_PREV))  HIST_TIME="${time##\#}"

			if ((OPTC || EPN==6 || EPN==12))
			then 	trim_lrf "$stringc" "*(\\\\[ntr]| )" "*(\\\\[ntr])"
				stringc="$TRIM"
			fi

			role_last=$role role= rest= nl=
			case "${string:0:32}" in
				:*) 	role=system;
					((EPN==12)) && role=developer;
					((MOD_REASON)) && ((OPENAI)) && role=developer;
					((OPTC || EPN==6 || EPN==12)) && rest="$S_TYPE" nl="\\n"  #system message

					#stand-alone system message
					((ANTHROPICAI)) && ((!${#INSTRUCTION_OLD})) && INSTRUCTION_OLD=$(unescapef "$stringc");
					;;
				"${a_type:-%#%#}"*)  #START
					role=assistant
					if ((OPTC || EPN==6 || EPN==12)) || [[ -n "${START}" ]]
					then 	rest="${START-${A_TYPE}}"
					fi
					;;
				*) #q_type, RESTART
					role=user
					if ((OPTC || EPN==6 || EPN==12)) || [[ -n "${RESTART}" ]]
					then 	rest="${RESTART-${Q_TYPE}}"
					fi
					;;
			esac

			MEDIA=();
			#vision - most providers only accept media from user
			if ((!OPTHH)) && [[ $role = user ]] && {
				((${#MEDIA[@]}+${#MEDIA_CMD[@]}+${#MEDIA_IND[@]}+${#MEDIA_CMD_IND[@]})) ||
				is_visionf "$MOD" || is_amodelf "$MOD" ;}
			then 	OPTV=100 media_pathf "$stringc"
			fi

			#print commented out lines ( $OPTHH > 2 )
			((com)) && stringc=$(sed 's/\\n/\\n# /g' <<<"${rest}${stringc}") rest= com=

			HIST="${rest}${stringc}${nl}${HIST}"
			stringd=$(fmt_ccf "${stringc}" "${role}") &&
				((${#HIST_C} && ${#stringc})) && stringd+=",${NL}";

			((GOOGLEAI)) && {
			  case "$role" in system)
			    ((${#GINSTRUCTION_PERM})) ||
			    GINSTRUCTION_PERM=$(unescapef "${stringc:-${GINSTRUCTION:-${INSTRUCTION:-${INSTRUCTION_OLD:-$GINSTRUCTION_PERM}}}}");
			    continue;;
			  esac;
			  case "$role" in system|user)  #[UNNEEDED]
			    case "$role_last" in system|user)
			      SMALLEST=1 trim_lf "$HIST_C" $'*"text":?( )"'
			      HIST_C="$TRIM"
			      SMALLEST=1 trim_rf "$stringd" $'"}*'
			      stringd="$TRIM\\n\\n";;
			    esac;;
			  esac;
			}

			((EPN==6||EPN==12)) && HIST_C="${stringd}${HIST_C}"
		else 	break
		fi
	done < <(tac -- "$FILECHAT")
	_printbf ' ' #_spinf() end
	# chat cmpls, every reply is primed with <|start|>assistant<|message|>
	# in text chat cmpls, prompt is primed with A_TYPE = 3 tkns
	((MAX_PREV= max_prev + TKN_PREV + 3))

	#first system/instruction: add extra newlines and delete $S_TYPE  (txt cmpls)
	case "$role" in system|developer)
		if ((OLLAMA))
		then 	((OPTC && EPN==0)) && [[ $rest = \\n* ]] && rest="xx${rest}"  #!#del \n at start of string
			HIST="${HIST:${#rest}+${#stringc}}"  #delete first system message for ollama
		else 	HIST="${HIST:${#rest}:${#stringc}}\\n${HIST:${#rest}+${#stringc}}"
		fi;;
	esac;

	#hist contains only one/system prompt?
	((!OPTC && EPN!=6 && EPN!=12)) || ((HIST_LOOP<2)) || {
		trim_lrf "$HIST" "?(\\\\[ntrvf]|$NL)?( )" "*(\\\\[ntrvf])"
		HIST="$TRIM"
	};  #del one leading nl+sp  #del multiple trailing nl
}
#https://thoughtblogger.com/continuing-a-conversation-with-a-chatbot-using-gpt/

#print the last line of tsv history file
function hist_lastlinef
{
	sed -n -e $'s/\t"/\t/; s/"$//;' -e $'$s/^[^\t]*\t[^\t]*\t//p' "$@" \
	| sed -e "s/^://; s/^${Q_TYPE//\\n}//; s/^${A_TYPE//\\n}//;"
}

#grep the last line of a history file that contains a regex '\t"Q:'
#little slow with big tsv files
function grep_usr_lastlinef
{
	unescapef "$(tail -n 64 -- "$FILECHAT" | grep -F -e $'\t"'"${Q_TYPE//$SPC1}" | grep -v -e '^[[:space:]]*#' | hist_lastlinef)"
}

#print to history file
#usage: push_tohistf [string] [tokens] [time]
function push_tohistf
{
	typeset string token time l n

	string=$1; ((${#string})) || ((OPTCMPL)) || return;
	while read -r l; do 	((n++)) && break; done <<<$string;  #is single-line?
	((n>1)) && string=$(tr $'\n' ' ' <<<$string);  #concatenate multiple lines

	token=$2; ((token>0)) || {
	  start_tiktokenf;    ((OPTTIK)) && _printbf '(tiktoken)';
	  token=$(OPTV=97 __tiktokenf "${string}");
	  ((token+=TKN_ADJ)); ((OPTTIK)) && _printbf '          '; };

	time=${3:-$(datef)}; [[ $time = 1970* ]] && time=$(datef);

	printf '%s%.22s\t%d\t"%s"\n' "$INT_RES" "${time:-$3}" "${token:-$2}" "${string:-${Q_TYPE##$SPC1}}" >> "$FILECHAT"
}

function timef
{
	printf "%(${1:-%s})T\\n" -1 || date +"${1:-%s}";
}

function datef
{
	timef "${@:-${TIME_ISO8601_FMT:-}}";
}

function date_rfcf
{
	timef "${@:-${TIME_RFC5322_FMT:-}}";
}

#calculate token preview
#usage: token_prevf [string]
function token_prevf
{
	((OPTTIK)) && _printbf '(tiktoken)'
	start_tiktokenf
	TKN_PREV=$(__tiktokenf "${*}")
	((TKN_PREV+=TKN_ADJ))
	((OPTTIK)) && _printbf '          '
}

#send to tiktoken coproc
function send_tiktokenf
{
	[[ -n ${COPROC_PID:-} && -n ${COPROC[1]:-} ]] &&
	kill -0 $COPROC_PID 2>/dev/null || return 1;

	LC_ALL=C awk '{printf "%s%s", sep, $0; sep="\\n"} END {print ""}' \
	<<<"${1}" >&"${COPROC[1]}";
}

#get from tiktoken coproc
function get_tiktokenf
{
	typeset REPLY m
	kill -0 $COPROC_PID 2>/dev/null || return
	while IFS= read -r
		((!${#REPLY}))
	do 	((++m)); ((m>128)) && break
		((m%32)) || sleep 0.1
	done <&"${COPROC[0]}"
	if ((!${#REPLY}))
	then  	! _warmsgf 'Err:' 'get_tiktokenf()'
	else 	printf '%s\n' "$REPLY"
	fi
}

function tiktoken_worker
{
    trap '' INT;
    PYTHONUNBUFFERED=1 HOPTTIK=1 tiktokenf;
}

#start tiktoken coproc
function start_tiktokenf
{
	if ((OPTTIK)) && ! kill -0 $COPROC_PID 2>/dev/null
	then
		coproc tiktoken_worker
		PIDS+=($COPROC_PID)
	fi
}

#defaults tiktoken fun
function __tiktokenf
{
	if ((OPTTIK)) && kill -0 $COPROC_PID 2>/dev/null
	then 	send_tiktokenf "${*}" && get_tiktokenf
	else 	false
	fi; ((!$?)) || _tiktokenf "$@"
}

#poor man's tiktoken
#usage: _tiktokenf [string] [divide_by]
# divide_by  ^:less tokens  v:more tokens
function _tiktokenf
{
	typeset str tkn wc

	# 1 TOKEN ~= 4 CHARS IN ENGLISH
	#str="${1// }" str=${str//[$'\t\n']/xxxx}
	#str="${str//\\[ntrvf]/xxxx}" tkn=$((${#str}/4))

	# 1 TOKEN ~= ¾ WORDS
	wc=$( sed 's/\\[ntrvf]/ x /g' <<<"$1" | sed 's/[^[:alnum:] '$'\t''\n]/ x/g' | wc -w )
	tkn=$(( (wc * 4) / 3 ))

	printf '%d\n' "${tkn:-0}" ;((tkn>0))
}

#use openai python tiktoken lib
#input should be `unescaped'
#usage: MOD=model_or_encoding  tiktokenf [text|-]
function tiktokenf
{
	python3 -c "import sys

try:
    import tiktoken
except ImportError as e:
    print(\"Err: Python -- \", e, file=sys.stderr)
    sys.exit(1)

opttiktoken, opttik = ${OPTTIKTOKEN:-0}, ${HOPTTIK:-0}
optv, optl, chat_env = ${OPTV:-0}, ${OPTL:-0}, ${CHAT_ENV:-0}
mod, text = sys.argv[1], \"\"

if opttik <= 0:
    if opttiktoken+optl > 2:
        for enc_name in tiktoken.list_encoding_names():
            print(enc_name)
        sys.exit()
    elif (len(sys.argv) > 2) and (sys.argv[2] == \"-\"):
        text = sys.stdin.read()
    else:
        text = sys.argv[2]

try:
    enc = tiktoken.encoding_for_model(mod)
except Exception:
    try:
        enc = tiktoken.get_encoding(mod)
    except Exception:
        enc = tiktoken.get_encoding(\"${OPTTIK_ENC:-o200k_base}\")
        if chat_env == 0:
            print(\"Tiktoken: Unknown model/encoding, fallback\", str(enc), file=sys.stderr)

if opttik <= 0:
    encoded_text = enc.encode_ordinary(text)
    if opttiktoken > 1:
        print(encoded_text)
    else:
        print(len(encoded_text))
else:
    try:
        while True:
            text = (sys.stdin.readline() or \"/END_TIKTOKEN/\").rstrip(\"\\n\")
            if text == \"/END_TIKTOKEN/\": break
            text = text.replace(\"\\\\\\\\\", \"&\\f\\f&\").replace(\"\\\\n\", \"\\n\").replace(\"\\\\t\", \"\\t\").replace(\"\\\\\\\"\", \"\\\"\").replace(\"&\\f\\f&\", \"\\\\\")
            encoded_text = enc.encode_ordinary(text)
            print(len(encoded_text), flush=True)
    except (KeyboardInterrupt, BrokenPipeError, SystemExit):  #BaseException:
        sys.exit()" "${MOD:-gpt-5.6-sol}" "${@:-}"
}
#cl100k_base gpt-3.5-turbo
#json specials \" \\ b f n r t \uHEX

#convert markdown to plain text
function unmarkdownf
{
	python3 -c "import sys
try:
    import markdown
    from bs4 import BeautifulSoup
except Exception:
    sys.exit(2)

def remove_markdown(text):
    html = markdown.markdown(text)
    soup = BeautifulSoup(html, 'html.parser')
    return soup.get_text()

markdown_text = sys.stdin.read()
stripped_text = remove_markdown(markdown_text)
print(stripped_text)"
}

#check whether to use mistral whisper
function is_whisper_mistralf
{
	((!MISTRALAI && WHISPER_MISTRAL > 0)) || ((MISTRALAI && WHISPER_MISTRAL >= 0))
}

#check whether to use groq whisper
function is_whisper_groqf
{
	((!GROQAI && WHISPER_GROQ > 0)) || ((GROQAI && WHISPER_GROQ >= 0))
}

#check whether to use groq tts
function is_tts_groqf
{
	((!GROQAI && SPEECH_GROQ > 0)) || ((GROQAI && SPEECH_GROQ >= 0))
}

#check whether model target in openrouter api is from anthropic
function is_anthropic_openrouterf
{
	((OPENROUTER)) || return;
	[[ ${MOD##*[/]} = *claude-* ]] || [[ ${MOD} = *anthropic/* ]];
}

#is claude new thinking method?
function is_claude_new_thinkingf
{
	case "${1:-${MOD##*[/]}}" in
	claude-[1-3]*|claude-instant*|\
	claude-opus-[1-4]|claude-opus-4[.-][0-5]*|\
	claude-sonnet-[1-4]|claude-sonnet-4[.-][0-5]*|\
	claude-haiku-[1-4]|claude-haiku-4[.-][0-5]*|\
	claude*-[Mm]ythos*|claude*-[Ff]able*)
		! :;;
	*) 	:;;
	esac
}
#https://platform.claude.com/docs/en/build-with-claude/adaptive-thinking

#set runtime config
function set_conff
{
    typeset varname optchange foo var env ret

    if ! command -v dialog >/dev/null 2>&1
    then  _warmsgf 'Err:' "command \`dialog' is required!";
          return 1;
    fi

    env=$(INSTRUCTION= INSTRUCTION_CHAT= HELP=; declare -p)'
'USRLOG=\"${USRLOG/"$HOME"/"~"}\"'
'WARGS=\"${WARGS[*]}\"'
'ZARGS=\"${ZARGS[*]}\";

    foo=$(
        if ((ANTHROPICAI))
        then  reason_label="Budget Tokens:"
        elif ((GOOGLEAI))
        then  reason_label="Think Effort:"
        else  reason_label="Reason Effort:"
        fi

        if ((OPTLOG))
        then  logfile=( "Log File Path:"  42 2 "${USRLOG/"$HOME"/"~"}"  42 22 50 $((${#USRLOG}+10)) );
        else  logfile=( );
        fi

        dialog --help-button \
        --backtitle "ChatGPT Configuration" \
        --title "Runtime Options" \
        --form "Model & Interface" \
        0 78 0 \
        "Model Name:"          1 2 "$MOD"           1 22 30 0 \
        "Model Capacity:"      2 2 "$MODMAX"        2 22 10 0 \
        "Response Max:"        3 2 "$OPTMAX"        3 22 10 0 \
        "Resp Max Disable:"    4 2 "$OPTMAX_NILL"   4 22  2 0 \
        "Multimodal:"          5 2 "$MULTIMODAL"    5 22  2 0 \
        "Stream Response:"     6 2 "$STREAM"        6 22  2 0 \
        "$reason_label"        7 2 "$REASON_EFFORT" 7 22 10 0 \
        "Model Verbosity:"     8 2 "$VERBOSITY"     8 22 10 0 \
        \
        "Temperature:"        10 2 "$OPTT"        10 22  6 0 \
        "Top_k:"              11 2 "$OPTKK"       11 22  6 0 \
        "Top_p:"              12 2 "$OPTP"        12 22  6 0 \
        "Min_p:"              13 2 "$OPT_MINP"    13 22  6 0 \
        "Presence Penalty:"   14 2 "$OPTA"        14 22  6 0 \
        "Frequency Penalty:"  15 2 "$OPTAA"       15 22  6 0 \
        "Repetition Penalty:" 16 2 "$OPT_REPEAT"  16 22  6 0 \
        "Seed:"               17 2 "$OPTSEED"     17 22 25 0 \
        \
        "Text Folding:"       19 2 "$OPTFOLD"     19 22  2 0 \
        "Clipboard Mode:"     20 2 "$OPTCLIP"     20 22  2 0 \
        \
        "Text Editor:"        22 2 "${VISUAL:-$EDITOR}" 22 22 $((${#VISUAL}+22)) 0 \
        "CLI Web Browser:"    23 2 "$BROWSER"     23 22 25 0 \
        \
        "Markdown Enable:"    25 2 "$OPTMD"       25 22  2 0 \
        "Markdown Command:"   26 2 "$MD_CMD"      26 22 $((${#MD_CMD}+22)) 0 \
        \
        "Speech-To-Text:"     28 2 "$OPTW"        28 22  2 0 \
        "STT Model:"          29 2 "$(
            if is_whisper_groqf; then echo "$MOD_AUDIO_GROQ"; elif is_whisper_mistralf; then echo "$MOD_AUDIO_MISTRAL"; else echo "$MOD_AUDIO"; fi
	  )"                                      29 22 30 0 \
        "STT Args:"           30 2 "${WARGS[*]}"  30 22 $((${#WARGS[${#WARGS[@]}?${#WARGS[@]}-1:0]}+30)) 0 \
        "STT Model Temp:"     31 2 "$OPTTW"       31 22  6 0 \
        "*Groq STT:"          32 2 "$WHISPER_GROQ"    32 22  3 0 \
        "*Mistral STT:"       33 2 "$WHISPER_MISTRAL" 33 22  3 0 \
        \
        "Text-To-Speech:"     35 2 "$OPTZ"        35 22  2 0 \
        "TTS Model:"          36 2 "$(is_tts_groqf &&
            echo "$MOD_SPEECH_GROQ" || echo "$MOD_SPEECH"
	  )"                                      36 22 30 0 \
        "TTS Args:"           37 2 "${ZARGS[*]}"  37 22 $((${#ZARGS[${#ZARGS[@]}?${#ZARGS[@]}-1:0]}+30)) 0 \
        "TTS Voice:"          38 2 "$(is_tts_groqf &&
	    echo "$OPTZ_VOICE_GROQ" || echo "$OPTZ_VOICE"
	  )"                                      38 22 30 0 \
        "*Groq TTS:"          39 2 "$SPEECH_GROQ" 39 22  3 0 \
        \
        "Text Log Enable:"    41 2 "$OPTLOG"      41 22  2 60 \
        "${logfile[@]}" \
        2>&1 >/dev/tty </dev/tty;
    )
    ret=$?;  #help: 2, esc: 255

    if ((!ret)) && ((${#foo}))
    then
        _clr_dialogf;
        for varname in MOD MODMAX OPTMAX OPTMAX_NILL MULTIMODAL STREAM \
	    REASON_EFFORT VERBOSITY OPTT OPTKK OPTP OPT_MINP \
	    OPTA OPTAA OPT_REPEAT OPTSEED OPTFOLD \
            OPTCLIP VISUAL BROWSER OPTMD MD_CMD OPTW \
            $(if is_whisper_groqf; then echo "MOD_AUDIO_GROQ"; elif is_whisper_mistralf; then echo "MOD_AUDIO_MISTRAL"; else echo "MOD_AUDIO"; fi) \
            WARGS OPTTW WHISPER_GROQ WHISPER_MISTRAL OPTZ \
            $(is_tts_groqf && echo "MOD_SPEECH_GROQ" || echo "MOD_SPEECH") \
            ZARGS \
            $(is_tts_groqf && echo "OPTZ_VOICE_GROQ" || echo "OPTZ_VOICE") \
            SPEECH_GROQ OPTLOG $( ((OPTLOG)) && echo "USRLOG" )
        do
            read -r var;

            #set variables only when value changes or is cleared
            if if ((${#var}))
               then
                    [[ $env != *"$varname=\"$var\""* ]]
               else
                    [[ $env = *[$' \n']"$varname"* ]] ||
                    [[ $env = *[$' \n']"$varname=\"\""* ]] ||
                    [[ $env$'\n' = *[$' \n']"$varname"$'\n'* ]] &&
                    [[ $env = *"$varname=\""[!\"]* ]]
               fi
            then
                optchange=1;
                case "$varname" in MOD|MD_CMD|[WZ]ARGS)  :;;
                    *)  eval "$varname=\$var";;
                esac;

                case "$varname" in
                    MOD)
                        cmdf /model "${var:-$MOD}";
                        ;;
                    WHISPER_GROQ)
                        ((GROQAI+MISTRALAI)) || continue;
                        ((WHISPER_GROQ>0)) && ((MISTRALAI)) && WHISPER_MISTRAL=-1;
                        ((WHISPER_MISTRAL>0)) && [[ -n $WHISPER_GROQ ]] && WHISPER_GROQ=-1;
                        ;;
                    WHISPER_MISTRAL)
                        ((MISTRALAI+GROQAI)) || continue;
                        ((WHISPER_MISTRAL>0)) && ((GROQAI)) && WHISPER_GROQ=-1;
                        ((WHISPER_GROQ>0)) && [[ -n $WHISPER_MISTRAL ]] && WHISPER_MISTRAL=-1;
                        ;;
                    STREAM)
                        ((++STREAM));
                        cmdf /stream;
                        ;;
                    OPTMD)
                        ((++OPTMD));
                        cmdf /markdown;
                        ;;
                    MD_CMD)
                        if ((${#var}))
                        then  cmdf /markdown "$var";
                        else  MD_CMD=;
                        fi
                        ;;
                    OPTFOLD)
                        ((++OPTFOLD));
                        cmdf /fold;
                        ;;
                    OPTCLIP)
                        ((++OPTCLIP));
                        cmdf /clipboard;
                        ;;
                    OPTA)
                        OPTA_AUTO= OPTA_REASON=;
                        ;;
                    OPTAA)
                        OPTAA_REASON=;
                        ;;
                    OPTT)
                        OPTT_REASON=;
                        ;;
                    OPTMAX)
                        OPTMAX_REASON= OPTMM=$OPTMAX;
                        ;;
                    OPTW)
                        ((++OPTW));
                        cmdf /whisper;
                        ;;
                    WARGS)
                        if ((${#var}))
                        then  cmdf /whisper "$var";
                        else  WARGS=();
                        fi
                        ;;
                    OPTZ)
                        ((++OPTZ));
                        cmdf /tts;
                        ;;
                    ZARGS)
                        if ((${#var}))
                        then  cmdf /tts "$var";
                        else  ZARGS=();
                        fi
                        ;;
                    OPTLOG)
                        ((++OPTLOG));
                        cmdf /log;
                        ;;
                    USRLOG)
                        [[ "$USRLOG" = \~\/* ]] && USRLOG="$HOME/${USRLOG:2}";
                        ;;
                esac
            fi
        done <<<"$foo";
        if ((optchange))
        then    sysmsgf 'Runtime changes applied!';
                ((WHISPER_GROQ>0)) && ((MISTRALAI)) && WHISPER_MISTRAL=-1;
                ((WHISPER_MISTRAL>0)) && ((GROQAI)) && WHISPER_GROQ=-1;
        else    sysmsgf 'No changes';
        fi
    elif ((ret==2))  #help
    then
        dialog --colors \
        --backtitle "ChatGPT Configuration" \
	--title "Help & Tips" --msgbox \
	"$CONF_DIALOG" 40 80  >/dev/tty 2>&1;
	ret=$?;

	_clr_dialogf;
        ((ret)) || set_conff "$@";
    else
        _clr_dialogf;
        ! _warmsgf 'Err:' 'configuration setup abort';
    fi
}
#https://github.com/gptme/gptme/issues/591

CONF_DIALOG="\Zr# RUNTIME OPTIONS #\ZR

\ZuGENERAL\ZU
  Use \ZbTAB\ZB and \ZbShift-TAB\ZB to navigate between fields and buttons.
  Press \ZbENTER\ZB or select \ZbOK\ZB to save.
  Press \ZbESC\ZB to cancel and exit without saving.

  Enabling features like STT or TTS may update or reveal sub-options.
  To see them, \Zbrun '!conf'\ZB again.  To unset eligible form options,
  \Zbclear their fields\ZB.

\ZuFIELD TYPES\ZU
  Most fields accept a specific type of value:

  * \ZbBoolean (0/1)\ZB:
    Fields like '\ZbStream Response\ZB', '\ZbText Folding\ZB', and '\ZbSTT\ZB' are toggled with \Zb0\ZB (false) or \Zb1\ZB (true).

  * \ZbInteger\ZB:
    '\ZbModel Capacity\ZB' and '\ZbResponse Max\ZB' usually require large whole numbers.

  * \ZbFloat\ZB:
    '\ZbTemperature\ZB', '\ZbTop_p\ZB', and '\ZbPenalty fields\ZB' accept decimal values (e.g., \Zb0.7\ZB).

\ZuSPECIAL FIELDS & LOGIC\ZU

  * \ZbResponse Max / Disable\ZB:
    '\ZbResponse Max\ZB' must be a positive number (e.g., 4086).
    It can only be \Zb0\ZB (tokens) if '\ZbResp Max Disable\ZB' is set to \Zb1\ZB (true) and the model/API accepts not including the '\Zbmax response token\ZB' parameter.

  * \ZbReasoning / Thinking / Effort\ZB:
    This field's meaning \ZbCHANGES\ZB based on the API provider:
    - For \ZbAnthropic\ZB:  Set an \Zbinteger\ZB as reasoning budget.
    - For \ZbGoogle\ZB:  Set a positive \Zbinteger\ZB; \Zb0\ZB to turn off; \Zb-1\ZB for dynamic thinking.
    - For \ZbOpenAI\ZB:  Set effort as \Zbnone\ZB, \Zbminimal\ZB, \Zblow\ZB, \Zbmedium\ZB, \Zbhigh\ZB, or \Zbxhigh\ZB.

  * \ZbMultimodal\ZB:
    This option accepts three values:
    - \Zb0\ZB: Off (default text-only model)
    - \Zb1\ZB: Vision capable (image input)
    - \Zb2\ZB: Audio capable (native audio input)

  * \ZbOverrides (*)\ZB:
    Fields such as  '\ZbGroq STT\ZB', '\ZbMistral STT\ZB', and '\ZbGroq TTS\ZB' are \Zbbooleans\ZB.
    Setting any of these to \Zb1\ZB (true) prefers the use of that specific service for the task, while \Zb-1\ZB avoids it."

#dynamic window title
#outer title / inner name
function set_titlef
{
	[[ -t 1 ]] || return
	((OPTEXIT)) && return
	((OPTC+MTURN+OPTCMPL+OPTSUFFIX+RESPONSES_API)) || return

	if [[ -n $TMUX ]]
	then
		printf '\033]0;%s\007' "$SCRIPT_NAME" >&2;
		tmux rename-window "$1" >&2;
	elif [[ -n $STY ]] || [[ $TERM = *"screen"* ]]
	then
		printf '\033]0;%s\007' "$SCRIPT_NAME" >&2;
		printf '\033k%s\033\\' "$1" >&2;
	else
		printf '\033]0;%s%s%s\007' "$SCRIPT_NAME" "${SCRIPT_NAME:+${1:+ - }}" "$1" >&2;
	fi
}

# Nill, null, none, inf; Nil, nul; -N---, --- (chat);
GLOB_NILL='?(-)?([Nn])[OoIiUu][NnLl][EeLlFf]' GLOB_NILL2='?(-)?([Nn])[IiUu][Ll]' GLOB_NILL3='?(-)?([Nn])-*(-)'
function set_maxtknf
{
	typeset buff
	set -- "${*:-$OPTMAX}";
	set -- "${1##[+-]}"; set -- "${1%%[+-]}";

	case "$1" in
		$GLOB_NILL|$GLOB_NILL2|$GLOB_NILL3|\
		0|*[/-]0|0[/-]*|*[/-]0[/-]*)
			set -- "${1//[\/-]0[\/-]/-}"; set -- "${1%%[/-]0}"
			set -- "${1##0[/-]}"; set -- "${1##*[!0-9]}"
			((10#${1:-0})) && MODMAX="$1"
			((OPTMAX_NILL && OPTMAX)) &&
			    unset OPTMAX_NILL || OPTMAX_NILL=1 ;;
		*[0-9][!0-9][0-9]*)
			OPTMAX="${1##${1%[!0-9]*}}" MODMAX="${1%%"$OPTMAX"}"
			OPTMAX="${OPTMAX##*[!0-9]}" MODMAX="${MODMAX##*[!0-9]}"
			unset OPTMAX_NILL OPTMAX_REASON ;;
		*[0-9]*)
			OPTMAX="${1//[!0-9]}"; unset OPTMAX_NILL OPTMAX_REASON ;;
		'') 	OPTMAX="${OPTMAX:-${OPTMAX_DEF:-4096}}" ;;
	esac
	if ((MODMAX>0 && OPTMAX>MODMAX))
	then 	buff="$MODMAX" MODMAX="$OPTMAX" OPTMAX="$buff"
	fi
	if ((CMD_ENV && !OPTMAX_NILL)) && [[ $1 = *[1-9]* ]]
	then 	OPTMM=$OPTMAX;  #mark as explicit setting
	fi
}

#set the markdown command
function set_mdcmdf
{
	typeset cmd;
	unset MD_CMD_UNBUFF;
	((STREAM)) || unset STREAM;
	trim_lrf "${*:-$MD_CMD}" "$SPC";
	set -- "$TRIM";

	if ! command -v "${1%% *}" &>/dev/null
	then 	for cmd in "bat" "pygmentize" "glow" "mdcat" "mdless"
		do 	command -v $cmd &>/dev/null || continue;
			set -- $cmd; break;
		done;
	fi

	case "$1" in
		bat) 	MD_CMD_UNBUFF=1  #line-buffer support
			function mdf {
			  [[ -t 1 || OPTMD -gt 1 ]] && set -- --color always "$@";
			  bat --paging never --language md --style plain "$@" | foldf;
			}
			;;
		bat*) 	eval "function mdf { 	$* \"\$@\" ;}"
			MD_CMD_UNBUFF=1
			;;
		pygmentize)
			function mdf { 	pygmentize ${STREAM:+-s} -l md "$@" | foldf ;}
			MD_CMD_UNBUFF=1
			;;
		pygmentize*)
			eval "function mdf { 	$* \"\$@\" | foldf ;}"
			[[ $* = *-s* ]] && MD_CMD_UNBUFF=1
			;;
		glow*|mdcat*|mdless*|*)
			command -v "${1%% *}" &>/dev/null || return 1;
			eval "function mdf { 	$* ;}";
			;;
	esac; MD_CMD="${1%% *}";
	#turn off folding for some software
	case "$1" in mdless*|less*|bat?*|cat*) OPTFOLD=1; cmdf /fold;; esac;
}
function mdf { 	cat ;}

#set a terminal web browser
function set_browsercmdf
{
	typeset cmd;
	if ((${#BROWSER})) && command -v "${BROWSER%% *}" &>/dev/null
	then 	_set_browsercmdf "$BROWSER";
	else 	for cmd in "w3m" "elinks" "links" "lynx" "curl"
		do 	command -v $cmd &>/dev/null || continue;
			_set_browsercmdf $cmd && return;
		done; false;
	fi;
}
function set_jbrowsercmdf
{
	typeset cmd;
	for cmd in "google-chrome-stable" "google-chrome" "chromium" "chromium-browser" "ungoogled-chromium" "brave"
	do 	command -v $cmd &>/dev/null || continue;
		_set_browsercmdf $cmd && return;
	done; false;
}
function _set_browsercmdf
{
	case "$1" in
		w3m*) 	printf '%s' "w3m -T text/html -dump";;
		lynx*) 	printf '%s' "lynx -force_html -nolist -dump -stdin";;
		elinks*) printf '%s' "elinks -force-html -no-references -dump";;
		links*) printf '%s' "links -force-html -dump";;
		google-chrome*|chromium*|ungoogled-chromium*|brave*)
			printf '%s' "${1%% *} --disable-gpu --headless --dump-dom";;
		*) 	printf '%s' "curl -f -L --compressed --insecure --cookie non-existing --header \"$UAG\"";;
	esac;
}

#set temporary cache directory
function set_tmpf
{
	CACHEDIR=$(TMPDIR=${CACHEDIR:-${TMPDIR:-/tmp}} mktemp -d) ||
	CACHEDIR=$(mktemp -d) || return;
	OUTDIR="$CACHEDIR" FILECHAT=;

	cache_copyf "$FILE" "${CACHEDIR%%/}/${FILE_DEF##*/}";
	((OPTW)) && cache_copyf "$FILEINW" "${CACHEDIR%%/}/${FILEINW_DEF##*/}";
	((OPTX)) && if [[ -s "$FILETXT" ]]
	then 	cache_copyf "$FILETXT" "${CACHEDIR%%/}/${FILETXT_DEF##*/}";
	else 	cache_copyf "$FILETXT_DEF" "${CACHEDIR%%/}/${FILETXT_DEF##*/}";
	fi

	#remember own files before replacing the previous cache paths
	shopt -s nullglob;
	CACHE_FILES_RM+=(
		"${FILE_DEF%.*}.$$".*  "${FILESTREAM_DEF%.*}.$$".*
		"${FILEFIFO_DEF%.*}.$$".*  "${FILETXT_DEF%.*}.$$".*
		"${FILEINW_DEF%.*}.$$".*  "${FILE_DEF%/*}"/*.tmp."$$"?(.*)
	);
	shopt -u nullglob;

	set_pathsf &&  #reset file paths!
	CACHE_FILES_RM+=( "$FILEFIFO" "${FILE%.*}.block.json" );
}
#umask 077

#check input and run a chat command
function cmdf
{
	typeset append filein fileinq outdir urlq ans buff out var wc xskip pid m n
	typeset -a argv args arr;
	((${#HARGS})) || typeset HARGS;  #args for shell history (priority)
	#deal with cmdf() recursive calls:
	((CMD_ENV)) && typeset SKIP_SH_HIST=1; typeset CMD_ENV=${CMD_ENV:-1};
	[[ "${1:0:128}${2:0:64}" = *([$IFS:])[/!-]* ]] || return;
	printf "${NC}" >&2;

	argv=("$@");  #original user args
	trim_lf "$1" "*([$IFS:])?([/!])";
	set -- "$TRIM" "${@:2}";
	args=("$@"); set -- "$*";

	case "${1:0:128}${2:0:64}" in
		$GLOB_NILL|$GLOB_NILL2|$GLOB_NILL3|0|[0-9]*[/-]0|0[/-]*|[0-9]*[/-]0[/-]*)
			((++OPTMAX_NILL)) ;((OPTMAX_NILL%=2));
			((OPTMAX_NILL)) || unset OPTMAX_NILL;
			((!OPTMAX_NILL && OPTMAX<1)) && OPTMAX=${OPTMAX_DEF:-4096}  #M#
			cmdmsgf 'Response' "$( ((OPTMAX_NILL && !ANTHROPICAI)) && echo "inf" || echo "$OPTMAX") tkns";  #W#
			;;
		-.[0-9]*|-[0-9]*.*|.*[0-9]*|[0-9]*.*|[/!].*[0-9]*|[/!][0-9]*.*|--.*[0-9]*|--[0-9]*.*)
			set -- "${*##*([$IFS/!-])}";
			cmdf /temperature "$@";
			return;
			;;
		-[0-9]*|[0-9]*|-M*|[Mm]ax*|\
		-N*|[Mm]odmax*|[/!][0-9]*|--[0-9]*)
			if [[ $1 != @(-[MN]|[Mm]ax|[Mm]odmax)$SPC ]]
			then
			case "$*" in
			    -N*|[Mm]odmax*|[/!]*|--*)  #model capacity
				set -- "${*##@([Mm]odmax|-N|[/!]|--)$SPC}"; set -- "${*%%$SPC}";
			        if [[ $* = NN* ]]
			        then  [[ $* = NNN* ]] && typeset MODEL_SPECS_DISABLE=0 \
			            || typeset MODEL_SPECS_DISABLE=-1;
			            typeset LITELLM_MODEL_SPECS_DISABLE=-1;
			            [[ -f $FILELITELLM ]] \
			            && mv -fv -- "${FILELITELLM}" "${FILELITELLM%.*}.old.${FILELITELLM##*.}" >&2;
			            model_capf "$MOD";
			        elif [[ $* = N ]]
			        then  typeset MODEL_SPECS_DISABLE=-1;
			            typeset LITELLM_MODEL_SPECS_DISABLE=0;
			            model_capf "$MOD";
			        elif [[ $* = n ]]
			        then  typeset MODEL_SPECS_DISABLE=1;
			            typeset LITELLM_MODEL_SPECS_DISABLE=1;
			            model_capf "$MOD";
			        elif [[ $* = *[!0-9]* ]]
			        then  set_maxtknf "$*";
			        else  MODMAX="$*";
			        fi
				;;
			    *)  #response max
				set -- "${*##?([Mm]ax|-M)$SPC}";
				set_maxtknf "${*%%$SPC}";
				;;
			esac;
			((MODMAX<=0 || OPTMAX<MODMAX)) || ((OPTMAX=(MODMAX/2)+1));
			fi;
			cmdmsgf 'Response / Capacity' "$( ((OPTMAX_NILL && !ANTHROPICAI)) && echo "inf" || echo "$OPTMAX") / $MODMAX tkns"
			;;
		multimodal|[/!-]multimodal|--multimodal|\
		vision|[/!-]vision|--vision|\
		audio|[/!-]audio|--audio)
			((++MULTIMODAL)); ((MULTIMODAL%=3))
			case "${MULTIMODAL}" in 2) 	var=audio;; 1) 	var=vision;; *) 	var=text;; esac;
			cmdmsgf "Multimodal Model [${var}]" $(_onoff $MULTIMODAL)
			;;
		awe|awe[\ -]*|awesome|awesome[\ -]*)
			case "$*" in *[\ -]zh*) var=%;; *) var=/;; esac;
			trim_lf "$*" "@(awesome|awe)?([\ -]zh)$SPC";
			cmdf "-S${var}${TRIM}";
			return;
			;;
		-a*|presence*|pre*)
			var=${1##@(-a|presence-penalty|presence|pre)$SPC}; var=${var%%$SPC};
			case "$var" in
			    '')  :;;
			    -0|unset|none)  OPTA= OPTA_AUTO= OPTA_REASON= ;;
			    *)   var=${var//[!0-9.-]};
			         [[ -z $var ]] || { OPTA=$var OPTA_AUTO= OPTA_REASON=; fix_dotf OPTA; };;
			esac;
			cmdmsgf 'Presence Penalty' "$OPTA"
			;;
		-A*|frequency*|freq*)
			var=${1##@(-A|frequency-penalty|frequency|freq)$SPC}; var=${var%%$SPC};
			case "$var" in
			    '')  :;;
			    -0|unset|none)  OPTAA= OPTAA_REASON= ;;
			    *)   var=${var//[!0-9.-]};
			         [[ -z $var ]] || { OPTAA=$var OPTAA_REASON=; fix_dotf OPTAA; };;
			esac;
			cmdmsgf 'Frequency Penalty' "$OPTAA"
			;;
		repetition*|repeat*)
			[[ ${1//[$IFS]} = *@(-[0-0]|none|unset) ]] && OPT_REPEAT= && set --;
			set -- "${*##@(repetition-penalty|repeat-penalty|repetition|repeat)*([$IFS])}";
			set -- "${*//[!0-9.-]}"
			OPT_REPEAT="${*:-$OPT_REPEAT}"
			fix_dotf OPT_REPEAT
			cmdmsgf 'Repetition Penalty' "$OPT_REPEAT"
			;;
		-C)
			ckmarkf;
			BREAK_SET= OPTRESUME=1 INSTRUCTION_OLD=${INSTRUCTION:-$INSTRUCTION_OLD} INSTRUCTION= GINSTRUCTION=;
			cmdmsgf "Session Continue" $(_onoff ${OPTRESUME:-0});
			;;
		-c)
			((EPN==12)) && MOD=${MOD_RESPONSES:-$MOD} MOD_RESPONSES=;
			((OPTC)) && { 	cmdf -cc; return ;}
			OPTC=1 EPN=0 OPTCMPL= STURN= RESPONSES_API= ;
			cmdmsgf "Endpoint[$EPN]" "Text Chat Completions$(printf "${NC}") [${ENDPOINTS[EPN]:-$BASE_URL}]";
			;;
		-cc)
			((EPN==12)) && MOD=${MOD_RESPONSES:-$MOD} MOD_RESPONSES=;
			((OPTC>1)) && { 	cmdf -d; return ;}
			OPTC=2 EPN=6 OPTCMPL= STURN= RESPONSES_API= ;
			cmdmsgf "Endpoint[$EPN]" "Chat Completions$(printf "${NC}") [${ENDPOINTS[EPN]:-$BASE_URL}]";
			;;
		cache)
			# Anthropic cache control
			if ((ANTHROPICAI_CACHE_CONTROL_DISABLE>0))
			then 	ANTHROPICAI_CACHE_CONTROL_DISABLE=0;
				ANTHROPICAI_CACHE_CONTROL_TTL="";  #api defaults
				var="enabled (TTL 5 min)";
			elif ((ANTHROPICAI_CACHE_CONTROL_DISABLE<=0)) &&
				[[ ${ANTHROPICAI_CACHE_CONTROL_TTL:-5m} = 5m ]]
			then 	ANTHROPICAI_CACHE_CONTROL_DISABLE=0;
				ANTHROPICAI_CACHE_CONTROL_TTL="1h";
				var="enabled (TTL 1 hour)";
			else 	ANTHROPICAI_CACHE_CONTROL_DISABLE=1;
				ANTHROPICAI_CACHE_CONTROL_TTL="";
				var="disabled";
			fi;
			_cmdmsgf "Anthropic: Prompt Cache" "$var";
			;;
		[/!]clot)
			OPTK=1 cmdf /clot;
			return;
			;;
		clot)
			((OPTK)) && {  #no colours
				typeset -a SGR_ATTRS SGR_FG_COLORS SGR_BG_COLORS;
				SGR_ATTRS=(0); SGR_FG_COLORS=(0); SGR_BG_COLORS=(0);
			}

			for ((m=0;m<LINES;m++))
			do 	var=;
				for ((n=0;n<COLUMNS/${#MSG[0]};n++))
				do 	hellof '' >&2;
					((var+=${#MSG[0]}));
				done;

				n=3;
				while ((COLUMNS>var))
				do 	for ((n=n;n<=${#MSG[0]};n++))
					do 	if ((COLUMNS-var >= ${#MSG[0]}/n))
						then 	hellof '' $(( ${#MSG[0]} - (${#MSG[0]}/n) )) >&2;
							((var+= ${#MSG[0]}/n ));
						fi;
					done;
				done;
				echo >&2;
			done;
			;;
		-[dD]|-[dD][dD])
			((EPN==12)) && MOD=${MOD_RESPONSES:-$MOD} MOD_RESPONSES=;
			((!OPTC)) && { 	cmdf -c; return ;}
			OPTC= EPN=0 OPTCMPL=1 STURN= RESPONSES_API= ;
			cmdmsgf "Endpoint[$EPN]" "Text Completions$(printf "${NC}") [${ENDPOINTS[EPN]:-$BASE_URL}]";
			;;
		break|br|new)
			if ((OPTV==100))
			then 	BREAK_SET=1;
			else 	break_sessionf;
			fi;
			[[ -n ${INSTRUCTION_OLD:-$INSTRUCTION} ]] && {
			  ((OPTV==100)) || _sysmsgf 'INSTRUCTION:' "\`\`${INSTRUCTION_OLD:-$INSTRUCTION}''" 2>&1 | foldf >&2
			  ((GOOGLEAI)) && GINSTRUCTION=${INSTRUCTION_OLD:-${INSTRUCTION:-$GINSTRUCTION}} GINSTRUCTION_PERM=${GINSTRUCTION:-$GINSTRUCTION_PERM} INSTRUCTION= ||
			  INSTRUCTION=${INSTRUCTION_OLD:-$INSTRUCTION};
			}; xskip=1;
			unset MAX_PREV WCONTEXT MAIN_LOOP HIST_LOOP TOTAL_OLD \
			  REPLY_CMD_DUMP RESUBW REPLY_CMD TRAP_WEDIT TRAP_EDIT BAD_RES EDIT PREPEND SKIP_SH_HIST \
			  PSKIP XSKIP WSKIP SKIP JUMP REGEN INT_RES MEDIA MEDIA_IND MEDIA_CMD_IND BLOCK_CMD;
			;;
		block*|blk*)
			trap "trap 'exit 130' INT; printf \"\n[abort]\n\" >&2; return 0;" INT;

			trim_lf "$*" "@(block|blk)$SPC"
			set -- "$TRIM"

			_printbf '>';
			readf -i "${BLOCK_USR}${1:+ }${1}" BLOCK_USR </dev/tty;

			((${#BLOCK_USR})) && {
				trim_rf "$BLOCK_USR" $',*([\n\t ])';
				BLOCK_USR="$TRIM";
			}; echo >&2;

			trap 'exit 130' INT;
			cmdmsgf 'User Block' "${BLOCK_USR:-unset}";
			;;
		effort*|budget*|think*)
			set -- "${*##@(effort|budget|think)$SPC}"
			var=${1%%$SPC};
			case "$var" in
			    '')  :;;
			    set|toggle|true)
			        if ((${#REASON_EFFORT}))
				then  [[ $var != toggle ]] || REASON_EFFORT=;
				elif { ((ANTHROPICAI)) && ! is_claude_new_thinkingf "${MOD##*/}"; } ||
				{ 	((GOOGLEAI)) && [[ ${MOD##*/} = *gemini-[12]* ]] ;}
			        then  REASON_EFFORT=16000;
			        else  REASON_EFFORT="high";
			        fi;;
			    -0|auto|unset|false)  REASON_EFFORT= ;;
			    *)  REASON_EFFORT=$var;;
			esac;
			cmdmsgf 'Reasoning Effort' "${REASON_EFFORT:-unset}";
			;;
		fold|wrap|no-fold|no-wrap)
			((++OPTFOLD)) ;((OPTFOLD%=2))
			cmdmsgf 'Folding' $(_onoff $OPTFOLD)
			;;
		-g|-G|stream|no-stream)
			((++STREAM)) ;((STREAM%=2))
			((STREAM)) || unset STREAM;
			cmdmsgf 'Streaming' $(_onoff ${STREAM:-0})
			;;
		-h|h|help|-\?|\?)
			var=$(sed -n -e 's/^   //' -e '/^[[:space:]]*-----* /,/^[[:space:]]*‡/p' <<<"$HELP");
			less -S <<<"${var}" >&2; xskip=1;
			;;
		-h\ *|h\ *|[/!]h*|help?*|-\?*|\?*)
			set -- "${*##@(-h|h|[/!]h|help|\?)$SPC}";
			[[ $1 = [/!-]* ]] && set -- "[/!-][/!-]*${1:1}";  #more relevant matches
			if ((${#1}<2)) ||
				! grep --color=always -i -e "${1%%${NL}*}" <<<"$(cmdf -h 2>&1)" >&2;
			then 	cmdf -h; return;
			fi; xskip=1
			;;
		-H|H|history|hist)
			_edf "$FILECHAT"
			ckmarkf; du -h "$FILECHAT" >&2 2>/dev/null;
			((REGEN)) && cmdmsgf 'Regenerate' "OFF"
			REPLY_OLD= REGEN= TOTAL_OLD= MAX_PREV= xskip=1
			;;
		-H[0-9\ ]*|H[0-9\ ]*|history[0-9\ ]*|hist[0-9\ ]*)
			set -- "${*##@(-H|H|history|hist)*(\ )}";
			tail -n ${1:-8} "$FILECHAT" | sed $'s/\t/ /g' | cut -c1-$COLUMNS | grep --color=auto -e $'^[#0-9:T\t\ -]*' -e '^' ||
			{ 	((CMD_ENV==200)) || CMD_ENV=200 cmdf -H 10; return ;}  #fallback
			;;
		-HH|-HHH*|HH|HHH*)
			typeset HIST="" HIST_C="";
			[[ $* = ?(-)HHH* ]] && typeset OPTHH=3

			#this trap may not work reliably but is better than nothing
			trap "trap 'exit 130' INT; printf \"\n[abort]\n\" >&2; return 130;" INT;

			Q_TYPE="\\n${Q_TYPE}" A_TYPE="\\n${A_TYPE}" \
			  MOD= OLLAMA= TKN_PREV= MAX_PREV= OPTHH=${OPTHH:-1} set_histf;

			trap "trap 'exit 130' INT; printf \"\n[abort]\n\" >&2;" INT;
			var=$( trap 'exit 130;' INT; usr_logf "$(unescapef "$HIST")" )

			if ((OPTMD))
			then 	set_mdcmdf "$MD_CMD";
				mdf <<<"$var" >&2 2>/dev/null;
			else 	printf "\\n---\\n%s\\n---\\n" "$var" >&2;
			fi

			((OPTCLIP)) && ${CLIP_CMD:-false} <<<"$var" && echo 'Clipboard set!' >&2

			trap 'exit 130' INT;
			;;
		-PP*\|*|PP*\|*|[/!]PP*)
			cmdf -HHH 2>&1 | less >&2;
			return;
			;;
		-P*\|*|P*\|*|[/!]P*|\
		[/!]print*|print*\|*)
			cmdf -HH 2>&1 | less >&2;
			return;
			;;
		-P|P|print)
			cmdf -HH;
			return;
			;;
		-PP*|PP*)
			cmdf -HHH;
			return;
			;;
		-j*|seed*)
			var=${1##@(-j|seed)$SPC}; var=${var%%$SPC};
			case "$var" in
			    '')  :;;
			    -0|none|unset|false)  OPTSEED=;;
			    *)  OPTSEED=$var;;
			esac;
			cmdmsgf 'Seed' "$OPTSEED"
			;;
		j|jump)
			if ((OPTCMPL || !EPN))
			then
				cmdmsgf 'Jump' 'append response primer'
				JUMP=1 REPLY=
			else
				cmdf //jump;
				return;
			fi
			return 179
			;;
		[/!]j|[/!]jump|J|Jump)
			if ((OPTCMPL || !EPN))
			then
				cmdmsgf 'Jump' 'no response primer';
			else
				echo '[jump]' >&2;
			fi
			JUMP=2 REPLY=
			return 180
			;;
		-K*|top[Kk]*|top[_-][Kk]*)
			[[ ${1//[$IFS]} = *@(-[0-0]|none|unset) ]] && OPTKK= && set --;
			set -- "${*//[!0-9.]}"
			OPTKK="${*:-$OPTKK}"
			cmdmsgf 'Top_K' "$OPTKK"
			;;
		min[Pp]*|min[_-][Pp]*)
			[[ ${1//[$IFS]} = *@(-[0-0]|none|unset) ]] && OPT_MINP= && set --;
			set -- "${*##@(min[_-][Pp]|min[Pp])*([$IFS])}"
			set -- "${*//[!0-9.-]}"
			OPT_MINP="${*:-$OPT_MINP}"
			fix_dotf OPT_MINP
			cmdmsgf 'Min_P' "$OPT_MINP"
			;;
		keep-alive*|ka*)
			set -- "${*//[!0-9.]}"
			OPT_KEEPALIVE="${*:-$OPT_KEEPALIVE}"
			cmdmsgf 'Keep_alive' "$OPT_KEEPALIVE"
			;;
		-L*|log*)
			set -- "${*##@(-L|log)$SPC}";
			((OPTLOG)) && [[ -n $* ]] && OPTLOG= ;
			((++OPTLOG)); ((OPTLOG%=2));
			cmdmsgf 'Logging' $(_onoff $OPTLOG);
			((OPTLOG)) && {
			  if [[ -d "$*" ]]
			  then 	USRLOG="${*%%/}/${USRLOG##*/}"
			  else 	USRLOG="${*:-${USRLOG}}"
			  fi
			  [[ "$USRLOG" = '~'* ]] && USRLOG="${HOME}${USRLOG##\~}"
			  _cmdmsgf 'Log file' "\`${USRLOG/"$HOME"/"~"}\`";
			};
			;;
		-l*|models|list[\ -]models)
			set -- "${*##@(-l|models|list[\ -]models)*([$IFS])}";
			list_modelsf "$*" >&2 || list_models_errf "$*" >&2;
			;;
		-m*|model*|mod*)
			set -- "${*##@(-m|model|mod)}"; set -- "${1//[$IFS]}"
			if ((${#1}<3))
			then 	pick_modelf "$1" || MOD=${1:-$MOD};
			else 	MOD=${1:-$MOD};
			fi; MULTIMODAL=;
			set_optsf;
			set_model_epnf "$MOD";
			model_capf "$MOD";
			set_modalf "$MOD";
			send_tiktokenf '/END_TIKTOKEN/'
			cmdmsgf 'Model Name' "$MOD$( ((MULTIMODAL)) && printf ' / %s' 'multimodal')"
			cmdmsgf 'Response / Capacity' "$( ((OPTMAX_NILL && !ANTHROPICAI)) && echo "inf" || echo "$OPTMAX") / $MODMAX tkns"
			;;
		markdown*|md*)
			((OPTMD)) || (OPTMD=1 cmdf //"${args[@]}");
			set -- "${*##@(markdown|md)$SPC}"
			((OPTMD)) && [[ -n $1 ]] && OPTMD= ;
			if ((++OPTMD)); ((OPTMD%=2))
			then 	MD_CMD=${1:-$MD_CMD} xskip=1;
				set_mdcmdf "$MD_CMD";
				((${MD_AUTO:+1})) ||
				  sysmsgf 'MD Cmd:' "$MD_CMD"
			fi;
			cmdmsgf 'Markdown' "$(_onoff $OPTMD)${MD_AUTO:+ (AUTO)}";
			((OPTMD)) || unset OPTMD; NO_OPTMD_AUTO=1;
			;;
		[/!]markdown*|[/!]md*)
			set -- "${*##[/!]@(markdown|md)$SPC}"
			set_mdcmdf "${1:-$MD_CMD}"; xskip=1;
			printf "${NC}\\n" >&2;
			((BREAK_SET)) ||
			if ((${#ANS_OLD}))
			then 	mdf >&2 2>/dev/null <<<$ANS_OLD;
			else 	prompt_pf -r ${STREAM:+-j --unbuffered} "$FILE" 2>/dev/null | mdf >&2 2>/dev/null;
			fi;
			printf "${NC}\\n\\n" >&2;
			;;
		url*|[/!]url*)
			HARGS=${HARGS:-$*} xskip=1;
			case "$*" in [/!]url:*|url:*) 	append=1;; esac;  #prompt buffer

			trim_lf "$*" '@(url|[/!]url)*(:)';
			trim_lrf "$TRIM" "$SPC";
			set -- "$TRIM";

			trap "trap '-' RETURN; trap 'exit 130' INT;" RETURN;
			trap "trap '-' RETURN; trap 'exit 130' INT; printf \"\n[abort]\n\" >&2; return 0" INT;

			case "$*" in
			*youtube.com/watch*|*youtube.com/live*|*youtube.com/shorts*|*youtu.be/*)
				curl -Ls -H "$UAG" "$*" >"$FILEFIFO"; var= out=;
				var=$(yt_descf <"$FILEFIFO") || _warmsgf 'YouTube:' 'Description unavailable';  #[DEPRECATED]
				#out=$(yt_transf <"$FILEFIFO") || _warmsgf 'YouTube:' 'Transcript dump fail / unavailable';  #[DEPRECATED]

				if ((!${#out})) && { 	command -v yt-dlp &>/dev/null ||
					! _warmsgf 'YouTube:' "\`yt-dlp' is required to dump transcription"
				}
				then 	_sysmsgf 'YouTube:' "Initialising \`yt-dlp'..";
				out=$(
					cd "$CACHEDIR" || exit;
					name="y${1##*\?v=}" name="${name%%[!a-zA-Z0-9_-]*}";
					lang=$(sed -n 's/.*"baseUrl":"https:\/\/www.youtube.com\/api\/timedtext[^"]*lang=\(..\).*/\1/p' "$FILEFIFO");

					yt-dlp --skip-download --write-auto-subs ${lang:+--sub-langs ${lang:-en}} --sub-format vtt -o "subtitle:${name}.%(ext)s" "$*" >&2;

					#remove vtt markup, duplicate lines, and adjacent timestamps
					sed -e 's/<c[^>]*>//g; s/<\/c>//g; s/<[0-9:.]*>//g; s/\.[0-9][0-9][0-9] -->.*//;' -- "${name}"*.vtt |
					awk '!a[$0]++{if($0~/^[0-9][0-9]:[0-9][0-9]:[0-9][0-9]/)x=$0;else{if(x)print x;x="";print}}END{if(x)print x}';

					rm -- "${name}"*.vtt;
				)
					((!${#out})) && {
						_warmsgf 'Err:' "\`yt-dlp' transcription dump fail";
						REPLY_CMD=${REPLY}${var:+${NL}${NL}}${var} REPLY= EDIT=1;
						return 0;
					}
				fi

				printf '%s' "${var}${var:+$NL$NL}${out}" >"$FILEFIFO";
				[[ -s "$FILEFIFO" ]] && cmdf /cat${append:+:} "$FILEFIFO" || REPLY_CMD=${REPLY}${var:+${NL}${NL}}${var} REPLY= EDIT=1;
				return 0;
				;;
			*vimeo.com/[0-9][0-9]*|*vimeo.com/video*|*vimeo.com/channel*|*vimeo.com/group*|*vimeo.com/album*)
				{ vimeo_descf "$*" || _warmsgf 'Vimeo:' 'Description unavailable';  #[DEPRECATED]
				  vimeo_transf "$*" || _warmsgf 'Vimeo:' 'Transcript dump fail / unavailable';  #[DEPRECATED]
				} >"$FILEFIFO";
				[[ -s "$FILEFIFO" ]] && cmdf /cat${append:+:} "$FILEFIFO";
				return 0;
				;;
			*)
				if ((${#1}))
				then 	var=$(set_browsercmdf);
					((OPTV)) || _printbf "${var%% *}";
					printf -v urlq '%q' "${1// /%20}" || urlq=$(printf '%q' "${1// /%20}");

					case "$var" in
					  google-chrome*|chromium*|ungoogled-chromium*|brave*)  #html filter hack
					    cmdf /sh${append:+:} "${var} ${urlq} | $(BROWSER= set_browsercmdf)";
					    ;;
					  *)
					    BROWSER_FIX=1 cmdf /sh${append:+:} "${var}" "${urlq}";
					    ;;
					esac;

					if ((RET==190))  #curl hack on dump fail
					then 	var=$(BROWSER=curl set_browsercmdf);
						((OPTV)) || _printbf "${var%% *}";
						cmdf /sh${append:+:} "${var} ${urlq} | $(BROWSER= set_browsercmdf)";
					fi
					#w3m -o accept_encoding=identity URL
					#https://gist.github.com/lidgnulinux/8b5365a870ad81caf35fc8537c614d5c

					return 0;
				fi;
				;;
			esac;

			trap "-" RETURN;
			trap 'exit 130' INT;
			;;
		media*|img*|audio*|aud*)
			trim_lrf "$*" "@(media|img|audio|aud)*([$IFS:])" "*([$IFS])";
			set -- "$TRIM";
			CMD_CHAT=1 media_pathf "$1" && {
			  [[ -f $1 ]] && set -- "$(duf "$1")";
			  var=$((MEDIA_IND_LAST+${#MEDIA_IND[@]}+${#MEDIA_CMD_IND[@]}))
			  out=$(_is_audiof "$1" && echo aud || echo img)
			  _sysmsgf "$out ?$var" "${1:0: COLUMNS-6-${#var}}$([[ -n ${1: COLUMNS-6-${#var}} ]] && printf '\b\b\b%s' ...)";
			  ((MULTIMODAL)) || if _is_audiof "$1"
			  then 	MULTIMODAL=2;
			  else 	MULTIMODAL=1;
			  fi;
			};
			;;
		-n*|results*)
			var=${1##@(-n|results)$SPC}; var=${var%%$SPC};
			case "$var" in
			    '')  :;;
			    -0|-1|none|unset)  OPTN=;;
			    *)  [[ $1 = -n* && $var = *[!0-9[:space:]]* ]] && { cmdf "-N${var}"; return; };
			        var=${var//[!0-9.]}; var=${var%%.*}; OPTN=${var:-$OPTN};;
			esac;
			cmdmsgf 'Number of Results' "${OPTN:-unset}"
			;;
		-p*|top[Pp]*|top[_-][Pp]*)
			[[ ${1//[$IFS]} = *@(-[0-0]|none|unset) ]] && OPTP= && set --;
			set -- "${*//[!0-9.]}"
			OPTP="${*:-$OPTP}"
			fix_dotf OPTP
			cmdmsgf 'Top_P' "$OPTP"
			;;
		-b*|response*|resp*)
			set -- "${*##@(responses|response|resp|-bb|-b)}";
			set -- "${1//[$IFS]}"; var=$MOD;

			if ((EPN==12)) && [[ "${1:-$MOD}" = "$MOD" ]]
			then  	EPN=${EPN_OLD:-6} RESPONSES_API= OPTC=${OPTC_OLD:-2} OPTCMPL=$OPTCMPL_OLD;
				MOD=${MOD_RESPONSES:-$MOD} MOD_RESPONSES=;
			else
				((EPN==12)) || EPN_OLD=$EPN OPTC_OLD=$OPTC OPTCMPL_OLD=$OPTCMPL;
				RESPONSES_API= is_responses_apif "${1:-$MOD}" && set -- "${1:-$MOD}";
				EPN=12 RESPONSES_API=1 OPTC=2 OPTCMPL= RESPONSES_AUTO= ;
				MOD_RESPONSES=${MOD_RESPONSES:-$MOD} MOD=${1:-${MOD_CHAT_DEF:-gpt-6-astra}};
			fi

			[[ "$var" = "$MOD" ]] || cmdf /model "$MOD";
			cmdmsgf 'Responses API' $(_onoff $((EPN==12)) );
			;;
		-r*|restart*)
			set -- "${*##@(-r|restart)?( )}"
			case "${*}" in
			    '')  :;;
			    -0|-1|none|unset)  unset RESTART RESTART_OLD;;
			    *)  restart_compf "$*";;
			esac;
			cmdmsgf 'Restart Sequence' "\"${RESTART-unset}\""
			;;
		-R*|start*)
			set -- "${*##@(-R|start)?( )}"
			case "${*}" in
			    '')  :;;
			    -0|-1|none|unset)  unset START START_OLD;;
			    *)  start_compf "$*";;
			esac;
			cmdmsgf 'Start Sequence' "\"${START-unset}\""
			;;
		-s*|stop*)
			set -- "${*##@(-s|stop)?( )}"
			((${#1})) && STOPS=("$(unescapef "${*}")" "${STOPS[@]}")
			cmdmsgf 'Stop Sequences' "[$(unset s v; for s in "${STOPS[@]}"; do v=${v}\"$(escapef "$s")\",; done; printf '%s' "${v%%,}")]"
			;;
		-?(S)*([$' \t'])[.,]*)
			is_txturl "$*" >/dev/null && {
				trim_lf "$*" "-?(S)*([$' \t,'])"
				SKIP_SH_HIST=1 cmdf -:"$TRIM";
				SKIP_SH_HIST=;
				return;  #is text file/url
			}
			trim_lf "$*" "-?(S)*([$' \t.,'])"
			set -- "$TRIM"
			PSKIP= XSKIP= SKIP=1 EDIT=1
			var=$INSTRUCTION INSTRUCTION=$*
			OPTRESUME=1 CMD_CHAT=1 custom_prf "$@"
			case $? in
				[1-9]*|201|[!0]*)
					REPLY=${args[*]};;
				*) 	REPLY="-S $INSTRUCTION";;
			esac
			INSTRUCTION=$var
			;;
		-?(S)*([$' \t'])[/%]*)
			is_txturl "$*" >/dev/null && {
				trim_lf "$*" "-?(S)*([$' \t%'])"
				SKIP_SH_HIST=1 cmdf -:"$TRIM";
				SKIP_SH_HIST=;
				return;
			}
			trim_lf "$*" "-?(S)*([$' \t'])"
			set -- "$TRIM"
			PSKIP= XSKIP= SKIP=1 EDIT=1
			var=$(INSTRUCTION=$* CMD_CHAT=1; awesomef && echo "$INSTRUCTION") && REPLY="-S $var"
			;;
		-S)  #unset system prompt
			if ((${#INSTRUCTION}+${#GINSTRUCTION}+${#GINSTRUCTION_PERM})) ||
				((ANTHROPICAI && ${#INSTRUCTION_OLD}))
			then
				SKIP=1 PSKIP=1 SKIP_SH_HIST=1 REPLY=;
				INSTRUCTION= GINSTRUCTION= GINSTRUCTION_PERM=;
				((ANTHROPICAI)) && INSTRUCTION_OLD=;  #R#
				_sysmsgf "System Prompt: unset";
			else
				#toggle system prompt reset
				SKIP_SH_HIST=1; cmdf -S:::;
				return;
			fi
			;;
		-S:::|-:::|-S:::*|-:::*)  #reset system prompt
			SKIP_SH_HIST=1 REPLY=":::";
			return 181;
			;;
		-S::*|-::*)  #prepend to system prompt
			trim_lf "$*" "-?(S)::*([$IFS])";
			SKIP=1 PSKIP=1 SKIP_SH_HIST=1 REPLY="::${TRIM}";
			;;
		-S:*|-:*)  #prepend to user prompt
			trim_lf "$*" "-?(S):*([$IFS])";
			SKIP=1 PSKIP=1 SKIP_SH_HIST=1 REPLY=":${TRIM}";
			;;
		-S*)  #set system prompt
			trim_lf "$*" "-S*([$IFS])";
			SKIP=1 PSKIP=1 SKIP_SH_HIST=1 REPLY="::${TRIM}";
			unset INSTRUCTION GINSTRUCTION;
			((ANTHROPICAI)) && INSTRUCTION_OLD=;
			;;
		time|date|time\ *|date\ *)
			trim_lf "$*" "@(time|date)*([$' \t'])"
			set -- "$TRIM";
			CMD_ENV=201 OPTX= PSKIP= cmdf /sh date;
			REPLY=${REPLY}$'\n\n'${*} EDIT=1 SKIP=1;
			return;
			;;
		-t*|temperature*|temp*)  #randomness
			var=${1##@(-t|temperature|temp)$SPC}; var=${var%%$SPC};
			case "$var" in
			    '')  :;;
			    -0|none|unset)  OPTT= OPTT_REASON= ;;
			    *)   var=${var//[!0-9.-]};
			         [[ -z $var ]] || { OPTT=$var OPTT_REASON=; fix_dotf OPTT; };;
			esac;
			cmdmsgf 'Temperature' "${OPTT:-unset}"
			#https://cavendishlabs.org/blog/negative-temperature/
			;;
		-o|clipboard|clip)
			((++OPTCLIP)); ((OPTCLIP%=2))
			cmdmsgf 'Clipboard' $(_onoff $OPTCLIP)
			if ((OPTCLIP)) && ((!BREAK_SET))  #set clipboard
			then 	set_clipcmdf;
				if ((${#ANS_OLD}))
				then
					${CLIP_CMD:-false} <<<$ANS_OLD;
				else
					set -- "$(tail -n 64 -- "$FILECHAT" | grep -v -e '^[[:space:]]*#' | hist_lastlinef)";
					[[ ${1:0:320} = *[!$IFS]* ]] &&
					  unescapef "$*" | ${CLIP_CMD:-false};
				fi &&
				printf "${NC}Clipboard Set -- %.*q..${CYAN}\\n" $((COLUMNS-20>20?COLUMNS-20:20)) "${ANS_OLD:-$*}" >&2;
			fi
			;;
		-q|insert)
			((++OPTSUFFIX)) ;((OPTSUFFIX%=2))
			cmdmsgf 'Insert Mode' $(_onoff $OPTSUFFIX)
			;;
		-v|-vv|-vv*)  #verbose
			set --  ${*//[!v]}; set -- ${*//v/ v};
			for var
			do 	((++OPTV)); ((OPTV%=3));
			done;
			case "${OPTV:-0}" in
				1) var='Less';;  2) var='Much less';;
				0) var='ON'; unset OPTV;;
			esac ;_cmdmsgf 'Interface Verbosity' "$var"
			;;
		-V|-VV|debug)  #debug
			((++OPTVV)) ;((OPTVV%=2));
			cmdmsgf 'Debug Request' $(_onoff $OPTVV)
			;;
		xtrace)
			#Xtrace mode
			if [[ $- = *x* ]]
			then 	set +x;
			else 	set -x;
			fi
			;;
		-eex|-ex|-eexx|-exx|\
		editor*last|ed*last|vim*last|vi*last|\
		[/!]editor*last|[/!]ed*last|[/!]vim*last|[/!]vi*last)
			#edit last text editor buffer
			((!OPTX)) && cmdmsgf 'Text Editor' 'one-shot'
			((OPTX)) || OPTX=2; OPTE=2 xskip=1
			;;
		-xx|[/!]editor|[/!]ed|[/!]vim|[/!]vi)
			((!OPTX)) && cmdmsgf 'Text Editor' 'one-shot'
			((OPTX)) || OPTX=2; REPLY= xskip=1
			;;
		-x|editor|ed|vim|vi)
			((++OPTX)) ;((OPTX%=2)); REPLY= xskip=1
			;;
		-y|-Y|tiktoken|tik|no-tik)
			send_tiktokenf '/END_TIKTOKEN/'
			((++OPTTIK)) ;((OPTTIK%=2))
			cmdmsgf 'Tiktoken' $(_onoff $OPTTIK)
			;;
		-[Ww][z]|[Ww][z]|-[z][Ww]|[z][Ww])
			cmdf /whisper; echo >&2;
			cmdf /tts;
			return;
			;;
		-[Ww]*|[Ww]*|rec*|whisper*)
			set -- "${*##@(-[wW][wW]|-[wW]|[wW][wW]|[wW]|rec|whisper)$SPC}";
			((OPTW+OPTWW)) && [[ -n $* ]] && OPTW= OPTWW=; OPTX=;
			case "${args[*]}" in
				-W*|W*) ((++OPTWW)); OPTW=$OPTWW ;;
				*)      ((++OPTW)); OPTWW= ;;
			esac;

			((OPTW%=2)); ((OPTWW%=2));
			case "${args[*]}" in 	-[Ww][Ww]*|[Ww][Ww]*) OPTW=2;; esac;

			if ((OPTW+OPTWW))
			then
			  set_reccmdf

			  var="${*##$SPC}"
			  [[ $var = [a-z][a-z][$IFS]*[[:graph:]]* ]] \
			  && set -- "${var:0:2}" "${var:3}"
			  for var
			  do 	((${#var})) || shift; break;
			  done

			  [[ -z $* ]] || WARGS=("$@"); xskip=1;
			  cmdmsgf "STT Args #${#WARGS[@]}" "${WARGS[*]:-(auto)}"
			fi; cmdmsgf 'Speech-To-Text Chat' "$(_onoff $((OPTW+OPTWW)) )$(if ((OPTWW>0)); then printf ' %s' '[translate]'; elif ((OPTW>0)); then printf ' %s' '[transcribe]'; fi)";
			((OPTW)) || unset OPTW WSKIP SKIP;
			;;
		-z*|tts*|speech*)
			set -- "${*##@(-z*([zZ])|tts|speech)$SPC}"
			((OPTZ)) && [[ -n $* ]] && OPTZ= ;
			if ((++OPTZ)); ((OPTZ%=2))
			then 	set_playcmdf;
				[[ -z $* ]] || ZARGS=("$@"); xskip=1;
				cmdmsgf "TTS Args #${#ZARGS[@]}" "${ZARGS[*]:-unset}";
			fi; cmdmsgf 'Text-To-Speech Chat' $(_onoff $OPTZ);
			((OPTZ)) || unset OPTZ SKIP;
			;;
		last) 	(function set_mdcmdf { :; }; BREAK_SET= cmdf //markdown)
			return;
			;;
		last*\|*|[/!]last*)
			cmdf /last 2>&1 | less >&2;
			return;
			;;
		-ZZZ*\|*) OPTZZ=3 cmdf -Z 2>&1 | less >&2;
			return;
			;;
		-ZZ*\|*) OPTZZ=2 cmdf -Z 2>&1 | less >&2;
			return;
			;;
		-Z*\|*) cmdf -Z 2>&1 | less >&2;
			return;
			;;
		-Z) 	lastjsonf >&2
			;;
		-ZZ) 	OPTZZ=2 lastjsonf >&2
			;;
		-ZZZ*) 	OPTZZ=3 lastjsonf >&2
			;;
		[/!]u|u|[/!]unkill|unkill|\
		[/!]k|k|[/!]kill|kill)
			#try to reach up to session break automatically
			((HIST_LOOP>MAIN_LOOP*2)) || typeset HIST_LOOP=$(( (MAIN_LOOP*2)+1 ));
			((HIST_LOOP)) && var=$HIST_LOOP;
			#cap line count to fraction of terminal height
			((var<=LINES)) || (( var=LINES-(LINES/4) ));

			#re-invoke with calculated entry count
			if [[ $* = @([/!]u|u|[/!]unkill|unkill) ]]
			then
				cmdf //unkill ${var:-4};
				_warmsgf 'unkill:' 'number of lines required';
			else
				cmdf //kill ${var:-4};
				_warmsgf 'kill:' 'number of lines required';
			fi;
			return;
			;;
		[/!]u[0-9${IFS}]*|u[0-9${IFS}]*|[/!]unkill*|unkill*|\
		[/!]k[0-9${IFS}]*|k[0-9${IFS}]*|[/!]kill*|kill*)  #kill num hist entries
			typeset kill dry;

			#parse line count 'n' and detect dry-run mode
			#dry-run is triggered command starting with '//' or '!!'
			#or a number with a leading '0'
			[[ ${n:=${*//[!0-9]}} = 0* || $* = [/!]* ]] &&
			  n=${n##*([/!0])} dry=1; ((n>0)) || n=1 dry=1;

			#set 'kill' flag for kill actions, otherwise assume unkill
			case "$*" in [/!]k*|k*) kill=1;; esac;

			[[ $n = *[!0-9${IFS}]* ]] && {
				_warmsgf 'Kill:' "Bad argument -- $n"; echo >&2;
				return 0;
			};

			#conditional grep of (un-)commented entries
			#when $kill=1, pattern is '[^#]' not commented-out
			#otherwise, pattern is '[#]' commented-out
			typeset IFS=$'\n';  #BEWARE#
			if arr=( $(
				grep -n -e "^[[:space:]]*[${kill:+^}#]" "$FILECHAT" \
				| tail -n ${n:-1} | cut -c 1-160 | sed -e 's/[[:space:]]/ /g') )
			then
				IFS=$' \t\n';
				#sanitize 'n' to not exceed found lines; calculate display width
				((n<${#arr[@]})) || n=${#arr[@]}
				wc=$((COLUMNS>50 ? COLUMNS-6 : 60))

				if ((dry))
				then
					for var in "${arr[@]}"
					do 	printf "${BWHITE}[%d]${NC}:%.${wc}s\\n" $((n--)) "$var" >&2
					done
				else
					((kill)) && var=kill || var=unkill;
					printf "${BWHITE}${var}${NC}:%.${wc}s\\n" "${arr[@]}" >&2
					((REGEN)) && cmdmsgf 'Regenerate' "OFF";

					#kill should set reply_old to last uncomment-out Q:, and unset reply
					#regen should set reply_old only if empty, set reply to reply_old
					REPLY_OLD=$(grep_usr_lastlinef || echo "$REPLY_OLD");
					REPLY= EDIT= REGEN=;
					set --;

					#build sed command with an expression for each line
					for ((n=n;n>0;n--))
					do 	if ((kill))
						then 	set -- "${1}${1+ }${arr[${#arr[@]}-n]%%:*} s/^/#/;"
						else 	set -- "${1}${1+ }${arr[${#arr[@]}-n]%%:*} s/^#//;"
						fi
					done
					sed -i -e "$@" "$FILECHAT" &&
					  TOTAL_OLD= MAX_PREV=;  #beware of bsd
				fi
			else 	IFS=$' \t\n';
			fi;
			;;
		[/!]i|[/!]info*) 	get_infof;;
		i|info*)
			set -- "${*##@(info|i)$SPC}";
			if ((${#1})) && ((${#1}<64))
			then 	cmdf /info 2>&1 | grep -ie "${1%%$SPC}" >&2 || cmdf /info;
				return;
			fi;
			(  unset blku hurl hurlv modmodal rseq sseq stop
			((OLLAMA)) && hurl='ollama-url' hurlv=${OLLAMA_BASE_URL}${ENDPOINTS[EPN]};
			((GOOGLEAI)) && hurl='google-url' hurlv=${GOOGLE_BASE_URL}${ENDPOINTS[EPN]};
			((ANTHROPICAI)) && hurl='anthropic-url' hurlv=${ANTHROPIC_BASE_URL}${ENDPOINTS[EPN]};

			((${#BLOCK_USR})) && blku="user-json ${BLOCK_USR:+set}";

			set_optsf  2>/dev/null
			stop=${OPTSTOP#*:} stop=${stop%%,} stop=${stop:-\"unset\"}
			{ 	is_visionf "$MOD" || is_amodelf "$MOD" ;} && modmodal=' / multimodal'
			((MTURN+OPTRESUME)) &&
			OPTC= OLLAMA= GOOGLEAI= OPTHH=1 EPN=0 set_histf >/dev/null;

			if ((EPN==6||EPN==12))
			then 	rseq='unavailable'
				sseq='unavailable'
			elif ((OPTC))
			then 	rseq=\"${RESTART-$Q_TYPE}\"
				sseq=\"${START-$A_TYPE}\"
			else 	rseq=\"${RESTART-unset}\"
				sseq=\"${START-unset}\"
			fi

			printf "${NC}${BWHITE}%-13s:${NC} %-5s\\n" \
			process-pid   "$$" \
			${hurl}       ${hurlv//[$IFS]/_} \
			api-path      "${BASE_URL}${ENDPOINTS[EPN]}" \
			model-name    "${MOD:-?}${modmodal}${REASON_EFFORT:+ / $REASON_EFFORT}${VERBOSITY:+ / $VERBOSITY}" \
			model-cap     "${MODMAX:-?}" \
			response-max  "$( ((OPTMAX_NILL && !ANTHROPICAI)) && echo "inf" || echo "${OPTMAX:-?}")" \
			${REASON_EFFORT:+reason-effort    "$REASON_EFFORT"} \
			context-prev  "${MAX_PREV:-${TKN_PREV:-?}}  ($( ((HIST_LOOP/2>MAIN_LOOP)) && echo $((HIST_LOOP/2)) || echo ${MAIN_LOOP:-0} ) turns)" \
			token-rate    "${TKN_RATE[2]:-?} tkns/sec  (${TKN_RATE[0]:-?} tkns, ${TKN_RATE[1]:-?} secs)" \
			browser-cli   "${BROWSER:-auto}" \
			seed          "${OPTSEED:-unset}" \
			tiktoken      "${OPTTIK:-0}" \
			keep-alive    "${OPT_KEEPALIVE:-unset}" \
			temperature   "${OPTT:-unset}" \
			pres-penalty  "${OPTA:-unset}" \
			freq-penalty  "${OPTAA:-unset}" \
			repeat-penlt  "${OPT_REPEAT:-unset}" \
			top-k         "${OPTKK:-unset}" \
			top-p         "${OPTP:-unset}" \
			min-p         "${OPT_MINP:-unset}" \
			num-results   "${OPTN:-unset}" \
			insert-mode   "${OPTSUFFIX:-unset}" \
			streaming     "${STREAM:-unset}" \
			clipboard     "${OPTCLIP:-unset}" \
			ctrld-prpter  "${OPTCTRD:-unset}" \
			cat-prompter  "${CATPR:-unset}" \
			restart-seq   "${rseq}" \
			start-seq     "${sseq}" \
			stop-seqs     "${stop}" \
			${blku} \
			history-file  "${FILECHAT/"$HOME"/"~"}"  >&2;
			);
			;;
                -FF)  #edit configuration file
			if [[ -f "$CHATGPTRC" ]]
			then
			  var=$(wc -- "$CHATGPTRC");
			  _edf "$CHATGPTRC";
			  [[ "$(wc -- "$CHATGPTRC")" = "$var" ]] ||
			    _warmsgf 'Note:' 'restart required for changes to take effect';
			else
			  _warmsgf 'Err:' "config file not found -- ${CHATGPTRC/"${HOME}"/\~}";
			fi
			;;
		-F|conf)
			trap 'trap "exit 130" INT' INT;
			set_conff "$@";
			trap 'exit 130' INT;
			set_optsf;
			;;
		-u|multi|multiline|-uu*(u)|[/!]multi|[/!]multiline)
			case "$*" in
				-uu*|[/!]multi|[/!]multiline)
					((OPTCTRD)) || OPTCTRD=2;
					((OPTCTRD==2)) && cmdmsgf 'Prompter <Ctrl-D>' 'one-shot';;
				*) 	((OPTCTRD)) && unset OPTCTRD || OPTCTRD=1
					cmdmsgf 'Prompter <Ctrl-D>' $(_onoff $OPTCTRD)
					((OPTCTRD)) && _warmsgf '*' '<Ctrl-V Ctrl-J> for newline * ';;
			esac; CATPR=;
			;;
		-U|-UU*(U))
			case "$*" in
				-UU*) 	((CATPR)) || CATPR=2;
					((CATPR==2)) && _cmdmsgf 'Cat Prompter' "one-shot";;
				*) 	((++CATPR)) ;((CATPR%=2))
					cmdmsgf 'Cat Prompter' $(_onoff $CATPR);;
			esac; OPTCTRD=;
			;;
		cat*|file*)
			set -- "${*}"; HARGS=${HARGS:-$*};
			case "$*" in cat:*|file:*) 	append=1;; esac;  #prompt buffer
			trim_lf "$1" "@(cat|file)*(:)";
			trim_lrf "$TRIM" "$SPC";
			filein="$TRIM";
			[[ -f $filein || $filein != *\\* ]] || filein=${filein//\\};

			if is_imagef "$filein" || is_audiof "$filein"
			then 	cmdf /media "${filein}";
			elif is_pdff "$filein"
			then 	cmdf /pdf${append:+:} "${filein}";
			elif is_docf "$filein"
			then 	cmdf /doc${append:+:} "${filein}";
			elif _is_linkf "$filein"
			then 	cmdf /url${append:+:} "${filein}";
			else
				printf -v fileinq '%q' "$filein" || fileinq=$(printf '%q' "${filein}");
				case "$*" in
					cat:*[!$IFS]*)
						cmdf /sh: "cat ${fileinq:-$filein}";;
					cat*[!$IFS]*)
						cmdf /sh "cat ${fileinq:-$filein}";;
					*)
						_warmsgf '*' 'Press <Ctrl-D> to flush * '
						function tee { cat ;};  #disable tee stderr hack
						cmdf /sh cat </dev/tty;
						unset -f tee;
						;;
				esac;
			fi; return;
			;;
		pdf*)
			set -- "${*}"; HARGS=${HARGS:-$*};
			trim_lf "$1" "pdf*(:)";
			trim_lrf "$TRIM" "$SPC";
			filein="$TRIM";
			[[ $filein = *\\* ]] || filein=$(printf '%q' "${filein}");

			if command -v pdftotext
			then 	var="pdftotext -layout -nopgbrk ${filein} -";
			elif command -v gs
			then 	var="gs -sDEVICE=txtwrite -o - ${filein}"
			elif command -v abiword
			then 	var="abiword --to=txt --to-name='$FILEFIFO' ${filein}; cat -- '$FILEFIFO'"
			elif command -v ebook-convert
			then 	var="ebook-convert ${filein} '$FILEFIFO'; cat -- '$FILEFIFO'"
			else 	set --; RET=1;  #auto-disable
				function _is_pdff { 	false ;};
			fi 2>/dev/null >&2

			_printbf 'working..'
			case "$*" in
				pdf:*[!$IFS]*)
					cmdf /sh: "$var";;
				pdf*[!$IFS]*)
					cmdf /sh "$var";;
				*) 	_warmsgf 'Err:' 'Input or PDF-to-Text software missing';;
			esac; return;
			;;
		doc*)
			set -- "${*}"; HARGS=${HARGS:-$*};
			trim_lf "$1" "doc*(:)";
			trim_lrf "$TRIM" "$SPC";
			filein="$TRIM";
			[[ $filein = *\\* ]] || filein=$(printf '%q' "${filein}");
			outdir=$(printf '%q' "${OUTDIR}");
			out=${outdir}/${filein##*/} out=${out%.*}.txt;

			if command -v libreoffice
			then 	var="libreoffice --headless --convert-to txt --outdir ${outdir} ${filein} && cat -- ${out}";
			elif command -v abiword
			then 	var="abiword --to=txt --to-name=${out} ${filein}; cat -- ${out}";
			else 	set --; RET=1;  #auto-disable
				function _is_docf { 	false ;};
			fi 2>/dev/null >&2

			_printbf 'working..'
			case "$*" in
				doc:*[!$IFS]*)
					cmdf /sh: "$var";;
				doc*[!$IFS]*)
					cmdf /sh "$var";;
				*) 	_warmsgf 'Err:' 'Input or LibreOffice missing';;
			esac; return;
			;;
		save*|\#*)
			shell_histf "${*##@(save|\#)*([$IFS])}";
			[[ -n $HISTFILE ]] && [[ -n $BASH_VERSION ]] && history -a;
			((${#1})) && cmdmsgf 'Shell' 'Prompt added to shell history!';
			REPLY= EDIT= SKIP_SH_HIST=;
			;;
		[/!]sh*)
			trim_lf "$*" "[/!]@(shell|sh)*([:$IFS])";
			set -- "$TRIM";

			if [[ ${1:0:320} = *[!$IFS]* ]]
			then 	HISTFILE= bash -i -c "$1"$'\nexit'
			else 	HISTFILE= bash -i
			fi  </dev/tty  >&2;  #>/dev/tty
			;;
		shell*|sh*)
			case "$*" in shell:*|sh:*) 	append=1;; esac;  #prompt buffer
			trim_lf "$*" "@(shell|sh)*([:$IFS])";
			set -- "$TRIM";
			[[ -n $* ]] || set --; xskip=1;
			while :
			do 	trap 'trap "-" INT' INT;  #disable trap for one <CTRL-C>#
				var=$(trap "-" INT; unset BASH_ENV HISTFILE;
				bash --norc --noprofile ${@:+-c} "${@}" </dev/tty |
				if ((NO_SH_ECHO)); then cat; else tee >(cat >&2); fi);

				RET=$?; ((RET)) && _warmsgf "ret code:" "$RET";
				trap 'exit 130' INT;

				((BROWSER_FIX)) &&
				if ((!${#var})) ||  #w3m bug
					[[ ${var:0:64} = 'gzip: stdin: not in gzip format' ]]
				then 	RET=190; return;
				fi;

				#return on empty or signal
				if ((!${#var} || RET))
				then 	((RET)) || RET=1; SKIP=1 EDIT=1;
					_warmsgf "cmd dump:" "(empty)"; return 0;
				else 	REPLY=$var var=;
				fi; printf '\n---\n\n' >&2;

		for ((m=1;m<2;++m))
		do
				_sysmsgf 'Edit buffer?' '[N]o, [y]es, te[x]t_ed, [s]hell, [r]edo, [d]iscard, [/]cmd, [?] ' ''
				if ((OPTV>2||OPTEXIT>1||CMD_ENV==201))
				then 	((CHAT_ENV && CMD_ENV!=201)) && SKIP=1 PSKIP=1;
					ans="n"; printf '%s\n' 'n' >&2;
					break 2;
				fi

				ans="$(NO_CLR=1 read_charf)";
				case "$ans" in
					[-/!]) 	echo $'\ncommand:' >&2;
						OPTCTRD= readf -i "$ans" ans </dev/tty; echo >&2;
						rcmdf "$ans";
						m=0; continue 1;;
					[Q]) 	RET=202; exit 202;;  #exit
					[AaDdq]) SKIP_SH_HIST=; typeset SKIP_SH_HIST=1;
						REPLY= RET=201 REPLY_CMD_DUMP=;
						WSKIP= SKIP= XSKIP= EDIT= append=; break 2;;  #abort / discard
					[Rr]) 	SKIP_SH_HIST=; typeset SKIP_SH_HIST=1;
						SKIP=1 EDIT=1 RET=200;
						REPLY_CMD_DUMP= WSKIP= XSKIP= SKIP=;  #E#
						REPLY="${HARGS:-${args[*]:-$*}}";  #substitute command operator(s)  #Q#
						[[ ${REPLY:0:1} = [/!] ]] && REPLY="${REPLY:0:1}${REPLY}" || REPLY="!${REPLY}";
						break 2;;  #redo
					[EeYy]|$'\e')
						SKIP_SH_HIST=; typeset SKIP_SH_HIST=1;
						SKIP=1 EDIT=1 RET=199; break 2;; #yes, bash `read`
					[VvXx]|$'\t'|' ')
						SKIP_SH_HIST=; typeset SKIP_SH_HIST=1;
						SKIP=1 EDIT=1 RET=198 REPLY_CMD_DUMP=;
						((OPTX)) || OPTX=2; break 2;; #yes, text editor
					[Hh?\;:]) printf "\n${BWHITE}--- %s ---${NC}\n" "Shell Buffer" >&2;
						printf "  ${BWHITE}%-14s${NC} %s\n" \
							"[N]o"      "Use stdout as-is" \
							"[y]es"     "Edit stdout in readline" \
							"te[x]t_ed" "Edit stdout in \$EDITOR" \
							"[s]hell"   "Re-enter / run shell cmd" \
							"[r]edo"    "Re-run previous shell cmd" \
							"[d]iscard" "Discard buffer and abort" \
							"[/]cmd"    "Run chat command" \
							"[Q]"       "Quit script" >&2;
						echo >&2;
						m=0; continue 1;;
					[NnOo]|[!Ss]|'') 	SKIP=1 PSKIP=1; break 2;;  #no need to edit
				esac;
		done;
				set --;
			done;
			_clr_lineupf $((12+1+64+${#ans}));  #!#

			#((append)) && [[ ${REPLY:0:32} != [/!:]* ]] && REPLY=:$REPLY;
			((append)) && ((RET!=200 && ${#REPLY})) && REPLY=": $REPLY";

			((SKIP_SH_HIST)) || {  #add to shell history
				var="${HARGS[*]:-${args[*]:-$*}}";  #substitute command operator(s)  #Q#
				[[ ${var:0:1} = [/!] ]] && var="${var:0:1}${var}" || var="!${var}";
				shell_histf "${var}";
			}; SKIP_SH_HIST=1 HARGS=;
			;;
		tmp|[/!]tmp)  #temporary cache
			var=$FILECHAT buff=$CACHEDIR;
			CACHEDIR=${CACHEDIR%%/tmp.*};
			[[ $* = [/!]* ]] && CACHEDIR=;
			if set_tmpf
			then 	OPTV=98 FILECHAT=$var sessionf /fork "$FILECHAT"
				_cmdmsgf 'Temp Dir' "${CACHEDIR/"$HOME"/\~}";
			else
				FILECHAT=$var CACHEDIR=$buff;
				_warmsgf 'Err:' "Cannot create temporary cache directory";
			fi
			;;
		[/!]sub*|[/!]grep*)  #include dead lines
			OPTHH=100 cmdf /"${args[@]##[/!]}";
			return;
			;;
		[/!]session*|session*|list*|copy*|cp\ *|fork*|sub*|grep*|\
		[/!][Ss]*|[Ss]*|[/!][cf]\ *|[cf]\ *|ls*|.)
			echo Session and History >&2;
			[[ $* = . ]] && args=('fork current');
			sessionf /"${args[@]}"
			;;
		photo*)
			trim_lf "$*" "photo$SPC";
			set -- "$TRIM";

			trap "trap 'exit 130' INT; printf \"\n[abort]\n\" >&2;" INT;

			if [[ -n $TERMUX_VERSION ]]
			then
				case "${1:0:2}" in [0-9]|[0-9][!0-9]) 	typeset CAMIDX=${1:0:1}; set -- "${1:1}";; esac;

				while var=${OUTDIR%/}/camera_photo${n:+_}${n}.jpg
					[[ -e "$var" ]]
				do 	((++n));
				done

				if termux-camera-photo ${CAMIDX:+-c $CAMIDX} "$var"
				then
					# Resize and rotate image if necessary
					if command -v "magick" >/dev/null 2>&1;
					then
					  typeset var2 size
					  #var2=${var%.*}s.${var##*.}  #shrink
					  size=($(magick identify -format "%w %h" "$var"))
					  _sysmsgf "Camera Raw:" "$(printf '%dx%d' "${size[@]}")  $(duf "$var")";

					  #((size[0]>2048 || size[1]>2048)) && ((size[0]!=size[1])) &&
					  #magick "$var" -auto-orient -resize '2048x2048>' "$var2" >&2;
					  #
					  #[[ -s $var2 ]] && var=$var2 size=($(magick identify -format "%w %h" "$var2"));
					  #
					  #((size[0]<size[1] ? size[0]>768 : size[1]>768)) &&
					  #magick "$var" -auto-orient -resize '768x768^' "$var2" >&2;

					  #[[ -s $var2 ]] && var=$var2 ||
					  magick mogrify -auto-orient "$var" >&2;
					  #https://platform.openai.com/docs/guides/vision/calculating-costs
					elif command -v "exiftran" >/dev/null 2>&1;
					then
					  exiftran -ai "$var" >&2;
					fi
					REPLY="${1}${1:+ }${var}";
					_sysmsgf "$(duf "$var")" >&2; :;
				else
					false;
				fi || _warmsgf 'Err:' 'Photo camera';
			else 	cmdf /pick "$*"; return;
			fi;

			trap 'exit 130' INT;
			SKIP=1 EDIT=1 xskip=1;
			;;
		[/!]photo*)
			CAMIDX=1 cmdf "$*"; return;
			;;
		pick*|p*)
			trim_lf "$*" "@(pick|p)$SPC";
			set -- "$TRIM";
			trap "trap 'exit 130' INT; echo >&2;" INT;

			if [[ -d $1 ]]
			then 	var=$(trap '-' INT; _file_pickf "$1");
				((${#var})) && REPLY="$var";
			else 	var=$(trap '-' INT; _file_pickf "$PWD");
				((${#var})) && REPLY="${1}${1:+ }${var}";
			fi && unset TIPS_DIALOG || _warmsgf 'Err:' 'Filepicker';

			trap 'exit 130' INT;
			SKIP=1 EDIT=1 xskip=1;
			;;
		r|rr|''|[/!]|regen|[/!]regen|regenerate|[/!]regenerate|[$IFS])
			((REGEN==181)) && return 181;
			if ((!BAD_RES)) && [[ -s "$FILECHAT" ]] &&
			[[ "$(tail -n 2 "$FILECHAT")"$'\n' != *[Bb][Rr][Ee][Aa][Kk]*([$' \t'])$'\n'* ]]
			then 	# comment out two lines from tail
				if ((REGEN))
				then 	cmdf //unkill 02;  #list last two killed entries
				else
					if ((${#REPLY_OLD}))
					then 	(function grep_usr_lastlinef { :;}; cmdf /kill 2);
					else 	REPLY= cmdf /kill 2;
					fi;
					REPLY="${REPLY_OLD:-$REPLY}";
				fi;
			fi
			TOTAL_OLD= MAX_PREV=;
			XSKIP= SKIP=1 EDIT=1 SKIP_SH_HIST=1;
			((REGEN)) || ((!MAIN_LOOP)) || ((--MAIN_LOOP));
			case "$*" in
				rr|[/!]*)  #edit prompt
					cmdmsgf 'Regenerate' "ON";
					REGEN=2 SKIP_SH_HIST=;
					;;
				*) 	if test_cmplsf
					then  _p_linerf "$REPLY_OLD";
					else  cmdmsgf 'Regenerate' "ON";
					fi;
					((REGEN)) || REGEN=1 REPLY=;
					;;
			esac
			;;
		replay|rep)
			if ((${#REPLAY_FILES[@]})) || [[ -f $FILEOUT_TTS ]]
			then 	for var in "${REPLAY_FILES[@]:-$FILEOUT_TTS}"
				do 	[[ -f $var ]] || continue
					du -h "$var" >&2 2>/dev/null;
					[[ -n $TERMUX_VERSION ]] && set_termuxpulsef;
					(trap '-' INT; ${PLAY_CMD} "$var" >&2) & pid=$! PIDS+=($!);
					trap "trap 'exit 130' INT; kill -- $pid 2>/dev/null;" INT;
					wait $pid;
				done;
				trap 'exit 130' INT;
			else 	_warmsgf 'Err:' 'No TTS audio file to play'
			fi
			;;
		res|resub|resubmit)
			RESUBW=1 SKIP=1 WSKIP=1 PSKIP=1 REPLY=;
			((OPTW)) || { 	cmdf -w; return; }
			;;
		verbosity*|verb*|no-verbosity*)
			var=${1##@(verbosity|verb)$SPC}; var=${var%%$SPC};
			case "$var" in
			    '')  :;;
			    toggle)  [[ -n $VERBOSITY ]] && VERBOSITY= || VERBOSITY=medium;;
			    0|-0|none|unset|false|auto|no-verb*)  VERBOSITY=;;
			    1|set|true)  : "${VERBOSITY:=medium}";;
			    *)  VERBOSITY=$var;;
			esac;
			cmdmsgf 'Model Verbosity' "$VERBOSITY";
			;;
		dialog|no-dialog)
			((++NO_DIALOG)) ;((NO_DIALOG%=2))
			cmdmsgf 'Dialog' $(_onoff $( ((NO_DIALOG)) && echo 0 || echo 1) )
			;;
		[/!]g*|g*)  #ground context
			typeset engine query query_orig url ok
			HARGS=${HARGS:-${args[*]:-$*}};
			case "$*" in [/!]g:*|g:*|[/!]gg:*|gg:*) 	append=1;; esac;  #edit buffer
			case "$*" in [/!]g[or]o[gu][ln][ed]:*|g[or]o[gu][ln][ed]:*) 	append=1;; esac;  #edit buffer

			trim_lf "$*" "@([/!]g|g|[/!]g[g:]|g[g:]|[/!]g[or]o[gu][ln][ed]|g[or]o[gu][ln][ed])?(:)$SPC";
			set -- "$TRIM";

			trap "trap '-' RETURN; trap 'exit 130' INT;" RETURN;
			trap "trap '-' RETURN; trap 'exit 130' INT; printf \"\n[abort]\n\" >&2; return 0" INT;

			case "${args[*]:-$*}" in
			  [/!]*|gg*)
			    n=50; engine=$(
			      printf 'Search Engine:\n' >&2;
			      select engine in '[d]uckduckgo' '[b]rave' '[B]ing rss' '[g]oogle rss' '[D]eepseek' '[M]wmbl' '[w]iby' 'searchm[Y]site' 'ma[r]ginalia' '[m]ojeek' '[e]cosia' '[y]andex' '[s]tartpage' '[a]bort'
			      do 	break;
			      done </dev/tty;
			      echo "${engine:-$REPLY}")
			      engine="${engine//[][]}";
			    ;;

			    *)  #provider specific web search tool, or in-house fallback
			    if ((OPENROUTER))
			    then  ok=1;
			      BLOCK_CMD="\"plugins\": [{ \"id\": \"web\", \"max_results\": 5 }]";
			      ((OPTV)) || printf "${BWHITE}%s\\n${NC}" "OpenRouter Web Plugin enabled" >&2;

			    elif ((DEEPSEEK))
			    then  ok= ;
			    	engine=deepseek;

			    elif ((ANTHROPICAI)) && case "${MOD##*[/]}" in
			    	claude*-[4-9]*|claude-opus-[4-9]*|claude-sonnet-[4-9]*|claude*-[4-9]*-sonnet*|claude-3[.-]7*|claude-3-5-sonnet-latest|claude-3-5-haiku-latest|claude*-[Mm]ythos*|claude*-[Ff]able*) :;;
			    	*) ! :;;
			    	esac;
			    then  ok=1;
			      BLOCK_CMD="\"tools\": [{ \"type\": \"web_search_20250305\", \"name\": \"web_search\", \"max_uses\": 5 }]";
			      ((OPTV)) || printf "${BWHITE}%s\\n${NC}" "Anthropic Web Search enabled" >&2;

			    elif ((GOOGLEAI)) && case "${MOD##*[/]}" in
			    	gemini-[2-9]*) :;;
			    	*) ! :;;
			    	esac;
			    then  ok=1;
			      BLOCK_CMD="\"tools\": [ { \"google_search\": {} } ]";
			      ((OPTV)) || printf "${BWHITE}%s\\n${NC}" "Google Search Tool enabled" >&2;

			    elif ((OPENAI)) && case "${MOD##*[/]}" in
			    	*gpt*-search*|*-deep-research*) :;;
			    	*) ((EPN==12)) && is_responses_apif "$MOD";;
			    	esac;
			    then  #OpenAI API
			          ok=1;
			      case "${MOD##*[/]}" in
			      	*gpt*-search*|*chatgpt*-search*)
			        	BLOCK_CMD="\"web_search_options\": { \"search_context_size\": \"medium\" }";
					;;
			      	*-deep-research*|*)
			        	BLOCK_CMD="\"tools\": [{\"type\": \"web_search_preview\",\"search_context_size\": \"medium\"}]";
					;;
			      esac;
			      ((OPTV)) || printf "${BWHITE}%s\\n${NC}" "OpenAI Web Search Tool enabled" >&2;

			    else
			      engine=duckduckgo;

			    fi;

			    # If a provider tool was activated:
			    if ((${#BLOCK_CMD})) && ((ok)); then
			      if [[ -n "${*}" ]]; then
			        REPLY="${*}" SKIP=1 PSKIP=1 JUMP=1;
			      else
			        REPLY= SKIP=1 EDIT=1;
			      fi
			      return 0;
			    fi
			    ;;
			esac;

			#empty input
			if [[ $1 != *[!$IFS]* ]]
			then
				printf '\nQuery String:\n?\b\a' >&2;
				readf var </dev/tty;

				if [[ $var = *[!$IFS]* ]]
				then 	set -- "$var";
				else 	_warmsgf 'Err:' 'search string is required';
					return;
				fi; var= ;
			fi

			query_orig="$*"
			query=$(urlencode "$*") || query=$(_urlencode "$*") || query=$*;
			((${#query}<2000)) || _warmsgf 'Warning:' "query length (${#query}) exceeds ~2000 chars"

			case "$engine" in
			  14|[AaQq]|*[Aa]*bort|*[Cc]*ancel|*[Ee]*xit|*[Qq]*uit|[$'\e\t ']*)
			    EDIT=1 RET=200; echo '[abort]' >&2;
			    return 0;
			    ;;
			  13|*[Ss]*tart*[Pp]*age|[Ss][!Ee]*|[Ss])  #scrape blocked
			    engine=StartPage;
			    url="https://www.startpage.com/sp/search?query=${query}";
			    ;;
			  12|*[Yy]*andex|[y]*)  #scrape blocked
			    engine=Yandex;
			    url="https://yandex.com/search/?text=${query}";
			    ;;
			  11|*[Ee]*cosia|[Ee]*)  #scrape blocked
			    engine=Ecosia;
			    url="https://www.ecosia.org/search?method=index&q=${query}";
			    ;;
			  10|*[Mm]*ojeek|[Mm][!AaWw]*|[m])  #scrape blocked
			    engine=Mojeek;
			    url="https://www.mojeek.com/search?q=${query}";
			    ;;

			9|*[Mm]*[Aa]*[Rr]*ginalia|[Rr]*)  #scrape blocked
			    engine=Marginalia
			    url="https://search.marginalia.nu/search?query=${query}"
			    ;;
			8|*[Ss]*earch*[Mm]*[Yy]*[Ss]*ite|[Yy]*)
			    engine=SearchMySite
			    url="https://searchmysite.net/search/?q=${query}"
			    ;;
			7|*[Ww]*iby|[Ww]*)
			    engine=Wiby
			    url="https://wiby.me/?q=${query}"
			    ;;
			6|*[Mm]*wmbl|[M]*)
			    engine=Mwmbl;
			    url="https://api.mwmbl.org/search/"
			    ;;
			5|*[Dd]*eep*[Ss]*eek|[D])
			    engine=DeepSeek; #n=30;
			    url="https://api.deepseek.com/v1/tools/search"
			    #https://api-docs.deepseek.com/guides/search
			    ;;
			4|*[Gg]*oogle|*[Gg]*oogle*[Rr]*[Ss]*[Ss]|[Gg]*)
			    engine='Google RSS' n=50;
			    #url="https://www.google.com/search?q=${query}&num=${n}&gbv=1";  #scrape block
			    #url="https://news.google.com/rss/search?q=${query}";
			    url="https://news.google.com/news/section?cf=all&ned=us&as_qdr=w&output=rss&q=${query}";
			    #https://stackoverflow.com/questions/20738454/
			    #https://i-tweak.blogspot.com/2013/10/google-news-search-parameters-missing.html
			    ;;
			3|*[Bb]*ing|*[Bb]*ing*[Rr]*[Ss]*[Ss]|[B])
			    engine='Bing RSS'
			    #url="https://www.bing.com/search/news"
			    url="https://www.bing.com/search"
			    #https://www.virtualcuriosities.com/articles/2543/how-to-use-rss-to-subscribe-to-search-results-on-bing
			    ;;

			  2|*[Bb]*rave|[Bb]*)
			    engine=Brave;
			    n=0;
			    url="https://search.brave.com/search?q=${query}&source=web&count=20&offset=${n}";
			    #https://api-dashboard.search.brave.com/app/documentation/web-search/query
			    ;;
			  1|*[Dd]*uck*[Dd]*uck*[Gg]*o|[Dd]*|*)
			    engine=DuckDuckGo;
			    var= n=;  #((n>1)) && var="&s=$((n*12))&v=l&dc=$(( (n*12)-1))";
			    url="https://html.duckduckgo.com/html/?q=${query}&k1=-1&kv=1&kaf=1&kp=-2&kl=wt-wt${var}";
			    #https://duckduckgo.com/lite/?q=query  #https://lite.duckduckgo.com/lite
			    #https://duckduckgo.com/duckduckgo-help-pages/settings/params
			    ;;
			esac;  #see: surfraw, curl-impersonate

			((OPTV)) || printf "${BWHITE}%s\\n<%s>\\n${NC}" "${engine:-[DuckDuckGo]}" "${url}" >&2;

			case "$engine" in  #apis and others
			        [Bb]ing*[Rr][Ss][Ss])
				    cmdf /sh${append:+:} "set -o pipefail"\; \
				    curl -fsSGL \
				        --header "\"${UAG}\"" \
					--connect-timeout 5 \
					--max-time 20 \
					--data "\"q=${query}\"" \
					--data 'format=rss' \
					"\"${url}\"" \
					\| if command -v xmlstarlet \>/dev/null 2\>\&1\; \
					    then    xmlstarlet sel -T -t \
					        -m '/rss/channel/item' \
					        -v title -n -v link -n -v pubDate -n \
					        -v description -n -n \|\| cat\; \
					    else cat\; \
					    fi \
					|| RET=${RET:-$?}
				    ;;
				[Gg]oogle*[Rr][Ss][Ss])
				    cmdf /sh${append:+:} "set -o pipefail"\; \
				    curl -fsSGL \
				        --header "\"${UAG}\"" \
					--connect-timeout 5 \
					--max-time 20 \
					--data 'output=rss' \
					"\"${url}\"" \
					\| if command -v xmlstarlet \>/dev/null 2\>\&1\; \
					    then xmlstarlet sel -T -t \
					        -m '/rss/channel/item' \
				  		-v 'title' -n -v 'pubDate' -n -v link -n \
				  		-v 'source/@url' -n -v description -n -n \
						\| sed "'s/<[^>]*>//g'" \|\| cat\; \
					    else cat\; \
					    fi \
					|| RET=${RET:-$?}
				    ;;
				[Mm]wmbl)
				    cmdf /sh${append:+:} "set -o pipefail"\; \
				    curl -fsSGL \
				        --header "\"${UAG}\"" \
					--connect-timeout 5 \
					--max-time 20 \
					--data "\"s=${query}\"" \
					"\"${url}\"" \
					\| jq -r "'.[] |
  \"Title: \(.title | map(.value) | join(\"\"))\",
  \"Date: \(.date//.time//empty)\",
  \"URL: \(.url//empty)\",
  \"Description: \(.extract | map(.value) | join(\"\"))\",
  \"\" '" || RET=${RET:-$?}
				    ;;
				[Dd]eep[Ss]eek)
				    ((${#DEEPSEEK_API_KEY})) || { 	_warmsgf 'Err:' 'DeepSeek API key required'; return 0 ;}

				    cmdf /sh${append:+:} "set -o pipefail"\; \
				    curl -fsSL \
					-H "\"Authorization: Bearer ${DEEPSEEK_API_KEY}\"" \
					-H "\"Content-Type: application/json\"" \
					"\"${url}\"" \
					-d "$( printf '%q' "{
					  \"query\": \"$(escapef "${query_orig:-${*:-${query:-err}}}")\",
					  \"count\": 30,
					  \"need_content\": true
					}" )" \
					\| jq -r "'.results[] |
  \"Title: \(.title)\nDate: \(.date)\nURL: \(.url)\n\n\(.content)\n\" '" \
					|| RET=${RET:-$?}
				    ;;
				#simple search dump
				*)
				    cmdf /url${append:+:} "${url:-err}";
				    ;;
			esac;

			((RET)) || REPLY="${REPLY}"${REPLY:+$'\n\n'}"${*}";

			trap "-" RETURN;
			trap "exit 130" INT;
			return 0;
			;;
		q|quit|exit|bye)
			send_tiktokenf '/END_TIKTOKEN/' && wait
			echo '[bye]' >&2; exit 0
			;;
		[hrbp][ooor][mooo][ettc]/*|[bulotm][isipmn][nrbtpt]/*)
		# /{home,root,boot,proc,bin,usr,lib,opt,tmp,mnt}/
			return 181;  #skip filepaths
			;;
		*)
			#run shell command?
			if [[ ${argv[0]:0:64} = *([$IFS:-])\!\![!$IFS!:-]* ]]
			then  #interactive shell cmd
				cmdf //sh "${1##*([$IFS!:-])}";
				return;
			elif [[ ${argv[0]:0:64} = *([$IFS:-])\![!$IFS!:-]* ]]
			then  #shell cmd dump
				cmdf  /sh "${1##*([$IFS!:-])}";
				return;
			#one-letter command combo?
			#preempted: -cc -DD -dd -HH* -vv* -VV -xx -wz -zw -ZZ*  #2025-08-03
			#available: MNaACcDdGghHPJjKLlmnpbRrs:Sto-qvVxYyWwZzukiFUuprgq
			elif ((CMD_ENV!=211)) && ((${#argv[0]}<32)) &&
				[[ ${argv[0]:0:32} != '--'[a-z-][a-z-][a-z-][a-z-]* ]] &&
				[[ ${argv[0]:0:32} = [/!-]*([/!-])[A-Za-z0-9][A-Za-z0-9.\|\ /!-]*([A-Za-z0-9.\|\ /!-]) ]]
			then
				buff= var= m= n=;
				for ((n=0;n<${#argv[0]};n++))
				do
					var= m=;
					case "${argv[0]:n:1}" in
						[%:0-9.\|\ ]) 	continue;;  #danger / skip
						[/!-])  #operators
							((n)) && argv[0]="${argv[0]:n:1}${argv[0]:1}";

							#check for possible double operators (single-shot)
							if [[ ${argv[0]:n:1} = [/!] ]] &&
								[[ ${argv[0]:n:1} = ${argv[0]:n+1:1} ]]
							then
								buff=${argv[0]:n+1:1};
								continue;
							#last command: /, !, //, and !! (^^space block^^)
							elif [[ ${argv[0]:n:1} = [/!] ]] &&
								((n+1==${#argv[0]}))
							then 	:;
							else 	continue;
							fi;;
						[MN])
							var='/!-';;  #response / model capacity tokens
					esac;

					#process duplicate letters as single command: -xx, -vv
					#process numbers as argument to command: -Ct1.2x, -C -t 1.2 -x
					#test: -CCvvv23666/4000za.3A4.4/5555, --t1.2a0A0-333/5555
					for ((m=1;m<${#argv[0]}-n;m++))
					do
						[[ ${argv[0]:n+1:1} = [A-Za-z] ]] && {
							[[ ${argv[0]:n+m:1} = [\\${argv[0]:n:1}] ]] || {
								((--m)); break;
							};
						};
						[[ ${argv[0]:n+m:1} = [0-9.\|\ \\${argv[0]:n:1}${var}] ]] || {
							((--m)); break;
						};
					done;

					buff="${argv[0]:0:1}${buff:0:1}${argv[0]:n:1+m}";
					buff="${buff%%*([ ])}";

					#block command / not useful
					case "${buff}" in
					[/!][/.]|[-][/.]|\
					[/!][%:Sscfg]*|[-][%:S]*)
						if ((n<2))
						then 	return 181;
						else 	_warmsgf "Command:" "Block -- \`${buff:0:2}\`";
							return 0;
						fi;;
					esac;

					((n<2)) || echo >&2;
					cmdmsgf "Command Run" "\`${buff}\`";  #!#

					CMD_ENV=211 cmdf "${buff}" ||
						if ((m))  #duplicate-letter command fail
						then
							#try single-letter command
							((OPTV>1)) || _clr_lineupf $((11+1+3+2+${#buff}));  #!#
							buff="${argv[0]:0:1}${argv[0]:n:1}";
							cmdmsgf "Command Run" "\`${buff}\`";  #!#
							CMD_ENV=211 cmdf "${buff}" && m=;
						else 	! :;
						fi ||
						if ((n<2))
						then
							((OPTV>1)) || _clr_lineupf $((11+1+3+2+${#buff}));  #!#
							return 181;
						else
							_warmsgf "Command:" "Fail  -- \`${buff}\`";
							return 0;  #some cmd has executed successfully
						fi;
					buff=; ((n+=m));
				done;
				return 0;
			else
				return 181;  #illegal command
			fi
			;;
	esac;
	((OPTEXIT>1)) && exit;
	{ ((OPTCMPL)) && typeset Q_TYPE; [[ ${RESTART-$Q_TYPE} != @($'\n'|\\n)* ]] && echo >&2 ;}  #newline
	if ((OPTX && REGEN<1 && !xskip))
	then 	printf "\\r${BWHITE}${ON_CYAN}%s\\a${NC}" ' * Press Enter to Continue * ' >&2;
		read_charf >/dev/null;
	fi;
       	return 0;
}

#restricted cmdf()
#avoid disrupting pre-request interface and flow
function rcmdf
{
	typeset BLOCK_USR BLOCK_CMD EDIT JUMP REGEN REPLY REPLY_OLD REPLY_CMD REPLY_CMD_DUMP RESUBW RET SKIP PSKIP WSKIP HARGS OPTAWE BAD_RES BCYAN CYAN ON_CYAN;

	SKIP_SH_HIST=1 REGEN=181 CMD_ENV=201 cmdf "$@";

	(($?==181)) && RED="${INV/0;/1;}" _warmsgf 'illegal command' '' $'\a\n';
	((${#REPLY}+${#BLOCK_USR}+${#BLOCK_CMD}+JUMP+REGEN+RESUBW==0)) || RED="${INV/0;/1;}" _warmsgf 'Warning:' 'Command block' $'\a\n';
}

#print msg to stderr
#usage: _sysmsgf [string_one] [string_two] ['']
#avoid newlines at the start and middle of strings because of colour leaking!
function _sysmsgf
{
	printf "${BWHITE}%s${NC}${Color200}${2:+ }%s${NC}${3-\\n}" "$1" "$2" >&2
}
function sysmsgf
{
	((OPTV>1)) && return
	_sysmsgf "$@"
}

function _warmsgf
{
	BWHITE="${RED}" Color200="${Color200:-${RED}}" \
	_sysmsgf "$@"
}

#command feedback
function _cmdmsgf
{
	BWHITE="${WHITE}" Color200="${CYAN}" \
	_sysmsgf "$(printf '%-11s' "$1")" "=> ${2:-unset}" "${@:3}"
}
function cmdmsgf
{
	((OPTV>1)) && return
	_cmdmsgf "$@"
}
function _onoff
{
	((${1:-0})) && printf '%s' ON || printf '%s' OFF
}

#check if buffer file is open and set another one
function set_filetxtf
{
	typeset procs base ext var n;
	var=${FILETXT} ext=${FILETXT##*.} base=${FILETXT_DEF%.*};
	base=${base%%.@($$|[0-9][0-9]|[0-9])};  #strip previous index
	[[ ${FILETXT} = "${base}.$$".* ]] && base="${base}.$$";

	procs=$(ps -ax -ww -o command= || ps a) || return 1;
	while [[ "${procs}"$'\n' = *"${VISUAL:-${EDITOR:-vim}} $var"[$' \t\n']* ]] ||
		{ 	((n)) && [[ -e $var || -L $var ]] ;}
	do 	((n<32)) || { 	! _warmsgf 'Err:' 'No free editor buffer'; return 1 ;}
		((++n)); var="${base}.${n}.${ext}";
	done;

	((!n)) || (set -C; : >"$var") || return 1;
	FILETXT="${var:-$FILETXT}";
}

#main plain text editor
function _edf
{
	${VISUAL:-${EDITOR:-vim}} "$1" </dev/tty >/dev/tty
}

#text editor stdout wrapper
function ed_outf
{
	set_filetxtf
	printf "%s${*:+\\n}" "${*}" > "$FILETXT"
	_edf "$FILETXT" &&
	cat -- "$FILETXT"
}

#text editor chat wrapper
function edf
{
	typeset ed_msg pre rest pos ind sub inst_edit instruction prev reply var
	ed_msg=",,,,,,(edit below this line),,,,,,"

	((${#RESTART})) && rest="$(_unescapef "$RESTART")";
	#((OPTC)) && rest="${RESTART-$Q_TYPE}" || rest="${RESTART}"; rest="$(_unescapef "$rest")";

	if ((CHAT_ENV)) && ((MTURN+OPTRESUME))  #G#
	then 	typeset HIST="" HIST_C="";
		MAIN_LOOP=1 Q_TYPE="\\n${Q_TYPE}" A_TYPE="\\n${A_TYPE}" MOD= \
		  OLLAMA= TKN_PREV= MAX_PREV= OPTHH=1 set_histf  #"${rest}${*}"
	fi

	instruction=${GINSTRUCTION:-${INSTRUCTION:-${ANTHROPICAI:+$INSTRUCTION_OLD}}};

	#anthropic instruction duplicated display
	if ((ANTHROPICAI)) && ((${#instruction}))
	then 	var=$(escapef "$instruction");
		[[ "${HIST:0:${#var}+32}" = "${var}"* ]] && instruction= ;
		var= ;
	fi;

	pre="${instruction}"${instruction:+$'\n\n'}"$(unescapef "$HIST")"${PREPEND:+$'\n\n'}"${PREPEND}"

	((${#PREPEND})) ||
	if ((${#instruction}==${#pre}-2)) || ((${#INSTRUCTION_OLD}==${#pre}-2)) ||
	   ((CHAT_ENV && MTURN+OPTRESUME && HIST_LOOP==1))  #G#
	then 	inst_edit=1 &&  #instruction editing on
		ed_msg=",,,,,,(edit ABOVE AND BELOW this line),,,,,,"
	fi

	set_filetxtf

	#restore buffer across invocations
	if [[ ! -s "$FILETXT" ]] && { [[ $* = @([Ll]ast|[Rr]etry) ]] || ((OPTE>1)) ;}
	then 	cache_copyf "$FILETXT_DEF" "$FILETXT";
	fi

	((OPTCMPL)) || [[ ${pre:0:512} != *[!$IFS]* ]] || pre="${pre}"$'\n\n'"${ed_msg}"
	if [[ $* = @([Ll]ast|[Rr]etry) ]]
	then 	set --; OPTE= pre= ;
	elif ((OPTE>1))  #options -eex edit last buffer
	then 	printf "%s\\n" "${1:+${NL}${NL}}${*}" >> "$FILETXT"; OPTE= pre= ;  #dont clear buffer
	else 	printf "%s\\n" "${pre}${pre:+${NL}${NL}}${rest}${*}" > "$FILETXT";
	fi

	_edf "$FILETXT"

	while [[ -f $FILETXT ]] && pos="$(<"$FILETXT")"
		cache_copyf "$FILETXT" "$FILETXT_DEF";

		if ((inst_edit)) && [[ "$pos" != "${pre}"* ]]
		then 	inst_edit= ;  #instruction editing
			prev=$(sed -n "1,/${ed_msg}/ p" <<<"${pos}");
			instruction=$(sed "/${ed_msg}/ d" <<<"${prev}");
		    ((${#prev}==${#instruction})) || {  #skip?

			trim_lrf "$instruction" "$SPC";
			instruction="$TRIM";
			pre="$prev";
			if ((${#instruction}))
			then 	if ((GOOGLEAI))
				then 	GINSTRUCTION="$instruction" INSTRUCTION=;
					INSTRUCTION_OLD="$instruction";
				elif ((ANTHROPICAI))
				then 	INSTRUCTION_OLD="$instruction" INSTRUCTION=;
				else 	INSTRUCTION="$instruction";
					INSTRUCTION_OLD="$instruction";
				fi;
			fi
 			((HIST_LOOP==1)) && OPTX= cmdf /break
		    }
		fi
		[[ "$pos" != "${pre}"* ]]  #|| [[ "$pos" = *"${rest:-%#%#}" ]]
	do 	_warmsgf "Bad edit:" "[E]dit, [r]edo, [c]ontinue, [a]bort, [/]cmd, [?] " ''
		reply=$(read_charf)
		case "$reply" in
			[-/!])  echo $'\ncommand:' >&2;
				OPTCTRD= readf -i "$reply" reply </dev/tty;
				rcmdf "$reply"; _edf "$FILETXT";;  #cmd
			[AQ]) echo '[bye]' >&2; return 202;;  #exit
			[aq]) echo '[abort]' >&2; return 201;;  #abort
			[CcNn]) break;;      #continue
			[Rr])  return 200;;  #redo
			[Hh?\;:]) printf "\n${BWHITE}--- %s ---${NC}\n" "Bad Edit" >&2;
				printf "  ${BWHITE}%-14s${NC} %s\n" \
					"[E]dit"     "Re-open buffer in \$EDITOR" \
					"[r]edo"     "Discard edits, restart prompter" \
					"[c]ontinue" "Accept modified preamble/buffer" \
					"[a]bort"    "Abort edit loop" \
					"[/]cmd"     "Run chat command, then edit" \
					"[Q]"        "Quit script" >&2;
				echo >&2;;
			[Ee]|$'\e'|*) REPLY_CMD_DUMP= REPLY_CMD=;
				_edf "$FILETXT";;  #edit
		esac
	done; printf '\n---\n\n' >&2;

	ind=320 sub="${pos:${#pre}:${ind}}"
	if ((OPTCMPL))
	then 	((${#rest})) &&
		sub="${sub##$SPC"${rest}"}"
	elif ((${#rest}))
	then 	sub="${sub##?($SPC"${rest%%$SPC}")$SPC}"
	else 	sub="${sub##$SPC}"
	fi
	pos="${sub}${pos:$((${#pre}+${ind}))}"

	printf "%s\\n" "$pos" > "$FILETXT"
	cache_copyf "$FILETXT" "$FILETXT_DEF";

	if ((CHAT_ENV)) && cmdf "$pos"
	then 	((JUMP+REGEN+SKIP+EDIT)) || REPLY=;  #O#
		RET=; return 200;
	fi
}

#readline edit command line in text editor without executing it
function _edit_no_execf
{
	set_filetxtf;
	printf '%s\n' "$READLINE_LINE" >"$FILETXT";
	if _edf "$FILETXT" && [[ -s $FILETXT ]]
	then 	READLINE_LINE=$(<"$FILETXT");
		READLINE_POINT=${#READLINE_LINE};
		printf "${BCYAN}" >&2;
	fi;
}
#https://superuser.com/questions/1601543/ctrl-x-e-without-executing-command-immediately

#(un)escape from/to json (bash truncates input on \000)
function _escapef
{
	sed -e 's/\\/\\\\/g; s/$/\\n/' -e '$s/\\n$//'  \
	    -e $'s/\r/\\\\r/g; s/\t/\\\\t/g; s/"/\\\\"/g;' \
	    -e $'s/\a/\\\\a/g; s/\f/\\\\f/g; s/\b/\\\\b/g;'  \
	    -e $'s/\v/\\\\v/g; s/\e/\\\\u001b/g; s/[\03\04]//g;' <<<"$*" \
	| tr -d '\n\000'
}  #fallback
function _unescapef { 	printf -- '%b' "$*" ;}  #fallback

function unescapef {
	((${#1})) || return
	jq -Rr '"\"" + . + "\"" | fromjson' <<<"$*" || ! _unescapef "$*"
}
function escapef {
	((${#1})) || return
	printf '%s' "$*" | jq -Rrs 'tojson[1:-1]' || ! _escapef "$*"
}
# json special chars: \" \/ b f n r t \\uHEX
# characters from U+0000 through U+001F must be escaped

function _break_sessionf
{
	[[ -f "$FILECHAT" ]] || return; typeset tail;

	tail=$(tail -n 16 -- "$FILECHAT") || return;
	((${#tail}>128)) && tail=${tail:${#tail}-128};

	[[ BREAK${tail} = *[Bb][Rr][Ee][Aa][Kk]*([$IFS]) ]] \
	|| printf '%s%s\n' "$1" 'SESSION BREAK' >> "$FILECHAT";
}
function break_sessionf
{
	BREAK_SET=1;
	_sysmsgf 'SESSION BREAK';
}

#fix: remove session break
function fix_breakf
{
	typeset tail
	tail=$(tail -n 1 "$1" 2>/dev/null)
	((${#tail}>128)) && tail=${tail:${#tail}-128};

	[[ ${tail} = *[Bb][Rr][Ee][Aa][Kk]*([$' \t']) ]] &&
	  sed -i -e '$d' "$1" && _sysmsgf 'Session Break Removed';
}

#fix variable value, add zero before/after dot.
function fix_dotf
{
	eval "[[ \$$1 != *[!0-9.+-]* ]] || return;
	[[ \$$1 = .[0-9]* ]] && $1=0\$${1};
	[[ \$$1 = *[0-9]. ]] && $1=\${${1}}0;
	[[ \$$1 = -.[0-9]* ]] && $1=-0\${${1}:1}";
}

#try to fix bash extended history file
function fix_bash_histf
{
	sed -i -e $'1i\\\n'"#$(timef)"$'\\\ntrue\n' "${1}";
}

#check whether bash history file starts with a valid timestamp marker
function check_bash_histf
{
	typeset head
	IFS= read -r head <"${1}" && [[ "$head" = '#'[0-9]* ]]
}

#minify json
function json_minif
{
	typeset blk;
	if [[ ${BLOCK:0:32} = @* ]]
	then 	blk=$(jq -c . "${BLOCK##@}") || return
		printf '%s\n' "$blk" >"${BLOCK##@}"
	else 	blk=$(jq -c . <<<"$BLOCK") || return
		BLOCK="${blk:-$BLOCK}"
	fi
}

#format for chat completions endpoint
#usage: fmt_ccf [prompt] [role]
function fmt_ccf
{
	typeset var type object
	typeset -l ext
	[[ ${1:0:320} = *[!$IFS]* ]] || ((${#MEDIA[@]}+${#MEDIA_CMD[@]})) || return

	if ! ((${#MEDIA[@]}+${#MEDIA_CMD[@]}))
	then
		((ANTHROPICAI)) && [[ $2 = system ]] && return 1;

		if { ((ANTHROPICAI)) || is_anthropic_openrouterf ;} &&
			((ANTHROPICAI_CACHE_CONTROL_DISABLE<=0))
		then  #claude prompt caching control
			printf '{"role": "%s", "content": [{"type": "text", "text": "%s", "cache_control": {"type": "ephemeral"%s} }]}\n' "${2:-user}" "$1" "${ANTHROPICAI_CACHE_CONTROL_TTL:+, \"ttl\": \"${ANTHROPICAI_CACHE_CONTROL_TTL:-5m}\"}";
			#minimum cacheable prompt length: 4096 tokens for Claude Opus 4.5 else 1024-2048 tokens
			#https://platform.claude.com/docs/en/build-with-claude/prompt-caching#ttl-support
		else
			printf '{"role": "%s", "content": "%s"}\n' "${2:-user}" "$1";
		fi
	elif ((OLLAMA))
	then
		printf '{"role": "%s", "content": "%s",\n' "${2:-user}" "$1";

		ollama_mediaf && printf '%s' ' }'
	elif is_visionf "$MOD" || is_amodelf "$MOD"
	then
		printf '{ "role": "%s", "content": [ ' "${2:-user}";

		((${#1})) &&
		if ((EPN==12))
		then 	printf '{ "type": "input_text", "text": "%s" }' "$1";
		else 	printf '{ "type": "text", "text": "%s" }' "$1";
		fi

		for var in "${MEDIA[@]}" "${MEDIA_CMD[@]}"
		do
			[[ "$var" = \~\/* ]] && var="$HOME/${var:2}";

			if [[ ${var:0:320} != *[!$IFS]* ]]
			then
				continue;
			elif { [[ -s $var ]] && is_audiof "$var" ;} ||
				{ ((MISTRALAI)) && _is_audiof "$var" ;}
			then
				ext=${var##*.};
				((${#ext}<7)) || ext=;
				case "$ext" in mp3|opus|aac|flac|wav|pcm16|ogg) :;;
					*)  _warmsgf 'Warning:' "Filetype may be unsupported -- ${ext:-extension_err}" ;;
				esac

				((${#1}+object)) && printf ',';
				if ((MISTRALAI)) && [[ ! -e $var ]]  #mistral img url
				then
				  printf '\n{ "type": "input_audio", "input_audio": { "data": "%s", "format": "%s" } }' "$var" "${ext:-mp3}";
				  object=1;
				else
				  printf '\n{ "type": "input_audio", "input_audio": { "data": "%s", "format": "%s" } }' "$(base64 <"$var" | tr -d $'\n')" "${ext:-mp3}";
				  object=1;
				fi
			elif [[ -s $var ]]
			then
				ext=${var##*.} ext=${ext/[Jj][Pp][Gg]/jpeg};
				((${#ext}<7)) || ext=;
				case "$ext" in jpeg|png|gif|webp) :;;  #20MB per image
					*)  _warmsgf 'Warning:' "Filetype may be unsupported -- ${ext:-extension_err}" ;;
				esac

				((${#1}+object)) && printf ',';
				if ((ANTHROPICAI))
				then
				  printf '\n{ "type": "image", "source": { "type": "base64", "media_type": "image/%s", "data": "%s" } }' "${ext:-jpeg}" "$(base64 <"$var" | tr -d $'\n')";
				  object=1;
				else
				  if ((EPN==12))
				  then
				  printf '\n{ "type": "input_image", "image_url": "data:image/%s;base64,%s" }' "${ext:-jpeg}" "$(base64 <"$var" | tr -d $'\n')";
				  object=1;

				  else
				  printf '\n{ "type": "image_url", "image_url": { "url": "data:image/%s;base64,%s" } }' "${ext:-jpeg}" "$(base64 <"$var" | tr -d $'\n')";
				  #groq: detail  string  Optional  #groq: image URL or base64
				  object=1;
				  fi
				fi
			else  #img url
				((${#1}+object)) && printf ',';

				if ((ANTHROPICAI))
				then
				  printf '\n{ "type": "image", "source": { "type": "url", "url": "%s" } }' "$var";
				  object=1;

				else  #mistral, groq
				  _is_audiof "$var" && type="audio" || type="image";

				  if ((EPN==12))
				  then
				  printf '\n{ "type": "input_%s", "%s_url": "%s" }' "$type" "$type" "$var";
				  object=1;

				  else
				  printf '\n{ "type": "%s_url", "%s_url": { "url": "%s" } }' "$type" "$type" "$var";
				  object=1;
				  fi
				fi;
			fi
		done;
		printf '%s\n' ' ] }';
	fi
}

#remove implicit refs .. and .
#ex: a/b/../img.gif -> a/img.gif
function rmimpf
{
	sed -E  -e 's|[^/]+/\.\./|| ;s|^\./|| ;s|/\./|/|' \
		-e 's|[^/]+/\.\./|| ;s|^\./|| ;s|/\./|/|' \
		-e 's|[^/]+/\.\./|| ;s|^\./|| ;s|/\./|/|' #3x
}
#see: realpath

# file picker
function _file_pickf
{
	typeset file
	file=${1:-${PWD:-$HOME}}/

	__set_fpick;

	case "$file" in
		\~\/*) 	file="$HOME/${file:2}";
		;;
		[!/]*) 	[[ -e $PWD/$file ]] && file="$PWD/$file";
		;;
	esac;

	while file=$(__fpick "$file")
		case $? in
		2) 	typeset TIPS_DIALOG;
			continue;
			;;
		1) 	__clr_dialogf;
			_sysmsgf "No file selected";
			return 1;
			;;
		-1|5|128|130|255) __clr_dialogf;
			_warmsgf "An unexpected error has occurred";
			return 1;
			;;
		esac;
	do 	typeset TIPS_DIALOG;
		[[ -d ${file:-$PWD} ]] || [[ ! -f $file ]] || break;
	done;
	__clr_dialogf;

	printf '%q' "$file";
}
function __set_fpick
{
	typeset cmd
	declare -f "__fpick" >/dev/null 2>&1 && return;

	((NO_DIALOG)) || {
	  ((${#DISPLAY})) && set -- "$@" kdialog zenity osascript;
	  ((${#TERMUX_VERSION})) && set -- "$@" termux-dialog  ;}
	for cmd in "$@" vifm ranger nnn dialog
	do 	command -v "$cmd" >/dev/null 2>&1 && break;
	done;
	case "$cmd" in 	dialog) DIALOG_CLR=1;; esac;

	eval "function __fpick { _${cmd//-/_}_pickf \"\$@\" ;}"  #_dialog_pickf
}

function _dialog_pickf
{
	((${#TIPS_DIALOG})) && dialog --colors --timeout 3 --backtitle "File Picker Tips" --begin 3 2 --msgbox "$TIPS_DIALOG" 14 40  >/dev/tty;
	dialog --help-button --backtitle "File Picker" --title "File Select" --fselect "$1" 24 80  2>&1 >/dev/tty;
	case $? in
		2) 	dialog --colors --backtitle "File Picker" --title "File Picker Help" --msgbox "$HELP_DIALOG" 24 56  2>&1 >/dev/tty;
			return 2;;
		*) 	return;;
	esac
	#-1:error, 1:cancel, 2:help, 3:extra, 5:timeout, 255:ESC
}
#whiptail warp
function whiptailf
{
	typeset arg args; args=();
	for arg  #option check
	do 	case "$arg" in
		    [!-]*|-1|--backtitle|-button|--checklist|--clear|\
		    --defaultno|--fb|--gauge|-height|--infobox|\
		    --inputbox|-key|--menu|--msgbox|--nocancel|\
		    --noitem|-options|--passwordbox|--radiolist|\
		    --scrolltext|-string|--title|--topleft|--yesno)
		        args=("${args[@]}" "${arg//\\Z[[:alnum:]]}");;
		    #*) echo "whiptail: ignore option -- $arg" >&2;;
		esac;
	done;
	whiptail "${args[@]}";
}
function test_dialogf
{
	((!NO_DIALOG)) || return; ((OK_DIALOG)) && return;
	if command -v dialog
	then 	OK_DIALOG=1;
	elif command -v whiptail
	then 	function dialog { 	whiptailf "$@" ;};
		OK_DIALOG=1;
	else 	false;
	fi >/dev/null 2>&1;
}

function _termux_dialog_pickf
{
	printf '%s/%s' "${1%%/}" "$(
		termux-dialog sheet -v"$(IFS=$'\t\n'; printf '%q,' .. $(_ls_pickf "$1") ..)." | jq -r .text;
	)" | rmimpf;
}
#{ termux-storage-get || am start -a android.intent.action.OPEN_DOCUMENT -d /storage/emulated/0 -t '*/*' ;}
#https://wiki.termux.com/wiki/Internal_and_external_storage
function _ls_pickf
{
	shopt -s nullglob;
	cd "$1" || return;
	printf '%s\n' */;
	printf '%s\n' * |  __ls_pickf
	printf '%s\n' .*/;
	printf '%s\n' .* | __ls_pickf
}
function __ls_pickf
{
	typeset file
	while IFS= read -r file; do
	[[ -d $file ]] || [[ -L $file ]] || printf '%s\n' "$file"; done;
}
function _nnn_pickf { nnn -p - "$1" ;}
function _vifm_pickf { vifm --no-configs -c "set nosave" -c "only" -c "set mouse=a" --choose-files - "$1" ;}
function _ranger_pickf { : >"$FILEFIFO"; ranger -c --cmd="set mouse_enabled true" --choosefile="$FILEFIFO" "$1" >/dev/tty; cat -- "$FILEFIFO" ;}
function _kdialog_pickf { kdialog --getopenfilename "$1" 2>/dev/null ;}
function _zenity_pickf { zenity --file-selection --filename="$1" --title="Select a File" 2>/dev/null ;}
function _osascript_pickf { osascript -l JavaScript -e 'a=Application.currentApplication();a.includeStandardAdditions=true;a.chooseFile({withPrompt:"Please select a file:"}).toString()' ;}

TIPS_DIALOG='\n- \ZbNavigation:\ZB Use \ZbTAB\ZB, \ZbSHIFT-TAB\ZB and \ZbARROW KEYS\ZB.\n\n- \ZbSelect:\ZB Press \ZbSPACE-BAR\ZB.\n\n- \ZbMouse:\ZB \ZbCLICK\ZB to select and \ZbSPACE\ZB to complete.'
HELP_DIALOG='\n- \ZbMove:\ZB Use \ZbTAB\ZB, \ZbSHIFT+TAB\ZB, or \ZbARROW KEYS\ZB.\n\n- \ZbScroll:\ZB Use \ZbUP and DOWN\ZB arrow keys in lists.\n\n- \ZbSelect:\ZB Press \ZbSPACE\ZB to copy to text box.\n\n- \ZbAutocomplete:\ZB Type \ZbSPACE\ZB to complete names.\n\n- \ZbConfirm:\ZB Press \ZbENTER\ZB or click "\ZbOK\ZB".\n\n\n\ZuHappy browsing!\ZU'

#print entries with 1-9 indexes or '.' for dialog
function _dialog_optf
{
	typeset i v m
	m=8192;

	printf 'loading options\r' >&2;
	for ((i=0;i<${#};i++))
	do
	    ((i<9)) && v=$((i + 1)) || v=.;
	    printf "%s\n%s\n" "${@: i+1: 1}" "$v";
	    ((i<m)) || { 	printf "err: _dialog_optf() -- loop limit (%d) exceeded\\n" "$m" >&2; return ;}
	done
	printf '               \r' >&2;
}

#check for pure text completions conditions, or insert mode with null suffix
function test_cmplsf
{
	((OPTCMPL && !OPTSUFFIX)) || ((OPTSUFFIX)) ||
	((!RESPONSES_API && !OPTCMPL && !OPTC && !MTURN && !OPTSUFFIX && EPN==0))
}

#set media for ollama *generation endpoint*
function ollama_mediaf
{
	typeset var n
	set -- "${MEDIA[@]}" "${MEDIA_CMD[@]}";
	[[ -n $* ]] || return;
	printf '\n"images": ['
	for var
	do 	((++n))
		if [[ ${var:0:320} != *[!$IFS]* ]]
		then 	continue;
		elif [[ -f $var ]] && [[ -s $var ]]
		then 	printf '"%s"' "$(base64 <"$var" | tr -d $'\n')";
			((n < ${#})) && printf '%s' ',';
		fi
	done;
       	printf '%s' ']'
}

#process files and urls from input
#filenames with spaces must be backslash-quoted
function media_pathf
{
	typeset var ind m n
	#process only the last line of input
	set -- "$(sed -e 's/\\n/\'$'\n''/g; s/\\\\ /\\ /g; s/^[[:space:]|]*//; s/[[:space:]|]*$//; /^[[:space:]]*$/d' <<<"$*" | sed -n -e '$ p')";  #L#

	while [[ "${1:0:256}" = *[[:alnum:]]* ]] && ((m<256))
	do
		((++m)); var=;
		if [[ -f $1 ]]
		then 	var="$1";
		else 	[[ "$1" = *[\|]* ]] && var=$(sed 's/^.*[|][[:space:]|]*//' <<<"$1");
			[[ -f ${var//\\} ]] || var=$(sed 's/^.*[^\\][[:space:]]//; s/^[[:space:]|]*//' <<<"$1");
		fi; ind=${#var};
		[[ "$var" = *\\* ]] && var="${var//\\}";
		[[ "$var" = \~\/* ]] && var="$HOME/${var:2}";

		#check if file or url and add to array (max 20MB)
		if is_imagef "$var" || is_audiof "$var" ||
			{ ((!GOOGLEAI)) && is_linkf "$var" ;}
		then
			((++n));
			if ((CMD_CHAT))
			then 	MEDIA_CMD=("${MEDIA_CMD[@]}" "$var");
				MEDIA_CMD_IND=("${MEDIA_CMD_IND[@]}" "$var");
			else 	MEDIA=("$var" "${MEDIA[@]}");  #read by fmt_ccf()
				MEDIA_IND=("$var" "${MEDIA_IND[@]}");
			fi;

			((${#1}-ind < 0)) && { 	_warmsgf 'Err: media_pathf():' "negative index -- $((${#1}-ind))"; break ;}
			trim_rf "${1: 0: ${#1}-ind}" $'*(\\[tnr]|[ \t\n\r|])';
			set -- "$TRIM";
		else
			((${#var})) || var='#';  #safety first!
			((OPTV==100)) || [[ $var = *[[\]\<\>{}\(\)\|*@^\$\ ]* ]] ||
			  [[ ${var:0:1}${var:${#var}-1} = *["'"\"?!%\&\#\;:,=-]* ]] ||
			  [[ $var != *[[:alnum:]][/.][[:alnum:]]* ]] || [[ ${1:0:128} = "${var:0:128}"* ]] || {
			  var="${var:0: COLUMNS-25}$([[ -n ${var: COLUMNS-25} ]] && printf '\b\b\b%s' ...)";
			  _warmsgf 'multimodal: invalid --' "\`\`${var//${TAB}/ }''";
			}

			break;
			#set -- "${1: 0: ${#1}-ind}";  #remove bad input
		fi  #https://stackoverflow.com/questions/12199059/
		trim_lf "$1" $'*([ \n\t\r|]|\\\\[ntr])';
		set -- "$TRIM";
	done; ((n));
}

function _is_linkf
{
	[[ ! -f $1 ]] || return;
	case "$1" in
		[Hh][Tt][Tt][Pp][Ss]://* | [Hh][Tt][Tt][Pp]://* | [Ff][Tt][Pp]://* | [Ff][Ii][Ll][Ee]://* | telnet://* | gopher://* | about://* | wais://* ) :;;
		*?.[Hh][Tt][Mm] | *?.[Hh][Tt][Mm][Ll] | *?.[A-Za-z][Hh][Tt][Mm][Ll] | *?.[Hh][Tt][Mm][Ll]? | *?.[Aa][Ss][CcPp][Xx] | *?.[Xx][Mm][Ll] | *?.com | *?.com/ | *?.com.[a-z][a-z] | *?.com.[a-z][a-z]/ ) :;;
		[Ww][Ww][Ww].?* ) :;;
		*) false;;
	esac
}
function is_linkf
{
	[[ ! -f $1 ]] || return;

	_is_linkf "$1" || [[ \ $LINK_CACHE\  = *\ "${1:-empty}"\ * ]] ||
	  case "$1" in
	  *[$IFS]*) false;;
	  *[[:alnum:]][-[:alnum:]]*.[[:alnum:]][-[:alnum:]]*|[0-9]*.[0-9]*.[0-9]*.[0-9]*)
	      [[ \ $LINK_CACHE_BAD\  != *\ "${1:-empty}"\ * ]] &&
	      if curl --output /dev/null --connect-timeout 2 --max-time 4 --silent --head --fail --location -H "$UAG" -- "$1" 2>/dev/null
	      then  LINK_CACHE="$LINK_CACHE $1";
	      else  ! LINK_CACHE_BAD="$LINK_CACHE_BAD $1";
	      fi;;
	  *) false;;
	  esac
}
function is_link_nomediaf
{
	is_linkf "$@" && ! _is_mediaf "$@";
}

#check if input is media
function _is_mediaf
{
	_is_imagef "$@" || _is_audiof "$@" ||
	_is_videof "$@" || _is_pdff "$@" ||
	_is_docf "$@" || (__set_outfmtf "$@") ||
	case "$1" in  #extra extensions
		# Archives & Disk Images
		*?.[Zz][Ii][Pp]|*?.[Tt][Aa][Rr]|*?.[Gg][Zz]|*?.[Bb][Zz]2|*?.[Xx][Zz]|*?.[7][Zz]|*?.[Rr][Aa][Rr]|*?.[Ii][Ss][Oo]|*?.[Ii][Mm][Gg]|*?.[Dd][Mm][Gg]) :;;
		# Spreadsheets & Presentations
		*?.[Xx][Ll][Ss][Xx]?|*?.[Pp][Pp][Tt][Xx]?|*?.[Oo][Dd][SsPp]) :;;
		# Executables, Libraries & Packages
		*?.[Ee][Xx][Ee]|*?.[Bb][Ii][Nn]|*?.[Dd][Ll][Ll]|*?.[Ss][Oo]|*?.[Jj][Aa][Rr]|*?.[Cc][Ll][Aa][Ss][Ss]|*?.[Dd][Ee][Bb]|*?.[Rr][Pp][Mm]) :;;
		# Additional Video/Media
		*?.[Mm][Kk][Vv]|*?.[Mm]4[Vv]|*?.[3][Gg][Pp]|*?.[Ww][Mm][AaVv]|*?.[Ss][Vv][Gg]|*?.[Ss][Ww][Ff]) :;;
		*) return 1 ;;
	esac;
}
function is_mediaf
{
	[[ -f $1 ]] && _is_mediaf "$@";
}

function is_txtfilef
{
	[[ -f $1 ]] || return
	case "$1" in
        	*?.[Tt][Xx][Tt] | *?.[Mm][Dd] | *?.[Cc][Ff][Gg] | *?.[Ii][Nn][Ii] | *?.[Ll][Oo][Gg] | *?.[TtCc][Ss][Vv] | *?.[Jj][Ss][Oo][Nn] | *?.[Xx][Mm][Ll] | *?.[Cc][Oo][Nn][Ff] | *?.[Rr][Cc] | *?.[Yy][Aa][Mm][Ll] | *?.[Yy][Mm][Ll] | *?.[Hh][Tt][Mm][Ll] | *?.[Hh][Tt][Mm] | *?.[Ss][Hh] | *?.[CcZz][Ss][Hh] | *?.[Bb][Aa][Ss][Hh] | *?.[Pp][Yy] | *?.[Jj][Ss] | *?.[Cc][Ss][Ss] | *?.[Jj][Aa][Vv][Aa] | *?.[Rr][Bb] | *?.[Pp][Hh][Pp] | *?.[Tt][Cc][Ll] | *?.[Pp][LlSs] | *?.[Rr][Ss][Tt] | *?.[Tt][Ee][Xx] | *?.[Ss][Qq][Ll] | *?.[Ll][Oo][Gg] | *.conf | *?.c | *.bashrc | *.bash_profile | *.profile | *.zshrc | *.zshenv ) return 0;;
	esac
	! _is_imagef "$@" && ! _is_videof "$@" &&
	! _is_audiof "$@" && ! (__set_outfmtf "$@") &&
	[[ "$(file -- "$1")" = *[Tt][Ee][Xx][Tt]* ]]
}

function _is_pdff
{
	case "$1" in
		*?.[Pp][Dd][Ff] | *?.[Pp][Dd][Ff]? ) :;;
		*) false;
	esac;
}
function is_pdff { 	[[ -f $1 ]] && _is_pdff "$1" ;}

function _is_imagef
{
	case "$1" in
		*?.[Pp][Nn][Gg] | *?.[Jj][Pp][Gg] | *?.[Jj][Pp][Ee][Gg] | *?.[Ww][Ee][Bb][Pp] | *?.[Gg][Ii][Ff] | *?.[Hh][Ee][Ii][CcFf] ) :;;
		*) false;;
	esac;
}
function is_imagef { 	[[ -f $1 ]] && _is_imagef "$1" ;}

function _is_videof
{
	case "$1" in
		*?.[Mm][Oo][Vv] | *?.[Mm][Pp][Ee][Gg] | *?.[Mm][Pp][Gg4] | *?.[Aa][Vv][Ii] | *?.[Ww][Mm][Vv] | *?.[Ff][Ll][Vv] ) :;;
		*) false;;
	esac;
}
function is_videof { 	[[ -f $1 ]] && _is_videof "$1" ;}

function _is_audiof
{
	case "$1" in  #mp3..
		*?.[Mm][Pp][34] | *?.[Mm][Pp][Gg] | *?.[Mm][Pp][Ee][Gg] | *?.[Mm][Pp][Gg][Aa] | *?.[Mm]4[Aa] | *?.[Ww][Aa][Vv] | *?.[Ww][Ee][Bb][Mm] | *?.[Oo][Gg][Gg] | *?.[Ff][Ll][Aa][Cc] ) :;;
		*?.[Oo][Pp][Uu][Ss] | *?.[Aa][Aa][Cc] | *?.[Pp][Cc][Mm]16 | *?.[Pp][Cc][Mm] ) :;;
		*) false;;
	esac
}
function is_audiof { 	[[ -f $1 ]] && _is_audiof "$1" ;}

function _is_docf
{
	typeset -l ext=$1
	case "$ext" in
	*.[Dd][Oo][Cc]|*.[Dd][Oo][Cc][Xx]|*.[Oo][Dd][Tt]|*.[Oo][Tt][Tt]|*.[Rr][Tt][Ff]|*.[Pp][Pp][Tt]|*.[Pp][Pp][Tt][Xx]|*.[Oo][Dd][Pp]|*.[Oo][Tt][Pp]|*.[Xx][Ll][Ss]|*.[Xx][Ll][Ss][MmXx]|*.[Oo][TtDd][Ss]) :;;
	*) false;;
	esac;
}
function is_docf { 	[[ -f $1 ]] && _is_docf "$1" ;}

#test whether file is text, pdf file, or url and print out filepath
function is_txturl
{
	((${#1}>1024+256)) && set -- "${1: ${#1}-1024-256}"

	#last line, last file only  #L#
	INDEX=256 trim_lrf "${1##*${NL}}" "$SPC";
	set -- "$TRIM";
	[[ "$1" = \~\/* ]] && set -- "$HOME/${1:2}";

	if [[ -f ${2:-$1} ]]
	then 	set -- "${2:-$1}";
	else 	if [[ $1 = *[\|]* ]]
		then 	trim_lrf "${1##*[|]}" "$SPC";
		else 	trim_lrf "${1##*[!\\][$IFS]}" "$SPC";
		fi;
		set -- "${TRIM##[$IFS]}";
	fi  #C#
	[[ "$1" = \~\/* ]] && set -- "$HOME/${1:2}";

	#path with spaces must be backslash-quoted
	[[ $1 = *\\* ]] && set -- "${1//\\}";
	is_txtfilef "$1" || is_pdff "$1" ||
	    is_docf "$1" || is_link_nomediaf "$1";
	((!${?})) && printf '%s' "$1";
}

#check for multimodal (vision) model
function is_visionf
{
	typeset -l model;
	model=${1##*/} model=${model##@(ft:|[~])};
	model=${model%%:@(free|batch|thinking|reasoning)};

	case "${model}" in
	o[1-3]*-mini*|o1*-preview) 	((MULTIMODAL));;  #glob exceptions
	*vision*|*pixtral*|*llava*|*cogvlm*|*cogagent*|*qwen*|*detic*|*codet*|*kosmos-2*|*fuyu*|*instructir*|*idefics*|*unival*|*glamm*|\
	o[1-9]*|gpt-[4-9]o*|gpt-[4-9][.-][0-9]*|chatgpt*-[4-9]o*|chatgpt*-[4-9][.-][0-9]o*|chatgpt*-[4-9]*|\
	gpt-4o*|gpt-4.[5-9]*|gpt-[5-9]*|gpt-4-turbo|gpt-4-turbo-202[4-9]-[0-1][0-9]-[0-3][0-9]|codex-mini*|codex*|\
	gemini*-1.[5-9]*|gemini*-[2-9].[0-9]*|grok-[3-9]*|*multimodal*|*gpt*-search*|computer-use*|codex-mini*|\
	claude*-[3-9]*|llama[3-9][.-]*|llama-[3-9][.-]*|*mistral-7b*) :;;
	*) 	((MULTIMODAL));;
	esac;

	#!#sync globs with is_responses_apif()!  #N#
}

#check for audio-model
function is_amodelf
{
	typeset -l model;
	model=${1##*/} model=${model##@(ft:|[~])};
	model=${model%%:@(free|batch|thinking|reasoning)};

	case "${model}" in
	*audio*|*speech*|*speaker*|*bark*|*lalm*|*music*|*yi-vl*|*voxtral*) :;;
	*) 	((MULTIMODAL>1));;
	esac;
}

#check and set model modal type
function set_modalf
{
	if is_amodelf "$1"
	then 	MULTIMODAL=2;
	elif is_visionf "$1"
	then 	MULTIMODAL=1;
	else 	! :;
	fi
}

function is_mdf
{
	[[ "\\n$1" =~ (\
[*_][*_][[:alnum:]\"\'¿¡“]|\
\\n\ *\`\`\`|\
\\n\#\#*\ |\
\\n\ \ *[*-]\ |\
\\n\ \ *[0-9IiVvXx][0-9IiVvXx]*\.\ |\
\[[^\]]*\]\([^\)]*\)) ]]
}

# Filtro HTML
#https://ascii.cl/htmlcodes.htm
#https://www.freeformatter.com/html-entities.html
function sedhtmlf
{
	if command -v python3 >/dev/null 2>&1
	then
		python3 -c 'import sys, html; sys.stdout.write(html.unescape(sys.stdin.read()))'
	elif command -v perl >/dev/null 2>&1 && perl -MHTML::Entities -e 1 2>/dev/null
	then
		perl -MHTML::Entities -CS -pe 'decode_entities($_)'
	else
		sed 's/&quot;/"/g; s/&amp;/\&/g; s/&lt;/</g; s/&gt;/>/g; s/&#39;/'"'"'/g'
	fi
}  #[DEPRECATED DEPENDENCY]
#LC_CTYPE must not be C or POSIX
#https://dias.dev/2023-08-01-como-remover-acentos-de-palavras-com-php/
#dump youtube video transcription
function yt_transf
{
	#curl -Ls -H "$UAG" "$1" |
	grep -o '"baseUrl":"https://www.youtube.com/api/timedtext[^"]*' |
	cut -d \" -f4 |
	sed 's/\\u0026/\&/g' |
	xargs curl -Ls -H "$UAG" |
	grep -o '<text[^<]*</text>' |
	sed -E 's/<text start="([^"]*)".*>(.*)<.*/\1 \2/' |
	sed -e $'s/\302\240/ /g' -e 's/\xc2\xa0/ /g;s/&amp;/\&/g' |
	{ sedhtmlf || cat ;} |
	awk '{$1=sprintf("%02d:%02d:%02d",$1/3600,$1%3600/60,$1%60)}1' |
	awk 'NR%n==1{printf"%s ",$1}{sub(/^[^ ]* /,"");printf"%s"(NR%n?FS:RS),$0}' n=2 |
	awk 1 | sed 's/^00://';
}  #[DEPRECATED]
#https://stackoverflow.com/questions/9611397

#dump youtube video description
function yt_descf
{
	#curl -Ls -H "$UAG" "$1" |
	grep -o -e '"videoDetails":{[^}]*}' | grep -oe '":"[^"]*"' | { sedhtmlf || cat ;};
}  #[DEPRECATED]
#"shortDescription",'eow-description'
#https://stackoverflow.com/questions/72354649/
#https://stackoverflow.com/questions/76876281/

function vimeo_transf
{
	typeset browser url

	if browser=$(set_jbrowsercmdf)
	then
		url=$( ${browser} "${*}" |
		  grep -o -e 'src="/texttrack[^"]*.[sv][rt][t][^"]*"' | sed 's/^[^"]*"//; s/"$//' );

		((${#url})) && curl -Ls -H "$UAG" "https://player.vimeo.com${url%%${IFS}*}";
	else
		! _warmsgf 'Err:' 'Transcription dump requires JavaScript-capable cli-browser';
	fi;
}  #[DEPRECATED]
#https://developer.vimeo.com/api/reference/videos#get_transcript_metadata

function vimeo_descf
{
	curl -Ls -H "$UAG" -H 'x-requested-with: XMLHttpRequest' "https://vimeo.com/api/oembed.json?url=${*}" | jq .;
}  #[DEPRECATED]

#alternative to du
#`du --apparent-size`
function duf
{
	typeset s x u y
	wc -c -- "$@" | while read x y
	  do  if ((x>1024*1224))  #avoid MB display for files just over 1MB
	      then 	x=$(bc <<<"scale=3; $x/1024/1024") s=2 u=MB;
	      elif ((x>1024*5))
	      then 	x=$(bc <<<"scale=2; $x/1024") s=1 u=KB;
	      else 	s=0 u=B;
	      fi
	      printf "%'.*f %s  %s\\n" "$s" "$x" "$u" "$y";
	  done;
}

#create user log
function usr_logf
{
	printf '%s  Tokens: %s\n\n%s\n' \
	"${HIST_TIME:-$(date -R 2>/dev/null||date)}" "${MAX_PREV:-?}" "$*"
}

#wrap text at spaces rather than mid-word
function foldf
{
	if ((!OPTFOLD)) || ((COLUMNS<18)) || [[ ! -t 1 ]]
	then 	cat  #cat -u  #stdbuf -o0 cat
	else 	typeset REPLY r x n text result

		while IFS= read -r -d ' ' && REPLY=$REPLY' ' || ((${#REPLY}))
		do
			r=$REPLY;
			[[ $r = *$'\t'* ]] && r=${r//$'\t'/        };  #fix for tabs

			((OPTK)) || {  #delete ansi codes
			  text="$r" result=""
			  while [[ "$text" = *$'\e'*[mG]* ]]
			  do
			    result=${result}${text%%$'\e'*}
			    text=${text#*$'\e'*[mGa-zA-Z]}
			  done
			  r="${result}${text}"
			}

			[[ $r = *$'\n'* ]] && x=${r##*$'\n'} r=${r%%$'\n'*};

			if (( ${#r}>COLUMNS ))  #REPLY alone is bigger than COLUMNS
			then
				((n = ( (n+${#r})%COLUMNS + COLUMNS)%COLUMNS )); r= ;
				#modulus as (a%b + b)%b to avoid negative remainder.
				printf '%s' "$REPLY";
			elif (( n+${#r}>COLUMNS ))
			then
				n= ;
				printf '\n%s' "$REPLY";
			else
				(( n+${#r}==COLUMNS )) && r= n= ;
				printf '%s' "$REPLY";
			fi
			((n += ${#r}));
			((${#x})) && n=${#x} x= ;
		done
	fi; return 0;
}

#check if a value is within a fp range
#usage: check_optrangef [val] [min] [max]
function check_optrangef
{
	typeset val min max prop ret
	val="${1:-0}" min="${2:-0}" max="${3:-0}" prop="${4:-property}"

	ret=$(bc <<<"($val < $min) || ($val > $max)") || function check_optrangef { : ;}  #no-`bc' systems
	if [[ $val = *[!0-9.,+-]* ]] || ((ret))
	then 	printf "${RED}Warning: Bad %s${NC}${BRED} -- %s  ${NC}${YELLOW}(%s - %s)${NC}\\n" "$prop" "$val" "$min" "$max" >&2
		return 1
	fi ;return ${ret:-0}
}

#save config and set config for reasoning models
function save_reasoning_autosetf
{
	[[ (-n $OPTA && $OPTA != "$OPTA_AUTO") || -n $OPTAA ]] &&
	_warmsgf 'Warning:' 'Resetting frequency and presence penalties';

	OPTT_REASON=${OPTT:-$OPTT_REASON} OPTT=;
	OPTA_REASON=${OPTA:-$OPTA_REASON} OPTA=;
	OPTAA_REASON=${OPTAA:-$OPTAA_REASON} OPTAA=;
	((MULTIMODAL)) || MULTIMODAL=1;
	#either: MOD_REASON=1 MOD_THINK=1;
}
function undo_reasoning_autosetf
{
	#undo (most) reasoning model auto settings
	((MOD_REASON+MOD_THINK)) && {
		REASON_EFFORT=;
		MOD_REASON= MOD_THINK=;
		OPTT=${OPTT_REASON:-$OPTT};
		OPTA=${OPTA_REASON:-$OPTA};
		OPTAA=${OPTAA_REASON:-$OPTAA};
		OPTMAX=${OPTMAX_REASON:-$OPTMAX};
		unset OPTT_REASON OPTA_REASON OPTAA_REASON OPTMAX_REASON;
	}
}

#check and set settings
# this function is meant to check but not throw any hard errors,
# nor enforce setting reason effort or thinking budget;
# most checks are expected to run once at script start up;
# changing models or setting effort configuration on after start-up
# may skip some checks and warnings.
function set_optsf
{
	typeset s n p stop
	typeset -a pids
	typeset -l model;
	model=${MOD##*/} model=${model##@(ft:|[~])};
	model=${model%%:@(free|batch|thinking|reasoning)};

	#misc model and reasoning auto settings
	case "$model" in
		#exceptions (non-reasoning)
		llama-3.2*-vision-preview|llava-v1.5-7b-4096-preview)  #groq vision

			undo_reasoning_autosetf;
			INSTRUCTION_CHAT= INSTRUCTION=;
			REASON_EFFORT= MOD_REASON= MOD_THINK=;
		;;
		gpt*-search*preview*|o[1-4]*-preview*)

			undo_reasoning_autosetf;
			OPTA= OPTAA= OPTT=;
			REASON_EFFORT= MOD_REASON= MOD_THINK=;
		;;
		*non-reasoning*|*non-thinking*|claude-3[.-][0-6]*|\
		gpt-[5-9]*-chat*|chatgpt-[1-9]*|gpt-4*-nano*)  #V#

			undo_reasoning_autosetf;
			REASON_EFFORT= MOD_REASON= MOD_THINK=;

			case "$model" in
				grok-[4-9]*)
					STOPS=();
					OPTSTOP= OPTA= OPTAA=;
					;;
			esac;
		;;
		#try to catch reasoning models
		claude-opus-[4-9]*|claude-haiku-[4-9]*|claude-sonnet-[4-9]*|\
		claude-[3-9][.-][7-9]*|claude-[4-9]*|claude*-[4-9]*|claude*-[Mm]ythos*|claude*-[Ff]able*)

			((MOD_THINK)) || {
			if is_claude_new_thinkingf "$model"
			then
				case "$model" in
					*[:-]max|*[:-]high|*[:-]medium|*[:-]low)
						REASON_EFFORT=${MOD##*[:-]} MOD=${MOD%[:-]*};;
				esac;

				save_reasoning_autosetf;
				MOD_REASON= MOD_THINK=1;
			else
				((ANTHROPICAI)) &&
				case "$REASON_EFFORT" in
					'') 	:;;
					*[!0-9-]*) 	_warmsgf 'Warning:' "Thinking budget_tokens must be an integer -- $REASON_EFFORT";
							REASON_EFFORT=16000;;
					#*[1-9]*)   REASON_EFFORT=${REASON_EFFORT:-16000};;
				esac;
				#Anthropic's effort parameter works alongside the thinking token budget
				#when extended thinking is enabled. It defaults to high.

				((${REASON_EFFORT:+1}0)) &&
				optmax_resetf 25000;

				save_reasoning_autosetf;
				MOD_REASON= MOD_THINK=1;
				#api enforces at least 1024 thinking tokens, or nought
				[[ $REASON_EFFORT = *[a-zA-Z]* ]] || {
				((REASON_EFFORT)) && ((REASON_EFFORT<2048)) && REASON_EFFORT=2048 ;}
			fi
			}
		;;
		gemini-[2-9]*-thinking*|\
		gemini-[2-9].5*|gemini-[3-9]*)

			case "$model" in
				*gemini-[3-9]*)

				case "$model" in
					*[:-]xhigh|*[:-]high|*[:-]medium|*[:-]low|*[:-]minimal|*[:-]none)
						REASON_EFFORT=${MOD##*[:-]} MOD=${MOD%[:-]*};;
				esac;;
			esac;

			((MOD_THINK)) || {
				case "$REASON_EFFORT" in
					xhigh|high|medium|low|minimal|none|'') 	:;;
					*[!0-9-]*) 	_warmsgf 'Warning:' "reasoning_level must be xhigh, high, medium, low, minimal, or none -- $REASON_EFFORT";;
				esac;
				#Gemini thinking levels:
				#gemini-3-pro: low, high
				#gemini-3-flash: minimal, low, medium, high
				#gemini-2 series uses budget tokens.
				#
				#dynamic thinking: -1  (defaults)
				#thinking budget range:  0 / 128 / 512  to  24576 / 32768
				#https://ai.google.dev/gemini-api/docs/thinking#rest_1
				#
				#32k input, 8k output limits; Text and image in, Text out only
				#For .thought parameter, set "v1alpha version"
				#stream the thinking, use generate_content_stream method
				#https://ai.google.dev/gemini-api/docs/thinking-mode

				#((${REASON_EFFORT:+1}0)) &&
				optmax_resetf 8000;

				OPTA= OPTAA= \
				save_reasoning_autosetf;
				MOD_REASON= MOD_THINK=1;
			}
		;;
		chatgpt*-[4-9].[0-9]o*|chatgpt*-[4-9]o*|codex*|codex-mini*|\
		cohere-command-[ar]*|*deep-research*|deepseek-r*|deepseek-reasoner*|\
		gpt-[5-9]*|gpt-oss*|*gpt*-search*|o[1-9]*|o[1-9]-mini*|\
		o1-mini-2024-09-12|o1-preview*|phi-[4-9]*-reasoning*|qwen[3-9]*|\
		grok-3-mini*|grok-3*|grok-[4-9]*|grok-[4-9]*-fast-reasoning|grok-[4-9]*-mini-reasoning|\
		qwen[3-9]*-thinking*)

			case "$model" in  #some model names end with "-max"
				  *[:]max|*[:-]xhigh|*[:-]high|*[:-]medium|*[:-]low|*[:-]minimal|*[:-]none)
					REASON_EFFORT=${MOD##*[:-]} MOD=${MOD%[:-]*};;
			esac;
			#IPC# Beware of model names such as mistral-medium (non-reasoning)

			((MOD_REASON)) || {
				case "$REASON_EFFORT" in
					max|xhigh|high|medium|low|minimal|none|'') 	:;;
					*[!0-9-]*) 	_warmsgf 'Warning:' "Reasoning effort must be xhigh, high, medium, low, minimal, or none -- $REASON_EFFORT";;
				esac;

				((${REASON_EFFORT:+1}0)) &&
				optmax_resetf 25000;

				save_reasoning_autosetf;
				MOD_THINK= MOD_REASON=1;
				#https://platform.openai.com/docs/guides/reasoning#beta-limitations
			}

			case "$model" in
				o1-mini*|o1-preview*|o[3-9]*|gpt*-oss*)

					((${#INSTRUCTION_CHAT}+${#INSTRUCTION})) && _warmsgf 'Warning:' 'System / Developer instructions reset';
					INSTRUCTION_OLD=$INSTRUCTION INSTRUCTION_CHAT= INSTRUCTION=;
				;;
				grok-[4-9]*|grok-[34]*mini*|grok-4-0709|grok-3-mini*|\
				grok-[4-9]*-fast-reasoning|grok-[4-9]*-mini-reasoning|grok*-reasoning*)

				STOPS=();
				OPTSTOP= OPTA= OPTAA=;

				#Reasoning is supported by models later than grok-3-mini and
				#grok-3-mini-fast. The Grok 3 models grok-3 and grok-3-fast
				#do not support reasoning.
				#presencePenalty, frequencyPenalty and stop parameters are
				#not supported by reasoning models.
				;;
			esac;
		;;
		*)  #any remaining non-reasoning and unknown models

			if undo_reasoning_autosetf
			then
				REASON_EFFORT= MOD_REASON= MOD_THINK=;
			elif ((${REASON_EFFORT:+1}0)) && ((!(MOD_REASON+MOD_THINK) ))
			then
				optmax_resetf 8000;
				save_reasoning_autosetf;
				MOD_THINK= MOD_REASON=1;
			fi
		;;
	esac

	# Current Grok text models reject stop.
	if ((XAI)) || [[ $model = *grok* ]]
	then 	OPTSTOP=; STOPS=(); STOPS_OLD=();
	fi

	# Which parameters are supported in reasoning models?  #table 3
	#            | temp | freq_p | pres_p | stops | instruct | note
	# OpenAI     |  n   | (n)    | (n)    |  y    |   (y)    | stops: working on all;
	# xAI Grok   |  y   |  n     |  n     |  n    |    y     |
	# Anthropic  |  n   |  n     |  n     |  y    |    y     |
	# GoogleAI   |  y   |  y     |  y     |  y    |    y     |
	# DeepSeek   |  y   |  y     |  y     |  y    |    y     | openai-compatible api
	# MistralAI  |      |  n     |  n     |       |          |
	#
	# note: parameters are model and, more broadly, provider-dependent.
	# note: responses api may differ from chat completions api.
	#
	#gpt-5.2 support when reasoning_effort is none, gpt-5-chat allows more parameters.
	#gpt-5-nano does not work with temperature or presence_penalty or frequency_penalty from what I can tell.
	#
	#Anthropic
	#Thinking isn't compatible with temperature or top_k modifications as well as forced tool use.
	#When thinking is enabled, you can set top_p to values between 1 and 0.95.
	#
	#Gemini 3's reasoning capabilities are optimized for the default setting.
	#Changing the temperature (setting it below 1.0) may lead to unexpected behavior.
	#When using 2.5 Flash, you can disable thinking by setting the thinking budget to zero.
	#
	#https://docs.x.ai/docs/guides/reasoning
	#https://platform.openai.com/docs/guides/latest-model#gpt-5-2-parameter-compatibility
	#https://platform.openai.com/docs/guides/predicted-outputs#limitations
	#https://community.openai.com/t/developer-role-not-accepted-for-o1-o1-mini-o3-mini/1110750/7
	#https://community.openai.com/t/temperature-in-gpt-5-models/1337133/31
	#https://platform.claude.com/docs/en/build-with-claude/extended-thinking#feature-compatibility
	#https://api-docs.deepseek.com/api/create-chat-completion
	#https://ai.google.dev/api/generate-content#generationconfig
	#https://ai.google.dev/gemini-api/docs/gemini-3


	((${REASON_EFFORT:+1}0)) &&
	if { ((ANTHROPICAI)) && ! is_claude_new_thinkingf "$model" ;} ||
		{ ((GOOGLEAI)) && [[ $model = *gemini-[12]* ]] ;}
	then
		if [[ $REASON_EFFORT != *[0-9]* ]]
		then 	_warmsgf "Warning:" "${ANTHROPICAI:+AnthropicAI}${GOOGLEAI:+GoogleAI}: ${ANTHROPICAI:+reasoning}${GOOGLEAI:+thinking} budget -- $REASON_EFFORT";
			_warmsgf 'Note:' "${ANTHROPICAI:+reasoning}${GOOGLEAI:+thinking} budget must be an integer!";
		fi;
	else
		((xANTHROPICAIx+GOOGLEAI+OPENROUTER)) ||
		if [[ $REASON_EFFORT != *[a-z]* ]]
		then 	_warmsgf "Warning:" "reasoning effort -- $REASON_EFFORT";
			_warmsgf 'Note:' "reasoning effort must be [ none | minimal | low | medium | high | xhigh ${ANTHROPICAI:+| max }]!";
		fi;
	fi;

	((${VERBOSITY:+1}0)) &&
	if [[ $VERBOSITY != *[a-z]* ]]
	then 	_warmsgf "Err:" "verbosity -- $VERBOSITY";
		_warmsgf 'Note:' "verbosity must be [ low | medium | high ]!";
		VERBOSITY=;
	fi;

	#resolve colliding settings
	((!OPTMAX_NILL && OPTMAX<1)) && OPTMAX=${OPTMAX_DEF:-4096}  #M#
	((WHISPER_GROQ>0 && WHISPER_MISTRAL>0)) && WHISPER_GROQ=1 WHISPER_MISTRAL=;

	#fix input floats
	((${#OPTA})) && fix_dotf OPTA; ((${#OPTAA})) && fix_dotf OPTAA;
	((${#OPTP})) && fix_dotf OPTP; ((${#OPTT})) && fix_dotf OPTT;
	((${#OPTKK})) && fix_dotf OPTKK; ((${#OPT_MINP})) && fix_dotf OPT_MINP;
	((${#OPT_REPEAT})) && fix_dotf OPT_REPEAT;

	#check valid ranges
	((OPTW+OPTZ && !CHAT_ENV)) || {
	  check_optrangef "$OPTA"   -2.0 2.0 'Presence-penalty'
	  check_optrangef "$OPTAA"  -2.0 2.0 'Frequency-penalty'

	  check_optrangef "$OPTP"  0.0 1.0 'Top_p'
	  ((OPTMAX_NILL)) ||
	  check_optrangef "$OPTMAX"  1 "$MODMAX" 'Response Max Tokens'
	}
	check_optrangef "$OPTT"  0.0 $( ((MISTRALAI+ANTHROPICAI)) && echo 1.0 || echo 2.0) 'Temperature'  #whisper 0.0 - 1.0
	#change temp or top_p but not both

	[[ "$OPTSEED" = *[!0-9.-]* ]] &&
	  printf "${RED}Warning: Unexpected %s${NC}${BRED} -- %s  ${NC}${YELLOW}(integer)${NC}\\n" "seed" "$OPTSEED" >&2;

	#seed  integer or null: openai, groq, ollama.
	[[ "$OPTSEED" = *[!$IFS]* ]] || unset OPTSEED;
	((${#OPTSEED} && !ANTHROPICAI)) && OPTSEED_OPT="\"${MISTRALAI:+random_}seed\": $OPTSEED," || unset OPTSEED_OPT;

	if ((OPTN<2)) || ((MISTRALAI+GROQAI+ANTHROPICAI+XAI)) || [[ $model = *grok* ]]
	then 	unset OPTN_OPT;
	else 	OPTN_OPT="\"n\": ${OPTN:-1},";
	fi
	[[ "$OPTT" = *[!$IFS]* ]] && OPTT_OPT="\"temperature\": ${OPTT:-0}," || unset OPTT_OPT;
	[[ "$OPTA" = *[!$IFS]* ]] && OPTA_OPT="\"presence_penalty\": $OPTA," || unset OPTA_OPT;
	[[ "$OPTAA" = *[!$IFS]* ]] && OPTAA_OPT="\"frequency_penalty\": $OPTAA," || unset OPTAA_OPT;
	[[ "$OPTP" = *[!$IFS]* ]] && OPTP_OPT="\"top_p\": $OPTP," || unset OPTP_OPT;
	[[ "$OPTKK" = *[!$IFS]* ]] && OPTKK_OPT="\"top_k\": $OPTKK," || unset OPTKK_OPT;
	[[ "$OPT_MINP" = *[!$IFS]* ]] && OPT_MINP_OPT="\"min_p\": $OPT_MINP," || unset OPT_MINP_OPT;
	[[ "$OPT_REPEAT" = *[!$IFS]* ]] && OPT_REPEAT_OPT="\"repetition_penalty\": $OPT_REPEAT," || unset OPT_REPEAT_OPT;
	((LOCALAI+OLLAMA)) && OPT_REPEAT_OPT="${OPT_REPEAT_OPT/repetition/repeat}";
	if ((OPTSUFFIX+${#SUFFIX})); then 	OPTSUFFIX_OPT="\"suffix\": \"$(escapef "$SUFFIX")\","; else 	unset OPTSUFFIX_OPT; fi;

	if ((STREAM))
	then 	STREAM_OPT="\"stream\": true,";
	else 	STREAM_OPT="\"stream\": false,"; unset STREAM;
	fi
	#((BREAK_SET && OPTRESUME)) && BREAK_SET=1 OPTRESUME=;  #inconsistent config

	# xAI accepts guidelines only on Chat Completions and Responses.
	# xAI currently supports only "decline"; omitted categories keep defaults.
	if ((XAI_GUIDELINES_DISABLE<1)) && ((EPN==6||EPN==12)) &&
		{ ((XAI)) || [[ $model = *grok* ]]; } && [[ $model != *multi-agent* ]]
	then
		XAI_GUIDELINES_OPT='"guidelines": [
  { "type": "policy", "category": "violence", "behavior": "decline" },
  { "type": "policy", "category": "nsfw", "behavior": "decline" },
  { "type": "policy", "category": "profanity", "behavior": "decline" }
],';
	else 	unset XAI_GUIDELINES_OPT;
	fi

	((OPT_KEEPALIVE)) && OPT_KEEPALIVE_OPT="\"keep_alive\": $OPT_KEEPALIVE," || unset OPT_KEEPALIVE_OPT
	((OPTV<1)) && unset OPTV  #IPC#

	if ((ANTHROPICAI)) || is_anthropic_openrouterf
	then 	unset OPTT_OPT OPTP_OPT OPTKK_OPT;  #api 2026-10-21: sampling params return 400
		[[ ${ANTHROPICAI_CACHE_CONTROL_TTL-pass} != *[!$IFS]* ]] && unset ANTHROPICAI_CACHE_CONTROL_TTL;
	fi

	if ((${#STOPS[@]})) && [[ "${STOPS[*]}" != "${STOPS_OLD[*]:-%#}" ]]
	then  #compile stop sequences  #def: <|endoftext|>
		OPTSTOP=;
		for s in "${STOPS[@]}"
		do 	[[ -n $s ]] || continue
			((++n)) ;((n>4)) && break
			OPTSTOP="${OPTSTOP}${OPTSTOP:+,}\"$(escapef "$s")\""
		done
		((ANTHROPICAI)) && stop="stop_sequences" || stop="stop";
		if ((n==1)) && ((!(ANTHROPICAI+OPENROUTER+XAI+GOOGLEAI) ))
		then 	OPTSTOP="\"${stop}\":${OPTSTOP},"
		elif ((n))
		then 	OPTSTOP="\"${stop}\":[${OPTSTOP}],"
		fi; STOPS_OLD=("${STOPS[@]}");
	fi #https://help.openai.com/en/articles/5072263-how-do-i-use-stop-sequences
	((EPN==6||EPN==12)) || {
	  [[ "$RESTART" = "$RESTART_OLD" ]] || restart_compf;
	  [[ "$START" = "$START_OLD" ]] || start_compf;
	}

	#update pid array
	for p in ${PIDS[@]}
	do 	kill -0 -- $p 2>/dev/null && pids+=($p);
	done; PIDS=(${pids[@]});
}

function restart_compf { ((${#1}+${#RESTART})) && RESTART=$(escapef "$(unescapef "${1:-$RESTART}")") RESTART_OLD="$RESTART" ;}
function start_compf { ((${#1}+${#START})) && START=$(escapef "$(unescapef "${1:-$START}")") START_OLD="$START" ;}

#check and reset max response token value
# optmax_resetf  [default_budget]
function optmax_resetf
{
	((OPTMAX>0)) &&                    #is not zero or negative signal
	{ 	((OPTMAX==OPTMAX_DEF)) ||   #is at default value
	 [[ -z ${OPTMM}${xOPTNN} ]] ;} &&   #user has not set options -MN at incantation
	((${1:-25000}>OPTMAX)) &&          #default value is bigger than current
	(( (OPTMM<1024*4 && OPTMAX<1024*5) || REASON_EFFORT>OPTMAX )) &&  #err: may contain [a-z/-] chars!
	{
		OPTMAX_REASON=${OPTMAX:-$OPTMAX_REASON} OPTMAX=${1:-25000};

		((OPTV>1)) || ((OPTMAX_REASON==OPTMAX)) ||
		((OPTMAX_NILL && !ANTHROPICAI)) ||
		cmdmsgf 'Response' "$( ((OPTMAX_NILL && !ANTHROPICAI)) && echo "inf" || echo "$OPTMAX") tkns";  #W#
	}
}

#load text, pdf, doc file or url text
function exp_txturl
{
	typeset REPLY_CMD_DUMP REPLY_CMD REPLY RET WSKIP XSKIP PSKIP SKIP del var
	typeset NO_SH_ECHO=1

	if ((${#1})) && var=$(is_txturl "$1")  #C#
	then
		del=$var;
		[[ ${1:${#1}-${#var}} = "$var" ]] ||
		  [[ $var != /* ]] || del=${var/"$HOME"/\~\/};

		SKIP_SH_HIST=1 OPTV=4 cmdf /cat "$var";

		((RET==201)) ||
		if ((${#REPLY})) && ((!RET || (RET>180 && RET<220) ))
		then
		  ((RET==200)) || [[ "${1:0:128}" = "${REPLY:0:128}" ]] ||
		    printf '%s' "${1:0:${#1}-${#del}}${NL}${NL}${REPLY}";
		  case "$RET" in
		    202) echo '[bye]' >&2; echo 'err' >&2; return 202;;
		    201|200|199|198|[1-9]*) return 201;;  #abort
		  esac
		fi;
	else 	false;
	fi;
}

function record_confirmf
{
	typeset var
	if ((OPTV<1)) && { 	((!WSKIP)) || [[ ! -t 1 ]] ;}
	then 	while :
		do 	printf "\\n${NC}${BWHITE}${ON_PURPLE}%s${NC}" \
			' * [e]dit,  [w]hisper_off, [?] * ' \
			' * Press ENTER to START record * ' >&2;
			var=$(read_charf)
			case "$var" in
				[Q]) 	return 202;;
				[AaOoqWw]) 	return 196;;
				[Ee]|$'\e') 	return 199;;
				[/!-]) 	((${#REPLY})) || REPLY="$var";
 						return 193;;
				[Hh?\;:]) printf "\n${BWHITE}--- %s ---${NC}\n" "STT Record" >&2;
					printf "  ${BWHITE}%-15s${NC} %s\n" \
						"<Enter>"       "Start / stop mic recording" \
						"[e]dit"        "Switch to text prompter" \
						"[r]edo"        "Discard and re-record (while active)" \
						"[w]hisper_off" "Disable STT voice mode" \
						"[/]cmd"        "Run chat command (exits STT)" \
						"[Q]"           "Quit script" >&2;
					echo >&2; continue;;
				*) 	break;;
			esac;
		done
		_clr_lineupf 33; _clr_lineupf 33;  #!#
	fi
	printf "\\n${NC}${BWHITE}${ON_PURPLE}%s\\a${NC}\\n" ' * [e]dit, [r]edo, [w]hspr_off * ' >&2
	printf "\\r${NC}${BWHITE}${ON_PURPLE}%s\\a${NC}\\n" ' * Press ENTER to  STOP record * ' >&2
	var=$(datef) var=${var##*T} var=${var%%[-+]*}
	_cmdmsgf 'Record Start' "$var"

}

#record mic
#usage: recordf [filename]
function recordf
{
	typeset termux pid ret
	case "$REC_CMD" in
		termux*) termux=1;;
		false) 	return 196;;
	esac

	[[ -n $TERMUX_VERSION ]] &&
	if is_amodelf "$MOD"
	then 	OPTV=2 set_termuxpulsef;
		[[ "$REC_CMD" = *termux* ]] && _warmsgf 'Warning:' 'Audio-models require SoX or FFmpeg';
	else 	set_termuxpulsef;
	fi
	[[ ! -e $1 ]] || rm -f -- "$1";

	execf $REC_CMD "$1" >&2 & pid=$! PIDS+=($!);
	trap "trap 'exit 130' INT; ret=199;" INT;

	#see record_confirmf()
	case "$(read_charrecf "$@")" in
		[Q]) 	ret=202  #exit
			;;
		[AaOoqWw])   ret=196  #whisper off
			;;
		[Ee]|$'\e') ret=199  #text edit (single-shot)
			;;
		[RrSs]) rec_killf $pid $termux;  #redo, quit
			trap 'exit 130' INT;
			wait $pid;
			OPTV=4 WSKIP= record_confirmf;
			recordf "$@"; return;
			;;
	esac

	rec_killf $pid $termux;
       	trap 'exit 130' INT;
	wait $pid
	[[ -n $TERMUX_VERSION ]] && sleep 0.6;  #termux on slow-cpu bug workaround

	#if command -v ffmpeg >/dev/null 2>&1
	#then 	trim_silencef "$FILEINW";
	#fi
	return ${ret:-0};
}
#avfoundation for macos: <https://apple.stackexchange.com/questions/326388/>
function rec_killf
{
	typeset pid termux
	pid=$1 termux=$2
	((termux)) && termux-microphone-record -q >&2 || kill -INT -- $pid 2>/dev/null >&2;
}

#whisper silence detection (hands-free, options -Wwvv)
function read_charrecf
{
	typeset atrim min_len tmout rms threshold init var
	tmout=0.3    #read timeout
	atrim=0.26   #audio trim
	min_len=1.66 #seconds (float)
	rms=0.0157   #rms amplitude (0.001 to 0.1)
	threshold="-26dB"  #noise tolerance (-32dbFS to -26dBFS)

	if ((OPTV>1)) &&
	    { case "$REC_CMD" in termux-microphone-record*)  false;; *)  :;; esac ;} &&
	    command -v ffmpeg >/dev/null 2>&1
	then
	  _cmdmsgf "Silence Detection" "tolerance: ${threshold}  min_length: ${min_len}s";
	  _clr_ttystf; sleep ${min_len};
	  while var=$(
	      ffmpeg -fflags +nobuffer+discardcorrupt \
	        -i "$1" -af silencedetect=n=${threshold}:d=${min_len} -f null - 2>&1 </dev/null |
	        sed -n 's/^.*silence_start:[[:space:]]*//p' | sed -n '$ p'
	    )  #!# ignore start silence until speech
	    (( $(bc <<<"${var:-0} < (${min_len} * 1.6)") ))
	  do
	    NO_CLR=1 read_charf -t ${tmout} && break 1;
	  done;
	elif ((OPTV>1)) &&
	    { case "$REC_CMD" in termux-microphone-record*)  false;; *)  :;; esac ;} &&
	    command -v sox >/dev/null 2>&1
	then
	  _cmdmsgf "Silence Detection" "rms_amplitude: ${rms}  min_length: ${min_len}s";
	  _clr_ttystf; sleep ${min_len};
	  while var=$(
	      sox "$1" -n trim -${min_len} stat 2>&1 </dev/null |
	        sed -n 's/RMS .*amplitude:[[:space:]]*//p'
	    )
	    if ((!init))  #!# enable detection after first rms peak
	    then  (( $(bc <<<"${var:-0} > (${rms} * 2.0)") )) && init=1 || var=100;
	    fi
	    (( $(bc <<<"${var:-100} > ${rms}") ))
	  do
	    NO_CLR=1 read_charf -t ${tmout} && break 1;
	  done;
	else  #defaults
	    read_charf;
	fi
}
#https://www.izotope.com/en/learn/what-is-crest-factor.html

#remove silence from both ends of audio file
function trim_silencef
{
	typeset out atrim start_periods start_silence threshold
	out=${1%.*}.2.${1##*.}
	atrim=0.26
	start_periods=1
	start_silence=0.2
	threshold="-38dB"

	ffmpeg -fflags +discardcorrupt -y -i "${1}" -af \
atrim=start=${atrim},areverse,atrim=start=${atrim},asetpts=PTS-STARTPTS,\
silenceremove=start_periods=${start_periods}:start_threshold=${threshold}:start_silence=${start_silence}:detection=peak,\
areverse,asetpts=PTS-STARTPTS,\
silenceremove=start_periods=${start_periods}:start_threshold=${threshold}:start_silence=${start_silence}:detection=peak \
	"${out}" >/dev/null 2>&1 &&
	mv -f -- "${out}" "${1}";
}
#https://ffmpeg.org/ffmpeg-filters.html#toc-Examples-23
#https://lists.ffmpeg.org/pipermail/ffmpeg-user/2021-August/053415.html
#https://github.com/openai/openai-cookbook/blob/main/examples/Whisper_processing_guide.ipynb
#tip: set threshold to "mean_vol", or "max_vol minus -3dB to -6dB"  #ffmpeg mailing
#voice-gate: lowpass=200,highpass=100  #man ffmpeg-filters
#lowpass=5000,highpass=200  #fast filtering not perfect
#-af lowpass=3000,highpass=200,afftdn=nf=-25
#-af arnndn=m=cb.rnnn  #voice filters

#extract mean and max volume from audio stream
#ffmpeg -i "${1}" -af "atrim=start=0.2,areverse,atrim=start=0.2,volumedetect" -f null - 2>&1 | sed -n -e 's/[[:space:]]*dB//' -e 's/.*mean_volume:[[:space:]]*//p' -e 's/.*max_volume:[[:space:]]*//p'

#amplitude ratio <-> decibel FS converter
#bc -l <<<"scale=4; 20 * l( ${rms} ) / l(10)"
#bc -l <<<"scale=6; e((${dbfs} / 20) * l(10))"

#set whisper language
function _set_langf
{
	[[ $1 = [,./][a-z][a-z] ]] && set -- "${1:1}";

	if [[ $1 = [a-z][a-z] ]]
	then 	if ((!OPTWW))
		then 	LANGW="-F language=$1"
			((OPTV)) || sysmsgf 'Language:' "$1"
		fi ;return 0
	fi ;return 1
}

#whisper
function whisperf
{
	typeset file rec var max pid granule scale;
	typeset -a args; args=(); WHISPER_OUT=;
	typeset EPN=7;

	if ((!(CHAT_ENV+MTURN) ))
	then 	sysmsgf 'Transcription Model:' "$MOD_AUDIO";
		sysmsgf 'Temperature:' "${OPTTW:-${OPTT:-unset}}";
	fi;
	check_optrangef "${OPTTW:-$OPTT}" 0 1.0 Temperature

	#RESPONSES_API= set_model_epnf "$MOD_AUDIO"
	((OPTWW)) && EPN=8;  #fixes --mistral -w (voxtral-mini* epn selection bug)

	((${#})) || [[ -z ${WARGS[*]} ]] || set -- "${WARGS[@]}" "$@";
	for var
	do    [[ ${var:0:320} != *[!$IFS]* ]] && shift || break;
	done; var= ; args=("$@");

	#set language ISO-639-1 (two letters)
	if _set_langf "$1"
	then 	shift
	elif _set_langf "$2"
	then 	set -- "${@:1:1}" "${@:3}"
	fi

	((OPTW>1||OPTWW>1)) &&
	case "$MOD_AUDIO" in *[Ww]hisper*|*[Vv]oxtral*) 	:;; *)
		_warmsgf 'Warning:' "Timestamps may only be supported by Whisper";
		read_charf -t 2 >/dev/null 2>&1;;
	esac;

	#restore cached input for resubmission when needed
	((RESUBW)) && [[ ! -s "$FILEINW" ]] &&
		cache_copyf "$FILEINW_DEF" "$FILEINW";

	((CHAT_ENV)) ||
	if ((!$#)) || [[ ! -e $1 && ! -e ${@:${#}} ]]
	then 	printf "${PURPLE}%s ${NC}" 'Record mic input? [Y/n]' >&2
		[[ -t 1 ]] && var=$(read_charf) || echo >&2
		case "$var" in
			[Q]) 	return 202;;  #exit
			[AaNnq]|$'\e') 	:;;
			*) 	((CHAT_ENV)) || sysmsgf 'Rec Cmd:' "\"${REC_CMD%% *}\"";
				OPTV=4 record_confirmf || return $?;
				WSKIP=1 recordf "$FILEINW" || return $?;
				cache_copyf "$FILEINW" "$FILEINW_DEF"; #
				set -- "$FILEINW" "$@"; rec=1;;
		esac
	fi

	if is_audiof "$1"
	then 	file="$1"; shift;
	elif ((${#} >1)) && is_audiof "${@:${#}}"
	then 	file="${@:${#}}"; set -- "${@:1:$((${#}-1))}";
	elif [[ ! -e "$1" ]]
	then 	printf "${BRED}Err: %s --${NC} %s\\n" 'File does not exist' "${1:-nill}" >&2
		return 1
	else 	printf "${BRED}Err: %s --${NC} %s\\n" 'Unknown audio format' "${1:-nill}" >&2
		return 1
	fi ;[[ -f $1 ]] && shift  #get rid of eventual second filename

	((MISTRALAI)) ||
	if var=$(wc -c <"$file"); ((var > 25000000));
	then 	du -h "$file" >&2;
		_warmsgf 'Warning:' "Transcription input exceeds API limit of 25 MB";
	fi
	#MistralAI: The maximum length will depend on the endpoint used, currently the limits are as follows:
	# ~20 minutes for Chat with Audio for both models
	# ~15 minutes for Transcription, longer transcriptions will be available soon.
	#Chat with Audio: requires audio file web url!
	#Transcription: may set `--form file_url="https://docs.mistral.ai/audio/obama.mp3"`

	case "$MOD_AUDIO" in
		*)
	#set a prompt (224 tokens, GPT2 encoding)
	max=${WCONTEXT_MAX:-490}  #2-3 chars/tkn code and foreign languages, 4 chars/tkn english
	var=$*; set --;
	if [[ ${var:0:320} = *[!$IFS]* ]]
	then
		((${#var}>max)) && var=${var: ${#var}-max};
		set -- --form-string "prompt=$var";
		((CHAT_ENV+MTURN)) || sysmsgf 'Text Prompt:' "${var:0: COLUMNS-17}$([[ -n ${var: COLUMNS-17} ]] && echo ...)";
	fi
	;;
	esac;
	#https://unix.stackexchange.com/questions/463424/curl-skips-unknown-form-field-when-passing-semicolon-delimited-string-as-for

	((OPTW>2||OPTWW>2)) && granule=word || granule=segment;

	if [[ $granule = segment ]] || ((GROQAI))
	then 	scale=2;
		if ((MISTRALAI)) && ((OPTW>1||OPTWW>1))
		then 	set -- -F "timestamp_granularities=${granule}" "$@";
		fi
	else  #word level
		scale=${OPTW:-3};
		if ((MISTRALAI))  #not yet available in mistral-api!
		then 	set -- -F "timestamp_granularities=${granule}" "$@";
		else 	set -- -F "timestamp_granularities[]=${granule}" "$@";
		fi
	fi

	#response_format (timestamps)
	if ((OPTW>1 || OPTWW>1)) && ((!CHAT_ENV))
	then
		trap '-' INT;
		OPTW_FMT=verbose_json   #json, text, srt, verbose_json, or vtt.
		set -- -F "response_format=${OPTW_FMT}" "$@";

		prompt_audiof "$file" $LANGW "$@" && {
		jq -r "def scale: ${scale}; ${JQCOLNULL} ${JQCOL} ${JQDATE}
			\"Task: \(.task)\" +
			\"    \" + \"Gran: ${granule}\" +
			\"    \" + \"Lang: \(.language)\" +
			\"    \" + \"Dur: \( (.duration // (.${granule}s| map(.end-.start) | add) // 0) |seconds_to_time_string)\" +
			\"\\n\", (.text//empty) +
			\"\\n\", (.${granule}s[]| \"[\" + yellow + \"\(.start|seconds_to_time_string)\" + reset + \"]\" +
			\" \" + bpurple + (.text//.${granule}) + reset)" "$FILE" | foldf \
		|| jq -r "if .${granule}s then (.${granule}s[] | (.start|tostring) + (.text//.${granule}//empty)) else (.text//.${granule}//empty) end" "$FILE" || ! _warmsgf 'Err' ;}
	else
		trap '-' INT;
		set -- "$@" -F response_format="json";

		prompt_audiof "$file" $LANGW "$@" && {
		jq -r "def scale: 1; ${JQCOLNULL} ${JQCOL} ${JQDATE}
		bpurple + (.text//.${granule}//empty) + reset" "$FILE" | foldf \
		|| jq -r ".text//.${granule}//empty" "$FILE" || ! _warmsgf 'Err' ;}

	fi & pid=$! PIDS+=($!);
	trap "trap 'exit 130' INT; kill -- $pid 2>/dev/null; BAD_RES=1" INT;

	wait $pid; trap 'exit 130' INT; wait $pid &&  #check exit code
	if WHISPER_OUT=$(jq -r "def scale: ${scale}; ${JQDATE} if .${granule}s then (.${granule}s[] | \"[\(.start|seconds_to_time_string)]\" + (.text//.${granule}//empty)) // (.text//.${granule}//empty) else (.text//.${granule}//empty) end" "$FILE" 2>/dev/null) &&
		((${#WHISPER_OUT}))
	then
		((!CHAT_ENV)) && [[ -d ${FILEWHISPERLOG%/*} ]] &&  #log output
		printf '\n====\n%s\n\n%s\n' "$(date -R 2>/dev/null||date)" "$WHISPER_OUT" >>"$FILEWHISPERLOG" &&
		_sysmsgf 'Transcription Log:' "$FILEWHISPERLOG";

		((OPTCLIP && !CHAT_ENV)) && (${CLIP_CMD:-false} <<<"$WHISPER_OUT" &);  #clipboard
		:;
	else 	false;
	fi || {
		((!CHAT_ENV || OPTVV)) && [[ -s $FILE ]] && jq . "$FILE" >&2 2>/dev/null;
		echo >&2; _warmsgf 'err:' 'transcription response';
		printf 'Retry request? Y/n ' >&2;
		var=$(if ((!BAD_RES)) && [[ -s $FILEINW ]]; then  _printbf 'wait'; sleep 0.6; _printbf '    '; else    read_charf; fi) || return 1;
		case "$var" in
			[Q]) 	return 202;;
			[AaNnq]) false;;  #no
			*) 	((rec)) && args+=("$FILEINW")
				BAD_RES=1 whisperf "${args[@]}";;
		esac
	}
}
#JQ function: seconds to compound time
JQDATE="def yscale: 2;
def pad(x): tostring | (length | if . >= x then \"\" else \"0\" * (x - .) end) as \$padding | \"\(\$padding)\(.)\";
def pade(x): tostring | (length | if . >= x then \"\" else \"0\" * (x - .) end) as \$padding | \"\(.)\(\$padding)\";
def padf(x;y): tostring | split(\".\") as \$p | ( (\$p[0] | pad(x) ) + \".\" + ( (\$p[1] // \"0\") | pade(y) ) );
def seconds_to_time_string:
  def nonzero: floor | if . > 0 then . else empty end;
  def decimal_places:
    . as \$in | (\$in * pow(10;scale) | floor) as \$rounded | (\$rounded / pow(10;scale) | tostring) | split(\".\") | (\"0.\" + last) ;
  if . == 0 then \"00\"
  else
    [(./60/60         | nonzero),
     (./60       % 60 | pad(2)),
     ( (. % 60) + ( (. - (. | tostring | split(\".\") | first | tonumber) ) | decimal_places | tonumber) | padf(2;scale))]
  | join(\":\")
  end;"
#https://rosettacode.org/wiki/Convert_seconds_to_compound_duration#jq
#https://stackoverflow.com/questions/64957982/how-to-pad-numbers-with-jq


#exec external commands to keep the worker PID
#call shell functions and builtins normally
#note: must be run in a forked shell!
function execf
{
	if [[ $(type -t -- "${1}" 2>/dev/null) = file ]]
	then 	exec -- "${@}";
	else 	"${@}";
	fi
}

#request tts prompt
#note: must be run in a forked shell!
function prompt_ttsf
{
	exec curl -N -Ss ${FAIL} -L "${BASE_URL}${ENDPOINTS[EPN]}" \
		-X POST \
		-H "Authorization: Bearer $OPENAI_API_KEY" \
		-H 'Content-Type: application/json' \
		-d "$BLOCK" \
		-o "$FOUT"
}
#disable curl progress-bar because of `chunk transfer encoding'

#speech synthesis (tts)
function _ttsf
{
	typeset FOUT VOICEZ SPEEDZ fname input input_orig max adj ret curl_pid tts_err pid var secs ok n m i
	typeset -a SPIN_CHARS=("${SPIN_CHARS8[@]}");
	typeset EPN=10;
	if is_tts_groqf
	then 	MOD_SPEECH=$MOD_SPEECH_GROQ
		VOICEZ=$OPTZ_VOICE_GROQ
	else 	VOICEZ=$OPTZ_VOICE
	fi
	((${#OPTZ_SPEED})) && SPEEDZ=$OPTZ_SPEED

	((${#})) || [[ -z ${ZARGS[*]} ]] || set -- "${ZARGS[@]}" "$@";
	for var
	do    [[ ${var:0:320} != *[!$IFS]* ]] && shift || break;
	done; var= ;

	if ((!CHAT_ENV)) || ((${#ZARGS[@]}))
	then 	#set speech voice, out file format, and speed
		_set_ttsf "$3" && set -- "${@:1:2}" "${@:4}"
		_set_ttsf "$2" && set -- "${@:1:1}" "${@:3}"
		_set_ttsf "$1" && shift
	fi

	max=4096;
	case "${MOD_SPEECH##*[/]}" in
		orpheus-*)
			is_tts_groqf && {
				[[ $OPTZ_FMT != wav ]] && OPTZ_FMT="wav";
				max=1200;  #free account limit
			};;
		tts-1*|gpt-*tts*)       max=4096;;
		*) 	max=4096;;
	esac;
	((OPTZ_MAX)) && max=$OPTZ_MAX;

	if (( (OPTW && !MTURN) || !CHAT_ENV ))
	then 	set -- "$(escapef "$*")";  #stand-alone -w
	else 	set -- "$*";
	fi

	if ((!CHAT_ENV))
	then 	sysmsgf 'Speech Model:' "$MOD_SPEECH";
		sysmsgf 'Voice:' "$VOICEZ";
		sysmsgf 'Speed:' "${SPEEDZ:-1}";
	fi; ((${#SPEEDZ})) && check_optrangef "$SPEEDZ" 0.25 4 'TTS speed'
	[[ ${1:0:320} = *[!$IFS]* ]] || ! echo '(empty)' >&2 || return 2

	if ((${#1}>max))
	then 	_warmsgf 'Warning:' "TTS input ${#1} chars / max ${max:-err} chars"  #max ~5 minutes
		i=1;
	fi  #https://help.openai.com/en/articles/8555505-tts-api
	REPLAY_FILES=();

	input_orig=${1};
	while adj=0;
		while ((max+adj>0)) && [[ ${1:max+adj-1:1} = \\ ]]
		do 	((--adj));  #avoid JSON escaping splits:
		done; ((adj%=2));
		input=${1:0: max+adj};
		set -- "${1: max+adj}";
		[[ ${input:0:320} = *[!$IFS]* ]]
	do
		ret=0;
		[[ $FOUT = "-" ]] ||
		FOUT=$(set_fnamef "${FILEOUT_TTS%.*}${i:+-$i}.${OPTZ_FMT}") ||
		{ 	_warmsgf 'Err:' "Cannot create TTS output file -- ${FILEOUT_TTS/"$HOME"/"~"}"; return 1 ;}

		if ((!CHAT_ENV))
		then 	((${#input}>COLUMNS)) && var=${input: ${#input}-COLUMNS} || var=${input};
			var=${var//\\\\[nt]/ };
			echo >&2; _sysmsgf 'File Out:' "${FOUT/"$HOME"/"~"}";
			sysmsgf 'Text Prompt:' "${var:0: COLUMNS-17}$([[ -n ${input: COLUMNS-17} ]] && echo ...)";
		fi; var= ;

		BLOCK="{
$( ((${#INSTRUCTION_SPEECH})) && echo "\"instructions\": \"$(escapef "${INSTRUCTION_SPEECH}")\"," )
\"model\": \"${MOD_SPEECH}\",
\"input\": \"${input:-$*}\",
\"voice\": \"${VOICEZ}\", ${SPEEDZ:+\"speed\": ${SPEEDZ},}
\"response_format\": \"${OPTZ_FMT}\"${BLOCK_USR_TTS:+,$NL}$BLOCK_USR_TTS
}"
		((OPTVV)) && _warmsgf "TTS:" "Model: ${MOD_SPEECH:-unset}, Voice: ${VOICEZ:-unset}, Speed: ${SPEEDZ:-unset}, Block: ${BLOCK}"
		_sysmsgf 'TTS:' '<ctr-c> [k]ill, <enter> play ' '';  #!#

		(trap '-' INT; prompt_ttsf) & pid=$! curl_pid=$! secs=$SECONDS; PIDS+=($!);
		trap "trap 'exit 130' INT; kill -TERM -- $pid 2>/dev/null; [[ \$FOUT = - || -s \$FOUT ]] || rm -f -- \"\$FOUT\"; return 130;" INT;

		while _spinf; ok=
			kill -0 -- $pid  >/dev/null 2>&1 || ! echo >&2
		do 	var=$(
			  if ((OPTV>0)) && ((!${#TERMUX_VERSION}))
			  then
			    printf '%s' 'p';
			    printf '%s\n' 'p' >&2;
			  else
			    NO_CLR=1 read_charf -t 0.3;
			  fi
			) &&
			case "$var" in
				[Pp]|' '|''|$'\t')  ok=1;
					((SECONDS>secs+2)) ||  #buffer
					read_charf -t $((secs+2-SECONDS)) >/dev/null 2>&1;
					for ((n=0;n<10;n++))
					do 	[[ -s $FOUT ]] || sleep 0.2;
					done; n=;  #delay until unique file creation
					break 1;;
				[CcEeKkQqSs/!-]|$'\e')  ok=1 ret=130;
					kill -TERM -- $pid 2>/dev/null;
					break 1;;
			esac
		done </dev/tty; _clr_lineupf $((4+1+29+${#var})); var= ;  #!#

		if ((!ret)) && { ((!ok || (OPTV && !CHAT_ENV) )) ||
			[[ $PLAY_CMD = false || $FOUT = "-" || ! -s $FOUT ]] ;}
		then 	wait $pid || ret=$?; curl_pid= ;
		fi
		trap 'exit 130' INT;
		((ret>128)) && { [[ $FOUT = "-" || -s $FOUT ]] || rm -f -- "$FOUT"; return $ret ;}  #handle cancel asap

		#json response is an err
		[[ $FOUT != "-" ]] && jq . "$FOUT" >&2 2>/dev/null && ((ret+=1));

		case $ret in
			1[2-9][0-9]|2[0-5][0-9]) break 1;;
			[1-9]|[1-9][0-9])
				#err json, new file claimed next
				[[ $FOUT = "-" || ! -e $FOUT ]] || rm -f -- "$FOUT";
				_warmsgf $'\rerr:' 'tts response';
				printf 'Retry request? Y/n/a ' >&2;
				case "$(read_charf)" in
					[Q]) 	return 202;;
					[Nn])	tts_err=$ret; input_orig=$1;
						[[ -z $i ]] || ((++i));
						continue;;  #skip this chunk
					[Aaq])	break 1;;  #no to all remaining chunks
					*) 	set -- "$input_orig";
						continue;;
				esac;;
		esac
		input_orig=${input_orig: max+adj}

	[[ $FOUT = "-"* ]] || [[ ! -e $FOUT ]] || {
		du -h "$FOUT" >&2 2>/dev/null || _sysmsgf 'TTS File:' "$FOUT";
		REPLAY_FILES=("${REPLAY_FILES[@]}" "$FOUT");  #Z#

		((OPTV && !CHAT_ENV)) || [[ $PLAY_CMD = false || ! -s $FOUT ]] || {
			((CHAT_ENV)) || sysmsgf 'Play Cmd:' "\"${PLAY_CMD}\"";
		while
			[[ -n $TERMUX_VERSION ]] && set_termuxpulsef;
			(trap '-' INT; execf ${PLAY_CMD} "$FOUT" >&2) & pid=$! PIDS+=($!);
		do
			trap "trap 'exit 130' INT; kill -TERM -- $curl_pid $pid 2>/dev/null; case \"\$PLAY_CMD\" in *termux-media-player*) termux-media-player stop;; esac;" INT;
			wait $pid;
			case $? in
				0) 	case "$PLAY_CMD" in *termux-media-player*) while sleep 1 ;[[ $(termux-media-player info 2>/dev/null) = *[Pp]laying* ]] ;do : ;done;; esac;  #termux fix
					var=3;  #3+1 secs
					((OPTV)) && var=2;;
				*) 	wait $pid;
					var=8;;  #8+1 secs
			esac;
			if [[ -n $curl_pid ]]
			then 	wait "$curl_pid" || ret=$?;
				curl_pid= ;
			fi
			trap 'exit 130' INT;

			if ((ret))
			then 	_warmsgf 'Err:' "TTS transfer -- code $ret";
				((ret>128)) && return "$ret";  #keep cancellation
				tts_err=$ret ret=0;
				break;
			#else 	REPLAY_FILES=("${REPLAY_FILES[@]}" "$FOUT");  #Z#
			fi

			echo >&2; _warmsgf 'Replay?' 'N/y/[w]ait ' '';  #!# #F#
			for ((n=var;n>-1;n--))
			do 	printf '%s\b' "$n" >&2
				if var=$(NO_CLR=1 read_charf -t 1)
				then 	case "$var" in
					[Q]) 	return 202;;
					[RrYy]|$'\t') WSKIP=; continue 2;;
					[PpWw]|[$' \e']) printf '%s' waiting.. >&2;
						read_charf >/dev/null;
						WSKIP=; continue 2;;  #wait key press
					*) 	((OPTW && n && !${#var})) && WSKIP=2 || WSKIP=;  #H#
						break;;
					esac;
				fi; ((n)) || echo >&2;
			done; _clr_lineupf $((7+1+11));  #!#
			break;
		done
		}
		[[ -z $i ]] || ((++i));
		((${#1})) && ((!ret)) || break 1;
	}
	done;
	return $((ret ? ret : tts_err));
}
function ttsf
{
	((CHAT_ENV)) &&
	if is_tts_groqf
	then 	typeset BASE_URL OPENAI_API_KEY ENDPOINTS EPN MOD_SPEECH;
		ENDPOINTS=(); MOD_SPEECH=$MOD_SPEECH_GROQ;
		EPN=10 ENDPOINTS[10]="/audio/speech";
		BASE_URL=${GROQ_BASE_URL:-$GROQ_BASE_URL_DEF};
		OPENAI_API_KEY=${GROQ_API_KEY:-$OPENAI_API_KEY};
	else
		typeset GROQAI SPEECH_GROQ;
		typeset BASE_URL OPENAI_API_KEY ENDPOINTS EPN;
		ENDPOINTS=(); EPN=10 ENDPOINTS[10]="/audio/speech";
		BASE_URL=$OPENAI_BASE_URL_DEF;
		OPENAI_API_KEY=$OPENAI_API_KEY_DEF;
	fi
	_ttsf "$@";
}
function _set_ttsf { 	__set_outfmtf "$1" || __set_voicef "$1" || __set_speedf "$1" ;}
function __set_voicef
{
	case "$1" in
		#marin|cedar  #best quality
		#alloy|echo|fable|onyx|nova|shimmer
		#alloy|ash|ballad|coral|echo|sage|shimmer|verse  #realtime
		[Mm][Aa][Rr][Ii][Nn]|[Cc][Ee][Dd][Aa][Rr]|\
		[Aa][Ll][Ll][Oo][Yy]|[Ee][Cc][Hh][Oo]|[Ff][Aa][Bb][Ll][Ee]|[Oo][Nn][YyIi][Xx]|[Nn][Oo][Vv][Aa]|[Ss][Hh][Ii][Mm][Mm][Ee][Rr]|\
		[Ss][Kk][Yy]|[Aa][Ss][Hh]|[Bb][Aa][Ll][Ll][Aa][Dd]|[Cc][Oo][Rr][Aa][Ll]|[Ss][Aa][Gg][Ee]|[Vv][Ee][Rr][Ss][Ee]|\
		Aaliyah-PlayAI|Adelaide-PlayAI|Angelo-PlayAI|Arista-PlayAI|Atlas-PlayAI|Basil-PlayAI|Briggs-PlayAI|Calum-PlayAI|\
		Celeste-PlayAI|Cheyenne-PlayAI|Chip-PlayAI|Cillian-PlayAI|Deedee-PlayAI|Eleanor-PlayAI|Fritz-PlayAI|Gail-PlayAI|\
		Indigo-PlayAI|Jennifer-PlayAI|Judy-PlayAI|Mamaw-PlayAI|Mason-PlayAI|Mikail-PlayAI|Mitch-PlayAI|Nia-PlayAI|\
		Quinn-PlayAI|Ruby-PlayAI|Thunder-PlayAI|daniel|autumn|diana|hannah|austin|troy) 	VOICEZ=$1;;
		*) 	false;;
	esac
}
function __set_outfmtf
{
	case "$1" in  #mp3|opus|aac|flac|wav  mulaw|ogg
		[Mm][Pp]3|[Oo][Pp][Uu][Ss]|[Aa][Aa][Cc]|[Ff][Ll][Aa][Cc]|[Ww][Aa][Vv]|[Mm][Uu][Ll][Aa][Ww]|[Oo][Gg][Gg]|[Pp][Cc][Mm])
			OPTZ_FMT=$1;;
		*?.[Mm][Pp]3|*?.[Oo][Pp][Uu][Ss]|*?.[Aa][Aa][Cc]|*?.[Ff][Ll][Aa][Cc]|*?.[Ww][Aa][Vv]|*?.[Mm][Uu][Ll][Aa][Ww]|*?.[Oo][Gg][Gg]|*?.[Pp][Cc][Mm])
			OPTZ_FMT=${1##*.} FILEOUT_TTS=$1;;
		*?/) 	[[ -d $1 ]] && FILEOUT_TTS=${1%%/}/${FILEOUT_TTS##*/};;
		-) 	FOUT='-';;
		*) 	false;;
	esac
}
function __set_speedf
{
	case "$1" in
		[.,][0-9]*([0-9])) 	SPEEDZ=0${1//,/.};;
		[0-9]*([0-9.,])) 	SPEEDZ=${1//,/.};;
		*) 	false;;
	esac
}


#url encode/decode - percent codes
_urlencode()
{
    typeset LC_ALL=C  #read byte-wise
    typeset i length="${#1}"

    for (( i = 0; i < length; i++ )); do
        typeset c="${1:$i:1}"
        case $c in
            [a-zA-Z0-9.~_-]) printf "$c" ;;
            *) printf '%%%02X' "'$c" ;;
        esac
    done
}
urldecode()
{
    typeset url_encoded="${1//+/ }"
    printf '%b' "${url_encoded//\%/\\x}"
}
#https://gist.github.com/cdown/1163649
#https://unix.stackexchange.com/questions/159253/decoding-url-encoding-percent-encoding

#encode URL with UTF-8 chars
urlencode()
{
	printf '%s' "$*" | jq --slurp --raw-input --raw-output @uri;
}

function moderationf
{
	BLOCK="{
\"model\": \"$MOD\",
\"input\": \"${*:?INPUT ERR}\"${BLOCK_USR:+,$NL}$BLOCK_USR
}"
	STREAM= _promptf
}

# Awesome-chatgpt-prompts
function awesomef
{
	typeset REPLY key key_old prompt options glob act del ret zh a l n
	typeset -a act_keys prompts
	[[ "$INSTRUCTION" = %* ]] && FILEAWE="${FILEAWE%%.csv}-zh.csv" zh=1

	trap "trap '-' INT RETURN; FILECHAT=\"$FILECHAT\"; unset OPTAWE INSTRUCTION; _clr_dialogf; return 201 || exit 201" INT;
	trap "trap '-' INT RETURN" RETURN;

	trim_lf "$INSTRUCTION" "[/%]";
	trim_lrf "$TRIM" "*( )";
	set -- "${TRIM// /_}";
	FILECHAT="${FILECHAT%/*}/awesome.tsv"
	_cmdmsgf 'Awesome Prompts' "${1:-pick}"

	if [[ ! -s $FILEAWE ]] || [[ ${1:0:8} = [/%]* ]]  #second slash
	then 	set -- "${1##[/%]}"
		if 	if ((zh))
			then 	! { curl -\# -L ${FAIL} "$AWEURLZH" \
				| jq '"act,prompt",(.[]|join(","))' \
				| sed 's/,/","/' >"$FILEAWE" ;}  #json to csv
			else 	! curl -\# -L ${FAIL} "$AWEURL" -o "$FILEAWE"
			fi
		then 	[[ -f $FILEAWE ]] && rm -- "$FILEAWE"
			return 1
		fi
	fi;

	#new file format since commit 4260165 2025-12-13
	#header: act,prompt,for_devs,type,contributor CRLF
	#for_devs: developer-oriented prompts; type: text or structured
	grep -q -e $'\r$' -- "$FILEAWE" && del=$'\r';
	# RFC4180:
	#  "aaa","b CRLF
	#  b, b","ccc" CRLF
	#  zzz,yyy,xxx
	#https://datatracker.ietf.org/doc/html/rfc4180#section-2

	n=0; #map prompts to indexes and get user selection
	while IFS=, read -r -d ${del:-$'\n'} key prompt || [[ -n "${key}${prompt}" ]]
	do
		printf 'loading[%04d]: %-32s \r' "${n:-0}" "${key:1:32}" >&2;  #*#
		((${#key})) && ((${#prompt}>1)) || continue 
		((n++)) || continue;  #skip csv header

		if [[ ${key:0:128} != *[!$'  \r\t\n']* ]]
		then 	continue;
		elif [[ ${key:1:1} = ["'\""] ]]  #awesome-zh skips these
		then  #fix key names
			key_old=$key;
			key=$(sed -n -e 's/^"//; s/""/"/g; s/",".*//p' <<<"${key},${prompt}");
			prompt=${prompt: (${#key}-${#key_old}+4 > 0 ? ${#key}-${#key_old}+4 : 0) };
		elif [[ ${key:0:1} = ["'\""] ]]
		then  #remove leading and trailing double quotes
			key=${key:1:${#key}-2};
		fi
		if [[ ${key:0:1} = $'\n' ]]
		then 	act_keys+=( "${key:1}" )
		else 	act_keys+=( "$key" )
		fi
		prompts+=( "$prompt" )
	done <"$FILEAWE"
		printf '               %-32s \r' "" >&2;  #clear stderr  #*#
		printf 'prompts: [%04d]\n' "${n:-0}" >&2; n=;

	case "$1" in
		[.,][.,]list*|[.,][.,]ls*|\
		[.,]list*|[.,]ls*|\
		list*|ls*|+([./%*?-]))  #list awesome keys
			printf '%s\n' "${act_keys[@]}" |
			{ 	pr -T -t -n:3 -W $COLUMNS -$(( (COLUMNS/80)+1)) 2>/dev/null ||
				pr -t -n:3 -w "$COLUMNS" -"$((COLUMNS/80+1))" || cat ;} >&2;
			return 210;;
	esac

	((${#1}==1)) && glob="^[\"' ]*";
	if test_dialogf
	then
		typeset IFS=$'\n'; set -f;
		if ((${#1})) &&
		options=( $(_dialog_optf $(printf '%s\n' "${act_keys[@]}" | grep -i -e "${glob}${1//[ _-]/[ _-]}" | sort) ) )
			((!${#options[@]}))
		then
			options=( $(_dialog_optf $(printf '%s\n' "${act_keys[@]:-err}" | sort) ) )
		fi
		IFS=$' \t\n'; set +f;

		REPLY=$(
		  dialog --backtitle "Awesome Picker" --title "Select an Act" \
		    --menu "The following acts are available:" 0 40 0 \
		    -- "${options[@]}"  2>&1 >/dev/tty;
		)
		ret=${?}; _clr_dialogf;
		case "$ret" in 255) 	typeset NO_DIALOG=1;; 1) 	return 201;; esac
		((${#REPLY})) || return 201;  #cancel/abort

		n=0;
		for act in "${act_keys[@]}"
		do  ((++n));
		    printf 'matching: %d -- %-32s \r' "$n" "${act:0:32}" >&2;  #*#
		    [[ "$REPLY" = "$act" ]] && { 	act=${n:-1}; break ;}
		    act=;
		done
		    printf '                 %-32s \r' "" >&2;  #clear stderr  #*#
	else
		echo >&2;
		set -- "${1:-%#}";
		while [[ $act = *[!0-9]* ]] || ! ((act && act <= ${#act_keys[@]}))
		do
			if ! act=$(printf '%s\n' "${act_keys[@]}" | grep -n -i -e "${glob}${1//[ _-]/[ _-]}")
			then 	_clr_ttystf;
				select act in "${act_keys[@]}"
				do 	break
				done </dev/tty; act="$REPLY";
			elif act="$(cut -f1 -d: <<<"$act")"
				[[ ${act} = *$'\n'?* ]]
			then
				n=0; echo >&2;
				for l in "${act_keys[@]}"
				do 	((++n));
					for a in ${act};
					do 	((n==a)) && printf '%d) %s\n' "$n" "$l" >&2;
					done;
				done;
				printf '#? <enter> ' >&2
				_clr_ttystf;
				read -r -e -d $'\r' act </dev/tty;
				printf '\n\n' >&2;
			fi;
			set -- "$act";
			glob= n= a= l=;
		done
	fi
	[[ -z $act ]] && return 201;
	[[ $act = *[a-zA-Z]* ]] && return 201;
	((act>0)) && ((--act));

	_warmsgf "Act[$((act+1))]:" "${act_keys[act]}";
	INSTRUCTION=$(sed -e 's/^"//; s/"[[:space:]]*$//; s/"*,[Ff][Aa][Ll][Ss][Ee],.*$//; s/"*,[Tt][Rr][Uu][Ee],.*$//; s/\\n$//; s/""*/"/g;' <<<"${prompts[act]}");

	((CMD_CHAT)) || {
	    _clr_ttystf;
	    if ((OPTX))  #edit chosen awesome prompt
	    then 	INSTRUCTION=$(ed_outf "$INSTRUCTION") || exit
	    	printf '%s\n\n' "$INSTRUCTION" >&2 ;
	    elif ((CATPR)) && ((!${#INSTRUCTION}))
	    then 	INSTRUCTION=$(cat </dev/tty)
	    else 	readf -i "$INSTRUCTION" INSTRUCTION </dev/tty
	    fi
	    ((OPTCTRD+CATPR)) && ((!OPTX)) && {
	    	trim_rf "$INSTRUCTION" $'*([\r\b])'
	    	INSTRUCTION="$TRIM"
	    };
	}
	case "$INSTRUCTION" in ''|prompt|act|abort)
		_warmsgf 'Err:' 'awesome-chatgpt-prompts fail'
		unset OPTAWE INSTRUCTION;return 1
	esac;
}

# Custom prompts
function custom_prf
{
	typeset file filechat name template list msg new skip title ret_read ret

	trap "trap '-' INT RETURN; FILECHAT=\"$FILECHAT\" INSTRUCTION=; _clr_dialogf; return 201 || exit 201" INT;
	trap "trap '-' INT RETURN" RETURN;

	filechat="$FILECHAT"
	FILECHAT="${FILECHAT%%.[Tt][SsXx][VvTt]}"
	FILECHAT="${FILECHAT%%.[PpMm][RrDd]}.pr"  #debt: use .md files for defaults

	case "$INSTRUCTION" in  #lax syntax  -S.prompt.
		*[!.,][.]) 	INSTRUCTION=".${INSTRUCTION%%[.]}";;
		*[!.,][,]) 	INSTRUCTION=",${INSTRUCTION%%[,]}";;
	esac

	#options
	case "${INSTRUCTION:0:32}"  in
		+([.,])@(list|ls|\?)|[.,]+([.,/*?-]))
			INSTRUCTION= list=1
			_cmdmsgf 'Prompt File' 'LIST'
			;;
		[,][.,]?*) #edit template prompt file
			INSTRUCTION="${INSTRUCTION##[.,]*( )}"
			template=1 skip=0 msg='EDIT TEMPLATE'
			;;
		,?*)  #single-shot edit
			INSTRUCTION="${INSTRUCTION##[.,]*( )}"
			skip=0 msg='LOAD (single-shot edit)'
			;;
		[.,]) #pick prompt file
			INSTRUCTION=
			;;
	esac

	#set skip confirmation (catch ./file)
	[[ $INSTRUCTION = .* ]] && [[ $INSTRUCTION != .?(.)/*([!/]) ]] \
	&& INSTRUCTION="${INSTRUCTION##[.,]}" skip=${skip:-1}

	[[ ! -f $INSTRUCTION ]] && [[ $INSTRUCTION != ./*([!/]) ]] \
	&& INSTRUCTION="${INSTRUCTION##[.,]}"

	trim_lf "$INSTRUCTION" '*( )'
	name="$TRIM"

	#set source prompt file
	if [[ -f $name ]]
	then 	file="$name"
	elif [[ $name != */* && $name = *.[Mm][Dd] && -f ${CACHEDIR%/}/$name ]]
	then 	file="${CACHEDIR%/}/$name";  #cache-relative name such as .notes.md
	elif [[ $name = */* ]] ||
		! file=$(
		  GLOBIGNORE="${FILETXT_DEF##*/}" GLOBIGNORE="${GLOBIGNORE%.*}*.${GLOBIGNORE##*.}";
		  SGLOB='[Pp][Rr]';
		  ((list)) && SGLOB='[PpMm][RrDd]';
		  SESSION_LIST=$list EXT='pr' session_globf "$name")
	then
		case "$file" in [Aa]bort|[Cc]ancel|[Ee]xit|[Qq]uit|[$'\e\t ']*)
			FILECHAT="${filechat}"; return 201;; esac  #P#
		case "$name" in  #default translations
			en)  INSTRUCTION=$INSTRUCTION_CHAT_EN;;
			pt)  INSTRUCTION=$INSTRUCTION_CHAT_PT;;
			es)  INSTRUCTION=$INSTRUCTION_CHAT_ES;;
			it)  INSTRUCTION=$INSTRUCTION_CHAT_IT;;
			fr)  INSTRUCTION=$INSTRUCTION_CHAT_FR;;
			de)  INSTRUCTION=$INSTRUCTION_CHAT_DE;;
			ru)  INSTRUCTION=$INSTRUCTION_CHAT_RU;;
			ja)  INSTRUCTION=$INSTRUCTION_CHAT_JA;;
			hi)  INSTRUCTION=$INSTRUCTION_CHAT_HI;;
			zh[_-]TW|zh[_-][Hh][Aa][Nn][Tt])  INSTRUCTION=$INSTRUCTION_CHAT_ZH_TW;;
			zh[_-]CN|zh)  INSTRUCTION=$INSTRUCTION_CHAT_ZH;;
			*)   false;;
		esac && { 	FILECHAT="${filechat}"; return; };  #P#

		template=1;
		file=$(
		  SGLOB='[Pp][Rr]' EXT='pr' \
		  session_name_choosef "$name")

		[[ -f $file ]] && msg=${msg:-LOAD} || msg=CREATE
	fi
	((list)) && { 	printf '%s\n' "$file"; exit ;}

	case "$file" in
		[Dd]efault|[Dd]ef)
			if [[ ${FILECHAT} = */* ]]
			then 	file="${FILECHAT%/*}/chatgpt.pr";
			else 	file="chatgpt.pr";
			fi;
			name="chatgpt";;
		[Cc]urrent|.) 	file="${FILECHAT}";;
		[Aa]bort|[Cc]ancel|[Ee]xit|[Qq]uit|[$'\e\t ']*)
			FILECHAT="${filechat}"; return 201;;  #P#
	esac
	if [[ -f "$file" ]]
	then 	msg=${msg:-LOAD}    INSTRUCTION=$(<"$file")
	else 	msg=${msg:-CREATE}  INSTRUCTION=  template=1 new=1
	fi

	FILECHAT="${filechat%/*}/${file##*/}"
	FILECHAT="${FILECHAT%%.[PpMm][RrDd]}";
	FILECHAT="${FILECHAT%%.[Tt][Ss][Vv]}.tsv";  #P#
	if ((OPTHH>1 && OPTHH<=4))
	then 	session_sub_fifof "$FILECHAT"
		return
	fi
	((CMD_CHAT)) ||
	  _sysmsgf 'Hist   File:' "${FILECHAT/"$HOME"/"~"}"
	((OPTV==100)) || {
	  _sysmsgf 'Prompt File:' "${file/"$HOME"/"~"}"
	  _cmdmsgf "${new:+New }Prompt Cmd" " ${msg}"
	}

	if { 	[[ $msg = *[Cc][Rr][Ee][Aa][Tt][Ee]* ]] && INSTRUCTION="$*" ret=200 ;} ||
		[[ $msg = *[Ee][Dd][Ii][Tt]* ]] || (( (MTURN+CHAT_ENV) && OPTRESUME!=1 && skip==0))
	then
		_clr_ttystf;
		if ((OPTX))  #edit prompt
		then 	INSTRUCTION=$(ed_outf "$INSTRUCTION") || exit
			printf '%s\n\n' "${INSTRUCTION:-(empty)}" >&2 ;
		elif ((CATPR)) && ((!${#INSTRUCTION}))
		then 	_printbf '>';
			INSTRUCTION=$(cat </dev/tty);
			ret_read=$?;
		else 	_printbf '>';
			readf -i "$INSTRUCTION" INSTRUCTION </dev/tty;
			ret_read=$?;
		fi
		((OPTCTRD+CATPR)) && ((!OPTX)) && {
			trim_rf "$INSTRUCTION" $'*([\r\b])'
			INSTRUCTION="$TRIM"
		}

		if ((template)) && ((ret_read<2))  #push changes to file
		then 	printf '%s' "$INSTRUCTION"${INSTRUCTION:+$'\n'} >"$file"
			[[ -f "$file" && ! -s "$file" ]] && { rm -v -- "$file" || rm -- "$file" ;} >&2
		fi
		if [[ -z $INSTRUCTION ]]
		then 	_warmsgf 'Err:' 'Custom prompts fail'
			FILECHAT="${filechat}";  #P#
			return 1
		fi
	fi

	title=${file##*/};
	title=${title%%.[PpMm][RrDd]} title=${title%%.[Tt][Ss][Vv]};
	set_titlef "${title:-$name}";
	return ${ret:-0}
} #exit codes: 1) err; 	200) create new pr; 	201) abort.

#set an empty output filename
function set_fnamef
{
	typeset f n m ext fname retry
	ext=${1##*.} f=$1 retry=${2:-0};

	if [[ -f $1 ]]
	then 	n=0 m=0  #set a filename for output
		for fname in "${1%.*}"*
		do 	fname=${fname##*/} fname=${fname%.*}
			fname=${fname%%-*([0-9])} fname=${fname##*[!0-9]}
			((m>fname)) || ((m=fname+1))
		done
		set -- "${1%.*}"; set -- "${1%%?(-)*([0-9])}";
		while [[ -f ${1}${m}.${ext} ]]; do 	((++m)); done;
		set -- "${1}${m}.${ext}";
	fi

	#claim file
	[[ ! -e $1 && ! -L $1 ]] && (set -C; : >"$1") || {
		[[ -f $1 && ! -L $1 ]] || return 1;
		((!retry)) || return 1; sleep 0.6;
		set_fnamef "$f" 200; return;
	}
	printf '%s\n' "${1:-${f}}"; ((${#1}));
}

# Set the clipboard command
function set_clipcmdf
{
	((${#CLIP_CMD})) ||
	if command -v termux-clipboard-set
	then 	CLIP_CMD='termux-clipboard-set'
	elif command -v pbcopy
	then 	CLIP_CMD='pbcopy'
	elif command -v xsel
	then 	CLIP_CMD='xsel -b'
	elif command -v xclip
	then 	CLIP_CMD='xclip -selection clipboard'
	else 	CLIP_CMD='false'
	fi >/dev/null 2>&1
}

# Set the audio play command
function set_playcmdf
{
	((${#PLAY_CMD})) && return;

	if [[ -n $TERMUX_VERSION ]]
	then 	is_amodelf "$MOD" && typeset OPTV=2;
		set_termuxpulsef ||
		if command -v play-audio
		then 	PLAY_CMD='play-audio';
			return 0;
		elif command -v termux-media-player
		then 	PLAY_CMD='termux-media-player play';
			return 0;
		fi >/dev/null 2>&1
	fi

	if command -v mpv
	then 	PLAY_CMD='mpv --no-video --vo=null'
	#--profile=low-latency  --vo=xv  #low latency
	elif command -v play  #sox
	then 	PLAY_CMD='play'
	#--input-buffer=40000
	#https://sourceforge.net/p/sox/patches/124/
	elif command -v cvlc
	then 	PLAY_CMD='cvlc --play-and-exit --no-loop --no-repeat'
	#--network-caching=150 --sout-mux-caching=50 --live-caching=100 --clock-jitter=0 --file-caching=0 --no-audio-time-stretch
	elif command -v ffplay
	then 	PLAY_CMD='ffplay -nodisp -hide_banner -autoexit'
	#-fflags +nobuffer -flags low_delay -framedrop
	#-fflags discardcorrupt, too aggressive (breaks audio-video sync)
	elif command -v afplay  #macos
	then 	PLAY_CMD='afplay'
	else 	PLAY_CMD='false'
	fi >/dev/null 2>&1
}

#set audio recorder command
function set_reccmdf
{
	((${#REC_CMD})) && return;

	if [[ -n $TERMUX_VERSION ]]
	then 	is_amodelf "$MOD" && typeset OPTV=2;
		set_termuxpulsef ||
		if command -v termux-microphone-record
		then 	REC_FMT="m4a";
			REC_CMD='termux-microphone-record -r 16000 -c 1 -l 0 -f';
			is_amodelf "$MOD" || {  #termux-mic encodes m4a only
			FILEINW="${FILEINW%.*}.${REC_FMT:=m4a}";  #encoder aac
			FILEINW_DEF="${FILEINW_DEF%.*}.${REC_FMT}";
			};
			return 0;
		fi >/dev/null 2>&1
	fi

	if command -v sox
	then 	REC_CMD='sox -d -r 16000 -c 1'  #--clobber
	#--input-buffer=40000, silence 1 0.50 0.1%
	#https://sourceforge.net/p/sox/patches/124/
	elif command -v arecord  #alsa utils
	then 	REC_CMD='arecord -f S16_LE -r 16000 -c 1 -i'
	#-B --buffer-time=#, --buffer-size=#
	elif command -v ffmpeg
	then 	case "${OSTYPE:-$(uname -a)}" in
		    *[Dd]arwin*)
			REC_CMD='ffmpeg -hide_banner -f avfoundation -i :1 -ar 16000 -ac 1 -y';;
		    *[FfOo][RrPp][Ee][EeNn][Bb][Ss][Dd]*|*[Bb][Ss][Dd]*)
			REC_CMD='ffmpeg -hide_banner -f oss -i /dev/dsp -ar 16000 -ac 1 -y';;
		    *)  REC_CMD='ffmpeg -hide_banner -f alsa -i pulse -ar 16000 -ac 1 -y';;
		esac;
	else 	REC_CMD='false'
	fi >/dev/null 2>&1
}

#check and set termux pulseaudio configuration
function set_termuxpulsef
{
	((OPTV>1)) || return;
	if case "$OPT_SLES" in
		[Yy]) 	:;;
		[Nn]) 	return 1;;
		*) 	command -v pulseaudio >/dev/null 2>&1 &&
			command -v pactl >/dev/null 2>&1;;
	   esac;
	then
		case "$(pactl list modules 2>&1)" in
		  *module-sles-source*)  :;;
		  *module-sles-sink*|*)
		    _warmsgf 'Pulseaudio:' "\`module-sles-source' not active";
		    _warmsgf 'Pulseaudio:' "configure \`pulseaudio' with \`module-sles-source'";
		    _sysmsgf 'See' "<https://gitlab.com/fenixdragao/shellchatgpt#termux-users>";

		    ((${#OPT_SLES})) ||
		      printf '\n%s  [N/y] \a' "Enable \`module-sles-source'?" >&2;
		    case "${OPT_SLES:-$(read_charf -t 4||echo >&2)}" in
		      [YySs]|[$' \t'])
		        OPT_SLES=y;
		        _printbf "pulse";
		        pulseaudio -k; sleep 0.1;
		        pulseaudio -L "module-sles-source" -D &
		        disown $!; sleep 0.2;
		        _printbf "     ";
		        ;;
		      [NnAaQq]|$'\e'|*)
		        OPT_SLES=n;
		        false;
		        ;;
		    esac;
		    ;;
		esac;
	else
		  sysmsgf 'Tip:' "install \`pulseaudio', \`sox', and \`ffmpeg' for enhanced audio";
		  OPT_SLES=n;
		  false;
	fi
}
#https://madskjeldgaard.dk/posts/sox-tutorial-sox-on-android/

#append to shell hist list
function shell_histf
{
	((${#1} < 16384)) || return
	[[ ${1:0:320} = *[!$IFS]* ]] || return
	history -s -- "${1:0:16384}"
}
#input: 16384 chars  ~4726 tokens
#max file size: (256*(2^14))/(1024^2) = 4 Mb  ~1,210,000 tokens
#we must avoid cluttering the shell history file with very long entries
#which will eventually corrupt the history file or make it sluggish to load.
#history file must start with a timestamp (# plus Unix timestamp) or else
#the history command will still split on each line of a multi-line command.
#https://askubuntu.com/questions/1133015/
#https://lists.gnu.org/archive/html/bug-bash/2011-02/msg00025.html

#list session files in cache dir
function session_listf
{
  (
	SESSION_LIST=1 session_globf "$@"
  )
}

#pick session files by globbing cache dir
function session_globf
{
	typeset REPLY file glob sglob ext ok options name
	sglob="${SGLOB:-[Tt][Ss][Vv]}" ext="${EXT:-tsv}" name="$1"

	case "$1" in
		[Nn]ew) return 2;;
		[Cc]urrent|.)
			printf '%s' "${FILECHAT:-$1}";
			return;;
		[Dd]efault|[Dd]ef)
			typeset FILECHAT="${FILECHAT:-$1}";
			if [[ ${FILECHAT} = */* ]]
			then 	printf '%s' "${FILECHAT%/*}/chatgpt.${ext:-tsv}";
			else 	printf '%s' "chatgpt.${ext:-tsv}";
			fi;
			return;;
		*) [[ ! -f "$1" ]] || return;;
	esac

	cd -- "${CACHEDIR}"  #beware of secondary effects!
	glob="${1%%.${sglob}}" glob="${glob##*/}"
	#input is exact filename, or ends with extension wo whitespaces?
	[[ -f "${glob}".${ext} ]] || [[ "$1" = *?.${sglob} && "$1" != *\ * ]] \
	|| set -- *${glob}*.${sglob}  #set the glob

	if ((SESSION_LIST))
	then 	ls -- "$@";
		return 0;
	fi

	if ((${#} >1)) && [[ "$glob" != *[$IFS]* ]]
	then 	_clr_ttystf;
		if test_dialogf
		then 	typeset IFS=$'\n';
			options=( $(_dialog_optf $([[ "tsv" = $sglob ]] && echo 'default') 'current' 'new' "${@%%.${sglob}}") )
			IFS=$' \t\n';
			file=$(
			  dialog --backtitle "Selection Menu" --title "$([[ $ext = *[Tt][Ss][Vv] ]] && echo History File || echo Prompt) Selection" \
			    --menu "Choose one of the following:" 0 40 0 \
			    -- "${options[@]}"  2>&1 >/dev/tty;
			) || { file=abort; typeset NO_DIALOG=1 ;}
			_clr_dialogf;
		else
			printf '# Pick file [.%s]:\n' "${ext}" >&2
			select file in $([[ "tsv" = $sglob ]] && echo 'default') 'current' 'new' 'abort' "${@%%.${sglob}}"
			do 	break
			done </dev/tty
		fi
		file="${file:-$REPLY}"
	else 	file="${1}"
	fi

	case "$file" in
		[Cc]urrent|.|'')
			if [[ "tsv" = $sglob ]] || [[ -f ${FILECHAT##*/} ]]
			then 	file="${FILECHAT##*/}";
			else 	printf '%s' "$file";
				return;
			fi;
			;;
		[Dd]efault|[Dd]ef)
			file="chatgpt.${ext:-tsv}";
			;;
		[Nn]ew) session_name_choosef "${name}"
			return
			;;
		[AaQq]|[Aa]bort|[Cc]ancel|[Ee]xit|[Qq]uit|[$'\e\t ']*)
			echo abort; echo '[abort]' >&2
			return 201
			;;
		"$REPLY")
			ok=1
			;;
	esac

	file="${CACHEDIR%%/}/${file:-${*:${#}}}"
	file="${file%%.[Tt][Ss][Vv]}" file="${file%%.[PpMm][RrDd]}"
	file="${file%%.${sglob}}.${ext}"
	[[ -f $file || $ok -gt 0 ]] && printf '%s' "${file}"
}

#set tsv filename based on input
function session_name_choosef
{
	((OPTEXIT>1)) && return
	typeset fname new print_name sglob ext var item
	fname="$1" sglob="${SGLOB:-[Tt][Ss][Vv]}" ext="${EXT:-tsv}"

	case "$fname" in
		[Nn]ew|*[N]ew.${sglob})
			set --; fname=;
			;;
		#following conditions are but precautions
		[Dd]efault|[Dd]ef|\
		*[Dd]efault.${sglob}|*[Dd]ef.${sglob})
			if [[ ${FILECHAT} = */* ]]
			then 	fname="${FILECHAT%/*}/chatgpt.${ext:-tsv}";
			else 	fname="chatgpt.${ext:-tsv}";
			fi;
			set -- "$fname";
			;;
		[Aa]bort|[Cc]ancel|[Ee]xit|[Qq]uit|\
		*[Aa]bort.${sglob}|*[Cc]ancel.${sglob}|*[Ee]xit.${sglob}|*[Qq]uit.${sglob})
			echo abort; echo '[abort]' >&2;
			return 201;
			;;
	esac
	while
		fname="${fname%%\/}"
		fname="${fname%%.${sglob}}"
		fname="${fname/\~\//"$HOME"\/}"
		case "pr" in ${sglob}) item="prompt";;
			*) item="session";;
		esac;

		if [[ -d "$fname" ]]
		then 	_warmsgf 'Err:' 'Is a directory'
			fname="${fname%%/}"
		( 	cd "$fname" &&
			ls -- "${fname}"/*.${sglob} ) >&2 2>/dev/null
			shell_histf "${fname}${fname:+/}"
			unset fname
		fi

		if [[ ${fname} != *[!$IFS]* ]]
		then
			if test_dialogf
			then 	fname=$(
				dialog --backtitle "${item} manager" \
				--title "new ${item} file" \
				--inputbox "enter new ${item} name" 8 32  2>&1 >/dev/tty )
				_clr_dialogf;
			else
				_sysmsgf "New ${item} name <enter/abort>:";
				_clr_ttystf; read -r -e -d $'\r' -i "$fname" fname </dev/tty;
			fi;
			[[ "${fname}" = \~\/* ]] && fname="$HOME/${fname:2}";
			fname=${fname%%.${sglob}} fname=${fname//[$' \t'\<\>\*\;:,?!]/_} fname=${fname//__/_};
		fi

		if [[ -d "$fname" ]]
		then 	unset fname
			continue
		fi

		if [[ $fname != *?/?* ]] && [[ ! -e "$fname" ]]
		then 	fname="${CACHEDIR%%/}/${fname:-abort}"
		fi; fname="${fname:-abort}"
		if [[ ! -f "$fname" ]]
		then 	fname="${fname}.${ext}"
			new=" new"
		fi

		if [[ $fname = "$FILECHAT" ]]
		then 	print_name=current
		else 	print_name="${fname/"$HOME"/"~"}"
		fi
		if [[ ! -e $fname ]]
		then 	case "$fname" in
			[Nn]ew|*[N]ew.${sglob}) :;;
			[Dd]efault|[Dd]ef|\
			*[Dd]efault.${sglob}|*[Dd]ef.${sglob})
				if [[ ${FILECHAT} = */* ]]
				then 	fname="${FILECHAT%/*}/chatgpt.${ext:-tsv}";
				else 	fname="chatgpt.${ext:-tsv}";
				fi;
				;;
			[Aa]bort|[Cc]ancel|[Ee]xit|[Qq]uit|\
			*[Aa]bort.${sglob}|*[Cc]ancel.${sglob}|*[Ee]xit.${sglob}|*[Qq]uit.${sglob})
				echo abort; echo '[abort]' >&2;
				return 201;
				;;
			esac
			((OPTV==98)) ||
			if test_dialogf
			then 	dialog --colors --backtitle "${item} manager" \
				--title "confirm${new} ${item} file?" \
				--yesno " \\Zb${new:+\\Z1}${print_name}\\Zn" 8 $((${#print_name}+6))  >/dev/tty
				case $? in
					-1|1|5|255) var=abort;;
				esac;
				_clr_dialogf;
			else
				_sysmsgf "Confirm${new}? [Y]es/[n]o/[a]bort:" "${print_name} " '' ''
				var=$(read_charf)
			fi
			case "${var:-y}" in [AaQq]|[$'\t\e ']*|*[Aa]bort|*[Aa]bort.${sglob}) 	echo abort; echo '[abort]' >&2; return 201;; [NnOo]) 	:;; *) 	false;; esac
		else 	false
		fi
	do 	unset fname new print_name
	done

	if [[ ! -e ${fname} ]]
	then 	[[ ${fname} = *.[PpMm][RrDd] ]] \
		&& printf '(new prompt file)\n' >&2 \
		|| printf '(new hist file)\n' >&2
	fi
	[[ ${fname} = *[!$IFS]* ]] && printf '%s\n' "$fname"
}

function unescape_raw_histf
{
	unescapef "$(sed -e $'s/\t[^\t]*\t"*/\\\\n/' -e 's/^"//' -e 's/"$/\\n/' -e 's/$/\\n/')";
}

#pick and print a session from hist file
function session_sub_printf
{
	typeset REPLY reply file time token string buff buff_end txt index skip sopt copt ok m n
	typeset regex="${regex%%${NL}*([$' \t'])}" regexb=;
	typeset -a SPIN_CHARS=("${SPIN_CHARS0[@]}");
	sopt= copt= ok= buff= buff_end=;
	[[ -s ${file:=$1} ]] || return; [[ $file = */* ]] || [[ ! -e "./$file" ]] || file="./$file";
	FILECHAT_OLD="$file";

	while ((skip)) || IFS= read -r
	do 	_spinf; skip= ;
		if [[ ${REPLY:0:128} = *([$' \t'])\#* ]] && ((OPTHH<3))
		then 	continue
		elif [[ ${REPLY:(${#REPLY}>128?${#REPLY}-128:0)} = *[Bb][Rr][Ee][Aa][Kk]*([$' \t']) ]]
		then
for ((m=1;m<2;++m))
do 	_spinf 	#grep session with user regex
			((skip)) && skip= ||
			if ((${regex:+1}))
			then 	if ((!ok))
				then 	sopt= ;
					[[ $regex = -?* ]] && sopt="${regex%% *}" regex="${regex#* }";
					((${#regexb})) || regexb="${regex//\"/\\\\\"}" regexb=${regexb//$'\t'/\\\\t};
					[[ "$regex" = "$regexb" ]] && regexb=;

					grep $sopt "${regex}" <<<" " >/dev/null  #test user syntax
					(($?<2)) || return 1; ((OPTK)) || copt='--color=always';

					_sysmsgf 'Regex': "\`\`${regex}''";
					if ! { grep -q $sopt "${regex}" "$file" 1>&2 2>/dev/null ||  #match in current file
						{ ((${#regexb})) && grep -q $sopt "${regexb}" "$file" 1>&2 2>/dev/null ;} ;}
						#! grep -q $sopt -e "$regex" < <(unescape_raw_histf <"$file");
					then
						#check other files
						grep -n -o $copt $sopt "${regex}" "${file%/*}"/*"${file##*.}" 1>&2 2>/dev/null ||
						((!${#regexb})) || grep -n -o $copt $sopt "${regexb}" "${file%/*}"/*"${file##*.}" 1>&2 2>/dev/null;
						_warmsgf 'Err:' "No match at \`${file/"$HOME"/"~"}'";
						buff= ; break 2;
					fi; ok=1;
				fi;

				txt=$( unescape_raw_histf <<<"${buff:-ERR}" );
				 grep $copt $sopt "${regex}" <<<"$txt" >&2 &&
				  printf '%s\n' '---' >&2 || buff= txt= ;
			else
				for ((n=0;n<12;++n))
				do 	_spinf
					IFS=$'\t' read -r time token string || break
					buff_end="${string:1: ${#string}-2}${buff_end:+$NL}${buff_end}"
				done < <(tac <<<"${buff}")
			fi

			((OPTHH>1 && OPTHH<=4)) && ((OPTV && ${#buff})) && break 2;  #IPC#
			((${#buff})) && {
			  if ((${#buff_end}))
			  then 	((${#buff_end}>640)) && ((index=${#buff_end}-640)) || index= ;
				printf -- '===\n%s%s\n---\n' "${index:+[..]}" "$(_unescapef "${buff_end:${index:-0}}")" | foldf >&2;
			  fi
			  ((OPTPRINT)) && break 2;

			  echo "${buff:0:19}" >&2  #print timestamp

			  if ((${regex:+1}))
			  then 	_sysmsgf "Correct session?" '[Y/n/l/p/r/a/?] ' ''
			  else 	_sysmsgf "Tail of the right session?" '[Y]es, [n]o, [l]ess, [p]rint, [r]egex, [a]bort, [?] ' ''
			  fi;
			  reply=$(read_charf);
			  case "$reply" in
				[]GgSsRr/-]|[$' \t']) _sysmsgf 'grep:' '<-opt> <regex> <enter>';
					_clr_ttystf;
					read -r -e -d $'\r' -i "${regex:-${reply//[!-]}}" regex </dev/tty;
					skip=1 ok= regexb= ;
					continue 2;
					;;
				[LlVv]|[Pp]) (( ${#txt} )) ||
					txt=$( unescape_raw_histf <<<"${buff:-err}" );

					case "$reply" in
					  [LlVv])  less <<<"${txt:-err}" >&2;;
					  [Pp]|*)  printf '\n\n%s\n---\n' "${txt:-err}" >&2;;
					esac;
					skip=1 m=0 buff_end= ;
					continue 1;
					;;
				[NnOo]|$'\e') ((${regex:+1})) && printf '%s\n\n' '---' >&2;
					false;
					;;
				[AaQq]) echo '[abort]' >&2;
					return 201;
					;;
				[Hh?\;:]) printf "\n${BWHITE}--- %s ---${NC}\n" "Session Picker" >&2;
					printf "  ${BWHITE}%-14s${NC} %s\n" \
						"[Y]es"   "Select this session" \
						"[n]o"    "Next older session" \
						"[l]ess"  "View full session in pager" \
						"[p]rint" "Print full session to stderr" \
						"[r]egex" "Filter sessions by grep regex" \
						"[a]bort" "Cancel selection" >&2;
					echo >&2;
					skip=1 m=0 buff_end= ;
					continue 1;;
				*) 	((${regex:+1})) && printf '%s\n' '---' >&2;
					break 2;
					;;
			esac
			}
done
			REPLY= reply= time= token= string= buff= buff_end= txt= index= m= n=
			continue
		fi
		buff="${REPLY}"${buff:+$'\n'}"${buff}"
	done < <( 	tac -- "$file" && {
			((OPTPRINT+OPTHH)) || _warmsgf '(end of hist file)' ;}
			echo BREAK;
		); _printbf ' '
	[[ -n ${buff} ]] && printf '%s\n' "$buff"
}

#copy session to another session file, print destination filename
function session_copyf
{
	typeset src dest buff

	((${#}==1)) && [[ "$1" = +([!\ ])[\ ]+([!\ ]) ]] && set -- $@  #filename with spaces

	_sysmsgf 'Source hist file: ' '' ''
	if ((${#}==1)) && [[ "$1" != [Cc]urrent && "$1" != . ]]
	then 	src=${FILECHAT}; echo "${src:-err}" >&2
	else 	src="$(session_globf "${@:1:1}" || session_name_choosef "${@:1:1}")"; echo "${src:-err}" >&2
		set -- "${@:2:1}"
	fi; case "$src" in [Aa]bort|[Cc]ancel|[Ee]xit|[Qq]uit|[$'\e\t ']*) 	echo '[abort]' >&2; return 201;; esac
	_sysmsgf 'Destination hist file: ' '' ''
	dest="$(session_globf "$@" || session_name_choosef "$@")"; echo "${dest:-err}" >&2
	dest="${dest:-$FILECHAT}"; case "$dest" in [Aa]bort|[Cc]ancel|[Ee]xit|[Qq]uit|[$'\e\t ']*) 	echo '[abort]' >&2; return 201;; esac

	buff=$(session_sub_printf "$src") && {
		if [[ -f "$dest" ]] &&
			[[ "$(tail -n "$(wc -l <<<"$buff")" -- "$dest")" = *"$buff" ]]
		then 	printf '%s\n' "$dest"; return 0;
		fi
		FILECHAT="${dest}" INSTRUCTION_OLD= INSTRUCTION= OPTRESUME= BREAK_SET= cmdf /break 2>/dev/null;
		FILECHAT="${dest}" _break_sessionf; _sysmsgf 'SESSION FORK';
		printf '%s\n' "$buff" >> "$dest" &&
		printf '%s\n' "$dest";
	}
}

#create or copy a session, search for and change to a session file.
function sessionf
{
	typeset name file optsession arg break regex msg title
	typeset -a args

	trap "trap '-' INT RETURN; _clr_dialogf; return 201 || exit 201" INT;
	trap "trap '-' INT RETURN" RETURN;

	name="${*}"; ((${#name}<1024)) || return
	trim_lrf "${name}" "*([$IFS])"
	name="$TRIM"
	[[ "${name}" = [/!]* ]] || return
	trim_lf "${name}" "?([/!])*([$IFS])"
	name="$TRIM"

	case "${name}" in
		#list files: /list [awe|pr|all|session]
		list*|ls*|sessionls*|session\ ls*|sls*|s\ ls*|\
		sessionlist*|session\ list*|slist*|s\ list*)
			typeset GLOBIGNORE="${FILETXT_DEF##*/}";  #ignore buffer md files
			GLOBIGNORE="${GLOBIGNORE%.*}*.${GLOBIGNORE##*.}";
			name="${name##?(session|s\ )*([$IFS])@(list|ls)*([$IFS])}"
			case "$name" in
				[Aa]wesome|[Aa]we)
					INSTRUCTION=/list awesomef;
					return 0;;  #e:210
				[Pp][Rr]|[Mm][Dd]|[Pp]rompt|[Pp]rompts)  #duplicates opt `-S .list` fun
					typeset SGLOB='[PpMm][RrDd]' EXT='pr' name= msg=Prompt;;
				[Aa]ll|[Ee]verything|[Aa]nything|+([./*?-]))
					typeset SGLOB='*' EXT='*' name= msg=All;;
				[Tt][Ss][Vv]|[Ss]ession|[Ss]essions)
					name= msg=Session;;
				*) 	msg=Session;;
			esac
			_cmdmsgf "Directory" "${CACHEDIR/"$HOME"/\~}";
			_cmdmsgf "$msg Files" 'list' $'\n\n';
			session_listf "$name";
			((OPTEXIT>1)) && exit;
			return 0;
			;;
		#fork current session to [dest_hist]: /fork
		fork*|f\ *)
			_cmdmsgf 'Session' 'fork'
			optsession=4 ;set -- "$*"
			set -- "${1##*([/!])@(fork|f)*([$IFS])}"
			set -- current "${1/\~\//"$HOME"\/}"
			;;
		#search for and copy session to tail: /sub [regex]
		sub*|grep*) 	set -- current current
			regex="${name##@(sub|grep)*([$IFS])}" optsession=3
			unset name
			;;
		#copy session from hist option: /copy
		copy*|cp\ *|c\ *)
			_cmdmsgf 'Session' 'copy'
			optsession=3
			set -- "${1##*([/!])@(copy|cp|c)*([$IFS])}" "${@:2}" #two args
			set -- "${@/\~\//"$HOME"\/}"
			;;
		#change to, or create a hist file session
		#break session: //
		[/!]*) 	if [[ "$name" != /[!/]*/* ]] || [[ "$name" = [/!]/*/* ]]
			then 	optsession=2 break=1
				name="${name##[/!]}"
			fi;;
	esac

	name="${name##@(session|sub|grep|[Ss])*([$IFS])}"
	name="${name/\~\//"$HOME"\/}"

	#del unused positional args
	args=("$@") ;set --
	for arg in "${args[@]}"
	do 	[[ ${arg:0:320} = *[!$IFS]* ]] && set -- "$@" "$arg"
	done

	#print hist option
	if ((OPTHH>1 && OPTHH<=4))
	then 	session_sub_fifof "$name"
		return
	#copy/fork session to destination
	elif ((optsession>2))
	then
		typeset dest

		if dest=$(session_copyf "$@")
		then
			case "${dest:-$2}" in "$FILECHAT"|[Cc]urrent|.)
			  cmdf -C;
			  ;;
			*) if ((optsession>3))
			   then  #command /fork
			    cmdf -C;
			    sessionf /session "${dest:-${2:-$FILECHAT}}" || return $?;
			  fi
			  ;;
			esac;
		else
			return $?;
			unset file;
		fi; dest=;
	#change to hist file
	else
		#set source session file
		if [[ -f $name ]]
		then 	file="$name"
		elif [[ $name = */* ]] ||
			! file=$(session_globf "$name")
		then
			file=$(session_name_choosef "${name}")
		fi

		case "$file" in
			[Cc]urrent|.) 	file="${FILECHAT}";;
			[Dd]efault|[Dd]ef)
			if [[ ${FILECHAT} = */* ]]
			then 	file="${FILECHAT%/*}/chatgpt.tsv";
			else 	file="chatgpt.tsv";
			fi
			name="chatgpt";;
			[Aa]bort|[Cc]ancel|[Ee]xit|[Qq]uit|[$'\e\t ']*) 	return 201;;
		esac
		[[ -f "$file" ]] && msg=change || msg=create
		((!MAIN_LOOP&&!OPTRESUME)) && break=1  #1st invocation
		_cmdmsgf 'Session' "$msg ${break:+ + session break}"

		#break session?
		if [[ -f "${file:-$FILECHAT}" ]]
		then
		    if ((OPTRESUME!=1)) && {  ((break)) || {
		        _sysmsgf 'Break session?' '[N/ys] ' ''
		        case "$(read_charf)" in [YySs]) 	:;; $'\e'|*) 	false ;;esac
		        } ;}
		    then  FILECHAT="${file:-$FILECHAT}" cmdf /break;
		          unset MAIN_LOOP HIST_LOOP TOTAL_OLD MAX_PREV;
		    else  #print snippet of tail session
		          [[ ${file:-$FILECHAT} = "$FILECHAT" ]] || ((OPTHH+OPTV+BREAK_SET+break)) ||
		            OPTPRINT=1 session_sub_printf "${file:-$FILECHAT}" >/dev/null
		    fi
		fi
	fi

	if [[ ${file:-$FILECHAT} = "$FILECHAT" ]]
	then 	msg=Current;
	else 	TOTAL_OLD= MAX_PREV= CKSUM_OLD= ;
		msg=Change;
	fi
       	FILECHAT="${file:-$FILECHAT}"; ckmarkf;
	_sysmsgf "History $(printf '%7s' "$msg"):" "${FILECHAT/"$HOME"/"~"}" $'\n\n';

	title=${FILECHAT##*/};
	set_titlef "${title%%.[Tt][Ss][Vv]}";

	((OPTEXIT>1)) && exit;
       	return 0
}

function session_sub_fifof
{
	if [[ -f "$*" ]]
	then 	FILECHAT_OLD="$*"
		session_sub_printf "${*}"
	else 	FILECHAT_OLD="$(session_globf "${*:-*}")" &&
		session_sub_printf "$FILECHAT_OLD"
	fi  >"$FILEFIFO"
	FILECHAT="$FILEFIFO"
}

function cleanupf
{
	typeset ret=$?
	typeset pid cache file now ts
	trap "trap '-' INT HUP QUIT TERM EXIT; printf '${NC}\nCleanup in progress (%d)! Press <CTRL-C> again to abort.\n' \"$$\" >&2;" INT;

	printf "${NC}" >&2;  #reset text colour
	((!ret)) || [[ ! -t 1 ]] || printf "\\n" >&2;
	SCRIPT_NAME=${TERM%%-*} set_titlef "";

	#flush entries not yet appended by the main loop
	((CHAT_ENV && (MTURN+OPTRESUME) )) &&
	[[ -n $HISTFILE ]] && [[ -n $BASH_VERSION ]] && history -a;

	((!${#PIDS[@]})) || {
	for pid in ${PIDS[@]}
       	do 	kill -- $pid 2>/dev/null;
       	done;
	wait ${PIDS[@]}  &>/dev/null
	};

	((!${#CACHE_FILES_RM[@]} || LEGACY_CACHE_NAMES)) || {
	shopt -s nullglob;

	#own files: renamed buffers, rotations (.2 .N .PID), request
	#bodies (.block.json), interrupted publish temps, and !tmp
	for cache in "${CACHE_FILES_RM[@]}"  "${FILE_DEF%.*}.$$".*  \
		"${FILESTREAM_DEF%.*}.$$".*  "${FILEFIFO_DEF%.*}.$$".*  \
		"${FILETXT_DEF%.*}.$$".*  "${FILEINW_DEF%.*}.$$".*  \
		"${CACHEDIR%/}"/*.tmp."$$"?(.*)
	do
		case "$cache" in  #exceptions 
		  #"${FILETXT_DEF%.*}".+([0-9])?(.+([0-9])).[Mm][Dd]) :;;  #md bypass exception clause  #XX#
		  *.[Tt][Ss][Vv]|*.[Pp][Rr]|*.[Tt][Xx][Tt]) continue 1;;  #never user sessions/prompts  #X#
		esac;

		[[ ! -f "$cache" ]] || rm -f -- "$cache";
	done;

	#orphans of dead instances (crash, kill -9)
	now=$(timef);

	for cache in "${CACHEDIR%/}"/*.tmp.+([0-9])?(.*)  "${FILELITELLM}".tmp  \
		"${FILE_DEF%.*}".+([0-9]).*  "${FILESTREAM_DEF%.*}".+([0-9]).*  \
		"${FILEFIFO_DEF%.*}".+([0-9]).*  "${FILETXT_DEF%.*}".+([0-9]).* \
		"${FILEINW_DEF%.*}".+([0-9]).*  "${CACHEDIR%/}"/*.[Tt][Ss][Vv]-e \
		"${HISTFILE:-${CACHEDIR%%/}/history_bash}"*-e
	do
		[[ -f "$cache" ]] || continue 1;
		file=${cache##*/} ts= pid= ;

		case "${cache##*/}" in  #exceptions 
		  "${FILELITELLM##*/}".tmp)  pid=4194306;;  #legacy, skip pid test, max 4194304
		  *.[Tt][Mm][Pp].*)  pid=${cache##*.[Tt][Mm][Pp].} pid=${pid%%[.-]*};;  #NAME.EXT.tmp.PID[.-]...
		  #"${FILETXT_DEF%.*}".+([0-9])?(.+([0-9])).[Mm][Dd]) :;;  #md bypass exception clause  #XX#
		  *.[Tt][Ss][Vv]|*.[Pp][Rr]|*.[Tt][Xx][Tt])  continue 1;;  #user files, e.g. chatgpt.2025.tsv  #X#
		  *)  pid=${cache##*/} pid=${pid#*.};;  #NAME.PID[.N|.block].EXT
		esac;
		pid=${pid%%.*};

		[[ $pid = +([0-9]) ]] || continue 1;
		kill -0 -- "$pid" 2>/dev/null && continue 1;

		ts=$(get_file_mtime "$cache") || continue 1;
		((ts>0 && now - ts > EXPIRY )) || continue 1;

		rm -f -- "$cache";
	done;

	shopt -u nullglob;
	}

	trap '-' INT HUP QUIT TERM EXIT;
	return $ret
}

#checksum checker
function ckpointf
{
	typeset instruction extra line old var key

	[[ -n $CKSUM_OLD ]] && ((!BREAK_SET || OPTRESUME)) || return 0;
	CKSUM=$(cksumf "$FILECHAT") || return 2;

	#hist file switch, rebase silently
	[[ ${CKSUM#*[0-9][[:space:]]} = "${CKSUM_OLD#*[0-9][[:space:]]}" ]] ||
	  { 	CKSUM_OLD=$CKSUM; return 0 ;}

	[[ $CKSUM != "${CKSUM_OLD:-$CKSUM}" ]] || return 0;

	case \ $*\  in 	*\ ed\ *) extra=", [e]dit";; esac;

	while _warmsgf $'\nErr: History file modified\a'
	Color200=${NC} _warmsgf 'Fork session?' "[Y]es, [n]o, [k]ill_tail, [l]ess, [h]ist${extra}, [i]gnore, [?] " ''
	do
		key=$(read_charf) || return 1; echo >&2;
		case "$key" in
			[Ee]) 	[[ -z $extra ]] || return 199;;
			[Q])  	return 202;;
			[AaNnOoq]|$'\e') ckmarkf || return 2; break;;
			[Hh]) _edf "$FILECHAT";;
			[IiGg])
				CKSUM_OLD= CKSUM= ;
				function cksumf { 	: ;};
				function ckpointf { 	: ;};
				break;;
			[KkMm])  #mask extraneous entries
				read -r old var <<<"$CKSUM_OLD";
				read -r line var <<<"$CKSUM";
				[[ $old = [0-9]* ]] &&
				((10#${line} - 10#${old} > 0)) &&
				line=$((10#${old} + 1)) &&
				sed -i -e "${line},\$ s/^/#/" "$FILECHAT" &&
				{ 	ckmarkf; break ;};;
			[LlVvPp])
				((${#HIST})) || typeset HIST=$(
				  MODMAX=$((MODMAX+4194304));
				  Q_TYPE="\\n${Q_TYPE}" A_TYPE="\\n${A_TYPE}" MOD= OLLAMA= \
				  TKN_PREV= MAX_PREV= OPTHH=1 set_histf 2>/dev/null;
				  printf '%s' "$HIST" );
				instruction="${INSTRUCTION:-${GINSTRUCTION_PERM:-${GINSTRUCTION:-${ANTHROPICAI:+${INSTRUCTION_OLD}}}}}"

				printf '\n%s\n\n%s[%s]\n\n%s [response]\n' \
				"$(unescapef "${HIST:-${instruction}}")" \
				"$(unescapef "${RESTART-$Q_TYPE}")" "${REPLY_CMD:-$REPLY}" \
				"$(unescapef "${START-$A_TYPE}")" |
				if (( (${#HIST}>0 ? ${#HIST} : ${#instruction})+${#REPLY} > COLUMNS*LINES ))
				then  less -S >&2 || less >&2;
				else  cat >&2;
				fi;;
			[?\/\;:])  #help snippet
				printf "\n${BWHITE}--- %s ---${NC}\n%s\n\n" \
					"History Modified" \
					"History file (TSV) changed externally (e.g. concurrent instance)." >&2;
				printf "  ${BWHITE}%-14s${NC} %s\n" \
					"[Y]es"        "Fork original session to tail and resume" \
					"[n]o"         "Accept changes and proceed" \
					"[k]ill_tail"  "Mask extraneous (appended) tail lines" \
					"[l]ess"       "View session cache state" \
					"[h]ist"       "Edit raw history file" \
					"[e]dit"       "Edit current prompt" \
					"[i]gnore"     "Disable checksum guard for session" >&2;
				echo >&2;;
			[Yy]|'') return 200;;
			#*) return 200;;
		esac;
	done;
}

function ckmarkf
{
	CKSUM_OLD=$(cksumf "${1:-$FILECHAT}");
}

#print checksum
function cksumf
{
	[[ -f "$1" ]] && wc -l -- "$@"
}

#ollama fun
function set_ollamaf
{
	function list_modelsf
	{
		if ((${#1}))
		then 	curl -\# -L "${OLLAMA_BASE_URL}/api/show" -d "{\"name\": \"$1\"}" -o "$FILE" &&
			{ jq . "$FILE" || ! _warmsgf 'Err' ;}; echo >&2;
			ollama show "$1" --modelfile  2>/dev/null;
		else 	{
			  printf '\nName\tFamily\tFormat\tParam\tQLvl\tSize\tModification\n'
			  curl -s -L "${OLLAMA_BASE_URL}/api/tags" -o "$FILE" &&
			  { jq -r '.models[]|.name?+"\t"+(.details.family)?+"\t"+(.details.format)?+"\t"+(.details.parameter_size)?+"\t"+(.details.quantization_level)?+"\t"+((.size/1000000)|tostring)?+"MB\t"+.modified_at?' "$FILE" || ! _warmsgf 'Err' ;}
			} | { 	column -t -s $'\t' 2>/dev/null || ! _warmsgf 'Err' ;}  #tsv
		fi
	}

	ENDPOINTS[0]="/api/generate" ENDPOINTS[5]="/api/embeddings" ENDPOINTS[6]="/api/chat";
	((${#OLLAMA_BASE_URL})) || OLLAMA_BASE_URL=${OPENAI_BASE_URL:-$OLLAMA_BASE_URL_DEF};
	((${#OPENAI_API_KEY})) || OPENAI_API_KEY=$PLACEHOLDER  #set placeholder as this field is required

	OLLAMA_BASE_URL=${OLLAMA_BASE_URL%%*([/$IFS])}; set_model_epnf "$MOD";
	_sysmsgf "OLLAMA URL / Endpoint:" "$OLLAMA_BASE_URL${ENDPOINTS[EPN]}";
}

#host url / endpoint
function set_localaif
{
	if [[ $OPENAI_BASE_URL = *[!$IFS]* ]] || ((OLLAMA))
	then
		BASE_URL=${OPENAI_BASE_URL%%*([/$IFS])};
		((LOCALAI)) &&
		function list_modelsf  #LocalAI only
		{
			if ((${#1}))
			then
				curl -\# -L "${BASE_URL}/models/available" -o "$FILE" &&
				{ jq ".[] | select(.name | contains(\"$1\"))" "$FILE" || ! _warmsgf 'Err' ;}
			else
				curl -\# -L ${FAIL} "${BASE_URL}/models/available" -o "$FILE" &&
				{ jq -r '.[]|.gallery.name+"@"+(.name//empty)' "$FILE" || ! _warmsgf 'Err' ;} ||
				! curl -\# -L "${BASE_URL}/models/" | jq .
				#bug# https://github.com/mudler/LocalAI/issues/2045
			fi
		}  #https://localai.io/models/
		set_model_epnf "$MOD";
		((${#OPENAI_BASE_URL})) && LOCALAI=1;
		((${#OPENAI_API_KEY})) || OPENAI_API_KEY=$PLACEHOLDER
		((!LOCALAI)) || _sysmsgf "HOST URL / Endpoint:" "${BASE_URL}${ENDPOINTS[EPN]}${ENDPOINTS[*]:+ [auto-select]}";
	else 	false;
	fi
}

#google ai
function set_googleaif
{
	GOOGLE_API_KEY=${GOOGLE_API_KEY:-${GEMINI_API_KEY:?Required}}
	((${#OPENAI_API_KEY})) || OPENAI_API_KEY=$PLACEHOLDER
	((${#GOOGLE_BASE_URL})) || GOOGLE_BASE_URL=${OPENAI_BASE_URL:-$GOOGLE_BASE_URL_DEF};
	((OPTC)) || OPTC=2;

	function list_modelsf
	{
		if [[ -z $* ]]
		then 	curl -\# ${FAIL} -L "$GOOGLE_BASE_URL/models?key=$GOOGLE_API_KEY" -o "$FILE"
		else 	curl -\# ${FAIL} -L "$GOOGLE_BASE_URL/models/${1}?key=$GOOGLE_API_KEY" -o "$FILE"
		fi && {
		if ((OPTL>1)) || [[ -n $1 ]]
		then 	jq . -- "$FILE";
		else 	jq -r '(.models|.[]?|.name|split("/")|.[1])//.' -- "$FILE" | tee -- "$FILEMODEL" && {
			  [[ ! -t 1 ]] || printf "${BWHITE}%s:${NC} %d\\n" "models" "$(wc -l <"$FILEMODEL")" >&2; };
		fi || cat -- "$FILE" ;};
	}
	function __promptf
	{
		typeset epn;
		epn='generateContent';
		((STREAM)) && epn='streamGenerateContent';
		if curl "$@" ${FAIL} -L "$GOOGLE_BASE_URL/models/$MOD:${epn}?key=$GOOGLE_API_KEY" \
			-H 'Content-Type: application/json' -X POST \
			-d "$BLOCK";  #grep '^ *"text":'
		then 	[[ \ $*\  = *\ -s\ * ]] || _clr_lineupf;
		else 	return $?;  #E#
		fi
	}
	function __tiktokenf
	{
		typeset epn block buff ret;
		((OPTV==97)) || set -- "$(escapef "$*")";  #IPC#

		epn="countTokens";
		block="{ \"contents\": [{ \"parts\":[{ \"text\": \"${*}\"}]}]}";
		if ((${#block}>32000))  #32KB
		then 	buff="${FILE%.*}.block.json";
			printf '%s\n' "$block" >"$buff";
			block="@${buff}";
		fi
		printf '%s\b' 'o' >&2;
		((!${#1})) ||
		  curl -fsS --connect-timeout 5 --max-time 16 -L "$GOOGLE_BASE_URL/models/$MOD:${epn}?key=$GOOGLE_API_KEY" \
			-H 'Content-Type: application/json' -X POST \
			-d "$block" | jq -er '.totalTokens//.tokenCount//empty';  #debug: --fail-with-body
		ret=$?; printf '%s\b' ' ' >&2;
		((!ret)) || _tiktokenf "$*";  #S#
	}
	function tiktokenf
	{
		if [[ -t 0 ]]
		then 	((!${#1})) || __tiktokenf "$*";
		else 	__tiktokenf "$(cat)";
		fi  #S#
	}
	function response_tknf
	{
		typeset var
		((STREAM)) && var='[-1]';

		jq -r ".${var} | .usageMetadata | (
		(.promptTokenCount//\"0\"),
		(.candidatesTokenCount//\"0\"),
		(.thoughtsTokenCount//\"0\"),
		\"1970-01-01\",
		\"0\",
		\"0\",
		(.cachedContentTokenCount//\"0\")
		)" "$@";
	}  #thinking tokens need not be deducted from candidatesTokenCount
	function fmt_ccf
	{
		typeset var ext role object
		[[ ${1:0:320} = *[!$IFS]* ]] || ((${#MEDIA[@]}+${#MEDIA_CMD[@]})) || return
		var= ext= role=;

		case "$2" in
			system) 	role=system; return 1;;
			assistant) 	role=model;;
			''|user|*) 	role=user;;
		esac;
		printf '{"role": "%s", "parts": [ ' "${role}";
		((${#1})) &&
		printf '{"text": "%s"}' "$1";
		for var in "${MEDIA[@]}" "${MEDIA_CMD[@]}"
		do
			if [[ ${var:0:320} != *[!$IFS]* ]]
			then 	continue;
			elif [[ -s $var ]]
			then 	ext=${var##*.}; ((${#ext}<7)) && ext=${ext/[Jj][Pp][Gg]/jpeg} || ext=;
				((${#1}+object)) && printf ',';
				printf '
  {
    "inlineData": {
      "mimeType":"%s/%s",
      "data": "%s"
    }
}' "$(if _is_audiof "$var"; then echo audio; elif _is_videof "$var"; then echo video; else echo image; fi)" "${ext:-jpeg}" "$(base64 <"$var" | tr -d $'\n')";
			object=1;
			elif is_linkf "$var"
			then 	_warmsgf 'GoogleAI: illegal URL --' "${var:0: COLUMNS-25}";
				continue;
			fi
		done;
		printf '%s\n'  ' ] }';
	}
}
#https://ai.google.dev/gemini-api/docs/models/gemini
#Top-P, Top-K, Temperature, Stop sequence, Max output length, Number of response candidates

#anthropic api
function set_anthropicf
{
	: "${ANTHROPIC_API_KEY:?Required}"
	((${#OPENAI_API_KEY})) || OPENAI_API_KEY=$PLACEHOLDER;
	((${#ANTHROPIC_BASE_URL})) || ANTHROPIC_BASE_URL=${OPENAI_BASE_URL:-$ANTHROPIC_BASE_URL_DEF};
	ENDPOINTS[0]="/complete" ENDPOINTS[6]="/messages" OPTA= OPTAA= ;
	if ((ANTHROPICAI)) && ((OPTCMPL || OPTC==1 || (${#EPN} && EPN==0) ))
	then 	[[ -n ${RESTART+1} ]] || RESTART='\n\nHuman: ';
		[[ -n ${START+1} ]] || START='\n\nAssistant:';
	fi;

	function __promptf
	{
		typeset var

		# 8192 output tokens
		[[ ${MOD##*[/]} = *claude-3[.-]5-sonnet* ]] && var="${var},max-tokens-3-5-sonnet-2024-07-15";
		[[ ${MOD##*[/]} = *claude-3[.-]7-sonnet* ]] && var="${var},output-128k-2025-02-19";
		# 1M token context window for Claude Sonnet 4 and Sonnet 4.5
		[[ ${MOD##*[/]} = *claude-sonnet-[4-9]* || ${MOD##*[/]} = *claude-opus-[5-9]* || ${MOD##*[/]} = *claude-opus-4-[6-9]* ]] && var="${var},context-1m-2025-08-07";  #T#

		# prompt caching
		#((ANTHROPICAI_CACHE_CONTROL_DISABLE>0)) || var="${var},prompt-caching-2024-07-31";  #General Availability

		#consolidate beta api parameters
		((${#var})) && set -- "$@" --header "anthropic-beta: ${var:1}";


		if curl "$@" ${FAIL} -L "${ANTHROPIC_BASE_URL}${ENDPOINTS[EPN]}" \
			--header "x-api-key: $ANTHROPIC_API_KEY" \
			--header "anthropic-version: 2026-10-21" \
			--header "content-type: application/json" \
			--data "$BLOCK";
		then 	[[ \ $*\  = *\ -s\ * ]] || _clr_lineupf;
		else 	return $?;  #E#
		fi
	}
	function __tiktokenf
	{
		typeset block buff ret;
		((OPTV==97)) || set -- "$(escapef "$*")";  #IPC#

		block="{ \"messages\": [ { \"content\": \"${*}\", \"role\": \"user\" } ], \"model\": \"${MOD:-err}\" }";

		if ((${#block}>32000))  #32KB
		then 	buff="${FILE%.*}.block.json";
			printf '%s\n' "$block" >"$buff";
			block="@${buff}";
		fi
		printf '%s\b' '•' >&2;
		((!${#1})) ||
		curl -fsS --connect-timeout 5 --max-time 16 -L "${ANTHROPIC_BASE_URL}/messages/count_tokens" \
		    -H "X-Api-Key: $ANTHROPIC_API_KEY" \
		    -H "anthropic-version: 2026-10-21" \
		    -H 'Content-Type: application/json' \
		    -d "$block" | jq -er '.input_tokens//empty';
		ret=$?; printf '%s\b' ' ' >&2;
		((!ret)) || _tiktokenf "$*";  #S#
		#-H "anthropic-beta: token-counting-2024-11-01"
	}
	function tiktokenf
	{
		if [[ -t 0 ]]
		then 	((!${#1})) || __tiktokenf "$*";
		else 	__tiktokenf "$(cat)";
		fi  #S#
	}
	function response_tknf
	{
		if ((STREAM))
		then
			jq -s -r '(map(select(.type == "message_start")) | last | .message.usage) as $s |
			(map(select(.type == "message_delta")) | last | .usage) as $d |
			($d.input_tokens // $s.input_tokens // 0),
			($d.output_tokens // $s.output_tokens // 0),
			($d.output_tokens_details.thinking_tokens // $s.output_tokens_details.thinking_tokens // 0),
			(try (now | strflocaltime("%Y-%m-%dT%H:%M:%S%Z")) catch "1970-01-01"), 0, 0,
			(($d.cache_read_input_tokens // $s.cache_read_input_tokens // 0)
			 + ($d.cache_creation_input_tokens // $s.cache_creation_input_tokens // 0))' "$@";
		else
			jq -r '(.usage.input_tokens // .message.usage.input_tokens // 0),
			(.usage.output_tokens // 0),
			(.usage.output_tokens_details.thinking_tokens // 0),
			(try (now | strflocaltime("%Y-%m-%dT%H:%M:%S%Z")) catch "1970-01-01"), 0, 0,
			((.usage.cache_read_input_tokens // 0) + (.usage.cache_creation_input_tokens // 0))' "$@";
		fi
	}
	function _list_modelsf
	{
		set -- "https://raw.githubusercontent.com/anthropics/anthropic-sdk-python/main/src/anthropic/types";

		{ curl -\# ${FAIL} -L "${1}/model.py" ||
		  curl -\# ${FAIL} -L "${1}/model_param.py";
		} | grep -oe '"[a-z0-9:.-]*"' | tr -d '"' |
		  sort | uniq | tee -- "$FILEMODEL";
	}
	function list_modelsf
	{
		if ((OPTL>1))
		then
			_list_modelsf && {
			[[ ! -t 1 ]] || printf "${BWHITE}%s:${NC} %d\\n" "models" "$(wc -l <"$FILEMODEL")" >&2 ;}
		elif ((${#1}))
		then
			curl -\# ${FAIL} -L "${ANTHROPIC_BASE_URL}/models/${1}" \
			-H "X-Api-Key: $ANTHROPIC_API_KEY" \
			-H "anthropic-version: 2026-10-21" \
			| jq . \
			|| _list_modelsf;
		else
			curl -\# ${FAIL} -L "${ANTHROPIC_BASE_URL}/models" \
			-H "X-Api-Key: $ANTHROPIC_API_KEY" \
			-H "anthropic-version: 2026-10-21" \
			| jq -r '.data[].id' | tee -- "$FILEMODEL" \
			|| ! { _list_modelsf || return ;} || return;
			[[ ! -t 1 ]] || printf "${BWHITE}%s:${NC} %d\\n" "models" "$(wc -l <"$FILEMODEL")" >&2;
		fi || ! _warmsgf 'Err';
	}
}
#rely on the `usage` property in the response for exact token counts
#https://github.com/anthropics/anthropic-sdk-python/blob/main/src/anthropic/_client.py

#xai's grok integration
function set_xaif
{
	: "${XAI_API_KEY:?Required}"
	OPENAI_API_KEY=${XAI_API_KEY:?Required};
	BASE_URL=${XAI_BASE_URL:-${OPENAI_BASE_URL:-$XAI_BASE_URL_DEF}};

	#more cache token hits, requires deterministic $UUID request headers
	((!${#UUID})) && command -v uuidgen >/dev/null 2>&1 && {
		UUID=$(
		uuidgen --sha1 --namespace @dns --name "${USER:-$(whoami)}@${HOSTNAME:-${HOST:-$(hostname)}}" ||
	        uuidgen --namespace @dns --name "${USER:-$(whoami)}@${HOSTNAME:-${HOST:-$(hostname)}}";
	); };
	((!${#UUID})) && command -v python3 >/dev/null 2>&1 && {
		UUID=$(python3 -c "import uuid; print(uuid.uuid5(uuid.NAMESPACE_DNS,'${USER:-$(whoami)}@${HOSTNAME:-${HOST:-$(hostname)}}'))");
	};

	function __tiktokenf
	{
		typeset block buff ret;
		((OPTV==97)) || set -- "$(escapef "$*")";  #IPC#

		block="{ \"text\": \"${*}\", \"model\": \"${MOD:-err}\" }";

		if ((${#block}>32000))  #32KB
		then 	buff="${FILE%.*}.block.json";
			printf '%s\n' "$block" >"$buff";
			block="@${buff}";
		fi
		printf '%s\b' '∅' >&2;  #↻, ∅, Ø
		((!${#1})) ||
		curl -fsS --connect-timeout 5 --max-time 16 -L "${BASE_URL}/tokenize-text" \
		    -H "Authorization: Bearer ${XAI_API_KEY:-$OPENAI_API_KEY}" \
		    -H 'Content-Type: application/json' \
		    -d "$block" | jq -er '.token_ids | length';
		ret=$?; printf '%s\b' ' ' >&2;
		((!ret)) || _tiktokenf "$*";  #S#
	}
	function tiktokenf
	{
		if [[ -t 0 ]]
		then 	((!${#1})) || __tiktokenf "$*";
		else 	__tiktokenf "$(cat)";
		fi  #S#
	}
}


#parse opts  #anchor# #IPC#  #BDIJQX@i  <- free
unset OPTMM OPTNN OPTMARG OPENAI MAIN_LOOP HIST_LOOP RESPONSES_API; STOPS=();
optstring="a:A:bcCdeEfFgGhHj:kK:lL:m:M:n:N:p:Pqr:R:s:S:t:ToOuUvVxwWyYzZ0123456789/,:.:-:"
while getopts "$optstring" opt
do
	case "$opt" in -)  #order matters: anthropic anthropic:ant, b:responses b:resp
		for opt in localai  localai:local-ai  localai:local \
google  google:goo  mistral  openai  groq  grok  grok:xai  anthropic \
anthropic:ant  openrouter  openrouter:open  deepseek deepseek:deep \
w:transcribe  w:stt  W:translate  z:tts  z:speech  Z:last  api-key  multimodal \
effort  effort:budget  effort:think  verbosity  verbosity:verb  no-verbosity \
b:responses b:resp   cache-enable cache-disable  min-p min-p:minp  repetition-penalty \
repetition-penalty:repeat-penalty repetition-penalty:repetition repetition-penalty:repeat  \
vision  audio  markdown  markdown:md  no-markdown  no-markdown:no-md  fold \
fold:wrap  no-fold  no-fold:no-wrap  j:seed  keep-alive  keep-alive:ka \
M:max-tokens  M:max  N:mod-max  N:modmax  a:presence-penalty \
a:presence  a:pre  A:frequency-penalty  A:frequency  A:freq \
c:chat  C:resume  C:continue  text-chat  d:text  e:edit \
E:exit  f:no-conf  g:stream  G:no-stream  h:help  H:hist  'k:no-colo*' \
K:top-k  K:topk  l:list-models  L:log  m:model  m:mod  n:results  o:clipboard \
o:clip  O:ollama  P:print  p:topp  p:top-p  q:insert  r:restart-sequence \
r:restart-seq  r:restart  R:start-sequence  R:start-seq  R:start  s:stop \
S:instruction  t:temperature  t:temp  T:tiktoken  u:multiline  u:multi \
U:cat  x:editor  X:media  y:tik  Y:no-tik  version  info  time  no-time \
date  no-date  format  voice  awesome-zh  awesome  source  no-truncation  tmp
		do
			name="${opt##*:}"  name="${name/[_-]/[_-]}"
			opt="${opt%%:*}"
			case "$OPTARG" in $name*) 	break;; esac
		done

		case "$OPTARG" in
			$name|$name=)
				if [[ $optstring = *"$opt":* ]] ||
					[[ :repetition-penalty:min-p:effort:format:voice:verbosity: = *:"$opt":* ]]
				then
					if ((OPTIND > $#))
					then 	_warmsgf "Missing option argument:" "--${OPTARG%%=*}"
						exit 2
					fi;
					OPTARG="${@:$OPTIND:1}"
					OPTIND=$((OPTIND+1))
				fi;;
			$name=*)
				OPTARG="${OPTARG##$name=}"
				;;
			[0-9]*)  #max resp tkns option
				OPTARG="$OPTMM-$OPTARG" opt=M
				;;
			*) 	_warmsgf "Unknown option:" "--$OPTARG"
				exit 2;;
		esac; unset name;;
	esac
	((${#OPTARG})) && fix_dotf OPTARG

	case "$opt" in
		[0-9/-]) 	OPTMM="$OPTMM$opt";;
		M) 	OPTMM="$OPTARG";;
		N) 	if [[ $OPTARG = NN* ]]
			then 	#update provider and litellm model specs
				[[ $OPTARG = NNN* ]] && MODEL_SPECS_DISABLE=0 \
				|| MODEL_SPECS_DISABLE=-1;
				LITELLM_MODEL_SPECS_DISABLE=-1;
				[[ -f $FILELITELLM ]] \
				&& mv -fv -- "${FILELITELLM}" "${FILELITELLM%.*}.old.${FILELITELLM##*.}" >&2;
			elif [[ $OPTARG = N ]]
			then 	#force use of provider and litellm model specs
				MODEL_SPECS_DISABLE=-1;
				LITELLM_MODEL_SPECS_DISABLE=0;
			elif [[ $OPTARG = n ]]
			then 	#disable use of model specs
				MODEL_SPECS_DISABLE=1;
				LITELLM_MODEL_SPECS_DISABLE=1;
			elif [[ $OPTARG = *[!0-9\ ]* ]]
			then 	OPTMM="$OPTARG";
			else 	OPTNN="$OPTARG";
			fi;;
		a) 	OPTA="$OPTARG";;
		api-key) if [[ $OPTARG != api-key ]]
			then 	OPENAI_API_KEY="$OPTARG";
			else 	OPENAI_API_KEY=${@: OPTIND:1}; ((++OPTIND));
			fi;;
		A) 	OPTAA="$OPTARG";;
		b)  #responses api
			((EPN==12)) && OPTC=2;
			EPN=12 RESPONSES_API=1 OPTCMPL= ;;
		cache-enable)
			ANTHROPICAI_CACHE_CONTROL_DISABLE=0;;
		cache-disable)  # Anthropic cache control (5min cache)
			ANTHROPICAI_CACHE_CONTROL_DISABLE=1;;
		c) 	((++OPTC));;
		C) 	((++OPTRESUME));;
		text-chat) OPTC=1 OPTCMPL=1 RESPONSES_API= ;
			((EPN==12)) && EPN= ;;
		d) 	((OPTCMPL)) && OPTCMPL=1 || OPTCMPL=-1; RESPONSES_API= ;
			((EPN==12)) && EPN= ;;  #-1: single-turn, 1: multi-turn
		effort) case "$OPTARG" in -[!0-9]*) 	OPTARG= ;; esac;
			REASON_EFFORT=${OPTARG:?--effort/--think requires mode/tokens};;
		e) 	((++OPTE));;
		E) 	((++OPTEXIT));;
		f$OPTF) unset EPN MOD MOD_CHAT MOD_AUDIO MOD_SPEECH MOD_SPEECH_GROQ SPEECH_GROQ MOD_RESPONSES RESPONSES_API MODMAX INSTRUCTION OPTZ_VOICE OPTZ_VOICE_GROQ OPTZ_SPEED OPTZ_FMT OPTC OPTLOG USRLOG OPTRESUME OPTCMPL OPTTIKTOKEN OPTTIK OPTTIK_ENC OPTYY OPTFF OPTK OPTKK OPT_KEEPALIVE OPTHH OPTINFO OPTL OPTMARG OPTMM OPTNN OPTMAX OPTA OPTAA OPTN OPTP OPTT OPTTW OPTV OPTVV OPTW OPTWW OPTZ OPTZZ OPTSTOP OPTCLIP CATPR OPTCTRD OPTMD Q_TYPE A_TYPE RESTART START STOPS OPTSUFFIX SUFFIX CHATGPTRC REC_CMD PLAY_CMD CLIP_CMD STREAM MEDIA MEDIA_CMD MD_CMD OPTE OPTEXIT BASE_URL OLLAMA MISTRALAI LOCALAI GROQAI ANTHROPICAI OPENROUTER XAI GOOGLEAI GPTCHATKEY READLINEOPT MULTIMODAL OPTFOLD HISTSIZE HISTFILESIZE WAPPEND NO_DIALOG NO_OPTMD_AUTO WHISPER_GROQ WHISPER_MISTRAL INST_TIME REASON_EFFORT VERBOSITY TRUNCATION_DISABLE CACHEDIR OPTTMP OPTZ_MAX OPTSEED MISTRALAI_REASONING_CONTROL_DISABLE XAI_GUIDELINES_OPT ANTHROPICAI_CACHE_CONTROL_DISABLE ANTHROPICAI_CACHE_CONTROL_TTL XAI_GUIDELINES_DISABLE LITELLM_MODEL_SPECS_DISABLE MODEL_SPECS_DISABLE DEEPSEEK MOD_DEEPSEEK MOD_AUDIO_MISTRAL INSTRUCTION_CHAT OPT_MINP OPT_REPEAT EXPIRY LEGACY_CACHE_NAMES;
			unset MOD_LOCALAI MOD_OLLAMA MOD_MISTRAL MOD_GOOGLE MOD_GROQ MOD_AUDIO_GROQ MOD_ANTHROPIC MOD_OPENROUTER MOD_XAI;
			unset OPENAI_MODEL LOCALAI_MODEL OLLAMA_MODEL GEMINI_MODEL MISTRAL_MODEL GROQ_MODEL ANTHROPIC_MODEL OPENROUTER_MODEL XAI_MODEL DEEPSEEK_MODEL;
			unset RED BRED YELLOW BYELLOW PURPLE BPURPLE ON_PURPLE CYAN BCYAN WHITE BWHITE INV ALERT BOLD NC;
			unset Color1 Color2 Color3 Color4 Color5 Color6 Color7 Color8 Color9 Color10 Color11 Color12 Color200 Inv Alert Bold Nc;
			OPTF=1 OPTIND=1 OPTARG= ;
			. "${BASH_SOURCE[0]:-$0}" "$@";
			exit;;
		F) 	((++OPTFF));;
		fold) 	OPTFOLD=1;;
		no-fold) 	unset OPTFOLD;;
		g) 	STREAM=1;;
		G) 	unset STREAM;;
		h) 	printf '%s\n' "$REPLY" "$HELP"
			exit;;
		H) 	((++OPTHH));;
		P) 	((OPTHH)) && ((++OPTHH)) || OPTHH=2;;
		verbosity) 	VERBOSITY=${OPTARG:-medium};;
		no-verbosity) 	VERBOSITY=;;
		info) 	OPTINFO=1 OPTL=1;;
		keep-alive)
			if [[ $OPTARG != @(keep-alive|ka) ]]
			then 	OPT_KEEPALIVE=$OPTARG;
			elif { (( ${@: OPTIND:1} )) ;} 2>/dev/null
			then 	OPT_KEEPALIVE=${@: OPTIND:1}; ((++OPTIND));
			fi;;
		k) 	OPTK=1;;
		K) 	OPTKK="$OPTARG";;
		l) 	((++OPTL));;
		L) 	OPTLOG=1
			if [[ -d "$OPTARG" ]]
			then 	USRLOG="${OPTARG%%/}/${USRLOG##*/}"
			else 	USRLOG="${OPTARG:-${USRLOG}}"
			fi
			USRLOG="${USRLOG/\~\//"$HOME"\/}"
			_sysmsgf 'Log File' "\`${USRLOG/"$HOME"/"~"}\`";;
		m) 	OPTMARG="${OPTARG:-$MOD}" MOD="$OPTMARG";;
		markdown) 	((++OPTMD));
			if [[ $OPTARG != @(markdown|md) ]]
			then 	MD_CMD=$OPTARG;
			elif var=${@: OPTIND:1}
				case "$var" in
					[.,!-]*|'') 	! :;;
					*) 	command -v "${var%% *}" &>/dev/null;;
				esac
			then 	MD_CMD=${@: OPTIND:1}; ((++OPTIND));
			fi; unset var;;
		no-markdown) 	OPTMD=0;;
		audio) 	MULTIMODAL=2;
			((EPN==12)) || EPN=6 RESPONSES_API= ;;
		multimodal|vision)
			MULTIMODAL=1;
			((EPN==12)) || EPN=6 RESPONSES_API= ;;
		n) 	[[ $OPTARG = *[!0-9\ ]* ]] && OPTMM="$OPTARG" ||  #compat with -Nill option
			OPTN="$OPTARG" ;;
		o) 	OPTCLIP=1;;
		O) 	OLLAMA=1 GOOGLEAI= MISTRALAI= GROQAI= ANTHROPICAI= OPENROUTER= XAI= DEEPSEEK= ;;
		google) GOOGLEAI=1 OLLAMA= MISTRALAI= GROQAI= ANTHROPICAI= OPENROUTER= XAI= DEEPSEEK= ;;
		mistral) MISTRALAI=1 OLLAMA= GOOGLEAI= GROQAI= ANTHROPICAI= OPENROUTER= XAI= DEEPSEEK= ;;
		localai) LOCALAI=1;;
		openai) GOOGLEAI= OLLAMA= MISTRALAI= GROQAI= ANTHROPICAI= OPENROUTER= XAI= DEEPSEEK= ;;
		groq) 	GROQAI=1 GOOGLEAI= OLLAMA= MISTRALAI= ANTHROPICAI= OPENROUTER= XAI= DEEPSEEK= ;;
		grok) 	XAI=1 GROQAI= GOOGLEAI= OLLAMA= MISTRALAI= ANTHROPICAI= OPENROUTER= DEEPSEEK= ;;
		anthropic) ANTHROPICAI=1 GROQAI= GOOGLEAI= OLLAMA= MISTRALAI= OPENROUTER= XAI= DEEPSEEK= ;;
		openrouter) OPENROUTER=1 ANTHROPICAI= GROQAI= GOOGLEAI= OLLAMA= MISTRALAI= XAI= DEEPSEEK= ;;
		deepseek) DEEPSEEK=1 OPENROUTER= ANTHROPICAI= GROQAI= GOOGLEAI= OLLAMA= MISTRALAI= XAI= ;;
		p) 	OPTP="$OPTARG";;
		q) 	((++OPTSUFFIX)); EPN=0 RESPONSES_API= ;;
		r) 	RESTART="$OPTARG";;
		R) 	START="$OPTARG";;
		j) 	OPTSEED=$OPTARG;;
		s) 	STOPS=("$OPTARG" "${STOPS[@]}");;
		awesome-zh) INSTRUCTION=%$INSTRUCTION;;
		awesome) INSTRUCTION=/$INSTRUCTION;;
		S|.|,)  INSTRUCTION="${opt##S}$OPTARG";
			OPTSSARG="$OPTARG";;
		tmp) 	((OPTTMP++));;
		time|date) 	INST_TIME=1;;
		no-time|no-date) 	INST_TIME=-1;;
		source) ((OPTV)) || echo '[source]' >&2;
			OPTF=1 OPTIND=1 OPTARG= OPTV=;
			unset HISTFILE;
			return || exit;;
		t) 	OPTT="$OPTARG" OPTTARG="$OPTARG";;
		T) 	((++OPTTIKTOKEN));;
		u) 	((OPTCTRD)) && unset OPTCTRD || OPTCTRD=1; CATPR=;
			cmdmsgf 'Prompter <Ctrl-D>' $(_onoff $OPTCTRD);;
		U) 	CATPR=1 OPTCTRD=;;
		v) 	((++OPTV));;
		V) 	((++OPTVV));;  #debug
		version) [[ -t 1 ]] && hellof >&2;
			while read; do 	[[ $REPLY = \#\ v* ]] || continue; printf '%s\n' "$REPLY"; exit; done <"${BASH_SOURCE[0]:-$0}";;
		x) 	((OPTX)) && OPTX=2 || OPTX=1;;
		w) 	((++OPTW)); WSKIP=1;;
		W) 	((++OPTW)); ((++OPTWW)); WSKIP=1;;
		y) 	OPTTIK=1;;
		Y) 	OPTTIK= OPTYY=1;;
		format) OPTZ_FMT=$OPTARG;;
		voice)  OPTZ_VOICE=$OPTARG OPTZ_VOICE_GROQ=$OPTARG;;
		no-truncation) TRUNCATION_DISABLE=1;;
		z) 	OPTZ=1;;
		Z) 	((++OPTZZ));;
		min-p) 	OPT_MINP=$OPTARG;;
		repetition-penalty)
			OPT_REPEAT=$OPTARG;;
		\?) 	exit 1;;
	esac; OPTARG= ;
done
shift $((OPTIND -1))
unset LANGW MTURN CHAT_ENV CMD_ENV SKIP PSKIP XSKIP EDIT INDEX BAD_RES REPLY REPLY_CMD REPLY_CMD_DUMP REPLY_TRANS REGEX SGLOB EXT PIDS NO_CLR WARGS ZARGS WCONTEXT MEDIA MEDIA_CMD MEDIA_IND MEDIA_CMD_IND SMALLEST DUMP PREPEND BREAK_SET SKIP_SH_HIST OK_DIALOG DIALOG_CLR OPT_SLES RET MOD_REASON MOD_THINK OPTT_REASON OPTA_REASON OPTAA_REASON OPTMAX_REASON STURN LINK_CACHE LINK_CACHE_BAD HARGS GINSTRUCTION_PERM INSTRUCTION_RESET MD_AUTO TRAP_WEDIT TRAP_EDIT EPN_OLD ANS_OLD NC RESPONSES_AUTO OPTC_OLD OPTCMPL_OLD OPTA_AUTO NO_SH_ECHO CKSUM CKSUM_OLD OPTW_FMT regex init buff var arr tkn n s
typeset -a PIDS MEDIA MEDIA_CMD MEDIA_IND MEDIA_CMD_IND WARGS ZARGS CACHE_FILES_RM arr
CACHE_FILES_RM=( );

set -o ${READLINEOPT:-emacs};  #required, hopefully overruled by user ~/.inputrc
bind 'set enable-bracketed-paste on';  #requires "read -e -d $'\r'" hack
bind -x '"\C-x\C-e": "_edit_no_execf"';
bind '"\C-j": "\C-v\C-j"';  #add newline with Ctrl-J
[[ $BASH_VERSION = [5-9]* ]] || ((OPTV)) || _warmsgf 'Warning:' 'Bash 5+ recommended';

[[ -t 1 ]] || OPTK=1 ;((OPTK)) || {
  #map colours
  : "${RED:=${Color1:=${Red}}}"       "${BRED:=${Color2:=${BRed}}}"  #warning / error
  : "${YELLOW:=${Color3:=${Bold}}}"   "${BYELLOW:=${Color4}}"  #response
  : "${PURPLE:=${Color5:=${Purple}}}" "${BPURPLE:=${Color6:=${BPurple}}}" "${ON_PURPLE:=${Color7:=${On_Purple}}}"  #whisper
  : "${CYAN:=${Color8:=${Cyan}}}"     "${BCYAN:=${Color9:=${BCyan}}}"  "${ON_CYAN:=${Color12:=${On_Cyan}}}"  #user, Color12 needs adding to all themes
  : "${WHITE:=${Color10}}"            "${BWHITE:=${Color11:=${Bold}}}"  #system
  : "${INV:=${Inv}}" "${ALERT:=${Alert}}" "${BOLD:=${Bold}}" "${NC:=${Nc}}"
  JQCOL="\
  def red:     \"${RED//\\e/\\u001b}\";     \
  def yellow:  \"${YELLOW//\\e/\\u001b}\";  \
  def byellow: \"${BYELLOW//\\e/\\u001b}\"; \
  def bpurple: \"${BPURPLE//\\e/\\u001b}\"; \
  def reset:   \"${NC//\\e/\\u001b}\";"
}
JQCOLNULL="\
def red:     null; \
def yellow:  null; \
def byellow: null; \
def bpurple: null; \
def reset:   null;"

# Signal resolvers - shim layer
# As the codebase grew organically, signal transduction avoids unwarranted
# refactoring of entire feature sets and keeps documentation steady.

##((OPTCMPL<0)) && ((OPTC==1)) && ((!OPTEXIT)) && OPTEXIT=1;  #-dc text chat single-turn; -ddc, -dcc multi-turn
((OPTC==1)) && OPTC=2;  #option -c now defaults to native chat completions!  2025-12-21
((OPTCMPL)) && ((OPTC)) && OPTCMPL= OPTC=1;  #opt -c old, chat mode of text completions

if ((OPTCMPL<0))
then 	OPTCMPL=;  #single-turn text completions -d option
	#bug: input whitespace trimming is not blocked with single -d!
	#note: text completions is deprecated by OpenAI
	#workaround: emulate options -ddEE
	OPTCMPL=1 OPTEXIT=2 HISTFILE= ;
elif ((!(OPTCMPL+OPTC+RESPONSES_API+OPTZZ+OPTL+OPTTIKTOKEN+OPTFF+OPTSUFFIX) ))
then 	OPTT=${OPTT-0.8} STURN=1;  #single-turn chat completions demo
fi

((OPTL+OPTZZ)) && unset OPTX
((OPTZ && OPTW)) && unset OPTX
((OPTCLIP)) && set_clipcmdf
((OPTW+OPTWW)) && ((!(OPTL+OPTFF+OPTHH+OPTZZ+OPTTIKTOKEN) )) && set_reccmdf
((OPTZ)) && set_playcmdf
((OPTC)) || OPTT="${OPTT-0}"  #!#temp *should* be set
((OPTCMPL)) && unset OPTC  #opt -d pure text completions, no auto-set instructions
((!OPTC)) && ((OPTRESUME>1)) && OPTCMPL=${OPTCMPL:-$OPTRESUME}  #1# txt cmpls cont
((OPTCMPL)) && ((!OPTRESUME)) && OPTCMPL=2  #2# txt cmpls new
((OPTC+OPTCMPL || OPTRESUME>1)) && MTURN=1  #multi-turn, interactive
((OPTSUFFIX)) && ((OPTC)) && { ((OPTC>1)) || { [[ -n ${RESTART+1} ]] || RESTART=; [[ -n ${START+1} ]] || START= ;}; OPTC=1; };  #-qqc and -qqcc  #weyrd combo#
((OPTSUFFIX>1)) && MTURN=1 OPTSUFFIX=1      #multi-turn -q insert mode
((OPTCTRD)) || unset OPTCTRD  #(un)set <ctrl-d> prompter flush [bash]


#map models
if [[ -n $OPTMARG ]]
then 	#default models for functions
	((OPTW && !(OPTC+MTURN+OPTCMPL+OPTSUFFIX) )) && MOD_AUDIO=$OPTMARG
	((OPTZ && !OPTW && !(OPTC+MTURN+OPTCMPL+OPTSUFFIX) )) && MOD_SPEECH=$OPTMARG
	case "$MOD" in moderation|oderation) 	MOD="omni-moderation-latest";; esac;
	case "$MOD" in *moderation*)
		OPTEMBED=1;
		unset OPTC OPTW OPTWW OPTZ MTURN OPTRESUME OPTCMPL RESPONSES_API;;
	esac;
else
	if ((OLLAMA))
	then 	MOD=$MOD_OLLAMA
	elif ((GOOGLEAI))
	then 	MOD=$MOD_GOOGLE
	elif ((MISTRALAI)) || [[ $OPENAI_BASE_URL = *mistral* ]]
	then 	MOD=$MOD_MISTRAL
		((WHISPER_MISTRAL >= 0)) && MOD_AUDIO=$MOD_AUDIO_MISTRAL
	elif ((GROQAI))
	then 	MOD=$MOD_GROQ
		((WHISPER_GROQ >= 0)) && MOD_AUDIO=$MOD_AUDIO_GROQ
		((SPEECH_GROQ >= 0)) && MOD_SPEECH=$MOD_SPEECH_GROQ
	elif ((XAI))
	then 	MOD=$MOD_XAI
	elif ((ANTHROPICAI))
	then 	MOD=$MOD_ANTHROPIC
	elif ((LOCALAI))
	then 	MOD=$MOD_LOCALAI
	elif ((OPENROUTER))
	then 	MOD=$MOD_OPENROUTER
	elif ((DEEPSEEK))
	then 	MOD=$MOD_DEEPSEEK
	elif ((!OPTCMPL))
	then    if ((OPTC>1)) ||  #chat / single-turn
		(( (RESPONSES_API || STURN) && !(OPTW+OPTZ) ))
		then 	MOD=$MOD_CHAT
		elif ((OPTW)) && ((!MTURN))  #whisper endpoint
		then 	((GROQAI)) && MOD_AUDIO=$MOD_AUDIO_GROQ
			((MISTRALAI)) && MOD_AUDIO=$MOD_AUDIO_MISTRAL
			MOD=$MOD_AUDIO
		elif ((OPTZ)) && ((!MTURN))  #speech endpoint
		then 	((GROQAI)) && MOD_SPEECH=$MOD_SPEECH_GROQ
			MOD=$MOD_SPEECH
		fi
	fi
fi

#monolithic provider integration
#google integration
if ((GOOGLEAI))
then 	set_googleaif;
	GOOGLEAI=1;
	unset OPTTIK OLLAMA MISTRALAI GROQAI ANTHROPICAI OPENROUTER XAI DEEPSEEK;
elif 	unset GOOGLEAI;

	#groq integration
	((GROQAI))
then
	BASE_URL=${GROQ_BASE_URL:-${OPENAI_BASE_URL:-$GROQ_BASE_URL_DEF}};
	OPENAI_API_KEY=${GROQ_API_KEY:?Required}
	GROQAI=1;
	((OPTC==1 || OPTCMPL)) && OPTC=2;
	ENDPOINTS[0]=${ENDPOINTS[6]};
	unset OLLAMA GOOGLEAI MISTRALAI ANTHROPICAI OPENROUTER XAI DEEPSEEK;
elif 	unset GROQAI;
	#https://console.groq.com/docs/api-reference

	#grok integration
	((XAI))
then 	set_xaif;
	XAI=1;
	unset OLLAMA GOOGLEAI MISTRALAI ANTHROPICAI OPENROUTER GROQAI DEEPSEEK;
elif 	unset XAI;
	#https://docs.x.ai/api

	#anthropic integration
	((ANTHROPICAI))
then 	set_anthropicf;
	ANTHROPICAI=1;
	unset OLLAMA GOOGLEAI MISTRALAI GROQAI OPENROUTER XAI DEEPSEEK;
elif 	unset ANTHROPICAI;

	#mistral ai api
	((MISTRALAI))
then 	OPENAI_API_KEY=${MISTRAL_API_KEY:?Required};
	BASE_URL=${MISTRAL_BASE_URL:-${OPENAI_BASE_URL:-$MISTRAL_BASE_URL_DEF}};

	if [[ $MOD = *code* ]]
	then 	ENDPOINTS[0]="/fim/completions"
		((OPTSUFFIX)) && ((OPTC)) && OPTC=1;
	else 	OPTSUFFIX= OPTCMPL= OPTC=2;
	fi;
	MISTRALAI=1;
	unset LOCALAI OLLAMA GOOGLEAI GROQAI ANTHROPICAI OPENROUTER XAI DEEPSEEK;
elif 	unset MISTRALAI;

	#deepseek
	((DEEPSEEK))
then 	OPENAI_API_KEY=${DEEPSEEK_API_KEY:?Required};
	BASE_URL=${DEEPSEEK_BASE_URL:-${OPENAI_BASE_URL:-$DEEPSEEK_BASE_URL_DEF}};

	function list_modelsf
	{
		curl -\# ${FAIL} -L "https://api.deepseek.com/models" -H "Authorization: Bearer $DEEPSEEK_API_KEY" |
		jq -r '.data[].id' | tee -- "$FILEMODEL" || ! _warmsgf 'Err' || return;
		[[ ! -t 1 ]] || printf "${BWHITE}%s:${NC} %d\\n" "models" "$(wc -l <"$FILEMODEL")" >&2;
	}
	#note: deepseek ships a token counter (zip though):
	#https://api-docs.deepseek.com/quick_start/token_usage

	DEEPSEEK=1;
	unset LOCALAI OLLAMA GOOGLEAI GROQAI ANTHROPICAI MISTRALAI OPENROUTER XAI;
	#Unsupported：temperature、top_p、presence_penalty、frequency_penalty、logprobs (err)、top_logprobs  (err).
elif 	unset DEEPSEEK;

	#openrouter api
	((OPENROUTER))
then 	OPENAI_API_KEY=${OPENROUTER_API_KEY:?Required};
	BASE_URL=${OPENROUTER_BASE_URL:-${OPENAI_BASE_URL:-$OPENROUTER_BASE_URL_DEF}};

	function list_modelsf
	{
		curl -\# ${FAIL} -L "${BASE_URL}${ENDPOINTS[11]}" \
			-H "Authorization: Bearer $OPENAI_API_KEY" -o "$FILE" &&

		if [[ -n $1 ]]
		then  	jq ".data[]|select(.id == \"${1}\")"  "$FILE" || ! _warmsgf 'Err';
		else 	jq -r '.data[].id' "$FILE" | sort | tee -- "$FILEMODEL" || ! _warmsgf 'Err' || return;
			[[ ! -t 1 ]] || printf "${BWHITE}%s:${NC} %d\\n" "models" "$(wc -l <"$FILEMODEL")" >&2;
		fi;
		#?output_modalities=all
	}
	OPENROUTER=1;
	unset LOCALAI OLLAMA GOOGLEAI GROQAI ANTHROPICAI MISTRALAI XAI DEEPSEEK;
elif 	unset OPENROUTER;

	#ollama integration
	((OLLAMA)) ||
	[[ "${OPENAI_BASE_URL}" = *localhost:11434* ]]
then 	set_ollamaf;
	OLLAMA=1;
	unset GOOGLEAI MISTRALAI GROQAI ANTHROPICAI OPENROUTER XAI DEEPSEEK;
elif  	unset OLLAMA

	#custom host / localai
	((LOCALAI)) ||
	[[ "${OPENAI_URL_PATH}${OPENAI_BASE_URL}" = *[!$IFS]* && OLLAMA -eq 0 ]]
then
	[[ ${OPENAI_URL_PATH} = *[!$IFS]* ]] && OPENAI_BASE_URL=$OPENAI_URL_PATH ENDPOINTS=();  #endpoint auto select
	[[ ${OPENAI_BASE_URL} = *[!$IFS]* ]] || OPENAI_BASE_URL=;
	((${#OPENAI_BASE_URL})) || OPENAI_BASE_URL=$LOCALAI_BASE_URL_DEF;
	set_localaif;
	LOCALAI=1 OPENAI=1;
	unset GOOGLEAI MISTRALAI GROQAI ANTHROPICAI OPENROUTER XAI DEEPSEEK OLLAMA;
else 	unset OPENAI_URL_PATH;

	#openai (default)
	OPENAI=1;
fi

OPENAI_API_KEY="${OPENAI_API_KEY:-${OPENAI_KEY:-${OPENAI_API_KEY:?Required}}}"


pick_modelf "$MOD"
#``model endpoint'' and ``model capacity''
[[ -n $EPN ]] ||
  if ((MULTIMODAL)) || [[ $MULTIMODAL = "0" ]]  #keep user setting
  then 	MULTIMODAL= set_model_epnf "$MOD";
  else 	set_model_epnf "$MOD";
  fi
((OPTFF+OPTHH+OPTZZ+OPTL+OPTTIKTOKEN+OPTINFO)) ||
((MODMAX)) || [[ -n $OPTNN ]] || model_capf "$MOD";

#update maximum response to reasonable defaults
if [[ $OPTMAX = $OPTMAX_DEF ]]
then 	(( OPTMAX_DEF = ( OPTMAX_DEF > (MODMAX/10) ? OPTMAX_DEF : (MODMAX/10 < 16000 ? MODMAX/10 : 16000) ) ));
	(( OPTMAX = OPTMAX_DEF));
fi


#``max model / response tkns''
[[ -n $OPTNN && -z $OPTMM ]] ||
set_maxtknf "${OPTMM:-$OPTMAX}"

[[ -n $OPTNN ]] && MODMAX="$OPTNN"

# Unset max_tokens parameter in requests if:
# - No manual model override (OPTMM is unset/empty),
# - max_tokens is at its default value,
# - Responses or Chat Cmpls endpoint (EPN) plus chatting mode (OPTC) are enabled.
[[ -z $OPTMM ]] && ((OPTMAX==OPTMAX_DEF)) &&
((EPN && (OPTC+RESPONSES_API) )) && OPTMAX_NILL=1

#recalculate max_tokens when model cap too small
((MODMAX<=0 || OPTMAX<MODMAX)) || ((OPTMAX=(MODMAX/2)+1));

#anthropic cache ttl options
if { ((ANTHROPICAI)) || is_anthropic_openrouterf ;} &&
	((ANTHROPICAI_CACHE_CONTROL_DISABLE<=0)) && ((${#ANTHROPICAI_CACHE_CONTROL_TTL}))
then 	if [[ $ANTHROPICAI_CACHE_CONTROL_TTL != [0-9]+([0-9a-z]) ]]
	then 	[[ ${ANTHROPICAI_CACHE_CONTROL_TTL} != *[!$IFS]* ]] ||
		_warmsgf "Err:" "Bad Anthropic API TTL setting -- \`\`${ANTHROPICAI_CACHE_CONTROL_TTL:-err}''";
		unset ANTHROPICAI_CACHE_CONTROL_TTL;
	fi
else 	unset ANTHROPICAI_CACHE_CONTROL_TTL;
fi

#model options
((OPTFF+OPTHH+OPTZZ+OPTL+OPTTIKTOKEN+OPTEMBED+OPTINFO)) ||
MOD= MOD_REASON= MOD_THINK= REASON_EFFORT= \
STOPS_OLD= OPTAA= OPTA= set_optsf;  #IPC#

#markdown rendering
if ((OPTMD+${#MD_CMD}))
then 	set_mdcmdf "$MD_CMD";
	((OPTMD)) || OPTMD=1;
fi
((${#OPTMD}+${#MD_CMD})) && NO_OPTMD_AUTO=1  #disable markdown auto detect
#o1 models in the API will avoid generating responses with markdown formatting

#dump and append text from supported file types, and stdin
if ((OPTX)) && ((OPTEMBED+OPTZ+OPTTIKTOKEN)) && ((!(OPTC+RESPONSES_API+OPTCMPL+OPTSUFFIX) ))
then
	((OPTEMBED+OPTZ)) && ((${#})) &&
	if is_txtfilef "${@:${#}}" || is_pdff "${@:${#}}" || is_docf "${@:${#}}"
	then
		OPTV=4 cmdf /cat "${@:${#}}";
		((!RET && ${#REPLY})) && set -- "${@:1:${#}-1}" "$REPLY";
	elif is_txtfilef "$1" || is_pdff "$1" || is_docf "$1"
	then
		OPTV=4 cmdf /cat "$1";
		((!RET && ${#REPLY})) && set -- "$REPLY" "${@:2}";
	fi  #D#

	  [[ -t 0 ]] || set -- "$@" "$(cat)";

	edf "$@" && set -- "$(<"$FILETXT")";
elif ! ((OPTTIKTOKEN))
then
	((${#})) &&
	if is_txtfilef "${@:${#}}" || is_pdff "${@:${#}}" || is_docf "${@:${#}}"
	then
		OPTV=4 cmdf /cat "${@:${#}}";
		((!RET && ${#REPLY})) && set -- "${@:1:${#}-1}" "$REPLY";
	elif is_txtfilef "$1" || is_pdff "$1" || is_docf "$1"
	then
		OPTV=4 cmdf /cat "$1";
		((!RET && ${#REPLY})) && set -- "$REPLY" "${@:2}";
	fi  #D#

	[[ -t 0 ]] || ((OPTZZ+OPTL+OPTFF+OPTHH)) || set -- "$@" "$(cat)";
fi; REPLY= RET=;

((OPTEMBED)) &&
for arg  #!# escape input
do 	((init++)) || set --
	set -- "$@" "$(escapef "$arg")"
done; unset arg init;
#whisper context should ideally be unescaped

((${#BLOCK_USR})) && {
	trim_rf "$BLOCK_USR" $',*([\n\t ])'
	BLOCK_USR="$TRIM"
}
((${#BLOCK_CMD})) && {
	trim_rf "$BLOCK_CMD" $',*([\n\t ])'
	BLOCK_CMD="$TRIM"
}

#handle options of combined modes: chat + whisper + tts
if ((OPTW+OPTZ)) && ((${#}))
then 	typeset -a argn; argn=(); n=1 custom=;
	((MTURN)) && [[ ! -e $1 ]] &&
	case "$1" in
		[/!.,][[:alnum:]]*|[.,][.,][[:alnum:]]*)
			((${#1}>320)) || { custom="$1"; shift; };;
	esac;  #cmd or custom prompt name

	for arg
	do 	case "${arg:0:4}" in --) argn=(${argn[@]} $n);; esac; ((++n));
	done; #map double hyphens `--'

	if ((${#argn[@]}>=2)) && ((OPTW)) && ((OPTZ))  #improbable case
	then 	((ii=argn[1]-argn[0])); ((ii<1)) && ii=1;
		WARGS=("${@: argn[0]+1: ii-1}");
		ZARGS=("${@: argn[1]+1}");
		set -- "${@:1: argn[0]-1}";
	elif ((${#argn[@]}==1)) && ((OPTW)) && ((OPTZ))
	then 	WARGS=("${@:1: argn[0]-1}");
		ZARGS=("${@: argn[0]+1}");
		set -- ;
	elif ((${#argn[@]})) && ((OPTW))
	then 	WARGS=("${@: argn[0]+1}");
		set -- "${@:1: argn[0]-1}";
	elif ((${#argn[@]})) && ((OPTZ))
	then 	ZARGS=("${@: argn[0]+1}");
		set -- "${@:1: argn[0]-1}";
	elif ((MTURN||STURN)) && [[ ! -e $1 && ! -e ${@:${#}} ]]
	then 	if ((OPTW)) && ((${#}<=2 && ${#1}+${#2}+${#3} < 18))  #32?
		then 	WARGS=("$@");
			set -- ;
		elif ((OPTZ)) && ((${#}<=3)) && ((${#1}+${#2}+${#3}+${#4} < 34 + (GROQAI ? 10 : 0) ))  #64?
		then 	ZARGS=("$@");
			set -- ;
		fi;  #best-effort divination
	fi
	((${#custom})) && set -- "$custom" "$@";
	[[ -z ${WARGS[*]} ]] && unset WARGS;
	[[ -z ${ZARGS[*]} ]] && unset ZARGS;
	((${#WARGS[@]})) && ((${#ZARGS[@]})) && ((${#})) && {
	  var=$* p=${var:128} var=${var:0:128}; cmdmsgf 'Text Prompt' "${var//\\\\[nt]/  }${p:+ [..]}" ;}
	((${#WARGS[@]})) && cmdmsgf "STT Args #${#WARGS[@]}" "${WARGS[*]:-unset}"
	((${#ZARGS[@]})) && cmdmsgf 'TTS Args' "${ZARGS[*]:-unset}";
	unset n p ii var arg argn custom;
fi

if ((OPTTMP))
then  #temporary cache, --tmp
	((OPTTMP>1)) && CACHEDIR=;
	set_tmpf || exit;
	_cmdmsgf 'Temp Dir' "${CACHEDIR/"$HOME"/\~}";
else
	[[ -d $OUTDIR ]] || mkdir -pv -- "$OUTDIR" ||
	    _warmsgf 'Err:' "Output directory -- ${OUTDIR/"$HOME"/"~"}";
	[[ -d "$CACHEDIR" ]] || mkdir -p -- "$CACHEDIR" ||
	{ _warmsgf 'Err:' "Cannot create cache directory -- \`${CACHEDIR/"$HOME"/"~"}'"; exit 1; }
fi

if ! command -v jq >/dev/null 2>&1
then 	function jq { 	false ;}
	function escapef { 	_escapef "$@" ;}
	function unescapef { 	_unescapef "$@" ;}
	Color200="${INV}" _warmsgf 'Warning:' 'JQ not found. Please, install JQ.'
fi
command -v tac >/dev/null 2>&1 || function tac { 	tail -r "$@" ;}  #bsd
((!(OPTHH+OPTFF+OPTZZ) )) &&
  case "$(curl --version 2>&1)" in
    curl\ [0-6][.\ ]*|curl\ 7.[0-9][.\ ]*|curl\ 7.[0-6][0-9][.\ ]*|curl\ 7.7[0-5][.\ ]*)  unset FAIL;;
    *)  FAIL="--fail-with-body";;
  esac;

#command to force update $COLUMNS (checkwinsize)
#bash checks size after a foreground external command finishes
if ! WINSIZE_REFRESH_CMD=$(type -P true 2>/dev/null) ||
	! "$WINSIZE_REFRESH_CMD" 2>/dev/null
then 	WINSIZE_REFRESH_CMD=":";
fi  #zsh/ksh: whence -p true; external which: env which true;

trap 'cleanupf; exit;' EXIT
trap 'exit 143' TERM; trap 'exit 131' QUIT;
trap 'exit 130' INT; trap 'exit 129' HUP;

if ((OPTZZ))  #last response json
then 	lastjsonf;
elif ((OPTINFO))
then 	get_infof;
elif ((OPTL))  #model list
then 	#(shell completion script)
	((OPTL>2)) && [[ -s $FILEMODEL ]] && cat -- "$FILEMODEL" ||
	list_modelsf "$@" || list_models_errf "$@";
elif ((OPTFF))
then 	if ((OPTFF<2)) && [[ ! -t 1 ]] && [[ -s "$CHATGPTRC" ]]
	then 	cat -- "$CHATGPTRC";
	elif ((OPTFF<2)) && [[ -s "$CHATGPTRC" ]]
	then 	_edf "$CHATGPTRC";
	else 	curl --fail -sL "https://gitlab.com/fenixdragao/shellchatgpt/-/raw/main/.chatgpt.conf";
		CHATGPTRC="stdout [$CHATGPTRC]";
	fi; [[ ! -t 1 ]] || _sysmsgf 'Conf File:' "${CHATGPTRC/"$HOME"/"~"}";
elif ((OPTHH && OPTW)) && ((!(OPTC+RESPONSES_API+MTURN+OPTRESUME+OPTCMPL+OPTSUFFIX) )) && [[ -f $FILEWHISPERLOG ]]
then  #whisper log
	if ((OPTHH>1))
	then 	BUFF="";
		while IFS= read -r || [[ -n $REPLY ]]
		do 	[[ $REPLY = ==== ]] && [[ -n $BUFF ]] && break;
			BUFF=${REPLY}$'\n'${BUFF};
		done < <(tac "$FILEWHISPERLOG");
		printf '%s' "$BUFF";
	else 	_edf "$FILEWHISPERLOG"
	fi; _sysmsgf 'Transcription Log:' "$FILEWHISPERLOG";
elif ((OPTHH))  #edit history/pretty print last session
then 	OPTRESUME=1 BREAK_SET=
	if ((OPTHH>1 && !OPTTMP))
	then 	FILEFIFO="${FILEFIFO%.*}.$$.${FILEFIFO##*.}";
		CACHE_FILES_RM+=( "$FILEFIFO" );
	fi
	[[ -z $INSTRUCTION && $1 = [.,][!$IFS]* ]] && INSTRUCTION=$1 && shift;
	if [[ $INSTRUCTION = [.,]* ]]
	then 	custom_prf
	elif [[ -n $* ]] && [[ $* != *($SPC)/* ]]
	then 	set -- /session"$@"
	fi
	sessionf "${@}"
	fix_breakf "$FILECHAT";

	if ((OPTHH>1))
	then
		((OPTC || EPN==6 || EPN==12)) && OPTC=2;
		((OPTC+RESPONSES_API+OPTRESUME+OPTCMPL+OPTSUFFIX)) || OPTC=1;
		MODMAX=$((MODMAX+4194304)) || MODMAX=4194304;
		Q_TYPE="\\n${Q_TYPE}" A_TYPE="\\n${A_TYPE}" OLLAMA= set_histf '';

		HIST=$(unescapef "${HIST:-"-*>[SESSION BREAK]<*-"}")
		if ((OPTMD))
		then 	usr_logf "$HIST" | mdf
		else 	usr_logf "$HIST" | foldf
		fi
		[[ ! -e $FILEFIFO ]] || rm -- "$FILEFIFO";
	elif [[ -t 1 ]]
	then 	_edf "$FILECHAT"
	else 	cat -- "$FILECHAT"
	fi
	_sysmsgf "Hist   File:" "${FILECHAT_OLD:-$FILECHAT}"
	du -h "${FILECHAT_OLD:-$FILECHAT}" >&2 2>/dev/null;
elif ((OPTTIKTOKEN))
then
	((OPTTIKTOKEN>2)) || [[ ! -t 0 && ! -t 1 ]] || sysmsgf 'Language Model:' "$MOD"
	((${#})) || [[ -t 0 ]] || set -- "-"
	[[ -f $* ]] && [[ -t 0 ]] &&
	if is_pdff "$*" || is_docf "$*"
	then 	exec 0< <(OPTV=4 cmdf /cat "$*"; printf '%s\n' "$REPLY") && set -- "-";
	else 	exec 0<"$*" && set -- "-";  #exec max one file
	fi
	if ((OPTYY))  #option -Y (debug, mostly)
	then 	if [[ ! -t 0 ]]
       		then 	__tiktokenf "$(cat)";
       		else 	__tiktokenf "$*";
		fi
	else
		tiktokenf "$*" || ! _warmsgf "Err:" "Python / Tiktoken"
	fi
elif ((OPTW)) && ((!MTURN))  #audio transcribe/translation
then
	[[ -z ${WARGS[*]} ]] || set -- "${WARGS[@]}" "$@";

	#when no file is provided, retry last submission?
	var= ok=;
	for var; do 	[[ -f $var ]] && ok=1 && break; done;
	((!ok)) && [[ -s $FILEINW ]] &&
	if [[ $1 = @(.|[Ll]ast|[Rr]etry) ]]
	then 	set -- "$FILEINW" "${@:2}";
		_sysmsgf 'Cached recording';
	elif ((${#} >1)) && [[ ${@:${#}} = @(.|[Ll]ast|[Rr]etry) ]]
	then 	set -- "$FILEINW" "${@:1:${#}-1}";
		_sysmsgf 'Cached recording';
	elif [[ $2 = @(.|[Ll]ast|[Rr]etry) ]]
	then 	set -- "$FILEINW" "$1" "${@:3}";
		_sysmsgf 'Cached recording';
	fi; var= ok=;

	((${#OPTTARG})) && OPTTW=$OPTTARG;  #model temp from cmd line

	whisperf "$@" &&
	if ((OPTZ)) && WHISPER_OUT=$(jq -r "if .segments then (.segments[].text//empty) else (.text//empty) end" "$FILE" 2>/dev/null) &&
		((${#WHISPER_OUT}))
	then 	echo >&2; _sysmsgf 'Text-To-Speech';
		CHAT_ENV=1; set -- ;
		[[ -z ${ZARGS[*]} ]] || set -- "${ZARGS[@]}" "$@";
		ttsf "$@" "$WHISPER_OUT";
	fi
elif ((OPTZ)) && ((!MTURN))  #speech synthesis
then 	[[ -z ${ZARGS[*]} ]] || set -- "${ZARGS[@]}" "$@";
	INSTRUCTION_SPEECH="${OPTSSARG:-$INSTRUCTION_SPEECH}";
	_ttsf "$@"
elif ((OPTEMBED)) ||  #embeds/moderation  #[minimally supported]
	[[ "$MOD" = *moderation* ]]
then 	unset Q_TYPE A_TYPE OPTC RESPONSES_API OPTCMPL STREAM;
	case "$MOD" in *moderation*)  sysmsgf 'Language Model:' "$MOD";;
		*) 	_warmsgf "Warning:" "Not a moderation model -- $MOD";;
	esac;
	if ((CATPR)) && ((!${#}))
	then 	_clr_ttystf; echo 'Input:' >&2;
		REPLY=$(cat </dev/tty);
	elif ((!${#}))
	then 	_clr_ttystf; echo 'Input:' >&2;
		readf REPLY </dev/tty
	fi
	((OPTCTRD+CATPR)) && ((!${#})) && {
		trim_rf "$REPLY" $'*([\r\b])'
		set -- "${TRIM:-$*}"; echo >&2;
	}

	if moderationf "$@"
	then
		printf '%-22s: %s\n' flagged $(lastjsonf | jq -r '.results[].flagged') &&
		printf '%-22s: %.24f (%s)\n' $(lastjsonf | jq -r '.results[].categories|keys_unsorted[]' | while read -r; do 	lastjsonf | jq -r "\"$REPLY \" + (.results[].category_scores.\"$REPLY\"|tostring//empty) + \" \" + (.results[].categories.\"$REPLY\"|tostring//empty)"; done);
	else
		#print error json
		jq -e . -- "$FILE" >&2 || cat -- "$FILE" >&2;
		false;
	fi;
else
	CHAT_ENV=1;
	((OPTW)) && unset OPTX; ((OPTW)) && OPTW=1; ((OPTWW)) && OPTWW=1;
	((OPTC+RESPONSES_API+MTURN+OPTCMPL+OPTSUFFIX)) && ((!OPTEXIT)) && test_dialogf;
	set_titlef "";

	#reassign stdin to the terminal for the remainder of the script
	[[ -t 0 ]] || exec 0< /dev/tty;

	#update cache filenames to avoid concurrent use collision
	((OPTTMP + LEGACY_CACHE_NAMES)) || {
	shopt -s nullglob;

	for varname in FILE FILESTREAM FILEFIFO FILETXT FILEINW
	do
		var=${!varname} && fname=${var##*/} ||
		eval "var=\"\$${varname}\"; fname=\"\${var##*/}\"";  #fallback

		{ printf -v "$varname" '%s' "${var%.*}.$$.${var##*.}" && var=${!varname} ;} ||
		eval "$varname=\"${var%.*}.$$.${var##*.}\"; var=\"\$$varname\"";

		case "$varname" in  #exceptions
		  FILE)  cache_copyf "$FILE_DEF" "$FILE";
		         CACHE_FILES_RM+=( "${FILE%.*}.block.json" );;
		esac;

		CACHE_FILES_RM+=( "${var:-${!varname}}" );
	done;

	shopt -u nullglob;
	varname= var= fname= ;
	};

	#custom / awesome prompts
	case "${1:0:32}${2:0:32}" in
		[.,][[:alnum:]]*|[.,][.,][[:alnum:]]*)
                ((${#INSTRUCTION})) || { INSTRUCTION="$1"; shift ;};;
		#any dotfiles in pos args should have been loaded at this point
	esac;
	[[ -f $INSTRUCTION ]] ||
	case "${INSTRUCTION:0:32}" in
		[/%]*)
			OPTAWE=1 ;((OPTC)) || OPTC=1 OPTCMPL=
			awesomef || case $? in 	210|202|201|1) exit 1;; 	*) unset INSTRUCTION;; esac;  #err
			echo >&2; _sysmsgf 'Hist   File:' "${FILECHAT}"
			if ((OPTRESUME==1))
			then 	unset OPTAWE
			elif ((!${#}))
			then 	unset REPLY
				printf '\nAwesome INSTRUCTION set!\a\nPress <enter> to request or append user prompt: ' >&2
				var=$(read_charf)
				case "$var" in 	?) SKIP=1 EDIT=1 OPTAWE= REPLY=$var;; 	*) JUMP=1;; esac; unset var;
			fi;
			[[ ${INSTRUCTION:0:512} = *[!$IFS]* ]] || unset INSTRUCTION;
			;;
		[.,]*)
			if ((OPTV))
			then 	OPTV=100 custom_prf "$@";
			else 	OPTV= custom_prf "$@";
			fi;
			case $? in
				200) 	set -- ;;  #create, read and clear pos args
				1|202|201|[1-9]*) 	exit 1; unset INSTRUCTION;;  #err
			esac;
			[[ ${INSTRUCTION:0:512} = *[!$IFS]* ]] || unset INSTRUCTION;
			;;
	esac

	if ((OPTEXIT || (OPTSUFFIX && !MTURN) ))
	then 	var=' - Single-Turn';
	elif ((MTURN+OPTC))
	then 	var=' - Multi-Turn';
	elif ((STURN))
	then 	var=' - Single-Turn';
	else 	var=; fi;
	#text/chat completions
	if ((OPTC))
	then 	((OPTV)) ||
		  if ((RESPONSES_API || EPN==12))
		  then 	sysmsgf 'Responses API'"$var";
		  elif ((OPTSUFFIX))
		  then 	sysmsgf 'Text Completions Insert (FIM)'"$var";
		  elif ((OPTC==1 || EPN==0))
		  then 	sysmsgf 'Text Chat Completions'"$var";
		  else 	sysmsgf 'Chat Completions'"$var";
		  fi
		#chatbot must sound like a human, shouldnt be lobotomised
		#presencePenalty:0.6 temp:0.9 maxTkns:150
		#frequencyPenalty:0.5 temp:0.5 top_p:0.3 maxTkns:60 (Marv)

		#temperature
		OPTT="${OPTT-0.8}";  #!#

		#presencePenalty may be incompatible with some models!
		((MOD_REASON+MOD_THINK+ANTHROPICAI+LOCALAI+OLLAMA+XAI+GROQAI)) ||  #openrouter
		{ ((${INSTRUCTION+1}0)) && ((!${#INSTRUCTION})) ;} ||
		{ OPTA="${OPTA-${OPTA_AUTO:=0.6}}" ;}
		#_j: frequency_penalty=0.05, presence_penalty=0.1

		#stop sequences
		((ANTHROPICAI && EPN!=0)) ||  #anthropic skip
		{ ((EPN==6||EPN==12)) && [[ -z ${RESTART:+1}${START:+1} ]] ;} ||  #option -cc conditional skip
		  STOPS+=("${RESTART-$Q_TYPE}" "${START-$A_TYPE}")
	else
		((OPTV)) ||
		  if ((EPN==12))
		  then 	sysmsgf 'Responses API'"$var";
		  elif ((OPTSUFFIX))
		  then 	sysmsgf 'Text Completions Insert (FIM)'"$var";
		  elif ((STURN))
		  then 	sysmsgf 'Chat Completions'"$var";  #demo - special case
		  else 	sysmsgf 'Text Completions'"$var";
		  fi
	fi; var=;
	((MULTIMODAL)) || set_modalf "$MOD";
	((MULTIMODAL>1 && STREAM)) && OPTZ_FMT="pcm";  #audio-model preview
	#non-streaming mode supports more audio formats!
	((OPTV)) || sysmsgf 'Language Model:' "$MOD$( ((MULTIMODAL)) && echo ' / multimodal')";
	((OPTV)) || sysmsgf "Response / Capacity:" "$( ((OPTMAX_NILL && !ANTHROPICAI)) && echo "inf" || echo "$OPTMAX") / $MODMAX tkns";

	restart_compf ;start_compf
	function unescape_stopsf
	{   typeset s
	    for s in "${STOPS[@]}"
	    do    set -- "$@" "$(unescapef "$s")"
	    done ;STOPS=("$@")
	} ;((${#STOPS[@]})) && unescape_stopsf

	((OPTCMPL+OPTSUFFIX)) || {
	  (( (OPTC+RESPONSES_API) && !${#RESTART})) && [[ -n ${RESTART+1} ]] && _warmsgf 'Restart Sequence:' 'Set but null';
	  (( (OPTC+RESPONSES_API) && !${#START})) && [[ -n ${START+1} ]] && _warmsgf 'Start Sequence:' 'Set but null' ;}

	#model instruction
	#load any text, pdf, or doc files or online text urls
	((${#INSTRUCTION})) && buff=$(exp_txturl "$INSTRUCTION") && INSTRUCTION=${buff:-$INSTRUCTION} buff=;

	INSTRUCTION_OLD="$INSTRUCTION"
	if ((MTURN+OPTRESUME+OPTC+RESPONSES_API+xSTURNx))
	then
		((${#INSTRUCTION_CHAT})) || ((${INSTRUCTION+1}0)) ||
		case "${LC_ALL:-$LANG}" in
			pt*)    INSTRUCTION_CHAT=$INSTRUCTION_CHAT_PT;;
			es*)    INSTRUCTION_CHAT=$INSTRUCTION_CHAT_ES;;
			it*)    INSTRUCTION_CHAT=$INSTRUCTION_CHAT_IT;;
			fr*)    INSTRUCTION_CHAT=$INSTRUCTION_CHAT_FR;;
			de*)    INSTRUCTION_CHAT=$INSTRUCTION_CHAT_DE;;
			ru*)    INSTRUCTION_CHAT=$INSTRUCTION_CHAT_RU;;
			ja*)    INSTRUCTION_CHAT=$INSTRUCTION_CHAT_JA;;
			hi*)    INSTRUCTION_CHAT=$INSTRUCTION_CHAT_HI;;
			zh[_-]TW*|zh[_-][Hh][Aa][Nn][Tt]*) INSTRUCTION_CHAT=$INSTRUCTION_CHAT_ZH_TW;;
			zh[_-]CN*|zh*)    INSTRUCTION_CHAT=$INSTRUCTION_CHAT_ZH;;
			en*|*)  INSTRUCTION_CHAT=$INSTRUCTION_CHAT_EN;;  #IPC#
		esac;
		#((${#WARGS[@]})) || case "${LC_ALL:-$LANG}" in [a-z][a-z][_.]*)
		#	WARGS=(${LC_ALL:-$LANG}) WARGS=(${WARGS[0]:0:2});; esac;  #auto whisper lang

		#extra instruction for voice models tts
		((OPTZ && MULTIMODAL>1)) && [[ $INSTRUCTION_CHAT = "$INSTRUCTION_CHAT_EN" ]] &&
		  INSTRUCTION_CHAT="${INSTRUCTION_CHAT} Your voice and personality should be warm and engaging, with a lively and playful tone. If interacting in a non-English language, start by using the standard accent or dialect familiar to the user. Talk quickly.";

		if [[ "${INSTRUCTION:0:512}" = *[!$IFS]* ]]
		then
			trim_lf "$INSTRUCTION" "$SPC:$SPC"
			INSTRUCTION="$TRIM"
		fi
		if ((INST_TIME>0))  #prompt timestamp
		then  #always
			INSTRUCTION="${INSTRUCTION-$INSTRUCTION_CHAT}";  #IPC#
			INSTRUCTION="$(date_rfcf).${INSTRUCTION:+${NL}}${INSTRUCTION}";
		elif ((INST_TIME==0))
		then  #chat instructions only
			INSTRUCTION="${INSTRUCTION-$INSTRUCTION_CHAT}";
			((${#INSTRUCTION})) &&
			  INSTRUCTION="$(date_rfcf).${INSTRUCTION:+${NL}}${INSTRUCTION}";
		else  #disable
			((${#INSTRUCTION}+${#INSTRUCTION_CHAT})) &&
			  INSTRUCTION="${INSTRUCTION-${INSTRUCTION_CHAT}}";
		fi
		INSTRUCTION_OLD="$INSTRUCTION"

		if (( (OPTC+RESPONSES_API) && OPTRESUME)) || ((OPTCMPL==1 || OPTRESUME==1))
		then 	unset INSTRUCTION;
			((OLLAMA)) && INSTRUCTION_OLD=;
			((ANTHROPICAI)) && INSTRUCTION_OLD= ;
			#((GOOGLEAI)) && INSTRUCTION= GINSTRUCTION= GINSTRUCTION_PERM= ;
			#also beware of Ollama, and GoogleAI
		elif ((OPTV))
		then 	BREAK_SET=1;
		else 	break_sessionf;
		fi
	elif [[ $INSTRUCTION != *[!:$IFS]* ]]
	then
		if ((INST_TIME>0))  #prompt timestamp
		then  #always
			INSTRUCTION="$(date_rfcf).";
			INSTRUCTION_OLD="$INSTRUCTION";
		else  #disable
			unset INSTRUCTION;
		fi
	fi
	if [[ $INSTRUCTION = *[!:$IFS]* ]]
	then 	_sysmsgf 'INSTRUCTION:' "\`\`$INSTRUCTION''" 2>&1 | foldf >&2;
		((GOOGLEAI)) && GINSTRUCTION=$INSTRUCTION INSTRUCTION=;
	fi

	if ((MTURN))  #chat mode (multi-turn, interactive)
	then 	[[ -n $BASH_VERSION ]] && {

		[[ -t 2 && -t 1 ]] && _printbf 'history_bash'; var=$SECONDS;
		history -c;   #clear history list

		if [[ -s "$HISTFILE" ]] && history -r && ((HISTSIZE>0))  #read hist file
		then
			if ((RANDOM%12==0))
			then 	histfile="$HISTFILE".tmp.$$;
				CACHE_FILES_RM+=( "$histfile" "$histfile"-e );

				#prune & rewrite
				if cp -- "$HISTFILE" "$histfile" &&
					if ! check_bash_histf "$histfile"
					then 	fix_bash_histf "$histfile" &&
						history -c && history -r "$histfile";
					fi &&
					history -w "$histfile"
				then 	mv -f -- "$histfile" "$HISTFILE";
				else 	_warmsgf 'Warning:' 'Bash history not pruned';
				fi

				[[ ! -f "$histfile"-e ]] || rm -- "$histfile"-e;
				[[ ! -f "$histfile" ]] || rm -- "$histfile";
			fi; unset histfile n;
		fi;

		[[ -t 2 && -t 1 ]] && _printbf '            ';
		((SECONDS-var>2)) && _warmsgf 'Bash history size:' "$(duf "$HISTFILE")"; var= ;
		}

		if ((OPTRESUME)) && [[ -s $FILECHAT ]]
		then
			REPLY_OLD=$(grep_usr_lastlinef);
		elif [[ -s $HISTFILE ]]
		then
			case "$BASH_VERSION" in  #avoid bash4 hanging
				[0-3]*|4.[01]*|4|'') 	:;;
				*) 	trim_lf "$(fc -ln -1)" "*([$IFS])"
					REPLY_OLD="$TRIM";;
			esac;
		fi
		((${#1}+${#2}+${#3}+${#4}+${#5}+${#6}+${#7}+${#8}>16384)) ||
		    shell_histf "$*";
	fi

	#session and chat cmds
	if [[ $1 = /?* ]] && [[ ! -f "$1" && ! -d "$1" ]]
	then 	case "$1" in
			/?| //? | /?(/)@(session|list|ls|fork|sub|grep|copy|cp|[cfs]) )
				OPTV=100 sessionf "$1" "${@:2:1}" && set -- "${@:3}";
				(($?==201)) && set -- "${@:3}"; #abort
				;;
			*) 	OPTV=100 sessionf "$1" && set -- "${@:2}";
				(($?==201)) && set -- "${@:2}";
				;;
		esac
	fi

	#resume from older session?
	case "$1" in
		[.]|[/!.][/.]) 	set -- '/fork current' "${@:2}";;
		[/!]) 	set -- '/session' "${@:2}";;
	esac;

	#run a command?
	if cmdf "$@"
	then 	set -- ; SKIP_SH_HIST=;
	fi

	((OPTRESUME)) && BREAK_SET= &&
	fix_breakf "$FILECHAT" && ckmarkf;

	#print session context?
	if ((OPTRESUME==1)) && ((OPTV<2)) && [[ -s $FILECHAT ]]
	then 	OPTPRINT=1 session_sub_printf "$(tail -- "$FILECHAT" >"$FILEFIFO")$FILEFIFO" >/dev/null;
	fi

	#preview of token count and print user feedback
	if ((${#1}+${#2})) && ((!(OPTE+OPTX) )) && [[ ! -e $1 && ! -e ${@:${#}} ]]
	then
		token_prevf "${INSTRUCTION:-${GINSTRUCTION:-${ANTHROPICAI:+$INSTRUCTION_OLD}}}${INSTRUCTION:+ }${*:-$REPLY}";
		sysmsgf "Prompt:" "~${TKN_PREV} tokens";
	fi
	((ANTHROPICAI)) && ((EPN==6||EPN==12)) && INSTRUCTION=;  #mind anthropic

	#warnings and tips
	((OPTCTRD+CATPR)) && {
		_warmsgf '*' '<Ctrl-V Ctrl-J> for newline * '
		_warmsgf '*' '<Ctrl-D> to flush input * '
	}
	echo >&2  #!#

	#option -e, edit first user input
	((OPTE && ${#})) && { 	REPLY=$* EDIT=1 SKIP= WSKIP=; set -- ;}

	while :
	do 	trap 'exit 130' INT; XSKIP=;

		((TRAP_EDIT)) && set -- &&
		  EDIT=1 REPLY_CMD_DUMP= SKIP_SH_HIST= WSKIP= SKIP= JUMP= OPTAWE= TRAP_EDIT=;

		((MTURN+OPTRESUME)) && ((OPTEXIT<2)) &&
		  ((!BREAK_SET || OPTRESUME)) && [[ -z $CKSUM_OLD ]] &&
		  ckmarkf;

		if ((REGEN>0))  #regen + edit prompt
		then 	if ((REGEN==1))
			then 	((OPTX)) && PSKIP=1;
				set -- "${REPLY:-${REPLY_OLD:-$@}}"
				# "/" submit the remembered prompt directly.
			else 	PSKIP= ;
				set -- ;
				# "//" edit it, with readline or the editor.
			fi; REGEN=-1;
		fi; RET=;

		"${WINSIZE_REFRESH_CMD:-:}";  #update COLUMNS variable
		((OPTAWE)) || {  #awesome 1st pass skip

		#prompter pass-through
		if ((PSKIP))
		then 	[[ -z $* ]] && ((${#REPLY})) && set -- "${REPLY}";
		elif ((OPTX))
		#text editor prompter
		then 	((EDIT)) || REPLY=""  #!#
			edf "${REPLY:-$@}"
			case $? in
				179|180) XSKIP= BAD_RES=; :;;        #jumps
				200) 	set --; ((PSKIP)) || REPLY=; BAD_RES=;
					REPLY_CMD_DUMP= SKIP_SH_HIST= WSKIP= XSKIP= SKIP=;  #E#
					continue;;  #redo
				201) 	OPTX= XSKIP= SKIP_SH_HIST= REPLY_CMD_DUMP=;
					set --; false;;   #abort
				202) 	exit 202;;  #exit
				*) 	while [[ -f $FILETXT ]] && REPLY=$(<"$FILETXT"); echo >&2;
						(($(wc -l <<<"$REPLY") < LINES-1)) || echo '[..]' >&2;
						printf "${BRED}${REPLY:+${NC}${BCYAN}}%s${NC}\\n" "${REPLY:-(${PREPEND:+NOT_}EMPTY)}" | tail -n $((LINES-2))
					do
					#((!BAD_RES)) &&
					{
					((OPTV||OPTEXIT>1)) || [[ $REPLY = :* ]] \
					|| [[ ${REPLY:0:512} != *[!$IFS]* ]] \
					|| { ((!${#REPLY_CMD_DUMP})) && is_txturl "${REPLY}" >/dev/null ;};
					} || NO_CLR=1 new_prompt_confirmf abort
						case $? in
							202) 	exit 202;;  #exit
							201) 	OPTX= XSKIP= REPLY_CMD_DUMP= SKIP_SH_HIST= BAD_RES=;
								set --; break 1;;  #abort
							200) 	((PSKIP)) || REPLY=; BAD_RES=;
								REPLY_CMD_DUMP= SKIP_SH_HIST= WSKIP= XSKIP= SKIP=;  #E#
								set --; continue 2;;  #redo
							19[26789]) edf "${REPLY:-$*}" || break 1; BAD_RES=;;  #edit
							195) 	WSKIP=1 XSKIP= EDIT= WAPPEND=1 REPLY_OLD=$REPLY REPLY_CMD_DUMP= REPLY_CMD= SKIP_SH_HIST= BAD_RES=;
								((OPTW)) || cmdf -ww;
								set --; break;;  #whisper append (hidden option)
							0) 	XSKIP=1 BAD_RES=;  #yes
								((${#REPLY}+${#PREPEND})) || OPTX=;
								trap 'trap "exit 130" INT; TRAP_WEDIT=1 TRAP_EDIT=1; ((MTURN)) || tty_sanityf || exit 130; ((!OPTEXIT)) || exit 130;' INT;
								set -- "$REPLY"; break;;  #IPC#
							*) 	((OPTX>1)) && OPTX=; BAD_RES=;
								SKIP_SH_HIST= XSKIP= PREPEND= REPLY_CMD_DUMP= REPLY_CMD=;
								((${#PREPEND})) && echo '[buffer clear]' >&2;
								set --; break;;  #no
						esac
					done;
					#((OPTX>1)) && OPTX=;
			esac;
		fi; PSKIP= RET=;

		((JUMP)) ||
		#defaults prompter
		if ((XSKIP)) || ((${#1}+${#2}==0)) ||
			[[ "${1:0:256}${2:0:256} " = @("${Q_TYPE##$SPC1}"|"${RESTART##$SPC1}")$SPC ]]
		then
			while ((OPTC>1 || RESPONSES_API>1)) && ((!OPTEXIT && !STURN)) &&
				Q="${RESTART:-${Q_TYPE:->}}" || Q="${RESTART:->}"
				((${#PREPEND})) && Q=">>"
				B=${Q:0:128} B=${B##*$'\n'} B=${B##*\\n} B=${B//?/\\b}  #backspaces

				[[ ! -t 1 ]] || { 	((SKIP+XSKIP)) ||
				printf "${CYAN}${Q}${B}${NC}${OPTW:+${PURPLE}VOICE: }${NC}" >&2
				printf "${BCYAN}${OPTW:+${NC}${BPURPLE}}" >&2
				};
			do
				((SKIP+XSKIP+OPTW+${#RESTART})) && echo >&2
				((XSKIP)) ||
				if ((OPTW && !EDIT)) || ((RESUBW))
				then 	#auto sleep 3-6 words/sec
					if ((OPTV)) && ((!WSKIP)) && ((!BAD_RES)) && ! is_amodelf "$MOD"
					then
						var=$((SLEEP_WORDS/3)) SLEEP_WORDS=;
						_printbf "${var}s";
						if read_charf -t "${var}" >/dev/null 2>&1
						then 	_clr_lineupf;
						else 	_printbf "${var//?/ } ";
						fi
					fi

					((RESUBW)) || record_confirmf
					case $? in
					0) 	((BAD_RES && !WAPPEND)) || ((TRAP_WEDIT)) ||
						if ((RESUBW)) || recordf "$FILEINW"
						then
							((RESUBW)) || cache_copyf "$FILEINW" "$FILEINW_DEF";  #IPC# restoration code needs this
							is_amodelf "$MOD" && { 	echo >&2; _sysmsgf 'Transcription:' 'generating..' ;}
							((WAPPEND)) && ((${#REPLY})) &&  #make sure not to lose last user input!
								((${#REPLY_OLD} != ${#REPLY})) && REPLY_OLD=$REPLY;
							REPLY=$(
								set --; OPTC= RESPONSES_API= OPTCMPL= MTURN=; context=  #K#
								((OPENAI+LOCALAI)) ||
								  BASE_URL=$OPENAI_BASE_URL_DEF OPENAI_API_KEY=$OPENAI_API_KEY_DEF;

								if is_whisper_groqf
								then 	MOD_AUDIO=$MOD_AUDIO_GROQ;
									BASE_URL=${GROQ_BASE_URL:-$GROQ_BASE_URL_DEF} OPENAI_API_KEY=${GROQ_API_KEY:-$OPENAI_API_KEY};
								elif is_whisper_mistralf
								then 	MOD_AUDIO=$MOD_AUDIO_MISTRAL;
									BASE_URL=${MISTRAL_BASE_URL:-$MISTRAL_BASE_URL_DEF} OPENAI_API_KEY=${MISTRAL_API_KEY:-$OPENAI_API_KEY};
								fi

								MOD=$MOD_AUDIO OPTT=${OPTTW:-0} JQCOL= MULTIMODAL=;

								[[ -z ${WARGS[*]} ]] || set -- "${WARGS[@]}" "$@";
								context="${WCONTEXT:-${HIST}}";
								((${#context})) && set -- "$@" "$context";

								whisperf "$FILEINW" "$@";
							)
							if is_amodelf "$MOD" && ((!WAPPEND))
							then
								printf "${NC}${Color5}%s${NC}\n" "$REPLY" | foldf >&2;
								REPLY_TRANS=$REPLY REPLY=${FILEINW/"$HOME"/"~"};
							fi
							((WAPPEND)) && REPLY=$REPLY_OLD${REPLY_OLD:+${REPLY:+ }}$REPLY REPLY_OLD=$REPLY WAPPEND= ;
						else 	case $? in
								196)  #whisper off
									WSKIP= XSKIP= OPTW= REPLY= SKIP_SH_HIST=;
									continue 1;;
								199)  #edit
									EDIT=1 XSKIP= REPLY_CMD_DUMP= REPLY_CMD= SKIP_SH_HIST=;
									continue 1;;
								202) 	exit 202;;  #exit
							esac;
							echo '[record abort]' >&2;
						fi; ((OPTW>1)) && OPTW=;
						TRAP_WEDIT= XSKIP=;;
					202) 	exit 202;;  #exit
					201|196)  #whisper off
						WSKIP= XSKIP= OPTW= REPLY= SKIP_SH_HIST=;
						continue 1;;
					193)  #command run + whisper off
						WSKIP= XSKIP= OPTW= OPTX= EDIT=1 SKIP_SH_HIST=;
						continue 1;;
					199)  #text edit
						EDIT=1 XSKIP= REPLY_CMD_DUMP= REPLY_CMD= SKIP_SH_HIST=;
						continue 1;;
					*) 	REPLY= XSKIP= REPLY_CMD_DUMP= REPLY_CMD=;
						continue 1;;
					esac; unset RESUBW;
					printf "\\n${NC}${BPURPLE}%s${NC}\\n" "${REPLY:-"(${PREPEND:+NOT_}EMPTY)"}" | foldf >&2;
				else
					_clr_ttystf;
					((EDIT)) || REPLY=""  #!#
					if ((CATPR))
					then
						((CATPR==2)) && ((${#REPLY}+${#PREPEND})) && cmdmsgf 'Cat Prompter' "$( ((CATPR>1)) && echo "one-shot ")append";
						_printbf ">>" >&2;
						buff=$(cat </dev/tty);
						((${#buff})) && REPLY="${REPLY}"${REPLY:+$'\n'}"${buff}" buff=;
					else
						readf ${REPLY:+-i "$REPLY"} REPLY </dev/tty;
						#(($?==1)) && ((!${#REPLY})) && break 2;  #exit on ctrl-d
					fi
					((CATPR)) && echo >&2;
					((OPTCTRD+CATPR)) && {
						trim_rf "$REPLY" $'*([\r\b])'
						REPLY="$TRIM"
					}
				fi; printf "${NC}" >&2;

				#in-line commands
				#text editor mode must block some cmds
				if [[ ${REPLY:0:32} = /cat* ]] && [[ ${REPLY:4:128} != *[!$IFS]* ]]
				then 	((CATPR)) || CATPR=2;
					REPLY= OPTX= XSKIP= PSKIP= SKIP=1;
					_cmdmsgf 'Cat Prompter' "$( ((CATPR>1)) && echo 'one-shot' || echo 'ON' )";
					set -- ;continue;  #A#
				elif var="$REPLY" RET=
					((!XSKIP)) && cmdf "$REPLY"
				then 	((SKIP_SH_HIST)) || shell_histf "$REPLY";
					((JUMP+REGEN+SKIP+EDIT)) || REPLY=;  #O#
					RET= XSKIP= var=;
					set --; continue 2;
				elif
					#end-of-prompt index
					((${#REPLY}>32)) && ind=$((${#REPLY}-32)) || ind=0  #!#

					case "${REPLY: ind}" in  #cmd: //shell, //sh
					*[$IFS][/!][/!]shell|*[$IFS][/!][/!]sh) var=/shell;;
					*[$IFS][/!]shell|*[$IFS][/!]sh) var=shell;;
					*) 	false;; esac;
				then
					trim_rf "$REPLY" "${SPC}[/!]@(/shell|shell|/sh|sh)";
					set -- "$TRIM";

					#run cmd, trim output, restore $REPLY
					REPLY_OLD="$REPLY" REPLY=;
					SKIP_SH_HIST=1 cmdf /${var:-shell};
					trim_rf "$REPLY" "[/!]@(/shell|shell|/sh|sh)"
					REPLY_CMD_DUMP="$TRIM" REPLY="$REPLY_OLD";

					if ((${#REPLY_CMD_DUMP}))
					then 	REPLY="${*} ${REPLY_CMD_DUMP}";
					fi
					SKIP=1 XSKIP= EDIT=1 REPLY_CMD=;
					set -- ; continue 2;
				elif case "${REPLY: ind}" in  #cmd: /photo, /pick, /save, /g
					*[$IFS][/!]photo|*[$IFS][/!]photo[0-9]) var=photo;;
					*[$IFS][/!]pick|*[$IFS][/!]p) var=pick;;
					*[$IFS][/!]save|*[$IFS][/!]\#) var=save;;
					*[$IFS][/!]time|*[$IFS][/!]date) var=date;;
					*[$IFS][/!]g[g:]) var=g:;;
					*[$IFS][/!]g) var=g;;
					*[$IFS][/!][/!]g[g:]) var=/g:;;
					*[$IFS][/!][/!]g) var=/g;;
                                        *[$IFS][/!]cat:) var=cat:;;
                                        *[$IFS][/!]cat) var=cat;;
					*) 	false;; esac;
				then
					trim_rf "$REPLY" "${SPC}[/!]@(photo?([0-9])|pick|p|save|time|date|\#|[/!]g|g|[/!]g[g:]|g[g:])";

					if [[ $var = cat: ]]
					then  #cat prompter edit
						EDIT=1; ((CATPR==1)) || _cmdmsgf 'Cat Prompter' "one-shot ${REPLY:+append}";
						buff=$(cat </dev/tty);
						((${#buff})) && REPLY="${REPLY:0:${#REPLY}-${#var}-1}"${REPLY:+$'\n'}"${buff}" buff=;
					elif [[ $var = cat ]]
					then  #cat prompter default
						EDIT=1; ((CATPR)) || CATPR=2;
						REPLY="${REPLY:0:${#REPLY}-${#var}-1}";
					elif [[ /$var: = *[/!]g[g:]* ]]
					then  #improved end-of-prompt ground command
						buff=$TRIM;
						printf '\nQuery String:\n?\b\a' >&2;
						readf query </dev/tty;

						if [[ $query != *[!$IFS]* ]]
						then 	#abort
							REPLY=$buff EDIT=1;
						else
							#editing mode
							if [[ $var = *[:] ]]
							then 	EDIT= PSKIP= JUMP= CMD_ENV= RET= CMD_ENV=201 \
								SKIP_SH_HIST=1 cmdf /${var:-g} "$query";
								EDIT=1 PSKIP= JUMP=;  #for later
							else
								SKIP_SH_HIST=1 cmdf /${var:-g} "$query";  #sets $REPLY
							fi;

							((RET==201||RET==200||RET==199||RET==198)) && REPLY= query=;  #abort
							((${#REPLY}==${#query}||${#buff}==${#query})) && query=;  #err
							REPLY=${buff}${REPLY:+${buff:+$'\n\n'}}${REPLY}${REPLY:+$'\n\n'${query}};
						fi
					#other commands
					else
						SKIP_SH_HIST=1 cmdf /${var:-pick} "$TRIM";
					fi
					var= buff= query=;
					SKIP=1 XSKIP= REPLY_CMD_DUMP= REPLY_CMD=;
					set --; continue 2;
				elif ((!XSKIP)) && ((${#REPLY}+${#PREPEND}))
				then 	PSKIP= XSKIP=;
					((${#PREPEND})) && [[ ${REPLY:0:512} != *[!$IFS]* ]] \
					  && echo '[prompt buffer]' >&2;

					#update end-of-prompt index
					((${#REPLY}>320)) && ind=$((${#REPLY}-320)) || ind=0  #!#

					#((!BAD_RES)) &&
					{
					  ((OPTV||OPTEXIT>1)) || [[ ${REPLY:0:32} = :* ]] \
					  || [[ ${REPLY:0:512}${PREPEND:0:512} != *[!$IFS]* ]] \
					  || { ((!${#REPLY_CMD_DUMP})) && is_txturl "${REPLY: ind}" >/dev/null ;};
					} || new_prompt_confirmf ed whisper
					case $? in
						202) 	exit 202;;  #exit
						201)  #abort
							echo '[bye]' >&2; break 2;;
						200)  #redo
							REPLY=${REPLY_CMD:-${REPLY_OLD:-$REPLY}} REPLY_CMD= BAD_RES=;
							REPLY_CMD_DUMP= SKIP_SH_HIST= WSKIP= XSKIP= SKIP=;  #E#
							echo '[redo]' >&2;
							set --; continue;;
						199)  #edit
							WSKIP=1 EDIT=1 XSKIP= REPLY_CMD_DUMP= REPLY_CMD= SKIP_SH_HIST= BAD_RES=;
							echo '[edit]' >&2;
							continue;;
						198)  #editor one-shot
							EDIT=1 SKIP=1 XSKIP= REPLY_CMD_DUMP= REPLY_CMD= SKIP_SH_HIST= BAD_RES=;
							((OPTX)) || OPTX=2;
							echo "[text editor$( ((OPTX>1)) && echo ' one-shot' )]" >&2
							set -- ;continue 2;;
						197)  #multiline one-shot
							EDIT=1 SKIP=1 XSKIP= REPLY_CMD_DUMP= REPLY_CMD= SKIP_SH_HIST= BAD_RES=;
							((OPTCTRD))||OPTCTRD=2
							echo '[literal newline <ctr-j>]' >&2
							echo "[readline <ctr-d>$( ((OPTCTRD>1)) && echo ' one-shot' )]" >&2
							set -- ;continue;;  #A#
						192)  #cat one-shot
							EDIT=1 SKIP=1 XSKIP= REPLY_CMD_DUMP= REPLY_CMD= SKIP_SH_HIST= BAD_RES=;
							((CATPR))||CATPR=2
							echo '[literal newline <ctr-j>]' >&2
							echo "[cat <ctr-d>$( ((CATPR>1)) && echo ' one-shot' )]" >&2
							set -- ;continue;;  #A#
						196)  #whisper off
							 OPTW= XSKIP= WSKIP=1 EDIT=1 SKIP_SH_HIST= BAD_RES=;
							continue 2;;
						195)  #whisper append
							WSKIP=1 WAPPEND=1 XSKIP= EDIT= REPLY_OLD=$REPLY REPLY_CMD_DUMP= REPLY_CMD= SKIP_SH_HIST= BAD_RES=;
							((OPTW)) || cmdf -ww;
							echo '[transcription append]' >&2; continue;;
						194)  #whisper retry request
							BAD_RES=;
							cmdf /resubmit;
							set --; continue 2;;
						0) 	BAD_RES= ;  #yes
							trap 'trap "exit 130" INT; TRAP_WEDIT=1 TRAP_EDIT=1; ((MTURN)) || tty_sanityf || exit 130; ((!OPTEXIT)) || exit 130;' INT;;
						*) 	((${#PREPEND})) && echo '[buffer clear]' >&2;
							REPLY= PREPEND= XSKIP= REPLY_CMD_DUMP= REPLY_CMD= SKIP_SH_HIST= BAD_RES=;
							set -- ;break;;  #no
					esac;
				else
					set --;
				fi; ((${#REPLY})) && set -- "$REPLY" || set --;
				((OPTCTRD==1)) || unset OPTCTRD
				((CATPR==1)) || unset CATPR
				WSKIP= PSKIP= XSKIP= SKIP= EDIT= B= Q= ind= var=
				break
			done
		fi; XSKIP= RET=;
		((OPTX>1)) && OPTX=;  #kill text editor one-shot mode
		((TRAP_EDIT)) && continue;

		if ((!(JUMP+OPTCMPL) )) && [[ "${1:0:512}${2:0:512}" != *[!$IFS]* ]]
		then
			if ((${#PREPEND}))  #prompt-content bypass
			then 	echo "[jump]" >&2
			else
				((REGEN)) && echo "[regenerate mode]" >&2;
				_warmsgf "(empty)";
				((MTURN)) || tty_sanityf || exit 2;
				set -- ; continue
			fi
		fi
		if ((!OPTCMPL)) && ((OPTC+RESPONSES_API)) && [[ "${1:0:512}${2:0:512}" = *[!$IFS]* ]]
		then
			trim_lrf "$*" "$SPC1"
			set -- "$TRIM"  #!#
			REPLY="$*"
		fi
		((${#REPLY_OLD}+${#REPLY_CMD})) || REPLY_OLD="${REPLY_CMD:-${REPLY:-$*}}";

		}  #awesome 1st pass skip end

		if [[ -n "${*}" ]]
		then
			((${#REPLY})) || REPLY="${*}"  #set buffer for EDIT
			((MTURN+OPTRESUME)) && {
			  ((SKIP_SH_HIST)) || shell_histf "${REPLY_CMD:-$*}"; SKIP_SH_HIST=;
			  [[ -n $HISTFILE ]] && [[ -n $BASH_VERSION ]] && history -a;
			}

			#system instruction prompt
			case "${1:0:32}${2:0:16}" in :*)
				if ((OPTCMPL))
				then 	trim_lf "$*" "+([:])";
				else 	trim_lf "$*" "+([:$IFS])";
				fi; var="$TRIM"; echo >&2;

				case "${1:0:32}${2:0:16}" in

				:::|:::*)  #reset system instruction
					((${#INSTRUCTION}+${#INSTRUCTION_OLD}+${#GINSTRUCTION}+${#INSTRUCTION_CHAT})) && v=reset || v=unset;

					if ((GOOGLEAI))
					then
						((INSTRUCTION_RESET)) && GINSTRUCTION=${GINSTRUCTION:INSTRUCTION_RESET}

						INSTRUCTION_OLD=${GINSTRUCTION:-${INSTRUCTION:-${INSTRUCTION_OLD:-$INSTRUCTION_CHAT}}}
						GINSTRUCTION=${GINSTRUCTION:-${INSTRUCTION_OLD:-$GINSTRUCTION_PERM}}
						GINSTRUCTION_PERM=${GINSTRUCTION:-$GINSTRUCTION_PERM}
					else
						((INSTRUCTION_RESET)) && INSTRUCTION=${INSTRUCTION:INSTRUCTION_RESET} \
						&& ((ANTHROPICAI)) && INSTRUCTION_OLD=${INSTRUCTION_OLD:INSTRUCTION_RESET}

						INSTRUCTION_OLD=${INSTRUCTION:-${INSTRUCTION_OLD:-$INSTRUCTION_CHAT}}
						INSTRUCTION=${INSTRUCTION:-$INSTRUCTION_OLD}

						((ANTHROPICAI)) && INSTRUCTION=
					fi; INSTRUCTION_RESET=;

					_sysmsgf "System Prompt: $v";
					var="${INSTRUCTION:-${GINSTRUCTION:-$INSTRUCTION_OLD}}";
					((${#var})) && _sysmsgf 'INSTRUCTION:' "\`\`${var:0:8192}$( ((${#var}>8192)) && echo '[..]' )''" 2>&1 | foldf >&2;
					;;
				#::)  #unset system prompts
				#	#syntax exceptions
				#	INSTRUCTION= GINSTRUCTION= GINSTRUCTION_PERM=;
				#	((ANTHROPICAI)) && INSTRUCTION_OLD=;  #R#
				#	_sysmsgf "System Prompt: unset";
				#	;;
				::*)  #prepend to system instruction
					((${#var})) && buff=$(exp_txturl "$var") && var=${buff:-$var} buff=;
					((${#var})) && ((INSTRUCTION_RESET+=${#var}+2));

					((${#INSTRUCTION}+${#GINSTRUCTION})) && v=prepend || v=set;
					((ANTHROPICAI)) && ((${#INSTRUCTION_OLD})) && v=prepend;
					((${#var})) || v=unset v=print;

					if ((GOOGLEAI))
					then
						INSTRUCTION_OLD=${GINSTRUCTION:-${INSTRUCTION:-$INSTRUCTION_OLD}}
						GINSTRUCTION=${var}${var:+${NL}${NL}}${GINSTRUCTION:-$INSTRUCTION}
						GINSTRUCTION_PERM=${GINSTRUCTION:-${INSTRUCTION_OLD:-$GINSTRUCTION_PERM}}
					else
						INSTRUCTION_OLD=${INSTRUCTION:-$INSTRUCTION_OLD}
						INSTRUCTION=${var}${var:+${NL}${NL}}${INSTRUCTION}

						((ANTHROPICAI)) && INSTRUCTION_OLD=${var}${var:+${NL}${NL}}${INSTRUCTION_OLD} INSTRUCTION=
					fi;

					_sysmsgf "System Prompt: $v";
					if ((${#INSTRUCTION}+${#GINSTRUCTION}))
					then
						var="${INSTRUCTION:-$GINSTRUCTION}";
						_sysmsgf 'INSTRUCTION:' "\`\`${var:0:8192}$( ((${#var}>8192)) && echo '[..]' )''" 2>&1 | foldf >&2;
					elif ((ANTHROPICAI && ${#INSTRUCTION_OLD}))
					then
						_sysmsgf 'INSTRUCTION:' "\`\`${INSTRUCTION_OLD:0:8192}$( ((${#INSTRUCTION_OLD}>8192)) && echo '[..]' )''" 2>&1 | foldf >&2;
					fi;
					;;
				:*|*)  #prepend to user prompt
					((${#var})) && buff=$(exp_txturl "$var") && var=${buff:-$var} buff=;

					if ((${#var}))
					then 	if ((OPTCMPL))
						then 	PREPEND="${PREPEND}${var}";
						else 	PREPEND="${PREPEND}${PREPEND:+${NL}${NL}}${var}";
						fi;
						_sysmsgf 'User Prompt: prepend';
					else
						echo '(empty)' >&2;
					fi; echo >&2;
					;;
				esac;
				EDIT= PSKIP= SKIP= REPLY= REPLY_OLD= REPLY_CMD_DUMP= REPLY_CMD= buff= var= v=;
				set --; continue;
				;;
			esac;
			((${#PREPEND})) && {
				set -- "${PREPEND}""${*:+${NL}${NL}}""${*:-$REPLY}";  #J#
				REPLY="${PREPEND}""${REPLY:+${NL}${NL}}""${REPLY}";
				PREPEND=;
			}
			REC_OUT="${*}";
		fi

		#insert mode
		if ((OPTSUFFIX)) && [[ "$*" = *${I_TYPE}* ]]
		then 	if ((EPN!=6 && EPN!=12))
			then 	SUFFIX="${*##*${I_TYPE}}";  #slow in bash + big strings
				PREFIX="${*%%${I_TYPE}*}"; set -- "${PREFIX}";
			else 	_warmsgf "Err: Insert mode:" "wrong endpoint (chat cmpls)"
			fi;
			REC_OUT="${REC_OUT:0:${#REC_OUT}-${#SUFFIX}-${#I_TYPE_STR}}"
		#basic text and pdf file, and text url dumps
		elif ((!${#REPLY_CMD_DUMP})) && var=$(is_txturl "$1")  #C#
		then
			RET= REPLY_CMD=$REPLY;
			SKIP_SH_HIST=1 cmdf /cat "$var";
			REPLY_CMD_DUMP=$REPLY REPLY=$REPLY_CMD SKIP_SH_HIST= PSKIP= XSKIP= var=;

			((RET==201)) ||
			if ((${#REPLY_CMD_DUMP})) &&
				((!RET || (RET>180 && RET<220) ))  #!# our exit codes: >180 and <220
			then
			  REPLY_CMD="${REPLY:-$REPLY_CMD}";  #!#
			  ((RET==200)) || [[ "${REPLY:0:128}" = "${REPLY_CMD_DUMP:0:128}" ]] ||
			    REPLY="${REPLY}${NL}${NL}${REPLY_CMD_DUMP}";
			  case "$RET" in
			    202) echo '[bye]' >&2; exit 202;;
			    201) REPLY= XSKIP= REPLY_CMD_DUMP= BAD_RES=;;  #abort
			    200) EDIT=1 REPLY=$REPLY_CMD BAD_RES=;
				 REPLY_CMD_DUMP= WSKIP= XSKIP= SKIP=;  #E#
			         set --; continue 1;;  #redo / abort
			    199) SKIP=1 XSKIP= EDIT=1 REPLY_CMD_DUMP= REPLY_CMD= BAD_RES=;
			    	set --; continue 1;;  #edit in bash readline
			    198) ((OPTX)) || OPTX=2;
			    	SKIP=1 XSKIP= EDIT=1 REPLY_CMD_DUMP= REPLY_CMD= BAD_RES=;
			    	set --; continue 1;;  #edit in text editor
			  esac
			  set -- "${*}${*:+${REPLY_CMD_DUMP:+${NL}${NL}}}${REPLY_CMD_DUMP}";
			  REC_OUT="${*}";

			  #record cmd media in history, request reads them from MEDIA_CMD
			  ((MTURN)) && for var in "${MEDIA_CMD[@]}"
			  do 	[[ $var = *\ * ]] && [[ $var != *\\\ * ]] && var=${var// /\\ };
				REC_OUT="$REC_OUT $var" REPLY="$REPLY $var";
			  done; var=;
			else
			  SKIP=1 EDIT=1 XSKIP= REPLY_CMD_DUMP= REPLY_CMD=;
			  set --; continue 1;  #edit orig input
			fi; RET=;
		#vision / audio-model
		#this condition may be changed to process files directly with media_pathf(),
		#and test the return code, however code must be reviewed in other places.
		elif is_visionf "$MOD" || is_amodelf "$MOD"
		then
			MEDIA=(); MEDIA_IND=();  #rebuilt from the prompt on every pass
			media_pathf "$1";
			((MTURN)) && ((${#MEDIA_CMD[@]})) && {
			for var in "${MEDIA_CMD[@]}"
			do 	[[ $var = *\ * ]] && [[ $var != *\\\ * ]] && var=${var// /\\ };  #escape spaces
				REC_OUT="$REC_OUT $var" REPLY="$REPLY $var";
				set -- "$* $var";
			done;
			#cmd media now live in the prompt text: hand them over, re-parsed on resubmit
			MEDIA=("${MEDIA[@]}" "${MEDIA_CMD[@]}"); MEDIA_IND=("${MEDIA_IND[@]}" "${MEDIA_CMD_IND[@]}");
			MEDIA_CMD=(); MEDIA_CMD_IND=();
			}; var=;
		else 	unset SUFFIX PREFIX;
		fi;
		((TRAP_EDIT)) && continue;

		set_optsf

		#audio-models, record filepath for the transcript of it
		if ((OPTW)) && ((${#REPLY_TRANS} || REGEN<0)) && is_amodelf "$MOD"
		then
			var=${FILEINW/"$HOME"/"~"};
			((OPTW)) &&  #IPC# Remove whisper audio filepath from user prompt
			case \ "${MEDIA[*]}"\  in *\ "${var}"\ *|*\ "${FILEINW}"\ *)
				case "${REC_OUT}" in
					*"${var}") 	REC_OUT=${REC_OUT:0:${#REC_OUT}-${#var}};
							set -- "${1:0:${#1}-${#var}}";;
					*"${FILEINW}") 	REC_OUT=${REC_OUT:0:${#REC_OUT}-${#FILEINW}};
							set -- "${1:0:${#1}-${#FILEINW}}";;
					*"${var}"*|*"${FILEINW}"*)
						REC_OUT=$(sed -e "s/${var}/ /" -e "s/${FILEINW}/ /" <<<"$REC_OUT" || printf '%s' "$REC_OUT");;
				esac;;
			esac; unset var;
			REPLY_OLD="${REPLY_TRANS}${REPLY_TRANS:+${REPLY:+ }}${REPLY}";
			REC_OUT="${REPLY_TRANS}${REPLY_TRANS:+${REC_OUT:+ }}${REC_OUT}";
		fi

		#checksum check I
		while ckpointf ed; ret=$?
			((ret>0))
		do  case "${ret:-0}" in
		      202) exit 202;;
		      200) if sessionf /fork
		          then  break 1;
		          else  continue 1;
		          fi;;
		      199) set -- ;  #edit prompt
		          ((${#REPLY_CMD})) && REPLY=$REPLY_CMD;
		          SKIP_SH_HIST= REPLY_CMD_DUMP= ;
		          SKIP=1 EDIT=1 WSKIP= JUMP= OPTAWE= ;
		          continue 2;;
		      2|1) if ((ret==2))
		          then  _warmsgf 'Err:' "Cannot read history file -- $FILECHAT";
		          else  _warmsgf 'Err:' 'Cannot read checkpoint choice';
		          fi; set -- ;  #edit prompt on errors
		          ((${#REPLY_CMD})) && REPLY=$REPLY_CMD;
		          SKIP_SH_HIST= REPLY_CMD_DUMP= ;
		          SKIP=1 EDIT=1 WSKIP= JUMP= OPTAWE= ;
		          _printbf '[wait]' >&2; read_charf -t 6 >/dev/null; _printbf '      ' >&2;
		          continue 2;;
		      0)  break 1;;
		      #*) exit 1;;
		    esac;
		done; ret= ;

		((MTURN+OPTRESUME)) &&
		if ((EPN==6||EPN==12));
		then 	set_histf "${INSTRUCTION:-$GINSTRUCTION}${*:-$REPLY}";  #mind anthropic
		else 	set_histf "${INSTRUCTION:-$GINSTRUCTION}${Q_TYPE}${*:-$REPLY}";
		fi
		((TRAP_EDIT)) && continue;

		((MAIN_LOOP||TOTAL_OLD)) || ((!(MTURN+OPTRESUME) )) || {
			TOTAL_OLD=$(__tiktokenf "${INSTRUCTION:-${GINSTRUCTION:-${ANTHROPICAI:+$INSTRUCTION_OLD}}}")
			((TRAP_EDIT)) && continue;
		}

		if ((OPTC+RESPONSES_API)) || [[ -n "${RESTART}" ]]
		then 	rest="${RESTART-$Q_TYPE}"
			((OPTC && EPN==0)) && [[ ${HIST:+x}$rest = \\n* ]] && rest=${rest:2}  #!#del \n at start of string
		fi

		if ((JUMP)) || ((${#PREPEND}))
		then 	((OPTCMPL || !EPN)) || rest=;
			set -- "${PREPEND}""${PREPEND:+${*:+${NL}${NL}}}""${*:-$REPLY}";  #J#
			REPLY="${PREPEND}""${PREPEND:+${REPLY:+${NL}${NL}}}""$REPLY";
			REC_OUT="${*}" PREPEND=;
		fi

		var="$(escapef "${INSTRUCTION}")${INSTRUCTION:+\\n\\n}";
		ESC="${HIST}${HIST:+${var:+\\n\\n}}${var}${rest}$(escapef "${*}")";
		INDEX=32 trim_lf "$ESC" "\\n";
		ESC="$TRIM";

		if ((EPN==6||EPN==12))
		then 	#chat cmpls
			if [[ ${*} = *([$IFS]):* ]]
			then 	role=system;
				((EPN==12)) && role=developer;
				((!MOD_REASON)) || ((!OPENAI)) || role=developer;
			else 	role=user;
			fi

			var=system;
			((EPN==12)) && var=developer;
			((MOD_REASON && OPENAI)) && var=developer;
			var=$(unset MEDIA MEDIA_CMD; fmt_ccf "$(escapef "$INSTRUCTION")" "${var}";) && var="${var}${INSTRUCTION:+,${NL}}";

			set -- "${HIST_C}${HIST_C:+,${NL}}${var}$(fmt_ccf "$(escapef "${*}")" "$role")";
		else
			#text cmpls
			if { 	((OPTC+RESPONSES_API)) || [[ -n "${START}" ]] ;} && ((JUMP<2))
			then 	set -- "${ESC}${START-$A_TYPE}"
			else 	set -- "${ESC}"
			fi
		fi; rest= role=;

		for media in "${MEDIA_IND[@]}" "${MEDIA_CMD_IND[@]}"
		do 	((media_i++));
			var=$(_is_audiof "$media" && echo aud || echo img)
			[[ -f $media ]] && media=$(duf "$media");
			_sysmsgf "$var #${media_i}" "${media:0: COLUMNS-6-${#media_i}}$([[ -n ${media: COLUMNS-6-${#media_i}} ]] && printf '\b\b\b%s' ...)";
		done; media= media_i=;

		#delete trailing comma of json object
		#in jumps and awesome prompts
		if ((${#1}>1)) && [[ ${1:${#1}-2} = ','[$' \n'] ]]
		then 	set -- "${1:0:${#1}-2}"$'\n';
		elif ((${#1})) && [[ ${1:${#1}-1} = ',' ]]
		then 	set -- "${1:0:${#1}-1}";
		fi

		if ((!${#1}))
		then 	BLOCK="";  #avoid an empty object
		elif ((EPN==12))  #responses api
		then
			BLOCK="\"input\": [ ${*} ],";
		elif ((EPN==6||EPN==12))
		then 	set -- "$(sed -e '/^[[:space:]]*$/d' <<<"$*" | sed -e '$s/,[[:space:]]*$//')";
			if ((GOOGLEAI))
			then 	BLOCK="\"contents\": [ ${*} ],${BLOCK_CMD}${BLOCK_CMD:+,}";
			else 	BLOCK="\"messages\": [ ${*} ],";
			fi
		else
			if ((GOOGLEAI))
			then 	BLOCK="\"contents\": [{ \"parts\":[{ \"text\": \"${*}\" }] }],";
			else 	BLOCK="\"prompt\": \"${*}\",";
			fi
		fi

		if ((EPN==12))  #responses api, limited support
		then
			case "${MOD##*[/]}" in
				*-deep-research*)  #requires at least web search tool
					#((${#BLOCK_CMD})) || BLOCK_CMD="\"tools\": [{\"type\": \"web_search_preview\",\"search_context_size\": \"medium\"}]";
					((${#BLOCK_CMD})) || REPLY= REPLY_OLD= OPTX= SKIP= PSKIP= JUMP= cmdf /g "${REPLY:-web_search_enable}";
					;;
			esac;

			BLOCK="{
$(
  ((OPTMAX_NILL)) || echo "\"max_output_tokens\": $OPTMAX,"
  ((TRUNCATION_DISABLE)) || echo "\"truncation\": \"auto\",";  #def: disabled

  ((${VERBOSITY:+1}0)) && echo "\"text\": { \"format\": { \"type\": \"text\" }, \"verbosity\": \"${VERBOSITY:-medium}\" },"

  if ((${REASON_EFFORT:+1}0))
  then
    echo "\"reasoning\": { \"effort\": \"${REASON_EFFORT:-high}\"$( ((OPENAI)) && echo ", \"summary\": \"auto\"" ) },";
  fi  #summary: auto, concise, or detailed

  #((${#INSTRUCTION}+${#INSTRUCTION_OLD})) &&  #we set this in the messages array (as sys/dev)
  #echo "\"instructions\": \"$(escapef "${INSTRUCTION:-$INSTRUCTION_OLD}")\","
  #https://platform.openai.com/docs/guides/text#message-roles-and-instruction-following
  #https://platform.openai.com/docs/guides/deep-research#prompting-deep-research-models
)
$BLOCK
$STREAM_OPT $OPTT_OPT $OPTP_OPT $OPT_REPEAT_OPT $OPT_MINP_OPT
$XAI_GUIDELINES_OPT
\"model\": \"$MOD\"${BLOCK_CMD:+,$NL}${BLOCK_CMD}${BLOCK_USR:+,$NL}${BLOCK_USR}
}"
	#note: responses api stream_options and reasoning_effort are different from completions api!
	#note: add 'include_obfuscation: false' if this option becomes available!

		elif ((GOOGLEAI))
		then
    			var="  $( ((OPTMAX_NILL)) || echo "\"maxOutputTokens\": ${OPTMAX}," )
  $(
    ((${REASON_EFFORT:+1}0)) || exit;
    if [[ ${REASON_EFFORT} = *[!0-9-]* ]]
    then  echo "\"thinkingConfig\": { \"thinkingLevel\": \"${REASON_EFFORT:-high}\", \"includeThoughts\": true },";
    else  echo "\"thinkingConfig\": { \"thinkingBudget\": ${REASON_EFFORT:--1}, \"includeThoughts\": true },";
    fi
  )
  ${OPTSTOP/stop/stopSequences} ${OPTP_OPT/_p/P}
  ${OPT_REPEAT_OPT} ${OPT_MINP_OPT/_p/P}
  ${OPTKK_OPT/_k/K} ${OPTT_OPT}
  ${BLOCK_USR}"
    			[[ "${var:0:320}" = *[!$IFS]* ]] &&
			var="\"generationConfig\": {${NL}${var%%,*([$'\n '])}${NL}  },";
			BLOCK="{
$(
  ((${#GINSTRUCTION}+${#GINSTRUCTION_PERM})) && echo "\"systemInstruction\": { \"role\": \"system\", \"parts\": [ { \"text\": \"$(escapef "${GINSTRUCTION:-$GINSTRUCTION_PERM}")\" } ] },"
)
$BLOCK
$var
\"safetySettings\": [
  {\"category\": \"HARM_CATEGORY_DANGEROUS_CONTENT\",
    \"threshold\": \"BLOCK_NONE\"},
  {\"category\": \"HARM_CATEGORY_SEXUALLY_EXPLICIT\",
    \"threshold\": \"BLOCK_NONE\"},
  {\"category\": \"HARM_CATEGORY_HATE_SPEECH\",
    \"threshold\": \"BLOCK_NONE\"},
  {\"category\": \"HARM_CATEGORY_HARASSMENT\",
    \"threshold\": \"BLOCK_NONE\"}
    ]
}"; var=;
#PaLM: HARM_CATEGORY_UNSPECIFIED HARM_CATEGORY_DEROGATORY HARM_CATEGORY_TOXICITY HARM_CATEGORY_VIOLENCE HARM_CATEGORY_SEXUAL HARM_CATEGORY_MEDICAL HARM_CATEGORY_DANGEROUS
#"generationConfig": {
#    "thinkingConfig": {
#          "thinkingBudget": 1024
#          # Thinking off:
#          # "thinkingBudget": 0
#          # Turn on dynamic thinking:
#          # "thinkingBudget": -1
#  }  }
		elif ((OLLAMA))
		then
			BLOCK="{
$(
  ((EPN!=6 && EPN!=12)) && ollama_mediaf && printf '%s' ','
  ((EPN!=6 && EPN!=12)) && echo "\"system\": \"$(escapef "${INSTRUCTION:-$INSTRUCTION_OLD}")\","
)
$BLOCK
\"model\": \"$MOD\", $STREAM_OPT $OPT_KEEPALIVE_OPT
\"options\": {
  $( ((OPTMAX_NILL)) && echo "\"num_predict\": -2" || echo "\"num_predict\": $OPTMAX" ),
  $OPTT_OPT $OPTSEED_OPT
  $OPTA_OPT $OPTAA_OPT $OPTP_OPT $OPTKK_OPT
  ${OPT_REPEAT_OPT/repetition/repeat} $OPT_MINP_OPT
  $OPTSTOP
  \"num_ctx\": ${MODMAX}${BLOCK_USR:+,$NL}${BLOCK_USR}
  }
}"
#https://www.reddit.com/r/ollama/comments/1e4hklk/how_does_num_predict_and_num_ctx_work/
		else
			BLOCK="{
$(
  ((ANTHROPICAI)) && ((EPN!=6 && EPN!=12)) && max="max_tokens_to_sample" || max="max_tokens"
  ((xRESPONSES_APIx)) && max="max_completion_tokens"
  case "${MOD##*[/]}" in gpt-[5-9]*|gpt-oss*|o[1-9]*|codex-mini*|codex*)
          max="max_completion_tokens";;
  esac
  ((OPTMAX_NILL && (EPN==6||EPN==12) && !ANTHROPICAI)) ||
  echo "\"${max:-max_tokens}\": $OPTMAX,"
  #compat issues: anthropicai, mistralai, novitaai
  #compat fine: localai, deepseek, groq, grok, openrouter
  #unaffected: ollama, googleai

  ((${REASON_EFFORT:+1}0)) &&
  if ((MISTRALAI))
  then
  	if ((MISTRALAI_REASONING_CONTROL_DISABLE<0))
	then   echo "\"prompt_mode\": null,";
  	elif ((!MISTRALAI_REASONING_CONTROL_DISABLE))
	then   echo "\"prompt_mode\": \"reasoning\",";
	fi
	# no reasoning_effort field in json response.
	# current reasoning models: magistral-{small,medium}-latest
	# opt out of the default system prompt by setting prompt_mode to null.
	#ideally, Mistral API and Anthropic API (extended thinking)
	#would use their own reasoning system prompts
	#had we disabled ours in the request block.
  elif ((ANTHROPICAI))
  then
	if is_claude_new_thinkingf "${MOD##*[/]}" && [[ $REASON_EFFORT = *[!0-9]* ]]
	then
		echo "\"thinking\": { \"type\": \"adaptive\" },";
		echo "\"output_config\": { \"effort\": \"${REASON_EFFORT:-high}\" },";
	else
		budget=${REASON_EFFORT//[!0-9]}; ((budget>=1024)) || budget=16000;
		((budget<OPTMAX)) || budget=$((OPTMAX>2048 ? OPTMAX-1024 : 1024));
		echo "\"thinking\": { \"type\": \"enabled\", \"budget_tokens\": ${budget} },";
	fi;
	#effort parameter works alongside the thinking token budget when extended thinking is enabled
	#https://platform.claude.com/docs/en/build-with-claude/adaptive-thinking
  elif ((OPENROUTER))
  then
	#openrouter unified reasoning object: effort string or token budget
	if [[ $REASON_EFFORT = *[!0-9]* ]]
	then  echo "\"reasoning\": { \"effort\": \"${REASON_EFFORT}\" },";
	else  echo "\"reasoning\": { \"max_tokens\": ${REASON_EFFORT} },";
	fi
  else
	#DeepSeek newer models
	#((DEEPSEEK)) && ((${REASON_EFFORT:+1})) &&
  	#echo "\"thinking\": {\"type\": \"enabled\"},"  #api defaults
	#https://api-docs.deepseek.com/guides/thinking_mode

  	#OpenAI
  	echo "\"reasoning_effort\": \"${REASON_EFFORT:-high}\","
  fi

  if ((${VERBOSITY:+1}0))
  then 	echo "\"verbosity\": \"${VERBOSITY:-medium}\",";
  fi

  is_amodelf "$MOD" &&
  if ((OPTW+OPTZ))
  then  printf '"modalities": ["text", "audio"], "audio": { "voice": "%s", "format": "%s" },' "${OPTZ_VOICE:-echo}" "${OPTZ_FMT:-pcm}"
  else  printf '"modalities": ["text"],'
  fi

  ((ANTHROPICAI+MISTRALAI+LOCALAI)) || ((!STREAM)) ||
    case "${MOD##*[/]}" in
      *[Mm]i[xs]tral*|*[Mm]inistral*|*[Pp]ixtral*|*[Cc]odestral*|*[Dd]evstral*|*[Cc]laude*) :;
        ;;
      *)  ((EPN && OPENAI)) &&
            echo "\"stream_options\": {\"include_usage\": true, \"include_obfuscation\": false}," ||
	    echo "\"stream_options\": {\"include_usage\": true},";
	;;
    esac

  if ((ANTHROPICAI))
  then
    if ((EPN==6||EPN==12)) && ((${#INSTRUCTION_OLD})) && ((ANTHROPICAI_CACHE_CONTROL_DISABLE<=0))
    then
      echo "\"system\": [ { \"type\": \"text\", \"text\": \"$(escapef "$INSTRUCTION_OLD")\", \"cache_control\": {\"type\": \"ephemeral\"${ANTHROPICAI_CACHE_CONTROL_TTL:+, \"ttl\": \"${ANTHROPICAI_CACHE_CONTROL_TTL:-5m}\"} } } ],";
    elif ((EPN==6||EPN==12)) && ((${#INSTRUCTION_OLD}))
    then
      echo "\"system\": \"$(escapef "$INSTRUCTION_OLD")\",";
    fi
  fi
)
$BLOCK $OPTSUFFIX_OPT
$OPT_REPEAT_OPT $OPT_MINP_OPT
$STREAM_OPT $OPTA_OPT $OPTAA_OPT $OPTP_OPT $OPTKK_OPT
$OPTT_OPT $OPTSEED_OPT $OPTN_OPT $OPTSTOP
$XAI_GUIDELINES_OPT
\"model\": \"$MOD\"${BLOCK_CMD:+,$NL}${BLOCK_CMD}${BLOCK_USR:+,$NL}${BLOCK_USR}
}"
		fi

		(( (OPTC+RESPONSES_API) || (STURN && (EPN==6||EPN==12) ) )) &&
			[[ -t 2 && -t 1 ]] && echo >&2;

		#move cursor to the end of user input in previous line
		if test_cmplsf && ((!JUMP))
		then 	if ((${#MEDIA_IND[@]}+${#MEDIA_CMD_IND[@]}+${#REPLY_CMD_DUMP}))
			then
			  echo >&2;
			elif ((OPTSUFFIX && ${#SUFFIX}))
			then  #insert mode, print last line of reply
			  _p_linerf "$PREFIX"; var=0;
			elif ! ((ANTHROPICAI && EPN==0))
			then
			  buff=$(sed -n '$p' <<<$REPLY)
			  printf "\\e[A\\e[$((${#buff} % COLUMNS))C" >&2;
			  if ((OPTC+RESPONSES_API))
			  then 	printf '%b' "${START-$A_TYPE}" >&2;
			  else 	printf '%b' "$START" >&2;
			  fi; var=0;
			else  var=$OPTFOLD;
			fi;
		else
			((${#START})) && printf "${YELLOW}%b\\n" "$START" >&2;
			var=$OPTFOLD;
		fi
		((TRAP_EDIT)) && continue;
		trap 'exit 130' INT;
		TRAP_WEDIT= TRAP_EDIT= REPLY_CMD_DUMP=;

		#request and response prompts
		SECONDS_REQ=${EPOCHREALTIME:-$SECONDS} SECONDS_REQ=${SECONDS_REQ/,/.}
		((OLLAMA)) && base_url=$BASE_URL BASE_URL=$OLLAMA_BASE_URL;

		#request
		if ((${#BLOCK}>96000))  #96KB
		then 	buff="${FILE%.*}.block.json"
			printf '%s\n' "$BLOCK" >"$buff"
			BLOCK="@${buff}" OPTFOLD=$var promptf
		#https://stackoverflow.com/questions/19354870/bash-command-line-and-input-limit
		else 	OPTFOLD=$var promptf
		fi; RET_PRF=$? RET=;
		((OPTEXIT>1)) && exit $RET_PRF;

		((RET_PRF==200)) || REPLY_OLD="${REPLY:-$REPLY_OLD}";  #I#

		((OLLAMA)) && BASE_URL=$base_url;
		buff= base_url=;

		((STREAM)) && ((MTURN || EPN==6 || EPN==12)) && echo >&2;
		if ((RET_PRF>120 && !STREAM)) || ((RET_PRF==200))  #opt -V ctr-d redo
		then 	((${#REPLY_CMD})) && REPLY=$REPLY_CMD;
			PSKIP= JUMP= OPTE= SKIP=1 EDIT=1 RET_PRF= RET_APRF= BLOCK_CMD= OPTAWE= SKIP_SH_HIST=;
			set --; continue;  #B#
		fi
		((RET_PRF>120)) && INT_RES='#';

		#record to hist file
		if 	if ((STREAM))
			then 	ans=$(prompt_pf -r -j "$FILE"; echo x)
				ans=$(escapef "${ans:0:${#ans}-1}")
				((OLLAMA+LOCALAI)) ||  #OpenAI, MistralAI, and Groq
				tkn=( $(
				  if ((GROQAI))
				  then
				    jq -rs ".[-1]" "$FILE" | response_tknf;
				    grep -F -e 'x_groq' "$FILE" |
				      jq -rs '.[-1].x_groq.usage | (.completion_time,.completion_tokens/.completion_time)';  #tkn rate
				  else
				    ((ANTHROPICAI)) && ind="" || ind="-1";
				    jq -rs ".[${ind}]" "$FILE" | response_tknf;
				  fi
				) )  #[0]input_tkn  [1]output_tkn  [2]reason_tkn
				     #[3]time       [4]cmpl_time   [5]tkn_rate  [6]cached_tkn
				((tkn[0]+tkn[6]&&tkn[1])) 2>/dev/null || ((OLLAMA)) || {
				  tkn_ans=$(
				  	((EPN==6||EPN==12)) && A_TYPE=;
				  	OPTV=97 __tiktokenf "${A_TYPE}${ans}" );
				  ((tkn_ans)) && ((tkn_ans+=TKN_ADJ)); ((MAX_PREV+=tkn_ans));
				  tkn=();  #TOTAL_OLD=;
				};
			else
				{ ((ANTHROPICAI && EPN==0)) && tkn=(0 0) ;} ||
				((OLLAMA)) || tkn=( $(
					jq "." "$FILE" | response_tknf;
					((GROQAI)) &&
					  jq -r '.usage | (.completion_time, .completion_tokens/.completion_time)' "$FILE";  #tkn rate
					) )
				ans= buff= n= var=; ((OPTN)) || var=1;
				for ((n=0;n<OPTN+var;n++))  #multiple responses
				do 	buff=$(INDEX=$n prompt_pf -r "$FILE"; echo x)
					buff=$(escapef "${buff:0:${#buff}-1}")
					ans="${ans}"${ans:+${buff:+\\n---\\n}}"${buff}" var=
				done
			fi

			if ((OLLAMA))
			then
				tkn=( $(
				  jq -r -s '.[-1]|
				    .prompt_eval_count//"0",
				    .eval_count//"0",
				    "0",
				    .created_at//"0",
				    (.eval_duration/1000000000)?,
				    (.eval_count/(.eval_duration/1000000000)?)?' "$FILE"
				) );
				((STREAM)) && ((MAX_PREV+=tkn[1]));
			fi


			#prepare for counts
			#output tokens (assistant and total tokens)
			if ((XAI))
			then
				#tkn[2]=0;
				[[ ${MOD##*[/]} = grok-3-mini* ]] && ((tkn[2]*=-1)) || tkn[2]=0;

				#output_tokens DO NOT include reasoning_tokens.
				#only grok-3-mini returns reasoning_content.
				#grok-3, grok-4 and grok-4-fast-reasoning do not return
				#reasoning_content. It may optionally return
				#encrypted reasoning content instead.
				#https://docs.x.ai/docs/guides/reasoning
				#https://dev.to/maximsaplin/grok-3-api-reasoning-tokens-are-counted-differently-197
			elif ((DEEPSEEK))
			then
				[[ ${MOD##*[/]} = *deepseek-r* ]] && tkn[2]=0;

				#do not deduct thinking tokens from total
				#when thinking text is available.
			elif ((ANTHROPICAI))
			then
				#normalise: cached ⊂ input (Anthropic reports them apart)
				((tkn[0]+=tkn[6]));

				[[ ${MOD##*[/]} = *claude-3-7-sonnet* ]] && tkn[2]=0;

				#Claude 3.7 Sonnet shows thinking, others dont,
				#deduct reasoning from count for Claude 4+
			elif ((MISTRALAI))
			then
				#tkn[2]=0;
				[[ $MOD = *magistral* ]] && tkn[2]=0;

				#thinking visible (magistral),
				#only included in output_tokens
			elif ((OPENAI))
			then 	:;
				#reasoning summary counts as normal tokens (30/sep/2026).
				#we dont receive any reasoning output,
				#so lets deduct reasoning_tokens from output_tokens.
				#no adjustments are required for responses endpoint here.
				##((EPN==12)) && tkn[2]=0;

				# [[ $MOD = gpt-[4-9]o* ]] && tkn[2]=0;
				# [[ $MOD = o[1-9]*     ]] && tkn[2]=0;
				# [[ $MOD = gpt*-oss*   ]] && tkn[2]=0;
				#no full reasoning, but we request its summary
			elif ((GOOGLEAI))
			then
				:  #deduct
				#((tkn[2]*=-1));  #add
				((!tkn[2])) || tkn[2]=0;  #dont deduct
				# candidatesTokenCount excludes thoughtsTokenCount

				#independent thoughts_token_count.
				#
				#do not deduct thinking tokens from total
				#when thinking text is NOT available,
				# + not included in output_tokens,
				# + counted separately from output_tokens.
				#
				# BUT we ask for thoughts!
			else
				#((OPENROUTER)) || ((GROQAI)) || ((OLLAMA)) || ((LOCALAI))

				case "${MOD##*[/]}" in
					#deduct reasoning from output tokens
					*non-reasoning*|*non-thinking*|claude-3[.-][0-6]*|\
					gpt-[5-9]*-chat*|chatgpt-[1-9]*|gpt-4*-nano*)  #V#
					    :;
					;;
					#add reasoning to output tokens
					*grok-3-mini*)
						((tkn[2]*=-1));
					;;
					#do not deduct reasoning from output tokens
					*grok-*|*deepseek-r*|*claude-3[.-]7-sonnet*|\
					*magistral*|*mistral*|*gemini*|\
					gpt-[4-9]o*|o[1-9]*|gpt*-oss*)

					    ((!tkn[2])) || tkn[2]=0;
					;;
					*)  :;  #default -- do not unset
					;;  #(deduct reasoning from output tokens)

				esac
			fi

		# Deduct reasoning tokens from output tokens?  #table 1
		# DEDUCT: leave tkn[2] set, when reasoning invisible
		#         but counted as output tokens, or when reasoning
		#         visible and counted apart from output tokens.
		# DO NOT: unset tkn[2], when reasoning visible and
		#         counted as output tokens.
		#
		#            | deduct | dont   | include | note
		# OpenAI     |   x    |   s    |         | reasoning not visible, but we request summary (responses api only)
		# xAI        |        |   x    |         | reasoning not visible, output_tokens dont include reasoning_tokens
		# MistralAI  |        |   x    |         | thinking visible (magistral), only included in output_tokens
		# Anthropic  |   x    |   s    |         | thinking not visible, except for claude-3-7-sonnet, but we request summary claude-opus-4+, only in output_tokens
		# GoogleAI   |        |   x    |   s     | thinking not visible, only in thoughts_token_count, but we ask for thoughts
		# DeepSeek   |        |   x    |         | thinking visible, thinking count is also included in completion_tokens
		# OpenRouter, GitHub, GroqAI, Ollama, LocalAI are upstream-dependent.
		#
		# we dont process json in a way that checks if response has or not reasoning content!
		# our best shot is to go provider-wise and then exception-wise by model.
		# still cannot guarantee recorded token count accuracy when using reasoning.

			#use the assistant-row fallback for the rolling total
			((tkn[1]>0 && tkn[2]>=tkn[1])) && tkn[2]=0;

			#audio-model: audio only response
			if ((OPTZ)) && ((!${#ans})) && is_amodelf "$MOD"  #((!RET_APRF))
			then 	read ans < <(jq -r '(.message|select(.audio.data != null)|.audio.id)//(.choices|.[]?|select(.delta.audio.data != null)|.delta.audio.id)//empty' "$FILE" 2>/dev/null);
				#audio-id is not implemented
			fi


			#print error msg on bad response
			if ((!${#ans})) && ((RET_PRF<120))
			then
				((STREAM)) && file=$FILESTREAM || file=$FILE;

				jq -e '.' "$file" >&2 2>/dev/null ||
				{ ((STREAM)) && jq -e '.' "$FILE" >&2 2>/dev/null ;} ||
				cat -- "$file" >&2 || ((OPTCMPL)) || ! _warmsgf 'Err';

				_warmsgf "(response empty)";
				[[ -t 1 ]] && ((${#REPLY}>COLUMNS*LINES)) && {
					_printbf '\wait\' >&2;
					read_charf -t 2 >/dev/null 2>&1;
					_printbf '      ' >&2;
				};  #U#
				unset file;
			fi;

			BAD_RES= PSKIP=;
			((${#tkn[@]}>1 || STREAM)) && ((${#ans})) && ((MTURN+OPTRESUME))
		then
			#prepare answer string
			ANS_OLD="$(unescapef "$ans")"
			ans="${A_TYPE##$SPC1}${ans}"
			((${#SUFFIX})) && ans="${ans}$(escapef "${SUFFIX}")" ANS_OLD="${ans}${SUFFIX}"

			#checksum check II
			while ckpointf; ret=$?
				((ret>0))
			do  case "${ret:-0}" in
			      202) exit 202;;
			      200) if sessionf /fork
			          then  break 1;
			          else  continue 1;
			          fi;;
			      199|2|1) case "${ret:-0}" in
			          199) _warmsgf 'Err:' 'Cannot edit user prompt at this point';;
			          2)  _warmsgf 'Err:' "Cannot read history file -- $FILECHAT";;
			          1)  _warmsgf 'Err:' 'Cannot read checkpoint choice';;
			          esac;  #errors
			          _printbf '[wait]' >&2; read_charf -t 6 >/dev/null; _printbf '      ' >&2;
			          [[ -r $FILECHAT && -s $FILECHAT ]] || exit 1;
			          if sessionf /fork
			          then  break 1;
			          else  continue 1;
			          fi;;
			      0)  break 1;;
			      #*) exit 1;;
			    esac;
			done; ret= ;

			#prepare token arithmetics
			((MAX_PREV>0)) || MAX_PREV=;
			((TOTAL_OLD>0)) || TOTAL_OLD=${MAX_PREV:-$TKN_PREV};


			#session setup
			((BREAK_SET)) && _break_sessionf;

			#system
			if ((ANTHROPICAI && (EPN==6||EPN==12) && (BREAK_SET || INSTRUCTION_RESET) && ${#INSTRUCTION_OLD}))
			then
			    push_tohistf "$(escapef ":$INSTRUCTION_OLD")" $( ((MAIN_LOOP)) || echo $TOTAL_OLD )
			elif ((${#INSTRUCTION}+${#GINSTRUCTION}))
			then
			    push_tohistf "$(escapef ":${INSTRUCTION:-$GINSTRUCTION}")" $( ((MAIN_LOOP)) || echo $TOTAL_OLD )
			fi
			#awesome prompts usually set as instruction

			#user
			((OPTAWE)) ||
			push_tohistf "$(escapef "${Q_TYPE##$SPC1}${REC_OUT}")" \
			  "$(( (tkn[0]-TOTAL_OLD)>0 ? (tkn[0]-TOTAL_OLD) : 0 ))" \
			  "${tkn[3]}";

			#assistant
			push_tohistf "$ans" \
			  "$(( (${tkn[1]:-${tkn_ans:-0}}-tkn[2])>0 ? (${tkn[1]:-${tkn_ans:-0}}-tkn[2]) : (${tkn[1]:-${tkn_ans:-0}}) ))" \
			  "${tkn[3]}" \
			  || OPTC= RESPONSES_API= OPTRESUME= OPTCMPL= MTURN=;

			((MTURN+OPTRESUME)) && ckmarkf;

		# Deduct or include cached_tokens in input_tokens?
		# Are cached_tokens included in input_tokens?  #table 2
		#
		#            | deduct | neutral | include | note
		# OpenAI     |        |   x     |         | cached_tokens as subset of prompt_tokens
		# xAI        |  x     |   .     |         | text_tokens as the total prompt tokens (including cached)
		#  >>        |        |         |         |  instead of just non-cached tokens (bug?)
		# MistralAI  |        |   x     |         | visible reasoning tokens included in output_tokens
		# Anthropic  |        |         |  x      | requires manual activation (implemented)
		# GoogleAI   |        |         |  x      | cached tokens not a subset of input tokens,
		#  >>        |        |         |         |   requires manual activation -- openrouter requires manual breakpoints
		# DeepSeek   |        |   x     |         | follows openai json scheme, automatic caching (under prompt_tokens_details)
		# GroqAI     |        |   x     |         | cached_tokens is a subset of prompt_tokens
		# OpenRouter, GitHub, Ollama, LocalAI are upstream-dependent.
		#
		#its inevitable when using cached token counts, that
		#provider special cached tokens are injected (usually not billed).

			#xAI: cached tokens + extra cached tokens  included in input tokens
			#alternative way to calculate previous session tokens
			if ((XAI)) && ((tkn[6]>0)) && ((MAX_PREV+TOTAL_OLD))  && ((${#HIST}<4096*4))
			then
				#[testing hack code]
				(( TOTAL_OLD = tkn[0] - tkn[6] + tkn[1] - tkn[2] + ( (MAX_PREV > TOTAL_OLD) ? MAX_PREV : TOTAL_OLD) ))
				#when this is blocked, xai api record will bump a few hundred tokens (cached server-side tokens)

			##GoogleAI: cached tokens ARE ALREADY included in input tokens
			#elif ((GOOGLEAI)) && ((tkn[6]>0))  # (disabled)
			#then  #otherwise...
			#	(( TOTAL_OLD = tkn[0] + tkn[6] + tkn[1] - tkn[2] ))
			#	#the cached token count will be in cached_content_token_count.
			#
			##promptTokenCount The total number of tokens in the prompt. This includes any text, images, or other media
			##provided in the request. When cachedContent is set, this also includes the number of tokens in the cached content.
			##https://docs.cloud.google.com/gemini-enterprise-agent-platform/reference/rest/v1/GenerateContentResponse
			##Gemini 4 Carbon implicit caching minimum of 4,096 tokens
			##OpenAI: cached tokens (history) included in input tokens

			else
				#OpenAI, Mistral, Groq, DeepSeek
				(( TOTAL_OLD = tkn[0] + tkn[1] - tkn[2] ))
				# cached ⊂ input
			fi
			#[0]input_tokens  [1]output_tokens  [2]reasoning_tokens  [6]cached_tokens

			MAX_PREV=$TOTAL_OLD;
			((TOTAL_OLD>0)) || TOTAL_OLD= MAX_PREV=;
			HIST_TIME= BREAK_SET=;
		elif ((MTURN))
		then
			[[ -t 1 ]] && ((RET_PRF<120)) && {
				_printbf '[wait]' >&2;
				((OPTX)) && read_charf -t 6 >/dev/null;
				((!OPTX)) && ((${#REPLY}>COLUMNS*LINES)) && read_charf -t 4 >/dev/null;
				_printbf '      ' >&2;
			};  #U#

			((OPTW)) && RESUBW=1 TRAP_WEDIT=1;
			((${#REPLY_CMD})) && REPLY=$REPLY_CMD;
			BAD_RES=1 SKIP=1 EDIT=1;
			unset PSKIP JUMP REGEN REPLY_CMD INT_RES MEDIA MEDIA_IND SUFFIX OPTE BLOCK_CMD OPTAWE;
			set --; continue;
		fi;
		((MEDIA_IND_LAST = ${#MEDIA_IND[@]} + ${#MEDIA_CMD_IND[@]}));
		unset MEDIA MEDIA_CMD MEDIA_IND MEDIA_CMD_IND INT_RES GINSTRUCTION REGEN JUMP PSKIP OPTE BLOCK_CMD OPTAWE;
		SKIP_SH_HIST=;

		((OPTLOG)) && (usr_logf "$(unescapef "${ESC}\\n${ans}")" > "$USRLOG" &)
		((RET_PRF>120)) && { PSKIP= JUMP= SKIP=1 EDIT=1 RET_PRF= RET_APRF= BLOCK_CMD= SKIP_SH_HIST=;
			set --; continue ;}  #B# record whatever has been received by streaming

		#auto detect markdown in response
		if ((!NO_OPTMD_AUTO)) && ((!OPTMD)) && ((!OPTEXIT)) &&
			((OPTC+RESPONSES_API)) && ((MTURN)) && is_mdf "${ans}"
		then
			printf "\\n${INV/0;/1;}%s${NC}\\n" '[markdown]' >&2;
			MD_AUTO=1 cmdf /markdown;
		fi

		#fix Groq token rate always shows 0.00  #should check Groqs response_tknf()
		((GROQAI && ${#tkn[@]}>8)) && tkn[4]=${tkn[7]:-${tkn[4]}} tkn[5]=${tkn[8]:-${tkn[5]}};

		if ((OLLAMA+GROQAI)) && ((${#tkn[@]}>=5))  #token generation rate
		then  #[0]tokens  [1]response_secs  [2]tkn_rate
			TKN_RATE=( "${tkn[1]}" "$(printf '%.2f' "${tkn[4]}")" "$(printf '%.2f' "${tkn[5]}")" )
		elif 	[[ ${tkn[1]:-$tkn_ans} = *[1-9]* ]]
		then
			var=${EPOCHREALTIME:-$SECONDS};
			TKN_RATE=( "${tkn[1]:-$tkn_ans}" "$(bc <<<"scale=8; ${var/,/.} - $SECONDS_REQ")"
			"$(bc <<<"scale=2; ${tkn[1]:-${tkn_ans:-0}} / (${var/,/.}-$SECONDS_REQ)")" )
		fi;

		if ((OPTW)) && ((!OPTZ))
		then
			SLEEP_WORDS=$(wc -w <<<"${ans}");
			((STREAM)) && ((SLEEP_WORDS=(SLEEP_WORDS*2)/3));
			((++SLEEP_WORDS));
		elif ((OPTZ)) && is_amodelf "$MOD" && {
			var=$(set_fnamef "${FILEOUT_TTS%.*}.${OPTZ_FMT}") ||
			  ! _warmsgf 'Err:' "Cannot assign valid filename for TTS";
			}
		then
			FILEOUT_TTS=$var;
			_sysmsgf 'TTS:' 'Wrapping PCM in WAV...';

			jq -r '(.choices|.[0]?|.message.audio.data)//(.choices|.[0]?|.delta.audio.data)//empty' "$FILE" |
			{ 	base64 -d || base64 -D ;} >"$FILEOUT_TTS" || rm -v -- "$FILEOUT_TTS" >&2;

			if [[ -s $FILEOUT_TTS ]] && case "$OPTZ_FMT" in pcm16|pcm|raw) 	:;; *) 	false;; esac &&
				var=$(set_fnamef "${FILEOUT_TTS%.*}.wav")
			then
				if command -v ffmpeg >/dev/null 2>&1
				then 	ffmpeg -y -hide_banner -f s16le -ar 24000 -ac 1 -i "$FILEOUT_TTS" "$var";
				elif command -v sox >/dev/null 2>&1
				then 	sox -r 24000 -b 16 -e signed-integer -c 1 -L -t raw "$FILEOUT_TTS" "$var";  #--clobber
				elif command -v lame >/dev/null 2>&1
				then 	lame --decode -r -m m -s 24 --bitwidth 16 --little-endian --signed "$FILEOUT_TTS" "$var";
				#elif command -v ecasound >/dev/null 2>&1
				#then 	ecasound -f:s16_le,1,24000 -i "$FILEOUT_TTS" -o "$var";  #.raw only
				else 	false;
				fi >/dev/null 2>&1 || { [[ ! -e "$var" ]] || rm -f -- "$var"; ! _warmsgf 'Err:' 'ffmpeg/sox/lame -- pcm to wav' ;}

				[[ -s $var ]] && FILEOUT_TTS=$var;
				[[ ! -e $var ]] || du -h "$var" >&2 2>/dev/null || _sysmsgf 'TTS File:' "${var/"$HOME"/"~"}";
			fi
			#Audio formats
			#    raw 16 bit PCM audio at 24kHz, 1 channel, little-endian
			#    G.711 at 8kHz (both u-law and a-law)
			#https://platform.openai.com/docs/guides/realtime#audio-formats

			ok=-1;
			for ((m=1;m<2;++m))
			do 	((++ok)); ((ok<10)) || break;
				((RET_APRF)) && var=8 || var=3;  #3+1 secs
				echo >&2; _warmsgf 'Replay?' 'N/y/[w]ait ' '';  #!# #F#
				for ((n=var;n>-1;n--))
				do 	printf '%s\b' "$n" >&2
					if (( (!STREAM && !ok) || RET_APRF)) && { 	RET_APRF= var="y"; printf 'y\n' >&2 ;} ||
						var=$(NO_CLR=1 read_charf -t 1 </dev/tty)
					then 	case "$var" in
						[Q]) 	echo '[bye]' >&2; exit 202;;
						[RrYy]|$'\t') WSKIP= m=0; break 1;;
						[PpWw]|[$' \e']) printf '%s' waiting.. >&2;
							read_charf >/dev/null;
							WSKIP= m=0; break 1;;  #wait key press
						*) 	((OPTW && n && !${#var})) && WSKIP=2 || WSKIP=;  #H#
							n=-1 var=; break 1;;
						esac;
					fi; ((n)) || echo >&2;
				done; _clr_lineupf $((7+1+11));  #!#
				((n<0)) && [[ ${var:0:512} != *[!$IFS]* ]] && break;

				if [[ -s $FILEOUT_TTS ]]
				then 	m=0; cmdf /replay;
				else 	[[ ! -e $FILEOUT_TTS ]] || rm -v -- "$FILEOUT_TTS" >&2;
					_warmsgf 'Err:' 'audio-model output' $'\n\n';
				fi
			done; unset RET_APRF ok var m n;
		elif ((OPTZ)) && ! is_amodelf "$MOD"
		then
			ans=${ans:2};
			#detect and remove possible markdown from $ans to avoid some tts glitches
			if [[ OPTMD -gt 0 || \\n$ans = *\\n@(\#\ |[\*-]\ |\>\ )* ]]
			then 	ans_tts=${ANS_OLD:-$(unescapef "$ans")} &&
				ans_tts=$( unmarkdownf <<<"$ans_tts" || if command -v pandoc >/dev/null 2>&1; then pandoc --from markdown --to plain <<<"$ans_tts"; fi ) 2>/dev/null;
 				ans_tts=$(escapef "$ans_tts");
			fi

			#tts input must be escaped
			trap '' INT;
			ttsf "${ZARGS[@]}" "${ans_tts:-$ans}";
			trap 'exit 130' INT;
		fi
		if ((OPTW))
		then 	#whisper auto context for better transcription / translation
			#whisper context should ideally be unescaped
			WCONTEXT="${WCONTEXT:-${HIST}}"$'\n\n'"${REPLY:-$*}"$'\n\n'"${ans}"

			#trim right away, max 224 tkns, GPT-2 encoding
			((${#WCONTEXT}>${WCONTEXT_MAX:-490})) && WCONTEXT=${WCONTEXT: ${#WCONTEXT}-${WCONTEXT_MAX:-490}};
			SMALLEST=1 INDEX=64 trim_lf "$(_unescapef "$WCONTEXT")" $'*[ \t\n]';
			WCONTEXT="$TRIM";
			#https://platform.openai.com/docs/guides/speech-to-text/improving-reliability
		fi

		((++MAIN_LOOP)); 		((WSKIP>1)) && WSKIP=1 || WSKIP=; set --;
		role= rest= tkn_ans= ans_tts= ans= buff= var= glob= out= pid= s= n=; arr=() tkn=();
		TKN_PREV= REC_OUT= HIST= HIST_C= REPLY= ESC= Q= STREAM_OPT= RET= RET_PRF= RET_APRF= PSKIP= SKIP= EDIT= HARGS= TRIM=;
		unset INSTRUCTION GINSTRUCTION INSTRUCTION_RESET REGEN OPTRESUME JUMP REPLY_CMD REPLY_CMD_DUMP BLOCK_CMD REPLY_TRANS OPTA_OPT OPTAA_OPT OPTT_OPT OPTN_OPT OPTP_OPT OPTKK_OPT OPTSUFFIX_OPT SUFFIX PREFIX OPTAWE BAD_RES INT_RES;
		((MTURN && !OPTEXIT)) || break
	done
fi


#   &=== &   & &==== ===== &==== &==== =====    &==== &   & The Poor Man's 
#   %  % %   % %   %   %   %   % %   %   %      %   " %   %  Shell Warper
#   %    %===% %===%   %=  %=    %===%   %=     %==== %===%     ^    ^ . 
#   %%   %%  % %%  %   %%  %% "% %%      %%        %% %%  %    /a\  /i\  
#   %%=% %%  % %%  %   %%  %%==% %%      %%  %% %==%% %%  %  ,<___><___>.

## bash -O extglob -n chatgpt.sh
## set -x; shopt -s extdebug; PS4=$'\n''$EPOCHREALTIME:$LINENO: ';  #debug performance by line
## shellcheck -S warning -e SC2034,SC1007,SC2207,SC2199,SC2145,SC2027,SC1007,SC2254,SC2046,SC2124,SC2209,SC1090,SC2164,SC2053,SC1075,SC2068,SC2206,SC1078,SC2128,SC2221,SC2222 chatgpt.sh

# vim: set syntax=sh sync minlines=256
