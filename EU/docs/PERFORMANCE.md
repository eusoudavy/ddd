# Desempenho

**Status:** nenhuma medição foi executada ainda. Este documento define metas, método e os campos que serão preenchidos no M1–M7.

## Metas no hardware original (1 GB de RAM, HDD 5400 rpm)

| Métrica | Meta | Status |
| --- | --- | --- |
| RAM em idle no desktop, após estabilizar | abaixo de 250 MB | NÃO MEDIDO |
| CPU em idle | abaixo de ~2% | NÃO MEDIDO |
| Boot até desktop utilizável no HDD original | até 60 s | NÃO MEDIDO |
| Edição leve / gerenciamento de arquivos (total) | ~450–500 MB | NÃO MEDIDO |
| Página web pesada | pode passar de 1 GB; não há promessa de caber em RAM | NÃO MEDIDO |

**Honestidade obrigatória:** 1 GB é o limite real. Se uma meta não for atingida, o resultado será publicado com a causa e a troca envolvida, sem esconder números. Recomendação forte: SSD 2,5" + 2×2 GB DDR2-667.

## Regras de medição

- Medições de **VM** e do **notebook real** ficam em tabelas separadas; nunca misturar.
- Registrar: data, versão do kernel, versão dos pacotes principais (XFCE, Firefox ESR, picom, Mesa), configuração da VM (CPU, RAM, disco), governador de CPU e backend do compositor.
- Aguardar estabilização (ex.: 5–10 min após login; definir e manter o mesmo tempo em todas as rodadas).
- Repetir cada medição pelo menos 3 vezes quando fizer sentido; registrar mediana e dispersão.
- Anotar o que estava aberto (abas, extensões, serviços).
- Não comparar números de TCG sem aceleração com hardware real como se fossem equivalentes.

## Ferramentas previstas

- Memória: `free -m`, `ps`/`smem` (se disponível), `systemd-cgtop`, contagem de processos do Firefox.
- CPU: `vmstat`, `pidstat` (sysstat), `top` em lote, amostragem de `/proc/stat`; `powertop` opcional.
- Boot: `systemd-analyze`, `systemd-analyze blame`, `systemd-analyze critical-chain`.
- Disco: `hdparm -Tt` (somente leitura, após instalação), `iostat`.
- Gráficos: `glxinfo -B`, `xdriinfo`, benchmark manual de arrastar janela/scroll, teste de XRender versus GLX no picom.
- Vídeo: mpv com `--stats`, contagem de frames perdidos, uso de CPU por resolução/codec.
- Energia/térmica: `sensors`, `upower`, frequência e temperatura sob carga leve.

## Métricas por cenário

### 1. Desktop em idle

- Após login, sem aplicativos extras, após o período de estabilização.
- Coletar: `free -m` (used/available), soma RSS dos processos do usuário, top 10 processos por RSS, CPU idle via `vmstat 1 60`, temperatura, frequência.
- Comparar: Aero Effects ligado × Lite Mode.

### 2. Boot

- Do GRUB até `graphical.target` e até o painel responder.
- Registrar `systemd-analyze` e, no notebook real, cronômetro manual (HDD original).
- Medir também tempo de desbloqueio do LightDM até o desktop.

### 3. Firefox ESR

- Inicialização fria e quente; uma aba em `about:blank`; uma aba em site leve; site de notícias; Wikipedia; webmail; YouTube 480p/720p; PDF.
- Registrar RAM total do Firefox (soma dos processos), RSS do processo pai, número de processos de conteúdo e uso de CPU.
- Medir com as políticas finais (sem Pocket/telemetria/estudos, uBlock Origin ou equivalente, limites de processos).
- Testar também com `dom.ipc.processCount` ajustado, se necessário, documentando o trade-off de segurança/estabilidade.

### 4. Aplicativos

- AbiWord, Gnumeric, LibreOffice Writer/Calc, Thunar, qpdfview/MuPDF, mpv, Audacious/DeaDBeeF, Claws Mail.
- Registrar tempo de abertura e memória total com um documento típico.
- Verificar ida e volta de DOCX/XLSX/PDF com arquivos reais.

### 5. Mídia

- H.264 480p e 720p (meta de fluidez).
- Testar 1080p, VP9 e AV1 para documentar limites; não prometer fluidez.
- Verificar se há decodificação por hardware VA-API disponível; se não houver, o custo cai na CPU Merom.
- DRM/Widevine: testar e documentar; Netflix/Spotify não são prometidos.

### 6. Compositor

- XRender: medir uso de CPU com janela arrastada, scroll e fade; observar latência de digitação.
- GLX: tentar iniciar; se falhar por OpenGL < 2.0/3.3, registrar a mensagem exata. Se funcionar, comparar com XRender.
- Testar desligar sombras/blur para ver o ganho.

## Swap, zram e tuning (plano do M3)

- **Swap em disco:** 1,5–2 GB (com 1 GB de RAM, usar 2 GB para permitir hibernação; validar no M5). Se for swapfile, verificar suporte a resume; se não, swap partition.
- **zram:** tamanho modesto (testar 128–256 MB, zstd/lz4) para aliviar pressão de memória antes de tocar no HDD; medir custo de CPU.
- **swappiness:** começar em valor baixo (ex.: 10–20) e testar 30; escolher com base em medições de navegação e troca de janelas.
- **vfs_cache_pressure:** testar 50–100; escolher por medição.
- **Hibernação:** requer swap em disco ≥ RAM; zram não serve para retomar. Validar no M5; se instável, documentar e desabilitar no menu.
- **Governador de CPU:** verificar drivers disponíveis (`acpi-cpufreq`, `intel_pstate` não se aplica a Core 2) e testar `ondemand`/`schedutil`/`powersave` conforme kernel; priorizar resposta interativa com temperatura sob controle.
- **Serviços:** auditar `systemctl list-unit-files --state=enabled`, `systemd-analyze blame`, autostart em `~/.config/autostart` e `/etc/xdg/autostart`; desabilitar indexadores, telemetria, impressoras sem uso e daemons desnecessários. Cada remoção registrada em `DECISIONS.md`.

## Template de registro de resultados

| Data | Ambiente | Cenário | Versão/config | RAM | CPU | Observações |
| --- | --- | --- | --- | --- | --- | --- |
| | | | | | | |

## Histórico

- 2026-12-22 — documento criado; nenhuma medição realizada.
