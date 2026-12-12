# dotfiles

Setup do Linux Mint 22 (Cinnamon, X11): seletor de wallpaper com cores automáticas,
widgets do Conky, tela de bloqueio, clipboard e atalhos.

## Instalar

Num Linux Mint novo, dois passos:

```bash
git clone https://github.com/gabrielnunes96/dotfiles.git /dados/repos/dotfiles
```

```bash
cd /dados/repos/dotfiles && ./setup.sh
```

O `setup.sh` abre uma lista para marcar o que instalar: os programas que os dotfiles
usam (Conky, Cava, CopyQ, Plank, tema Orchis, fonte, rclone…), jogos (Steam, GameMode,
MangoHud, lsfg-vk, Heroic, LACT…), apps (Chrome, VS Code, Discord, Spotify…),
ferramentas de desenvolvimento (Docker, .NET, gh) e os ajustes do sistema que pedem
sudo (tela de login, teclado internacional). O que já está instalado aparece como
"instalado" e vem desmarcado. No fim, ele pergunta se roda o `install.sh`.
`./setup.sh --dry-run` mostra o que seria feito sem instalar nada.

Para só aplicar as configurações:

```bash
./install.sh
```

O `install.sh`:

1. Cria links simbólicos de tudo em `home/` para a sua home. Se já existir um arquivo diferente no lugar, ele vira `*.bak`.
2. Roda `cinnamon.sh`, que aplica os atalhos, o tamanho dos ícones da bandeja, a tela de bloqueio, as atualizações automáticas e os favoritos do Nemo.
3. Gera os arquivos que dependem de cor a partir do wallpaper atual.

Pode rodar de novo quantas vezes quiser.

Ficam de fora: login nas contas (rclone, Steam, Discord), o `atalhos-canhoto.sh`
e as escolhas da janela de áudio.

## O que tem aqui

| Arquivo | O que faz |
|---|---|
| `.local/share/wallpicker/picker.py` | Seletor de wallpaper em arco (**Super+Q**) |
| `.local/share/wallpicker/wallcolor.py` | Extrai a cor do wallpaper e aplica no sistema |
| `.config/wallcolor/templates/` | Modelos que recebem a cor de destaque (veja abaixo) |
| `.local/bin/wallrotate` | Troca o wallpaper sozinho: `wallrotate on 15m`, `off`, `now` |
| `.local/bin/plank-restart` | Reinicia as duas docks (**Super+Z**) quando o Plank vai para o canto |
| `.local/bin/dns` | Troca rápida de DNS: `dns ls`, `dns use google`, `dns bench` |
| `.local/bin/som` | Som sumiu: `som` devolve a mesa SC3 (perfil Pro Audio) e move os apps para ela; `som caixas`, `som status`, `som navegador` |
| `.config/conky/start.sh` | Inicia os relógios e o now playing nos dois monitores |
| `.config/conky/cava-bars.sh` + `.config/cava/conky` | Visualizador de áudio do now playing |
| `.config/fastfetch/logo.txt` | Logo do fastfetch |
| `.config/autostart/` | CopyQ e widgets do Conky no login |

### Cores automáticas

Estes arquivos são **gerados** a partir de `.config/wallcolor/templates/` toda vez que o
wallpaper muda, por isso não ficam no repositório:

- `~/.config/starship.toml`
- `~/.config/fastfetch/config.jsonc`
- `~/.config/conky/{clock-2k,clock-fhd,nowplaying,nowplaying-fhd}.conf`
- formato da data da tela de bloqueio (gsettings)

**Para mudar algo neles, edite o modelo**, não o arquivo gerado. Os marcadores são
`{{accent}}`, `{{accent_dark}}` (hex sem `#`) e `{{accent_rgb}}`, `{{accent_dark_rgb}}`
(`r;g;b`). Para aplicar sem trocar o wallpaper:

```bash
wallcolor caminho/da/imagem.jpg
```

O seletor lê imagens de `~/Pictures/Wallpapers` e `~/Pictures/4KWALL`.

### Jogos

Opção de inicialização na Steam:

| Opção | O que faz |
| --- | --- |
| `jogo %command%` | GameMode + MangoHud, sem geração de quadros |
| `jogo fg %command%` | o mesmo + geração de quadros 2x (lsfg-vk) |
| `jogo fg3 %command%` / `jogo fg4 %command%` | geração 3x / 4x |

O MangoHud (Shift esquerdo + F2 mostra/esconde) entra depois da geração de quadros,
então o FPS mostrado inclui os quadros gerados. Os perfis `fg2`, `fg3` e `fg4` ficam em
`~/.config/lsfg-vk/conf.toml`. A geração precisa do Lossless Scaling instalado pela
Steam (forçando o Proton nas propriedades dele) e do pacote `lsfg-vk`.

### Dispositivos de áudio

`audio-devices` (também no menu, como "Dispositivos de áudio") abre uma janela para
renomear cada placa de som, desativá-la ou deixá-la só como saída ou só como
entrada (um microfone com saída de fone deixa de aparecer entre as saídas). Ao
aplicar, grava regras do WirePlumber em `~/.config/wireplumber/main.lua.d/51-audio-devices.lua`
e reinicia o WirePlumber. As escolhas ficam em `~/.config/audio-devices/devices.json`.

### Máquina virtual Windows (programas de periféricos)

Para programas que só existem no Windows (mouse X6, teclado K86, mesa de som). A
configuração fica gravada no próprio aparelho, então a VM só é ligada para
configurar e depois desligada. Roda como o usuário (`qemu:///session`), sem root.

```bash
winvm criar ~/Downloads/Win11.iso   # cria a VM e abre o instalador
winvm                               # liga e abre a janela
winvm mouse                         # passa o mouse para o Windows (ou: teclado, mesa)
winvm script                        # serve windows/limpar-windows.ps1 para a VM
winvm ps 'Get-Service spice*'       # roda PowerShell no Windows e mostra a saída
winvm desligar
```

Só um aparelho vai para o Windows por vez; ele volta para o Linux ao clicar em
"Devolver agora", depois de 10 minutos ou quando a VM desliga. Disco em
`/dados/vms`. `winvm script` deixa um arquivo da pasta `windows/` disponível
para a VM por 15 minutos (em 10.0.2.2, que só a VM enxerga) e mostra a linha para
rodar no PowerShell como administrador; o `limpar-windows.ps1` tira os apps
pré-instalados, anúncios, Copilot, widgets e telemetria. `winvm ps` roda um
comando no Windows pelo guest agent do QEMU (como SYSTEM, sem abrir nada na VM);
precisa do `virtio-win-guest-tools.exe` instalado no Windows, que também traz o
agente do SPICE (copiar e colar entre Linux e VM). Se o pacote antigo
"SPICE Guest Tools" também estiver instalado, desative o serviço `vdservice` dele:
os dois agentes se derrubam e o copiar e colar para de funcionar. Precisa da opção "Máquina virtual Windows" e da regra de periféricos
do `setup.sh`.

### Volume do microfone travado

Apps de voz (Discord, navegadores, ToFalany e outros com WebRTC) baixam o volume do
microfone sozinhos. `~/.config/pipewire/pipewire-pulse.conf.d/90-lock-mic-volume.conf`
faz o PipeWire recusar mudanças de volume de entrada vindas desses apps; o applet de
som, as configurações e o `pactl` continuam mudando normalmente.

### Mesa de som FIFINE SC3

A SC3 informa uma faixa de dB errada no volume de reprodução, e nos perfis
analógico e digital o PipeWire zera o volume da placa: o fone na mesa fica mudo.
`~/.config/wireplumber/main.lua.d/52-fifine-sc3-volume.lua` deixa a mesa só no perfil
Pro Audio (volume da placa no máximo, volume do sistema por software) e mapeia os
canais como estéreo, senão os navegadores não acham o microfone. Ela usa um conjunto
de perfis vazio, `~/.config/alsa-card-profile/mixer/profile-sets/fifine-sc3-pro-only.conf`,
para que o ícone de som não tenha como trocar a mesa para outro perfil. Se o som
sumir mesmo assim, `som` põe tudo de volta.

## Pré-requisitos (manual, precisa de sudo)

```bash
sudo apt install conky-all playerctl cava copyq fastfetch
```

```bash
curl -sS https://starship.rs/install.sh | sh
```

Tema Orchis em todas as cores (o tema do sistema troca de cor junto com o wallpaper):

```bash
git clone --depth 1 https://github.com/vinceliuice/Orchis-theme.git /tmp/orchis && /tmp/orchis/install.sh -t all -c dark -s compact
```

Fonte: JetBrainsMono Nerd Font em `~/.local/share/fonts`.

No `~/.bashrc`, no final:

```bash
fastfetch
eval "$(starship init bash)"
```

### Tela de login

`./login-screen.sh` (uma vez, pede a senha) deixa a tela de login com o mesmo
fundo, tema, ícones, cursor e fonte do desktop. Ele torna `/usr/share/backgrounds/login`
seu, e daí em diante o `wallcolor` atualiza o fundo e a cor do login a cada troca
de wallpaper, sem sudo. Original em `/etc/lightdm/slick-greeter.conf.orig`.

## Ajustes únicos desta máquina

- **Atalhos para uma mão (canhoto):** `bash /dados/scrips-utilitarios/atalhos-canhoto.sh` — Sticky Keys, Super+A/D/W/S, Super+1..4. Os atalhos deste repositório ficam todos do lado esquerdo e não sobrescrevem esses.

Ficam fora do script porque mexem no sistema ou dependem do hardware:

- **Nome da GPU:** `sudo update-pciids`. Mesmo assim, o fastfetch mostra o nome fixo "AMD Radeon RX 9060 XT" pelo modelo.
- **Rótulos dos discos:** `sudo e2label /dev/sda1 Dados` e `sudo e2label /dev/nvme0n1p2 Sistema`
- **Heroic (Flatpak) enxergar o `/dados`:** `flatpak override --user --filesystem=/dados com.heroicgameslauncher.hgl`
- **Teclado US Internacional também no login:** `sudo sed -i 's/^XKBVARIANT=""/XKBVARIANT="intl"/' /etc/default/keyboard`
- **Periféricos pelo navegador (WebHID):** `system/udev/70-perifericos-webhid.rules` libera o teclado Attack Shark K86 e o receptor do mouse X6 para o usuário logado, para os configuradores web (ex.: qmk.top) conseguirem conectar. Também está no menu do `setup.sh`.
- **Atualização automática do APT:** `./setup-auto-update.sh` (uma vez, pede a senha; também está no menu do `setup.sh`). Todo dia, ao meio-dia ou 15 min depois de ligar, tira um snapshot do Timeshift e instala só os pacotes seguros. Só o que pode deixar o PC sem ligar ou sem vídeo fica retido (kernel e firmware, boot, driver de vídeo e Xorg); pacotes travados com `apt-mark hold` são ignorados: a lista vai para `/var/lib/auto-update/pending` e o `auto-update-notify` avisa a cada login até você instalar pelo Update Manager. Desliga a automação do próprio Update Manager. Log: `journalctl -t auto-update`.
