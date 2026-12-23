# Estado do projeto

**Última atualização:** 2026-12-22 (sessão 2)
**Marco atual:** M0 — Descoberta (em andamento)
**Próximo marco:** M1 — Base (VM Debian 13.8 + XFCE 4.20)

## Resumo executivo

O workspace estava vazio no início da sessão. Foi criada a estrutura inicial do repositório, com documentação de planejamento, regras de segurança e o script somente leitura `scripts/discover.sh`. **Nenhum sistema foi instalado, nenhum disco foi alterado e nenhum dado de hardware real foi coletado ainda.** O Git não está instalado neste host, então ainda não há `.git` nem commits.

## Concluído nesta sessão

- Auditoria do workspace: 0 arquivos, sem `.git`, sem `docs/STATE.md`.
- Criada a árvore de diretórios: `docs/`, `scripts/`, `config/`, `themes/`, `assets/`, `iso/`, `tests/`.
- Criados `.gitignore`, `.gitattributes` e `.editorconfig` (UTF-8, LF obrigatório).
- Criados `scripts/lib/common.sh` e `scripts/discover.sh`:
  - coleta M0 somente leitura;
  - `--dry-run`, `--output DIR`, `--allow-root`, `--help`;
  - recusa execução como root por padrão;
  - usa `sudo` apenas em leituras privilegiadas;
  - log sanitizado (MAC, série, UUID, WWN, asset tag);
  - grava em `reports/` (ignorado pelo Git).
- Criados `README.md` e os documentos: `M0-CHECKLIST`, `INSTALL`, `HARDWARE`, `DESIGN`, `PERFORMANCE`, `LIMITATIONS`, `RECOVERY`, `DECISIONS`, `CHANGELOG`.
- Criados READMEs de `config/`, `themes/`, `assets/`, `iso/` e `tests/`.
- Verificação estática no host: 22 arquivos, todos com fim de linha LF e sem BOM UTF-8.

## Verificado em fontes atuais (2026-12-22)

| Assunto | Achado | Consequência |
| --- | --- | --- |
| Debian | 13.8 “trixie” é o stable atual (lançado em 2026-11-21). `amd64` continua no baseline x86-64 (v1). | Base adequada para Merom/T7300 com `lm`. Reavaliar antes do Debian 14. |
| XFCE | 4.20 é o stable atual; Debian 13 traz 4.20.1. 4.22pre1 saiu em 2026-12-16, final previsto para fevereiro de 2027. | Ficar com XFCE 4.20 do Debian. |
| Firefox | ESR 153.9.0 é o ESR atual; Debian 13 empacota 153.9.0esr. Requisitos Linux pedem 64 bits, glibc, GTK 3, X.Org; SSE4.2 não é listado. | Testar o binário real em CPU Merom na VM (M3). |
| picom / GPU | picom 12.5 no Debian 13 exige OpenGL 3.3 no backend GLX. GMA X3100 é Gen4 / OpenGL 2.1 via kernel `i915` + Mesa `crocus`. | XRender é o backend padrão realista; testar GLX e documentar. Blur ao vivo pode não ser viável. |
| HP 6710b | QuickSpecs/manual de serviço listam GM965 + GMA X3100 UMA; opções de CPU vão de T7100/T7300/T7500/T7700 a T8100/T8300/T9300/T9500; 2 slots DDR2-667, máximo 4 GB; painéis 1280×800 e 1680×1050; Wi-Fi Broadcom 4311 ou Intel 3945/4965. | Verificar CPU, GPU, Wi-Fi, RAM e tela reais no notebook. Não presumir ATI. |
| AbiWord | 3.0.6 está no Debian 13, mas foi removido do testing em 2026-09-16. | Testar cedo; manter LibreOffice como fallback. |

## Fatos de hardware

### Verificado no notebook alvo

**Nenhum ainda.** O notebook precisa executar `bash scripts/discover.sh --output reports/m0-laptop` em um Linux live e ter o log revisado.

### Hipóteses / documentação do fabricante (NÃO verificadas)

| Item | Hipótese inicial | Como verificar |
| --- | --- | --- |
| Modelo | HP Compaq 6710b | `dmidecode -t system` |
| CPU | Core 2 Duo T7300/T7250 (Merom) ou Penryn posterior; `lm` presente | `lscpu`, flags em `/proc/cpuinfo` |
| RAM | 1 GB DDR2-667, 2 slots, máximo 4 GB | `free -h`, `dmidecode -t memory` |
| GPU | Intel GMA X3100 (GM965), OpenGL 2.1; ATI discreta não consta nos documentos da HP para o 6710b | `lspci -nnk`, `glxinfo -B` |
| Tela | 15,4", 1280×800 ou 1680×1050 | `xrandr --verbose` |
| Disco | HDD SATA 2,5" 5400 rpm; possível SSD instalado | `lsblk`, `smartctl -a`, `hdparm -I` |
| BIOS/boot | Legacy BIOS/MBR, sem UEFI | `dmidecode -t bios`, `/sys/firmware/efi`, `lsblk` |
| Wi-Fi | Broadcom BCM4311/4312 ou Intel 3945ABG/4965 (IDs exatos desconhecidos) | `lspci -nnk`, `iw dev`, `dmesg` |
| Áudio | Analog Devices AD1981HD (HDA) | `lspci -nnk`, `aplay -l` |
| Bateria | Lítio, estado desconhecido | `upower -i`, `/sys/class/power_supply/BAT*` |
| Opcionais | Bluetooth, webcam, leitor de digital, modem/WWAN podem existir ou não | `lsusb`, `/dev/video*`, `rfkill` |

## Bloqueios

1. **Sem dados do notebook real.** Depende de você rodar o script de descoberta em um Linux live.
2. **Sem Git neste host.** `git`, `bash` e ferramentas de VM não estão disponíveis no PATH; não foi possível executar `git init`, validar sintaxe com `bash -n` nem criar commits.
3. **Sem VM instalada.** QEMU/VirtualBox/VMware não estão disponíveis; o M1 depende de autorização para instalar ferramenta de virtualização ou de outro ambiente Linux.
4. **Decisões pendentes de aprovação:** instalação no disco real, dual-boot, LUKS, licenças, upgrades de hardware e possível atualização de BIOS.
5. **ISO pedida pelo usuário em 2026-12-22.** Ainda não existe ISO do Glasswing; o M6 depende do M1–M5 (tema, apps, firmware, testes). É preciso decidir se será feita uma **ISO base antecipada** (preseed Debian + XFCE, sem tema final), testada em VM, ou se a ISO final aguarda os marcos.

## Ambiente do host (verificado em 2026-12-22)

- `winget` disponível. Candidatos: `Git.Git` 2.56.1.2 e `SoftwareFreedomConservancy.QEMU` 11.2.0 (ainda **não instalados**).
- Espaço livre: C: ~122 GB, D: ~776 GB.
- `https://deb.debian.org/debian/dists/trixie/Release` respondeu HTTP 200.
- `https://cdimage.debian.org/.../SHA256SUMS` expirou em 30 s; tentar outro mirror ou timeout maior ao baixar a ISO oficial.
- Sem `7z`, `oscdimg`, `xorriso`, `mkisofs`, `qemu-img`, `git` ou `bash` no PATH.

## Próximos passos (em ordem)

1. **Resolver o Git:** instalar Git para Windows ou usar outro ambiente com Git; rodar `git init`, revisar e fazer o commit inicial.
2. **Validar o script:** em um Linux (live ou VM), executar `bash -n scripts/discover.sh` e `bash scripts/discover.sh --dry-run`; corrigir qualquer problema de sintaxe/portabilidade.
3. **Coletar hardware:** rodar `bash scripts/discover.sh --output reports/m0-laptop` no 6710b e retornar o log sanitizado.
4. **Preencher `docs/HARDWARE.md`:** marcar cada item como verificado, registrar incógnitas e contradições.
5. **Fechar decisões do M0:** backup, disco alvo, dual-boot/wipe, LUKS, licenças, upgrades, BIOS.
6. **M1:** preparar VM com 1 GB, 2 vCPUs, SeaBIOS/MBR, 1280×800, CPU classe Core2Duo/Merom; instalar Debian 13.8 + XFCE 4.20 + LightDM + picom via scripts.

## Questões abertas

- Qual sistema está no notebook hoje, e existe backup com restauração testada?
- O objetivo é dual-boot com Windows ou instalação definitiva no disco inteiro?
- Podemos instalar Git para Windows e QEMU neste host quando chegar o M1? Ou haverá outra máquina/WSL para build e testes?
- LUKS: criptografia em disco inteiro ou sem criptografia? (impacto em desempenho e recuperação)
- Qual licença para código e assets originais? (sugestão a discutir: GPL-3.0-or-later para código; CC BY-SA 4.0 para arte original)
- Há planos/peças para SSD, 2×2 GB DDR2-667 e eventual troca do Wi-Fi?
- O codename **Glasswing** está aprovado?

## Resultados de testes

| Teste | Ambiente | Resultado |
| --- | --- | --- |
| Auditoria do workspace | Windows 10 Pro x64 (host) | Workspace vazio, sem `.git`. |
| Criação dos arquivos do M0 | Windows 10 Pro x64 (host) | 22 arquivos criados; LF e ausência de BOM conferidos; sintaxe shell ainda precisa ser validada em Linux. |
| `bash -n scripts/discover.sh` | — | **Não executado:** não há Bash disponível neste host. |
| `scripts/discover.sh --dry-run` | — | **Não executado:** depende de Bash/Linux. |
| Coleta de hardware no 6710b | — | **Não executado.** |
| Medições de RAM/CPU/boot/browser | — | **Não executadas.** |

## Definição de pronto do M0

- [ ] `bash -n scripts/discover.sh` e `--dry-run` passam em Linux.
- [ ] Log de descoberta do 6710b coletado e revisado.
- [ ] `docs/HARDWARE.md` preenchido com dados verificados e incógnitas.
- [ ] Decisões que exigem aprovação registradas em `docs/DECISIONS.md`.
- [ ] Repositório inicializado no Git com commit do M0.
