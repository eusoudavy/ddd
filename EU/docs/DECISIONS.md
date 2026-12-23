# Decisões (ADRs)

Registro das decisões de arquitetura e das questões que ainda precisam de aprovação. Uma decisão só muda com nova entrada ou substituição explícita.

**Legenda de status:** Aceita · Proposta · Provisória (aceita até medição) · Pendente de aprovação · Substituída

## ADR-001 — Base Debian 13 + XFCE 4.20

- **Status:** Aceita provisoriamente (revisar após a descoberta M0)
- **Data:** 2026-12-22
- **Decisão:** usar Debian 13.8 “trixie” amd64 mínimo, com XFCE 4.20, LightDM e X11, adicionando `non-free-firmware` somente para o hardware detectado.
- **Motivo:** base atual, com suporte de segurança, `amd64` ainda no baseline x86-64 (v1), XFCE 4.20 empacotado e menor custo de memória do que GNOME/KDE. Evita Snap, Flatpak e Electron por padrão.
- **Consequências:** XFCE 4.22 (preview em 2026-12-16, final previsto para fevereiro de 2027) não será usado; Firefox ESR vem do Debian e não será fixado em versão antiga. Desvios (antiX, Trinity etc.) só com evidência documentada.

## ADR-002 — X11 + xfwm4 + picom; XRender como padrão

- **Status:** Provisória (medição no M1/M2)
- **Data:** 2026-12-22
- **Decisão:** usar X11 com xfwm4 e picom, começando pelo backend **XRender**. O backend GLX será testado e o resultado registrado, mas não será padrão sem benchmark favorável.
- **Motivo:** o picom 12.5 do Debian 13 exige OpenGL 3.3 no backend GLX; a GMA X3100 é Gen4/OpenGL 2.1 com Mesa `crocus` e kernel `i915`. XRender tem maior chance de funcionar e consumir menos.
- **Consequências:** transparência, sombras, fading e arte de título com cantos arredondados são viáveis; blur ao vivo no fundo das janelas pode não ser. O visual “vidro” será obtido com translucidez, gradientes, realces, sombras e fundos pré-desfocados onde necessário. “Aero Effects” e “Lite Mode” terão toggles explícitos.

## ADR-003 — Userland 64 bits, condicionado à flag `lm`

- **Status:** Aceita; verificação pendente no notebook
- **Data:** 2026-12-22
- **Decisão:** usar exclusivamente `amd64` (64 bits). Nenhuma base 32 bits.
- **Motivo:** Core 2 Duo é 64 bits e o Firefox ESR atual é efetivamente 64 bits no Linux.
- **Consequência:** se a descoberta mostrar ausência de `lm` (inesperado para o modelo), o projeto para e reavalia antes de qualquer instalação.

## ADR-004 — Assets originais, codename neutro e limites de marca

- **Status:** Proposta (codename e licença pendentes de aprovação)
- **Data:** 2026-12-22
- **Decisão:** codename de trabalho **Glasswing**. Não usar marca, logotipo, papel de parede, ícones, sons, fontes ou binários da Microsoft. Criar arte original ou usar assets com licença permissiva, com licença registrada. Fontes candidatas: Selawik (verificar licença/pacote) ou Noto Sans.
- **Exceção opcional:** o usuário poderá importar assets de sua própria instalação licenciada do Vista por um passo separado e documentado, sem redistribuição pelo projeto.
- **Consequência:** “Aero Effects” é apenas um rótulo descritivo de recurso, não uma marca do produto. O produto não se chama Windows.

## ADR-005 — Sem camadas pesadas por padrão

- **Status:** Aceita
- **Data:** 2026-12-22
- **Decisão:** não incluir GNOME, KDE Plasma, Snap, Flatpak, Electron, Wine, máquinas virtuais ou emulação Android no build padrão. Thunderbird não é padrão; webmail ou Claws Mail são a primeira opção.
- **Motivo:** orçamento de 1 GB de RAM e manutenção de longo prazo.
- **Consequência:** alguns aplicativos modernos de chat/vídeo simplesmente não serão suportados; isso será documentado em `LIMITATIONS.md`.

## ADR-006 — Descoberta M0 somente leitura e sanitizada por padrão

- **Status:** Aceita
- **Data:** 2026-12-22
- **Decisão:** `scripts/discover.sh` não instala, não particiona, não executa testes SMART e grava log sanitizado em `reports/` (fora do Git).
- **Motivo:** segurança dos dados do usuário e privacidade.
- **Consequência:** dados sensíveis não entram no repositório; o preenchimento de `HARDWARE.md` é manual e curado.

## ADR-007 — Instalação real somente após backup e autorização explícita

- **Status:** Aceita
- **Data:** 2026-12-22
- **Decisão:** nenhum script ou comando apaga disco, altera partições ou instala no notebook real sem: disco alvo identificado, backup com restauração testada e autorização explícita do usuário para aquele dispositivo.
- **Consequência:** M0 e M1 trabalham apenas com leitura e VM descartável.

## Pendências de aprovação

| ID | Questão | Opções | Impacto | Status |
| --- | --- | --- | --- | --- |
| P-001 | Instalação no notebook real | dual-boot com Windows / disco inteiro | Perda de dados se errar o alvo ou não houver backup | Pendente |
| P-002 | Criptografia LUKS | com LUKS / sem LUKS | Desempenho no HDD/CPU, recuperação e senha | Pendente |
| P-003 | Ferramenta de VM no host | QEMU / VirtualBox / WSL / outra máquina | Necessária para M1 | Pendente |
| P-004 | Instalação de Git e QEMU no host | permitir / não permitir | Commits e VM | Pendente |
| P-005 | Licença do código e dos assets originais | ex.: GPL-3.0-or-later + CC BY-SA-4.0 / outra | Distribuição e contribuição | Pendente |
| P-006 | Upgrades de hardware | SSD 2,5" / 2×2 GB DDR2-667 / Wi-Fi / nenhum | Desempenho e viabilidade prática | Pendente |
| P-007 | Atualização de BIOS | sim / não / só se necessária | Risco de brick; exige energia estável e backup | Pendente |
| P-008 | Codename | Glasswing / outro | Identidade do projeto | Pendente |
| P-009 | AbiWord como padrão leve | manter / substituir após testes | Compatibilidade e manutenção | Pendente (M4) |

## Próximas decisões previstas

- M1: esquema de partições da VM (root ext4, swap em disco de 2 GB, sem LUKS na VM).
- M1: backend de renderização XRender x GLX, após medir.
- M2: implementação do menu Iniciar (Whisker Menu customizado ou equivalente), tema GTK e abordagem de “vidro”.
- M3: valores de swappiness, `vfs_cache_pressure`, tamanho do zram, governador de CPU e políticas do Firefox ESR.
- M4: associações padrão de arquivos (AbiWord/Gnumeric versus LibreOffice).
- M6: live-build versus preseed + provisionamento no primeiro boot.
