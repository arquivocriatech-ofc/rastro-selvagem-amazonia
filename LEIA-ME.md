# Rastro Selvagem — Amazônia

## Versão 0.2 para Windows

Se você baixou o projeto do GitHub, siga as [instruções de instalação](README.md#como-jogar). Com a Godot 4.5.1 disponível, abra **Jogar.cmd** com dois cliques. O primeiro carregamento pode demorar enquanto a Godot importa os recursos.

### Primeira saída

Siga pela margem depois da loja, devagar. Procure as capivaras perto da água. Agache para reduzir a chance de ser visto. Depois de um acerto, chegue perto e pressione E para examinar. A ou D giram o animal e X alterna a anatomia simulada. E confirma a coleta, Esc volta sem receber. Cada registro rende 100 XP e um valor em reais que varia conforme o peso. O primeiro acerto derruba o animal. A anatomia usa seis volumes virtuais e um segmento de trajetória fixo. Os dados servem à mecânica fictícia do jogo. Volte à loja para repor munição e investir em vestuário. As botas reduzem a distância em que a capivara ouve os passos e a jaqueta reduz a distância de detecção visual.

| Controle | Ação |
|---|---|
| W A S D e mouse | Caminhar e olhar |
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
| M | Consultar a imagem de referência do mapa |
| F11 | Alternar tela cheia |
| Esc ou F1 | Pausar e ver controles |
| Home ou Q durante a pausa | Voltar ao acampamento ou fechar o jogo |

A natação começa automaticamente em águas profundas. Saia da água pela margem. As canoas ainda são decorativas. A posição inicial e a fauna são restauradas a cada sessão. O histórico a partir da versão 0.2, o modo gráfico, o saldo, a experiência, a munição e as roupas são salvos em user://vale.cfg na pasta de dados da Godot. O mapa e o vento são ilustrativos. O protótipo é individual, com limites de exploração provisórios.

### Projeto

Abra Jogo/project.godot na Godot 4.5.1. A cena é construída em tempo de execução. Os arquivos vale.gd, jogo.gd, hud.gd e sons.gd controlam o cenário, a simulação, a interface e o áudio. A modelagem está em modelos.gd e o cálculo dos impactos em registro.gd. Para repetir os testes a partir da pasta raiz em PowerShell, use `& .\Ferramentas\Godot\Godot_v4.5.1-stable_win64_console.exe --path .\Jogo --audio-driver Dummy --quit-after 450 -- teste`. O teste usa ensaio.cfg e gera as capturas com o sufixo -02.png na pasta raiz.

### Créditos

Projeto original e desenvolvimento principal de **Emanuel Leonardo Vale Silva**. [Equipe e recursos visuais](CREDITOS.md).

[Gravações de campo, passos e licenças de áudio](CREDITOS-DE-AUDIO.md)

[Godot Engine](https://godotengine.org/license/) sob licença MIT. [Avisos de terceiros da engine](https://github.com/godotengine/godot/blob/4.5.1-stable/COPYRIGHT.txt).

Modelos e materiais [Poly Haven](https://polyhaven.com/license) sob CC0. Os identificadores estão em Jogo/arte. Cada recurso pode ser localizado em https://polyhaven.com/a/ seguido do nome da subpasta. Ferramentas/recursos.ps1 contém o processo de obtenção e validação. A imagem do mapa é a referência aprovada do projeto.
