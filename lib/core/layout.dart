import 'package:flutter/widgets.dart';

/// Puntos de corte y utilidades de layout compartidas por la app ciudadana.
abstract final class AppLayout {
  static const double compact = 600;
  static const double medium = 900;
  static const double large = 1200;
  static const double contentMaxWidth = 1240;
  static const double formMaxWidth = 760;
}

/// Centra y limita el ancho del contenido para que las vistas se lean bien
/// tanto en teléfono como en tablet, escritorio y navegador.
class ContentWidth extends StatelessWidget {
  const ContentWidth({
    super.key,
    required this.child,
    this.maxWidth = AppLayout.contentMaxWidth,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final double maxWidth;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
