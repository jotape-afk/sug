# SUG: comandos curtos no terminal e o resumo do sistema ao abrir o Konsole.
[ -n "${BASH_VERSION:-}" ] || return 0
case $- in *i*) ;; *) return 0 ;; esac
alias sistema='sug-fetch'
alias logo='sug-fetch --logo-only'
if [ -z "${SUG_JA_MOSTROU:-}" ] && [ -n "${KONSOLE_VERSION:-}" ]; then
    export SUG_JA_MOSTROU=1
    sug-fetch 2>/dev/null
fi
