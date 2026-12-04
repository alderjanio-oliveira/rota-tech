import 'package:app_tracking/core/i18n/app_copy.dart';

class BillingConfig {
  final String companyName;
  final String pixKey;
  final PixKeyType pixKeyType;

  /// Valor cobrado por veículo/device vinculado ao cliente. O total do
  /// cliente é `pricePerDevice * quantidade de devices dele`.
  final double pricePerDevice;
  final double dailyInterestPercent;
  final String clientInfoMessage;

  /// Dias de folga depois do vencimento antes do cliente ser bloqueado de
  /// verdade (expirationTime no Traccar) — a data de vencimento em si
  /// (cobrança/juros/mensagens) não muda, só o bloqueio atrasa.
  final int toleranceDays;

  BillingConfig({
    required this.companyName,
    required this.pixKey,
    required this.pixKeyType,
    required this.pricePerDevice,
    this.dailyInterestPercent = 1.5,
    this.toleranceDays = 10,
    String? clientInfoMessage,
  }) : clientInfoMessage = clientInfoMessage ?? defaultClientInfoMessage;

  static const defaultClientInfoMessage = '''
Prezado cliente, tudo bem?

Parabéns por usar nossos serviços.

Segue um resumo simples do que você conta conosco:

- Rastreamento 24h do seu veículo.
- Notificações inteligentes para ajudar no acompanhamento.
- Controle de quilometragem para facilitar sua rotina.
- Atendimento sem contrato de fidelidade.
- O valor acordado da mensalidade é válido até a data de vencimento.
- Após o vencimento, há acréscimo de juros diários conforme informado no atendimento.

Também prezamos pela transparência:

- Você pode cancelar a qualquer momento, sem ônus.
- Em caso de atraso por 10 dias corridos, o sistema poderá entrar em modo de bloqueio automático.
- Em caso de cancelamento, pedimos que agende a retirada do rastreador antes desse prazo para evitar transtornos.

Seguimos à disposição.
''';

  String get localizedClientInfoMessage => clientInfoMessage.trim().isEmpty || clientInfoMessage == defaultClientInfoMessage
      ? AppCopy.current.defaultWelcome(toleranceDays.toString())
      : clientInfoMessage;

  Map<String, dynamic> toJson() => {
    'companyName': companyName,
    'pixKey': pixKey,
    'pixKeyType': pixKeyType.name,
    'pricePerDevice': pricePerDevice,
    'dailyInterestPercent': dailyInterestPercent,
    'toleranceDays': toleranceDays,
    'clientInfoMessage': clientInfoMessage,
  };

  factory BillingConfig.fromJson(Map<String, dynamic> json) {
    return BillingConfig(
      companyName: json['companyName'] ?? '',
      pixKey: json['pixKey'] ?? '',
      pixKeyType: PixKeyType.values.firstWhere((e) => e.name == json['pixKeyType'], orElse: () => PixKeyType.cpf),
      // Compat com configs salvas antes da mudança pra "por device".
      pricePerDevice: json['pricePerDevice']?.toDouble() ?? json['price']?.toDouble() ?? 0.0,
      dailyInterestPercent: json['dailyInterestPercent']?.toDouble() ?? 1.5,
      // Compat com configs salvas antes da tolerância existir.
      toleranceDays: json['toleranceDays'] ?? 10,
      clientInfoMessage: json['clientInfoMessage'] ?? defaultClientInfoMessage,
    );
  }
}

enum PixKeyType { cpf, cnpj, email, phone, random }
