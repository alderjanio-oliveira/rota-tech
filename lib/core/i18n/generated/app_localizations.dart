import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('es'), Locale('pt')];

  /// No description provided for @signIn.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get signIn;

  /// No description provided for @accessYourAccountToContinue.
  ///
  /// In pt, this message translates to:
  /// **'Acesse sua conta para continuar'**
  String get accessYourAccountToContinue;

  /// No description provided for @email.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get email;

  /// No description provided for @password.
  ///
  /// In pt, this message translates to:
  /// **'Senha'**
  String get password;

  /// No description provided for @rememberMe.
  ///
  /// In pt, this message translates to:
  /// **'Lembrar de mim'**
  String get rememberMe;

  /// No description provided for @smartFleetTracking.
  ///
  /// In pt, this message translates to:
  /// **'Rastreamento inteligente de frotas'**
  String get smartFleetTracking;

  /// No description provided for @devices.
  ///
  /// In pt, this message translates to:
  /// **'Dispositivos'**
  String get devices;

  /// No description provided for @clientsAndBilling.
  ///
  /// In pt, this message translates to:
  /// **'Clientes / Mensalidades'**
  String get clientsAndBilling;

  /// No description provided for @settings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settings;

  /// No description provided for @notificationPreferences.
  ///
  /// In pt, this message translates to:
  /// **'Config. notificações'**
  String get notificationPreferences;

  /// No description provided for @administration.
  ///
  /// In pt, this message translates to:
  /// **'Painel Administrativo'**
  String get administration;

  /// No description provided for @signOut.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get signOut;

  /// No description provided for @mileage.
  ///
  /// In pt, this message translates to:
  /// **'Kms rodados'**
  String get mileage;

  /// No description provided for @notifications.
  ///
  /// In pt, this message translates to:
  /// **'Notificações'**
  String get notifications;

  /// No description provided for @gracePeriodMigration.
  ///
  /// In pt, this message translates to:
  /// **'Tolerância (temporário)'**
  String get gracePeriodMigration;

  /// No description provided for @billingSettings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações de Cobrança'**
  String get billingSettings;

  /// No description provided for @companyName.
  ///
  /// In pt, this message translates to:
  /// **'Nome da empresa'**
  String get companyName;

  /// No description provided for @pixKeyType.
  ///
  /// In pt, this message translates to:
  /// **'Tipo de chave PIX'**
  String get pixKeyType;

  /// No description provided for @pixKey.
  ///
  /// In pt, this message translates to:
  /// **'Chave PIX'**
  String get pixKey;

  /// No description provided for @pricePerVehicle.
  ///
  /// In pt, this message translates to:
  /// **'Valor por veículo'**
  String get pricePerVehicle;

  /// No description provided for @clientTotalThisPriceNumberOfVehicles.
  ///
  /// In pt, this message translates to:
  /// **'O total do cliente = esse valor × quantidade de veículos dele'**
  String get clientTotalThisPriceNumberOfVehicles;

  /// No description provided for @dailyInterestAfterDueDate.
  ///
  /// In pt, this message translates to:
  /// **'Juros diário após vencimento (%)'**
  String get dailyInterestAfterDueDate;

  /// No description provided for @gracePeriodBeforeBlockingDays.
  ///
  /// In pt, this message translates to:
  /// **'Tolerância antes de bloquear (dias)'**
  String get gracePeriodBeforeBlockingDays;

  /// No description provided for @theDueDateStaysTheSameAccessIsBlockedAfterThisGracePeriod.
  ///
  /// In pt, this message translates to:
  /// **'O vencimento continua igual — o cliente só é bloqueado de verdade esses dias depois.'**
  String get theDueDateStaysTheSameAccessIsBlockedAfterThisGracePeriod;

  /// No description provided for @welcomeMessage.
  ///
  /// In pt, this message translates to:
  /// **'Mensagem de apresentação'**
  String get welcomeMessage;

  /// No description provided for @textUsedInSendContract.
  ///
  /// In pt, this message translates to:
  /// **'Texto enviado em \"Enviar contrato\"'**
  String get textUsedInSendContract;

  /// No description provided for @save.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get save;

  /// No description provided for @restore.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar'**
  String get restore;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @attention.
  ///
  /// In pt, this message translates to:
  /// **'Atenção'**
  String get attention;

  /// No description provided for @confirmToPerformThisAction.
  ///
  /// In pt, this message translates to:
  /// **'Ao confirmar, a ação será executada imediatamente.'**
  String get confirmToPerformThisAction;

  /// No description provided for @error.
  ///
  /// In pt, this message translates to:
  /// **'Erro'**
  String get error;

  /// No description provided for @success.
  ///
  /// In pt, this message translates to:
  /// **'Sucesso'**
  String get success;

  /// No description provided for @saved.
  ///
  /// In pt, this message translates to:
  /// **'Salvo'**
  String get saved;

  /// No description provided for @name.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get name;

  /// No description provided for @phone.
  ///
  /// In pt, this message translates to:
  /// **'Telefone'**
  String get phone;

  /// No description provided for @client.
  ///
  /// In pt, this message translates to:
  /// **'Cliente'**
  String get client;

  /// No description provided for @clients.
  ///
  /// In pt, this message translates to:
  /// **'Clientes'**
  String get clients;

  /// No description provided for @vehicle.
  ///
  /// In pt, this message translates to:
  /// **'Veículo'**
  String get vehicle;

  /// No description provided for @link.
  ///
  /// In pt, this message translates to:
  /// **'Vincular'**
  String get link;

  /// No description provided for @remove.
  ///
  /// In pt, this message translates to:
  /// **'Remover'**
  String get remove;

  /// No description provided for @edit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @close.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get close;

  /// No description provided for @copy.
  ///
  /// In pt, this message translates to:
  /// **'Copiar'**
  String get copy;

  /// No description provided for @loading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando...'**
  String get loading;

  /// No description provided for @saving.
  ///
  /// In pt, this message translates to:
  /// **'Salvando...'**
  String get saving;

  /// No description provided for @searchDevices.
  ///
  /// In pt, this message translates to:
  /// **'Buscar dispositivo...'**
  String get searchDevices;

  /// No description provided for @searchClients.
  ///
  /// In pt, this message translates to:
  /// **'Buscar cliente...'**
  String get searchClients;

  /// No description provided for @loadingDevices.
  ///
  /// In pt, this message translates to:
  /// **'Carregando dispositivos...'**
  String get loadingDevices;

  /// No description provided for @noDevicesFound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum dispositivo encontrado'**
  String get noDevicesFound;

  /// No description provided for @noClientsFound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum cliente encontrado'**
  String get noClientsFound;

  /// No description provided for @addDevice.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar dispositivo'**
  String get addDevice;

  /// No description provided for @addClient.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar cliente'**
  String get addClient;

  /// No description provided for @nameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Nome obrigatório'**
  String get nameRequired;

  /// No description provided for @enterTheClientSName.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome do cliente.'**
  String get enterTheClientSName;

  /// No description provided for @enterADeviceName.
  ///
  /// In pt, this message translates to:
  /// **'Dê um nome pro dispositivo.'**
  String get enterADeviceName;

  /// No description provided for @emailRequired.
  ///
  /// In pt, this message translates to:
  /// **'E-mail obrigatório'**
  String get emailRequired;

  /// No description provided for @enterTheClientSEmail.
  ///
  /// In pt, this message translates to:
  /// **'Informe o e-mail do cliente.'**
  String get enterTheClientSEmail;

  /// No description provided for @passwordRequired.
  ///
  /// In pt, this message translates to:
  /// **'Senha obrigatória'**
  String get passwordRequired;

  /// No description provided for @setAPasswordForTheClient.
  ///
  /// In pt, this message translates to:
  /// **'Defina uma senha de acesso pro cliente.'**
  String get setAPasswordForTheClient;

  /// No description provided for @datesRequired.
  ///
  /// In pt, this message translates to:
  /// **'Datas obrigatórias'**
  String get datesRequired;

  /// No description provided for @enterTheContractStartAndFirstDueDate.
  ///
  /// In pt, this message translates to:
  /// **'Informe o início do contrato e o primeiro vencimento.'**
  String get enterTheContractStartAndFirstDueDate;

  /// No description provided for @dueDateRequired.
  ///
  /// In pt, this message translates to:
  /// **'Vencimento obrigatório'**
  String get dueDateRequired;

  /// No description provided for @enterTheClientSExpirationDate.
  ///
  /// In pt, this message translates to:
  /// **'Informe a data de expiração do cliente.'**
  String get enterTheClientSExpirationDate;

  /// No description provided for @couldNotUpdateTheClient.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível atualizar o cliente.'**
  String get couldNotUpdateTheClient;

  /// No description provided for @clientUpdatedSuccessfully.
  ///
  /// In pt, this message translates to:
  /// **'Cliente atualizado com sucesso.'**
  String get clientUpdatedSuccessfully;

  /// No description provided for @couldNotCreateTheClient.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível cadastrar o cliente.'**
  String get couldNotCreateTheClient;

  /// No description provided for @clientCreatedSuccessfully.
  ///
  /// In pt, this message translates to:
  /// **'Cliente cadastrado com sucesso.'**
  String get clientCreatedSuccessfully;

  /// No description provided for @couldNotLoadClients.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar clientes'**
  String get couldNotLoadClients;

  /// No description provided for @couldNotLoadDevices.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar dispositivos'**
  String get couldNotLoadDevices;

  /// No description provided for @couldNotLoadClientDevices.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar dispositivos por usuário'**
  String get couldNotLoadClientDevices;

  /// No description provided for @couldNotSendCommand.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao enviar comando'**
  String get couldNotSendCommand;

  /// No description provided for @invalidCredentials.
  ///
  /// In pt, this message translates to:
  /// **'Credenciais inválidas'**
  String get invalidCredentials;

  /// No description provided for @settingsSaved.
  ///
  /// In pt, this message translates to:
  /// **'Configurações salvas'**
  String get settingsSaved;

  /// No description provided for @messageRestored.
  ///
  /// In pt, this message translates to:
  /// **'Mensagem restaurada'**
  String get messageRestored;

  /// No description provided for @theDefaultMessageHasBeenRestored.
  ///
  /// In pt, this message translates to:
  /// **'A mensagem padrão foi restaurada.'**
  String get theDefaultMessageHasBeenRestored;

  /// No description provided for @incompleteSettings.
  ///
  /// In pt, this message translates to:
  /// **'Configuração incompleta'**
  String get incompleteSettings;

  /// No description provided for @phoneNumberMissing.
  ///
  /// In pt, this message translates to:
  /// **'Telefone não encontrado'**
  String get phoneNumberMissing;

  /// No description provided for @enterTheClientSPhoneNumberBeforeSending.
  ///
  /// In pt, this message translates to:
  /// **'Informe o telefone do cliente antes de enviar a mensagem.'**
  String get enterTheClientSPhoneNumberBeforeSending;

  /// No description provided for @invalidPhoneNumber.
  ///
  /// In pt, this message translates to:
  /// **'Telefone inválido'**
  String get invalidPhoneNumber;

  /// No description provided for @theClientSPhoneNumberIsInvalid.
  ///
  /// In pt, this message translates to:
  /// **'O telefone do cliente não possui números válidos.'**
  String get theClientSPhoneNumberIsInvalid;

  /// No description provided for @couldNotOpenWhatsapp.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o WhatsApp'**
  String get couldNotOpenWhatsapp;

  /// No description provided for @couldNotOpenWhatsappAlt.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o WhatsApp.'**
  String get couldNotOpenWhatsappAlt;

  /// No description provided for @linkVehicle.
  ///
  /// In pt, this message translates to:
  /// **'Vincular veículo'**
  String get linkVehicle;

  /// No description provided for @vehicleLinkedToTheClient.
  ///
  /// In pt, this message translates to:
  /// **'Veículo vinculado ao cliente.'**
  String get vehicleLinkedToTheClient;

  /// No description provided for @couldNotLinkTheVehicle.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao vincular veículo.'**
  String get couldNotLinkTheVehicle;

  /// No description provided for @unlink.
  ///
  /// In pt, this message translates to:
  /// **'Remover vínculo'**
  String get unlink;

  /// No description provided for @vehicleUnlinked.
  ///
  /// In pt, this message translates to:
  /// **'Vínculo removido.'**
  String get vehicleUnlinked;

  /// No description provided for @couldNotUnlinkTheVehicle.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao remover vínculo.'**
  String get couldNotUnlinkTheVehicle;

  /// No description provided for @selectDate.
  ///
  /// In pt, this message translates to:
  /// **'Selecionar data'**
  String get selectDate;

  /// No description provided for @notAvailable.
  ///
  /// In pt, this message translates to:
  /// **'não informado'**
  String get notAvailable;

  /// No description provided for @noDueDate.
  ///
  /// In pt, this message translates to:
  /// **'sem vencimento'**
  String get noDueDate;

  /// No description provided for @noDueDateAlt.
  ///
  /// In pt, this message translates to:
  /// **'Sem vencimento'**
  String get noDueDateAlt;

  /// No description provided for @couldNotGetYourLocation.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível obter sua localização.'**
  String get couldNotGetYourLocation;

  /// No description provided for @couldNotCalculateARouteToTheVehicle.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível traçar a rota até o veículo.'**
  String get couldNotCalculateARouteToTheVehicle;

  /// No description provided for @imeiRequired.
  ///
  /// In pt, this message translates to:
  /// **'IMEI obrigatório'**
  String get imeiRequired;

  /// No description provided for @enterOrScanTheTrackerSImei.
  ///
  /// In pt, this message translates to:
  /// **'Informe ou escaneie o IMEI do rastreador.'**
  String get enterOrScanTheTrackerSImei;

  /// No description provided for @phoneNumberRequired.
  ///
  /// In pt, this message translates to:
  /// **'Telefone obrigatório'**
  String get phoneNumberRequired;

  /// No description provided for @enterOrScanTheSimPhoneNumber.
  ///
  /// In pt, this message translates to:
  /// **'Informe ou escaneie o número do chip.'**
  String get enterOrScanTheSimPhoneNumber;

  /// No description provided for @couldNotCreateTheDevice.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível cadastrar o dispositivo.'**
  String get couldNotCreateTheDevice;

  /// No description provided for @deviceAdded.
  ///
  /// In pt, this message translates to:
  /// **'Dispositivo cadastrado'**
  String get deviceAdded;

  /// No description provided for @scanCode.
  ///
  /// In pt, this message translates to:
  /// **'Escanear código'**
  String get scanCode;

  /// No description provided for @notNow.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get notNow;

  /// No description provided for @completed.
  ///
  /// In pt, this message translates to:
  /// **'Concluído'**
  String get completed;

  /// No description provided for @noDataForTheSelectedPeriod.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum dado para o período selecionado'**
  String get noDataForTheSelectedPeriod;

  /// No description provided for @noDataInThisPeriod.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum dado no período'**
  String get noDataInThisPeriod;

  /// No description provided for @couldNotCancelTheReminder.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível cancelar o lembrete.'**
  String get couldNotCancelTheReminder;

  /// No description provided for @noActiveMileageReminders.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum lembrete de quilometragem ativo no momento.'**
  String get noActiveMileageReminders;

  /// No description provided for @noNotificationsYet.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma notificação registrada.'**
  String get noNotificationsYet;

  /// No description provided for @resetTripMileage.
  ///
  /// In pt, this message translates to:
  /// **'Zerar quilometragem'**
  String get resetTripMileage;

  /// No description provided for @newTargetInKm.
  ///
  /// In pt, this message translates to:
  /// **'Nova meta em km'**
  String get newTargetInKm;

  /// No description provided for @eG1000.
  ///
  /// In pt, this message translates to:
  /// **'Ex: 1000'**
  String get eG1000;

  /// No description provided for @vehicleNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Veículo não encontrado'**
  String get vehicleNotFound;

  /// No description provided for @couldNotFindThisVehicleInTheApp.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível localizar o veículo carregado no app.'**
  String get couldNotFindThisVehicleInTheApp;

  /// No description provided for @odometerUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'Odômetro indisponível'**
  String get odometerUnavailable;

  /// No description provided for @vehicleMileageIsRequiredToResetTheTarget.
  ///
  /// In pt, this message translates to:
  /// **'O veículo ainda não possui total de km para zerar a meta.'**
  String get vehicleMileageIsRequiredToResetTheTarget;

  /// No description provided for @invalidTarget.
  ///
  /// In pt, this message translates to:
  /// **'Meta inválida'**
  String get invalidTarget;

  /// No description provided for @enterATargetGreaterThanZero.
  ///
  /// In pt, this message translates to:
  /// **'Informe uma meta maior que zero.'**
  String get enterATargetGreaterThanZero;

  /// No description provided for @oilChange.
  ///
  /// In pt, this message translates to:
  /// **'Troca de óleo'**
  String get oilChange;

  /// No description provided for @couldNotResetTripMileage.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível zerar a quilometragem.'**
  String get couldNotResetTripMileage;

  /// No description provided for @tripMileageResetAndNewTargetSet.
  ///
  /// In pt, this message translates to:
  /// **'Quilometragem zerada e nova meta definida.'**
  String get tripMileageResetAndNewTargetSet;

  /// No description provided for @notificationsDisabled.
  ///
  /// In pt, this message translates to:
  /// **'Notificações desativadas'**
  String get notificationsDisabled;

  /// No description provided for @notificationsEnabled.
  ///
  /// In pt, this message translates to:
  /// **'Notificações reativadas'**
  String get notificationsEnabled;

  /// No description provided for @alertsForThisVehicleAreMutedForYou.
  ///
  /// In pt, this message translates to:
  /// **'Este veículo não vai mais gerar alertas para este usuário.'**
  String get alertsForThisVehicleAreMutedForYou;

  /// No description provided for @alertsForThisVehicleAreEnabledForYou.
  ///
  /// In pt, this message translates to:
  /// **'Este veículo voltou a gerar alertas para este usuário.'**
  String get alertsForThisVehicleAreEnabledForYou;

  /// No description provided for @thisNotificationHasNoAssociatedVehicle.
  ///
  /// In pt, this message translates to:
  /// **'A notificação não possui veículo associado.'**
  String get thisNotificationHasNoAssociatedVehicle;

  /// No description provided for @clientNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Cliente não encontrado'**
  String get clientNotFound;

  /// No description provided for @noClientIsLinkedToThisVehicle.
  ///
  /// In pt, this message translates to:
  /// **'Não encontrei o cliente vinculado a este veículo.'**
  String get noClientIsLinkedToThisVehicle;

  /// No description provided for @theClientHasNoPhoneNumber.
  ///
  /// In pt, this message translates to:
  /// **'O cliente não possui telefone cadastrado.'**
  String get theClientHasNoPhoneNumber;

  /// No description provided for @yourVehicle.
  ///
  /// In pt, this message translates to:
  /// **'seu veículo'**
  String get yourVehicle;

  /// No description provided for @totalMileage.
  ///
  /// In pt, this message translates to:
  /// **'Km total'**
  String get totalMileage;

  /// No description provided for @distanceTravelled.
  ///
  /// In pt, this message translates to:
  /// **'Km rodado'**
  String get distanceTravelled;

  /// No description provided for @target.
  ///
  /// In pt, this message translates to:
  /// **'Meta'**
  String get target;

  /// No description provided for @remaining.
  ///
  /// In pt, this message translates to:
  /// **'Restante'**
  String get remaining;

  /// No description provided for @recordedOn.
  ///
  /// In pt, this message translates to:
  /// **'Registrada em'**
  String get recordedOn;

  /// No description provided for @resetAndSetTarget.
  ///
  /// In pt, this message translates to:
  /// **'Zerar e nova meta'**
  String get resetAndSetTarget;

  /// No description provided for @oilChangeMessage.
  ///
  /// In pt, this message translates to:
  /// **'Mensagem óleo'**
  String get oilChangeMessage;

  /// No description provided for @enableAlerts.
  ///
  /// In pt, this message translates to:
  /// **'Reativar alertas'**
  String get enableAlerts;

  /// No description provided for @muteForMe.
  ///
  /// In pt, this message translates to:
  /// **'Silenciar para mim'**
  String get muteForMe;

  /// No description provided for @notificationSettings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações de Notificação'**
  String get notificationSettings;

  /// No description provided for @alertTypes.
  ///
  /// In pt, this message translates to:
  /// **'Tipos de alerta'**
  String get alertTypes;

  /// No description provided for @chooseWhichEventsTriggerNotifications.
  ///
  /// In pt, this message translates to:
  /// **'Escolha quais eventos devem gerar notificações no app.'**
  String get chooseWhichEventsTriggerNotifications;

  /// No description provided for @powerDisconnected.
  ///
  /// In pt, this message translates to:
  /// **'Bateria desconectada'**
  String get powerDisconnected;

  /// No description provided for @notifyWhenTheTrackerLosesVehiclePower.
  ///
  /// In pt, this message translates to:
  /// **'Avisa quando o rastreador perder alimentação da bateria do veículo.'**
  String get notifyWhenTheTrackerLosesVehiclePower;

  /// No description provided for @mileageTarget.
  ///
  /// In pt, this message translates to:
  /// **'Meta de quilometragem'**
  String get mileageTarget;

  /// No description provided for @notifyWhenAVehicleReachesItsTripATarget.
  ///
  /// In pt, this message translates to:
  /// **'Avisa quando um veículo atingir a meta configurada na Trip A.'**
  String get notifyWhenAVehicleReachesItsTripATarget;

  /// No description provided for @theVehicleBadgeAndDetailNoticeRemainVisibleWhenTheTargetIsReachedEvenWithNotificationsDisa.
  ///
  /// In pt, this message translates to:
  /// **'O sino no veículo e o aviso nos detalhes aparecem sempre que a meta for batida, mesmo com as notificações desligadas.'**
  String get theVehicleBadgeAndDetailNoticeRemainVisibleWhenTheTargetIsReachedEvenWithNotificationsDisa;

  /// No description provided for @enableToReceiveTheAlertsBelow.
  ///
  /// In pt, this message translates to:
  /// **'Ative para receber os alertas abaixo.'**
  String get enableToReceiveTheAlertsBelow;

  /// No description provided for @linkedVehicles.
  ///
  /// In pt, this message translates to:
  /// **'Veículos vinculados'**
  String get linkedVehicles;

  /// No description provided for @noVehiclesLinkedToThisClient.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum veículo vinculado a este cliente.'**
  String get noVehiclesLinkedToThisClient;

  /// No description provided for @addVehicle.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar veículo'**
  String get addVehicle;

  /// No description provided for @searchByNameOrId.
  ///
  /// In pt, this message translates to:
  /// **'Buscar por nome ou ID'**
  String get searchByNameOrId;

  /// No description provided for @searchForAnAvailableVehicle.
  ///
  /// In pt, this message translates to:
  /// **'Digite para localizar um veículo disponível.'**
  String get searchForAnAvailableVehicle;

  /// No description provided for @noVehiclesMatchYourSearch.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum veículo encontrado para essa busca.'**
  String get noVehiclesMatchYourSearch;

  /// No description provided for @noLinkedVehicles.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum veículo vinculado'**
  String get noLinkedVehicles;

  /// No description provided for @linkAVehicleToThisClientToViewItOnTheMap.
  ///
  /// In pt, this message translates to:
  /// **'Vincule ao menos um veículo a este cliente antes de ver no mapa.'**
  String get linkAVehicleToThisClientToViewItOnTheMap;

  /// No description provided for @editClient.
  ///
  /// In pt, this message translates to:
  /// **'Editar cliente'**
  String get editClient;

  /// No description provided for @newPassword.
  ///
  /// In pt, this message translates to:
  /// **'Nova senha'**
  String get newPassword;

  /// No description provided for @leaveBlankToKeepTheCurrentPassword.
  ///
  /// In pt, this message translates to:
  /// **'Deixe em branco para manter a atual'**
  String get leaveBlankToKeepTheCurrentPassword;

  /// No description provided for @expirationDate.
  ///
  /// In pt, this message translates to:
  /// **'Data de expiração'**
  String get expirationDate;

  /// No description provided for @saveChanges.
  ///
  /// In pt, this message translates to:
  /// **'Salvar alterações'**
  String get saveChanges;

  /// No description provided for @dueToday.
  ///
  /// In pt, this message translates to:
  /// **'Vence hoje'**
  String get dueToday;

  /// No description provided for @actions.
  ///
  /// In pt, this message translates to:
  /// **'Ações'**
  String get actions;

  /// No description provided for @viewOnMap.
  ///
  /// In pt, this message translates to:
  /// **'Ver no mapa'**
  String get viewOnMap;

  /// No description provided for @viewOnMapAlt.
  ///
  /// In pt, this message translates to:
  /// **'ver no mapa'**
  String get viewOnMapAlt;

  /// No description provided for @sendContract.
  ///
  /// In pt, this message translates to:
  /// **'Enviar contrato'**
  String get sendContract;

  /// No description provided for @sendPaymentReminder.
  ///
  /// In pt, this message translates to:
  /// **'Enviar cobrança'**
  String get sendPaymentReminder;

  /// No description provided for @contractUpToDate.
  ///
  /// In pt, this message translates to:
  /// **'Contrato em dias'**
  String get contractUpToDate;

  /// No description provided for @confirmRenewal.
  ///
  /// In pt, this message translates to:
  /// **'Deseja renovar o contrato de {client}?'**
  String confirmRenewal(String client);

  /// No description provided for @accessPassword.
  ///
  /// In pt, this message translates to:
  /// **'Senha de acesso'**
  String get accessPassword;

  /// No description provided for @clientSince.
  ///
  /// In pt, this message translates to:
  /// **'Cliente desde'**
  String get clientSince;

  /// No description provided for @firstDueDate.
  ///
  /// In pt, this message translates to:
  /// **'Primeiro vencimento'**
  String get firstDueDate;

  /// No description provided for @calculatedAsOneMonthAfterClientSinceAdjustIfNeeded.
  ///
  /// In pt, this message translates to:
  /// **'Calculado como \"cliente desde\" + 1 mês — pode ajustar se precisar.'**
  String get calculatedAsOneMonthAfterClientSinceAdjustIfNeeded;

  /// No description provided for @viewVehicleDetails.
  ///
  /// In pt, this message translates to:
  /// **'Deseja ver os detalhes do veículo?'**
  String get viewVehicleDetails;

  /// No description provided for @doYouWantToUnblockThisVehicle.
  ///
  /// In pt, this message translates to:
  /// **'Deseja liberar o veículo?'**
  String get doYouWantToUnblockThisVehicle;

  /// No description provided for @blockThisVehicleThisMayStopItRemotely.
  ///
  /// In pt, this message translates to:
  /// **'Deseja BLOQUEAR o veículo? Isso pode desligá-lo remotamente.'**
  String get blockThisVehicleThisMayStopItRemotely;

  /// No description provided for @blockVehicle.
  ///
  /// In pt, this message translates to:
  /// **'Bloquear veículo'**
  String get blockVehicle;

  /// No description provided for @unblockVehicle.
  ///
  /// In pt, this message translates to:
  /// **'Desbloquear veículo'**
  String get unblockVehicle;

  /// No description provided for @block.
  ///
  /// In pt, this message translates to:
  /// **'Bloquear'**
  String get block;

  /// No description provided for @unblock.
  ///
  /// In pt, this message translates to:
  /// **'Desbloquear'**
  String get unblock;

  /// No description provided for @trackerImei.
  ///
  /// In pt, this message translates to:
  /// **'IMEI do rastreador'**
  String get trackerImei;

  /// No description provided for @simPhoneNumber.
  ///
  /// In pt, this message translates to:
  /// **'Número do chip'**
  String get simPhoneNumber;

  /// No description provided for @afterAddingTheDeviceOpenItsDetailsToConfigureTheTrackerBySms.
  ///
  /// In pt, this message translates to:
  /// **'Depois de cadastrar você vai pra tela de detalhes do veículo, de onde dá pra enviar os comandos de configuração por SMS.'**
  String get afterAddingTheDeviceOpenItsDetailsToConfigureTheTrackerBySms;

  /// No description provided for @report.
  ///
  /// In pt, this message translates to:
  /// **'Relatório'**
  String get report;

  /// No description provided for @completedMileageTargets.
  ///
  /// In pt, this message translates to:
  /// **'Histórico de quilometragem zerada'**
  String get completedMileageTargets;

  /// No description provided for @mileageHistory.
  ///
  /// In pt, this message translates to:
  /// **'Últimas quilometragens'**
  String get mileageHistory;

  /// No description provided for @chooseAPeriodToRetrieveMileageFromTheServer.
  ///
  /// In pt, this message translates to:
  /// **'Consultado direto no servidor — não existe um histórico salvo localmente. Use o filtro para escolher o período.'**
  String get chooseAPeriodToRetrieveMileageFromTheServer;

  /// No description provided for @ignitionOn.
  ///
  /// In pt, this message translates to:
  /// **'Ligado agora'**
  String get ignitionOn;

  /// No description provided for @on.
  ///
  /// In pt, this message translates to:
  /// **'Ligado'**
  String get on;

  /// No description provided for @off.
  ///
  /// In pt, this message translates to:
  /// **'Desligado'**
  String get off;

  /// No description provided for @thisVehicleReachedItsTripAMileageTargetSetANewTargetToClearThisNotice.
  ///
  /// In pt, this message translates to:
  /// **'Este veículo já atingiu a meta de quilometragem da Trip A. Registre uma nova meta para limpar este aviso.'**
  String get thisVehicleReachedItsTripAMileageTargetSetANewTargetToClearThisNotice;

  /// No description provided for @linkedTo.
  ///
  /// In pt, this message translates to:
  /// **'Vinculado a'**
  String get linkedTo;

  /// No description provided for @noLinkedClient.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum cliente vinculado'**
  String get noLinkedClient;

  /// No description provided for @noTarget.
  ///
  /// In pt, this message translates to:
  /// **'Sem meta'**
  String get noTarget;

  /// No description provided for @total.
  ///
  /// In pt, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @newMileageTarget.
  ///
  /// In pt, this message translates to:
  /// **'Nova meta de km'**
  String get newMileageTarget;

  /// No description provided for @nameTheReminderAndEnterATargetInKm.
  ///
  /// In pt, this message translates to:
  /// **'Dê um nome ao lembrete e informe a meta em km'**
  String get nameTheReminderAndEnterATargetInKm;

  /// No description provided for @theCurrentReminderWillCloseAndANewOneWillStartNow.
  ///
  /// In pt, this message translates to:
  /// **'O lembrete atual será encerrado e um novo será criado a partir de agora'**
  String get theCurrentReminderWillCloseAndANewOneWillStartNow;

  /// No description provided for @enterAReminderName.
  ///
  /// In pt, this message translates to:
  /// **'Dê um nome ao lembrete.'**
  String get enterAReminderName;

  /// No description provided for @couldNotSaveTheReminder.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar o lembrete.'**
  String get couldNotSaveTheReminder;

  /// No description provided for @targetSaved.
  ///
  /// In pt, this message translates to:
  /// **'Meta salva'**
  String get targetSaved;

  /// No description provided for @mileageTargetSaved.
  ///
  /// In pt, this message translates to:
  /// **'A meta de quilometragem foi registrada.'**
  String get mileageTargetSaved;

  /// No description provided for @targetKm.
  ///
  /// In pt, this message translates to:
  /// **'Meta (km)'**
  String get targetKm;

  /// No description provided for @cancelled.
  ///
  /// In pt, this message translates to:
  /// **'Cancelado'**
  String get cancelled;

  /// No description provided for @trackerSetupBySms.
  ///
  /// In pt, this message translates to:
  /// **'Comandos de configuração (SMS)'**
  String get trackerSetupBySms;

  /// No description provided for @noSimPhoneNumberRegistered.
  ///
  /// In pt, this message translates to:
  /// **'Dispositivo sem número de chip cadastrado'**
  String get noSimPhoneNumberRegistered;

  /// No description provided for @required.
  ///
  /// In pt, this message translates to:
  /// **'Obrigatório'**
  String get required;

  /// No description provided for @sendBySms.
  ///
  /// In pt, this message translates to:
  /// **'Enviar por SMS'**
  String get sendBySms;

  /// No description provided for @clearMapFilter.
  ///
  /// In pt, this message translates to:
  /// **'Voltar à visualização padrão'**
  String get clearMapFilter;

  /// No description provided for @distance.
  ///
  /// In pt, this message translates to:
  /// **'Distância'**
  String get distance;

  /// No description provided for @share.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get share;

  /// No description provided for @clearRoute.
  ///
  /// In pt, this message translates to:
  /// **'Limpar rota'**
  String get clearRoute;

  /// No description provided for @getDirections.
  ///
  /// In pt, this message translates to:
  /// **'Traçar rota'**
  String get getDirections;

  /// No description provided for @cancelReminder.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar lembrete'**
  String get cancelReminder;

  /// No description provided for @unknownLockState.
  ///
  /// In pt, this message translates to:
  /// **'Estado do motor indefinido'**
  String get unknownLockState;

  /// No description provided for @whatWouldYouLikeToDo.
  ///
  /// In pt, this message translates to:
  /// **'O que você deseja fazer?'**
  String get whatWouldYouLikeToDo;

  /// No description provided for @unblockVehicleAlt.
  ///
  /// In pt, this message translates to:
  /// **'Ligar motor'**
  String get unblockVehicleAlt;

  /// No description provided for @blockVehicleAlt.
  ///
  /// In pt, this message translates to:
  /// **'Desligar motor'**
  String get blockVehicleAlt;

  /// No description provided for @startDate.
  ///
  /// In pt, this message translates to:
  /// **'Data início'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In pt, this message translates to:
  /// **'Data fim'**
  String get endDate;

  /// No description provided for @totalDistance.
  ///
  /// In pt, this message translates to:
  /// **'Quilometragem Total'**
  String get totalDistance;

  /// No description provided for @date.
  ///
  /// In pt, this message translates to:
  /// **'Data'**
  String get date;

  /// No description provided for @notificationPreferencesUpdated.
  ///
  /// In pt, this message translates to:
  /// **'Preferências de notificação atualizadas.'**
  String get notificationPreferencesUpdated;

  /// No description provided for @thisDeviceHasNoSimPhoneNumber.
  ///
  /// In pt, this message translates to:
  /// **'Este dispositivo não tem número de chip cadastrado.'**
  String get thisDeviceHasNoSimPhoneNumber;

  /// No description provided for @couldNotOpenTheMessagingApp.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o app de mensagens.'**
  String get couldNotOpenTheMessagingApp;

  /// No description provided for @commandCopiedToClipboard.
  ///
  /// In pt, this message translates to:
  /// **'Comando copiado pra área de transferência.'**
  String get commandCopiedToClipboard;

  /// No description provided for @vehicleOdometerIsNotAvailableYet.
  ///
  /// In pt, this message translates to:
  /// **'Odômetro do veículo ainda indisponível.'**
  String get vehicleOdometerIsNotAvailableYet;

  /// No description provided for @mileageTargetReached.
  ///
  /// In pt, this message translates to:
  /// **'Meta de km atingida'**
  String get mileageTargetReached;

  /// No description provided for @mileageAlert.
  ///
  /// In pt, this message translates to:
  /// **'Alerta de quilometragem'**
  String get mileageAlert;

  /// No description provided for @ignitionOnAlt.
  ///
  /// In pt, this message translates to:
  /// **'Ignição ligada'**
  String get ignitionOnAlt;

  /// No description provided for @ignitionOff.
  ///
  /// In pt, this message translates to:
  /// **'Ignição desligada'**
  String get ignitionOff;

  /// No description provided for @powerRestored.
  ///
  /// In pt, this message translates to:
  /// **'Bateria reconectada'**
  String get powerRestored;

  /// No description provided for @powerDisconnectedAlt.
  ///
  /// In pt, this message translates to:
  /// **'⚠️ Bateria desconectada'**
  String get powerDisconnectedAlt;

  /// No description provided for @power.
  ///
  /// In pt, this message translates to:
  /// **'Bateria'**
  String get power;

  /// No description provided for @vehicleSummary.
  ///
  /// In pt, this message translates to:
  /// **'Resumo de veículos'**
  String get vehicleSummary;

  /// No description provided for @vehicleEvents.
  ///
  /// In pt, this message translates to:
  /// **'Eventos do Veículo'**
  String get vehicleEvents;

  /// No description provided for @setUpBillingBeforeSendingMessages.
  ///
  /// In pt, this message translates to:
  /// **'Configure os dados de cobrança antes de enviar mensagens.'**
  String get setUpBillingBeforeSendingMessages;

  /// No description provided for @enterTheCompanyNameInBillingSettings.
  ///
  /// In pt, this message translates to:
  /// **'Informe o nome da empresa nas configurações de cobrança.'**
  String get enterTheCompanyNameInBillingSettings;

  /// No description provided for @enterThePixKeyInBillingSettings.
  ///
  /// In pt, this message translates to:
  /// **'Informe a chave PIX nas configurações de cobrança.'**
  String get enterThePixKeyInBillingSettings;

  /// No description provided for @setAPricePerVehicleGreaterThanZeroInBillingSettings.
  ///
  /// In pt, this message translates to:
  /// **'Informe um valor por veículo maior que zero nas configurações de cobrança.'**
  String get setAPricePerVehicleGreaterThanZeroInBillingSettings;

  /// No description provided for @enterAValidDailyInterestRateInBillingSettings.
  ///
  /// In pt, this message translates to:
  /// **'Informe um juros diário válido nas configurações de cobrança.'**
  String get enterAValidDailyInterestRateInBillingSettings;

  /// No description provided for @randomKey.
  ///
  /// In pt, this message translates to:
  /// **'Chave Aleatória'**
  String get randomKey;

  /// No description provided for @aDeviceWithThisImeiAlreadyExists.
  ///
  /// In pt, this message translates to:
  /// **'Já existe um dispositivo cadastrado com esse IMEI.'**
  String get aDeviceWithThisImeiAlreadyExists;

  /// No description provided for @mileageReport.
  ///
  /// In pt, this message translates to:
  /// **'Relatório de Quilometragem'**
  String get mileageReport;

  /// No description provided for @server.
  ///
  /// In pt, this message translates to:
  /// **'Servidor'**
  String get server;

  /// No description provided for @timeZone.
  ///
  /// In pt, this message translates to:
  /// **'Fuso horário'**
  String get timeZone;

  /// No description provided for @updateInterval.
  ///
  /// In pt, this message translates to:
  /// **'Intervalo de atualização'**
  String get updateInterval;

  /// No description provided for @restart.
  ///
  /// In pt, this message translates to:
  /// **'Reiniciar'**
  String get restart;

  /// No description provided for @configureTheSimInternetConnectionCheckWithYourCarrierWhenChangingSim.
  ///
  /// In pt, this message translates to:
  /// **'Configura o acesso à internet do chip. Confira com a operadora se mudar de SIM.'**
  String get configureTheSimInternetConnectionCheckWithYourCarrierWhenChangingSim;

  /// No description provided for @username.
  ///
  /// In pt, this message translates to:
  /// **'Usuário'**
  String get username;

  /// No description provided for @connectTheTrackerToOurServer.
  ///
  /// In pt, this message translates to:
  /// **'Aponta o rastreador pro nosso servidor.'**
  String get connectTheTrackerToOurServer;

  /// No description provided for @serverIp.
  ///
  /// In pt, this message translates to:
  /// **'IP do servidor'**
  String get serverIp;

  /// No description provided for @port.
  ///
  /// In pt, this message translates to:
  /// **'Porta'**
  String get port;

  /// No description provided for @setTheTrackerTimeZoneBrasiliaUtc3.
  ///
  /// In pt, this message translates to:
  /// **'Ajusta o fuso do rastreador (Brasília = UTC-3).'**
  String get setTheTrackerTimeZoneBrasiliaUtc3;

  /// No description provided for @hours.
  ///
  /// In pt, this message translates to:
  /// **'Horas'**
  String get hours;

  /// No description provided for @minutes.
  ///
  /// In pt, this message translates to:
  /// **'Minutos'**
  String get minutes;

  /// No description provided for @positionReportingIntervalWithIgnitionOnOffSeconds.
  ///
  /// In pt, this message translates to:
  /// **'Frequência de envio de posição com ignição ligada/desligada (segundos).'**
  String get positionReportingIntervalWithIgnitionOnOffSeconds;

  /// No description provided for @ignitionOnS.
  ///
  /// In pt, this message translates to:
  /// **'Ignição ligada (s)'**
  String get ignitionOnS;

  /// No description provided for @ignitionOffS.
  ///
  /// In pt, this message translates to:
  /// **'Ignição desligada (s)'**
  String get ignitionOffS;

  /// No description provided for @remotelyBlockTheVehicle.
  ///
  /// In pt, this message translates to:
  /// **'Corta a ignição remotamente.'**
  String get remotelyBlockTheVehicle;

  /// No description provided for @unblockTheVehicle.
  ///
  /// In pt, this message translates to:
  /// **'Libera a ignição.'**
  String get unblockTheVehicle;

  /// No description provided for @restartTheTrackerSGsmGpsModule.
  ///
  /// In pt, this message translates to:
  /// **'Reinicia o módulo GSM/GPS do rastreador.'**
  String get restartTheTrackerSGsmGpsModule;

  /// No description provided for @requestTheTrackerSCurrentStatus.
  ///
  /// In pt, this message translates to:
  /// **'Pede o status atual do equipamento.'**
  String get requestTheTrackerSCurrentStatus;

  /// No description provided for @online.
  ///
  /// In pt, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In pt, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @unknownState.
  ///
  /// In pt, this message translates to:
  /// **'Estado desconhecido'**
  String get unknownState;

  /// No description provided for @moving.
  ///
  /// In pt, this message translates to:
  /// **'Em movimento'**
  String get moving;

  /// No description provided for @stopped.
  ///
  /// In pt, this message translates to:
  /// **'Parado'**
  String get stopped;

  /// No description provided for @unknownMovement.
  ///
  /// In pt, this message translates to:
  /// **'Movimento desconhecido'**
  String get unknownMovement;

  /// No description provided for @unknownIgnition.
  ///
  /// In pt, this message translates to:
  /// **'Ignição desconhecida'**
  String get unknownIgnition;

  /// No description provided for @lastKnownIgnition.
  ///
  /// In pt, this message translates to:
  /// **'Última ignição conhecida'**
  String get lastKnownIgnition;

  /// No description provided for @powerConnected.
  ///
  /// In pt, this message translates to:
  /// **'Alimentação presente'**
  String get powerConnected;

  /// No description provided for @powerRemoved.
  ///
  /// In pt, this message translates to:
  /// **'Alimentação removida'**
  String get powerRemoved;

  /// No description provided for @unknownPower.
  ///
  /// In pt, this message translates to:
  /// **'Alimentação desconhecida'**
  String get unknownPower;

  /// No description provided for @reportedBlocked.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueio reportado'**
  String get reportedBlocked;

  /// No description provided for @reportedUnblocked.
  ///
  /// In pt, this message translates to:
  /// **'Desbloqueio reportado'**
  String get reportedUnblocked;

  /// No description provided for @unknownBlockState.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueio desconhecido'**
  String get unknownBlockState;

  /// No description provided for @commandSentAwaitingTelemetry.
  ///
  /// In pt, this message translates to:
  /// **'Comando enviado; aguardando telemetria'**
  String get commandSentAwaitingTelemetry;

  /// No description provided for @commandNotConfirmed.
  ///
  /// In pt, this message translates to:
  /// **'Comando não confirmado'**
  String get commandNotConfirmed;

  /// No description provided for @sendingCommand.
  ///
  /// In pt, this message translates to:
  /// **'Comando em envio'**
  String get sendingCommand;

  /// No description provided for @statusLegend.
  ///
  /// In pt, this message translates to:
  /// **'Legenda dos estados'**
  String get statusLegend;

  /// No description provided for @colourIconAndTextRepresentTheStateReportedByTheTracker.
  ///
  /// In pt, this message translates to:
  /// **'Cor, ícone e texto representam o estado informado pelo rastreador.'**
  String get colourIconAndTextRepresentTheStateReportedByTheTracker;

  /// No description provided for @healthyConfirmed.
  ///
  /// In pt, this message translates to:
  /// **'Saudável / confirmado'**
  String get healthyConfirmed;

  /// No description provided for @attentionPending.
  ///
  /// In pt, this message translates to:
  /// **'Atenção / pendente'**
  String get attentionPending;

  /// No description provided for @failureCritical.
  ///
  /// In pt, this message translates to:
  /// **'Falha / crítico'**
  String get failureCritical;

  /// No description provided for @informationSelection.
  ///
  /// In pt, this message translates to:
  /// **'Informação / seleção'**
  String get informationSelection;

  /// No description provided for @unknownInactive.
  ///
  /// In pt, this message translates to:
  /// **'Desconhecido / inativo'**
  String get unknownInactive;

  /// No description provided for @language.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @appearance.
  ///
  /// In pt, this message translates to:
  /// **'Aparência'**
  String get appearance;

  /// No description provided for @system.
  ///
  /// In pt, this message translates to:
  /// **'Sistema'**
  String get system;

  /// No description provided for @light.
  ///
  /// In pt, this message translates to:
  /// **'Claro'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In pt, this message translates to:
  /// **'Escuro'**
  String get dark;

  /// No description provided for @preferences.
  ///
  /// In pt, this message translates to:
  /// **'Preferências'**
  String get preferences;

  /// No description provided for @tryAgain.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get tryAgain;

  /// No description provided for @clearOrChangeYourSearchToSeeOtherVehicles.
  ///
  /// In pt, this message translates to:
  /// **'Limpe ou altere a busca para ver outros veículos.'**
  String get clearOrChangeYourSearchToSeeOtherVehicles;

  /// No description provided for @couldNotLoadData.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os dados.'**
  String get couldNotLoadData;

  /// No description provided for @refresh.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar'**
  String get refresh;

  /// No description provided for @showMap.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar mapa'**
  String get showMap;

  /// No description provided for @showList.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar lista'**
  String get showList;

  /// No description provided for @nextVehicle.
  ///
  /// In pt, this message translates to:
  /// **'Próximo veículo'**
  String get nextVehicle;

  /// No description provided for @centerMap.
  ///
  /// In pt, this message translates to:
  /// **'Centralizar mapa'**
  String get centerMap;

  /// No description provided for @followVehicle.
  ///
  /// In pt, this message translates to:
  /// **'Acompanhar veículo'**
  String get followVehicle;

  /// No description provided for @vehicleDetails.
  ///
  /// In pt, this message translates to:
  /// **'Detalhes do veículo'**
  String get vehicleDetails;

  /// No description provided for @overview.
  ///
  /// In pt, this message translates to:
  /// **'Resumo'**
  String get overview;

  /// No description provided for @history.
  ///
  /// In pt, this message translates to:
  /// **'Histórico'**
  String get history;

  /// No description provided for @targets.
  ///
  /// In pt, this message translates to:
  /// **'Metas'**
  String get targets;

  /// No description provided for @commands.
  ///
  /// In pt, this message translates to:
  /// **'Comandos'**
  String get commands;

  /// No description provided for @noPositionAvailable.
  ///
  /// In pt, this message translates to:
  /// **'Sem posição disponível'**
  String get noPositionAvailable;

  /// No description provided for @waitingForTrackerLocationData.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando dados de localização do rastreador.'**
  String get waitingForTrackerLocationData;

  /// No description provided for @validGps.
  ///
  /// In pt, this message translates to:
  /// **'GPS válido no último registro'**
  String get validGps;

  /// No description provided for @noValidGpsFix.
  ///
  /// In pt, this message translates to:
  /// **'GPS sem fix válido'**
  String get noValidGpsFix;

  /// No description provided for @unknownGps.
  ///
  /// In pt, this message translates to:
  /// **'GPS desconhecido'**
  String get unknownGps;

  /// No description provided for @lastCommunication.
  ///
  /// In pt, this message translates to:
  /// **'Última comunicação'**
  String get lastCommunication;

  /// No description provided for @lastGpsPosition.
  ///
  /// In pt, this message translates to:
  /// **'Última posição GPS'**
  String get lastGpsPosition;

  /// No description provided for @noTimestampAvailable.
  ///
  /// In pt, this message translates to:
  /// **'Sem data informada'**
  String get noTimestampAvailable;

  /// No description provided for @notConfirmedAsCurrent.
  ///
  /// In pt, this message translates to:
  /// **'Não confirmado como atual'**
  String get notConfirmedAsCurrent;

  /// No description provided for @theAppConnectionWasInterruptedVehicleStatesAreTheLastReceived.
  ///
  /// In pt, this message translates to:
  /// **'A conexão do app foi interrompida. Os estados dos veículos são os últimos recebidos.'**
  String get theAppConnectionWasInterruptedVehicleStatesAreTheLastReceived;

  /// No description provided for @visualComponents.
  ///
  /// In pt, this message translates to:
  /// **'Componentes visuais'**
  String get visualComponents;

  /// No description provided for @checkYourEntriesAndTryAgain.
  ///
  /// In pt, this message translates to:
  /// **'Verifique os dados informados e tente novamente.'**
  String get checkYourEntriesAndTryAgain;

  /// No description provided for @couldNotCompleteTheOperation.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível concluir a operação.'**
  String get couldNotCompleteTheOperation;

  /// No description provided for @lastKnownValue.
  ///
  /// In pt, this message translates to:
  /// **'Último valor conhecido: {value}'**
  String lastKnownValue(String value);

  /// No description provided for @updatedAt.
  ///
  /// In pt, this message translates to:
  /// **'Atualizado em {date}'**
  String updatedAt(String date);

  /// No description provided for @daysOverdue.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia em atraso} other{{count} dias em atraso}}'**
  String daysOverdue(int count);

  /// No description provided for @daysRemaining.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia restante} other{{count} dias restantes}}'**
  String daysRemaining(int count);

  /// No description provided for @vehicleCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhum veículo} =1{1 veículo} other{{count} veículos}}'**
  String vehicleCount(int count);

  /// No description provided for @confirmLink.
  ///
  /// In pt, this message translates to:
  /// **'Deseja vincular {vehicle} ao cliente {client}?'**
  String confirmLink(String vehicle, String client);

  /// No description provided for @confirmUnlink.
  ///
  /// In pt, this message translates to:
  /// **'Deseja remover {vehicle} deste cliente?'**
  String confirmUnlink(String vehicle);

  /// No description provided for @deviceAddedHint.
  ///
  /// In pt, this message translates to:
  /// **'Encontre “{name}” na lista para configurar por SMS.'**
  String deviceAddedHint(String name);

  /// No description provided for @dueOn.
  ///
  /// In pt, this message translates to:
  /// **'Vencimento: {date}'**
  String dueOn(String date);

  /// No description provided for @mapTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mapa · {name}'**
  String mapTitle(String name);

  /// No description provided for @deviceStatusLine.
  ///
  /// In pt, this message translates to:
  /// **'ID {id} · {status}'**
  String deviceStatusLine(String id, String status);

  /// No description provided for @smsPhone.
  ///
  /// In pt, this message translates to:
  /// **'Enviados para o chip {phone}'**
  String smsPhone(String phone);

  /// No description provided for @shareLocation.
  ///
  /// In pt, this message translates to:
  /// **'Localização de {name}: {link}'**
  String shareLocation(String name, String link);

  /// No description provided for @powerDisconnectedBody.
  ///
  /// In pt, this message translates to:
  /// **'O veículo {name} perdeu a alimentação externa.'**
  String powerDisconnectedBody(String name);

  /// No description provided for @mileageReachedBody.
  ///
  /// In pt, this message translates to:
  /// **'O veículo {name} atingiu {distance} km.'**
  String mileageReachedBody(String name, String distance);

  /// No description provided for @vehicleLabel.
  ///
  /// In pt, this message translates to:
  /// **'Veículo: {name}'**
  String vehicleLabel(String name);

  /// No description provided for @graceApplied.
  ///
  /// In pt, this message translates to:
  /// **'Tolerância aplicada a {count} cliente(s).'**
  String graceApplied(int count);

  /// No description provided for @graceFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível aplicar a tolerância para {name}.'**
  String graceFailed(String name);

  /// No description provided for @appliedOn.
  ///
  /// In pt, this message translates to:
  /// **'Aplicado em {date}'**
  String appliedOn(String date);

  /// No description provided for @applyPending.
  ///
  /// In pt, this message translates to:
  /// **'Aplicar a todos pendentes ({count})'**
  String applyPending(int count);

  /// No description provided for @graceMigrationHint.
  ///
  /// In pt, this message translates to:
  /// **'Adiciona {days} dias de tolerância antes de bloquear o acesso. O vencimento da cobrança permanece igual.'**
  String graceMigrationHint(int days);

  /// No description provided for @openBillingSettings.
  ///
  /// In pt, this message translates to:
  /// **'{message}\n\nDeseja abrir as configurações de cobrança?'**
  String openBillingSettings(String message);

  /// No description provided for @willNotify.
  ///
  /// In pt, this message translates to:
  /// **'Você será notificado em {distance} km.'**
  String willNotify(String distance);

  /// No description provided for @add.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar'**
  String get add;

  /// No description provided for @all.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get all;

  /// No description provided for @active.
  ///
  /// In pt, this message translates to:
  /// **'Ativos'**
  String get active;

  /// No description provided for @overdue.
  ///
  /// In pt, this message translates to:
  /// **'Vencidos'**
  String get overdue;

  /// No description provided for @clear.
  ///
  /// In pt, this message translates to:
  /// **'Limpar'**
  String get clear;

  /// No description provided for @apply.
  ///
  /// In pt, this message translates to:
  /// **'Aplicar'**
  String get apply;

  /// No description provided for @pending.
  ///
  /// In pt, this message translates to:
  /// **'Pendente'**
  String get pending;

  /// No description provided for @scan.
  ///
  /// In pt, this message translates to:
  /// **'Escanear'**
  String get scan;

  /// No description provided for @reset.
  ///
  /// In pt, this message translates to:
  /// **'Zerar'**
  String get reset;

  /// No description provided for @copied.
  ///
  /// In pt, this message translates to:
  /// **'Copiado'**
  String get copied;

  /// No description provided for @today.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get today;

  /// No description provided for @message.
  ///
  /// In pt, this message translates to:
  /// **'Mensagem'**
  String get message;

  /// No description provided for @remainingLabel.
  ///
  /// In pt, this message translates to:
  /// **'Faltam'**
  String get remainingLabel;

  /// No description provided for @renew.
  ///
  /// In pt, this message translates to:
  /// **'Renovar'**
  String get renew;

  /// No description provided for @status.
  ///
  /// In pt, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @confirmClear.
  ///
  /// In pt, this message translates to:
  /// **'Limpar todas as notificações?'**
  String get confirmClear;

  /// No description provided for @errorLogin.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível entrar. Confira os dados e tente novamente.'**
  String get errorLogin;

  /// No description provided for @notificationHistoryHint.
  ///
  /// In pt, this message translates to:
  /// **'Notificações anteriores mantêm o texto registrado no momento do evento.'**
  String get notificationHistoryHint;

  /// No description provided for @billingReminder.
  ///
  /// In pt, this message translates to:
  /// **'Olá, Sr(a). {name} 👋\n\nEste é um lembrete da mensalidade referente ao serviço da {company}.\n\n📅 Vencimento: *{date}*\n💰 Valor até o vencimento: *{total}*\n{devices}\n\nEssa condição é válida até a data de vencimento. Não deixe para a última hora! 😉\n\n💳 PIX ({pixType}):\n{pix}\n\nCaso o pagamento já tenha sido realizado, por favor desconsidere esta mensagem.\n\nAgradecemos a confiança 🙏'**
  String billingReminder(String name, String company, String date, String total, String devices, String pixType, String pix);

  /// No description provided for @billingDueToday.
  ///
  /// In pt, this message translates to:
  /// **'Olá, Sr(a). {name} 👋\n\nSua mensalidade referente ao serviço da {company} vence hoje.\n\n📅 Vencimento: *{date}*\n💰 Valor válido até o final de hoje: *{total}*\n{devices}\n\n💳 PIX ({pixType}):\n{pix}\n\nFicamos no aguardo. Caso já tenha realizado o pagamento, por favor desconsidere esta mensagem.\n\nAgradecemos a compreensão e a confiança 🙏'**
  String billingDueToday(String name, String company, String date, String total, String devices, String pixType, String pix);

  /// No description provided for @billingOverdue.
  ///
  /// In pt, this message translates to:
  /// **'Olá, Sr(a). {name} 👋\n\nSua mensalidade referente ao serviço da {company} encontra-se em atraso. Pedimos que regularize assim que possível.\n\n📅 Vencimento: *{date}*\nDias em atraso: {days}\n\nValor base: {total}\n{devices}\nApós o vencimento, há acréscimo de {interest} ao dia.\n\n💰 Valor atualizado para pagamento hoje: *{updated}*\n\n💳 PIX ({pixType}):\n{pix}\n\nCaso o pagamento já tenha sido realizado, por favor desconsidere esta mensagem.\n\nAgradecemos a compreensão e seguimos à disposição 🙏'**
  String billingOverdue(
    String name,
    String company,
    String date,
    String days,
    String total,
    String devices,
    String interest,
    String updated,
    String pixType,
    String pix,
  );

  /// No description provided for @contractRenewed.
  ///
  /// In pt, this message translates to:
  /// **'Olá, Sr(a). {name} 👋\n\nParabéns! 🎉 Seu contrato foi renovado com sucesso.\n\nAgradecemos a confiança depositada em nossos serviços. Estamos à disposição para o que precisar.\n\nAtenciosamente,\nEquipe {company}'**
  String contractRenewed(String name, String company);

  /// No description provided for @contractCurrent.
  ///
  /// In pt, this message translates to:
  /// **'Olá, Sr(a). {name} 👋\n\nSeu contrato está em dia. Obrigado por continuar contando com nossos serviços!\n\n📅 Próximo vencimento: *{date}*\n\nAgradecemos a confiança e seguimos à disposição 🙏'**
  String contractCurrent(String name, String date);

  /// No description provided for @financialTerms.
  ///
  /// In pt, this message translates to:
  /// **'{message}\n\n📋 *Condições financeiras*\n\n• Quantidade de veículos: {count}\n• Valor por veículo: {price}\n• Valor acordado: *{total}*\n• Válido até o vencimento: *{date}*\n• Juros diário após o vencimento: {interest}'**
  String financialTerms(String message, String count, String price, String total, String date, String interest);

  /// No description provided for @oilReminder.
  ///
  /// In pt, this message translates to:
  /// **'Olá, Sr(a). {name} 👋\n\nPassando para lembrar do cuidado com o seu veículo.\n\n🚗 Veículo: {vehicle}\n📍 Distância desde a última marcação: {distance} km\n\nSe estiver no seu planejamento de manutenção, pode ser um bom momento para verificar ou trocar o óleo.\n\nSem correria: é um lembrete para ajudar na sua rotina. Qualquer dúvida, estamos à disposição 🙏'**
  String oilReminder(String name, String vehicle, String distance);

  /// No description provided for @defaultWelcome.
  ///
  /// In pt, this message translates to:
  /// **'Prezado cliente, obrigado por usar nossos serviços.\n\nVocê conta com rastreamento 24h, notificações e controle de quilometragem. Atendimento sem contrato de fidelidade.\n\nO valor acordado é válido até o vencimento. Após essa data, incidem os juros diários informados no atendimento. Em caso de atraso por {days} dias corridos, o acesso poderá ser bloqueado automaticamente.\n\nVocê pode cancelar a qualquer momento, sem ônus. Agende a retirada do rastreador antes desse prazo em caso de cancelamento. Estamos à disposição.'**
  String defaultWelcome(String days);

  /// No description provided for @clientLinksSessionExpired.
  ///
  /// In pt, this message translates to:
  /// **'Sessão expirada ao consultar os veículos. Entre novamente.'**
  String get clientLinksSessionExpired;

  /// No description provided for @clientLinksForbidden.
  ///
  /// In pt, this message translates to:
  /// **'Sua conta não tem permissão para consultar os veículos destes clientes.'**
  String get clientLinksForbidden;

  /// No description provided for @clientLinksTimeout.
  ///
  /// In pt, this message translates to:
  /// **'O servidor demorou para responder à consulta dos veículos. Tente novamente.'**
  String get clientLinksTimeout;

  /// No description provided for @clientLinksInvalidResponse.
  ///
  /// In pt, this message translates to:
  /// **'O servidor retornou dados de veículos em um formato inesperado.'**
  String get clientLinksInvalidResponse;

  /// No description provided for @unknownLockCommandHint.
  ///
  /// In pt, this message translates to:
  /// **'O rastreador ainda não informou o estado do bloqueio. Escolha o comando que deseja enviar. O estado será atualizado quando houver confirmação pela telemetria.'**
  String get unknownLockCommandHint;

  /// No description provided for @commandSessionExpired.
  ///
  /// In pt, this message translates to:
  /// **'Sua sessão expirou. Entre novamente para enviar comandos.'**
  String get commandSessionExpired;

  /// No description provided for @commandForbidden.
  ///
  /// In pt, this message translates to:
  /// **'Sua conta não tem permissão para enviar este comando.'**
  String get commandForbidden;

  /// No description provided for @commandConflict.
  ///
  /// In pt, this message translates to:
  /// **'O servidor informou outro comando pendente ou com resultado incerto. Verifique o histórico antes de reenviar.'**
  String get commandConflict;

  /// No description provided for @commandTimeout.
  ///
  /// In pt, this message translates to:
  /// **'O envio não foi confirmado dentro do prazo. Confira o estado antes de tentar novamente.'**
  String get commandTimeout;

  /// No description provided for @commandNetwork.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível confirmar o envio por falha de conexão.'**
  String get commandNetwork;

  /// No description provided for @commandRejected.
  ///
  /// In pt, this message translates to:
  /// **'O servidor recusou o envio do comando.'**
  String get commandRejected;

  /// No description provided for @editVehicle.
  ///
  /// In pt, this message translates to:
  /// **'Editar veículo'**
  String get editVehicle;

  /// No description provided for @couldNotUpdateVehicle.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível atualizar o veículo.'**
  String get couldNotUpdateVehicle;

  /// No description provided for @vehicleUpdated.
  ///
  /// In pt, this message translates to:
  /// **'Veículo atualizado com sucesso.'**
  String get vehicleUpdated;

  /// No description provided for @sendTargetWhatsapp.
  ///
  /// In pt, this message translates to:
  /// **'Enviar meta pelo WhatsApp'**
  String get sendTargetWhatsapp;

  /// No description provided for @noActiveTarget.
  ///
  /// In pt, this message translates to:
  /// **'Este veículo não possui uma meta ativa.'**
  String get noActiveTarget;

  /// No description provided for @mileageTargetProgress.
  ///
  /// In pt, this message translates to:
  /// **'Olá, {client} 👋\n\n📊 *Acompanhamento da meta de quilometragem*\n\n🚗 Veículo: {vehicle}\n🔧 Lembrete: {reminder}\n\n• Percorrido desde o início da meta: *{traveled} km*\n• Meta configurada: *{target} km*\n• Restam para atingir a meta: *{remaining} km*\n• Quilometragem total do veículo: {total} km\n\nEstamos acompanhando para ajudar no planejamento da manutenção. Conte conosco! 🙏'**
  String mileageTargetProgress(
    String client,
    String vehicle,
    String reminder,
    String traveled,
    String target,
    String remaining,
    String total,
  );

  /// No description provided for @mileageTargetAlert.
  ///
  /// In pt, this message translates to:
  /// **'Olá, {client} 👋\n\n🚨 *Meta de quilometragem atingida*\n\n🚗 Veículo: {vehicle}\n🔧 Lembrete: {reminder}\n\n• Percorrido desde o início da meta: *{traveled} km*\n• Meta configurada: *{target} km*\n• Quilometragem além da meta: *{exceeded} km*\n• Quilometragem total do veículo: {total} km\n\n⚠️ *A meta configurada já foi alcançada.* Confira a manutenção prevista para este lembrete e programe o atendimento.\n\nEstamos à disposição para ajudar 🙏'**
  String mileageTargetAlert(String client, String vehicle, String reminder, String traveled, String target, String exceeded, String total);

  /// No description provided for @openOwnWhatsapp.
  ///
  /// In pt, this message translates to:
  /// **'Abrir no meu WhatsApp'**
  String get openOwnWhatsapp;

  /// No description provided for @confirmWhatsappWithoutRecipient.
  ///
  /// In pt, this message translates to:
  /// **'Não há cliente ou telefone válido vinculado a este veículo. Deseja abrir a mensagem no seu WhatsApp para escolher a conversa?'**
  String get confirmWhatsappWithoutRecipient;

  /// No description provided for @genericWhatsappGreeting.
  ///
  /// In pt, this message translates to:
  /// **'Olá 👋'**
  String get genericWhatsappGreeting;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
