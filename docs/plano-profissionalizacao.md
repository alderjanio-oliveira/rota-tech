# Plano de profissionalização do RotaTec

Status: implementação local executada em 13/11/2026. Consulte `docs/validacao-profissionalizacao.md` para evidências e limites da homologação.

## Objetivo

Entregar uma experiência de rastreamento clara, fluida e consistente, com identidade própria, interface acessível e suporte completo a português, inglês e espanhol.

## Referência: Meu QR

Referência consultada: `../bar_qr_code_make_read/README.md` e sua estrutura de código. Não foi encontrado um registro dos skills usados naquele projeto. Reaproveitar os padrões documentados: componentes compartilhados, cores do tema, tipografia consistente, localização em ARB, preferência de idioma persistente e organização por funcionalidade.

Manter inicialmente Flutter e GetX do RotaTec. A referência usa Riverpod e go_router, mas trocar estado e navegação não é necessário para melhorar esta experiência.

## Diagnóstico inicial

- Há temas claro/escuro, cores e espaçamentos, mas páginas ainda definem estilos e textos diretamente.
- Os arquivos de tradução têm apenas seis mensagens por idioma; `main.dart` fixa `pt_BR` e ainda usa o título “Traccar App”.
- `map_page.dart` tem 611 linhas; `vehicle_details_page.dart`, 538; detalhes de cliente, 352. A divisão deve seguir responsabilidades e tarefas, não um limite arbitrário de linhas.
- Detalhes do veículo mistura resumo, vínculo com cliente, indicadores, comandos SMS, metas, filtros, histórico e relatório.
- Constantes gerais convivem com constantes locais; preferências e configuração precisam de responsabilidades mais claras.
- O único teste atual é um placeholder, sem cobertura funcional.
- A análise inicial foi feita pelo código; avaliação visual em execução ainda está pendente.

## 1. Base de validação e inventário

- Registrar o resultado inicial de análise estática, testes e execução disponíveis no ambiente.
- Mapear os fluxos de usuário comum e administrador e seus estados de carregamento, vazio, erro e sucesso.
- Inventariar textos, componentes, estilos, constantes e configurações duplicadas.
- Conferir login, sessão, mapa, websocket, notificações e regras de cobrança antes e depois das mudanças.

Entrega: diagnóstico reproduzível e checklist de fluxos, distinguindo problemas existentes de regressões.

## 2. Identidade visual e sistema de componentes

- Adotar provisoriamente a grafia RotaTec, já usada no app; uniformizar nome, título e assinatura visual.
- Criar logo com símbolo de rota/localização e referência sutil à letra R. Explorar azul profundo e ciano, com bom contraste e leitura em tamanhos pequenos.
- Entregar símbolo, assinatura com nome, versões clara/escura e monocromática, fonte vetorial e ícones PNG para os alvos suportados.
- Priorizar desenho vetorial para a marca e seus ícones. Usar o skill `imagegen` se houver necessidade de explorar conceitos raster; arquivos finais devem ser adequados ao uso real no app.
- Definir cores semânticas, tipografia, escala de espaçamento, raios, elevação e largura máxima de conteúdo.
- Consolidar campos, botões, seletores, cards, avisos, diálogos, folhas inferiores e estados de tela em componentes compartilhados.
- Usar Material 3 como base; verificar contraste, foco, leitores de tela, áreas de toque e ampliação de texto.

Entrega: identidade aplicada primeiro a login e splash, com catálogo de componentes de desenvolvimento para revisar consistência.

### Cores semânticas e estados operacionais — alinhamento com Traccar

Referência adicional: `../traccar/docs/plans/2026-11-12-evolucao-traccar.md`, itens S01, S02 e V01. O princípio registrado é separar conexão, validade/idade do GPS, ignição, movimento, alimentação e bloqueio; combinar cores com símbolos e texto acessível, explicitar incerteza e harmonizar a semântica entre Traccar e Flutter.

A tabela abaixo define a proposta de aplicação no RotaTec. Os tons finais serão escolhidos no tema e conferidos com os componentes do Traccar; o documento de referência não fixa códigos hexadecimais.

| Cor semântica | Significado | Exemplos de uso |
| --- | --- | --- |
| Verde | Comunicação ativa, condição saudável ou sucesso confirmado | Online, alimentação presente, recuperação confirmada, operação concluída |
| Âmbar | Atenção, degradação ou espera | GPS indisponível/desatualizado, bateria baixa, comando aguardando confirmação |
| Vermelho | Falha, condição crítica ou alerta que exige ação | Offline confirmado, alimentação removida, bateria crítica, falha de comando |
| Azul | Informação, seleção e contexto de navegação | Item selecionado, rota e detalhes informativos |
| Neutro/cinza | Ausência de informação ou estado inativo esperado | Estado desconhecido, ignição desligada, veículo parado sem alerta |

- Definir tokens semânticos com variantes de fundo, conteúdo e borda nos temas claro e escuro; evitar cores literais espalhadas por widgets.
- Separar cor de marca, seleção e estado. A seleção usa contorno/realce próprio para manter o estado operacional legível.
- Aplicar a mesma regra em cards, marcadores do mapa, detalhes, filtros e notificações, com legenda acessível e traduções nos três idiomas.
- Online não significa em movimento. Ignição ligada não comprova movimento. Veículo parado ou ignição desligada não representa falha por si só.
- Mostrar conexão/movimento no resumo principal e GPS, alimentação, ignição, bloqueio e alertas em indicadores próprios. Nunca resumir todos esses eixos em um único booleano “ligado”.
- Quando offline, distinguir “última ignição conhecida: ligada” de ignição atual e apresentar a data/hora da informação. GPS antigo não deve parecer posição atual.
- Ausência de telemetria não deve virar valor falso, alimentação removida ou desbloqueio confirmado. Usar estado desconhecido e explicar a informação disponível.
- Distinguir bloqueio solicitado, enviado, confirmado, falho e desconhecido com texto/ícone; envio bem-sucedido não comprova bloqueio físico. Bloqueio é um estado próprio, cuja gravidade depende do contexto.
- Identificar possível hibernação como hipótese, sem confirmar causa de silêncio apenas pela cor.
- Consumir os diagnósticos e limites do servidor quando disponíveis; evitar criar no Flutter critérios divergentes para offline, GPS antigo ou recuperação. Usar tolerância/histerese para evitar oscilação visual por falhas transitórias.
- Diferenciar conexão do aplicativo com o servidor da comunicação de cada rastreador: perder websocket não confirma que toda a frota ficou offline.
- Validar combinações: online sem GPS válido, offline com última ignição ligada, parado com alimentação normal, veículo selecionado em alerta e comando pendente sem confirmação.
- Verificar contraste, daltonismo, leitor de tela e ampliação de texto. Cor sempre acompanhada de rótulo ou símbolo identificável, com descrição semântica.

Entrega: matriz única de estados, componentes semânticos reutilizáveis e legenda consistente entre lista, mapa e detalhes.

## 3. Constantes, organização e internacionalização

- Separar identidade do app, chaves de armazenamento e configurações de tarefas, mapa e movimento por responsabilidade.
- Manter constantes específicas próximas da funcionalidade; evitar transformar um único arquivo em depósito global.
- Preservar os valores das chaves persistidas e contratos de API. Mudanças necessárias devem ter migração explícita.
- Adotar `flutter_localizations` e `gen-l10n` com ARB para pt-BR, en-US e es-ES, seguindo o padrão do Meu QR e adaptando a configuração ao SDK deste projeto.
- Migrar todos os textos apresentados ao usuário: telas, validações, mensagens de erro, confirmações, tooltips, acessibilidade, notificações e relatórios PDF.
- Usar parâmetros e plurais; localizar datas e números. Formatar valores monetários sem alterar a moeda da cobrança ao trocar o idioma.
- Adicionar escolha persistente de idioma com opção de acompanhar o sistema e fallback para português.
- Revisar a localização dos seletores de data e os textos em tarefas de segundo plano; identificar notificações já agendadas que precisem ser atualizadas.
- Migrar por funcionalidade e remover os mapas de tradução antigos quando todos os seus usos forem substituídos.

Entrega: três idiomas com a mesma cobertura, preferência restaurada ao abrir o app e nenhuma chave de tradução exposta na interface.

## 4. Navegação e simplificação das telas

### Início e mapa

- Tornar busca, lista/mapa e status dos veículos fáceis de identificar, preservando a preferência de visualização existente.
- Padronizar cards com hierarquia: veículo, estado, última atualização e ação principal.
- Distinguir frota vazia, busca sem resultados, falha de rede e dados desatualizados.
- Dividir o mapa em composição, controles, seleção de veículo e resumo em folha inferior; manter controle de conexão e rastreamento fora dos widgets de apresentação.
- Revisar posição de botões para evitar colisões entre controles, teclado e áreas seguras.

### Detalhes do veículo

- Tela inicial com resumo, status e indicadores essenciais.
- Histórico/quilometragem em tela própria, com período e exportação contextual.
- Metas de quilometragem em fluxo dedicado quando envolver configuração e histórico.
- Comandos do rastreador em tela própria, com confirmação contextual para ações relevantes.
- Vínculo com cliente em seletor pesquisável; usar folha inferior apenas se a tarefa permanecer curta.

### Clientes e administração

- Separar resumo do cliente, dispositivos vinculados e informações de cobrança em seções com ações claras.
- Usar telas para formulários longos, folhas inferiores para seleções/filtros curtos e diálogos para decisões pontuais.
- Preservar diferenças de acesso entre administrador e usuário comum.

### Notificações e preferências

- Distinguir histórico de notificações das preferências de recebimento.
- Agrupar idioma, aparência e preferências em configurações.
- Padronizar feedback e confirmações; preservar abertura de destinos por notificação.

Entrega: tarefas principais com hierarquia clara, menos conteúdo concorrente e retorno de navegação previsível.

## 5. Fluidez e acabamento

- Medir rebuilds e custo do mapa antes de otimizar; reduzir atualizações de áreas independentes.
- Revisar carregamento simultâneo de lista e mapa e evitar trabalho desnecessário fora de exibição.
- Preservar posição de listas, filtros e seleção durante navegação e atualização de dados.
- Usar transições discretas que respeitem a preferência de redução de animações.
- Verificar descarte de controllers, subscriptions e recursos do mapa.
- Ajustar celular compacto, tablet, teclado aberto, rotação e texto ampliado.

## 6. Critérios de conclusão

- Identidade e componentes aplicados de forma consistente em temas claro e escuro.
- Cores operacionais coerentes com a matriz de estados e com o Traccar; estados desconhecidos, antigos e pendentes claramente identificados, sem depender apenas de cor.
- Fluxos revisados em pt-BR, en-US e es-ES, sem cortes de texto ou traduções ausentes.
- Datas, números e moeda apresentados corretamente para o contexto.
- Testes úteis de seleção/persistência de idioma, componentes críticos e fluxos alterados; substituir o placeholder.
- Verificação de login, sessão, permissões por perfil, atualização de posições, notificações, cobranças e relatórios.
- Análise estática, testes e build Android executados; registrar impedimentos reais. Build iOS depende de macOS/Xcode.
- Comparação visual das telas principais e documentação dos padrões para manutenção.

## Ordem de execução

1. Baseline e inventário.
2. Logo, tokens e componentes; login e splash como primeira entrega visual.
3. Infraestrutura de idiomas, configurações e organização de constantes.
4. Início e mapa, já localizados.
5. Veículos, clientes e administração, já localizados.
6. Notificações, relatórios, revisão dos três idiomas e validação final.

As etapas foram aplicadas ao código e aos assets. As verificações locais e a revisão visual estão registradas em `docs/validacao-profissionalizacao.md`; a homologação operacional com servidor e dispositivo permanece uma etapa de aceite do ambiente integrado.
