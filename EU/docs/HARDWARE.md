# Hardware — HP Compaq 6710b

**Status:** nenhum dado coletado do notebook real ainda.
**Última atualização:** 2026-12-22

Este documento separa três coisas:

1. **Fatos verificados no alvo** — só entram aqui depois de medidos no notebook.
2. **Documentação do fabricante** — útil para planejar, mas não substitui a medição.
3. **Hipóteses e incógnitas** — o que ainda precisa ser confirmado.

> **Regra:** verificar, nunca assumir. O hardware exato deste exemplar pode diferir das opções de fábrica.

## Como coletar

No notebook, a partir de um Linux live (de preferência dentro da sessão gráfica) ou de uma instalação Linux existente:

```bash
bash scripts/discover.sh --dry-run
bash scripts/discover.sh --output reports/m0-laptop
```

O log fica em `reports/m0-laptop/discover.log`. Ele é sanitizado (sem séries, UUID, WWN, asset tags ou MACs), mas revise antes de compartilhar. `reports/` é ignorado pelo Git. **Não faça commit do log bruto.**

Depois, preencha as tabelas abaixo com os valores verificados. Onde não houver dado, escreva explicitamente `NÃO VERIFICADO`.

## Resumo do alvo

| Campo | Valor verificado | Evidência (seção do log) | Status |
| --- | --- | --- | --- |
| Modelo / SKU | | | NÃO VERIFICADO |
| Número de série | **não registrar** | — | — |
| BIOS (versão/data) | | | NÃO VERIFICADO |
| Modo de boot (Legacy/UEFI) | | | NÃO VERIFICADO |
| Tabela de partições (MBR/GPT) | | | NÃO VERIFICADO |
| Sistema atualmente instalado | | | NÃO VERIFICADO |
| Backup com restauração testada? | | | NÃO VERIFICADO |

## CPU e plataforma

| Campo | Valor verificado | Status |
| --- | --- | --- |
| Modelo exato da CPU | | NÃO VERIFICADO |
| Família/stepping (Merom, Penryn etc.) | | NÃO VERIFICADO |
| Núcleos / threads / clock | | NÃO VERIFICADO |
| Flag `lm` (64 bits) | | NÃO VERIFICADO |
| `ssse3` | | NÃO VERIFICADO |
| `sse4_1` | | NÃO VERIFICADO |
| `sse4_2` | | NÃO VERIFICADO |
| `aes` (AES-NI) | | NÃO VERIFICADO |
| `popcnt` / `cx16` / `lahf_lm` | | NÃO VERIFICADO |
| Nível x86-64 (v1/v2) | | NÃO VERIFICADO |
| Driver de frequência / governadores | | NÃO VERIFICADO |
| Chipset (sul/norte) | | NÃO VERIFICADO |

**Decisão obrigatória:** se `lm` estiver ausente, **não usar userland 64 bits** e parar para reavaliar. O `discover.sh` avisa sobre isso.

## Memória

| Campo | Valor verificado | Status |
| --- | --- | --- |
| RAM total | | NÃO VERIFICADO |
| Slot 1 (tamanho/velocidade) | | NÃO VERIFICADO |
| Slot 2 (tamanho/velocidade) | | NÃO VERIFICADO |
| Slots livres | | NÃO VERIFICADO |
| Máximo suportado | | NÃO VERIFICADO |
| Configuração atual (1×1 GB? 2×512 MB?) | | NÃO VERIFICADO |

## Armazenamento

| Campo | Valor verificado | Status |
| --- | --- | --- |
| Disco interno (`/dev/...`) | | NÃO VERIFICADO |
| Modelo / firmware | | NÃO VERIFICADO |
| Tipo (HDD 5400 rpm / SSD) | | NÃO VERIFICADO |
| Capacidade | | NÃO VERIFICADO |
| SMART geral (PASSED/FAILED) | | NÃO VERIFICADO |
| Setores realocados / pendentes | | NÃO VERIFICADO |
| Horas de funcionamento (power-on hours) | | NÃO VERIFICADO |
| Saúde da bateria do notebook (se aplicável) | | NÃO VERIFICADO |

> O `discover.sh` executa apenas `smartctl -a` e `hdparm -I` (leitura). Não executa testes SMART, `badblocks`, `fsck` nem escrita.

## Gráficos e tela

| Campo | Valor verificado | Status |
| --- | --- | --- |
| GPU (nome e ID PCI) | | NÃO VERIFICADO |
| Driver de kernel em uso | | NÃO VERIFICADO |
| Driver Mesa / renderer (`crocus`, `llvmpipe` etc.) | | NÃO VERIFICADO |
| Versão do OpenGL | | NÃO VERIFICADO |
| Resolução nativa / painel | | NÃO VERIFICADO |
| Saídas externas (VGA etc.) | | NÃO VERIFICADO |
| GLX funcional? | | NÃO VERIFICADO |

**Atenção:** os documentos da HP que consultei listam apenas GMA X3100 UMA para o 6710b. Se `lspci` mostrar uma GPU ATI/AMD discreta, pare e reavalie os drivers antes de prosseguir.

## Rede

| Campo | Valor verificado | Status |
| --- | --- | --- |
| Ethernet (modelo e ID PCI) | | NÃO VERIFICADO |
| Wi-Fi (modelo e ID PCI exato) | | NÃO VERIFICADO |
| Driver de kernel do Wi-Fi | | NÃO VERIFICADO |
| Firmware necessário (pacote) | | NÃO VERIFICADO |
| Faixas suportadas (2,4/5 GHz) | | NÃO VERIFICADO |
| WPA2 / WPA3 testados | | NÃO VERIFICADO |
| Chave física de rádio / opção de BIOS | | NÃO VERIFICADO |
| Bluetooth presente? (ID USB) | | NÃO VERIFICADO |
| Modem / WWAN presente? | | NÃO VERIFICADO |

**Decisão obrigatória:** não escolher `firmware-iwlwifi`, `firmware-b43-installer` ou outro pacote antes do ID PCI exato. O `discover.sh` apenas coleta IDs e mensagens; ele não instala firmware.

## Áudio, entrada e opcionais

| Campo | Valor verificado | Status |
| --- | --- | --- |
| Codec de áudio e ID PCI | | NÃO VERIFICADO |
| Speaker interno | | NÃO VERIFICADO |
| Saída de fones | | NÃO VERIFICADO |
| Microfone integrado | | NÃO VERIFICADO |
| Teclas de volume / mudo | | NÃO VERIFICADO |
| Touchpad (modelo/barramento) | | NÃO VERIFICADO |
| Tap-to-click / rolagem com dois dedos | | NÃO VERIFICADO |
| Teclas de brilho | | NÃO VERIFICADO |
| Webcam (`/dev/video*`) | | NÃO VERIFICADO |
| Leitor de digital | | NÃO VERIFICADO |
| Leitor de cartões | | NÃO VERIFICADO |
| Outros USB relevantes | | NÃO VERIFICADO |

## Energia, bateria e térmica

| Campo | Valor verificado | Status |
| --- | --- | --- |
| Bateria detectada (BAT0/BAT1) | | NÃO VERIFICADO |
| Capacidade de projeto | | NÃO VERIFICADO |
| Capacidade cheia | | NÃO VERIFICADO |
| Saúde aproximada | | NÃO VERIFICADO |
| Ciclos | | NÃO VERIFICADO |
| Adaptador AC detectado | | NÃO VERIFICADO |
| Temperatura em idle | | NÃO VERIFICADO |
| Comportamento da ventoinha | | NÃO VERIFICADO |
| Sensores disponíveis (coretemp etc.) | | NÃO VERIFICADO |
| Suspender/retomar | | NÃO VERIFICADO (M5) |
| Hibernar | | NÃO VERIFICADO (M5) |

## Documentação do fabricante (não verificada neste exemplar)

Levantamento em QuickSpecs/service guide do HP Compaq 6710b; serve apenas como referência de planejamento:

- Chipset: Mobile Intel GM965 + ICH8M.
- Gráficos: Intel GMA X3100 integrada (UMA), memória compartilhada.
- Memória: DDR2-667, 2 slots SO-DIMM, máximo 4 GB (2×2 GB).
- Tela: 15,4" WXGA 1280×800 ou WSXGA+ 1680×1050.
- Armazenamento: SATA 2,5", opções de 80/120/160 GB a 5400 rpm (e 80 GB a 7200 rpm em algumas configurações).
- CPU: opções documentadas incluem T7100, T7300, T7500, T7700 e, em versões posteriores, T8100/T8300/T9300/T9500. **Não presuma** qual está instalada.
- Wi-Fi: opções de fábrica incluem Broadcom 4311AG, Intel PRO/Wireless 3945ABG/BG e Intel 4965AG/AGN. O ID PCI exato é que decide.
- Áudio: codec Analog Devices AD1981HD, HDA.
- Comunicações: Broadcom NetLink Gigabit Ethernet; modem 56K; Bluetooth 2.0 opcional; WWAN opcional em alguns modelos.
- Segurança: TPM 1.2 e leitor de digital em algumas configurações.
- Boot: BIOS legacy. **Confirmar** ausência de UEFI e tipo de tabela de partições.

## Contradições e achados inesperados

Preencher somente após a descoberta:

- Nenhum registrado ainda.

## Privacidade

- Não armazenar número de série, UUID, endereço MAC, chave de recuperação ou senha de BIOS neste arquivo.
- O log bruto/sanitizado fica em `reports/`, fora do Git.
- Compartilhar apenas o necessário para o diagnóstico.
