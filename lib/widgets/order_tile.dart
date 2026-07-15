import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/order_model.dart';
import 'status_badge.dart';
import 'app_theme.dart';


class OrderTile extends StatelessWidget {
  final OrderModel order;
  final VoidCallback? onTap;

  const OrderTile({super.key, required this.order, this.onTap});

  @override
  Widget build(BuildContext context) {
    final dateStr =
        DateFormat('MMM d, yyyy  h:mm a').format(order.createdAt);
    final totalStr =
        '₱${NumberFormat('#,##0.00').format(order.total)}';

    return InkWell(
      onTap: onTap,
      borderRadius: AppTheme.borderRadius8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppTheme.border),
          ),
        ),
        child: Row(
          children: [
            
            SizedBox(
              width: 130,
              child: Text(
                order.id,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: AppTheme.primary,
                ),
              ),
            ),
            
            Expanded(
              flex: 2,
              child: Text(
                order.clientName,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            
            SizedBox(
              width: 170,
              child: Text(
                dateStr,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
            
            SizedBox(
              width: 110,
              child: StatusBadge.source(order.source),
            ),
            
            SizedBox(
              width: 110,
              child: Text(
                totalStr,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
                textAlign: TextAlign.right,
              ),
            ),
            
            SizedBox(
              width: 120,
              child: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: StatusBadge.delivery(order.deliveryStatus),
              ),
            ),
            
            const SizedBox(width: 40),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppTheme.textDisabled,
            ),
          ],
        ),
      ),
    );
  }
}
