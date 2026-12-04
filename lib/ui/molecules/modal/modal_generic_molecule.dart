import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:flutter/material.dart';

class GenericModalMolecule {
  static Future<void> show({
    required BuildContext context,
    required VoidCallback primaryMethod,
    required VoidCallback secondyMethod,
    String? successTextButton,
    String? secondyTextButton,
    String? title,
    String? description,
    Widget? body,
    IconData? icon,
    Color? iconColor,
    bool isDanger = false,
  }) {
    final theme = Theme.of(context);

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        final bottomInset = MediaQuery.of(modalContext).viewInsets.bottom;

        return AnimatedPadding(
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(bottom: bottomInset),
          child: SafeArea(
            top: false,
            child: Align(
              alignment: Alignment.bottomCenter,
              heightFactor: 1,
              child: Container(
                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(modalContext).height * .85, maxWidth: 640),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: theme.dividerColor,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        SizedBox(height: 20),

                        if (icon != null)
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: (iconColor ?? (isDanger ? theme.colorScheme.error : theme.colorScheme.primary)).withValues(alpha: 0.1),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              icon,
                              size: 28,
                              color: iconColor ?? (isDanger ? theme.colorScheme.error : theme.colorScheme.primary),
                            ),
                          ),

                        if (icon != null) SizedBox(height: AppSpacing.lg),

                        Text(
                          title ?? AppCopy.current.attention,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        SizedBox(height: AppSpacing.sm),

                        Text(
                          description ?? AppCopy.current.confirmToPerformThisAction,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                          ),
                        ),

                        if (body != null) ...[
                          SizedBox(height: 20),
                          body,
                        ],

                        SizedBox(height: AppSpacing.xl),

                        Column(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(modalContext).pop();
                                  primaryMethod();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isDanger ? theme.colorScheme.error : theme.colorScheme.primary,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(successTextButton ?? AppCopy.current.confirm),
                              ),
                            ),
                            SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.of(modalContext).pop();
                                  secondyMethod();
                                },
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: theme.dividerColor,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(secondyTextButton ?? AppCopy.current.cancel),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
