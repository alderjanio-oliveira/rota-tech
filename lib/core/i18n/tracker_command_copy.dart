import 'package:app_tracking/core/i18n/app_copy.dart';

abstract final class TrackerCommandCopy {
  static String text(String value) => switch (value) {
    "Ajusta o fuso do rastreador (Brasília = UTC-3)." => AppCopy.current.setTheTrackerTimeZoneBrasiliaUtc3,
    "Aponta o rastreador pro nosso servidor." => AppCopy.current.connectTheTrackerToOurServer,
    "Bloquear veículo" => AppCopy.current.blockVehicle,
    "Configura o acesso à internet do chip. Confira com a operadora se mudar de SIM." =>
      AppCopy.current.configureTheSimInternetConnectionCheckWithYourCarrierWhenChangingSim,
    "Corta a ignição remotamente." => AppCopy.current.remotelyBlockTheVehicle,
    "Desbloquear veículo" => AppCopy.current.unblockVehicle,
    "Frequência de envio de posição com ignição ligada/desligada (segundos)." =>
      AppCopy.current.positionReportingIntervalWithIgnitionOnOffSeconds,
    "Fuso horário" => AppCopy.current.timeZone,
    "Horas" => AppCopy.current.hours,
    "IP do servidor" => AppCopy.current.serverIp,
    "Ignição desligada (s)" => AppCopy.current.ignitionOffS,
    "Ignição ligada (s)" => AppCopy.current.ignitionOnS,
    "Intervalo de atualização" => AppCopy.current.updateInterval,
    "Libera a ignição." => AppCopy.current.unblockTheVehicle,
    "Minutos" => AppCopy.current.minutes,
    "Pede o status atual do equipamento." => AppCopy.current.requestTheTrackerSCurrentStatus,
    "Porta" => AppCopy.current.port,
    "Reinicia o módulo GSM/GPS do rastreador." => AppCopy.current.restartTheTrackerSGsmGpsModule,
    "Reiniciar" => AppCopy.current.restart,
    "Senha" => AppCopy.current.password,
    "Servidor" => AppCopy.current.server,
    "Usuário" => AppCopy.current.username,
    _ => value,
  };
}
