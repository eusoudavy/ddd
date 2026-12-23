# Design — Glasswing

## Objetivo

Criar uma experiência de desktop coesa, leve e inspirada na era Aero/Vista, que funcione bem em **1280×800** e **1680×1050**, com 1 GB de RAM, sem copiar assets proprietários da Microsoft.

O design não é só “tema bonito”: cada efeito precisa de um modo alternativo que preserve a identidade visual quando o compositor estiver desligado.

## Direção visual

- **Sensação:** vidro azul/verde profundo, luz suave, aurora boreal sobre paisagem, reflexos discretos, sombras macias, tipografia limpa.
- **Paleta base (proposta):**
  - fundo: azul-marinho/grafite `#0b1a2a` a `#12314a`;
  - vidro: azul translúcido `#7fb8e6` com alfa;
  - destaque: ciano suave `#38b6ff` / verde-aurora `#56d6b0`;
  - texto: branco levemente azulado `#f4f8fc`; texto escuro em superfícies claras.
- **Papéis de parede:** artes originais (aurora, paisagem estilizada, composições abstratas de vidro). Nada de papéis de parede do Vista.
- **Tipografia:** Selawik (se licença e disponibilidade forem confirmadas) ou Noto Sans. Tamanhos legíveis em 1280×800; opção de fonte maior e tema de alto contraste.
- **Ícones e cursor:** conjunto original ou permissivamente licenciado, com brilho e profundidade moderados. Nada de ícones do Windows/Vista.
- **Sons:** sons de início/encerramento/notificação originais ou opcionais fornecidos pelo usuário. Silencioso por padrão em Lite Mode.

## Estrutura da área de trabalho

- **Painel inferior** (32–40 px):
  - botão Iniciar (“orb” original) à esquerda;
  - área de lançadores rápidos;
  - lista de tarefas/janelas;
  - área de notificação com rede, bateria, volume, atualizações;
  - relógio com calendário;
  - botão “mostrar área de trabalho”.
- **Menu Iniciar:** Whisker Menu customizado ou equivalente, com busca, favoritos, categorias, locais e botão de bloquear/sair. O botão terá arte original; CSS do GTK aplicará o visual de vidro.
- **Área de trabalho:** poucos ícones por padrão; composição limpa, sem widgets pesados.

## Janelas e compositor

- **xfwm4:** tema próprio com barras de título em gradiente/vidro, botões estilo Aero originais, cantos arredondados já embutidos nos assets (para não depender de blur/GLX), bordas nítidas.
- **picom (XRender):** sombras suaves, leve translucidez, fading de foco, escurecimento de janelas inativas; otimizações para não atualizar sombras desnecessariamente.
- **Limitação esperada:** blur ao vivo do fundo pode não ser viável, porque o backend GLX do picom 12.5 exige OpenGL 3.3 e a GMA X3100 é OpenGL 2.1. O visual de “vidro” será obtido com translucidez, gradientes, realces e fundos estáticos pré-desfocados. Isso será validado no M2.
- **Toggle “Aero Effects”:** liga/desliga picom e efeitos de composição de forma óbvia, com feedback visual.
- **“Lite Mode”:** desliga composição e animações, mantendo o tema opaco coerente (mesma paleta, mesma arte de título, sem transparência). Deve reduzir RAM/CPU de forma mensurável.
- **Transições:** fades curtos e discretos; se causarem latência, serão reduzidos ou desligados sem perder o visual.

## Boot, login e encerramento

- **GRUB:** tema original (fundo escuro com aurora, tipografia Selawik/Noto, destaque ciano). Menu legível em 1280×800; timeout curto.
- **Plymouth:** splash original com brilho suave/aurora; fundo escuro para transições discretas.
- **LightDM:** greeter leve (ex.: `lightdm-gtk-greeter` estilizado; avaliar alternativa) com papel de parede **pré-desfocado** para simular vidro, tipografia legível e botões grandes.
- **Sons:** opcionais, originais ou importados pelo usuário; nunca obrigatórios.

## Hub “Painel de Controle”

Um hub no estilo Painel de Controle, com ícones e categorias, que abre os módulos reais do XFCE e ferramentas próprias:

| Categoria | Módulos |
| --- | --- |
| Aparência e personalização | tema, papel de parede, ícones, fontes, Aero Effects, Lite Mode |
| Tela | resolução, espelhar/estender, brilho, protetor de tela |
| Som | saída, entrada, volume, notificações de volume |
| Rede | NetworkManager, Wi-Fi, Ethernet, VPN |
| Energia | bateria, suspender, tela, tampa, governador |
| Aplicativos padrão | navegador, e-mail, escritório, PDF, mídia |
| Usuários | conta, senha, bloqueio de tela |
| Data e hora | fuso, NTP |
| Atualizações | segurança automática, notificador, histórico |
| Sistema | informações do hardware, discos, recuperação, sobre |

O hub em si deve ser leve: preferir lançador GTK próprio (C ou Python, se o custo de memória for aceitável) que abre os módulos do sistema, sem daemon permanente novo.

## Notificações

- `xfce4-notifyd` estilizado como bolhas discretas de vidro, com som opcional.
- Não cobrir a área de trabalho; agrupar quando possível; respeitar “não perturbe”.
- Atualizações e bateria crítica usam notificações; o resto fica no tray.

## Interação e atalhos

| Ação | Atalho/comportamento | Observação |
| --- | --- | --- |
| Abrir menu Iniciar | tecla Super/Meta (toque) | XFCE pode não aceitar Super sozinho; avaliar `xcape` ou equivalente leve no M2 |
| Abrir gerenciador de arquivos | Super+E | Atalho de teclado do XFCE para Thunar |
| Alternar janelas | Alt+Tab | xfwm4 |
| Trocar de área de trabalho | Ctrl+Alt+setas / grade | xfwm4 |
| OSD de volume | teclas de volume | testar `xfce4-pulseaudio-plugin`/PipeWire |
| OSD de brilho | teclas de brilho | xfce4-power-manager |
| Bloquear tela | atalho e menu Iniciar | light-locker/xflock4; testar |
| Suspender | menu e tampa | testar no M5 |
| Hibernar | menu | depende de swap em disco ≥ RAM; testar |
| Configurações rápidas | clique em rede/som/bateria no tray | painéis leves |

## Acessibilidade

- Fontes legíveis em 1280×800 e opção de aumentar o tamanho.
- Tema de alto contraste alternável.
- Navegação completa por teclado no menu, painel e diálogos.
- Leitor de tela Orca: disponível como opção, **não autostart**; medir memória antes de prometer. Se comprometer o orçamento, documentar e manter alternativas de contraste/teclado.
- Alvos de clique generosos na barra de tarefas e no menu.

## Regras de assets e licenças

1. Toda arte original deve ter autor e licença registrados em `assets/` (arquivo de manifesto a criar no M2).
2. Fontes só entram se a licença permitir redistribuição; manter o texto da licença junto.
3. Nenhum arquivo extraído de instalação Windows/Vista entra no repositório.
4. Importação local opcional será um script separado, que lê arquivos da instalação licenciada do próprio usuário, sem redistribuí-los.
5. Ícones de terceiros seguem a licença original; registrar origem e versão.

## Critérios de aceite do M2

- [ ] Desktop renderiza corretamente em 1280×800 e 1680×1050.
- [ ] Tema cobre GTK 2/3/4, xfwm4, painel, Whisker/Iniciar, LightDM, notificações, ícones e cursor.
- [ ] GRUB e Plymouth com tema original funcionando na VM (legacy BIOS).
- [ ] “Aero Effects” e “Lite Mode” alternam de forma confiável e mensurável.
- [ ] Super abre o menu Iniciar; Super+E abre o Thunar; Alt+Tab e troca de área funcionam.
- [ ] Capturas de tela da VM registradas e comparadas com referências de layout/feel, sem uso de assets proprietários.
- [ ] Nenhum asset da Microsoft presente no repositório.
