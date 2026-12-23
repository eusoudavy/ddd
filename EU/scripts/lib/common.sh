#!/usr/bin/env bash
# scripts/lib/common.sh — utilitários compartilhados do projeto Glasswing.
# Carregue com: source "caminho/scripts/lib/common.sh"

# Cores apenas quando stderr é um terminal.
if [[ -t 2 ]]; then
  _gw_red=$'\033[31m'
  _gw_yellow=$'\033[33m'
  _gw_green=$'\033[32m'
  _gw_reset=$'\033[0m'
else
  _gw_red=''
  _gw_yellow=''
  _gw_green=''
  _gw_reset=''
fi

_gw_log() {
  local level="$1"
  local color="$2"
  shift 2
  printf '%s[%s]%s %s %s\n' "$color" "$level" "$_gw_reset" "$(date +%H:%M:%S)" "$*" >&2
}

info()  { _gw_log INFO  "$_gw_green"  "$@"; }
warn()  { _gw_log AVISO "$_gw_yellow" "$@"; }
error() { _gw_log ERRO  "$_gw_red"    "$@"; }
die()   { error "$*"; exit 1; }

have() {
  command -v -- "$1" >/dev/null 2>&1
}

# Scripts de sistema devem ser executados como usuário comum; usam sudo apenas
# onde necessário. --allow-root (quando suportado) precisa ser explícito.
require_non_root() {
  local allow_root="${1:-0}"
  if [[ "${EUID}" -eq 0 && "${allow_root}" != "1" ]]; then
    die "Não execute como root. Use um usuário comum; o script chamará sudo somente quando necessário. Se for realmente necessário, use --allow-root."
  fi
}

confirm() {
  local prompt="${1:-Continuar?}"
  local answer
  [[ -t 0 ]] || die "Confirmação interativa necessária, mas a entrada não é um terminal."
  read -r -p "$prompt [s/N] " answer
  [[ "$answer" =~ ^[sS]([iI][mM])?$ ]]
}
