# XERECA HUB — base 2.0.0

Evolução do hub existente de Blox Fruits. Preserva a Library WindUI integrada,
o botão flutuante, os controles, Level Farm, Kaitun e os perfis locais existentes.
O Tracker e o SK Rejoin são projetos separados e não são alterados aqui.

## Carregar

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/danielsolzapo-dev/roblox-scripts/main/main.lua"))()
```

O `main.lua` aponta para um commit específico do Standalone, e informa erros de
download, compilação e inicialização. A cada publicação, o mantenedor atualiza
esse commit depois de validar o arquivo. O hub exige um ambiente cliente que
ofereça as APIs usadas; não é um LocalScript portátil para Roblox Studio.

## O que mudou

- Central da sessão em Home: conta, mar, nível observado, fase do farm/movimento,
  tarefas em execução e quantidade de tarefas com falhas registradas.
- Atalhos para Farm, Kaitun e Progresso, diagnóstico local e Parar tudo.
- Histórico por tarefa: ciclos, erros consecutivos/totais e motivo da parada.
- Falhas repetidas aguardam antes de tentar novamente: pelo menos 1 s e 2 s;
  a terceira falha consecutiva encerra a tarefa e libera seus recursos.
- Resultados antigos não alteram a execução iniciada depois de uma parada.
- Atualização da central por diferença, a cada 1 s (4 s no Modo leve), suspensa
  quando a janela está oculta.

Nada inicia automaticamente ao abrir o hub ou carregar preferências. O formato
`XerecaHub_<UserId>.preferences.v1.json` e os identificadores dos controles
existentes foram preservados. Não há nova dependência HTTP no módulo de saúde.

## Uso e diagnóstico

1. Entre no jogo e carregue o hub.
2. Confira a Central da sessão em Home e use Verificar ambiente da sessão.
3. Ajuste arma, movimento e opções na aba Farm. Ative Level Farm pelo controle
   original, ou configure a fila na aba Kaitun.
4. Use Parar para interromper as automações. Settings permite descarregar o hub.
5. Se algo falhar, copie o relatório DEBUG em Settings. Tarefas são ciclos locais;
   uma tarefa executada não comprova dano, item recebido ou quest concluída.

A tecla configurada atualmente é **Ctrl esquerdo**; o botão flutuante permanece.

## Desenvolvimento e testes

Com o CLI oficial do Luau e `luau-compile` disponíveis:

```bash
python3 tests/run_hub.py /caminho/luau /caminho/luau-compile
```

O runner compila o Standalone inteiro em `-O0` e `-O1`, verifica a sincronização
dos módulos embutidos e testa política/ciclo de vida Kaitun, saúde das tarefas,
o runner real com agendamento simulado e a central com widgets simulados.

Edite `JobHealth.luau` e execute `python3 scripts/sync_job_health.py` para embutir.
O módulo Kaitun continua usando `python3 scripts/sync_kaitun.py`.

Esses testes **não executam o cliente Roblox**, bibliotecas de terceiros ou
scripts pesquisados. Interface renderizada, respawn real, contratos remotos,
coordenadas, movimentação, combate e recompensas exigem validação no jogo.
Não há afirmação de compatibilidade garantida com a versão atual do Blox Fruits.

Consulte [a análise das referências](docs/REFERENCIAS.md) e o [CHANGELOG](CHANGELOG.md).
