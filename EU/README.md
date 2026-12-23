# Glasswing

Sistema operacional leve, seguro e de aparência inspirada na era Aero/Vista, feito para o **HP Compaq 6710b** com 1 GB de RAM (e, idealmente, com SSD e 2×2 GB de RAM).

**Codename provisório:** Glasswing. O produto não se chama Windows e não usa logotipos, papéis de parede, ícones, sons, fontes ou binários da Microsoft.

## Status agora

- **Marco atual:** M0 — Descoberta (em andamento).
- **Sistema instalado:** nenhum. Nenhum disco foi tocado.
- **Dados de hardware real:** nenhum ainda. O notebook precisa rodar `scripts/discover.sh` em um Linux live.
- **Git:** o host atual não tem Git instalado; os arquivos existem, mas o repositório ainda não foi inicializado nem tem commits.
- **Scripts de sistema:** apenas a descoberta M0 existe. Bootstrap, tema, ajuste, testes e imagem só entram depois de testados.

Leia [`docs/STATE.md`](docs/STATE.md) para o estado detalhado e o próximo passo.

## Alvo

- HP Compaq 6710b, 64 bits (flag `lm` obrigatória), 1 GB DDR2, HDD SATA de 5400 rpm, tela de 1280×800 ou 1680×1050, BIOS legacy/MBR.
- GPU provável: Intel GMA X3100 (GM965), OpenGL 2.1. Alguns documentos da HP não listam ATI para o 6710b; verificar com `lspci`.
- Wi-Fi: Broadcom 4311 ou Intel 3945ABG/4965, entre outras opções de fábrica. O ID PCI exato decide o firmware.

## Base técnica (provisória, sujeita à descoberta)

- **Debian 13.8 “trixie” amd64**, mínimo, com `non-free-firmware` onde necessário.
- **X11 + XFCE 4.20 + xfwm4 + picom**, sem GNOME, KDE, Snap, Flatpak, Electron, Wine, VMs ou emulação Android por padrão.
- **Firefox ESR 153.x** como navegador principal; políticas em `/etc/firefox/policies/` na fase de instalação.
- **XRender** como backend inicial do picom; GLX será testado e documentado, mas o picom 12.5 exige OpenGL 3.3 e a GMA X3100 é OpenGL 2.1.

## Princípios

1. **Medir, não prometer.** Resultados de VM e do notebook real são registrados separadamente.
2. **Segurança primeiro.** Nada de apagar disco ou mudar partições sem alvo verificado, backup testado e autorização explícita.
3. **Reprodutibilidade.** Toda mudança de sistema vira script/configuração versionada, idempotente, com `--dry-run`, log e proteção contra root acidental.
4. **Originalidade.** Assets próprios ou com licença permissiva; importação opcional de assets locais licenciados do usuário será documentada, nunca redistribuída.
5. **Honestidade com 1 GB.** Páginas web pesadas vão passar de 1 GB e usar swap; o projeto documenta isso e recomenda SSD + 2×2 GB DDR2-667.

## Estrutura do repositório

| Caminho | Conteúdo |
| --- | --- |
| `README.md` | Visão geral e ponto de entrada. |
| `docs/STATE.md` | Arquivo de continuação: marco, feito, próximo, bloqueios, testes. |
| `docs/M0-CHECKLIST.md` | Checklist operacional da descoberta M0. |
| `docs/HARDWARE.md` | Fatos verificados do 6710b e hipóteses ainda não verificadas. |
| `docs/INSTALL.md` | Plano de instalação; **ainda não há instalador executável**. |
| `docs/DESIGN.md` | Sistema visual, interação, tema, acessibilidade. |
| `docs/PERFORMANCE.md` | Metas, metodologia e resultados medidos. |
| `docs/LIMITATIONS.md` | O que provavelmente não funciona bem em 1 GB / GMA X3100. |
| `docs/RECOVERY.md` | Backup, reversão e recuperação. |
| `docs/DECISIONS.md` | Decisões de arquitetura e questões pendentes de aprovação. |
| `docs/CHANGELOG.md` | Histórico de mudanças do repositório. |
| `scripts/` | Scripts idempotentes; hoje, `discover.sh` e `lib/common.sh`. |
| `config/` | Configurações de sistema (XFCE, picom, LightDM, Firefox, sysctl etc.). |
| `themes/` | Temas GTK/xfwm4/ícones/cursor/GRUB/Plymouth originais. |
| `assets/` | Papéis de parede, ícones, sons e fontes com licença registrada. |
| `iso/` | Construção da imagem/preseed (fases M6+). |
| `tests/` | Testes de fumaça, desempenho e matriz de hardware. |
| `reports/` | Logs locais de descoberta; **ignorado pelo Git**. |

## Comece pela descoberta M0

No notebook, bootando um Linux live (de preferência já na sessão gráfica):

```bash
bash scripts/discover.sh --dry-run
bash scripts/discover.sh --output reports/m0-laptop
```

O log sanitizado fica em `reports/m0-laptop/discover.log`. Ele remove números de série, UUIDs, WWN, asset tags e MACs, mas **revise antes de compartilhar**. O script não instala, não particiona, não formata e não executa testes SMART.

## Segurança

- **Não** rode instaladores nem comandos de particionamento a partir deste repositório ainda: eles não existem.
- Antes de qualquer instalação no notebook real: backup verificado, disco alvo identificado e autorização explícita.
- Guarde uma mídia live e, se usar LUKS, uma cópia segura da chave/header.

## Documentos principais

- [Estado do projeto](docs/STATE.md)
- [Checklist M0](docs/M0-CHECKLIST.md)
- [Hardware](docs/HARDWARE.md)
- [Instalação](docs/INSTALL.md)
- [Design](docs/DESIGN.md)
- [Desempenho](docs/PERFORMANCE.md)
- [Limitações](docs/LIMITATIONS.md)
- [Recuperação](docs/RECOVERY.md)
- [Decisões](docs/DECISIONS.md)
- [Changelog](docs/CHANGELOG.md)

## Licença

A licença do código e dos assets originais ainda não foi escolhida. Nenhum asset de terceiros foi incluído. A decisão está registrada em [`docs/DECISIONS.md`](docs/DECISIONS.md) e precisa ser aprovada antes de distribuir o projeto.
