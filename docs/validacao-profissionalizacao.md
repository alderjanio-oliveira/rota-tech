# Validação da profissionalização

Execução inicial em 13/11/2026; última validação em 18/11/2026, com Flutter 3.35.5 conforme `.fvmrc`.

## Resultado

| Verificação | Resultado |
| --- | --- |
| Análise inicial | 65 ocorrências no código anterior |
| Análise estática final | Sem ocorrências |
| Testes automatizados | 47 testes aprovados |
| Recursos localizados | 381 mensagens por idioma, com paridade de chaves e parâmetros |
| Android | APK de desenvolvimento compilado |
| Revisão visual | Login em três idiomas, início e detalhes do veículo com dados fictícios |
| Relatórios PDF | 150 registros em cada idioma; 6 páginas por relatório, usando fontes locais |
| Contraste dos chips | Pelo menos 4,5:1 nos temas claro e escuro |
| Integridade do patch | `git diff --check` sem ocorrências |

## Cobertura automatizada

- Português, inglês e espanhol com os mesmos recursos e parâmetros tipados.
- Preferência de idioma/aparência restaurada, opção sistema e fallback de idiomas não suportados.
- Plurais, datas, números e moeda BRL.
- Templates padrão traduzidos e texto personalizado preservado.
- Relatórios longos paginados, com cabeçalho e datas localizados.
- Telemetria ausente como desconhecida; ignição, movimento e comunicação independentes.
- Aceitação HTTP sem alteração otimista do bloqueio físico.
- Telemetria antiga ou sem data sem confirmar comandos; confirmação exige amostra nova e correspondente.
- Comandos duplicados suprimidos durante a pendência; resposta tardia sem reabrir comando expirado.
- Atualizações antigas sem sobrescrever a amostra mais recente, inclusive no carregamento inicial.
- Respostas anteriores ao logout sem repopular a frota da próxima sessão.
- Login e preferências nos três idiomas, temas claro/escuro, telas de 320 e 1080 pixels e texto em 200%.
- Resumo do mapa com texto em 200% e veículo offline com última ignição ligada.
- Busca vazia, falha e estado do dispositivo na frota, sem criar o mapa antecipadamente.
- Separação de resumo/metas/quilometragem/comandos, visibilidade administrativa e validação de meta sem fechar o formulário.
- Seletor de veículo em cliente com tela compacta, texto ampliado e teclado aberto.

## Artefatos locais

- APK: `build/app/outputs/flutter-apk/app-debug.apk`.
- Capturas: `build/review/login-pt.png`, `login-en.png`, `login-es.png`, `fleet-pt.png` e `vehicle-pt.png`.
- PDFs demonstrativos: `build/review/mileage-report-pt.pdf`, `mileage-report-en.pdf` e `mileage-report-es.pdf`.
- Identidade vetorial/PNG: `assets/branding/`.
- Ícones gerados para Android, iOS, macOS, web e Windows a partir da mesma marca.

Os arquivos de `build/` são regeneráveis e não fazem parte das fontes versionadas. As capturas representam renderização de widgets com fixtures; não são capturas de uma sessão autenticada no servidor.

## Comandos reproduzíveis

```sh
.fvm/flutter_sdk/bin/flutter pub get
.fvm/flutter_sdk/bin/flutter gen-l10n
.fvm/flutter_sdk/bin/flutter analyze
.fvm/flutter_sdk/bin/flutter test
.fvm/flutter_sdk/bin/flutter build apk --debug
```

Para regenerar as capturas e PDFs demonstrativos:

```sh
.fvm/flutter_sdk/bin/flutter test --dart-define=CAPTURE_PREVIEWS=true
```

## Aceite no ambiente integrado

A implementação e as verificações locais estão concluídas. A homologação operacional requer uma sessão de teste no servidor e um rastreador: posição/estado em tempo real, reconexão, comando sem resposta, confirmação física, permissões por perfil, SMS, cobrança e notificações com o app em segundo plano.

O app utiliza o estado de comunicação do servidor e os atributos/tempos das posições padrão do Traccar. Não calcula um diagnóstico de hibernação nem substitui os limites de incidentes definidos no backend. A janela local de confirmação de comando serve apenas para representar pendência.

A fluidez foi melhorada pela criação tardia do mapa, isolamento de controllers por mapa, redução de trabalho de interface e abertura do websocket antes da resolução de endereços. Medições de FPS, consumo e latência em uma frota real dependem de execução em dispositivo com telemetria representativa.

A compilação iOS requer macOS/Xcode e não foi realizada neste ambiente Linux. O APK gerado é de desenvolvimento; publicação e assinatura de produção seguem fora desta entrega.

## Correção do carregamento de clientes

A consulta de vínculos usava `GET /permissions` sem os parâmetros de proprietário e propriedade exigidos pelo backend. A tela também compartilhava o estado de erro/carregamento entre clientes e vínculos, ocultando clientes já recebidos quando essa consulta falhava.

A consulta agora usa `/devices?userId=...&excludeAttributes=true`, com concorrência limitada. A lista de clientes é exibida antes do carregamento dos vínculos. Uma falha secundária apresenta aviso e opção de tentar novamente, sem remover clientes. Contagens indisponíveis não são mostradas como zero e o envio de cobrança fica desabilitado até a contagem estar disponível. Retentativas substituem os vínculos sem duplicação, incluindo dispositivos ausentes do cache da frota.

Quatro testes de regressão verificam carregamento independente, falha da consulta de clientes, vínculos sem duplicação e a consulta filtrada de dispositivos. Suíte completa: 47 testes aprovados; análise estática sem ocorrências; APK de desenvolvimento recompilado.

### Conferência da instalação Android

O dispositivo conectado ainda tinha uma instalação das 18:03, anterior ao APK corrigido das 18:17 de 13/11/2026 (America/Manaus). O APK atualizado foi instalado com substituição e preservação dos dados. A conferência de abertura repetida da tela, usando o controller real com respostas controladas, passou em três ciclos. A suíte passou com 25 testes; análise estática sem ocorrências. O carregamento com a sessão real no dispositivo ainda depende de conferência ao reabrir o RotaTec.

### Consulta de dispositivos por usuário: diagnóstico e compatibilidade

Administradores consultam os vínculos em lote por `/permissions?userId=0&deviceId=0` e os dispositivos por `/devices?all=true&excludeAttributes=true`, conforme o contrato de `PermissionsResource` e `DeviceResource` do backend. Implantações sem a consulta em lote usam a alternativa filtrada por usuário, com concorrência limitada. Os identificadores são normalizados e vínculos fora da lista de clientes são ignorados.

Falhas HTTP mantêm o status; sessão expirada, permissão insuficiente, timeout e resposta malformada recebem mensagens específicas nos três idiomas. Os clientes permanecem visíveis e contagens desconhecidas não liberam cobrança. Logs de desenvolvimento registram somente caminho e status HTTP, sem nomes, corpos de resposta ou credenciais.

Os testes cobrem consulta administrativa em lote, alternativa por usuário, IDs numéricos e em texto, HTTP 401/403, resposta inesperada e diagnósticos sem ocultar clientes. A confirmação dos vínculos na sessão real do dispositivo permanece necessária após a instalação.

### Confirmação operacional dos vínculos no Android

Após instalar a atualização, a tela Clientes foi aberta no Android conectado com a sessão existente. Os logs de desenvolvimento mostraram HTTP 200 nas consultas de permissões e dispositivos, incluindo a alternativa por usuário. A inspeção da interface confirmou card de cliente com vencimento, quantidade de veículos disponível e ausência dos estados de erro e lista vazia. A conferência registrou apenas contagens e códigos HTTP, sem dados pessoais. Não foram acionadas cobranças nem comandos de rastreadores.

Resultado final desta correção: 47 testes aprovados, análise estática sem ocorrências e APK instalado preservando os dados.

### Comando com bloqueio desconhecido

Lista e mapa apresentam as ações explícitas de bloquear e desbloquear quando o rastreador ainda não informou o estado. A folha de ações usa botões verticais e rolagem para telas compactas e texto ampliado. O envio aceita HTTP 200 e HTTP 202 (comando aceito/enfileirado pelo Traccar), mantendo o estado físico desconhecido até confirmação pela telemetria.

Testes com transporte simulado verificam ambos os comandos a partir de estado nulo, HTTP 200/202, rejeições HTTP e ausência de envio quando a criação do comando falha. A verificação não aciona bloqueio em rastreadores reais.

## Correção de estabilidade e envio — 18/11/2026

### Alterações

- Envio direto de payload completo a `/commands/send`, eliminando a criação obrigatória de um comando salvo antes de cada ação. HTTP 200/202 indica aceitação; 401, 403, 409, timeout e falha de rede são preservados em mensagens próprias. Recusas de comandos não viram erros de carregamento da frota.
- Websocket único por sessão, com ping/pong, limite de tempo de conexão, uma única tentativa de reconexão agendada e isolamento de consumidores. Uma mensagem inválida ou exceção em um consumidor não interrompe os demais. Remover um mapa não desconecta os outros consumidores.
- Reconexão e atualização de dados ao retomar o app, com nova leitura após recuperação da conexão. Logout encerra a conexão da sessão; callbacks e handshakes antigos não reativam conexões descartadas.
- Falhas temporárias de atualização preservam os últimos veículos, posições e mapa montado. O aviso de falha é contextual quando existem dados; a tela de erro integral fica reservada ao carregamento inicial sem dados.
- Endereços são opcionais e carregados em segundo plano. Uma falha ou lentidão do geocodificador não invalida a frota nem bloqueia o término da atualização principal.
- Recargas simultâneas compartilham a mesma requisição. As trilhas e assinaturas de movimento existentes são reaproveitadas. Telemetria inválida não oculta posições válidas de outros veículos.
- O gesto de zoom desativa o acompanhamento automático da câmera, preservando o controle do usuário. Veículos parados não mantêm timers de projeção de posição. Velocidade Traccar em nós é convertida para km/h na entrada da animação.

### Evidências

A suíte passou com 47 testes e a análise estática não encontrou ocorrências. As novas reproduções verificam queda/reconexão, consumidores compartilhados, handshake atrasado, quadro inválido, recargas simultâneas, preservação de trilhas e dados após falhas, endereço lento/indisponível, zoom com dois ponteiros sem recriar websocket nem consulta de posições e recusa de comando sem ocultar a frota.

A conferência física anterior de 13/11 não substitui a homologação desta versão: nenhum Android estava conectado em 18/11. O envio efetivo ao rastreador e o comportamento com telemetria real precisam ser conferidos com o novo APK instalado. Os testes de comandos usam transporte simulado.


## Busca, edição e mensagens de metas — 03/12/2026

- Lista e mapa compartilham busca por qualquer trecho do nome a partir de dois caracteres, ignorando caixa e acentos. Limpar a pesquisa restaura os marcadores e o enquadramento, sem consultar posições novamente.
- Administradores podem editar nome, IMEI e chip na tela do veículo. A atualização lê o registro completo antes do PUT para preservar os demais campos do Traccar. A frota mantém a telemetria ao atualizar os dados cadastrais.
- Botão de WhatsApp na meta do veículo e na lista de metas. A mensagem informa percurso desde o início, limite, distância restante e hodômetro total. Ao alcançar ou ultrapassar a meta, utiliza alerta e informa o excedente. Textos em português, inglês e espanhol.
- O botão abre o WhatsApp para revisão e envio pelo usuário. Automação permanece pendente da integração de um serviço de envio; não há configuração ativa de envio automático.

Validação: 52 testes aprovados e análise estática sem ocorrências. Inclui teste de digitação no mapa com vários resultados, acentos, limpeza e ausência de novas requisições; preservação de campos no PUT; tratamento de recusa; formatação e limiar de alerta nos três idiomas; telefone internacional e codificação da mensagem. A API de edição e o WhatsApp foram exercitados com transporte simulado, sem enviar mensagens reais.

APK release compilado e instalado com `adb install -r` no Moto G54 conectado (retorno `Success`), preservando os dados. O salvamento contra o servidor real e a revisão da mensagem no WhatsApp ainda precisam de conferência no aparelho.


## WhatsApp sem destinatário — 03/12/2026

Nas metas e no lembrete de óleo das notificações, a ausência de cliente ou telefone válido abre um diálogo de confirmação. Confirmar abre o WhatsApp com o texto pronto, sem número fixo, para escolher a conversa; cancelar ou fechar o diálogo não abre aplicativo algum. Telefones válidos mantêm o acesso direto à conversa. Sem cliente, a saudação é genérica e os dados do veículo permanecem na mensagem. Recursos traduzidos em PT/EN/ES.

Validação: 56 testes aprovados e análise estática sem ocorrências. Os novos testes cobrem confirmação, cancelamento, fechamento do diálogo, telefone inválido, acesso direto com telefone válido e preservação do conteúdo. O transporte de abertura foi simulado, sem enviar mensagens reais.
