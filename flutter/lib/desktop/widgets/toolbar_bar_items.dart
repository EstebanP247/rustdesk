import 'package:flutter/material.dart';

/// Building blocks of the remote toolbar: flat buttons with a name, a small
/// arrow and a drop-down list of choices. They know nothing about the session,
/// so they can be drawn and tested on their own.

const double kBarItemHeight = 32;
const double _kBarItemRadius = 6;
const double _kBarIconSize = 18;
const Color _kBarAccent = Color(0xFF2F6BFF);
const Color _kBarDanger = Color(0xFFE5484D);

bool _isDark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

Color barForeground(BuildContext context) =>
    _isDark(context) ? const Color(0xFFD9DEE7) : const Color(0xFF3A4557);

Color barBackground(BuildContext context) =>
    _isDark(context) ? const Color(0xFF1E2025) : Colors.white;

Color barHoverColor(BuildContext context) =>
    _isDark(context) ? const Color(0xFF31353D) : const Color(0xFFE6EAF2);

Color _mutedColor(BuildContext context) =>
    _isDark(context) ? const Color(0xFF8B93A1) : const Color(0xFF8791A1);

MenuStyle barMenuStyle(BuildContext context) => MenuStyle(
      backgroundColor: MaterialStatePropertyAll(barBackground(context)),
      surfaceTintColor: const MaterialStatePropertyAll(Colors.transparent),
      elevation: const MaterialStatePropertyAll(6),
      padding:
          const MaterialStatePropertyAll(EdgeInsets.symmetric(vertical: 6)),
      shape: MaterialStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
    );

ButtonStyle _menuItemStyle(BuildContext context) {
  final foreground = barForeground(context);
  return ButtonStyle(
    minimumSize: const MaterialStatePropertyAll(Size(150, 34)),
    padding:
        const MaterialStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
    foregroundColor: MaterialStateProperty.resolveWith((states) =>
        states.contains(MaterialState.disabled)
            ? _mutedColor(context)
            : foreground),
    overlayColor: MaterialStatePropertyAll(barHoverColor(context)),
    shape: const MaterialStatePropertyAll(RoundedRectangleBorder()),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    visualDensity: VisualDensity.standard,
    textStyle: MaterialStatePropertyAll(
        (Theme.of(context).textTheme.bodyMedium ?? const TextStyle())
            .copyWith(fontSize: 13.5, fontWeight: FontWeight.w400)),
  );
}

/// Icon, name and small arrow. Pressing it opens [children] below.
class BarMenu extends StatefulWidget {
  final IconData icon;
  final String label;
  final String tooltip;
  final bool showLabel;
  final List<Widget> children;

  const BarMenu({
    Key? key,
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.showLabel,
    required this.children,
  }) : super(key: key);

  @override
  State<BarMenu> createState() => _BarMenuState();
}

class _BarMenuState extends State<BarMenu> {
  bool _open = false;

  void _setOpen(bool open) {
    if (mounted && _open != open) setState(() => _open = open);
  }

  @override
  Widget build(BuildContext context) {
    final foreground = barForeground(context);
    final button = SubmenuButton(
      menuStyle: barMenuStyle(context),
      alignmentOffset: const Offset(0, 4),
      onOpen: () => _setOpen(true),
      onClose: () => _setOpen(false),
      style: ButtonStyle(
        minimumSize: const MaterialStatePropertyAll(Size(0, kBarItemHeight)),
        maximumSize: const MaterialStatePropertyAll(
            Size(double.infinity, kBarItemHeight)),
        padding:
            const MaterialStatePropertyAll(EdgeInsets.symmetric(horizontal: 8)),
        backgroundColor: MaterialStatePropertyAll(
            _open ? barHoverColor(context) : Colors.transparent),
        overlayColor: MaterialStatePropertyAll(barHoverColor(context)),
        shape: MaterialStatePropertyAll(RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_kBarItemRadius))),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.standard,
      ),
      menuChildren: widget.children,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(widget.icon, size: _kBarIconSize, color: foreground),
          if (widget.showLabel) ...[
            const SizedBox(width: 6),
            Text(
              widget.label,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: foreground,
                fontSize: 13,
                height: 1.1,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          Icon(_open ? Icons.arrow_drop_up : Icons.arrow_drop_down,
              size: 18, color: _mutedColor(context)),
        ],
      ),
    );
    final bar = MenuBar(
      style: const MenuStyle(
        backgroundColor: MaterialStatePropertyAll(Colors.transparent),
        elevation: MaterialStatePropertyAll(0),
        padding: MaterialStatePropertyAll(EdgeInsets.zero),
      ),
      children: [button],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 5),
      // Only without the name. Adding or removing the tooltip rebuilds the menu
      // under it, so this must not depend on whether the menu is open.
      child: widget.showLabel
          ? bar
          : Tooltip(
              message: widget.tooltip,
              waitDuration: const Duration(milliseconds: 600),
              child: bar,
            ),
    );
  }
}

/// A button that acts at once. It does not take the keyboard focus away from
/// the remote screen.
class BarButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool active;
  final bool danger;
  final VoidCallback? onPressed;

  const BarButton({
    Key? key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.active = false,
    this.danger = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final color = danger
        ? _kBarDanger
        : active
            ? _kBarAccent
            : barForeground(context);
    final radius = BorderRadius.circular(_kBarItemRadius);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 5),
      child: Tooltip(
        message: tooltip,
        waitDuration: const Duration(milliseconds: 400),
        child: Material(
          color: active ? _kBarAccent.withOpacity(0.14) : Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            canRequestFocus: false,
            borderRadius: radius,
            hoverColor: danger
                ? _kBarDanger.withOpacity(0.14)
                : active
                    ? _kBarAccent.withOpacity(0.10)
                    : barHoverColor(context),
            onTap: onPressed,
            child: SizedBox(
              width: 34,
              height: kBarItemHeight,
              child: Icon(icon, size: 19, color: color, semanticLabel: tooltip),
            ),
          ),
        ),
      ),
    );
  }
}

class BarSeparator extends StatelessWidget {
  final bool isHorizontal;
  const BarSeparator({Key? key, required this.isHorizontal}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isHorizontal ? 1 : 20,
      height: isHorizontal ? 20 : 1,
      margin: isHorizontal
          ? const EdgeInsets.symmetric(horizontal: 6)
          : const EdgeInsets.symmetric(vertical: 6),
      color: _mutedColor(context).withOpacity(0.35),
    );
  }
}

/// One choice of a list: a circle, with a blue check on the one in use.
class BarChoice extends StatelessWidget {
  final bool selected;
  final String title;
  final VoidCallback? onPressed;

  const BarChoice({
    Key? key,
    required this.selected,
    required this.title,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MenuItemButton(
      style: _menuItemStyle(context),
      onPressed: onPressed,
      leadingIcon: Icon(
        selected ? Icons.check_circle : Icons.radio_button_unchecked,
        size: 17,
        color: selected ? _kBarAccent : _mutedColor(context),
      ),
      child: Text(title),
    );
  }
}

/// An on/off option.
class BarSwitch extends StatelessWidget {
  final bool value;
  final Widget title;
  final ValueChanged<bool?>? onChanged;

  const BarSwitch({
    Key? key,
    required this.value,
    required this.title,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    return MenuItemButton(
      style: _menuItemStyle(context),
      onPressed: enabled ? () => onChanged!(!value) : null,
      trailingIcon: Icon(
        value ? Icons.toggle_on : Icons.toggle_off,
        size: 30,
        color: value && enabled ? _kBarAccent : _mutedColor(context),
      ),
      child: title,
    );
  }
}

/// A menu line that does something once.
class BarAction extends StatelessWidget {
  final Widget title;
  final IconData? icon;
  final VoidCallback? onPressed;

  const BarAction({
    Key? key,
    required this.title,
    required this.onPressed,
    this.icon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MenuItemButton(
      style: _menuItemStyle(context),
      onPressed: onPressed,
      leadingIcon: icon == null
          ? null
          : Icon(icon, size: 17, color: _mutedColor(context)),
      child: title,
    );
  }
}

/// A short title or note inside a menu.
class BarNote extends StatelessWidget {
  final String text;
  const BarNote(this.text, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 260),
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
      child: Text(
        text,
        style: TextStyle(
            color: _mutedColor(context), fontSize: 12, height: 1.25),
      ),
    );
  }
}

class BarMenuDivider extends StatelessWidget {
  const BarMenuDivider({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => Divider(
        height: 11,
        thickness: 1,
        color: _mutedColor(context).withOpacity(0.25),
      );
}

/// How the image settings of a session read and which choices they allow.
///
/// Preset quality modes ("Good image quality", "Optimize reaction time") drop
/// the session to 30 FPS, so the choices here always use the custom mode: that
/// is what lets quality and FPS be picked separately.
class ImageChoice {
  static const int fluid = 50;
  static const int high = 100;
  static const int ultra = 150;
  static const List<int> fpsChoices = [15, 30, 60, 90, 120];
  static const int defaultFps = 30;

  /// The highest values a relayed session on the public server accepts.
  static const int limitedFps = 30;
  static const int limitedQuality = 100;

  final int quality;
  final int fps;

  /// Whether this connection goes through the public relay server.
  final bool limited;

  const ImageChoice({
    required this.quality,
    required this.fps,
    required this.limited,
  });

  /// [mode] is the saved image quality mode, [customQuality] and [customFps]
  /// the saved custom values, used only in custom mode.
  factory ImageChoice.read({
    required String? mode,
    required int? customQuality,
    required String? customFps,
    required bool limited,
  }) {
    final isCustom = mode == 'custom';
    final int quality;
    if (isCustom) {
      quality = customQuality ?? fluid;
    } else if (mode == 'best') {
      quality = ultra;
    } else if (mode == 'low') {
      quality = fluid;
    } else {
      quality = 67; // what "balanced" asks for
    }
    final savedFps =
        isCustom ? int.tryParse(customFps ?? '') ?? defaultFps : defaultFps;
    return ImageChoice(
      quality: limited && quality > limitedQuality ? fluid : quality,
      fps: limited && savedFps > limitedFps ? limitedFps : savedFps,
      limited: limited,
    );
  }

  bool get isPresetQuality =>
      quality == fluid || quality == high || quality == ultra;

  bool allowsFps(int value) => !limited || value <= limitedFps;
  bool allowsQuality(int value) => !limited || value <= limitedQuality;
}
