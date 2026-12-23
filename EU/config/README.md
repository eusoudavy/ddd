# config/

Configurações versionadas que serão instaladas no sistema. **Ainda vazio** (M0).

Conteúdo previsto:

- `xfce4/` — painel, xfwm4, aparência, atalhos, gerenciador de energia, sessão.
- `picom/picom.conf` — perfis Aero Effects e Lite Mode (XRender; GLX só após benchmark).
- `lightdm/` — configuração do greeter e tema.
- `firefox/policies.json` — políticas em `/etc/firefox/policies/policies.json`.
- `sysctl/` — swappiness, pressão de cache e tuning de rede/VM conforme medição.
- `systemd/` — unidades, timers e overrides para reduzir serviços.
- `grub/` e `plymouth/` — tema e parâmetros de boot.
- `security/` — nftables, AppArmor, unattended-upgrades.
- `autostart/` — entradas de sessão do usuário.

Regras:

- Nada de credenciais, chaves privadas ou dados pessoais.
- Cada arquivo deve ser instalado por script idempotente e ter reversão documentada.
- Mudanças de desempenho devem apontar para a medição correspondente em `docs/PERFORMANCE.md`.
