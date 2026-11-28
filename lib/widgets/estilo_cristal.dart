import 'dart:ui';
import 'package:flutter/material.dart';

// Recorta el desenfoque: el efecto solo se dibuja dentro de la tarjeta.
class SuperficieCristal extends StatelessWidget {
  const SuperficieCristal({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(26),
      boxShadow: const [
        BoxShadow(
          color: Color(0x12615198),
          blurRadius: 22,
          offset: Offset(0, 9),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xCFFFFFFF), Color(0x75FFFFFF)],
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: const Color(0xE6FFFFFF), width: 1.3),
          ),
          child: Material(
            color: Colors.transparent,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    ),
  );
}

// Las pantallas comparten el mismo fondo y una barra de vidrio.
class PantallaCristal extends StatelessWidget {
  const PantallaCristal({
    super.key,
    required this.body,
    required this.appBar,
    this.floatingActionButton,
  });
  final Widget body;
  final AppBar appBar;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      const Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFE7E0FF), Color(0xFFF1F3FC), Color(0xFFD5EFEA)],
            ),
          ),
        ),
      ),
      const Positioned(
        top: 150,
        right: -100,
        child: _LuzFondo(color: Color(0xFFAC98F0)),
      ),
      const Positioned(
        bottom: 80,
        left: -100,
        child: _LuzFondo(color: Color(0xFF80D9C8)),
      ),
      Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: appBar.title,
          actions: appBar.actions,
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          flexibleSpace: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: const ColoredBox(color: Color(0x80FFFFFF)),
            ),
          ),
        ),
        floatingActionButton: floatingActionButton,
        body: body,
      ),
    ],
  );
}

class _LuzFondo extends StatelessWidget {
  const _LuzFondo({required this.color});
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: 340,
    height: 340,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: [color.withValues(alpha: .55), color.withValues(alpha: 0)],
      ),
    ),
  );
}
