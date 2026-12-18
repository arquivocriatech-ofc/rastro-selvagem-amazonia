# Rastro Selvagem — Amazônia

**Projeto original de Emanuel Leonardo Vale Silva**, criador e desenvolvedor principal.

Simulador de caça em primeira pessoa ambientado no Vale do Rio Verde, uma região fictícia do Pará inspirada na Amazônia brasileira. O jogo começa num acampamento à beira do rio. Na mata, os animais reagem ao movimento e ao barulho dos passos. A escolha das botas e da roupa muda a distância em que o jogador é percebido.

**[Baixar o jogo para Windows 64 bits · v0.3.0](https://github.com/arquivocriatech-ofc/rastro-selvagem-amazonia/releases/download/v0.1.0-beta/Rastro-Selvagem-Amazonia-v0.3.0-Windows-x64.zip)** · [Notas da versão](https://github.com/arquivocriatech-ofc/rastro-selvagem-amazonia/releases/tag/v0.1.0-beta)

![Acampamento Central na versão 0.3](acampamento-03.png)

**Versão 0.3 em teste · Protótipo jogável individual · Godot 4.5.1 · Português do Brasil**

[Controles](LEIA-ME.md) · [Como contribuir](CONTRIBUTING.md) · [Créditos](CREDITOS.md) · [Histórico](CHANGELOG.md)

## Como jogar

1. [Baixe **Rastro-Selvagem-Amazonia-v0.3.0-Windows-x64.zip**](https://github.com/arquivocriatech-ofc/rastro-selvagem-amazonia/releases/download/v0.1.0-beta/Rastro-Selvagem-Amazonia-v0.3.0-Windows-x64.zip). Na página da versão, ele fica em **Assets**. Os arquivos **Source code** são para desenvolvimento.
2. Clique com o botão direito no ZIP, escolha **Extrair Tudo…** e abra a pasta extraída.
3. Dê dois cliques em **RastroSelvagem.exe**. Mantenha **RastroSelvagem.pck** ao lado dele. O jogo já inclui a Godot.

Use **WASD** e o mouse para se mover e olhar. **Esc** abre o tablet, **M** mostra o mapa e **Tab** abre a mochila. Pressione **F6** para reduzir a qualidade gráfica se estiver lento. [Ver todos os controles](LEIA-ME.md).

Esta é uma versão de testes para Windows x64, com renderização Forward+ e placa de vídeo compatível com Vulkan. O executável ainda não tem assinatura digital.

## Como abrir o projeto na Godot

1. Baixe o [código da versão em desenvolvimento](https://github.com/arquivocriatech-ofc/rastro-selvagem-amazonia/archive/refs/heads/main.zip) e extraia o ZIP, ou clone este repositório com Git.
2. Abra a [Godot 4.5.1 Standard](https://godotengine.org/download/archive/4.5.1-stable/), importe `Jogo/project.godot` e aguarde a primeira importação dos modelos.
3. Pressione **F5**. Use **F1** para abrir o tablet ou **F6** para alternar a qualidade gráfica.

O projeto foi testado no Windows com o renderizador Forward+. Os modelos, as texturas e os sons já estão no repositório. Para usar `Jogar.cmd` no Windows, extraia os dois executáveis da Godot 4.5.1 Standard para `Ferramentas\Godot\`. O iniciador também reconhece o comando `godot` no PATH.

## Um passeio pela versão 0.3

| Margem do Rio Verde | Mochila e equipamento |
| --- | --- |
| ![Píer, canoas e vegetação](rio-03.png) | ![Mochila com arma e munição](mochila-03.png) |
| **Registro da coleta** | **Trajetória simulada** |
| ![Detalhes da capivara e ponto de entrada](coleta-03.png) | ![Visualização dos volumes internos](trajetoria-03.png) |

- **Exploração** — caminhe, corra, agache, pule com **Espaço** e atravesse o rio a nado. A água reflete as árvores e o ambiente inclui gravações de campo.
- **Mapa** — pressione **M** para ver sua posição e marcar um destino. Visite os acampamentos para revelar regiões e liberar a viagem rápida.
- **Equipamento** — use a luneta do rifle Cabocla .22, recarregue e visite a loja para comprar botas e camuflagem.
- **Coleta** — examine o animal com **E**, gire com **A/D** e veja os órgãos simulados com **X**. Confirme com **E** para receber dinheiro e experiência.
- **Mochila** — pressione **Tab** para consultar equipamento, saldo e munição. **H** abre o histórico de coletas.

## Estado do projeto

A área de testes tem sete acampamentos, capivaras, veados e jacarés. O rifle é a única arma disponível. Acertos não vitais podem iniciar uma fuga com rastros de sangue. A anatomia é uma simulação simplificada. Os dois novos modelos são aproximações visuais das espécies locais. O indicador de vento ainda é ilustrativo. As canoas fazem parte do cenário. As imagens acima são capturas do protótipo. A pasta [Conceitos](Conceitos/) reúne estudos visuais para as próximas etapas.

As próximas prioridades são melhorar a vegetação e as animações, ampliar o mapa, diversificar a fauna e o arsenal e desenvolver o modo cooperativo. A branch `main` acompanha o desenvolvimento. As versões estáveis serão identificadas separadamente quando estiverem prontas.

## Participe

Sugestões, correções, arte e melhorias de desempenho são bem-vindas. Abra uma [issue](https://github.com/arquivocriatech-ofc/rastro-selvagem-amazonia/issues) ou envie um pull request a partir de um fork. Confira o [guia de contribuição](CONTRIBUTING.md).

**Ao compartilhar uma versão derivada, dê crédito a Emanuel Leonardo Vale Silva e inclua o [link do projeto original](https://github.com/arquivocriatech-ofc/rastro-selvagem-amazonia).** Consulte os [termos de colaboração](LICENSE) e as [licenças de terceiros](CREDITOS.md).
