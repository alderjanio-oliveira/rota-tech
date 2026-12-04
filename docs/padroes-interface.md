# Padrões de interface do RotaTec

## Identidade e componentes

A marca usa um R desenhado como uma rota, com origem e destino. O azul profundo organiza a interface e o ciano identifica a marca. Fontes vetoriais e variações PNG ficam em `assets/branding/`; a fonte do ícone está em `assets/icon/icon.png`.

`AppTheme` define Material 3, tipografia, inputs, botões, cards, diálogos e folhas inferiores para os dois temas. Use `AppSpacing` para espaçamento e `AppGeometry` para dimensões de componentes. Textos usam `Theme.of(context).textTheme`; cores de texto e superfície vêm de `colorScheme`.

Componentes compartilhados:

- `TextInputField`: campo simples com estilos do tema.
- `PrimaryButton`: ação principal com carregamento e bloqueio de toque duplicado.
- `StatusChip` e `DeviceStatus`: estados acessíveis com cor, ícone e rótulo.
- `AppStateView`: estados de vazio, erro e recuperação.
- `GenericModalMolecule`: decisão curta com ações explícitas.
- `ReminderFormSheet`: formulário de meta, com validação antes de fechar e descarte dos controllers.
- `BrandMark`: assinatura visual com asset escolhido pelo tema.

Preferências → Componentes visuais abre o catálogo em builds de desenvolvimento. O acesso não aparece em produção.

## Cores e estados

| Tom | Tema claro | Tema escuro | Significado |
| --- | --- | --- | --- |
| Sucesso | `#126B3D` | `#7DE2A8` | Comunicação ativa, condição saudável, sucesso confirmado |
| Atenção | `#875700` | `#FFD178` | Degradação, comando pendente, meta atingida |
| Crítico | `#BA3442` | `#FFA7AF` | Offline informado pelo servidor, alimentação removida, falha |
| Informação | `#006A80` | `#86D8F1` | Contexto, seleção e estado de bloqueio reportado |
| Neutro | `#526175` | `#B8C6D6` | Desconhecido ou inativo esperado |

Os fundos e bordas dos chips derivam desses tons. A suíte verifica contraste de pelo menos 4,5:1 entre texto e fundo composto sobre a superfície do tema. A seleção de um marcador usa contorno próprio, preservando a cor de comunicação.

Conexão, movimento, ignição, alimentação, GPS e bloqueio são eixos independentes. Ignição ligada não implica movimento; parada não é falha; ausência de atributo não significa falso. Dados sem timestamp ou antigos precisam permanecer identificáveis. GPS válido refere-se à última posição recebida, cuja data aparece no resumo.

A conectividade do rastreador vem do estado informado pelo servidor. Perder o websocket do app exibe aviso de conexão e mantém os últimos estados recebidos, sem pintar toda a frota como offline. A interface não cria um limite próprio de GPS antigo nem diagnostica hibernação sem evidência.

## Comandos

HTTP 200 ou 202 significa envio aceito, não bloqueio físico confirmado. Mesmo sem estado de bloqueio conhecido, lista e mapa permitem escolher explicitamente Bloquear veículo ou Desbloquear veículo. O comando permanece pendente até telemetria com timestamp do equipamento posterior à solicitação e valor correspondente. Durante a pendência, novos pedidos para o mesmo veículo são bloqueados. Após 60 segundos sem confirmação, o estado passa a não confirmado. Não há retentativa automática. `CommandConfig` concentra essa janela.

Telemetria anterior à última amostra conhecida é ignorada. Confirmar o bloqueio não altera ignição ou movimento por inferência. SMS abre o aplicativo de mensagens após uma decisão explícita e não confirma execução pelo rastreador.

## Organização dos fluxos

- Início: busca e lista/mapa; toque no veículo abre seus detalhes diretamente.
- Veículo: resumo e destinos separados para quilometragem, metas e comandos SMS; comandos de configuração são administrativos.
- Quilometragem: filtro de período e PDF contextual, habilitado com dados disponíveis.
- Metas: configuração em formulário curto e histórico de metas concluídas.
- Cliente: resumo, veículos vinculados, edição em tela própria e busca de veículo em seletor.
- Cobrança: campos financeiros e editor separado da mensagem de apresentação.
- Notificações: histórico separado das preferências e confirmação antes de limpar.

Os widgets grandes de veículo e cliente foram divididos em bibliotecas com arquivos `part` por responsabilidade; o mapa possui componentes de apresentação próprios. Cada mapa montado possui seu controller, evitando que um filtro de cliente altere o mapa da frota por trás.

## Idiomas

Edite os três arquivos `lib/core/i18n/arb/app_{pt,en,es}.arb` e execute:

```sh
.fvm/flutter_sdk/bin/flutter gen-l10n
```

Use getters e métodos tipados de `AppCopy.current`. Mensagens com valores variáveis usam parâmetros; contagens usam plural ICU. `AppCopy.date`, `dateTime`, `number` e `money` seguem o idioma selecionado. A moeda permanece BRL; trocar idioma não converte cobranças.

Português brasileiro é o fallback; inglês americano e espanhol europeu são os outros alvos. A preferência permite acompanhar o sistema e é restaurada na abertura. Tarefas de segundo plano carregam a preferência antes de compor novas notificações. Notificações já entregues pelo sistema operacional conservam o idioma do momento do envio; o histórico do app localiza eventos conhecidos a partir dos dados estruturados.

Nomes de veículos/clientes, endereços, conteúdo de comandos e mensagens personalizadas pelo operador são dados e permanecem intactos. Templates padrão de cobrança são localizados; o texto original persistido permite reconhecer instalações antigas sem alterar chaves de armazenamento.

## Regenerar a marca

```sh
python3 tool/generate_brand_assets.py
.fvm/flutter_sdk/bin/dart run flutter_launcher_icons
```

O script requer Pillow. As fontes DejaVu usadas nos relatórios e nas assinaturas estão incluídas com sua licença em `assets/branding/FONT-LICENSE.txt`. O PDF usa fontes locais e paginação para relatórios extensos.

### Formatação das mensagens ao cliente

Os templates de cobrança e contrato usam parágrafos curtos, saudação cordial e emojis discretos, seguindo o estilo anterior. Datas e o valor a pagar aparecem entre asteriscos simples para negrito no WhatsApp. Em cobranças vencidas, o destaque é o valor atualizado; o valor base e a taxa diária permanecem identificados separadamente. O padrão é equivalente nos três idiomas e preserva as mensagens personalizadas pelo operador.

## Recuperação de conexão e carregamento

O websocket pertence à sessão, e cada consumidor remove somente sua própria assinatura. São usados ping/pong, reconexão agendada e nova leitura de posições após a recuperação. Mensagens inválidas e falhas de um consumidor não interrompem o fluxo dos demais.

Atualizações preservam dados existentes e apresentam aviso contextual em falhas transitórias. Endereços são carregados separadamente; falhar ao resolver uma rua não representa falha do rastreamento. Recarregar não apaga trilhas nem redefine a câmera. Um gesto de zoom interrompe o acompanhamento automático até o usuário ativá-lo novamente.

Comandos pontuais enviam `deviceId`, `type`, `textChannel` e `attributes` diretamente a `/commands/send`, sem criar um template salvo. O app respeita as restrições do servidor e informa respostas de sessão, permissão e conflito. Não há reenvio automático de comandos.
