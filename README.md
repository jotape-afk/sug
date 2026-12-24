# SUG (so us guri)

Sistema próprio baseado no [Bazzite](https://bazzite.gg) (Fedora atômico + KDE Plasma), com jeito de Windows, leve, pronto pra jogos e com um botão pra reiniciar no Windows quando precisar.

O visual segue o protótipo do SUG: barra flutuante embaixo, cores que mudam com o wallpaper, mosaico com prioridade, widgets na área de trabalho e o símbolo do poste no terminal.

## Como funciona

O GitHub monta o sistema sozinho. Toda vez que algo muda neste repositório, e também uma vez por dia, o GitHub Actions:

1. pega a versão mais nova do Bazzite (sistema, drivers, Steam, Proton);
2. aplica o que é do SUG (`system_files/` e `build_files/build.sh`);
3. publica a imagem em `ghcr.io/jotape-afk/sug`.

O PC com o SUG baixa as atualizações sozinho, em segundo plano, e aplica na próxima vez que ligar. Se uma atualização der problema, `sug voltar` (ou o menu de boot) volta pra versão anterior.

## Interface própria (0.5)

A partir da 0.5 o SUG tem uma **sessão própria**, chamada **SUG**, na tela de login. Nela, a barra, o menu iniciar, o carrossel de wallpapers, as trocas animadas, os widgets e as notificações são desenhados do zero (com o [Quickshell](https://quickshell.org)), copiando o protótipo. As janelas continuam com o KWin, do KDE.

- Pra usar: na tela de login, escolha **SUG** no seletor de sessão (canto de baixo) e entre.
- A sessão **Plasma** continua lá, sem mudança, como reserva.
- Se a interface do SUG travar várias vezes seguidas, a do KDE sobe sozinha no lugar. `sug interface` reinicia a do SUG.
- Os arquivos da interface ficam em `/usr/share/sug/shell`. Pra mexer, copie a pasta pra `~/.config/sug/shell`.

## Novidades da 0.15

- Pastas abrem no explorador do SUG e fotos no visualizador do SUG também quando o KDE tinha outro padrão salvo (ajustado uma vez na sua conta; depois vale o que você escolher).

## Novidades da 0.14

- **Corrigido: a tela de bloqueio do SUG não aceitava a senha** (Enter e a setinha não faziam nada). Agora ela funciona do mesmo jeito que a do KDE: a verificação começa quando a tela acorda e a senha vai direto no Enter.
- `sug bloqueio kde` volta pra tela de bloqueio do KDE (vale na próxima vez que entrar); `sug bloqueio sug` desfaz.
- Se um dia a tela travar: Ctrl+Alt+F3, entre com seu usuário e rode `loginctl unlock-sessions`; depois Ctrl+Alt+F2 (ou F1) volta pra sessão.

## Novidades da 0.13

- **Arquivos** (explorador do SUG): voltar/avançar/subir, caminho clicável, pesquisa, barra de ações (nova pasta, recortar, copiar, colar, renomear, excluir, classificar), favoritos, discos e lixeira na lateral, ícones ou detalhes e painel de prévia. Vira o padrão pra abrir pastas.
- **Imagens** (visualizador do SUG): a foto grande, setas pra passar as da mesma pasta, zoom na roda do mouse e "Usar como wallpaper". Vira o padrão pra abrir fotos.
- **Gerenciador de tarefas do SUG** (Ctrl+Shift+Esc ou clique nos medidores da barra): gráficos de processador, placa de vídeo e memória e a lista dos seus programas com "Finalizar tarefa".
- **Terminal** no estilo do protótipo: o Konsole ganha o perfil "SUG" (vidro na cor do painel, cor do tema, fonte M PLUS 1 Code).
- **Ícones da área de trabalho arrastáveis**: mude de lugar; solte numa pasta pra mover, na Lixeira pra apagar. Ctrl+C/X/V também.
- **Widget de nota** (Ajustes > Aparência > Widgets).
- **Barra em ilhas** (Ajustes > Barra > Formato).
- **Sons da interface**: menu, painéis, notificações e lixeira, no estilo suave ou Anos 2000. Liga/desliga em Ajustes > Aparência.

## Novidades da 0.12

- **Alt+Tab do SUG**: a tela escurece um pouco e as janelas aparecem em grade, com ícone, nome e miniatura de verdade. A escolhida fica com a borda na cor do tema; passar o mouse mostra o botão de fechar. Setas também andam.
- **Layouts de janela (tipo Windows 11)**: arraste uma janela pro topo da tela e aparece a barra com os 6 layouts do protótipo; solte numa parte e a janela encaixa. **Meta+Z** mostra os layouts perto da janela atual.
- Depois de encaixar, as outras partes perguntam **"O que vai aqui?"** com as janelas abertas.
- Com o mosaico ligado (Meta+T), os layouts ficam desligados, igual no protótipo.

## Novidades da 0.11

- **Ícones na área de trabalho**, iguais aos do protótipo: "Este computador", "Lixeira" e o que estiver na sua pasta Área de Trabalho. Pastas e arquivos mudam de cor junto com o tema, e as fotos aparecem em miniatura.
- **Quadrado de seleção** na cor do tema (arraste no vazio). Clique seleciona, Ctrl soma, Shift pega o intervalo, duplo clique abre.
- Teclado: Enter abre, F2 renomeia, Del manda pra lixeira, Ctrl+A seleciona tudo, setas andam.
- Botão direito no vazio: Nova pasta e Novo texto. Num ícone: Abrir, Renomear, Mover pra lixeira, Esvaziar lixeira e "Usar como wallpaper" nas fotos.

## Novidades da 0.10

- **Tela de bloqueio do SUG**: wallpaper desfocado, relógio grande, data e senha no estilo do protótipo. Se der qualquer erro, o KDE mostra a tela de bloqueio dele (ninguém fica trancado pra fora). Teste sem bloquear: `/usr/libexec/kscreenlocker_greet --testing --shell org.sug.lockscreen`
- **Tela de login do SUG** (tema pronto em `/usr/share/sddm/themes/sug`): só vale se a imagem usar o SDDM. O Bazzite atual usa o Plasma Login Manager, que não aceita temas, então por enquanto o login continua o do KDE.
- **Boas-vindas** no primeiro uso (estilo, wallpaper e ícones). Dá pra ver de novo em Ajustes > Sobre.
- **Proteção de tela**: wallpaper andando devagar com o relógio. Tempo em Ajustes > Aparência.
- **Mais suave**: os apps da barra deslizam ao reordenar e ao abrir/fechar, os widgets não piscam mais ao arrastar, e os painéis entram e saem com animação.

## Novidades da 0.6

- **Janelas de vidro**: borda de janela própria (barra de título de vidro com desfoque de verdade, botões do protótipo), que muda de cor junto com o wallpaper.
- **Programas do KDE com vidro** (Dolphin, Configurações, Konsole...) pelo tema Kvantum "SUG". Dá pra desligar em Ajustes > Aparência.
- **Estilos** Vidro, Anos 2000 e Sólido, tema claro/escuro, cor de destaque, opacidade, desfoque, cantos e velocidade das animações.
- **Pacotes de ícones** do protótipo (Vidro, Plano, Contorno, Anos 2000, Cor do tema) e ícones seus.
- **App Ajustes do SUG** (Win+I), com as abas do protótipo: Wallpaper, Aparência, Ícones, Janelas, Barra, SUG e Sobre.
- Fonte do protótipo (M PLUS 1) em todo o sistema.

## O que já vem nesta versão

| Parte | Como funciona |
|---|---|
| Jogos | Steam, Proton e Lutris do Bazzite, prontos |
| Drivers | Os da placa AMD já vêm no sistema e atualizam junto |
| Atualizações | Automáticas, com volta pra versão anterior (`sug voltar`) |
| Visual | Tema SUG escuro, cor de destaque tirada do wallpaper, 14 wallpapers, barra flutuante embaixo, tela de boot com o símbolo |
| Barra (0.4) | Igual à do protótipo: CPU/GPU/RAM na esquerda; menu, apps, wallpapers e mosaico no meio; botão "Windows", bandeja e relógio na direita |
| Menu iniciar (0.4) | Menu próprio do SUG: busca de apps, ajustes e arquivos, grade de apps, recentes e rodapé com Ajustes, Windows, Bloquear e Energia. Abre na tecla Windows |
| Wallpapers (0.4) | **Meta+W** abre o carrossel; Enter ou clique aplica com a troca em círculo saindo do cartão. **Meta+Shift+W** passa pro próximo. Roda do mouse no botão da barra também troca. "Adicionar foto" põe suas fotos no carrossel. Animação: `sug transicao circulo/onda/deslizar/esmaecer/aleatoria` |
| Widgets (0.4) | Relógio grande, música (com barras) e Uso do PC, no estilo do protótipo |
| Mosaico com prioridade | **Meta+T** liga e desliga. Principal fica com o espaço grande; médio e apoio vão pra coluna do canto. Arraste uma janela em cima de outra pra trocar. **Meta+Shift+Cima/Baixo** muda a prioridade da janela atual. Jogos ficam fora |
| Botão do Windows | Na barra, no menu e em `sug windows`. Confirma, reinicia direto no Windows e, ao reiniciar por lá, volta pro SUG |
| Gerenciador de tarefas | **Ctrl+Shift+Esc**. Processos, memória, processador e placa de vídeo (Mission Center, instalado no primeiro boot com internet) |
| Terminal | Mostra o poste e o resumo do sistema. Seu próprio logo: `sug logo` |
| Sons | Temas "SUG" (suave) e "SUG Anos 2000" (Configurações do sistema > Sons) |
| Comando `sug` | `sug ajuda` lista tudo em português |

O próprio KDE já faz várias coisas do protótipo:

- **Alt+Tab** com miniaturas
- prévia das janelas ao passar o mouse na barra
- histórico da área de transferência (**Meta+V**)
- captura de tela (**Meta+Shift+S**)
- notificações com "Não perturbe"
- abas e painel de informações no Dolphin (**F11**)
- cor de pasta (botão direito > Cor da pasta)
- favoritos na lateral

## Ainda só no protótipo (próximas versões)

- vidro nas janelas, o estilo Anos 2000 completo e os 5 estilos de ícones
- WinBoat (programas do Windows em janela, sem reiniciar)
- aviso de "esse jogo só roda no Windows" e modo jogo

## Como testar

O jeito mais simples é instalar o **Bazzite oficial** e trocar pra imagem do SUG:

1. Baixe a ISO do Bazzite em [bazzite.gg](https://bazzite.gg). Escolha **Desktop**, placa **AMD** e área de trabalho **KDE Plasma**.
2. Instale numa máquina virtual ou num pendrive/SSD externo (veja abaixo).
3. Depois de instalado, abra o terminal e rode:
   ```bash
   sudo bootc switch ghcr.io/jotape-afk/sug:latest
   ```
4. Reinicie. Na volta, abra o terminal e rode `sug visual`. Isso aplica a barra, as cores e os widgets no seu usuário. Depois saia e entre de novo na sessão.

Daí em diante, ele já se atualiza sozinho pela imagem do SUG.

### Máquina virtual (o jeito mais seguro)

1. Instale o VirtualBox no Windows.
2. Crie uma máquina com **EFI ligado** (Sistema > Habilitar EFI), 8 GB de RAM, 4 núcleos e um disco de 64 GB.
3. Coloque a ISO do Bazzite no leitor de CD virtual e instale.

Na máquina virtual dá pra ver o visual e o uso no dia a dia. Jogos e placa de vídeo só funcionam de verdade no PC.

### Pendrive ou SSD externo (pra testar no seu hardware)

A ISO é um **instalador**, não um sistema "ao vivo". O jeito de rodar do pendrive é **instalar** nele, como se fosse um disco:

1. Grave a ISO num pendrive com o Fedora Media Writer ou o Rufus (esse é o pendrive **instalador**).
2. Ligue um **segundo** pendrive de 64 GB ou mais, USB 3, ou melhor ainda um SSD externo (esse vai ser o **destino**).
3. Ligue o PC pelo instalador (menu de boot da placa-mãe, normalmente F8, F11 ou F12).
4. No instalador, escolha **só** o pendrive ou SSD de destino. Confira o tamanho pra não apagar o M.2, o SATA ou o HD.
5. Depois siga os passos 3 e 4 lá de cima (`bootc switch` e `sug visual`).

Num pendrive comum fica lento. Num SSD externo fica bem perto do normal.

### ISO própria do SUG

O workflow "Build disk images" ainda não funciona com base no Bazzite, porque o gerador de instaladores do Fedora não reconhece o Bazzite. Por enquanto, use o caminho acima.

## Instalação no PC (plano)

| Disco | Uso |
|---|---|
| M.2 1 TB | SUG e a maioria dos jogos |
| SATA 240 GB | Windows (oficial, limpo), programas específicos e F1 25 |
| HD 1 TB | Arquivos, acessado pelos dois sistemas |

Antes de instalar, faça isto no Windows:

- desligue a **Inicialização Rápida** e a **Hibernação**, porque elas deixam o disco travado pro Linux;
- se usar BitLocker, desligue também.

Instale o Windows com só o SATA conectado, e depois o SUG no M.2.

Pros jogos com anti-cheat que funcionam no Linux (Easy Anti-Cheat v2), deixe o **Secure Boot ligado** e rode `sug anticheat` pra conferir.

## Se o download da imagem pedir login

Na primeira vez, o GitHub pode criar o pacote da imagem como privado. Pra liberar: GitHub > seu perfil > Packages > `sug` > Package settings > Change visibility > Public.

## Assinatura da imagem (opcional)

O build funciona sem assinatura. Pra assinar, gere as chaves com o `cosign` e salve a privada como segredo `SIGNING_SECRET` no repositório. Os passos estão no [modelo oficial do Universal Blue](https://github.com/ublue-os/image-template). **Nunca** coloque o `cosign.key` no repositório.

## Estrutura

```
Containerfile                 base do Bazzite + build do SUG
build_files/build.sh          pacotes e configurações padrão
system_files/                 tudo que vai pro sistema
  usr/share/plasma/look-and-feel/org.sug.desktop   tema, barra, widgets e tela de boot
  usr/share/kwin/scripts/sug-mosaico               mosaico com prioridade
  usr/share/color-schemes/SUG.colors               cores
  usr/share/wallpapers/SUG-*                       wallpapers
  usr/share/sounds/sug, sug-2000                   sons
  usr/bin/sug, sug-windows, sug-fetch              comandos
disk_config/iso.toml          instalador (ISO)
.github/workflows/            build da imagem e da ISO
```

Créditos dos wallpapers: `system_files/usr/share/sug/CREDITOS-WALLPAPERS.md`.
