<div align="center">

# Oh My Git! · Português do Brasil 🇧🇷

**Aprenda Git de forma interativa, praticando no terminal.**

[![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011-0078D4?style=flat-square)](https://ohmygit.org/)
[![Base](https://img.shields.io/badge/base-0.6.5-6a46a8?style=flat-square)](https://blinry.itch.io/oh-my-git)
[![Licença](https://img.shields.io/badge/licen%C3%A7a-Blue%20Oak%201.0.0-2b7b54?style=flat-square)](LICENSE.md)
[![PT-BR](https://img.shields.io/badge/idioma-PT--BR-009739?style=flat-square)](#o-que-foi-adaptado)

![Uma fase de Oh My Git! localizada para português](docs/imagens/fase.png)

**[Baixar adaptação](https://github.com/NicolasLacerdaF/oh-my-git-pt-br/releases/latest/download/Oh-My-Git-PT-BR-adaptacao.zip)** · **[Versões](https://github.com/NicolasLacerdaF/oh-my-git-pt-br/releases)** · **[Jogo original](https://blinry.itch.io/oh-my-git)** · **[Contribuir](CONTRIBUTING.md)**

</div>

## Sobre a iniciativa

O [Oh My Git!](https://ohmygit.org/) é um jogo educacional de código aberto criado por **bleeptrack e blinry**. Ele representa graficamente os repositórios e permite aprender na prática como commits, branches, merges, remotos e outros conceitos funcionam.

Esta é uma adaptação comunitária independente e não oficial, iniciada por Nicolas Lacerda durante sua jornada de aprendizagem em desenvolvimento Full Stack. O objetivo é tornar a experiência mais acessível para estudantes da comunidade brasileira, incentivar a prática do Git pela linha de comando e reunir melhorias que facilitem o uso do jogo no Windows.

O projeto valoriza o trabalho dos criadores originais e convida quem joga a conhecer, apoiar e contribuir também com o [repositório oficial](https://github.com/git-learning-game/oh-my-git). A adaptação foi desenvolvida com apoio de IA durante o estudo e a investigação de problemas.

## O que foi adaptado

| Recurso | Descrição |
| --- | --- |
| 🇧🇷 Localização | Menus, 44 fases disponíveis, 36 cartas, dicas, diálogos e objetivos em português brasileiro. Outras 42 definições de fases presentes no pacote também foram traduzidas. |
| 🛠️ Editor no Windows | Comunicação do editor em porta local disponível, com leitura sem bloqueio da interface e ajuste nos atalhos de edição. |
| 🖥️ Modo de exibição | Tela cheia, janela redimensionável e preferência salva entre sessões. Atalhos **F11** e **Alt + Enter**. |
| 🎓 Aprendizado | Comandos reais de Git, identificadores de branches, caminhos dos exercícios e saídas nativas do terminal preservados. |

## Como jogar no Windows

1. Baixe a versão original **0.6.5 para Windows** na [página dos autores](https://blinry.itch.io/oh-my-git) e extraia o ZIP.
2. Baixe e extraia o [ZIP da adaptação](https://github.com/NicolasLacerdaF/oh-my-git-pt-br/releases/latest/download/Oh-My-Git-PT-BR-adaptacao.zip).
3. Abra a pasta da adaptação e execute `Instalar-PT-BR.cmd`. Selecione a pasta extraída do jogo original e escolha onde criar a edição em português.
4. Na nova pasta, execute `oh-my-git-pt-BR.exe`.

O instalador local usa os arquivos executáveis e as dependências da versão original baixada pelo jogador. O pacote de tradução e os ajustes são incluídos neste repositório. Confira a [instalação manual](docs/INSTALACAO.md) caso prefira copiar os arquivos.

As duas edições compartilham o progresso em `%APPDATA%\Oh My Git`. Abra uma por vez. O terminal ainda pode mostrar mensagens do Git em inglês. Ao entrar novamente em uma fase, o jogo recria o repositório do exercício.

## Conheça a interface

| Menu principal | Seleção de fases |
| :---: | :---: |
| ![Menu com botão de janela](docs/imagens/menu.png) | ![Capítulos em português](docs/imagens/fases.png) |

Use F11 para alternar a exibição a qualquer momento. No terminal, pratique os comandos indicados nas cartas e nos enunciados.

## Validação

Na versão de referência Windows 0.6.5, a localização foi testada em um perfil isolado com carregamento das 44 fases disponíveis. Os 41 desafios com objetivos foram concluídos por comandos em testes automatizados, e os três cenários de modo livre foram abertos. Os controles de tela passaram por testes de alternância, redimensionamento, restauração e preservação do estado de uma fase.

A correção do editor foi motivada por congelamentos de cerca de 15 segundos observados quando outro processo tentava acessar a porta usada pelo jogo. A porta foi isolada e a interface deixou de aguardar indefinidamente a leitura de dados. O Godot 3.2.3 continua sujeito a limitações da versão original, incluindo pequenas pausas durante comandos e avisos de liberação de recursos no encerramento.

## Contribua

Sugestões de tradução, relatos de bugs, melhorias de acessibilidade e documentos de aprendizagem são bem-vindos. Abra uma [issue](https://github.com/NicolasLacerdaF/oh-my-git-pt-br/issues) ou envie um pull request. Veja o [guia de contribuição](CONTRIBUTING.md) e o [guia técnico](docs/CONSTRUCAO.md) para reproduzir o pacote.

## Créditos e licença

- **Jogo original e arte** — bleeptrack e blinry
- **Trilha sonora original** — winniehell
- **Adaptação comunitária PT-BR** — Nicolas Lacerda, com apoio de IA
- **Projeto original** — [git-learning-game/oh-my-git](https://github.com/git-learning-game/oh-my-git)

O pacote de recursos modificado se baseia no projeto licenciado sob a [Blue Oak Model License 1.0.0](https://blueoakcouncil.org/license/1.0.0). Veja [LICENSE.md](LICENSE.md) e os créditos de terceiros no projeto original. Os componentes da distribuição original continuam sujeitos às respectivas licenças.

Este repositório tem finalidade educacional e comunitária.
