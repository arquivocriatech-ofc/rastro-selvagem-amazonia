# Como contribuir

Emanuel Leonardo Vale Silva mantém o projeto principal. Você pode propor mudanças na programação, na arte, no áudio, na documentação ou na acessibilidade.

## Encontrou um problema?

Abra uma issue com a versão do jogo, o sistema operacional, os passos para reproduzir o problema e o resultado esperado. Para problemas gráficos, inclua a placa de vídeo, a resolução e o modo de qualidade. Remova nomes de usuário, caminhos pessoais e outros dados privados das capturas e dos logs.

## Enviar uma melhoria

1. Faça um fork e crie uma branch para uma mudança específica.
2. Importe `Jogo/project.godot` na Godot 4.5.1 Standard. Abra a cena com F5 e teste a mudança.
3. Preserve os créditos e os [termos do projeto](LICENSE). Para novos recursos de terceiros, registre o autor, a origem, as alterações e a licença em [CREDITOS.md](CREDITOS.md) ou [CREDITOS-DE-AUDIO.md](CREDITOS-DE-AUDIO.md).
4. Envie um pull request para `main`. Descreva a alteração e os testes. Se houver mudança visual, mostre capturas de antes e depois.

## Verificação local

Num terminal na raiz do repositório, use os comandos abaixo se a Godot estiver no PATH. Para o teste gráfico, use um computador com suporte ao renderizador Forward+.

```sh
godot --headless --path Jogo --import
godot --path Jogo --audio-driver Dummy --quit-after 560 -- teste
```

O teste usa um arquivo separado, `ensaio.cfg`, e gera capturas na raiz com o sufixo `-02.png`. Confira se aparecem `ÁUDIO OK` e `TESTES OK` sem erros. Inclua capturas atualizadas no commit somente quando quiser atualizar a galeria. O teste automatizado não substitui uma sessão com o som ligado.

## Organização

| Arquivo | Responsabilidade |
| --- | --- |
| `Jogo/jogo.gd` | Controles, comportamento dos animais, progresso e testes |
| `Jogo/vale.gd` | Construção do ambiente e iluminação |
| `Jogo/modelos.gd` | Modelos procedurais |
| `Jogo/registro.gd` | Registro de impactos e órgãos simulados |
| `Jogo/hud.gd` | Interface, mochila, loja e coleta |
| `Jogo/sons.gd` | Sons ambientes e efeitos |

Evite incluir caches, executáveis, dados de jogador ou credenciais. O mantenedor analisa as contribuições antes de integrá-las ao projeto principal.
