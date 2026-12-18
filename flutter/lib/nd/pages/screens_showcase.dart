import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';
import 'address_book_screen.dart';
import 'connection_screen.dart';
import 'file_incoming.dart';
import 'file_offer.dart';
import 'first_run_screen.dart';
import 'history_screen.dart';
import 'login_screen.dart';
import 'main_screen.dart';
import 'mobile_active_screen.dart';
import 'mobile_address_book_screen.dart';
import 'mobile_consent_screen.dart';
import 'mobile_files_screen.dart';
import 'mobile_history_screen.dart';
import 'mobile_lock_screen.dart';
import 'mobile_main_screen.dart';
import 'mobile_session_screen.dart';
import 'mobile_settings_screen.dart';
import 'mobile_share_screen.dart';
import 'mobile_shell.dart';
import 'session_bar.dart';
import 'settings_screen.dart';

/// Desktop screens with sample data, each in its design frame, for checking
/// against the canvases in both themes.
enum NdScreenSample {
  main,
  incoming,
  controlled,
  ended,
  session,
  settings,
  signIn,
  signInCode,
  addressBook,
  firstRun1,
  firstRun2,
  firstRun3,
  history,
  historyIn,
  phoneMain,
  phoneAddressBook,
  phoneAddDevice,
  phoneHistory,
  phoneShareOff,
  phoneShareOn,
  phoneConsent,
  phoneActive,
  phoneActiveLog,
  phoneEnded,
  phoneSession,
  phoneSessionChat,
  phoneFiles,
  phoneFilesQueue,
  phoneSettings,
  phoneSettingsOut,
  phoneActiveFile,
  phoneOfferAsk,
  phoneOfferLoad,
  phoneOfferDone,
  phoneInAsk,
  phoneInApp,
  phoneInLoad,
  phoneInDone,
  phoneInDeclined,
  phoneInAppDone,
  pcInAsk,
  pcInDone,
  pcSendFile,
  phoneLock,
  pcOfferAsk,
  pcOfferLoad,
  pcOfferDone,
  settingsMspSecurity,
  settingsMspNetwork,
}

String ndScreenSampleTitle(NdScreenSample s) => switch (s) {
      NdScreenSample.main => 'Главная',
      NdScreenSample.incoming => 'Запрос',
      NdScreenSample.controlled => 'Идёт сессия',
      NdScreenSample.ended => 'Сессия закончена',
      NdScreenSample.session => 'Окно техника',
      NdScreenSample.settings => 'Настройки',
      NdScreenSample.signIn => 'Вход',
      NdScreenSample.signInCode => 'Вход: код',
      NdScreenSample.addressBook => 'Адресная книга',
      NdScreenSample.firstRun1 => 'Первый запуск 1',
      NdScreenSample.firstRun2 => 'Первый запуск 2',
      NdScreenSample.firstRun3 => 'Первый запуск 3',
      NdScreenSample.history => 'История',
      NdScreenSample.historyIn => 'История: к компьютеру',
      NdScreenSample.phoneMain => 'Телефон: главная',
      NdScreenSample.phoneAddressBook => 'Телефон: книга',
      NdScreenSample.phoneAddDevice => 'Телефон: новое устройство',
      NdScreenSample.phoneHistory => 'Телефон: история',
      NdScreenSample.phoneShareOff => 'Телефон: доступ выключен',
      NdScreenSample.phoneShareOn => 'Телефон: ждём подключения',
      NdScreenSample.phoneConsent => 'Телефон: запрос',
      NdScreenSample.phoneActive => 'Телефон: идёт сессия',
      NdScreenSample.phoneActiveLog => 'Телефон: что происходит',
      NdScreenSample.phoneEnded => 'Телефон: сессия закончена',
      NdScreenSample.phoneSession => 'Телефон: окно техника',
      NdScreenSample.phoneSessionChat => 'Телефон: чат техника',
      NdScreenSample.phoneFiles => 'Телефон: файлы',
      NdScreenSample.phoneFilesQueue => 'Телефон: передачи',
      NdScreenSample.phoneSettings => 'Телефон: настройки',
      NdScreenSample.phoneSettingsOut => 'Телефон: настройки без входа',
      NdScreenSample.phoneActiveFile => 'Телефон: файл технику',
      NdScreenSample.phoneOfferAsk => 'Техник: клиент отправляет файл',
      NdScreenSample.phoneOfferLoad => 'Техник: получаем файл',
      NdScreenSample.phoneOfferDone => 'Техник: файл сохранён',
      NdScreenSample.phoneInAsk => 'Телефон: техник шлёт файл',
      NdScreenSample.phoneInApp => 'Телефон: техник шлёт приложение',
      NdScreenSample.phoneInLoad => 'Телефон: получаем файл',
      NdScreenSample.phoneInDone => 'Телефон: файл получен',
      NdScreenSample.phoneInDeclined => 'Телефон: файл не принят',
      NdScreenSample.phoneInAppDone => 'Телефон: приложение получено',
      NdScreenSample.pcInAsk => 'Компьютер: техник шлёт файл',
      NdScreenSample.pcInDone => 'Компьютер: файл получен',
      NdScreenSample.pcSendFile => 'Компьютер: файл технику',
      NdScreenSample.phoneLock => 'Телефон: заблокировано',
      NdScreenSample.pcOfferAsk => 'Техник на компьютере: клиент отправляет файл',
      NdScreenSample.pcOfferLoad => 'Техник на компьютере: файл загружается',
      NdScreenSample.pcOfferDone => 'Техник на компьютере: файл сохранён',
      NdScreenSample.settingsMspSecurity => 'Настройки MSP: безопасность',
      NdScreenSample.settingsMspNetwork => 'Настройки MSP: сеть',
    };

Size ndScreenSampleSize(NdScreenSample s) => switch (s) {
      NdScreenSample.incoming ||
      NdScreenSample.controlled ||
      NdScreenSample.ended ||
      NdScreenSample.pcInAsk ||
      NdScreenSample.pcInDone ||
      NdScreenSample.pcSendFile =>
        const Size(420, 640),
      NdScreenSample.session => const Size(1200, 300),
      NdScreenSample.phoneMain ||
      NdScreenSample.phoneAddressBook ||
      NdScreenSample.phoneAddDevice ||
      NdScreenSample.phoneHistory ||
      NdScreenSample.phoneShareOff ||
      NdScreenSample.phoneShareOn ||
      NdScreenSample.phoneConsent ||
      NdScreenSample.phoneActive ||
      NdScreenSample.phoneActiveLog ||
      NdScreenSample.phoneEnded ||
      NdScreenSample.phoneSession ||
      NdScreenSample.phoneSessionChat ||
      NdScreenSample.phoneFiles ||
      NdScreenSample.phoneFilesQueue ||
      NdScreenSample.phoneSettings ||
      NdScreenSample.phoneSettingsOut ||
      NdScreenSample.phoneActiveFile ||
      NdScreenSample.phoneOfferAsk ||
      NdScreenSample.phoneOfferLoad ||
      NdScreenSample.phoneOfferDone ||
      NdScreenSample.phoneInAsk ||
      NdScreenSample.phoneInApp ||
      NdScreenSample.phoneInLoad ||
      NdScreenSample.phoneInDone ||
      NdScreenSample.phoneInDeclined ||
      NdScreenSample.phoneInAppDone ||
      NdScreenSample.phoneLock =>
        const Size(390, 844),
      _ => const Size(1200, 760),
    };

class NdScreenSampleView extends StatefulWidget {
  const NdScreenSampleView({super.key, required this.sample});
  final NdScreenSample sample;

  @override
  State<NdScreenSampleView> createState() => _NdScreenSampleViewState();
}

class _NdScreenSampleViewState extends State<NdScreenSampleView> {
  final _id = TextEditingController(text: '1 615 204 398');
  var _perms = [true, true, true, false, false, false];
  bool _paused = false;
  bool _viewOnly = false;
  bool _more = false;
  NdSettingsTab _tab = NdSettingsTab.security;
  ThemeMode _theme = ThemeMode.system;
  bool _unattended = true;
  final Map<NdPerm, bool> _defaults = {
    NdPerm.control: true,
    NdPerm.files: true,
    NdPerm.clipboard: true,
  };
  final _since = DateTime.now().subtract(const Duration(minutes: 12, seconds: 4));
  final _login = TextEditingController(text: 'anna@techservice.pro');
  final _password = TextEditingController();
  final _code = TextEditingController(text: '482 9');
  final _query = TextEditingController();
  NdAbSource _source = NdAbSource.book;
  String? _group;
  bool _startMenu = true;
  bool _desktopIcon = true;
  bool _printer = false;
  NdHistDir? _histDir;
  NdHistPeriod _histPeriod = NdHistPeriod.last7;
  String? _histPick;
  final _histQuery = TextEditingController();
  final _histNote = TextEditingController();
  NdNoteState _histNoteState = NdNoteState.idle;
  final Map<String, String> _histNotes = {};
  final _phoneId = TextEditingController(text: '16 152 043');
  NdMobileDevicesTab _phoneTab = NdMobileDevicesTab.recent;
  bool _phoneEditing = false;
  List<String> _phoneFavs = ['1615204398', '1106932474', '1742318590'];
  final _abQuery = TextEditingController();
  NdMobileAbFilter _abFilter = NdMobileAbFilter.all;
  String? _abOpen = '1106932474';
  final _abNewId = TextEditingController(text: '1 557 302 841');
  final _abNewName = TextEditingController(text: 'Склад-ПК');
  String? _abNewClient = 'Альфа-Строй';
  bool _shareOn = true;
  bool _cControl = true;
  bool _cFiles = false;
  bool _aControl = true;
  final _aSince = DateTime.now().subtract(const Duration(minutes: 4, seconds: 12));
  final _aInput = TextEditingController();
  List<NdChatLine> _aChat = const [
    NdChatLine(mine: false, text: 'Здравствуйте! Вижу ваш экран. Откройте, пожалуйста, настройки почты.', time: '14:29'),
    NdChatLine(mine: true, text: 'Открыла', time: '14:30'),
  ];
  NdHistDir _phoneHistDir = NdHistDir.outgoing;
  String? _phoneHistOpen = 's1';

  static const _org = NdOrgInfo(
    name: 'ТехСервис',
    legalName: 'ООО «ТехСервис»',
    verified: true,
    contacts: '+994 12 000 00 00 · help@techservice.pro',
  );

  static const _devices = [
    NdAbDevice(id: '1615204398', name: 'Бухгалтерия-02', client: 'Альфа-Строй', system: 'Windows 11', status: NdStatus.online, favorite: true),
    NdAbDevice(id: '1377120845', name: 'Ресепшен ноутбук', client: 'Медцентр «Здоровье»', system: 'Windows 10', status: NdStatus.online),
    NdAbDevice(id: '1904551263', name: 'Склад-ПК', client: 'Альфа-Строй', system: 'Windows 10', status: NdStatus.offline),
    NdAbDevice(id: '1218664019', name: 'Директор MacBook', client: 'Альфа-Строй', system: 'macOS 15', status: NdStatus.online),
    NdAbDevice(id: '1530087712', name: 'Регистратура-1', client: 'Медцентр «Здоровье»', system: 'Windows 11', status: NdStatus.online),
    NdAbDevice(id: '1106932474', name: 'Сервер 1С', client: 'Альфа-Строй', system: 'Windows Server 2022', status: NdStatus.online),
    NdAbDevice(id: '1742318590', name: 'Касса-3', client: 'Кофейня «Зерно»', system: 'Ubuntu 24.04', status: NdStatus.offline),
  ];

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    _code.dispose();
    _query.dispose();
    _histQuery.dispose();
    _phoneId.dispose();
    _aInput.dispose();
    _abQuery.dispose();
    _abNewId.dispose();
    _abNewName.dispose();
    _histNote.dispose();
    _id.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return switch (widget.sample) {
      NdScreenSample.main => _main(),
      NdScreenSample.incoming => _connection(NdConnState.incoming),
      NdScreenSample.controlled => _connection(NdConnState.active),
      NdScreenSample.ended => _connection(NdConnState.ended),
      NdScreenSample.session => _session(),
      NdScreenSample.settings => _shell(3, _settings()),
      NdScreenSample.settingsMspSecurity => _shell(3, _settings(msp: NdSettingsTab.security)),
      NdScreenSample.settingsMspNetwork => _shell(3, _settings(msp: NdSettingsTab.network)),
      NdScreenSample.signIn => _signIn(NdSignInStep.credentials),
      NdScreenSample.signInCode => _signIn(NdSignInStep.code),
      NdScreenSample.addressBook => _shell(1, _addressBook()),
      NdScreenSample.firstRun1 => _firstRun(1),
      NdScreenSample.firstRun2 => _firstRun(2),
      NdScreenSample.firstRun3 => _firstRun(3),
      NdScreenSample.history => _shell(2, _history(NdHistDir.outgoing)),
      NdScreenSample.historyIn => _shell(2, _history(NdHistDir.incoming)),
      NdScreenSample.phoneMain => _phone(_phoneMain(), nav: 0),
      NdScreenSample.phoneAddressBook => _phone(_phoneAb()),
      NdScreenSample.phoneAddDevice => _phone(Stack(children: [
          _phoneAb(),
          Positioned.fill(child: ColoredBox(color: Colors.black.withAlpha(0x66))),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: NdMobileAddDeviceSheet(
              id: _abNewId,
              name: _abNewName,
              clients: const ['Альфа-Строй', 'Медцентр «Здоровье»', 'Кофейня «Зерно»'],
              client: _abNewClient,
              onClient: (v) => setState(() => _abNewClient = v),
              onAdd: () {},
              onCancel: () {},
            ),
          ),
        ])),
      NdScreenSample.phoneHistory => _phone(_phoneHistory()),
      NdScreenSample.phoneShareOff => _phone(_phoneShare(false), nav: 1),
      NdScreenSample.phoneShareOn => _phone(_phoneShare(true), nav: 1),
      NdScreenSample.phoneConsent => _phone(NdMobileConsentView(
          name: 'Эльчин Мамедов',
          org: 'техник ТехСервис',
          peerId: '1615204398',
          control: _cControl,
          files: _cFiles,
          onControl: (v) => setState(() => _cControl = v),
          onFiles: (v) => setState(() => _cFiles = v),
          onAllow: () {},
          onDecline: () {},
          secondsLeft: 47,
          onClose: () {},
        )),
      NdScreenSample.phoneActive || NdScreenSample.phoneActiveLog || NdScreenSample.phoneActiveFile =>
        _phone(NdMobileActiveView(
          name: 'Эльчин Мамедов',
          control: _aControl,
          since: _aSince,
          tab: widget.sample == NdScreenSample.phoneActiveLog ? NdActiveTab.log : NdActiveTab.chat,
          onTab: (_) {},
          messages: _aChat,
          chatController: _aInput,
          onSend: () => setState(() {
            if (_aInput.text.trim().isEmpty) return;
            _aChat = [..._aChat, NdChatLine(mine: true, text: _aInput.text.trim(), time: '14:32')];
            _aInput.clear();
          }),
          events: const [
            NdEvent(time: '14:28', text: 'Эльчин Мамедов подключился. Разрешено: экран, касания'),
            NdEvent(time: '14:30', text: 'Вы забрали управление. Эльчин Мамедов только смотрит'),
            NdEvent(time: '14:31', text: 'Вы вернули управление'),
          ],
          onToggleControl: () => setState(() => _aControl = !_aControl),
          onStop: () {},
          onSendFile: () {},
          outgoing: widget.sample == NdScreenSample.phoneActiveFile
              ? const NdOutgoingFile(name: 'Акт сверки ноябрь.xlsx', stage: NdSendStage.running, progress: 0.58)
              : null,
          onHideOutgoing: () {},
        )),
      NdScreenSample.phoneOfferAsk => _offer(NdOfferStage.ask),
      NdScreenSample.phoneOfferLoad => _offer(NdOfferStage.loading),
      NdScreenSample.phoneOfferDone => _offer(NdOfferStage.done),
      NdScreenSample.phoneInAsk => _incoming(NdIncomingStage.ask),
      NdScreenSample.phoneInApp => _incoming(NdIncomingStage.ask, app: true),
      NdScreenSample.phoneInLoad => _incoming(NdIncomingStage.loading),
      NdScreenSample.phoneInDone => _incoming(NdIncomingStage.done),
      NdScreenSample.phoneInDeclined => _incoming(NdIncomingStage.declined),
      NdScreenSample.phoneInAppDone => _incoming(NdIncomingStage.done, app: true),
      NdScreenSample.pcInAsk => _pcIncoming(NdIncomingStage.ask),
      NdScreenSample.pcInDone => _pcIncoming(NdIncomingStage.done),
      NdScreenSample.pcSendFile => _connection(NdConnState.active, file: true),
      NdScreenSample.phoneLock => _phone(NdMobileLockView(onUnlock: () {})),
      NdScreenSample.pcOfferAsk => _offer(NdOfferStage.ask, desktop: true),
      NdScreenSample.pcOfferLoad => _offer(NdOfferStage.loading, desktop: true),
      NdScreenSample.pcOfferDone => _offer(NdOfferStage.done, desktop: true),
      NdScreenSample.phoneEnded =>
        _phone(NdMobileEndedView(summary: '4 мин 12 с', onDone: () {})),
      NdScreenSample.phoneSession => _phoneSession(),
      NdScreenSample.phoneSessionChat => _phoneSession(chat: true),
      NdScreenSample.phoneFiles => _phoneFiles(NdFilesTab.pc),
      NdScreenSample.phoneFilesQueue => _phoneFiles(NdFilesTab.queue),
      NdScreenSample.phoneSettings => _phoneSettings(true),
      NdScreenSample.phoneSettingsOut => _phoneSettings(false),
    };
  }

  bool _ssoWaiting = true;

  Widget _signIn(NdSignInStep step) {
    return Center(
      child: NdSignInView(
        step: step,
        login: _login,
        password: _password,
        onSubmit: () {},
        sso: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          NdSsoButton(
            provider: 'Microsoft',
            mark: const Icon(Icons.window_rounded, size: 18, color: Color(0xFF00A4EF)),
            busy: _ssoWaiting,
            onPressed: () => setState(() => _ssoWaiting = !_ssoWaiting),
          ),
          if (_ssoWaiting) NdSsoStatus(waiting: true, url: 'https://login.microsoftonline.com/…', onCopy: () {}),
          const SizedBox(height: 8),
          NdSsoButton(
            provider: 'Google',
            mark: const Icon(Icons.g_mobiledata_rounded, size: 20, color: Color(0xFF4285F4)),
            onPressed: () {},
          ),
        ]),
        code: _code,
        onConfirm: (_) {},
        onOtherAccount: () {},
        onSkip: () {},
      ),
    );
  }

  Widget _addressBook() {
    const clients = ['Альфа-Строй', 'Медцентр «Здоровье»', 'Кофейня «Зерно»'];
    final rows = _group == null ? _devices : _devices.where((d) => d.client == _group).toList();
    return NdAddressBookView(
      sources: const [NdAbSource.book, NdAbSource.recent, NdAbSource.favorites, NdAbSource.lan],
      source: _source,
      onSource: (v) => setState(() => _source = v),
      books: const [MapEntry('my', 'Моя книга'), MapEntry('team', 'Общая для команды ТехСервис')],
      book: 'team',
      onBook: (_) {},
      groups: [for (final c in clients) NdAbGroup(c, _devices.where((d) => d.client == c).length)],
      allCount: _devices.length,
      group: _group,
      onGroup: (g) => setState(() => _group = g),
      query: _query,
      devices: _source == NdAbSource.book ? rows : const [],
      onAdd: () {},
      onRefresh: () {},
      onConnect: (_) {},
      onFiles: (_) {},
      onFavorite: (_, __) {},
      onRemove: (_) {},
    );
  }

  Widget _firstRun(int step) {
    return NdFirstRunView(
      step: step,
      org: _org,
      onNext: () {},
      onBack: () {},
      startMenu: _startMenu,
      onStartMenu: (v) => setState(() => _startMenu = v),
      desktopIcon: _desktopIcon,
      onDesktopIcon: (v) => setState(() => _desktopIcon = v),
      printer: _printer,
      onPrinter: (v) => setState(() => _printer = v),
      installPath: r'C:\Program Files\NeoDesk',
      onChangePath: () {},
      onInstall: () {},
      onRunWithout: () {},
      onAgreement: () {},
      myId: '1615204398',
      onClose: () {},
    );
  }


  static final _histNow = DateTime(2026, 12, 2, 11, 5);

  static List<NdHistSession> _histSamples() {
    final n = _histNow;
    DateTime at(int daysAgo, int h, int m) => DateTime(n.year, n.month, n.day - daysAgo, h, m);
    NdHistEvent ev(DateTime t, String text) => NdHistEvent(t, text);
    final s1 = at(0, 10, 12), s2 = at(0, 9, 5), s3 = at(1, 16, 40), s4 = at(3, 14, 2), s5 = at(4, 11, 30);
    final i1 = at(5, 18, 10), i2 = at(18, 9, 44);
    return [
      NdHistSession(key: 's0', dir: NdHistDir.outgoing, start: at(0, 10, 58), live: true, peerId: '1106932474', device: 'Сервер 1С', who: 'Альфа-Строй', direct: true,
          events: [ev(at(0, 10, 58), 'Подключение установлено')]),
      NdHistSession(key: 's1', dir: NdHistDir.outgoing, start: s1, end: s1.add(const Duration(minutes: 35)), peerId: '1615204398', device: 'Бухгалтерия · Ольга', who: 'Альфа-Строй', direct: true,
          note: 'Настроила рабочую почту в Outlook, перенесла подпись.',
          events: [ev(s1, 'Подключение установлено'), ev(s1.add(const Duration(minutes: 19)), 'Перезапуск Outlook'), ev(s1.add(const Duration(minutes: 35)), 'Сессия завершена')]),
      NdHistSession(key: 's2', dir: NdHistDir.outgoing, start: s2, end: s2.add(const Duration(minutes: 72)), peerId: '1482913077', device: 'Сервер 1С · Альфа-Строй', who: 'Альфа-Строй', direct: false,
          events: [ev(s2, 'Подключение установлено'), ev(s2.add(const Duration(minutes: 72)), 'Сессия завершена')]),
      NdHistSession(key: 's3', dir: NdHistDir.outgoing, start: s3, end: s3.add(const Duration(minutes: 12)), peerId: '1730118562', device: 'Регистратура, ПК 2', who: 'Медцентр «Здоровье»', kind: NdHistKind.viewOnly, direct: true,
          note: 'Показала, как сменить принтер по умолчанию.',
          events: [ev(s3, 'Подключение установлено'), ev(s3, 'Включён режим «только просмотр»'), ev(s3.add(const Duration(minutes: 12)), 'Сессия завершена')]),
      NdHistSession(key: 's4', dir: NdHistDir.outgoing, start: s4, end: s4.add(const Duration(minutes: 48)), peerId: '1209774315', device: 'Касса · Кофейня «Зерно»', who: 'Кофейня «Зерно»', kind: NdHistKind.files,
          note: 'Переустановила драйвер чекового принтера.',
          events: [ev(s4, 'Подключение установлено'), ev(s4.add(const Duration(minutes: 48)), 'Сессия завершена')]),
      NdHistSession(key: 's5', dir: NdHistDir.outgoing, start: s5, end: s5.add(const Duration(minutes: 6)), peerId: '1391640228', device: 'Ноутбук директора', who: 'Альфа-Строй', declined: true,
          events: [ev(s5, 'Запрос на подключение'), ev(s5.add(const Duration(minutes: 6)), 'Пользователь отклонил запрос')]),
      NdHistSession(key: 'i1', dir: NdHistDir.incoming, start: i1, end: i1.add(const Duration(minutes: 20)), peerId: '1120557903', device: 'Руслан Алиев', who: 'ТехСервис · администратор',
          events: [ev(i1, 'Руслан Алиев подключился: экран, управление'), ev(i1.add(const Duration(minutes: 20)), 'Сессия завершена')]),
      NdHistSession(key: 'i2', dir: NdHistDir.incoming, start: i2, end: i2.add(const Duration(minutes: 8)), peerId: '1120557903', device: 'Руслан Алиев', who: 'ТехСервис · администратор', kind: NdHistKind.viewOnly,
          events: [ev(i2, 'Руслан Алиев подключился: экран'), ev(i2.add(const Duration(minutes: 8)), 'Сессия завершена')]),
      NdHistSession(key: 'i3', dir: NdHistDir.incoming, start: at(2, 20, 41), peerId: '1993104227', device: 'Неизвестный', declined: true,
          events: [ev(at(2, 20, 41), 'Запрос на подключение от Неизвестный'), ev(at(2, 20, 41), 'Вы отклонили запрос')]),
    ];
  }

  Widget _history(NdHistDir initial) {
    final dir = _histDir ?? initial;
    final all = [
      for (final s in _histSamples())
        _histNotes.containsKey(s.key)
            ? NdHistSession(key: s.key, dir: s.dir, start: s.start, end: s.end, live: s.live, peerId: s.peerId, device: s.device, who: s.who, kind: s.kind, direct: s.direct, declined: s.declined, note: _histNotes[s.key]!, events: s.events)
            : s,
    ];
    final rows = ndFilterHistory(all, dir: dir, period: _histPeriod, now: _histNow, query: _histQuery.text);
    final pick = rows.where((r) => r.key == _histPick).firstOrNull ?? rows.firstOrNull;
    void select(String key) {
      final s = all.firstWhere((x) => x.key == key);
      setState(() {
        _histPick = key;
        _histNote.text = s.note;
        _histNoteState = NdNoteState.idle;
      });
    }

    if (pick != null && _histPick == null) {
      _histPick = pick.key;
      _histNote.text = pick.note;
    }
    return NdHistoryView(
      sessions: all,
      dir: dir,
      onDir: (d) => setState(() {
        _histDir = d;
        _histPick = null;
      }),
      period: _histPeriod,
      onPeriod: (p) => setState(() => _histPeriod = p),
      query: _histQuery,
      now: _histNow,
      selected: _histPick,
      onSelect: select,
      note: _histNote,
      noteState: _histNoteState,
      onSaveNote: () => setState(() {
        if (_histPick != null) _histNotes[_histPick!] = _histNote.text.trim();
        _histNoteState = NdNoteState.saved;
      }),
      onReconnect: (_) {},
      orgName: 'ТехСервис',
    );
  }

  Widget _incoming(NdIncomingStage stage, {bool app = false}) => _phone(NdIncomingFileView(
        person: 'Эльчин Мамедов',
        name: app ? 'techservice-mdm.apk' : 'Настройка почты.pdf',
        size: app ? '14,6 МБ' : '220 КБ',
        folder: 'NeoDesk',
        stage: stage,
        progress: 0.64,
        progressText: '140 из 220 КБ',
        onAccept: () {},
        onDecline: () {},
        onCancel: () {},
        onClose: () {},
        onOpen: app ? null : () {},
      ));

  Widget _pcIncoming(NdIncomingStage stage) => NdIncomingFileView(
        person: 'Эльчин Мамедов',
        name: 'NeoAgent-Setup.exe',
        size: '8,2 МБ',
        folder: 'Downloads',
        stage: stage,
        desktop: true,
        onAccept: () {},
        onDecline: () {},
        onClose: () {},
        onOpen: () {},
        openLabel: NdL.mo.offerOpenFolder,
      );

  Widget _offer(NdOfferStage stage, {bool desktop = false}) {
    final c = NdColors.of(context);
    return ColoredBox(
      color: c.scrim,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: NdFileOfferCard(
            person: 'Ольга',
            fileName: 'Акт сверки ноябрь.xlsx',
            size: '86 КБ',
            device: 'Бухгалтерия · Ольга',
            stage: stage,
            progress: 0.58,
            savedTo: desktop ? 'Сохранён в папку «Downloads»' : 'Сохранён в папку «Download»',
            onAccept: () {},
            onDecline: () {},
            onCancel: () {},
            onClose: () {},
            onOpenFolder: () {},
          ),
        ),
      ),
    );
  }

  Widget _phone(Widget child, {int? nav}) {
    final mo = NdL.mo;
    final c = NdColors.of(context);
    return ColoredBox(
      color: c.surface,
      child: Column(children: [
        const SizedBox(height: 40),
        Expanded(child: child),
        if (nav != null)
          NdBottomNav(
            items: [
              NdBottomItem(icon: Icons.desktop_windows_outlined, label: mo.navConnect),
              NdBottomItem(icon: Icons.smartphone, label: mo.navMyScreen),
              NdBottomItem(icon: Icons.tune, label: mo.navSettings),
            ],
            selected: nav,
            onSelected: (_) {},
          ),
      ]),
    );
  }


  NdFilesTab? _fTab;
  String _fDir = 'Документы';
  final Set<String> _fSel = {'Подпись_2026.htm'};
  String? _fFolder = 'NeoDesk';

  static const _fTree = {
    'Документы': [
      NdFileRow(name: 'Outlook', meta: 'сегодня, 14:09', folder: true),
      NdFileRow(name: 'Отчёты', meta: '30.11.2026', folder: true),
      NdFileRow(name: 'Подпись_2026.htm', meta: '4 КБ · сегодня, 14:08', folder: false),
      NdFileRow(name: 'Акт сверки ноябрь.xlsx', meta: '86 КБ · вчера', folder: false),
      NdFileRow(name: 'Ошибка 1С.png', meta: '1,2 МБ · сегодня, 13:55', folder: false),
      NdFileRow(name: 'Договор_АльфаСтрой_подписанный_окончательный.pdf', meta: '640 КБ · 20.11.2026', folder: false),
    ],
    'Outlook': [
      NdFileRow(name: 'outlook.log', meta: '2,4 МБ · сегодня, 14:09', folder: false),
      NdFileRow(name: 'Настройки профиля.txt', meta: '2 КБ · сегодня, 14:05', folder: false),
      NdFileRow(name: 'backup.pst', meta: '1,8 ГБ · 01.11.2026', folder: false),
    ],
    'Отчёты': <NdFileRow>[],
  };

  Widget _phoneFiles(NdFilesTab initial) {
    final tab = _fTab ?? initial;
    final rows = [
      for (final r in _fTree[_fDir]!)
        NdFileRow(name: r.name, meta: r.meta, folder: r.folder, selected: _fSel.contains(r.name)),
    ];
    final path = ['C:', 'Пользователи', 'Ольга', 'Документы', if (_fDir != 'Документы') _fDir];
    final view = NdMobileFilesView(
      peer: 'Бухгалтерия · Ольга',
      tab: tab,
      onTab: (t) => setState(() => _fTab = t),
      crumbs: [
        for (var i = 0; i < path.length; i++)
          NdCrumb(path[i],
              onTap: i == path.length - 1 ? null : () => setState(() => _fDir = 'Документы')),
      ],
      entries: rows,
      onEntry: (i) => setState(() {
        final r = rows[i];
        if (r.folder) {
          _fDir = r.name;
        } else if (!_fSel.remove(r.name)) {
          _fSel.add(r.name);
        }
      }),
      onRefresh: () {},
      selected: _fSel.length,
      onDownload: () => setState(() {
        _fSel.clear();
        _fTab = NdFilesTab.queue;
      }),
      onClearSelection: () => setState(_fSel.clear),
      onUpload: () {},
      queue: const [
        NdTransferRow(name: 'printer-driver.exe', toPhone: false, meta: 'С телефона · 7 из 18 МБ · 2,1 МБ/с', state: NdTransferState.running, progress: 0.38),
        NdTransferRow(name: 'Инструкция.pdf', toPhone: false, meta: 'С телефона · 340 КБ · в очереди', state: NdTransferState.queued),
        NdTransferRow(name: 'Ошибка 1С.png', toPhone: true, meta: 'С компьютера · 1,2 МБ · готово', state: NdTransferState.done),
        NdTransferRow(name: 'backup.pst', toPhone: true, meta: 'С компьютера · не удалось: нет места', state: NdTransferState.failed),
      ],
      onCancel: (_) {},
      onClearDone: () {},
      saveFolder: _fFolder,
      onChangeFolder: () => setState(() => _fFolder = _fFolder == null ? 'NeoDesk' : null),
      onToScreen: () {},
      onClose: () {},
    );
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(padding: const EdgeInsets.only(top: 40, bottom: 16)),
      child: view,
    );
  }


  NdQuality? _pQuality = NdQuality.normal;
  bool _pAwake = true;
  bool _pBg = false;
  ThemeMode _pTheme = ThemeMode.system;

  bool _pLock = true;
  bool _pHide = true;
  bool _pCell = true;
  bool _pBubble = false;
  bool _pChatNotif = true;

  Widget _phoneSettings(bool signedIn) {
    return _phone(
      NdMobileSettingsView(
        accountName: signedIn ? 'Анна Котова' : null,
        accountSub: signedIn ? 'anna@techservice.pro' : null,
        onSignIn: () {},
        onSignOut: signedIn ? () {} : null,
        quality: _pQuality,
        onQuality: (q) => setState(() => _pQuality = q),
        awake: _pAwake,
        onAwake: (v) => setState(() => _pAwake = v),
        chatNotif: _pChatNotif,
        onChatNotif: (v) => setState(() => _pChatNotif = v),
        bubble: _pBubble,
        onBubble: (v) => setState(() => _pBubble = v),
        saveCellular: _pCell,
        onSaveCellular: (v) => setState(() => _pCell = v),
        lock: _pLock,
        onLock: (v) => setState(() => _pLock = v),
        hideRecents: _pHide,
        onHideRecents: (v) => setState(() => _pHide = v),
        permsGranted: 1,
        onPerms: () {},
        background: _pBg,
        onBackgroundFix: () => setState(() => _pBg = true),
        who: 'Только с вашего разрешения: каждый раз спросим вас.',
        whoLocked: signedIn,
        theme: _pTheme,
        onTheme: (t) => setState(() => _pTheme = t),
        language: 'Русский',
        onLanguage: () {},
        server: NdServerState.online,
        serverHost: 'rs.neomax.az',
        onServerChange: signedIn ? null : () {},
        version: '1.5.4',
        buildDate: '07.12.2026',
        onPrivacy: () {},
        onSource: () {},
        onLicenses: () {},
        onMore: () {},
      ),
      nav: 2,
    );
  }

  bool _sMouse = false;
  bool _sView = false;
  String? _sHint;

  Widget _phoneSession({bool chat = false}) {
    final c = NdColors.of(context);
    final control = !_sView;
    final screen = Stack(children: [
      Positioned.fill(
        child: Container(
          color: const Color(0xFF1E2733),
          alignment: Alignment.center,
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: Container(
              margin: const EdgeInsets.all(8),
              color: const Color(0xFFE9EEF5),
              alignment: Alignment.center,
              child: const Text('1С:Бухгалтерия', style: TextStyle(color: Color(0xFF56657A))),
            ),
          ),
        ),
      ),
      if (control)
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(decoration: BoxDecoration(border: Border.all(color: c.signal, width: 2))),
          ),
        ),
      if (!chat)
        Positioned(
          left: 12,
          right: 12,
          bottom: 12,
          child: NdMobileChatToast(name: 'Ольга', text: 'Мне можно пока работать в почте?', onTap: () {}),
        ),
    ]);
    return ColoredBox(
      color: c.surface,
      child: Column(children: [
        const SizedBox(height: 40),
        NdMobileSessionTopBar(
          name: 'Бухгалтерия · Ольга',
          control: control,
          latency: '18',
          direct: true,
          unread: chat ? 0 : 1,
          chatOpen: chat,
          onChat: () {},
          onFiles: () {},
          onEnd: () {},
        ),
        Expanded(
          child: chat
              ? Stack(children: [
                  Positioned.fill(child: screen),
                  Positioned.fill(child: ColoredBox(color: c.scrim)),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 520,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      child: NdMobileTechChat(
                        name: 'Ольга',
                        messages: const [
                          NdChatLine(mine: true, text: 'Здравствуйте, Ольга! Подключился, смотрю ошибку в 1С.', time: '10:46'),
                          NdChatLine(mine: false, text: 'Здравствуйте, жду', time: '10:46'),
                          NdChatLine(mine: false, text: 'Мне можно пока работать в почте?', time: '10:47'),
                        ],
                        controller: _aInput,
                        onSend: () {},
                        onQuick: (_) {},
                      ),
                    ),
                  ),
                ])
              : screen,
        ),
        if (!chat)
          NdMobileSessionToolbar(
            mouse: _sMouse,
            viewOnly: _sView,
            hint: _sHint,
            onMode: _sView
                ? null
                : () => setState(() {
                      _sMouse = !_sMouse;
                      _sHint = _sMouse ? NdL.mo.sessHintMouse : NdL.mo.sessHintTouch;
                    }),
            onKeyboard: _sView ? null : () {},
            onViewOnly: () => setState(() => _sView = !_sView),
            onCtrlAltDel: _sView ? null : () {},
            onDisplay: () {},
            onMore: () {},
            onHide: () {},
          ),
      ]),
    );
  }

  Widget _phoneShare(bool initialOn) {
    final on = widget.sample == NdScreenSample.phoneShareOn ? _shareOn : !_shareOn;
    final mo = NdL.mo;
    return NdMobileShareView(
      on: on,
      id: '1742318590',
      password: 'k7m4p2',
      onNewPassword: () {},
      onTurnOn: () => setState(() => _shareOn = !_shareOn),
      onTurnOff: () => setState(() => _shareOn = !_shareOn),
      org: 'ТехСервис',
      onShowRequest: on ? () {} : null,
      perms: [
        NdAndroidPerm(icon: Icons.screen_share_outlined, title: mo.permScreen, why: mo.permScreenWhy, granted: on),
        NdAndroidPerm(
            icon: Icons.touch_app_outlined,
            title: mo.permInput,
            why: mo.permInputWhy,
            granted: false,
            onFix: () {},
            fixLabel: mo.permOpen),
        NdAndroidPerm(icon: Icons.folder_outlined, title: mo.permFiles, why: mo.permFilesWhy, granted: true),
      ],
    );
  }

  Widget _phoneMain() {
    final favs = _phoneFavs.toSet();
    NdAbDevice dev(NdAbDevice d) => NdAbDevice(id: d.id, name: d.name, status: d.status, client: d.client, system: d.system, favorite: favs.contains(d.id));
    final recent = [for (final d in _devices.take(5)) dev(d)];
    final byId = {for (final d in _devices) d.id: dev(d)};
    return NdMobileMainView(
      idController: _phoneId,
      onConnect: (_) {},
      org: 'ТехСервис',
      tab: _phoneTab,
      onTab: (t) => setState(() {
        _phoneTab = t;
        _phoneEditing = false;
      }),
      recent: recent,
      favorites: [for (final id in _phoneFavs) if (byId[id] != null) byId[id]!],
      onOpen: (_) {},
      onFavorite: (id, on) => setState(() {
        if (on) {
          _phoneFavs = [..._phoneFavs, id];
        } else {
          _phoneFavs = _phoneFavs.where((x) => x != id).toList();
        }
      }),
      editing: _phoneEditing,
      onEdit: () => setState(() => _phoneEditing = !_phoneEditing),
      onMove: (id, delta) => setState(() {
        final i = _phoneFavs.indexOf(id);
        final j = i + delta;
        if (i < 0 || j < 0 || j >= _phoneFavs.length) return;
        final f = [..._phoneFavs];
        f[i] = f[j];
        f[j] = id;
        _phoneFavs = f;
      }),
      onAddressBook: () {},
      onHistory: () {},
    );
  }

  Widget _phoneAb() {
    final favs = _phoneFavs.toSet();
    return NdMobileAddressBookView(
      devices: [
        for (final d in _devices)
          NdAbDevice(id: d.id, name: d.name, status: d.id == '1904551263' ? NdStatus.session : d.status, client: d.client, system: d.system, favorite: favs.contains(d.id)),
      ],
      query: _abQuery,
      filter: _abFilter,
      onFilter: (f) => setState(() => _abFilter = f),
      onBack: () {},
      onConnect: (_) {},
      onFavorite: (id, on) => setState(() {
        _phoneFavs = on ? [..._phoneFavs, id] : _phoneFavs.where((x) => x != id).toList();
      }),
      expanded: _abOpen,
      onExpand: (id) => setState(() => _abOpen = id),
      org: 'ТехСервис',
      onAdd: () {},
    );
  }

  Widget _phoneHistory() {
    return NdMobileHistoryView(
      sessions: _histSamples(),
      dir: _phoneHistDir,
      onDir: (d) => setState(() {
        _phoneHistDir = d;
        _phoneHistOpen = null;
      }),
      now: _histNow,
      onBack: () {},
      expanded: _phoneHistOpen,
      onExpand: (k) => setState(() => _phoneHistOpen = k),
      onReconnect: (_) {},
    );
  }

  Widget _shell(int selected, Widget child) {
    final s = NdL.s;
    return NdShell(
      selected: selected,
      onSelected: (_) {},
      items: [
        NdNavItem(icon: Icons.desktop_windows_outlined, label: s.navConnect),
        NdNavItem(icon: Icons.menu_book_outlined, label: s.navAddressBook),
        NdNavItem(icon: Icons.history, label: s.navHistory),
        NdNavItem(icon: Icons.tune, label: s.navSettings),
      ],
      profile: NdShellProfile(name: 'Анна Котова', role: 'ТехСервис · техник', server: NdServerState.online),
      child: child,
    );
  }

  Widget _main() {
    return _shell(
      0,
      NdMainView(
        myId: '1482913077',
        password: 'k7m-42q',
        onRefreshPassword: () {},
        idController: _id,
        onConnect: (_) {},
        onTransferFiles: (_) {},
        onOpenAddressBook: () {},
        onOpenRecent: (_) {},
        recent: const [
          NdRecentDevice(id: '1615204398', name: 'Бухгалтерия-02', status: NdStatus.online),
          NdRecentDevice(id: '1377120845', name: 'Ресепшен ноутбук', status: NdStatus.session, kind: NdDeviceKind.laptop),
          NdRecentDevice(id: '1904551263', name: 'Склад-ПК', status: NdStatus.offline),
          NdRecentDevice(id: '1218664019', name: 'Директор MacBook', status: NdStatus.online, kind: NdDeviceKind.mac),
        ],
      ),
    );
  }

  Widget _connection(NdConnState state, {bool file = false}) {
    return NdConnectionView(
      onSendFile: () {},
      outgoing: file
          ? const NdOutgoingFile(name: 'Акт сверки ноябрь.xlsx', stage: NdSendStage.running, progress: 0.42)
          : null,
      onHideOutgoing: () {},
      state: state,
      name: 'Анна Котова',
      peerId: '1284557901',
      permissions: _perms,
      onPermissionChanged: (p, v) => setState(() {
        _perms = [..._perms]..[p.index] = v;
      }),
      since: _since,
      paused: _paused,
      unreadChat: 1,
      events: [
        NdEvent(time: '11:52', text: 'Анна Котова подключилась. Разрешено: экран, управление, буфер обмена.'),
        NdEvent(time: '11:54', text: 'Открыт раздел «Принтеры и сканеры».'),
        NdEvent(
          time: '11:56',
          text: 'Запрошена передача файла (24 МБ).',
          detail: 'printer-driver.exe',
          action: Align(
            alignment: Alignment.centerLeft,
            child: NdButton(label: 'Разрешить', size: NdButtonSize.small, onPressed: () {}),
          ),
        ),
      ],
      onAllow: () {},
      onReject: () {},
      onChat: () {},
      onTogglePause: () => setState(() => _paused = !_paused),
      onEnd: () {},
      onClose: () {},
    );
  }

  Widget _session() {
    final c = NdColors.of(context);
    return ColoredBox(
      color: const Color(0xFFB8C5D6),
      child: Stack(children: [
        Positioned.fill(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 80, 16, 16),
            decoration: BoxDecoration(
              border: Border.all(color: _viewOnly ? c.line : c.signal, width: 3),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
        Positioned(
          top: 12,
          left: 16,
          right: 16,
          child: Center(
            child: NdSessionBar(
              name: 'Бухгалтерия-02',
              peerId: '1615204398',
              client: 'Альфа-Строй',
              latency: '38 ms',
              direct: true,
              resolution: '1920×1080',
              since: _since,
              viewOnly: _viewOnly,
              onViewOnlyChanged: (v) => setState(() => _viewOnly = v),
              onChat: () {},
              onFiles: () {},
              onCtrlAltDel: () {},
              onEnd: () {},
              more: Row(mainAxisSize: MainAxisSize.min, children: [
                NdIconButton(icon: Icons.monitor_outlined, semanticLabel: 'Дисплеи', onPressed: () {}, size: 36),
                const SizedBox(width: 4),
                NdIconButton(icon: Icons.keyboard_outlined, semanticLabel: 'Клавиатура', onPressed: () {}, size: 36),
              ]),
              moreOpen: _more,
              onToggleMore: () => setState(() => _more = !_more),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _settings({NdSettingsTab? msp}) {
    return NdSettingsView(
      tab: msp ?? _tab,
      lockedNote: msp == null ? null : 'Задано ТехСервис',
      unattendedLocked: msp != null,
      proxyLocked: msp != null,
      lockedPerms: msp == null ? const {} : const {NdPerm.files},
      serversNote: msp == null
          ? null
          : 'Серверы задаёт ТехСервис. Их нельзя изменить здесь, чтобы программу не перенаправили на чужой сервер.',
      onTab: (t) => setState(() => _tab = t),
      language: 'ru',
      languages: const [
        NdLanguage('default', 'Как в системе'),
        NdLanguage('ru', 'Русский'),
        NdLanguage('az', 'Azərbaycan'),
        NdLanguage('en', 'English'),
      ],
      onLanguage: (_) {},
      theme: _theme,
      onTheme: (t) => setState(() => _theme = t),
      version: '1.5.4',
      platform: 'Windows x64',
      onCheckUpdate: () {},
      unattended: _unattended,
      onUnattended: (v) => setState(() => _unattended = v),
      hasPermanentPassword: true,
      onChangePassword: () {},
      defaults: _defaults,
      onDefaultChanged: (p, v) => setState(() => _defaults[p] = v),
      servers: const [
        NdServerField('ID-сервер', 'rs.neomax.az'),
        NdServerField('Relay-сервер', 'rs.neomax.az'),
        NdServerField('API-сервер', 'https://desk.neomax.az'),
        NdServerField('Ключ сервера', 'vC0k…2X44='),
      ],
      server: NdServerState.online,
      onProxy: msp == null ? () {} : null,
      accountName: 'Анна Котова',
      accountEmail: 'anna@techservice.pro',
      onSignOut: () {},
      onSource: () {},
      onLicenses: () {},
      onPrivacy: () {},
    );
  }
}
