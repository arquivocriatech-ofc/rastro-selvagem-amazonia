# Rastro Selvagem — Amazônia

## Versão 0.3 em teste para Windows

[Baixe o ZIP para Windows x64](https://github.com/arquivocriatech-ofc/rastro-selvagem-amazonia/releases/download/v0.3.0/Rastro-Selvagem-Amazonia-v0.3.0-Windows-x64.zip), escolha **Extrair Tudo…** e abra **RastroSelvagem.exe** com dois cliques. Mantenha **RastroSelvagem.pck** na mesma pasta. A primeira abertura pode demorar um pouco.

Para trabalhar no código-fonte, consulte as [instruções de desenvolvimento](README.md#como-abrir-o-projeto-na-godot). O arquivo **Jogar.cmd** é exclusivo da pasta do projeto.

### Primeira saída

Siga pela margem depois da loja, devagar. Procure as capivaras perto da água. Agache para reduzir a chance de ser visto. Depois de um acerto, chegue perto e pressione E para examinar. A ou D giram o animal e X alterna a anatomia simulada. E confirma a coleta, Esc volta sem receber. Cada registro rende 100 XP e um valor em reais que varia conforme o peso. Um acerto vital ou um segundo impacto derruba o animal. Nos outros casos, siga as marcas de sangue até o animal parar. A idade dos rastros aparece de perto. Você pode desativar a ajuda em Ajustes. Os seis volumes usados para simular órgãos variam por espécie. Os dados servem à mecânica fictícia do jogo. Volte à loja para repor munição e investir em vestuário. As botas reduzem a distância em que os animais terrestres ouvem os passos e a jaqueta reduz a distância de detecção visual.

| Controle | Ação |
|---|---|
| W A S D e mouse | Caminhar e olhar |
| Espaço | Saltar em terra, com fôlego disponível |
| Shift ou Ctrl segurado | Correr ou agachar |
| Botão direito segurado | Usar a luneta |
| Botão esquerdo e R | Disparar e recarregar |
| E | Examinar animal, confirmar coleta ou abrir a loja próxima |
| Tab | Abrir ou fechar a mochila |
| 1 e R na mochila | Guardar ou equipar o rifle e completar o carregador |
| 2 ou 3 na mochila | Alternar botas ou jaqueta adquiridas |
| H na mochila | Abrir histórico das coletas. Use as setas para navegar e H para retornar |
| A, D e X no histórico | Girar e alternar a visualização interna |
| F6 | Alternar entre qualidade alta e leve |
| 1, 2, 3 na loja | Repor munição, comprar ou alternar botas e jaqueta |
| M | Abrir o mapa, marcar um ponto e viajar para acampamentos descobertos |
| F11 | Alternar tela cheia |
| Esc ou F1 | Abrir ou guardar o tablet de campo |
| Home ou Q durante a pausa | Voltar ao acampamento ou fechar o jogo |

### Exploração

O triângulo amarelo no mapa indica sua posição e orientação. Clique para marcar um destino, arraste para mover, use a roda para ampliar e o botão direito para remover a marcação. Selecione um acampamento e use o botão amarelo para marcar uma tenda desconhecida ou viajar para uma já visitada.

O Acampamento Central começa liberado. Explorar revela trechos do terreno. Chegue a até quatro metros da tenda para revelar 100% da região e liberar a viagem rápida. Há seis tendas para descobrir. A área de testes mede 104 × 134 m. O jacaré-açu pode reagir a uma aproximação muito curta na água.

A natação começa automaticamente em águas profundas. Saia da água pela margem. As canoas ainda são decorativas. A posição inicial e a fauna são restauradas a cada sessão. O histórico a partir da versão 0.2, o modo gráfico, o saldo, a experiência, a munição e as roupas são salvos em user://vale.cfg na pasta de dados da Godot. O jogo salva também as regiões exploradas e os acampamentos. O indicador de vento é ilustrativo. O protótipo é individual, com limites de exploração provisórios.

### Projeto

Abra Jogo/project.godot na Godot 4.5.1. A cena é construída em tempo de execução. Os arquivos vale.gd, jogo.gd, hud.gd e sons.gd controlam o cenário, a simulação, a interface e o áudio. O tablet é desenhado em tablet.gd e o mapa é gerado em atlas.gd. O comportamento dos animais e os vestígios ficam em fauna.gd. A modelagem está em modelos.gd e o cálculo dos impactos em registro.gd. Para repetir os testes a partir da pasta raiz em PowerShell, use `& .\Ferramentas\Godot\Godot_v4.5.1-stable_win64_console.exe --path .\Jogo --audio-driver Dummy --quit-after 900 -- teste`. O teste usa ensaio.cfg e gera as capturas com o sufixo -03.png na pasta raiz.

### Créditos

Projeto original e desenvolvimento principal de **Emanuel Leonardo Vale Silva**. [Equipe e recursos visuais](CREDITOS.md).

[Gravações de campo, passos e licenças de áudio](CREDITOS-DE-AUDIO.md)

[Godot Engine](https://godotengine.org/license/) sob licença MIT. [Avisos de terceiros da engine](https://github.com/godotengine/godot/blob/4.5.1-stable/COPYRIGHT.txt).

Modelos e materiais [Poly Haven](https://polyhaven.com/license) sob CC0. Os identificadores estão em Jogo/arte. Cada recurso pode ser localizado em https://polyhaven.com/a/ seguido do nome da subpasta. Ferramentas/recursos.ps1 contém o processo de obtenção e validação. O mapa jogável usa o relevo da cena.
