# Recuperação e reversão

**Status:** procedimentos planejados; nenhum foi validado ainda porque não há sistema instalado. Este documento será testado e refinado no M5–M7.

## Regras de ouro

1. **Backup antes de qualquer instalação ou alteração de partição.** Backup só conta se a restauração tiver sido testada.
2. **Verificar o alvo** (`lsblk`, modelo, capacidade, partições) antes de qualquer comando destrutivo.
3. **Sem autorização explícita, não apagar disco.**
4. **Manter uma mídia live Linux** (o mesmo USB usado na descoberta, se possível) e saber dar boot por ela.
5. **Se usar LUKS:** guardar a senha e uma cópia de segurança do header em local separado e seguro. Sem isso, os dados são irrecuperáveis.
6. **Não entrar em pânico e reinstalar:** primeiro entender o que quebrou, coletar logs e tentar reverter.

## Cenários

### 1. Rollback de configuração do projeto

Toda mudança de sistema deve estar em `config/` ou `scripts/` versionada no Git.

- Ver o que mudou: `git status`, `git diff`, `git log --oneline`.
- Reverter um arquivo: `git checkout -- <arquivo>` ou `git restore <arquivo>` (conforme a versão do Git).
- Reverter um commit inteiro: `git revert <commit>`.
- Reaplicar o estado desejado com o script correspondente em `--dry-run` e depois sem `--dry-run`.

> Ainda não existem scripts de bootstrap/tema/tuning; isso será implementado nos próximos marcos. Cada script mutável deverá documentar sua própria reversão.

### 2. Compositor ou tema deixou a sessão lenta/instável

Sintoma típico: janelas congelam, arrastar fica lento ou a tela pisca.

- Trocar para um TTY (`Ctrl+Alt+F2`), fazer login e encerrar o picom (`pkill -u "$USER" picom`).
- Se necessário, remover temporariamente o autostart do picom em `~/.config/autostart/`.
- Ativar o **Lite Mode** (quando implementado) ou voltar ao tema opaco.
- Registrar o backend (XRender/GLX) e as mensagens de log.

### 3. Sistema não inicia (GRUB ou kernel)

Plano a validar no M5/M7:

1. Dar boot por um Linux live.
2. Identificar as partições do sistema instalado com `lsblk -f` (conferir pelo rótulo/UUID e tamanho).
3. Montar a raiz e as partições necessárias (`/boot` se separada) em `/mnt`.
4. Entrar em chroot e reinstalar o GRUB no disco correto (apenas depois de confirmar o dispositivo).
5. Atualizar initramfs/GRUB e reiniciar.

> Os comandos exatos dependem do esquema de partições que será criado no M1/M5. Não copie comandos de recuperação de terceiros sem conferir o dispositivo.

### 4. Atualização quebrou um pacote

- Acessar um TTY ou sessão live.
- Consultar `/var/log/apt/history.log` para identificar a transação.
- Reverter com `apt install <pacote>=<versão-anterior>` ou `apt-mark` conforme o caso; evitar “downgrade” em massa sem plano.
- Para o navegador, preferir corrigir a causa a fixar uma versão antiga insegura.
- Registrar o incidente em `docs/STATE.md` e `docs/CHANGELOG.md`.

### 5. Rede indisponível

- Testar Ethernet ou compartilhamento de rede via USB do celular.
- Verificar `nmcli device status`, `rfkill list`, `dmesg | grep -i firmware`.
- Bootar um kernel anterior pelo menu do GRUB, se o problema apareceu após atualização.
- Não trocar firmware sem antes confirmar o ID PCI exato da placa.

### 6. Bateria, suspensão ou hibernação Problemáticas

- Se o notebook não retomar da suspensão: segurar o botão de energia para desligar, ligar novamente e evitar suspender até diagnóstico (`dmesg`, `journalctl -b -1`).
- Se a hibernação falhar: remover a opção do menu até validar swap/resume; nunca usar hibernação com swap menor que a RAM.
- Se a bateria não for detectada: verificar `upower -e`, `ls /sys/class/power_supply`, `dmesg`.

### 7. Restauração de dados

- Restaurar os arquivos do usuário a partir do backup testado, preferencialmente com o sistema live, antes de sobrescrever qualquer coisa.
- Se havia dual-boot, manter a recuperação do Windows intacta e não escrever no disco do Windows sem backup.
- Conferir permissões e propriedades após restaurar (`chown`, `chmod`).

## Mídia de recuperação

- USB com Debian 13 live (ou imagem de recuperação que será gerada no M6).
- Documentação offline: levar `docs/RECOVERY.md`, `docs/INSTALL.md` e o guia de uma página em papel ou pendrive.
- Se LUKS for usado: header de recuperação e senha em local seguro.

## O que ainda falta validar

- [ ] Criar e testar um procedimento de recuperação de GRUB na VM (M1).
- [ ] Testar rollback de tema/compositor (M2).
- [ ] Testar restauração de backup do usuário (M5).
- [ ] Testar suspender/retomar e hibernar no notebook real (M5).
- [ ] Gerar e testar mídia de recuperação (M6).
- [ ] Ensaiar o procedimento completo de recuperação (M7).
