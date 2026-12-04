# RotaTec

Aplicativo Flutter de rastreamento veicular, gestão de clientes, cobrança e metas de quilometragem, integrado ao Traccar.

## Executar

O projeto fixa Flutter **3.35.5** em `.fvmrc`. Use o SDK configurado pelo FVM para evitar a versão global incompatível.

```sh
cp .env.example .env
.fvm/flutter_sdk/bin/flutter pub get
.fvm/flutter_sdk/bin/flutter gen-l10n
.fvm/flutter_sdk/bin/flutter run
```

Preencha as variáveis conforme `.env.example` no ambiente local. Não compartilhe o arquivo `.env` nem credenciais.

## Interface

- Identidade RotaTec com fontes SVG, PNG e ícones nativos.
- Temas claro, escuro e sistema; preferência persistente.
- Português, inglês e espanhol, com seleção persistente e formatação regional.
- Estados operacionais com cor, ícone, texto e legenda.
- Resumo, quilometragem, metas e comandos em fluxos separados.

Consulte os [padrões de interface](docs/padroes-interface.md), o [plano](docs/plano-profissionalizacao.md) e o [registro de validação](docs/validacao-profissionalizacao.md).

## Verificar

```sh
.fvm/flutter_sdk/bin/flutter analyze
.fvm/flutter_sdk/bin/flutter test
.fvm/flutter_sdk/bin/flutter build apk --debug
```

As verificações usam dados fictícios e não enviam comandos para rastreadores reais. Para gerar capturas de revisão em `build/review/`:

```sh
.fvm/flutter_sdk/bin/flutter test test/interface_test.dart --dart-define=CAPTURE_PREVIEWS=true
```

As diferenças de acesso são preservadas na interface e devem ser garantidas também pelo servidor. A homologação de telemetria, comandos, SMS e notificações em segundo plano requer o servidor de teste e um dispositivo.
