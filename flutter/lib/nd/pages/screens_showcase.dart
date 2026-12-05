import 'package:flutter/material.dart';

import '../l10n.dart';
import '../widgets/widgets.dart';
import 'address_book_screen.dart';
import 'connection_screen.dart';
import 'first_run_screen.dart';
import 'login_screen.dart';
import 'main_screen.dart';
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
    };

Size ndScreenSampleSize(NdScreenSample s) => switch (s) {
      NdScreenSample.incoming || NdScreenSample.controlled || NdScreenSample.ended => const Size(420, 640),
      NdScreenSample.session => const Size(1200, 300),
      _ => const Size(1200, 760),
    };

class NdScreenSampleView extends StatefulWidget {
  const NdScreenSampleView({super.key, required this.sample});
  final NdScreenSample sample;

  @override
  State<NdScreenSampleView> createState() => _NdScreenSampleViewState();
}

class _NdScreenSampleViewState extends State<NdScreenSampleView> {
  final _id = TextEditingController(text: '615 204 398');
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
    NdPerm.audio: false,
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

  static const _org = NdOrgInfo(
    name: 'ТехСервис',
    legalName: 'ООО «ТехСервис»',
    verified: true,
    contacts: '+994 12 000 00 00 · help@techservice.pro',
  );

  static const _devices = [
    NdAbDevice(id: '615204398', name: 'Бухгалтерия-02', client: 'Альфа-Строй', system: 'Windows 11', status: NdStatus.online, favorite: true),
    NdAbDevice(id: '377120845', name: 'Ресепшен ноутбук', client: 'Медцентр «Здоровье»', system: 'Windows 10', status: NdStatus.online),
    NdAbDevice(id: '904551263', name: 'Склад-ПК', client: 'Альфа-Строй', system: 'Windows 10', status: NdStatus.offline),
    NdAbDevice(id: '218664019', name: 'Директор MacBook', client: 'Альфа-Строй', system: 'macOS 15', status: NdStatus.online),
    NdAbDevice(id: '530087712', name: 'Регистратура-1', client: 'Медцентр «Здоровье»', system: 'Windows 11', status: NdStatus.online),
    NdAbDevice(id: '106932474', name: 'Сервер 1С', client: 'Альфа-Строй', system: 'Windows Server 2022', status: NdStatus.online),
    NdAbDevice(id: '742318590', name: 'Касса-3', client: 'Кофейня «Зерно»', system: 'Ubuntu 24.04', status: NdStatus.offline),
  ];

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    _code.dispose();
    _query.dispose();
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
      NdScreenSample.settings => _shell(2, _settings()),
      NdScreenSample.signIn => _signIn(NdSignInStep.credentials),
      NdScreenSample.signInCode => _signIn(NdSignInStep.code),
      NdScreenSample.addressBook => _shell(1, _addressBook()),
      NdScreenSample.firstRun1 => _firstRun(1),
      NdScreenSample.firstRun2 => _firstRun(2),
      NdScreenSample.firstRun3 => _firstRun(3),
    };
  }

  Widget _signIn(NdSignInStep step) {
    return Center(
      child: NdSignInView(
        step: step,
        login: _login,
        password: _password,
        onSubmit: () {},
        sso: Row(children: [
          Expanded(child: NdButton(label: 'Microsoft', variant: NdButtonVariant.secondary, onPressed: () {})),
          const SizedBox(width: 8),
          Expanded(child: NdButton(label: 'Google', variant: NdButtonVariant.secondary, onPressed: () {})),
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
      myId: '615204398',
      onClose: () {},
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
        myId: '482913077',
        password: 'k7m-42q',
        onRefreshPassword: () {},
        idController: _id,
        onConnect: (_) {},
        onTransferFiles: (_) {},
        onOpenAddressBook: () {},
        onOpenRecent: (_) {},
        recent: const [
          NdRecentDevice(id: '615204398', name: 'Бухгалтерия-02', status: NdStatus.online),
          NdRecentDevice(id: '377120845', name: 'Ресепшен ноутбук', status: NdStatus.session),
          NdRecentDevice(id: '904551263', name: 'Склад-ПК', status: NdStatus.offline),
          NdRecentDevice(id: '218664019', name: 'Директор MacBook', status: NdStatus.online),
        ],
      ),
    );
  }

  Widget _connection(NdConnState state) {
    return NdConnectionView(
      state: state,
      name: 'Анна Котова',
      peerId: '284557901',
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
              peerId: '615204398',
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

  Widget _settings() {
    return NdSettingsView(
      tab: _tab,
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
      onProxy: () {},
      accountName: 'Анна Котова',
      accountEmail: 'anna@techservice.pro',
      onSignOut: () {},
      onSource: () {},
      onLicenses: () {},
      onPrivacy: () {},
    );
  }
}
