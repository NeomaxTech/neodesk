import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

import 'l10n_hist.dart';
import 'l10n_mobile.dart';
import 'l10n_more.dart';

export 'l10n_hist.dart';
export 'l10n_mobile.dart';
export 'l10n_more.dart';

/// NeoDesk interface strings in Russian, Azerbaijani and English.
///
/// Every window of the desktop client runs its own Flutter engine, so the
/// language is resolved lazily in each one: [NdL.resolver] is set by the live
/// adapters (it reads the app's `lang` option); without it the system locale
/// decides. Templates use `{x}`, filled by [NdStrings.fill].
class NdL {
  static String Function()? resolver;
  static String? _forced;

  /// Pins the language (tests, the showcase).
  static void force(String? code) => _forced = code;

  static NdStrings get s {
    final code = _forced ?? _code();
    if (code.startsWith('az')) return NdStrings.az;
    if (code.startsWith('en')) return NdStrings.en;
    if (code.startsWith('ru')) return NdStrings.ru;
    return _systemFallback();
  }

  /// Session history strings, same language as [s].
  static NdHistStrings get h => switch (s.code) {
        'az' => NdHistStrings.az,
        'en' => NdHistStrings.en,
        _ => NdHistStrings.ru,
      };

  /// Phone screen strings, same language as [s].
  static NdMobileStrings get mo => switch (s.code) {
        'az' => NdMobileStrings.az,
        'en' => NdMobileStrings.en,
        _ => NdMobileStrings.ru,
      };

  /// Sign-in, address book and first-run strings, same language as [s].
  static NdMoreStrings get m => switch (s.code) {
        'az' => NdMoreStrings.az,
        'en' => NdMoreStrings.en,
        _ => NdMoreStrings.ru,
      };

  static String _code() {
    final r = resolver?.call() ?? '';
    if (r.isNotEmpty && r != 'default') return r;
    return _system();
  }

  static String _system() {
    if (kIsWeb) return 'ru';
    try {
      return Platform.localeName.toLowerCase();
    } catch (_) {
      return 'ru';
    }
  }

  static NdStrings _systemFallback() {
    final sys = _system();
    if (sys.startsWith('az')) return NdStrings.az;
    if (sys.startsWith('ru')) return NdStrings.ru;
    // Neither Russian nor Azerbaijani: English is the safest guess.
    return NdStrings.en;
  }
}

class NdStrings {
  const NdStrings({
    required this.code,
    required this.navSections,
    required this.navConnect,
    required this.navAddressBook,
    required this.navHistory,
    required this.navSettings,
    required this.guest,
    required this.guestHint,
    required this.signedInRole,
    required this.serverOnline,
    required this.serverConnecting,
    required this.serverOffline,
    required this.serviceStopped,
    required this.startService,
    required this.thisComputer,
    required this.yourId,
    required this.copyId,
    required this.copied,
    required this.oneTimePassword,
    required this.newPassword,
    required this.show,
    required this.hide,
    required this.shareHint,
    required this.passwordOff,
    required this.connectTo,
    required this.remoteId,
    required this.paste,
    required this.idHint,
    required this.idHintFull,
    required this.connect,
    required this.transferFiles,
    required this.recent,
    required this.allAddressBook,
    required this.noRecent,
    required this.online,
    required this.offline,
    required this.inSession,
    required this.incomingTitle,
    required this.fromComputer,
    required this.fileTransferOnly,
    required this.scamWarnTitle,
    required this.scamWarnBody,
    required this.whatToAllow,
    required this.required_,
    required this.permScreen,
    required this.permScreenNote,
    required this.permControl,
    required this.permClipboard,
    required this.permFiles,
    required this.permFilesNote,
    required this.permRestart,
    required this.permRestartNote,
    required this.permAudio,
    required this.shortScreen,
    required this.shortControl,
    required this.shortClipboard,
    required this.shortFiles,
    required this.shortRestart,
    required this.shortAudio,
    required this.reject,
    required this.allow,
    required this.waiting,
    required this.sessionActive,
    required this.sessionPaused,
    required this.chat,
    required this.takeControl,
    required this.returnControl,
    required this.end,
    required this.whatsHappening,
    required this.allowedNow,
    required this.evConnected,
    required this.evPermOn,
    required this.evPermOff,
    required this.evPaused,
    required this.evResumed,
    required this.sessionEnded,
    required this.close,
    required this.sessionTime,
    required this.modeLabel,
    required this.modeControl,
    required this.modeView,
    required this.files,
    required this.endSession,
    required this.more,
    required this.direct,
    required this.relay,
    required this.settings,
    required this.tabGeneral,
    required this.tabSecurity,
    required this.tabNetwork,
    required this.tabAccount,
    required this.tabAbout,
    required this.language,
    required this.langSystem,
    required this.appearance,
    required this.themeSystem,
    required this.themeLight,
    required this.themeDark,
    required this.updates,
    required this.versionLatest,
    required this.versionAvailable,
    required this.check,
    required this.update,
    required this.unattended,
    required this.unattendedHint,
    required this.changePassword,
    required this.setPassword,
    required this.whoCanConnect,
    required this.whoCompany,
    required this.whoCompanyHint,
    required this.whoAnyone,
    required this.whoAnyoneHint,
    required this.defaultPerms,
    required this.defaultPermsHint,
    required this.serversLocked,
    required this.idServer,
    required this.relayServer,
    required this.apiServer,
    required this.serverKey,
    required this.builtIn,
    required this.proxy,
    required this.proxyNone,
    required this.configure,
    required this.serverStatusOk,
    required this.notSignedIn,
    required this.accountWhy,
    required this.signIn,
    required this.signOut,
    required this.email,
    required this.company,
    required this.role,
    required this.buildFor,
    required this.aboutText,
    required this.sourceCode,
    required this.licenses,
    required this.privacy,
  });

  final String code;
  final String navSections;
  final String navConnect;
  final String navAddressBook;
  final String navHistory;
  final String navSettings;
  final String guest;
  final String guestHint;
  final String signedInRole;
  final String serverOnline;
  final String serverConnecting;
  final String serverOffline;
  final String serviceStopped;
  final String startService;
  final String thisComputer;
  final String yourId;
  final String copyId;
  final String copied;
  final String oneTimePassword;
  final String newPassword;
  final String show;
  final String hide;
  final String shareHint;
  final String passwordOff;
  final String connectTo;
  final String remoteId;
  final String paste;
  final String idHint;
  final String idHintFull;
  final String connect;
  final String transferFiles;
  final String recent;
  final String allAddressBook;
  final String noRecent;
  final String online;
  final String offline;
  final String inSession;
  final String incomingTitle;
  final String fromComputer; // {id}
  final String fileTransferOnly;
  final String scamWarnTitle;
  final String scamWarnBody;
  final String whatToAllow;
  final String required_;
  final String permScreen;
  final String permScreenNote;
  final String permControl;
  final String permClipboard;
  final String permFiles;
  final String permFilesNote;
  final String permRestart;
  final String permRestartNote;
  final String permAudio;
  final String shortScreen;
  final String shortControl;
  final String shortClipboard;
  final String shortFiles;
  final String shortRestart;
  final String shortAudio;
  final String reject;
  final String allow;
  final String waiting;
  final String sessionActive;
  final String sessionPaused;
  final String chat;
  final String takeControl;
  final String returnControl;
  final String end;
  final String whatsHappening;
  final String allowedNow;
  final String evConnected; // {name} {perms}
  final String evPermOn; // {perm}
  final String evPermOff; // {perm}
  final String evPaused;
  final String evResumed;
  final String sessionEnded;
  final String close;
  final String sessionTime;
  final String modeLabel;
  final String modeControl;
  final String modeView;
  final String files;
  final String endSession;
  final String more;
  final String direct;
  final String relay;
  final String settings;
  final String tabGeneral;
  final String tabSecurity;
  final String tabNetwork;
  final String tabAccount;
  final String tabAbout;
  final String language;
  final String langSystem;
  final String appearance;
  final String themeSystem;
  final String themeLight;
  final String themeDark;
  final String updates;
  final String versionLatest; // {v}
  final String versionAvailable;
  final String check;
  final String update;
  final String unattended;
  final String unattendedHint;
  final String changePassword;
  final String setPassword;
  final String whoCanConnect;
  final String whoCompany;
  final String whoCompanyHint;
  final String whoAnyone;
  final String whoAnyoneHint;
  final String defaultPerms;
  final String defaultPermsHint;
  final String serversLocked;
  final String idServer;
  final String relayServer;
  final String apiServer;
  final String serverKey;
  final String builtIn;
  final String proxy;
  final String proxyNone;
  final String configure;
  final String serverStatusOk;
  final String notSignedIn;
  final String accountWhy;
  final String signIn;
  final String signOut;
  final String email;
  final String company;
  final String role;
  final String buildFor; // {platform}
  final String aboutText;
  final String sourceCode;
  final String licenses;
  final String privacy;

  static String fill(String template, Map<String, String> values) {
    var out = template;
    values.forEach((k, v) => out = out.replaceAll('{$k}', v));
    return out;
  }

  static const ru = NdStrings(
    code: 'ru',
    navSections: 'Разделы',
    navConnect: 'Подключение',
    navAddressBook: 'Адресная книга',
    navHistory: 'История сессий',
    navSettings: 'Настройки',
    guest: 'Без аккаунта',
    guestHint: 'Войдите, чтобы видеть устройства компании',
    signedInRole: 'Аккаунт компании',
    serverOnline: 'Сервер в сети',
    serverConnecting: 'Подключаемся к серверу',
    serverOffline: 'Нет связи с сервером',
    serviceStopped: 'Служба остановлена',
    startService: 'Запустить службу',
    thisComputer: 'Этот компьютер',
    yourId: 'Ваш ID',
    copyId: 'Скопировать ID',
    copied: 'Скопировано',
    oneTimePassword: 'Одноразовый пароль',
    newPassword: 'Создать новый пароль',
    show: 'Показать',
    hide: 'Скрыть',
    shareHint: 'Передайте ID и пароль технику, которому доверяете. Пароль меняется после каждой сессии.',
    passwordOff: 'Вход по одноразовому паролю выключен в настройках.',
    connectTo: 'Подключиться к устройству',
    remoteId: 'ID удалённого устройства',
    paste: 'Вставить',
    idHint: 'ID из 9 цифр. Пробелы ставятся сами.',
    idHintFull: 'ID полный. Можно подключаться.',
    connect: 'Подключиться',
    transferFiles: 'Передать файлы',
    recent: 'Недавние устройства',
    allAddressBook: 'Вся адресная книга',
    noRecent: 'Здесь появятся устройства, к которым вы подключались.',
    online: 'В сети',
    offline: 'Не в сети',
    inSession: 'Идёт сессия',
    incomingTitle: 'К вашему компьютеру хотят подключиться',
    fromComputer: 'Подключается с компьютера {id}',
    fileTransferOnly: 'Только передача файлов',
    scamWarnTitle: 'Разрешайте доступ только тем, кого вызвали сами.',
    scamWarnBody: 'Банки, полиция и госслужбы никогда не просят подключиться к вашему компьютеру.',
    whatToAllow: 'Что разрешить',
    required_: 'обязательно',
    permScreen: 'Видеть экран',
    permScreenNote: 'Без этого подключение невозможно',
    permControl: 'Управлять мышью и клавиатурой',
    permClipboard: 'Общий буфер обмена',
    permFiles: 'Передавать файлы',
    permFilesNote: 'Каждую передачу вы увидите в журнале',
    permRestart: 'Перезагружать компьютер',
    permRestartNote: 'Техник сможет переподключиться сам после перезагрузки',
    permAudio: 'Передавать звук',
    shortScreen: 'экран',
    shortControl: 'управление',
    shortClipboard: 'буфер обмена',
    shortFiles: 'файлы',
    shortRestart: 'перезагрузка',
    shortAudio: 'звук',
    reject: 'Отклонить',
    allow: 'Разрешить',
    waiting: 'Ждём подключения',
    sessionActive: 'Идёт сессия',
    sessionPaused: 'Управление приостановлено',
    chat: 'Чат',
    takeControl: 'Забрать управление',
    returnControl: 'Вернуть управление',
    end: 'Завершить',
    whatsHappening: 'Что происходит',
    allowedNow: 'Что разрешено',
    evConnected: '{name} подключился. Разрешено: {perms}.',
    evPermOn: 'Вы разрешили: {perm}.',
    evPermOff: 'Вы запретили: {perm}.',
    evPaused: 'Вы забрали управление.',
    evResumed: 'Вы вернули управление.',
    sessionEnded: 'Сессия закончена',
    close: 'Закрыть',
    sessionTime: 'Длительность сессии',
    modeLabel: 'Режим',
    modeControl: 'Управление',
    modeView: 'Просмотр',
    files: 'Файлы',
    endSession: 'Завершить сессию',
    more: 'Ещё',
    direct: 'напрямую',
    relay: 'через сервер',
    settings: 'Настройки',
    tabGeneral: 'Общие',
    tabSecurity: 'Безопасность',
    tabNetwork: 'Сеть',
    tabAccount: 'Аккаунт',
    tabAbout: 'О программе',
    language: 'Язык',
    langSystem: 'Как в системе',
    appearance: 'Оформление',
    themeSystem: 'Как в системе',
    themeLight: 'Светлое',
    themeDark: 'Тёмное',
    updates: 'Обновления',
    versionLatest: 'Версия {v}. Обновления проверяются сами.',
    versionAvailable: 'Доступна новая версия.',
    check: 'Проверить',
    update: 'Обновить',
    unattended: 'Подключение без подтверждения',
    unattendedHint: 'Для серверов и компьютеров, где никого нет. По постоянному паролю.',
    changePassword: 'Сменить пароль',
    setPassword: 'Задать пароль',
    whoCanConnect: 'Кто может подключаться',
    whoCompany: 'Только техники компании',
    whoCompanyHint: 'Подключение по аккаунту компании. Станет доступно, когда компьютер привяжут к компании.',
    whoAnyone: 'Любой, у кого есть ID и пароль',
    whoAnyoneHint: 'Опаснее: пароль могут выманить по телефону.',
    defaultPerms: 'Что разрешать по умолчанию',
    defaultPermsHint: 'Человек у компьютера всё равно видит эти галочки в запросе и может их снять.',
    serversLocked: 'Серверы заданы в сборке Neo Desk. Их нельзя изменить здесь, чтобы программу не перенаправили на чужой сервер.',
    idServer: 'ID-сервер',
    relayServer: 'Relay-сервер',
    apiServer: 'API-сервер',
    serverKey: 'Ключ сервера',
    builtIn: 'встроенный',
    proxy: 'Прокси',
    proxyNone: 'Без прокси',
    configure: 'Настроить',
    serverStatusOk: 'Связь с сервером есть',
    notSignedIn: 'Вы не вошли в аккаунт',
    accountWhy: 'Аккаунт компании даёт общую адресную книгу, историю сессий и отчёты для клиентов.',
    signIn: 'Войти',
    signOut: 'Выйти из аккаунта',
    email: 'Почта',
    company: 'Компания',
    role: 'Роль',
    buildFor: 'Сборка для {platform}',
    aboutText: 'Neo Desk основан на открытом проекте RustDesk и распространяется по лицензии GNU AGPL-3.0. Исходный код этой версии открыт.',
    sourceCode: 'Исходный код',
    licenses: 'Лицензии компонентов',
    privacy: 'Конфиденциальность',
  );

  static const en = NdStrings(
    code: 'en',
    navSections: 'Sections',
    navConnect: 'Connect',
    navAddressBook: 'Address book',
    navHistory: 'Session history',
    navSettings: 'Settings',
    guest: 'No account',
    guestHint: 'Sign in to see company devices',
    signedInRole: 'Company account',
    serverOnline: 'Server online',
    serverConnecting: 'Connecting to the server',
    serverOffline: 'No connection to the server',
    serviceStopped: 'Service stopped',
    startService: 'Start service',
    thisComputer: 'This computer',
    yourId: 'Your ID',
    copyId: 'Copy ID',
    copied: 'Copied',
    oneTimePassword: 'One-time password',
    newPassword: 'New password',
    show: 'Show',
    hide: 'Hide',
    shareHint: 'Give the ID and password only to a technician you trust. The password changes after every session.',
    passwordOff: 'One-time password sign-in is turned off in settings.',
    connectTo: 'Connect to a device',
    remoteId: 'Remote device ID',
    paste: 'Paste',
    idHint: 'A 9-digit ID. Spaces are added for you.',
    idHintFull: 'The ID is complete. You can connect.',
    connect: 'Connect',
    transferFiles: 'Transfer files',
    recent: 'Recent devices',
    allAddressBook: 'Full address book',
    noRecent: 'Devices you connect to will appear here.',
    online: 'Online',
    offline: 'Offline',
    inSession: 'In session',
    incomingTitle: 'Someone wants to connect to your computer',
    fromComputer: 'Connecting from computer {id}',
    fileTransferOnly: 'File transfer only',
    scamWarnTitle: 'Only allow access to someone you called yourself.',
    scamWarnBody: 'Banks, police and government services never ask to connect to your computer.',
    whatToAllow: 'What to allow',
    required_: 'required',
    permScreen: 'See the screen',
    permScreenNote: 'No connection is possible without it',
    permControl: 'Control the mouse and keyboard',
    permClipboard: 'Shared clipboard',
    permFiles: 'Transfer files',
    permFilesNote: 'You will see every transfer in the log',
    permRestart: 'Restart the computer',
    permRestartNote: 'The technician can reconnect after the restart',
    permAudio: 'Transfer sound',
    shortScreen: 'screen',
    shortControl: 'control',
    shortClipboard: 'clipboard',
    shortFiles: 'files',
    shortRestart: 'restart',
    shortAudio: 'sound',
    reject: 'Decline',
    allow: 'Allow',
    waiting: 'Waiting for a connection',
    sessionActive: 'Session in progress',
    sessionPaused: 'Control paused',
    chat: 'Chat',
    takeControl: 'Take back control',
    returnControl: 'Give control back',
    end: 'End',
    whatsHappening: 'What is happening',
    allowedNow: 'What is allowed',
    evConnected: '{name} connected. Allowed: {perms}.',
    evPermOn: 'You allowed: {perm}.',
    evPermOff: 'You turned off: {perm}.',
    evPaused: 'You took back control.',
    evResumed: 'You gave control back.',
    sessionEnded: 'Session ended',
    close: 'Close',
    sessionTime: 'Session time',
    modeLabel: 'Mode',
    modeControl: 'Control',
    modeView: 'View',
    files: 'Files',
    endSession: 'End session',
    more: 'More',
    direct: 'direct',
    relay: 'via server',
    settings: 'Settings',
    tabGeneral: 'General',
    tabSecurity: 'Security',
    tabNetwork: 'Network',
    tabAccount: 'Account',
    tabAbout: 'About',
    language: 'Language',
    langSystem: 'System default',
    appearance: 'Appearance',
    themeSystem: 'System',
    themeLight: 'Light',
    themeDark: 'Dark',
    updates: 'Updates',
    versionLatest: 'Version {v}. Updates are checked automatically.',
    versionAvailable: 'A new version is available.',
    check: 'Check',
    update: 'Update',
    unattended: 'Connect without confirmation',
    unattendedHint: 'For servers and computers nobody sits at. Uses a permanent password.',
    changePassword: 'Change password',
    setPassword: 'Set password',
    whoCanConnect: 'Who can connect',
    whoCompany: "Only the company's technicians",
    whoCompanyHint: 'Sign-in with a company account. Available once this computer is linked to a company.',
    whoAnyone: 'Anyone with the ID and password',
    whoAnyoneHint: 'Riskier: someone can talk the password out of you over the phone.',
    defaultPerms: 'Allowed by default',
    defaultPermsHint: 'The person at the computer still sees these in the request and can untick them.',
    serversLocked: 'Servers are set by the Neo Desk build. They cannot be changed here, so nobody can point the app at someone else’s server.',
    idServer: 'ID server',
    relayServer: 'Relay server',
    apiServer: 'API server',
    serverKey: 'Server key',
    builtIn: 'built-in',
    proxy: 'Proxy',
    proxyNone: 'No proxy',
    configure: 'Configure',
    serverStatusOk: 'Connected to the server',
    notSignedIn: 'You are not signed in',
    accountWhy: 'A company account gives you a shared address book, session history and reports for clients.',
    signIn: 'Sign in',
    signOut: 'Sign out',
    email: 'Email',
    company: 'Company',
    role: 'Role',
    buildFor: 'Build for {platform}',
    aboutText: 'Neo Desk is based on the open-source RustDesk project and is distributed under the GNU AGPL-3.0 license. The source code of this version is open.',
    sourceCode: 'Source code',
    licenses: 'Component licenses',
    privacy: 'Privacy',
  );

  static const az = NdStrings(
    code: 'az',
    navSections: 'Bölmələr',
    navConnect: 'Qoşulma',
    navAddressBook: 'Ünvan kitabı',
    navHistory: 'Sessiya tarixçəsi',
    navSettings: 'Parametrlər',
    guest: 'Hesabsız',
    guestHint: 'Şirkət cihazlarını görmək üçün daxil olun',
    signedInRole: 'Şirkət hesabı',
    serverOnline: 'Server onlayndır',
    serverConnecting: 'Serverə qoşulur',
    serverOffline: 'Serverlə əlaqə yoxdur',
    serviceStopped: 'Xidmət dayandırılıb',
    startService: 'Xidməti başlat',
    thisComputer: 'Bu kompüter',
    yourId: 'Sizin ID',
    copyId: 'ID-ni kopyala',
    copied: 'Kopyalandı',
    oneTimePassword: 'Birdəfəlik parol',
    newPassword: 'Yeni parol',
    show: 'Göstər',
    hide: 'Gizlət',
    shareHint: 'ID və parolu yalnız etibar etdiyiniz texnikə verin. Parol hər sessiyadan sonra dəyişir.',
    passwordOff: 'Birdəfəlik parolla giriş parametrlərdə söndürülüb.',
    connectTo: 'Cihaza qoşulun',
    remoteId: 'Uzaq cihazın ID-si',
    paste: 'Yapışdır',
    idHint: '9 rəqəmli ID. Boşluqlar avtomatik qoyulur.',
    idHintFull: 'ID tamdır. Qoşula bilərsiniz.',
    connect: 'Qoşul',
    transferFiles: 'Fayl ötür',
    recent: 'Son cihazlar',
    allAddressBook: 'Bütün ünvan kitabı',
    noRecent: 'Qoşulduğunuz cihazlar burada görünəcək.',
    online: 'Onlayn',
    offline: 'Oflayn',
    inSession: 'Sessiya gedir',
    incomingTitle: 'Kompüterinizə qoşulmaq istəyirlər',
    fromComputer: '{id} kompüterindən qoşulur',
    fileTransferOnly: 'Yalnız fayl ötürmə',
    scamWarnTitle: 'Girişi yalnız özünüz çağırdığınız şəxsə verin.',
    scamWarnBody: 'Banklar, polis və dövlət qurumları heç vaxt kompüterinizə qoşulmağı xahiş etmir.',
    whatToAllow: 'Nəyə icazə verilsin',
    required_: 'məcburi',
    permScreen: 'Ekranı görmək',
    permScreenNote: 'Bunsuz qoşulmaq mümkün deyil',
    permControl: 'Siçan və klaviaturanı idarə etmək',
    permClipboard: 'Ümumi mübadilə buferi',
    permFiles: 'Fayl ötürmək',
    permFilesNote: 'Hər ötürməni jurnalda görəcəksiniz',
    permRestart: 'Kompüteri yenidən başlatmaq',
    permRestartNote: 'Texnik yenidən başladıqdan sonra özü qoşula biləcək',
    permAudio: 'Səsi ötürmək',
    shortScreen: 'ekran',
    shortControl: 'idarəetmə',
    shortClipboard: 'bufer',
    shortFiles: 'fayllar',
    shortRestart: 'yenidən başlatma',
    shortAudio: 'səs',
    reject: 'Rədd et',
    allow: 'İcazə ver',
    waiting: 'Qoşulma gözlənilir',
    sessionActive: 'Sessiya gedir',
    sessionPaused: 'İdarəetmə dayandırılıb',
    chat: 'Çat',
    takeControl: 'İdarəni geri al',
    returnControl: 'İdarəni qaytar',
    end: 'Bitir',
    whatsHappening: 'Nə baş verir',
    allowedNow: 'Nəyə icazə verilib',
    evConnected: '{name} qoşuldu. İcazə verilib: {perms}.',
    evPermOn: 'İcazə verdiniz: {perm}.',
    evPermOff: 'Söndürdünüz: {perm}.',
    evPaused: 'İdarəni geri aldınız.',
    evResumed: 'İdarəni qaytardınız.',
    sessionEnded: 'Sessiya bitdi',
    close: 'Bağla',
    sessionTime: 'Sessiyanın müddəti',
    modeLabel: 'Rejim',
    modeControl: 'İdarə',
    modeView: 'Baxış',
    files: 'Fayllar',
    endSession: 'Sessiyanı bitir',
    more: 'Daha çox',
    direct: 'birbaşa',
    relay: 'server vasitəsilə',
    settings: 'Parametrlər',
    tabGeneral: 'Ümumi',
    tabSecurity: 'Təhlükəsizlik',
    tabNetwork: 'Şəbəkə',
    tabAccount: 'Hesab',
    tabAbout: 'Proqram haqqında',
    language: 'Dil',
    langSystem: 'Sistemdəki kimi',
    appearance: 'Görünüş',
    themeSystem: 'Sistemdəki kimi',
    themeLight: 'Açıq',
    themeDark: 'Tünd',
    updates: 'Yeniləmələr',
    versionLatest: 'Versiya {v}. Yeniləmələr avtomatik yoxlanılır.',
    versionAvailable: 'Yeni versiya mövcuddur.',
    check: 'Yoxla',
    update: 'Yenilə',
    unattended: 'Təsdiqsiz qoşulma',
    unattendedHint: 'Serverlər və yanında heç kim olmayan kompüterlər üçün. Daimi parolla.',
    changePassword: 'Parolu dəyiş',
    setPassword: 'Parol təyin et',
    whoCanConnect: 'Kim qoşula bilər',
    whoCompany: 'Yalnız şirkətin texnikləri',
    whoCompanyHint: 'Şirkət hesabı ilə qoşulma. Kompüter şirkətə bağlandıqdan sonra əlçatan olacaq.',
    whoAnyone: 'ID və parolu olan hər kəs',
    whoAnyoneHint: 'Daha risklidir: parolu telefonla aldadıb ala bilərlər.',
    defaultPerms: 'Defolt icazələr',
    defaultPermsHint: 'Kompüter arxasındakı şəxs bu seçimləri sorğuda görür və onları söndürə bilər.',
    serversLocked: 'Serverlər Neo Desk quraşdırmasında təyin olunub. Proqramın başqasının serverinə yönləndirilməməsi üçün onları burada dəyişmək olmaz.',
    idServer: 'ID serveri',
    relayServer: 'Relay serveri',
    apiServer: 'API serveri',
    serverKey: 'Server açarı',
    builtIn: 'daxili',
    proxy: 'Proksi',
    proxyNone: 'Proksisiz',
    configure: 'Tənzimlə',
    serverStatusOk: 'Serverlə əlaqə var',
    notSignedIn: 'Hesaba daxil olmamısınız',
    accountWhy: 'Şirkət hesabı ümumi ünvan kitabı, sessiya tarixçəsi və müştərilər üçün hesabatlar verir.',
    signIn: 'Daxil ol',
    signOut: 'Hesabdan çıx',
    email: 'E-poçt',
    company: 'Şirkət',
    role: 'Rol',
    buildFor: '{platform} üçün quraşdırma',
    aboutText: 'Neo Desk açıq mənbəli RustDesk layihəsinə əsaslanır və GNU AGPL-3.0 lisenziyası ilə yayılır. Bu versiyanın mənbə kodu açıqdır.',
    sourceCode: 'Mənbə kodu',
    licenses: 'Komponent lisenziyaları',
    privacy: 'Məxfilik',
  );
}
