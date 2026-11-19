# Funções do XERECA HUB 2.1.0

Catálogo estático das declarações encontradas no código do repositório.
Uma declaração não comprova funcionamento no Blox Fruits atual. Há controles
criados dinamicamente (lojas, ESP, ilhas, habilidades) que não aparecem nesta lista.
Os controles são filtrados por mar. Para o catálogo efetivamente disponível,
use **PC / Potassium > Copiar catálogo de funções** no jogo.

## Categorias

- Farm: Level, alvo próximo, materiais, bosses, mastery e agrupamento de NPCs.
- Kaitun: coordenação de progressão, Saber e acesso ao Segundo Sea.
- ESP: jogadores, ilhas, baús, frutas, flores e objetos de eventos por mar.
- Frutas: coleta, armazenamento, random e estoque/compra conforme controles.
- Raids: chips, início, combate, próxima ilha e Law no mar correspondente.
- Eventos marítimos: combate, ilhas especiais, coleta por contato e barcos.
- Progressão: First Sea, Dragon Dojo, Race V4 e compras conforme requisitos.
- Teleporte: ilhas, NPCs, jogadores, câmera, reentrada e JobId.
- Interface: busca, favoritos, perfis, preferências, progresso e diagnóstico.
- PC: identificação de APIs, F8/F9, FPS, anti-inatividade, alertas locais,
  reabertura após teleporte e busca paginada de servidores.

## Declarações estáticas

| Aba/variável | Controle | Tipo | Fonte |
| --- | --- | --- | --- |
| Settings | WindUI: transparência | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L40701) |
| Settings | Voltar para Fluent (backup completo) | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L40704) |
| Settings | Theme: Midnight | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L40723) |
| Settings | Theme: Dark | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L40724) |
| Settings | Theme: Light | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L40725) |
| Settings | Ativar toggle | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L40727) |
| Settings | Mostrar notificação | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L40734) |
| Farm | Fast Attack | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L41001) |
| Fruit | Random Fruit | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L41136) |
| Fruit | Auto Random Fruit | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L41137) |
| Settings | Limpar resumo de paradas | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L41200) |
| Settings | Ativar webhook Discord | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L41235) |
| Settings | Webhook:  | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L41243) |
| Settings | Testar webhook | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L41245) |
| Farm | Recuperar farm travado | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L43504) |
| Farm | Pausar farm ao usar WASD | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L43506) |
| Farm | Manter posição fixa no farm | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L43509) |
| Farm | Ataque do farm | dropdown | [código](../RobloxUILibrary/Standalone.client.luau#L43515) |
| Farm | Auto equipar arma selecionada | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L43518) |
| Farm | Arma | dropdown | [código](../RobloxUILibrary/Standalone.client.luau#L43519) |
| Farm | Modo | dropdown | [código](../RobloxUILibrary/Standalone.client.luau#L43520) |
| Farm | Material | dropdown | [código](../RobloxUILibrary/Standalone.client.luau#L43527) |
| Farm | Boss | dropdown | [código](../RobloxUILibrary/Standalone.client.luau#L43528) |
| Farm | Finalizar mastery | dropdown | [código](../RobloxUILibrary/Standalone.client.luau#L43529) |
| Farm | Ativar farm selecionado | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43534) |
| Farm | Level Farm | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L43544) |
| Farm | BRING: agrupar NPCs da missão | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L43594) |
| Farm | Usar skills Z/X/C/V/F | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L43598) |
| Farm | Skill  | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L43600) |
| Farm | Parar todos os movimentos | button | [código](../RobloxUILibrary/Standalone.client.luau#L43602) |
| pagePlayer | Auto Haki do Armamento | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43607) |
| pagePlayer | Auto Haki da Observação | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43611) |
| pagePlayer | Auto ativar Race V3 | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43616) |
| pagePlayer | Auto ativar Race V4 | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43617) |
| pagePlayer | Auto  | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43622) |
| pagePlayer | Pulo contínuo | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L43628) |
| Farm | Coletar chests por contato | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43632) |
| Farm | Coletar berries | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43639) |
| Fruit | Proteger favoritas ao soltar | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L43662) |
| Fruit | Soltar frutas do inventário | button | [código](../RobloxUILibrary/Standalone.client.luau#L43746) |
| Fruit | Guardar frutas do inventário | button | [código](../RobloxUILibrary/Standalone.client.luau#L43764) |
| Fruit | Auto guardar frutas | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43765) |
| Fruit | Ir até fruta caída | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43766) |
| pageRaid | Chip | dropdown | [código](../RobloxUILibrary/Standalone.client.luau#L43791) |
| pageRaid | Comprar chip selecionado | button | [código](../RobloxUILibrary/Standalone.client.luau#L43793) |
| pageRaid | Auto comprar chip | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43794) |
| pageRaid | Iniciar raid | button | [código](../RobloxUILibrary/Standalone.client.luau#L43795) |
| pageRaid | Auto iniciar raid | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43796) |
| pageRaid | Auto próxima ilha | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43797) |
| pageRaid | Auto despertar fruta | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43798) |
| pageRaid | Comprar microchip Law | button | [código](../RobloxUILibrary/Standalone.client.luau#L43799) |
| pageRaid | Iniciar Law | button | [código](../RobloxUILibrary/Standalone.client.luau#L43800) |
| pageRaid | Auto comprar microchip Law | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43801) |
| pageRaid | Auto iniciar Law | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43802) |
| pageShop | Barco | dropdown | [código](../RobloxUILibrary/Standalone.client.luau#L43812) |
| pageShop | Comprar barco | button | [código](../RobloxUILibrary/Standalone.client.luau#L43813) |
| pageShop | Comprar Haki Color | button | [código](../RobloxUILibrary/Standalone.client.luau#L43814) |
| pageShop | Auto Legendary Sword Dealer | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43815) |
| pageShop | Auto comprar habilidades básicas | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43816) |
| pageShop | Trocar Bones | button | [código](../RobloxUILibrary/Standalone.client.luau#L43819) |
| pageShop | Auto trocar Bones | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43820) |
| pageSea | Rezar na Kitsune Statue | button | [código](../RobloxUILibrary/Standalone.client.luau#L43821) |
| pageTP | Ilha (confira o mar) | dropdown | [código](../RobloxUILibrary/Standalone.client.luau#L43826) |
| pageTP | Ir à ilha selecionada | button | [código](../RobloxUILibrary/Standalone.client.luau#L43827) |
| pageTP | NPC deste servidor | dropdown | [código](../RobloxUILibrary/Standalone.client.luau#L43839) |
| pageTP | Atualizar NPCs | button | [código](../RobloxUILibrary/Standalone.client.luau#L43840) |
| pageTP | Ir até NPC | button | [código](../RobloxUILibrary/Standalone.client.luau#L43841) |
| pageTP | Jogador | dropdown | [código](../RobloxUILibrary/Standalone.client.luau#L43848) |
| pageTP | Atualizar jogadores | button | [código](../RobloxUILibrary/Standalone.client.luau#L43849) |
| pageTP | Ir até jogador | button | [código](../RobloxUILibrary/Standalone.client.luau#L43850) |
| pageTP | Observar jogador | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43858) |
| pageTP | Câmera no jogador selecionado | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43873) |
| pageTP | Reentrar no servidor | button | [código](../RobloxUILibrary/Standalone.client.luau#L43880) |
| pageTP | Entrar no JobId | button | [código](../RobloxUILibrary/Standalone.client.luau#L43882) |
| ESPtab | ESP  | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L43884) |
| pageSea | Alvo | dropdown | [código](../RobloxUILibrary/Standalone.client.luau#L43888) |
| pageSea | Combater alvo marítimo | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43889) |
| pageSea | Ir a  | button | [código](../RobloxUILibrary/Standalone.client.luau#L43900) |
| pageSea | Coletar Azure Ember por contato | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43909) |
| pageSea | Coletar Dragon Bone por contato | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43910) |
| pageSea | Coletar Dragon Egg por contato | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43911) |
| pageSea | Rumo do barco | dropdown | [código](../RobloxUILibrary/Standalone.client.luau#L43913) |
| pageSea | Navegar barco sentado | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43914) |
| Visual | Sempre dia | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L43921) |
| Visual | Remover neblina | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L43928) |
| pageDojo | Ir ao Dragon Dojo | button | [código](../RobloxUILibrary/Standalone.client.luau#L43940) |
| pageDojo | Pedir missão Dojo Trainer | button | [código](../RobloxUILibrary/Standalone.client.luau#L43941) |
| pageDojo | Ver missão Dragon Hunter | button | [código](../RobloxUILibrary/Standalone.client.luau#L43942) |
| pageDojo | Craft Volcanic Magnet | button | [código](../RobloxUILibrary/Standalone.client.luau#L43943) |
| pageRace | Topo da Great Tree | button | [código](../RobloxUILibrary/Standalone.client.luau#L43946) |
| pageRace | Temple of Time | button | [código](../RobloxUILibrary/Standalone.client.luau#L43947) |
| pageRace | Alavanca | button | [código](../RobloxUILibrary/Standalone.client.luau#L43948) |
| pageRace | Ancient Clock | button | [código](../RobloxUILibrary/Standalone.client.luau#L43949) |
| pageRace | Porta da minha raça | button | [código](../RobloxUILibrary/Standalone.client.luau#L43950) |
| pageRace | Consultar progresso Ancient One | button | [código](../RobloxUILibrary/Standalone.client.luau#L43954) |
| pageRace | Comprar upgrade Ancient One | button | [código](../RobloxUILibrary/Standalone.client.luau#L43955) |
| pageRace | Olhar para a lua | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43956) |
| pageRace | Trial: combate Human/Ghoul | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43960) |
| pageRace | Trial: caminho Sky/Mink/Cyborg/Shark | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43968) |
| pageStatus | Atualizar status | button | [código](../RobloxUILibrary/Standalone.client.luau#L43997) |
| pageStatus | Atualizar status automaticamente | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L43998) |
| pagePlayer | Andar sobre a água | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L44065) |
| firstPage | Objetivo First Sea | dropdown | [código](../RobloxUILibrary/Standalone.client.luau#L44263) |
| firstPage | Auto objetivo First Sea | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L44267) |
| firstPage | Atualizar requisitos | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L44270) |
| firstPage | Ver progresso do objetivo | button | [código](../RobloxUILibrary/Standalone.client.luau#L44280) |
| Farm | Item do boss | dropdown | [código](../RobloxUILibrary/Standalone.client.luau#L44510) |
| Farm | Auto item de boss | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L44512) |
| Farm | Material da meta | dropdown | [código](../RobloxUILibrary/Standalone.client.luau#L44530) |
| Farm | Farm de material até a meta | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L44533) |
| Farm | Treinar mastery até a meta | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L44556) |
| Fruit | Fruta da loja | dropdown | [código](../RobloxUILibrary/Standalone.client.luau#L44605) |
| Fruit | Atualizar estoque de frutas | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L44607) |
| Fruit | Auto comprar fruta em estoque | toggleJob | [código](../RobloxUILibrary/Standalone.client.luau#L44608) |
| Settings | Verificar compatibilidade | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L44690) |
| Settings | Copiar diagnóstico de compatibilidade | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L44691) |
| Settings | Parar funções importadas | button | [código](../RobloxUILibrary/Standalone.client.luau#L44725) |
| Settings | Abrir janela DEBUG | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L44893) |
| Settings | Ativar DEBUG (Output) | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L44983) |
| Settings | Executar diagnóstico | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L44984) |
| Settings | KILL / Descarregar script | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L44992) |
| Home | Abrir Level Farm | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45371) |
| Home | Abrir Kaitun | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45372) |
| Home | Abrir progresso e metas | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45373) |
| Home | Verificar ambiente da sessão | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45374) |
| Home | Parar tudo nesta sessão | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45379) |
| searchPage | Abrir função encontrada | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45565) |
| searchPage | Adicionar/remover dos favoritos | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45574) |
| favoritePage | Abrir função favorita | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45582) |
| favoritePage | Executar/alternar favorito | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45583) |
| favoritePage | Remover favorito selecionado | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45589) |
| progressPage | Zerar contadores da sessão | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45603) |
| progressPage | Atualizar progresso | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45604) |
| Settings | Salvar preferências automaticamente | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L45607) |
| Settings | Salvar preferências agora | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45608) |
| Settings | Carregar preferências salvas | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45609) |
| Settings | Parar todas as automações | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45610) |
| Settings | Copiar relatório DEBUG | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45629) |
| Settings | Salvar relatório DEBUG | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45636) |
| progressPage | Mostrar estado flutuante do farm | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L45644) |
| Settings | Modo leve | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L45645) |
| progressPage | Ativar metas de sessão | addToggle | [código](../RobloxUILibrary/Standalone.client.luau#L45651) |
| Settings | Salvar perfil selecionado | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45672) |
| Settings | Carregar perfil selecionado | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45676) |
| Settings | Atualizar histórico de falhas | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45697) |
| Settings | Copiar histórico de falhas | addBtn | [código](../RobloxUILibrary/Standalone.client.luau#L45698) |

## Novos controles PC

Os controles PC são definidos em [PCSuite.luau](../RobloxUILibrary/PCSuite.luau)
e embutidos no Standalone. O módulo de descoberta de APIs e seleção de servidores
fica em [PCSupport.luau](../RobloxUILibrary/PCSupport.luau).
A API local `_G.XerecaUILib.GetFunctions()` retorna o catálogo de controles
registrados para o mar atual. `_G.XerecaUILib.PC.Report()` retorna o diagnóstico PC.
