# Changelog

Formato baseado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/). O projeto ainda não tem versão lançada.

## [Não lançado] — 2026-12-22 (M0, sessão 2)

### Adicionado

- Estrutura inicial do repositório: `docs/`, `scripts/`, `config/`, `themes/`, `assets/`, `iso/`, `tests/`.
- `.gitignore`, `.gitattributes` (LF obrigatório) e `.editorconfig`.
- `README.md` com missão, status, princípios, estrutura e instruções de descoberta.
- Documentos iniciais:
  - `docs/STATE.md` — arquivo de continuação.
  - `docs/M0-CHECKLIST.md` — checklist operacional da descoberta.
  - `docs/HARDWARE.md` — modelo de fatos verificados e hipóteses.
  - `docs/DECISIONS.md` — ADRs e pendências de aprovação.
  - `docs/DESIGN.md` — direção visual, componentes, interação e acessibilidade.
  - `docs/PERFORMANCE.md` — metas, método e template de medição.
  - `docs/LIMITATIONS.md` — limitações esperadas e o que não prometer.
  - `docs/RECOVERY.md` — backup, reversão e cenários de recuperação.
  - `docs/INSTALL.md` — plano de instalação e portões de segurança.
- `scripts/lib/common.sh` — utilidades de log, confirmação e proteção contra root acidental.
- `scripts/discover.sh` — coleta M0 somente leitura, com `--dry-run`, `--output`, `--allow-root`, log sanitizado e testes físicos manuais listados ao final.
- READMEs de `scripts/`, `config/`, `themes/`, `assets/`, `iso/` e `tests/`.

### Verificado em fontes atuais

- Debian 13.8 “trixie” é o stable em 2026-11-21; `amd64` permanece no baseline x86-64.
- XFCE 4.20 é o stable atual; 4.22pre1 foi publicado em 2026-12-16.
- Firefox ESR 153.9.0 é o ESR atual (2026-12-08).
- picom 12.5 no Debian 13 exige OpenGL 3.3 no backend GLX.
- AbiWord 3.0.6 está no Debian 13, mas foi removido do testing em 2026-09-16.

### Observações

- Nenhuma alteração foi feita em notebook, disco, partição ou instalação Linux.
- O repositório ainda não foi inicializado no Git (Git ausente neste host).
- Verificação estática no host: 22 arquivos, LF e sem BOM UTF-8.
- `scripts/discover.sh` ainda não foi executado em Linux; falta validar sintaxe (`bash -n`) e `--dry-run`.
- Nenhuma medição de desempenho foi realizada.

## Sessão 1 — 2026-12-22 (auditoria e plano)

- Auditoria do workspace vazio; nenhum arquivo existente.
- Pesquisa de versões atuais (Debian, XFCE, Firefox, picom, AbiWord) e documentação da HP para o 6710b.
- Plano M0–M7 e checklist de descoberta apresentados; nenhuma alteração no sistema.
