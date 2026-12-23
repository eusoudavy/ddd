# iso/

Construção da imagem instalável ou do instalador com preseed. **Ainda vazio** (M0; pertence ao M6).

Decisão prevista:

- Avaliar **live-build** versus **preseed do instalador Debian + provisionamento no primeiro boot**.
- Com 1 GB de RAM, um instalador live com GUI pode ser desconfortável; o caminho com preseed tende a ser o padrão conservador.
- Meta: ISO abaixo de 2,5 GB, com checksums e instruções de instalação reproduzíveis.
- Nenhuma ISO deve ser gerada antes de os scripts de provisionamento estarem testados na VM.

Arquivos previstos: `build.sh`, `preseed/`, `includes/`, `branding/`, `README.md` de instruções e `SHA256SUMS` gerado no build.
