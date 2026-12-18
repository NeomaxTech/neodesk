import 'package:flutter/material.dart';

import '../widgets/widgets.dart';
import 'screens_showcase.dart';

/// All NeoDesk components side by side in the light and dark theme, for
/// checking against the design canvases. Opened with NEODESK_SHOWCASE=1.
class NdShowcaseApp extends StatelessWidget {
  const NdShowcaseApp({super.key, required this.light, required this.dark});

  final ThemeData light;
  final ThemeData dark;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NeoDesk — компоненты',
      debugShowCheckedModeBanner: false,
      theme: light,
      home: _ShowcaseHome(light: light, dark: dark),
    );
  }
}

class _ShowcaseHome extends StatefulWidget {
  const _ShowcaseHome({required this.light, required this.dark});
  final ThemeData light;
  final ThemeData dark;

  @override
  State<_ShowcaseHome> createState() => _ShowcaseHomeState();
}

class _ShowcaseHomeState extends State<_ShowcaseHome> {
  /// null: components; otherwise one of the screens.
  NdScreenSample? _screen;

  @override
  Widget build(BuildContext context) {
    final light = widget.light;
    final dark = widget.dark;
    return Scaffold(
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Theme(
          data: light,
          child: Builder(builder: (context) {
            final c = NdColors.of(context);
            return Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              decoration: BoxDecoration(
                color: c.surfaceRaised,
                border: Border(bottom: BorderSide(color: c.line)),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: NdSegmented<int>(
                  segments: [
                    const NdSegment(-1, 'Компоненты'),
                    for (final s in NdScreenSample.values) NdSegment(s.index, ndScreenSampleTitle(s)),
                  ],
                  value: _screen?.index ?? -1,
                  onChanged: (v) => setState(() => _screen = v < 0 ? null : NdScreenSample.values[v]),
                ),
              ),
            );
          }),
        ),
        Expanded(
          child: LayoutBuilder(builder: (context, box) {
            final wide = box.maxWidth >= 1200;
            final Widget lightPane;
            final Widget darkPane;
            if (_screen == null) {
              lightPane = Theme(data: light, child: const _Pane(title: 'Светлая тема'));
              darkPane = Theme(data: dark, child: const _Pane(title: 'Тёмная тема'));
            } else {
              lightPane = Theme(data: light, child: _ScreenPane(sample: _screen!));
              darkPane = Theme(data: dark, child: _ScreenPane(sample: _screen!));
            }
            if (wide) {
              return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(child: lightPane),
                Expanded(child: darkPane),
              ]);
            }
            return ListView(children: [
              SizedBox(height: box.maxHeight, child: lightPane),
              SizedBox(height: box.maxHeight, child: darkPane),
            ]);
          }),
        ),
      ]),
    );
  }
}

/// One screen in its design frame, scaled down to fit the pane.
class _ScreenPane extends StatelessWidget {
  const _ScreenPane({required this.sample});
  final NdScreenSample sample;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    final size = ndScreenSampleSize(sample);
    return Container(
      color: c.lineSoft,
      padding: const EdgeInsets.all(16),
      alignment: Alignment.topCenter,
      child: FittedBox(
        fit: BoxFit.contain,
        alignment: Alignment.topCenter,
        child: Container(
          width: size.width,
          height: size.height,
          decoration: BoxDecoration(border: Border.all(color: c.line)),
          child: ClipRect(
            child: DefaultTextStyle(
              style: NdText.body.copyWith(color: c.ink),
              child: NdScreenSampleView(key: ValueKey(sample), sample: sample),
            ),
          ),
        ),
      ),
    );
  }
}

class _Pane extends StatelessWidget {
  const _Pane({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      color: c.surface,
      child: DefaultTextStyle(
        style: NdText.body.copyWith(color: c.ink),
        child: SingleChildScrollView(
          primary: false,
          padding: const EdgeInsets.all(32),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: NdText.title.copyWith(color: c.ink)),
            const SizedBox(height: 32),
            const _Section('Кнопки', _Buttons()),
            const _Section('Переключатель и статусы', _SegmentsAndStatus()),
            const _Section('Этот компьютер', _ThisComputer()),
            const _Section('Подключиться к устройству', _Connect()),
            const _Section('Устройства', _Devices()),
            const _Section('Навигация', _Nav()),
            const _Section('Запрос на подключение', _Incoming()),
            const _Section('Идёт сессия', _Controlled()),
            const _Section('Пусто, ошибка, задано MSP', _States()),
          ]),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.child);
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: NdText.heading.copyWith(color: c.ink)),
        const SizedBox(height: 16),
        child,
      ]),
    );
  }
}

class _Buttons extends StatelessWidget {
  const _Buttons();

  @override
  Widget build(BuildContext context) {
    void noop() {}
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        NdButton(label: 'Подключиться', icon: Icons.arrow_forward_rounded, onPressed: noop, size: NdButtonSize.large),
        NdButton(label: 'Передать файлы', icon: Icons.folder_outlined, variant: NdButtonVariant.secondary, onPressed: noop, size: NdButtonSize.large),
        NdButton(label: 'Завершить сессию', variant: NdButtonVariant.danger, onPressed: noop),
        NdButton(label: 'Вся адресная книга', variant: NdButtonVariant.ghost, onPressed: noop),
      ]),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        NdButton(label: 'Разрешить', onPressed: noop, size: NdButtonSize.small),
        NdButton(label: 'Отклонить', variant: NdButtonVariant.secondary, onPressed: noop, size: NdButtonSize.small),
        const NdButton(label: 'Недоступно', onPressed: null),
        NdIconButton(icon: Icons.settings_outlined, semanticLabel: 'Настройки', onPressed: noop),
        NdIconButton(icon: Icons.refresh_rounded, semanticLabel: 'Новый пароль', onPressed: noop, size: 36),
      ]),
      const SizedBox(height: 8),
      SizedBox(
        width: 320,
        child: NdButton(label: 'На всю ширину', onPressed: noop, expand: true, size: NdButtonSize.large),
      ),
    ]);
  }
}

class _SegmentsAndStatus extends StatefulWidget {
  const _SegmentsAndStatus();

  @override
  State<_SegmentsAndStatus> createState() => _SegmentsAndStatusState();
}

class _SegmentsAndStatusState extends State<_SegmentsAndStatus> {
  String _mode = 'control';
  int _period = 7;

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 16, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
      NdSegmented<String>(
        segments: const [
          NdSegment('control', 'Управление', icon: Icons.mouse_outlined),
          NdSegment('view', 'Просмотр', icon: Icons.visibility_outlined),
        ],
        value: _mode,
        onChanged: (v) => setState(() => _mode = v),
      ),
      NdSegmented<int>(
        segments: const [
          NdSegment(7, '7 дней'),
          NdSegment(30, '30 дней'),
          NdSegment(0, 'Этот месяц'),
        ],
        value: _period,
        onChanged: (v) => setState(() => _period = v),
      ),
      const NdStatusBadge(status: NdStatus.online, label: 'В сети'),
      const NdStatusBadge(status: NdStatus.offline, label: 'Не в сети'),
      const NdStatusBadge(status: NdStatus.session, label: 'Идёт сессия'),
      NdSessionTimer(since: DateTime.now().subtract(const Duration(minutes: 12, seconds: 4)), semanticPrefix: 'Сессия идёт'),
    ]);
  }
}

class _ThisComputer extends StatelessWidget {
  const _ThisComputer();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: NdCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const NdIdDisplay(
            id: '1482913077',
            label: 'Ваш ID',
            copyLabel: 'Скопировать',
            copiedLabel: 'Скопировано',
          ),
          const SizedBox(height: 16),
          NdPasswordDisplay(
            password: 'k7r2mq',
            label: 'Одноразовый пароль',
            showLabel: 'Показать пароль',
            hideLabel: 'Скрыть пароль',
            refreshLabel: 'Новый пароль',
            onRefresh: () {},
            hint: 'Передайте ID и пароль технику, которому доверяете. Пароль меняется после каждой сессии.',
          ),
        ]),
      ),
    );
  }
}

class _Connect extends StatefulWidget {
  const _Connect();

  @override
  State<_Connect> createState() => _ConnectState();
}

class _ConnectState extends State<_Connect> {
  final _id = TextEditingController();

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: NdCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          NdIdField(controller: _id, label: 'ID удалённого устройства', pasteLabel: 'Вставить ID'),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: [
            NdButton(label: 'Подключиться', onPressed: () {}, size: NdButtonSize.large),
            NdButton(label: 'Передать файлы', variant: NdButtonVariant.secondary, onPressed: () {}, size: NdButtonSize.large),
          ]),
        ]),
      ),
    );
  }
}

class _Devices extends StatelessWidget {
  const _Devices();

  @override
  Widget build(BuildContext context) {
    Widget connect() => NdButton(label: 'Подключиться', onPressed: () {}, size: NdButtonSize.small);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Column(children: [
        NdDeviceRow(
          name: 'Бухгалтерия-2',
          id: '1284557901',
          client: 'ООО «Каспий Трейд»',
          os: 'Windows 11',
          status: NdStatus.online,
          statusLabel: 'В сети',
          action: connect(),
          onTap: () {},
        ),
        const SizedBox(height: 8),
        NdDeviceRow(
          name: 'Ресепшн',
          id: '1731004218',
          client: 'Клиника «Шафа»',
          os: 'macOS 15',
          osIcon: Icons.laptop_mac_outlined,
          status: NdStatus.session,
          statusLabel: 'Идёт сессия',
          selected: true,
          onTap: () {},
        ),
        const SizedBox(height: 8),
        const NdDeviceRow(
          name: 'Склад, ноутбук кладовщика с очень длинным названием',
          id: '1905112633',
          client: 'ООО «Каспий Трейд»',
          os: 'Windows 10',
          status: NdStatus.offline,
          statusLabel: 'Не в сети',
        ),
      ]),
    );
  }
}

class _Nav extends StatefulWidget {
  const _Nav();

  @override
  State<_Nav> createState() => _NavState();
}

class _NavState extends State<_Nav> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      height: 460,
      decoration: BoxDecoration(border: Border.all(color: c.line), borderRadius: BorderRadius.circular(8)),
      clipBehavior: Clip.antiAlias,
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        NdNavRail(
          selected: _selected,
          onSelected: (i) => setState(() => _selected = i),
          header: Row(children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(color: NdColors.mark, borderRadius: BorderRadius.circular(7)),
            ),
            const SizedBox(width: 10),
            Text('NeoDesk', style: NdText.heading.copyWith(color: c.ink)),
          ]),
          items: const [
            NdNavItem(icon: Icons.cast_connected_outlined, label: 'Подключение'),
            NdNavItem(icon: Icons.contacts_outlined, label: 'Адресная книга'),
            NdNavItem(icon: Icons.history_rounded, label: 'История сессий'),
            NdNavItem(icon: Icons.settings_outlined, label: 'Настройки'),
          ],
          footer: const NdNavProfile(
            name: 'Анна Котова',
            role: 'ТехСервис · техник',
            serverLabel: 'Сервер fra-1 в сети',
          ),
        ),
        Expanded(child: Container(color: c.surface)),
      ]),
    );
  }
}

class _Incoming extends StatefulWidget {
  const _Incoming();

  @override
  State<_Incoming> createState() => _IncomingState();
}

class _IncomingState extends State<_Incoming> {
  final _values = [true, true, true, false, false];

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const NdTrustCard(
          verified: true,
          title: 'Компания проверена NeoDesk',
          lines: ['ТехСервис, Баку · договор обслуживания до 31.12.2027'],
        ),
        const SizedBox(height: 8),
        const NdTrustCard(
          verified: false,
          title: 'Разрешайте доступ только тем, кого вызвали сами',
          lines: ['Банки, полиция и госслужбы никогда не просят подключиться к вашему компьютеру.'],
        ),
        const SizedBox(height: 16),
        const NdLabel('Что разрешить'),
        const SizedBox(height: 8),
        NdPermissionList(
          requiredLabel: 'Всегда',
          items: const [
            NdPermission(title: 'Видеть экран', icon: Icons.monitor_outlined, required: true),
            NdPermission(title: 'Мышь и клавиатура', icon: Icons.mouse_outlined),
            NdPermission(title: 'Буфер обмена', icon: Icons.content_paste_outlined),
            NdPermission(title: 'Передача файлов', hint: 'Каждый файл вы подтвердите отдельно', icon: Icons.folder_outlined),
            NdPermission(title: 'Перезагрузка', icon: Icons.restart_alt_rounded),
          ],
          values: _values,
          onChanged: (i, v) => setState(() => _values[i] = v),
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: NdButton(label: 'Отклонить', variant: NdButtonVariant.secondary, onPressed: () {}, expand: true)),
          const SizedBox(width: 8),
          Expanded(child: NdButton(label: 'Разрешить', onPressed: () {}, expand: true)),
        ]),
      ]),
    );
  }
}

class _Controlled extends StatelessWidget {
  const _Controlled();

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Container(
      constraints: const BoxConstraints(maxWidth: 480),
      decoration: BoxDecoration(
        border: Border.all(color: c.signal, width: 4),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(4),
      child: NdCard(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
              child: Text('Анна Котова, ТехСервис',
                  style: NdText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
            ),
            NdSessionTimer(elapsed: const Duration(minutes: 12, seconds: 4)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            NdButton(label: 'Чат', icon: Icons.chat_bubble_outline, variant: NdButtonVariant.secondary, onPressed: () {}, size: NdButtonSize.small),
            const SizedBox(width: 8),
            NdButton(label: 'Завершить', variant: NdButtonVariant.danger, onPressed: () {}, size: NdButtonSize.small),
          ]),
          const SizedBox(height: 16),
          const NdLabel('Что происходит'),
          NdEventLog(events: [
            const NdEvent(time: '11:52', text: 'Анна подключилась. Разрешено: экран, управление, буфер обмена.'),
            const NdEvent(time: '11:54', text: 'Открыт раздел «Принтеры и сканеры».'),
            NdEvent(
              time: '11:56',
              text: 'Запрошена передача файла',
              detail: 'printer-driver.exe (24 МБ)',
              action: Align(
                alignment: Alignment.centerLeft,
                child: NdButton(label: 'Разрешить', onPressed: () {}, size: NdButtonSize.small),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

class _States extends StatelessWidget {
  const _States();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        NdCard(
          padding: EdgeInsets.zero,
          child: NdEmptyState(
            icon: Icons.search_off_rounded,
            text: 'Ничего не нашлось',
            action: NdButton(label: 'Добавить устройство', variant: NdButtonVariant.secondary, onPressed: () {}),
          ),
        ),
        const SizedBox(height: 12),
        NdErrorBanner(
          text: 'Нет связи с сервером fra-1',
          action: NdButton(label: 'Повторить', variant: NdButtonVariant.ghost, onPressed: () {}, size: NdButtonSize.small),
        ),
        const SizedBox(height: 12),
        const NdLockedNote('Задано ТехСервис'),
      ]),
    );
  }
}
