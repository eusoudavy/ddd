# Limitações e o que provavelmente não funciona bem

**Status:** limitações *esperadas* com base em 1 GB de RAM, HDD 5400 rpm, Core 2 Duo Merom e GMA X3100. Nada aqui foi medido ainda; cada item será confirmado ou ajustado no M1–M7. Itens confirmados serão marcados como **CONFIRMADO**.

## Resumo para o usuário

Este sistema deve servir bem para: navegação em poucas abas, webmail, Wikipedia, documentos leves, planilhas simples, PDFs, música, vídeos em 480p/720p H.264, impressão em rede e transferência de arquivos do celular.

Este sistema **não** é adequado para: muitas abas pesadas, vídeo 1080p/VP9/AV1 sem falhas, chamadas de vídeo, clientes de chat baseados em Electron, edição pesada de imagem/vídeo, jogos modernos ou multitarefa pesada com 1 GB.

## Tabela de limitações

| # | Limitação | Status | Impacto | Mitigação / plano |
| --- | --- | --- | --- | --- |
| 1 | **1 GB de RAM** | Esperado (limite físico) | Sites modernos e várias abas podem passar de 1 GB; o sistema entra em swap no HDD e engasga | Poucas abas, uBlock Origin, Lite Mode, zram modesto, swap em disco; recomendar 2×2 GB DDR2-667 |
| 2 | **HDD 5400 rpm** | Esperado | Boot, abertura de apps e swap lentos | SSD SATA 2,5" é o upgrade de maior impacto; medir antes/depois |
| 3 | **GMA X3100 / OpenGL 2.1** | Esperado | picom GLX exige OpenGL 3.3; provavelmente não inicia. Blur ao vivo pode ser inviável | XRender como padrão; arte de título com cantos arredondados; fundos pré-desfocados; testar GLX e documentar |
| 4 | **CPU Merom sem SSE4.2/AES-NI** | Esperado (confirmar flags) | Debian 13 `amd64` funciona no baseline x86-64, mas softwares compilados para x86-64-v2 podem falhar; Debian 14 pode mudar o baseline | Confirmar flags no M0; testar Firefox ESR 153 em CPU Merom no M3; não instalar pacotes que exijam v2; planejar suporte de longo prazo |
| 5 | **Vídeo em 1080p, VP9 e AV1** | Esperado | Decodificação por software na CPU pode derrubar frames; GMA X3100 tem aceleração de vídeo limitada | Meta realista: H.264 480p/720p; documentar limites medidos; evitar 1080p |
| 6 | **Widevine / DRM (Netflix, Spotify etc.)** | Esperado | Pode não funcionar ou ser pesado demais; disponibilidade do CDM não é garantida | Não prometer; testar e registrar; oferecer alternativas locais (mpv, Audacious) |
| 7 | **Chamadas de vídeo e chat Electron** | Esperado | Navegador + WebRTC + vídeo + 1 GB é inviável na prática | Documentar como não suportado; usar alternativas leves quando existirem |
| 8 | **AbiWord** | Esperado (risco de manutenção) | Removido do Debian testing em 2026; pode ter bugs de DOCX | Testar cedo; LibreOffice como fallback; associações claras |
| 9 | **LibreOffice** | Esperado | Pesado para 1 GB e HDD; Java/OpenCL/preload pioram | Desabilitar Java/OpenCL/preload; usar AbiWord/Gnumeric para trabalho leve |
| 10 | **Formatação DOCX/XLSX** | Esperado | Layout pode mudar entre suítes | Testar ida e volta com amostras reais; documentar diferenças |
| 11 | **Wi-Fi antigo** | Esperado | Placas 802.11a/b/g ou draft-n de 2007: velocidade baixa, possível instabilidade com WPA3, firmware proprietário | Identificar ID PCI; usar firmware correto; Ethernet/USB tethering; troca de placa sujeita à whitelist da BIOS |
| 12 | **Bluetooth, webcam, digital, modem, WWAN** | Desconhecido | Podem não existir ou não funcionar | Verificar presença no M0; só instalar driver/serviço se existir e funcionar; sem promessa |
| 13 | **Hibernação** | Esperado | Depende de swap em disco ≥ RAM e retomada confiável | Swap de 2 GB; validar no M5; se instável, remover a opção do menu |
| 14 | **Suspender/retomar** | Desconhecido | Pode ter quirks de ACPI/GPU | Testar no M5; documentar passos de recuperação |
| 15 | **Leitor de tela (Orca)** | Esperado | Pode consumir memória relevante em 1 GB | Opcional, sem autostart; medir; manter alto contraste e navegação por teclado |
| 16 | **Boot gráfico (Plymouth/GRUB)** | Desconhecido | Resolução/transição pode variar com KMS e BIOS | Testar na VM e no notebook; manter fallback texto legível |
| 17 | **Sem Secure Boot / UEFI** | Esperado | BIOS legacy/MBR; não há Secure Boot | Não aplicável; segurança via updates, firewall, AppArmor e senha de usuário; LUKS opcional |
| 18 | **LUKS** | Opcional | Custo de CPU/HDD e necessidade de guardar chave/header | Só se o usuário aceitar; documentar recuperação |
| 19 | **Aplicativos de 32 bits** | Não suportado por padrão | Alguns apps antigos exigem multiarch i386 | Evitar; não instalar i386 por padrão |
| 20 | **Navegador não é eterno** | Risco futuro | Firefox ESR 153 é atual, mas um dia exigirá baseline maior ou mais RAM | Manter Debian atualizado; monitorar requisitos; não fixar versão antiga |
| 21 | **Atualizações e tempo** | Esperado | Navegador moderno consome cada vez mais; 1 GB fica mais apertado com o tempo | Atualizações de segurança contínuas; medir a cada atualização maior; recomendar upgrades |
| 22 | **Sons de inicialização** | Opcional | Podem atrasar boot/desligamento ou não tocar em todos os estados | Originais, opcionais e silenciosos em Lite Mode |

## O que faremos quando uma limitação for confirmada

1. Registrar a medição em `PERFORMANCE.md` e a limitação aqui como **CONFIRMADO**.
2. Se houver correção leve, criar toggle ou opção documentada (ex.: Lite Mode).
3. Se não houver solução aceitável em 1 GB, dizer isso claramente no guia de uma página e recomendar SSD/RAM.
4. Nunca remover silenciosamente uma função central à usabilidade para “bater a meta”.
