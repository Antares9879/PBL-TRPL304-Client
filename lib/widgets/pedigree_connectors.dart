import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Connector untuk menghubungkan grandparents ke parents
class GrandparentConnectorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.primaryDark.withValues(alpha: 0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final leftQuarter = size.width * 0.25;
    final rightQuarter = size.width * 0.75;
    final midHeight = size.height / 2;

    // Lines from left grandparents down to left parent position
    canvas.drawLine(
      Offset(leftQuarter, 0),
      Offset(leftQuarter, midHeight),
      paint,
    );

    // Lines from right grandparents down to right parent position
    canvas.drawLine(
      Offset(rightQuarter, 0),
      Offset(rightQuarter, midHeight),
      paint,
    );

    // Horizontal line connecting both sides
    canvas.drawLine(
      Offset(leftQuarter, midHeight),
      Offset(rightQuarter, midHeight),
      paint,
    );

    // Vertical line down to parents
    canvas.drawLine(
      Offset(size.width / 2, midHeight),
      Offset(size.width / 2, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Connector untuk menghubungkan parents ke subject
class ParentConnectorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.primaryDark.withValues(alpha: 0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final leftQuarter = size.width * 0.25;
    final rightQuarter = size.width * 0.75;
    final midHeight = size.height / 2;

    // Lines from sire and dam
    canvas.drawLine(
      Offset(leftQuarter, 0),
      Offset(leftQuarter, midHeight),
      paint,
    );

    canvas.drawLine(
      Offset(rightQuarter, 0),
      Offset(rightQuarter, midHeight),
      paint,
    );

    // Horizontal line connecting both
    canvas.drawLine(
      Offset(leftQuarter, midHeight),
      Offset(rightQuarter, midHeight),
      paint,
    );

    // Vertical line down to subject
    canvas.drawLine(
      Offset(size.width / 2, midHeight),
      Offset(size.width / 2, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Connector untuk menghubungkan subject ke children
class ChildrenConnectorPainter extends CustomPainter {
  final int childrenCount;

  ChildrenConnectorPainter(this.childrenCount);

  @override
  void paint(Canvas canvas, Size size) {
    if (childrenCount == 0) return;

    final paint = Paint()
      ..color = AppTheme.primaryDark.withValues(alpha: 0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final midHeight = size.height / 2;

    // Vertical line from subject down
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, midHeight),
      paint,
    );

    if (childrenCount == 1) {
      // Single line down for one child
      canvas.drawLine(
        Offset(size.width / 2, midHeight),
        Offset(size.width / 2, size.height),
        paint,
      );
    } else {
      // Horizontal line for multiple children
      final spacing = size.width / (childrenCount + 1);
      final startX = spacing;
      final endX = size.width - spacing;

      canvas.drawLine(
        Offset(startX, midHeight),
        Offset(endX, midHeight),
        paint,
      );

      // Vertical lines down to each child position
      for (int i = 0; i < childrenCount; i++) {
        final x = spacing * (i + 1);
        canvas.drawLine(
          Offset(x, midHeight),
          Offset(x, size.height),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant ChildrenConnectorPainter oldDelegate) {
    return childrenCount != oldDelegate.childrenCount;
  }
}
