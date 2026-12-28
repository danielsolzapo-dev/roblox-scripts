# SK Hub | Testes

Esta branch contém a base de teste v1.0.127. A distribuição oficial fica em outro repositório.

Edite os arquivos das pastas. Main.lua indica a ordem de inclusão e inicializa a interface. O build substitui cada diretiva de inclusão pelo conteúdo correspondente e minifica o resultado em Loader.lua. O cliente baixa apenas esse arquivo. Não edite o Loader diretamente.

Os arquivos são partes de um mesmo programa Luau e compartilham variáveis locais. Alguns blocos começam em um arquivo e terminam em outro. Execute o programa montado. Para acrescentar um arquivo, inclua a diretiva correspondente no Main antes do primeiro uso.

| Área | Onde trabalhar |
|---|---|
| Posição, altura, chão e paredes | Movement/Position.lua |
| Deslocamento e atualização por quadro | Movement/Tween.lua e Movement/Hover.lua |
| Agrupamento e limite de NPCs | Farm/BringMob.lua e Farm/BringControls.lua |
| Combate, dano e seleção de alvo | Farm/FastAttack.lua, Farm/Damage.lua e Farm/AutoFarmLevel.lua |
| Painel da sessão | UI/Dashboard.lua |
| Missões por mar | Quests/Sea1.lua, Sea2.lua e Sea3.lua |
| Diagnóstico | Utils/Debug.lua e Utils/Logger.lua |

## Validação local

Com Node.js e Luau no PATH, execute na raiz da branch.

    node build.cjs
    node Tests/run.cjs
    luau test.luau
    luau-compile --null Loader.lua

Os testes simulam painel, movimento, recuo, paredes, água, formação e seleção de golpes. A validação no jogo continua necessária.
