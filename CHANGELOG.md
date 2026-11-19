# Changelog

## 2.1.0 — 2026-11-19

- Mantida a base existente de Farm, Kaitun, ESP, raids, eventos, lojas e preferências.
- Nova aba PC / Potassium com diagnóstico local por capacidade e aliases de APIs.
- F8 para parada geral e F9 para interface, ignorando texto e eventos processados.
- FPS configurável com restauração quando possível; anti-inatividade opcional.
- Alertas locais de frutas observadas; cópia de servidor e catálogo de funções.
- Busca paginada de servidores com filtros, cooldown, cancelamento e tratamento HTTP.
- Reabertura opcional após teleporte, com guarda para fila duplicada no mesmo JobId.
- PCSupport/PCSuite separados, embutidos e cobertos por testes com simulações.
- Catálogo de declarações de controles e pesquisa com fontes/limitações documentadas.
- Corrigido texto legado que dizia não haver persistência de configurações.
- Compilação/testes locais; Potassium, combate e recompensas não validados no jogo.

## 2.0.0 — 2026-11-08

- Nova Central da sessão, navegação rápida e contagem local de tarefas/falhas.
- Módulo puro JobHealth, embutido e testado separadamente.
- Proteção contra resultados de execuções antigas, espera entre erros e limpeza
  de tarefas com três falhas consecutivas, inclusive sem widget associado.
- Relatório DEBUG com estado, ciclos, erros e motivo de parada por tarefa.
- Preservados Library, controles e formato de preferências; nenhuma migração de dados.
- Testes de compilação normal/otimizada, Kaitun, runner e central com mocks.
- Código novo próprio; nenhum hub de terceiros foi incorporado nesta atualização.
- Combate, coordenadas e recompensas não foram validados dentro do Roblox.
