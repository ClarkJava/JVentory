import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import 'app_theme.dart';


class StatusBadge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
  });

  
  factory StatusBadge.stock(StockStatus status) {
    switch (status) {
      case StockStatus.ok:
        return StatusBadge(
          label: 'Ok',
          backgroundColor: AppTheme.successLight,
          textColor: AppTheme.success,
          icon: Icons.check_circle_outline_rounded,
        );
      case StockStatus.low:
        return StatusBadge(
          label: 'Low',
          backgroundColor: AppTheme.warningLight,
          textColor: AppTheme.warning,
          icon: Icons.warning_amber_rounded,
        );
      case StockStatus.overAllocated:
        return StatusBadge(
          label: 'Over-Allocated',
          backgroundColor: AppTheme.errorLight,
          textColor: AppTheme.error,
          icon: Icons.error_outline_rounded,
        );
    }
  }

  
  factory StatusBadge.delivery(DeliveryStatus status) {
    switch (status) {
      case DeliveryStatus.processing:
        return StatusBadge(
          label: 'Processing',
          backgroundColor: AppTheme.infoLight,
          textColor: AppTheme.info,
          icon: Icons.hourglass_top_rounded,
        );
      case DeliveryStatus.inTransit:
        return StatusBadge(
          label: 'In Transit',
          backgroundColor: AppTheme.warningLight,
          textColor: AppTheme.warning,
          icon: Icons.local_shipping_rounded,
        );
      case DeliveryStatus.delivered:
        return StatusBadge(
          label: 'Delivered',
          backgroundColor: AppTheme.successLight,
          textColor: AppTheme.success,
          icon: Icons.check_circle_rounded,
        );
      case DeliveryStatus.failed:
        return StatusBadge(
          label: 'Failed',
          backgroundColor: AppTheme.errorLight,
          textColor: AppTheme.error,
          icon: Icons.cancel_rounded,
        );
    }
  }

  
  factory StatusBadge.source(OrderSource source) {
    switch (source) {
      case OrderSource.manager:
        return const StatusBadge(
          label: 'Manager',
          backgroundColor: Color(0xFFE3F2FD),
          textColor: Color(0xFF1565C0),
        );
      case OrderSource.warehouse:
        return const StatusBadge(
          label: 'Warehouse',
          backgroundColor: Color(0xFFFFF8E1),
          textColor: Color(0xFFF57F17),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppTheme.borderRadius8,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
