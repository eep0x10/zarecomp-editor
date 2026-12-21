# Validação — Mega Manual

## Regressão de ativação — 21/12/2026

O runtime instalado foi atualizado para 0.1.33. O módulo 0.2.0 manteve seu hash e foi carregado corretamente: sete hooks e sete trampolins, com inicialização concluída. A falha de carregamento por atualização foi descartada no boot observado.

Reprodução: Charizard normal com Mega Stone equipada, membro 1 em campo e energia 0. O comando chegou ao wrapper e a consulta nativa retornou razão 4, recusando a transformação. O 0.2.0 congelava o consumo, mas exigia carga inicial nativa; os testes antigos haviam preparado essa carga apenas na RAM.

O 0.2.1 adiciona carga inicial pelo comando do jogador, antes da consulta nativa, somente para membro normal válido e valores finitos com máximo positivo. As condições nativas de equipamento, disponibilidade e compatibilidade continuam aplicáveis.

NSO 0.2.1 SHA-256: `4d4de6f83ab859ebdf5efd3ffe217d50851c21fafc61d6617f278ccf05b0199b`.

Passaram 158 casos ARM64 com helpers simulados: os 126 anteriores e 32 novos para carga inicial (zero, carga parcial/cheia, valores não finitos, máximo inválido, seleção inválida, NPC e encaminhamento à elegibilidade original).

Em cópia isolada do save atual, com o runtime 0.1.33: Charizard com energia 0 transformou normalmente, a razão nativa passou de 4 para 0 e a barra chegou a 100/100 sem edição manual de memória. O mesmo botão reverteu o Charizard e permitiu transformar novamente. Sete hooks e sete trampolins foram registrados.

Gyarados transformou enquanto Charizard permaneceu Mega na equipe; os dois ícones foram conferidos no menu. A barra permaneceu 100/100 durante o teste, além da duração nativa de 50 segundos. O save pessoal conservou o hash anterior ao diagnóstico; os testes de transformação usaram somente a cópia isolada. Os remapeamentos temporários de teclado da sessão de diagnóstico pessoal foram restaurados antes da instalação.

## Histórico — 0.2.0

Artefato NSO SHA-256: `937a9c384193dffc4a01bd719d3bbcfa02c1dd5ed21811783de423b7fa3968c5`.

Ambiente: ZA Recomp 0.1.30 no Windows, jogo 2.0.0, BuildID `8A1C86C437394B69`. O módulo registrou **7 hooks e 7 trampolins**, sem alteração do DLL original do jogo.

## Executado em jogo

Os testes usaram uma cópia isolada do save. Para repetir a ativação rapidamente, a primeira carga de energia foi preparada apenas na RAM dessa cópia; isso não foi incluído como preenchimento automático inicial no mod.

| Caso | Resultado observado |
|---|---|
| Ativar Charizard Mega Y pelo comando nativo | Passou |
| Enviar Feraligatr conservando Charizard Mega na equipe | Passou |
| Ativar Mega Feraligatr enquanto Charizard permanece Mega | Passou |
| Reverter somente Feraligatr pelo mesmo comando | Passou; Charizard permaneceu Mega |
| Mega Evoluir Feraligatr novamente | Passou |
| Trocar de volta e reenviar Charizard | Passou; retornou em Mega Y |
| Reverter somente Charizard | Passou; Feraligatr permaneceu Mega |
| Mega Evoluir Charizard novamente | Passou |
| Simular barra recriada em zero durante a Mega | Recuperou 100/100, contador de recuperação aumentou uma vez e a forma Mega permaneceu |
| Consumo por tempo | Barra permaneceu 100/100; duração nativa configurada em 50 segundos |

O save original, seu backup, o DLL original e seu identificador conservaram os hashes anteriores à instalação. O instalador fez backup antes de mudar a configuração.

## Testes automatizados

- 94 casos de wrappers ARM64: membro selecionado, cancelamento A/B, filtros de jogador e callsite, encaminhamento das outras chamadas e rejeição individual de 13 preimages em duas bases de módulo.
- 14 casos de contexto e thread: escopo durante a consulta nativa, restauração após retorno, chamadas aninhadas e preservação de contexto em outra thread.
- 18 casos de recuperação: zero, valor positivo, máximo inválido, NaN, NPCs e chamadas diferentes. O mock de SetGauge modifica a barra e comprova que ticks posteriores não repetem a recuperação.
- Instalação, reinstalação e desativação em fixture; preservação de listas vazias e da configuração seguinte; save sintético intacto; rejeição de outro BuildID.

Os helpers nativos são simulados nesses testes ARM64. Eles verificam controle de fluxo e interface; os testes reais acima verificam a integração com o recompilador e a engine.

## Limites

Não houve teste online, cobertura de todas as espécies, todos os mapas ou todos os eventos de história. A lógica nativa de nocaute e de reversões obrigatórias não foi removida. Outros mods de código que alterem as mesmas funções podem conflitar; as preimages impedem a instalação dos hooks quando as instruções esperadas divergem.
