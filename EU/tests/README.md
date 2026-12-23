# tests/

Testes do Glasswing. **Ainda vazio** (M0).

Previsto:

- `smoke.sh` — verifica pacotes obrigatórios, RAM em idle, serviços habilitados, arquivos de tema, inicialização do navegador, rede, áudio, configuração de atualizações e ausência de assets não autorizados.
- Testes de desempenho com metodologia em `docs/PERFORMANCE.md`.
- Matriz de hardware real (M5) e resultados de VM separados.
- Testes de regressão para scripts idempotentes e `--dry-run`.

Regras:

- Nenhum teste destrutivo roda por padrão.
- Testes que alteram o sistema exigem confirmação explícita.
- Resultados de VM e de notebook real são identificados separadamente.
- O `smoke.sh` só será criado quando houver um sistema instalado (VM) para validá-lo; um stub que não testa nada não deve ser confundido com teste real.
