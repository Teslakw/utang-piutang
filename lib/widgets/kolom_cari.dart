import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class KolomCari extends StatelessWidget {
  const KolomCari({
    super.key,
    required this.hint,
    this.controller,
    this.onChanged,
    this.onClear,
  });

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 19, color: AppColors.muted),
          const SizedBox(width: 9),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: appText(12),
              cursorColor: AppColors.ink,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: appText(12, color: AppColors.muted),
              ),
            ),
          ),
          if (controller != null && controller!.text.isNotEmpty)
            InkWell(
              onTap: onClear,
              child: const Icon(
                Icons.close_rounded,
                size: 17,
                color: AppColors.muted,
              ),
            ),
        ],
      ),
    );
  }
}
