# Orla para KDE Plasma 6

Cinco widgets para a barra ou a área de trabalho do Linux. Cada um pode ser adicionado separadamente. Eles usam a fonte e as cores do KDE, com transparência e desfoque quando o efeito está ativo no KWin.

| Widget | Funções |
| --- | --- |
| Controles do desktop | Áudio, microfone, monitores, rede, tema e energia |
| Player | Reprodução via MPRIS, capa e letras sincronizadas |
| Relógio | Hora, alarmes, cronômetro e temporizador |
| Calendário | Navegação por mês e ano |
| Sistema | Sensores de hardware e gerenciamento de processos |

## Instalação no Arch Linux e CachyOS

Em uma sessão do Plasma 6, instale as dependências que faltarem. A compilação usa C++20, CMake 3.20 ou posterior, Qt 6 e KDE Frameworks 6.

```sh
sudo pacman -S --needed base-devel cmake ninja qt6-base qt6-declarative qt6-5compat kwindowsystem kirigami plasma-workspace plasma5support plasma-pa libksysguard knotifications python python-dbus
```

Extraia o ZIP ou clone o repositório e abra o terminal na pasta que contém `CMakeLists.txt`. Execute como usuário comum.

```sh
cmake -S . -B build -G Ninja
cmake --build build
cmake --install build --prefix "$HOME/.local"
```

Isso instala os cinco pacotes em `~/.local/share/plasma/plasmoids` e o ícone do painel em `~/.local/share/icons`. Se já houver uma versão local, os arquivos de mesmo nome serão atualizados. Encerre a sessão e entre novamente. No modo de edição do Plasma, abra **Adicionar widgets**, pesquise **Orla** e arraste os widgets desejados para a barra. A instalação preserva a organização da barra.

## Compatibilidade e dados

- O painel usa PowerDevil, NetworkManager, PipeWire e WirePlumber para os controles correspondentes. O brilho está configurado para um Odyssey G5 e um HKM MCR-VLK24BL01 em DP-2 com DDC/CI e `ddcutil`. O segundo monitor é identificado em tempo de execução. Outros modelos podem exigir ajustes em `Controls.h` e `Board.qml`.
- O Player lê metadados do reprodutor via MPRIS. Na falta de letras locais, pode enviar título e artista ao [LRCLIB](https://lrclib.net/docs) por HTTPS. O áudio fica no computador.
- Sistema usa os sensores do Plasma e lê processos em `/proc`. Alarmes exigem uma sessão ativa e não acordam a máquina. O Plasma guarda as preferências por instância e o painel usa também `~/.config/Orla/widget.ini`.
- A extensão opcional `orla_percent.py` ajusta a leitura de percentuais pelo Orca. A instalação padrão deixa a extensão desativada. Para usá-la, com o Orca encerrado, execute `install -Dm600 orla_percent.py "${XDG_DATA_HOME:-$HOME/.local/share}/orca/extensions/orla_percent.py"` e depois `orca --approve-extension orla_percent.py` em uma versão compatível.

## Verificação

Após compilar, rode os comandos abaixo na raiz do projeto. O teste `board` exige uma sessão com áudio e ambos os monitores configurados. Os testes de calendário usam Node.js.

```sh
ctest --test-dir build --output-on-failure
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software /usr/lib/qt6/bin/qmltestrunner -input tests
python3 -B -m unittest discover -s tests
python3 -B -m unittest test_orla_percent
node tests/calendar.cjs
```

O conjunto foi verificado em CachyOS com Plasma 6. A aparência do desfoque depende do compositor. Os módulos privados de volume e MPRIS podem mudar entre versões do Plasma.

O [ícone do painel](ICONS.md) foi inspirado no Tux. Referência visual dos widgets [DarkShadowShell](https://github.com/shadowww-dev/DarkShadowShell/blob/main/assets/shots/control-center.webp), de shadowww-dev.
