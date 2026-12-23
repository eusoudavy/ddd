#!/usr/bin/env bash
# scripts/discover.sh — descoberta M0 do projeto Glasswing.
#
# SOMENTE LEITURA: não instala pacotes, não particiona, não formata, não apaga,
# não executa testes SMART e não altera configurações. A única escrita é o log
# sanitizado no diretório de saída (padrão: reports/).
#
# Uso: bash scripts/discover.sh [--output DIR] [--dry-run] [--allow-root]

set -u
set -o pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

usage() {
  cat <<'EOF'
Uso: bash scripts/discover.sh [opções]

Coleta, SOMENTE LEITURA, informações de hardware e ambiente do HP Compaq 6710b
para o M0 do projeto Glasswing. Não instala, não particiona, não apaga e não
altera o disco. Grava um log sanitizado (sem séries/UUID/MAC) em reports/.

Opções:
  --output DIR     grava o log em DIR/discover.log (padrão: reports/m0-<host>-<data>)
  --dry-run        mostra o que seria feito e sai sem executar nada
  --allow-root     permite executar como root (normalmente desnecessário)
  -h, --help       mostra esta ajuda

Execute de um Linux live (USB) ou instalação Linux existente, de preferência
dentro da sessão gráfica. Comandos que precisam de privilégio usam sudo apenas
para leitura (dmidecode, smartctl, dmesg, fdisk -l, hdparm -I, libinput).
O relatório não substitui os testes físicos de som, touchpad, teclas e Wi-Fi.
EOF
}

DRY_RUN=0
ALLOW_ROOT=0
OUTPUT_DIR=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --output)
      [[ $# -ge 2 ]] || die "Falta o diretório após --output."
      OUTPUT_DIR="$2"
      shift 2
      ;;
    --output=*)
      OUTPUT_DIR="${1#*=}"
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --allow-root)
      ALLOW_ROOT=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      usage >&2
      die "Opção desconhecida: $1"
      ;;
  esac
done

print_dry_run() {
  cat <<'EOF'
[dry-run] Nada será executado nesta simulação. O script faria apenas leitura:
  - identificação do sistema, BIOS, CPU (/proc/cpuinfo, lscpu) e flags relevantes;
  - memória (free, dmidecode) e slots SO-DIMM;
  - discos, partições, SMART e identificação do HDD (sem testes SMART);
  - GPU, tela, XRandR, OpenGL/glxinfo e mensagens do kernel;
  - rede, IDs PCI de Wi-Fi/Ethernet, rfkill, firmware e mensagens do kernel;
  - áudio, touchpad, USB, webcam e dispositivos opcionais;
  - bateria, energia, temperatura, ventoinha e governadores de CPU.

O log seria sanitizado (séries, UUID, WWN, asset tag e MAC removidos) e gravado
em reports/. Nenhum comando de instalação, partição, formatação ou escrita em
disco é usado. Testes físicos (som, touchpad, teclas, Wi-Fi) são solicitados
ao final para preenchimento manual.
EOF
}

if [[ "${DRY_RUN}" -eq 1 ]]; then
  print_dry_run
  exit 0
fi

require_non_root "${ALLOW_ROOT}"

if [[ "$(uname -s)" != "Linux" ]]; then
  die "Este script precisa ser executado no notebook, em Linux (USB live ou instalação existente)."
fi

# ---------------------------------------------------------------------------
# Funções de coleta
# ---------------------------------------------------------------------------

sanitize_stream() {
  # Remove MACs e valores de campos sensíveis (séries, UUID, WWN etc.).
  sed -E \
    -e 's/([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}/[MAC-REMOVIDO]/g' \
    -e 's/^([[:space:]]*.*(serial([[:space:]]+(number|no\.?))?|uuid|wwn|asset[[:space:]]+tag|logical[[:space:]]+unit[[:space:]]+id)[^:]*:).*/\1 [REMOVIDO]/I' \
    -e 's/((serial([[:space:]]+(number|no\.?))?|uuid|wwn)[[:space:]]*[:=][[:space:]]*)[^[:space:]]+/\1[REMOVIDO]/gI'
}

section() {
  printf '\n\n===== %s =====\n' "$*"
}

subsection() {
  printf '\n--- %s ---\n' "$*"
}

notice() {
  printf '[nota] %s\n' "$*"
}

run_cmd() {
  local label="$1"
  shift
  printf '\n### %s\n$' "${label}"
  printf ' %q' "$@"
  printf '\n'
  "$@" 2>&1 || printf '[aviso] comando terminou com código %d (ignorado)\n' "$?"
}

maybe() {
  local bin="$1"
  local label="$2"
  shift 2
  if have "${bin}"; then
    run_cmd "${label}" "${bin}" "$@"
  else
    printf '\n### %s\n[ausente] comando "%s" não encontrado; coleta ignorada.\n' "${label}" "${bin}"
  fi
}

maybe_root() {
  local label="$1"
  local bin="$2"
  shift 2
  if ! have "${bin}"; then
    printf '\n### %s\n[ausente] comando "%s" não encontrado; coleta ignorada.\n' "${label}" "${bin}"
    return 0
  fi
  if [[ "${EUID}" -eq 0 ]]; then
    run_cmd "${label}" "${bin}" "$@"
  elif have sudo; then
    printf '\n### %s\n$ sudo' "${label}"
    printf ' %q' "${bin}" "$@"
    printf '\n'
    sudo -- "${bin}" "$@" 2>&1 || printf '[aviso] comando privilegiado terminou com código %d (ignorado)\n' "$?"
  else
    printf '\n### %s\n[aviso] sudo não encontrado; leitura privilegiada ignorada.\n' "${label}"
  fi
}

show_lspci() {
  local label="$1"
  local after="$2"
  local pattern="$3"
  printf '\n### %s\n$ lspci -nnk | grep -A%s -Ei %q\n' "${label}" "${after}" "${pattern}"
  if have lspci; then
    lspci -nnk 2>&1 | grep -A"${after}" -Ei -- "${pattern}" || true
  else
    printf '[ausente] lspci não encontrado.\n'
  fi
}

run_dmesg_filter() {
  local label="$1"
  local pattern="$2"
  if ! have dmesg; then
    printf '\n### %s\n[ausente] dmesg não encontrado.\n' "${label}"
    return 0
  fi
  printf '\n### %s\n$ dmesg | grep -iE %q\n' "${label}" "${pattern}"
  if [[ "${EUID}" -eq 0 ]]; then
    dmesg 2>&1 | grep -iE -- "${pattern}" || true
  elif have sudo; then
    sudo -- dmesg 2>&1 | grep -iE -- "${pattern}" || true
  else
    printf '[aviso] sudo não encontrado; leitura de dmesg ignorada.\n'
  fi
}

# ---------------------------------------------------------------------------
# Preparação do log sanitizado
# ---------------------------------------------------------------------------

umask 077

if [[ -z "${OUTPUT_DIR}" ]]; then
  host_short="$(hostname 2>/dev/null | tr -cd 'A-Za-z0-9._-' || true)"
  [[ -n "${host_short}" ]] || host_short="host"
  OUTPUT_DIR="${REPO_ROOT}/reports/m0-${host_short}-$(date +%Y%m%d-%H%M%S)"
fi

mkdir -p -- "${OUTPUT_DIR}" || die "Não foi possível criar o diretório de saída: ${OUTPUT_DIR}"
OUTPUT_DIR="$(cd -- "${OUTPUT_DIR}" && pwd)"
LOG_FILE="${OUTPUT_DIR}/discover.log"
: > "${LOG_FILE}"

exec > >(sanitize_stream | tee -a "${LOG_FILE}") 2>&1

printf 'Glasswing — descoberta M0 (SOMENTE LEITURA)\n'
printf 'Data: %s\n' "$(date '+%Y-%m-%dT%H:%M:%S%z')"
printf 'Hostname: %s\n' "$(hostname 2>/dev/null || echo desconhecido)"
printf 'Usuário: %s (uid=%s)\n' "$(id -un 2>/dev/null || echo desconhecido)" "${EUID}"
printf 'Arquivo de log: %s\n' "${LOG_FILE}"
notice "O log é sanitizado automaticamente (séries, UUID, WWN, asset tag e MAC são removidos)."
notice "Ainda assim, revise o arquivo antes de compartilhar. Nada foi gravado no disco alvo."

# ---------------------------------------------------------------------------
# 0. Identificação e ambiente
# ---------------------------------------------------------------------------

section "0. IDENTIFICAÇÃO E AMBIENTE"

run_cmd "Kernel e arquitetura" uname -a

if [[ -r /etc/os-release ]]; then
  printf '\n### /etc/os-release\n'
  cat /etc/os-release
fi

printf '\n### Sessão live?\n'
if [[ -d /run/live || -d /lib/live/mount ]]; then
  echo "Sim (diretórios de live detectados)."
else
  echo "Não detectado (ou instalação existente)."
fi

printf '\n### Modo de boot\n'
if [[ -d /sys/firmware/efi ]]; then
  echo "UEFI detectado (/sys/firmware/efi existe)."
else
  echo "Legacy/BIOS (sem /sys/firmware/efi)."
fi

run_cmd "Discos e partições (visão geral)" lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS,MODEL,ROTA,PTTYPE

# ---------------------------------------------------------------------------
# 1. CPU, plataforma e BIOS
# ---------------------------------------------------------------------------

section "1. CPU, PLATAFORMA E BIOS"

maybe lscpu "Resumo da CPU (lscpu)" lscpu

if [[ -r /proc/cpuinfo ]]; then
  printf '\n### Flags da CPU (primeira ocorrência)\n'
  grep -m1 '^flags' /proc/cpuinfo || true

  cpu_model="$(awk -F: '/^model name[[:space:]]*:/{sub(/^[[:space:]]+/, "", $2); print $2; exit}' /proc/cpuinfo)"
  flags="$(awk '/^flags[[:space:]]*:/{for (i=3; i<=NF; i++) printf "%s ", $i; exit}' /proc/cpuinfo)"

  printf '\n### Resumo de recursos relevantes\n'
  printf 'Modelo: %s\n' "${cpu_model:-desconhecido}"

  for flag in lm ssse3 sse4_1 sse4_2 aes popcnt cx16 lahf_lm; do
    if [[ " ${flags} " == *" ${flag} "* ]]; then
      printf '  %-8s presente\n' "${flag}"
    else
      printf '  %-8s ausente\n' "${flag}"
    fi
  done

  if [[ " ${flags} " == *" lm "* ]]; then
    printf '  x86-64 (lm): SIM\n'
  else
    printf '  x86-64 (lm): NÃO — não use userland de 64 bits\n'
  fi

  if [[ " ${flags} " == *" cx16 "* && " ${flags} " == *" lahf_lm "* && " ${flags} " == *" popcnt "* && " ${flags} " == *" ssse3 "* && " ${flags} " == *" sse4_1 "* && " ${flags} " == *" sse4_2 "* ]]; then
    printf '  x86-64-v2: SIM\n'
  else
    printf '  x86-64-v2: NÃO (esperado em Merom; Debian 13 amd64 continua no baseline x86-64)\n'
  fi
fi

maybe_root "DMI: sistema, placa e BIOS" dmidecode -t system,baseboard,bios

printf '\n### Escalonamento de CPU (sysfs)\n'
for f in scaling_driver scaling_available_governors scaling_governor scaling_cur_freq; do
  p="/sys/devices/system/cpu/cpu0/cpufreq/${f}"
  if [[ -r "${p}" ]]; then
    printf '%-28s %s\n' "${f}:" "$(cat "${p}")"
  else
    printf '%-28s indisponível\n' "${f}:"
  fi
done

# ---------------------------------------------------------------------------
# 2. Memória
# ---------------------------------------------------------------------------

section "2. MEMÓRIA"

maybe free "Memória (free -h)" free -h
maybe_root "DMI: memória (slots, tamanho, velocidade)" dmidecode -t memory

# ---------------------------------------------------------------------------
# 3. Armazenamento
# ---------------------------------------------------------------------------

section "3. ARMAZENAMENTO (SOMENTE LEITURA)"

notice "A lista abaixo inclui todos os discos visíveis, inclusive o USB live. Identifique o disco interno antes de qualquer decisão futura."
run_cmd "Discos e partições" lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS,MODEL,ROTA,PTTYPE
maybe df "Uso de sistemas de arquivos" df -hT -x tmpfs -x devtmpfs -x squashfs
maybe_root "Tabela de partições (fdisk -l, somente leitura)" fdisk -l

while IFS= read -r dev; do
  [[ -n "${dev}" ]] || continue
  subsection "Disco ${dev}"
  maybe_root "SMART (leitura) ${dev}" smartctl -a "${dev}"
  maybe_root "Identificação (hdparm -I) ${dev}" hdparm -I "${dev}"
done < <(lsblk -dn -o NAME,TYPE 2>/dev/null | awk '$2 == "disk" && $1 !~ /^(zram|loop|ram|sr|fd)/ { print "/dev/" $1 }')

# ---------------------------------------------------------------------------
# 4. Gráficos, tela e compositor
# ---------------------------------------------------------------------------

section "4. GRÁFICOS, TELA E COMPOSITOR"

show_lspci "Controladora de vídeo" 4 'VGA|Display|3D'
run_dmesg_filter "Mensagens de vídeo/driver no kernel" 'i915|drm|radeon|amdgpu|GPU HANG|firmware.*(i915|amdgpu|radeon)'

if [[ -n "${DISPLAY:-}" ]]; then
  maybe xrandr "Saídas e modos (xrandr --verbose)" xrandr --verbose
  maybe glxinfo "OpenGL/GLX (glxinfo -B)" glxinfo -B
  if ! have glxinfo; then
    notice "glxinfo não está disponível nesta sessão; se possível, use uma imagem live com mesa-utils ou colete após a instalação base (M1)."
  fi
else
  notice "DISPLAY não definido. Execute o script dentro da sessão gráfica para coletar xrandr/glxinfo; caso contrário, registre resolução/OpenGL manualmente."
fi

# ---------------------------------------------------------------------------
# 5. Rede
# ---------------------------------------------------------------------------

section "5. REDE"

show_lspci "Controladoras de rede" 4 'Network|Ethernet|Wireless'
maybe ip "Endereços IP (sem MAC)" ip -br addr
maybe iw "Interfaces Wi-Fi (iw dev)" iw dev
maybe rfkill "Bloqueios de rádio (rfkill list)" rfkill list
maybe nmcli "Dispositivos NetworkManager (nmcli)" nmcli device status

printf '\n### Interfaces em /sys/class/net\n'
ls -1 /sys/class/net 2>/dev/null || true

run_dmesg_filter "Mensagens de rede/firmware" 'wlan|wifi|b43|iwl|brcm|tg3|r8169|Direct firmware load|firmware.*(fail|error)'

# ---------------------------------------------------------------------------
# 6. Áudio, entrada e dispositivos opcionais
# ---------------------------------------------------------------------------

section "6. ÁUDIO, ENTRADA E DISPOSITIVOS OPCIONAIS"

show_lspci "Áudio" 4 'Audio|Multimedia'
maybe aplay "Placas de som (aplay -l)" aplay -l

if [[ -r /proc/asound/cards ]]; then
  printf '\n### /proc/asound/cards\n'
  cat /proc/asound/cards
fi

if [[ -n "${DISPLAY:-}" ]]; then
  maybe xinput "Dispositivos de entrada (xinput list)" xinput list
else
  notice "DISPLAY não definido; xinput não será coletado."
fi

maybe_root "Dispositivos de entrada (libinput list-devices)" libinput list-devices

maybe lsusb "Dispositivos USB (lsusb)" lsusb
maybe lsusb "Árvore USB (lsusb -t)" lsusb -t

if have lsusb; then
  printf '\n### Busca textual por dispositivos opcionais no lsusb\n'
  lsusb 2>/dev/null | grep -Ei 'bluetooth|finger|biometric|touch|webcam|camera|modem|wwan|broadband' || echo 'Nenhuma correspondência textual (não é conclusivo).'
fi

printf '\n### Dispositivos de vídeo (/dev/video*)\n'
shopt -s nullglob
video_devs=(/dev/video*)
shopt -u nullglob
if [[ ${#video_devs[@]} -eq 0 ]]; then
  echo "Nenhum /dev/video* encontrado."
else
  printf '%s\n' "${video_devs[@]}"
fi

maybe v4l2-ctl "Webcam (v4l2-ctl --list-devices)" v4l2-ctl --list-devices
maybe_root "Bluetooth (rfkill list bluetooth)" rfkill list bluetooth

# ---------------------------------------------------------------------------
# 7. Energia, bateria e térmica
# ---------------------------------------------------------------------------

section "7. ENERGIA, BATERIA E TÉRMICA"

if have upower; then
  run_cmd "Dispositivos de energia (upower -e)" upower -e
  while IFS= read -r dev; do
    [[ -n "${dev}" ]] || continue
    case "${dev}" in
      *battery*|*line_power*)
        run_cmd "upower -i ${dev}" upower -i "${dev}"
        ;;
    esac
  done < <(upower -e 2>/dev/null || true)
else
  printf '\n[ausente] upower não encontrado; usando /sys/class/power_supply.\n'
fi

shopt -s nullglob
bats=(/sys/class/power_supply/BAT*)
shopt -u nullglob
if [[ ${#bats[@]} -eq 0 ]]; then
  printf '\nNenhuma bateria BAT* encontrada em /sys/class/power_supply.\n'
else
  for bat in "${bats[@]}"; do
    subsection "Bateria ${bat}"
    for f in type status capacity energy_full energy_full_design energy_now power_now charge_full charge_full_design charge_now voltage_now cycle_count; do
      if [[ -r "${bat}/${f}" ]]; then
        printf '%-22s %s\n' "${f}:" "$(cat "${bat}/${f}")"
      fi
    done
  done
fi

maybe sensors "Sensores (sensors)" sensors
if ! have sensors; then
  notice "sensors (lm-sensors) não está disponível nesta sessão; anote temperatura/ventoinha se possível."
fi

printf '\n### Zonas térmicas\n'
for z in /sys/class/thermal/thermal_zone*; do
  [[ -d "${z}" ]] || continue
  printf '%s: tipo=%s temp=%s\n' "$(basename "${z}")" "$(cat "${z}/type" 2>/dev/null || echo '?')" "$(cat "${z}/temp" 2>/dev/null || echo '?')"
done

printf '\n### Sensores hwmon\n'
for h in /sys/class/hwmon/hwmon*; do
  [[ -d "${h}" ]] || continue
  printf '%s: %s\n' "$(basename "${h}")" "$(cat "${h}/name" 2>/dev/null || echo '?')"
done

# ---------------------------------------------------------------------------
# 8. Testes físicos e encerramento
# ---------------------------------------------------------------------------

section "8. TESTES FÍSICOS, PRIVACIDADE E PRÓXIMOS PASSOS"

cat <<'EOF'
Ainda precisam ser verificados manualmente nesta sessão live (anote os resultados):
  [ ] Alto-falantes, saída de fones, microfone integrado e teclas de volume.
  [ ] Touchpad: movimento, toque para clicar, rolagem com dois dedos e botões.
  [ ] Teclado: teclas de brilho, volume, mudo e tecla com o logotipo do Windows.
  [ ] Wi-Fi: associar a uma rede WPA2/WPA3 e registrar velocidade/estabilidade.
  [ ] Ethernet: link e obtenção de IP.
  [ ] Suspender e retomar (teste completo no M5, no sistema instalado).
  [ ] Webcam/Bluetooth/leitor de digital/cartões: confirmar presença e teste básico.

Privacidade:
  - O log já remove séries, UUID, WWN, asset tags e MACs conhecidos.
  - Ainda assim, revise o arquivo antes de compartilhar; não faça commit de reports/.
  - Nunca registre senhas de BIOS, chaves de recuperação ou dados pessoais.

Próximo passo:
  1. Leve o log para docs/HARDWARE.md, preenchendo os campos verificados.
  2. Registre incógnitas e contradições em relação às suposições iniciais.
  3. Atualize docs/STATE.md e docs/DECISIONS.md.
  4. Nenhuma instalação ou alteração de disco antes de backup verificado e aprovação explícita.
EOF

printf '\n============================================================\n'
printf 'Log sanitizado: %s\n' "${LOG_FILE}"
printf 'Diretório da execução: %s\n' "${OUTPUT_DIR}"
printf 'Revise o arquivo e leve os dados para docs/HARDWARE.md.\n'
printf 'NÃO faça commit de reports/ (já está no .gitignore).\n'
