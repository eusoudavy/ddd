# Checklist de descoberta — M0

**Objetivo:** coletar fatos verificados do HP Compaq 6710b sem instalar, particionar ou apagar nada.
**Status:** pendente de execução no notebook.
**Script:** `scripts/discover.sh` automatiza a maior parte da coleta; os itens manuais estão marcados.

Execute a partir de um **Linux live (USB)** ou de uma instalação Linux existente, de preferência dentro da sessão gráfica. Antes de compartilhar ou versionar qualquer saída, oculte números de série, UUIDs, WWNs, endereços MAC, chaves de recuperação e senhas.

## 0. Segurança e estado atual

- [ ] Registrar qual sistema está instalado hoje, se o disco está criptografado e quanto dado existe.
- [ ] Confirmar que existe **backup com restauração testada**.
- [ ] Confirmar que a sessão atual é live/USB (ou que não haverá escrita no disco interno).
- [ ] Identificar os dispositivos com `lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS,MODEL,ROTA,PTTYPE` e `sudo fdisk -l`.
- [ ] Confirmar modo de boot e tabela de partições:
  - `test -d /sys/firmware/efi && echo UEFI || echo legacy`
  - `lsblk -o NAME,PTTYPE`
- [ ] Registrar se o objetivo é dual-boot com Windows ou instalação definitiva no disco inteiro. **Isso ainda não é autorização para apagar nada.**
- [ ] Não executar testes SMART, `badblocks`, `fsck`, `mkfs`, `dd` nem instalador durante o M0.

## 1. CPU, plataforma e BIOS

- [ ] `uname -a`
- [ ] `lscpu`
- [ ] `grep -m1 '^flags' /proc/cpuinfo`
  - Confirmar `lm` presente.
  - Registrar presença/ausência de `ssse3`, `sse4_1`, `sse4_2`, `aes`, `popcnt`, `cx16`, `lahf_lm`.
  - Determinar Merom ou Penryn; **não presumir T7300**.
- [ ] `sudo dmidecode -t system,baseboard,bios`
  - Registrar modelo, versão/data da BIOS. Pesquisar BIOS mais nova separadamente; **não gravar BIOS agora**.
- [ ] Escalonamento de CPU:
  - `cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_driver`
  - `cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_available_governors`
  - `cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor`
  - `cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq`

## 2. Memória

- [ ] `free -h`
- [ ] `sudo dmidecode -t memory`
  - RAM total, tamanho/velocidade por slot, slots ocupados/vazios, máximo suportado.
  - Registrar se 1 GB é 1×1 GB ou 2×512 MB (impacto no upgrade).

## 3. Armazenamento

- [ ] `lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS,MODEL,ROTA,PTTYPE`
- [ ] `df -hT`
- [ ] `sudo smartctl -a /dev/sdX` — usar o disco inteiro, não a partição.
  - Modelo, RPM, saúde SMART, setores realocados/pendentes, horas de funcionamento.
- [ ] `sudo hdparm -I /dev/sdX` — modelo/firmware/rotação; sem testes de velocidade ou destrutivos.
- [ ] Registrar se já há SSD ou se o upgrade é recomendado.

## 4. Gráficos e tela

- [ ] `lspci -nnk | grep -A4 -Ei 'VGA|Display|3D'`
- [ ] Dentro do X:
  - `xrandr --verbose`
  - `xrandr --props`
  - `glxinfo -B` (pacote `mesa-utils`; registrar se ausente)
- [ ] `sudo dmesg | grep -iE 'i915|drm|firmware|radeon|amdgpu'`
- [ ] Registrar ID PCI da GPU, resolução/EDID do painel, renderer (`crocus`/`llvmpipe`) e versão do OpenGL.
- [ ] Se aparecer GPU ATI/AMD inesperada, **parar e reavaliar drivers** antes de prosseguir.

## 5. Rede

- [ ] `lspci -nnk | grep -A4 -Ei 'Network|Ethernet|Wireless'`
- [ ] `ip -br addr`
- [ ] `iw dev`, `rfkill list`, `nmcli device status`
- [ ] `sudo dmesg | grep -iE 'wlan|wifi|b43|iwl|brcm|tg3|r8169|firmware'`
- [ ] Registrar o **ID PCI exato do Wi-Fi** antes de escolher firmware (`firmware-iwlwifi`, `firmware-b43-installer` etc.). Firmware ausente em live não prova que a placa é não suportada.
- [ ] Testar Ethernet e, se possível, associar a uma rede Wi-Fi.
- [ ] Verificar chave física de rádio / opção de rádio na BIOS.
- [ ] Presença de Bluetooth: `lsusb`, `rfkill list bluetooth`. Não presumir.

## 6. Áudio, entrada, USB e hardware opcional

- [ ] `lspci -nnk | grep -A4 -i audio`
- [ ] `aplay -l`, `cat /proc/asound/cards`
- [ ] Testar fisicamente alto-falantes, fones, microfone integrado e teclas de volume.
- [ ] `xinput list`; se possível `sudo libinput list-devices`.
- [ ] Testar touchpad: movimento, toque para clicar, rolagem com dois dedos, botões.
- [ ] `lsusb`, `lsusb -t`
- [ ] Webcam:
  - `ls /dev/video* 2>/dev/null`
  - `v4l2-ctl --list-devices 2>/dev/null`
- [ ] Verificar leitor de digital, leitor de cartões, modem/WWAN, Bluetooth e outros opcionais. Hardware ausente não recebe driver/serviço.

## 7. Energia, térmica e bateria

- [ ] Bateria:
  - `upower -e`
  - `upower -i "$(upower -e | grep -i bat | head -n1)"`
  - ou `/sys/class/power_supply/BAT*`: `energy_full`, `energy_full_design`, `cycle_count`, `status`.
- [ ] Térmica/ventoinha:
  - `sensors` (se `lm-sensors` estiver disponível)
  - `for z in /sys/class/thermal/thermal_zone*; do cat "$z/type" "$z/temp"; done`
- [ ] Suspender/retomar, hibernar, brilho e tampa são testes completos do M5 no sistema instalado; no M0, apenas registrar se funcionam na sessão live.

## 8. Critérios de saída do M0

- [ ] `docs/HARDWARE.md` preenchido com valores verificados, evidências e incógnitas.
- [ ] CPU (flags/`lm`), GPU, ID PCI do Wi-Fi, RAM, tela, disco, bateria e opcionais registrados.
- [ ] Contradições em relação às suposições iniciais registradas.
- [ ] Decisões pendentes registradas em `docs/DECISIONS.md` (backup, disco alvo, dual-boot/wipe, LUKS, BIOS, licenças, upgrades).
- [ ] `docs/STATE.md` atualizado.
- [ ] Log bruto fora do Git (`reports/`).

## 9. Privacidade

- [ ] Não colocar séries, UUIDs, MACs, chaves ou senhas em `docs/`.
- [ ] Revisar o log sanitizado antes de compartilhar; a sanitização automática reduz risco, mas não substitui revisão.
