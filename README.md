# Orla para KDE Plasma 6

O Orla reúne cinco widgets para a barra e a área de trabalho do Plasma. Você escolhe quais usar e onde colocar cada um. A fonte e as cores acompanham o sistema.

## Instalação rápida

No Arch Linux ou CachyOS com KDE Plasma 6, cole esta linha no terminal para instalar ou atualizar os cinco widgets.

```sh
curl -fsSL https://raw.githubusercontent.com/kanashix/Orla/main/install.sh | bash
```

O [instalador](install.sh) baixa e compila a versão atual na sua conta. Se faltarem dependências, o Pacman pede confirmação. Execute sem `sudo`.

Encerre a sessão e entre novamente. Abra **Adicionar widgets**, procure **Orla** e arraste os widgets que quiser para a barra ou a área de trabalho.

[Baixar o código em ZIP](https://github.com/kanashix/Orla/archive/refs/heads/main.zip) · [Instalação manual](#instalação-manual) · [Compatibilidade](#compatibilidade)

## Atualização rápida

**O mesmo comando de instalação também atualiza o Orla.** Execute-o novamente no terminal, sem `sudo` e sem desinstalar a versão anterior.

```sh
curl -fsSL https://raw.githubusercontent.com/kanashix/Orla/main/install.sh | bash
```

O instalador baixa e compila a versão mais recente do projeto e preserva a posição dos widgets na barra e na área de trabalho. Quando terminar, encerre a sessão e entre novamente para carregar a nova versão.

## Desinstalação rápida

No modo de edição do Plasma, retire os widgets do Orla da barra e da área de trabalho para evitar espaços com erro. Depois, execute sem `sudo`.

```sh
curl -fsSL https://raw.githubusercontent.com/kanashix/Orla/main/uninstall.sh | bash
```

Digite `s` para confirmar ou pressione Enter para cancelar. O [desinstalador](uninstall.sh) remove os cinco pacotes de widgets, o ícone e as traduções da sua conta. Ele preserva os arquivos de configuração, as dependências e a [extensão opcional do Orca](#leitor-de-tela-orca). Encerre a sessão e entre novamente para recarregar o Plasma.

## Galeria

Clique em uma captura para ver os detalhes em tamanho original.

### Controles do desktop

Ajuste o som e o brilho de cada monitor ou alterne o modo escuro e a luz noturna.

Em **Notificações** (`Ctrl+4`), consulte os avisos do sistema e dos aplicativos, com os mais recentes no topo. A lista acompanha o histórico da sessão do Plasma e respeita os filtros do KDE. O Orla não salva uma cópia das mensagens. **Não perturbe** continua disponível acima da lista.

O ícone do Orla na barra e o sino do painel mostram a mesma contagem de avisos não lidos do Plasma. Abrir o painel geral mantém o contador. Abrir a aba **Notificações** ou o histórico do Plasma marca os avisos como lidos. Acima de 99, os ícones mostram **99+** e a dica de ferramenta informa o total.

Clique no **×** de um aviso ou pressione `Delete` com o aviso selecionado para removê-lo também do Plasma. **Limpar todas** pede confirmação e apaga apenas os avisos que estavam na lista quando você clicou. Os que chegarem durante a confirmação serão mantidos.

| Breeze Claro | Breeze Escuro |
| :---: | :---: |
| [![Painel com atalhos de rede, energia e microfone, volume e dois controles de brilho no tema claro](docs/capturas/painel-claro.png)](docs/capturas/painel-claro.png) | [![Painel com atalhos de rede, energia e microfone, volume e dois controles de brilho no tema escuro](docs/capturas/painel-escuro.png)](docs/capturas/painel-escuro.png) |

### Player

Controle a reprodução, escolha o aplicativo de mídia e acompanhe a letra sincronizada quando disponível.

Em **Apps** (`Ctrl+3`), escolha a saída abaixo do volume de cada aplicativo em reprodução. O botão destacado mostra a saída atual. A troca afeta apenas aquele fluxo de áudio e mantém a saída padrão do sistema. Se um aplicativo tiver vários fluxos, você pode direcioná-los separadamente.

O Orla guarda em `~/.config/Orla/routes.ini` a saída, o volume e o estado de mudo escolhidos em **Apps** para cada aplicativo. Ao reabrir o aplicativo ou entrar novamente no Plasma, o Player restaura esses ajustes mesmo com a aba fechada. Silenciar um aplicativo preserva seu volume e mantém o mudo geral do sistema como está. Se a saída estiver desconectada, o aplicativo usa a disponível até a escolhida voltar.

Para dar nomes locais às saídas, use a seção `[General]` de `~/.config/Orla/audio.ini`. Em cada linha, escreva o nome técnico da saída (segunda coluna de `pactl list short sinks`), um sinal de igual e o apelido. O Player lê esses nomes ao iniciar. Sem apelido, ele mostra a descrição do sistema.

Abra **Saída de áudio** (ícone de alto-falante ou `Ctrl+5`) para trocar a saída padrão do sistema. O Player usa o serviço de áudio do Plasma, compatível com PulseAudio e PipeWire via PipeWire-Pulse. Aplicativos configurados para uma saída específica podem continuar nela.

| Breeze Claro | Breeze Escuro |
| :---: | :---: |
| [![Player com capa do pinguim, faixa de demonstração no VLC e controles de reprodução no tema claro](docs/capturas/player-claro.png)](docs/capturas/player-claro.png) | [![Player com capa do pinguim, faixa de demonstração no VLC e controles de reprodução no tema escuro](docs/capturas/player-escuro.png)](docs/capturas/player-escuro.png) |

### Relógio

Use o mostrador analógico e digital ou abra as abas de alarme, cronômetro e temporizador.

| Breeze Claro | Breeze Escuro |
| :---: | :---: |
| [![Relógio com ponteiros, horário digital, data e atalhos das três ferramentas no tema claro](docs/capturas/relogio-claro.png)](docs/capturas/relogio-claro.png) | [![Relógio com ponteiros, horário digital, data e atalhos das três ferramentas no tema escuro](docs/capturas/relogio-escuro.png)](docs/capturas/relogio-escuro.png) |

### Calendário

Consulte os feriados ou passe da visão mensal para o ano inteiro. Clique no dia em destaque no cabeçalho para voltar a hoje.

| Breeze Claro | Breeze Escuro |
| :---: | :---: |
| [![Calendário mensal com o dia selecionado e o número da semana no tema claro](docs/capturas/calendario-claro.png)](docs/capturas/calendario-claro.png) | [![Calendário mensal com o dia selecionado e o número da semana no tema escuro](docs/capturas/calendario-escuro.png)](docs/capturas/calendario-escuro.png) |

### Sistema

Confira o uso de CPU, memória e disco. As outras abas mostram gráficos e processos em execução.

| Breeze Claro | Breeze Escuro |
| :---: | :---: |
| [![Monitor com uso da CPU, RAM, swap e disco, temperatura e tráfego de rede no tema claro](docs/capturas/sistema-claro.png)](docs/capturas/sistema-claro.png) | [![Monitor com uso da CPU, RAM, swap e disco, temperatura e tráfego de rede no tema escuro](docs/capturas/sistema-escuro.png)](docs/capturas/sistema-escuro.png) |

As capturas usam os componentes do Orla sobre um fundo neutro. No desktop, o desfoque depende do efeito do KWin e da transparência da barra.

## Instalação manual

No Arch Linux ou CachyOS com Plasma 6, instale as dependências de compilação e execução.

```sh
sudo pacman -S --needed base-devel cmake ninja qt6-base qt6-declarative qt6-5compat \
  kwindowsystem kcoreaddons ki18n gettext kirigami plasma-workspace plasma5support plasma-pa libksysguard \
  knotifications python python-dbus
```

Extraia o [ZIP](https://github.com/kanashix/Orla/archive/refs/heads/main.zip) e abra um terminal na pasta que contém `CMakeLists.txt`. Se preferir usar Git, execute estes comandos para obter o código e entrar na pasta do projeto.

```sh
git clone https://github.com/kanashix/Orla.git
cd Orla
```

Compile e instale na sua conta, sem `sudo`.

```sh
cmake -S . -B build -G Ninja
cmake --build build
cmake --install build --prefix "$HOME/.local"
```

Encerre a sessão e entre novamente. No modo de edição do Plasma, abra **Adicionar widgets**, pesquise **Orla** e arraste cada widget para a barra ou a área de trabalho.

O instalador copia os cinco pacotes para `~/.local/share/plasma/plasmoids` e o ícone para `~/.local/share/icons`. Para atualizar uma cópia clonada, rode `git pull --ff-only` e repita a compilação e a instalação. A atualização substitui os arquivos de mesmo nome e preserva a disposição dos widgets.

## Idioma e região

Os cinco widgets usam a lista de idiomas do Plasma. Há traduções em português, espanhol, francês e alemão. O inglês é o idioma de origem e a alternativa quando nenhum catálogo corresponde às suas preferências. As traduções ficam no computador.

Para mudar o idioma, abra **Configurações do Sistema → Região e idioma**. Depois de aplicar a mudança, encerre a sessão e entre novamente para que o Plasma recarregue os widgets. As datas, o primeiro dia da semana e os horários seguem os formatos regionais. A lista de feriados continua sendo a do Brasil.

Os catálogos em [po](po) são compilados pelo Gettext durante a construção. Instale pelo CMake para incluir as traduções em `~/.local/share/locale`.

## Compatibilidade

- **Perfil.** O painel usa o nome e a foto da conta do KDE. Se faltarem, mostra o login e a inicial. O pinguim continua identificando o Orla na barra.
- **Telas.** O painel acompanha as telas ativas. Com uma ou duas, o brilho fica ao lado do volume. Com três ou mais, abra **Brilho** ou **Monitores** para ver a lista completa.
- **Brilho.** O Orla consulta o PowerDevil. Para telas externas sem controle pelo KDE, você também pode instalar `ddcutil` e ativar DDC/CI no monitor. O controle fica indisponível se faltar acesso ao dispositivo ou se a identificação for ambígua.
- **Rede.** O nome da conexão acompanha o tipo de rede detectado pelo NetworkManager, incluindo Wi-Fi, Ethernet e rede móvel.
- **Áudio e rede.** Os controles usam PipeWire, WirePlumber e NetworkManager. Os módulos privados de volume e MPRIS podem mudar entre versões do Plasma.
- **Alarmes.** Os avisos exigem uma sessão ativa. O relógio não acorda o computador.

### Dados e privacidade

O Player lê os dados da faixa por MPRIS. Se não encontrar letras locais, pode enviar o título e o artista ao [LRCLIB](https://lrclib.net/docs) por HTTPS. O áudio fica no computador.

O monitor usa os sensores do Plasma e lê a lista de processos em `/proc`. O Plasma guarda as preferências de cada instância. O painel também usa `~/.config/Orla/widget.ini`.

### Leitor de tela Orca

A [extensão opcional](orla_percent.py) ajusta a leitura dos percentuais. A instalação padrão não a ativa. Se a sua versão do Orca aceita extensões, feche o leitor e execute na pasta do projeto.

```sh
install -Dm600 orla_percent.py "${XDG_DATA_HOME:-$HOME/.local/share}/orca/extensions/orla_percent.py"
orca --approve-extension orla_percent.py
```

Abra o Orca novamente. Para desativar a extensão, execute `orca --revoke-extension orla_percent.py` e reinicie o leitor.

## Desenvolvimento e testes

A compilação usa C++20, CMake 3.20 ou posterior, Qt 6 e KDE Frameworks 6. O conjunto foi testado no CachyOS com Plasma 6.

Após compilar, rode os comandos abaixo na raiz do projeto. O teste `board` usa a sessão do Plasma com áudio e simula mudanças no número de telas. Os testes de calendário usam Node.js.

```sh
ctest --test-dir build --output-on-failure
XDG_DATA_HOME="$PWD/build/test/share" \
  QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software /usr/lib/qt6/bin/qmltestrunner -input tests
python3 -B -m unittest discover -s tests
python3 -B -m unittest test_orla_percent
node tests/calendar.cjs
```

## Créditos

O [pinguim do painel](ICONS.md) é um desenho original inspirado no Tux. A interface tem como referência o [DarkShadowShell](https://github.com/shadowww-dev/DarkShadowShell/blob/main/assets/shots/control-center.webp), de shadowww-dev.
