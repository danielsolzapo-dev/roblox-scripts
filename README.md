# XERECA HUB 2.1.0 — Blox Fruits PC

Hub existente ampliado com controles de PC e diagnóstico para o ambiente Potassium.
Código Luau legível, com WindUI integrada e carregador fixado em um commit validado.
A publicação passou por compilação e testes locais com simulações; **não foi
executada no Potassium nem no cliente Roblox**. Não há garantia de funcionamento
de todas as ações na versão atual do jogo.

## Carregar

Entre no Blox Fruits e execute no seu ambiente cliente:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/danielsolzapo-dev/roblox-scripts/main/main.lua"))()
```

1. Abra **PC / Potassium** e clique em **Diagnóstico PC / Potassium**.
2. Confira também **Settings > Verificar compatibilidade** para estruturas do jogo.
3. Escolha arma e modo na aba **Farm**, ou configure **Kaitun**.
4. Ative individualmente as funções desejadas. O carregamento não inicia farms.
5. Use **F8** para parar automações, **F9** para mostrar/ocultar ou **Ctrl esquerdo**
   pelo controle já existente. F8/F9 ignoram chat e caixas de texto.

## Funções disponíveis no código

| Categoria | Recursos |
| --- | --- |
| Farm | Level Farm, missões, alvo próximo, materiais, bosses, mastery, BRING e habilidades |
| Kaitun | Progressão coordenada, Saber e acesso ao Segundo Sea |
| ESP | Jogadores, ilhas, baús, frutas, flores, berries e eventos conforme o mar |
| Frutas | Random, coleta/armazenamento e consulta/compra de estoque pelos controles existentes |
| Raids | Compra de chip, início, combate, próxima ilha e Law conforme o mar |
| Eventos marítimos | Alvos marítimos, ilhas especiais, coleta por contato e navegação de barco |
| Progressão e lojas | First Sea, Dragon Dojo, Race V4, estilos, habilidades e compras com requisitos |
| Teleporte e câmera | Ilhas, NPCs, jogadores, espectador, reentrada e JobId |
| Sessão | Progresso observado, busca, favoritos, perfis locais e histórico de falhas |
| PC / Potassium | Diagnóstico de APIs, FPS, anti-inatividade, alertas de frutas, atalhos e servidores |

Consulte o [catálogo estático](docs/FUNCOES.md). Para a lista efetiva do mar atual,
use **PC / Potassium > Copiar catálogo de funções**. As ações dependem dos dados,
remotes, requisitos e validações do jogo; ter um botão não comprova recompensa,
dano ou conclusão. Não foram incorporados loaders de Redz, Hoho ou outros hubs
pesquisados. O legado conserva seus créditos e portes anteriores.

## Novos recursos de PC

- Descoberta por capacidade, incluindo aliases de APIs como `queueonteleport` e
  `queue_on_teleport`. O nome do executor é consultado quando a API existe.
- Limite de FPS entre 30 e 360, com restauração ao descarregar quando o limite
  original pode ser consultado. O valor é um limite solicitado, não FPS garantido.
- Anti-inatividade opcional por evento e alertas locais de frutas observadas no
  nível principal de Workspace. Não encontra frutas não replicadas ao cliente.
- Busca de servidores públicos: ordem por população, mínimo/máximo de jogadores,
  exclusão do servidor atual/visitados/lotados, até cinco páginas e intervalo
  mínimo de 15 segundos entre buscas. Pode haver limitação HTTP do Roblox.
- Cancelamento de busca, reabertura opcional do hub após teleporte, cópia de
  PlaceId/JobId e exportação do catálogo. Reabertura exige API de fila no executor
  e reinjeção disponibilizada pelo próprio executor. Nenhum farm é retomado.
- **Parar tudo/F8** cancela buscas e desativa anti-inatividade, alertas e futuras
  filas. Uma entrada já entregue à fila externa não pode ser removida
  individualmente; o hub não limpa filas pertencentes a outros scripts.

## Preferências e dados

Preservado o formato `XerecaHub_<UserId>.preferences.v1.json`, sem migração.
Preferências/perfis não iniciam automações ao serem carregados. Configurações PC
podem ser ajustadas pelos controles; efeitos de FPS só ocorrem pelo botão Aplicar.
O novo módulo não envia telemetria. A busca consulta somente a API pública de
servidores; o loader consulta este repositório. O webhook Discord já existente
continua opcional e depende de configuração explícita no hub.

## Diagnóstico

Se uma função falhar, copie **Diagnóstico PC** e **Settings > Copiar relatório
DEBUG**. Não coloque cookies, tokens, senhas ou URLs privadas de webhook em issues.
A presença de uma API não garante que o executor permita sua execução. Para
estruturas ausentes, use o diagnóstico e informe mar, nível, arma e função afetada.
O Roblox proíbe exploits; consulte [a orientação oficial](https://en.help.roblox.com/hc/en-us/articles/203312450-Cheating-and-Exploiting).

## Desenvolvimento e testes

Com os executáveis oficiais `luau` e `luau-compile`:

```bash
python tests/run_hub.py /caminho/luau /caminho/luau-compile
```

O runner verifica compilação do Standalone em `-O0`/`-O1`, módulos embutidos,
Kaitun, saúde/ciclo de vida de tarefas, central da sessão, capacidades PC, FPS,
atalhos, fila, paginação e cancelamento de buscas com simulações locais.
Esses testes não comprovam execução de combate, recompensas ou interface no jogo.

Ao editar módulos separados, sincronize antes de publicar:

```bash
python scripts/sync_kaitun.py
python scripts/sync_job_health.py
python scripts/sync_pc_support.py
python scripts/sync_pc_suite.py
```

O `main.lua` referencia o commit do Standalone. Publique os módulos e o Standalone
primeiro; depois atualize esse identificador no carregador e recompile `main.lua`.
Não é um LocalScript portátil para Roblox Studio. Consulte [as referências](docs/REFERENCIAS.md),
[a pesquisa desta atualização](docs/PESQUISA_2026-11-19.md) e o [changelog](CHANGELOG.md).
