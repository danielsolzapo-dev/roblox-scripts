# Referências estudadas e decisões

Análise estática em 2026-11-08. Não é auditoria completa nem confirmação de
funcionamento ou segurança. Referências mutáveis não são dependências da atualização.
Nenhum código desses cinco projetos foi incorporado nesta mudança.

| Repositório | Arquivos examinados | Decisão |
| --- | --- | --- |
| ru-3/W-Azeox | scripts/Bloxfruit.lua, LICENSE e árvore | Referência de categorias; arquivo monolítico com muitas tarefas e estado global. Licença própria exige créditos, identificação de modificações e restringe venda. |
| Thuan6565/Script | Saygex.lua e árvore | Fluxo de quests legível; funções ESP duplicadas, cancelamento frágil e discrepância entre Blox Fruits/Blox Fruit na seleção de arma. Não incorporar sem confirmar licença. |
| MUXHUB169/BloxFruits-Auto-farm | README.md (contém o código) | Referência histórica Update 17; escopo de tween e tarefas aninhadas precisam de revisão. |
| acsu123/HohoV2 | AStar, Heap, ObjectPool, DragModule, SliderModule, TopbarUI, Sirius, arquivo 6e2b49974e4f9582, catálogo English e árvore BloxFruit | Módulos legíveis de UI e ciclo de vida; AStar requer revisão. Arquivo 6e2b49974e4f9582 ofuscado; huhuhud.lua de cerca de 7 MB não retornou conteúdo pela integração. Não foi estudado integralmente nem desofuscado. Catálogos não comprovam funções implementadas. |
| GleoDod/Bloxfruits-Autofarm | Bloxfruits-Autofarm.lua inteiro | Exemplo mínimo; seleciona primeiro inimigo, não trata respawn e envia mouse pressionado sem soltura correspondente. Não usar como base do farm. |

## Aplicação no nosso hub

Usar o estado atual do próprio repositório, conservar o controlador único de
movimento e o ciclo de vida existente. Acrescentar saúde observável de tarefas,
respeitar gerações ao retornar de callbacks e não permitir repetição apertada
após erros. Preservar formatos e controles de preferências, sem ativar tarefas
no carregamento. Interface lê snapshots e reaproveita ações existentes.

O código legado contém créditos e portes anteriores; essa análise não atribui
licença própria nem autoria original a esses trechos. As novas mudanças não
revalidam integralmente o legado ou todas as suas dependências.
