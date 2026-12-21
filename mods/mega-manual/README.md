# Mega Manual — ZA Recomp

Mod para controlar a Mega Evolução pelo mesmo botão do jogo.

[Baixar Mega Manual 0.2.1 para Windows](https://github.com/eep0x10/zarecomp-editor/releases/download/mega-manual-v0.2.1/MegaManual-0.2.1.zip) · [Notas da versão](https://github.com/eep0x10/zarecomp-editor/releases/tag/mega-manual-v0.2.1)

Baixe e extraia o ZIP do mod. A instalação é separada do editor de saves; siga os comandos abaixo na pasta extraída. O pacote já inclui o módulo compilado.

**Versão 0.2.1.** Corrige a ativação com barra vazia. Validada no ZA Recomp 0.1.33 com Charizard e Gyarados: transformação, reversão pelo mesmo comando e duas Megas na equipe. A versão 0.2.0 também foi validada com Charizard e Feraligatr.

## Como funciona

- Sem consumo de energia por tempo ou golpes aprimorados para o treinador do jogador.
- Ao pedir a transformação de um membro normal válido, carrega a energia até o máximo antes da verificação nativa. Isso permite iniciar com a barra vazia depois de carregar o save.
- Aperte o comando Mega para transformar o Pokémon selecionado; aperte novamente para reverter esse mesmo membro.
- Mantenha vários membros da equipe em Mega e alterne entre eles. O mod não cria companheiros adicionais em campo.
- Ao reenviar um Pokémon já transformado, uma barra recriada vazia é recuperada antes de causar expiração. A barra positiva não é preenchida continuamente.
- A ativação continua usando as condições nativas de disponibilidade, compatibilidade e equipamento; a energia é fornecida pelo mod.
- As formas são alteradas pelos pedidos nativos de transformação. O mod não edita o arquivo de save nem grava formas Mega permanentes nele.

Nocaute, transições e eventos obrigatórios continuam sujeitos à lógica do jogo. Não foram validados todos os mapas, cutscenes ou partidas online. O teste real cobriu dois membros; não afirma cobertura de todas as espécies.

![Charizard Mega Y em campo, com Mega Feraligatr preservado na equipe](docs/two-megas.png)

## Compatibilidade

Testes locais: **Windows, ZA Recomp 0.1.30 e 0.1.33, Pokémon Legends Z-A 2.0.0**, BuildID `8A1C86C437394B698397A85F45CC776190DBA0F7000000000000000000000000`.

Outras versões do jogo exigem nova análise dos endereços. O instalador verifica o BuildID; o módulo também verifica instruções esperadas antes de registrar seus hooks.

## Instalar e desativar

Salve e feche o jogo. Na pasta deste pacote, execute no PowerShell:

```powershell
.\Install-MegaManual.ps1 -GameRoot 'F:\caminho\do\PORT'
```

Use a pasta que contém `lasrecomp.exe`, `larecomp.ini` e `extracted`. O instalador cria um backup da configuração e dos arquivos principais de `save/save_0`, copia `mods/MegaManual/exefs/subsdk9` e habilita o código desse mod. A tradução e as outras configurações são preservadas. Perfis de save fora de `save/save_0` precisam de backup próprio.

Para desativar, feche o jogo e execute:

```powershell
.\Install-MegaManual.ps1 -GameRoot 'F:\caminho\do\PORT' -Mode Disable
```

Isso desliga o mod na configuração; não substitui o executável, o DLL recompilado ou os saves. Reinicie o jogo após qualquer mudança.

## Controles

Use o comando nativo de Mega Evolução. No mapeamento verificado, ele é **apertar o analógico direito (R3)** e **0 do teclado numérico**. Remapeamentos do ZA Recomp continuam aplicáveis.

## Compilar

Não é necessário compilar para instalar o arquivo NSO incluído. Para reproduzir o build a partir do assembly próprio, use Python 3.10+ e o Zig que acompanha sua instalação:

```powershell
python .\build.py --zig 'F:\caminho\do\PORT\zig\zig.exe'
```

O builder usa somente a biblioteca padrão do Python e não lê arquivos do jogo. O pacote contém código próprio e nenhum executável, ROMFS, NSO original ou save do jogo.

## Referências e validação

- [ZA Recomp: implementação e suporte a mods](https://github.com/Hexveil404/PokeZ-ARecomp/tree/pokemon-za)
- [Suporte a code mods introduzido no runtime 0.1.22](https://github.com/Hexveil404/PokeZ-ARecomp/releases/tag/v0.1.22)

`Test-Installer.ps1` testa instalação, preservação de configurações, reinstalação, desativação, integridade do save sintético e rejeição de outro BuildID. Os testes de ARM64 usam helpers simulados; a aceitação em jogo é registrada separadamente em [VALIDATION.md](VALIDATION.md).

Para os testes ARM64, instale `unicorn==2.1.4` em um ambiente Python de desenvolvimento e execute:

```powershell
python .\tests\test_multi.py
python .\tests\test_context.py
python .\tests\test_recovery.py
python .\tests\test_initial_energy.py
```

São **158 casos**, incluindo carga inicial pelo comando, filtros de jogador e thread, cancelamento por membro, restauração de contexto, recuperação única da barra e rejeição das 13 instruções esperadas quando alguma diverge. Não é necessário instalar Python ou Unicorn para jogar com o mod.
