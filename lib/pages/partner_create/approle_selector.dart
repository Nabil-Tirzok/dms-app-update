import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/pages/partner_create/approle_container.dart';
import 'package:flutter/material.dart';

class ApproleSelector extends StatefulWidget {
  final TextEditingController controller;
  final Border defaultBorder;
  final Border selectedBorder;

  const ApproleSelector({
    super.key,
    required this.controller,
    required this.defaultBorder,
    required this.selectedBorder,
  });

  @override
  State<ApproleSelector> createState() => _ApproleSelectorState();
}

class _ApproleSelectorState extends State<ApproleSelector> {
  @override
  Widget build(BuildContext context) {
    final currentRole = widget.controller.text;

    final roles = [
      (UserRole.dealer, Icons.business, "Dealer"),
      (UserRole.retailer, Icons.shopping_cart_outlined, "Retailer"),
      (UserRole.mechanic, Icons.handyman, "Workshop"),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: roles.map((role) {
          final (userRole, icon, label) = role;
          final isSelected = currentRole == userRole.value;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  widget.controller.text = isSelected ? "" : userRole.value;
                });
              },
              child: ApproleContainer(
                icon: icon,
                label: label,
                border: isSelected
                    ? widget.selectedBorder
                    : widget.defaultBorder,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
