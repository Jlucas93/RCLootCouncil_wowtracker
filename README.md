# RCLootCouncil - WowTracker

Módulo do [RCLootCouncil](https://www.curseforge.com/wow/addons/rclootcouncil) que mostra, na janela de votação, se o
item que dropou é o **BiS** de cada candidato, a partir do BiS que o Core cadastra no WowTracker.

| Coluna "BiS" | Significado                                            |
| ------------ | ------------------------------------------------------ |
| **BiS**      | o item é o BiS do candidato e ele ainda não tem         |
| **Já tem**   | é o BiS e ele já marcou como obtido                     |
| **—**        | não é BiS dele, ou não há BiS cadastrado para ele       |

## Como usar

1. Instale este addon junto com o RCLootCouncil (só quem vê a janela de votação precisa).
2. No site, aba **BiS da Raid**, clique em **Código do addon** e em **Copiar código** (raid leader ou admin).
3. No jogo, digite `/wt import`, cole o código e clique em **Aceitar**.

**Sem copiar código:** no app WoWTracker para Windows (raid leader ou admin), ligue "Atualizar o BiS do addon sozinho"
em Configurações do app. O app grava o BiS na pasta `RCLootCouncil_WowTracker_Data` e o jogo o lê ao entrar ou no
`/reload`. Na primeira vez, se o WoW estiver aberto, feche e abra o jogo.

O jogo não acessa a internet nem relê arquivos sozinho: mudou o BiS no site, é preciso `/reload` (com o app) ou importar
um código novo. Vale sempre o BiS gerado mais recentemente. Passados 7 dias, o cabeçalho vira "BiS (velho)".

Comandos: `/wt import`, `/wt status`, `/wt clear`.

## Licença

MIT.
