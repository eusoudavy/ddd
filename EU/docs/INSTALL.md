# Instalação

> **AVISO — ESTADO ATUAL:** ainda **não existe instalador, ISO nem script de instalação**. Este documento descreve o plano e os portões de segurança. Não execute comandos de particionamento ou instalação até que os marcos M5/M6 produzam procedimentos testados.

## Estado por ambiente

| Ambiente | Estado | O que existe |
| --- | --- | --- |
| VM de desenvolvimento (M1) | Planejado | Nenhuma VM criada ainda; host sem QEMU/VirtualBox. |
| Notebook real (M5) | Bloqueado por backup/aprovação | Nenhum disco será tocado antes dos portões abaixo. |
| Imagem/preseed (M6) | Planejado | Nenhuma ISO gerada. |

## Portões obrigatórios antes do notebook real

1. **Backup verificado:** copiar os dados importantes para mídia externa e testar a restauração de pelo menos alguns arquivos.
2. **Disco alvo identificado:** registrar modelo, capacidade, partições atuais e caminho do dispositivo. Conferir duas vezes antes de qualquer operação destrutiva.
3. **Decisão de instalação:** dual-boot com o sistema atual ou disco inteiro? Registrar em `DECISIONS.md`.
4. **LUKS:** decidir com ou sem criptografia, ciente de custo de desempenho e da necessidade de guardar senha/header.
5. **Autorização explícita:** somente depois de 1–4, o usuário autoriza a alteração do dispositivo específico.
6. **Energia estável:** notebook na tomada, bateria presente e saudável o suficiente; evitar atualização de BIOS sem necessidade.

Sem esses itens, o trabalho fica em VM e em coleta somente leitura.

## Plano para a VM (M1)

- **Alvo:** Debian 13.8 amd64 mínimo, 1 GB de RAM, 2 vCPUs, BIOS legacy (SeaBIOS) + MBR, tela 1280×800, CPU modelo classe Core2Duo/Merom, **sem passthrough da CPU do host**.
- **Ferramenta proposta:** QEMU; alternativa a discutir: VirtualBox ou outra máquina Linux. O host atual não tem virtualização instalada.
- **Software:** Debian mínimo + X11 + XFCE 4.20 + LightDM + picom; sem GNOME/KDE/Snap/Flatpak/Electron.
- **Disco:** virtual, descartável, com root ext4 e swap em disco de 2 GB; sem LUKS na VM.
- **Método:** scripts idempotentes, com `--dry-run`, log e proteção contra root acidental; provisionamento em etapas verificáveis.
- **Saída esperada:** VM inicia até um desktop mínimo funcional; medições iniciais registradas em `PERFORMANCE.md`.

A VM não prova funcionamento de hardware real; ela valida o sistema base, tema, scripts e comportamento sob 1 GB.

## Plano para o notebook real (M5)

Depois dos portões e com os scripts testados na VM:

1. Bootar o notebook por um Linux live.
2. Confirmar o disco alvo e salvar a identificação.
3. Instalar Debian 13.8 amd64 sem interface gráfica pesada, com root ext4, swap de 2 GB e BIOS legacy/MBR.
4. Adicionar apenas o firmware detectado (Wi-Fi, GPU se necessário) a partir de `non-free-firmware`.
5. Rodar o bootstrap do projeto para instalar XFCE, tema, políticas do Firefox etc.
6. Validar áudio, touchpad, rede, energia e suspensão/hibernação (M5).
7. Só então registrar o sistema como “diário” após uma semana de uso real, se possível.

## Decisões de particionamento (a definir no M1/M5)

- **BIOS legacy + MBR** (sem `/boot/efi`).
- Partições previstas: raiz ext4 e swap em disco (2 GB, ≥ RAM para permitir hibernação).
- Sem partição `/home` separada por padrão, salvo decisão em contrário; backup continua sendo obrigatório.
- Com LUKS: definir se criptografia cobre raiz e swap; documentar recuperação.
- Não usar LVM por padrão (simplicidade e recuperação), salvo necessidade demonstrada.

## Repositórios e atualizações

- Debian 13 (`trixie`), `main` + `trixie-security` + `trixie-updates`, com `non-free-firmware` somente onde necessário.
- Atualizações de segurança automáticas via `unattended-upgrades`; notificador leve a definir no M2.
- Nada de Snap, Flatpak, PPAs ou repositórios de terceiros por padrão.
- Firefox ESR vem do Debian e recebe atualizações de segurança; não fixar versão antiga.
- NTP via `systemd-timesyncd` ou alternativa leve definida no M1.

## Segurança e privacidade

- Usuário diário não-root com `sudo`.
- Firewall padrão negando entrada, com exceções mínimas conforme necessidade (ex.: descoberta de impressora).
- AppArmor se viável; verificar `aa-status`.
- Sem Flash, sem Java no desktop; LibreOffice sem Java/OpenCL/preload.
- Sem Wine, VMs ou emulação Android no build padrão.
- LUKS é opcional; sem ele, o disco não é protegido em caso de roubo.

## O que ainda não está pronto

- [ ] Script de bootstrap da VM.
- [ ] Script de instalação no notebook.
- [ ] Preseed / ISO reproduzível.
- [ ] Testes automatizados de instalação.
- [ ] Documento de uma página “o que funciona / o que não funciona”.
