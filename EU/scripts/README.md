# Scripts

Todos os scripts de sistema do Glasswing seguem estas regras:

- **Idempotentes:** executar duas vezes não deve piorar o estado nem duplicar configuração.
- **`--dry-run`:** mostra o que seria feito sem alterar o sistema.
- **`--help`:** explica uso, pré-requisitos e riscos.
- **Sem root acidental:** recusam execução como root; usam `sudo` somente onde necessário.
- **Log claro:** informam o que está sendo feito e onde está o log.
- **Alvo verificado:** nenhum script apaga disco ou altera partições sem conferir o dispositivo e sem confirmação explícita.
- **Fim de linha LF:** obrigatório em todos os arquivos `.sh` (veja `.gitattributes`).

## Estado atual (M0)

| Script | Estado | Função |
| --- | --- | --- |
| `lib/common.sh` | criado | Log, `die`, `have`, proteção contra root acidental e confirmação. |
| `discover.sh` | criado; **ainda não executado em Linux** | Coleta M0 somente leitura, com log sanitizado. |

Os scripts de bootstrap, tema, ajuste, teste e build de ISO pertencem aos marcos seguintes e só serão adicionados quando puderem ser testados.

## Descoberta M0

Execute no notebook, a partir de um Linux live ou instalação existente, preferencialmente de dentro da sessão gráfica (para coletar `xrandr`/`glxinfo`):

```bash
bash scripts/discover.sh --dry-run
bash scripts/discover.sh --output reports/m0-laptop
```

O log fica em `reports/m0-laptop/discover.log`. O script remove números de série, UUIDs, WWN, asset tags e endereços MAC. Ainda assim, **revise o log antes de compartilhar**. `reports/` está no `.gitignore`.

Observações:

- O script é somente leitura: não instala, não particiona, não formata e não executa testes SMART.
- Comandos privilegiados usam `sudo` apenas para leitura (`dmidecode`, `smartctl`, `dmesg`, `fdisk -l`, `hdparm -I`, `libinput list-devices`).
- Testes físicos (som, touchpad, teclas, Wi-Fi, Ethernet, suspender) são manuais e estão listados ao final do log.
- Se o repositório estiver em uma mídia somente leitura, grave o relatório em outro lugar: `--output /tmp/glasswing-m0`.
