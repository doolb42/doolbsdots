# stp (ThinkPad X280) only

# Claude Code (restricted, no auto-update)
alias claude-r='DISABLE_UPDATES=1 ~/capable/claude/claude --restricted'

# Print a file directly to the Xerox, skipping CUPS. Usage: xprint [--double] FILE... [COPIES]
xprint() {
  local sides=one-sided n=1 a f i
  local -a files
  for a in "$@"; do
    case "$a" in
      --double) sides=two-sided-long-edge ;;
      *) if [[ "$a" =~ ^[0-9]+$ ]]; then n="$a"
         elif [[ -f "$a" ]]; then files+=("$a")
         else echo "xprint: no such file: $a"; return 1; fi ;;
    esac
  done
  (( ${#files[@]} )) || { echo "usage: xprint [--double] FILE... [COPIES]"; return 1; }
  for f in "${files[@]}"; do
    for ((i=1; i<=n; i++)); do
      ipptool -t -d sides="$sides" -f "$f" ipps://CapablePrinter1.local:443/ipp/print ~/.config/xprint.test
    done
  done
}
