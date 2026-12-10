import 'package:employee_management/core/model/user/user_model.dart';
import 'package:employee_management/feature/auth/presentation/cubit/auth/auth_cubit.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The signed-in admin's avatar (with name and email when [showDetails]),
/// opening a menu with Sign out.
class AccountMenu extends StatelessWidget {
  const AccountMenu({super.key, this.showDetails = false});

  final bool showDetails;

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthCubit, UserModel?>(
      (cubit) => switch (cubit.state) {
        AuthSignedIn(:final user) => user,
        _ => null,
      },
    );
    if (user == null) return const SizedBox.shrink();
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    // `true` means Sign out: a null value would count as closing the menu.
    return PopupMenuButton<bool>(
      tooltip: 'Account: ${user.displayName}',
      position: PopupMenuPosition.under,
      onSelected: (_) => context.read<AuthCubit>().signOut(),
      itemBuilder: (_) => [
        PopupMenuItem<bool>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.displayName,
                style: AppText.semiBold.textStyle(size: AppFontSize.s14),
              ),
              if (user.email case final email?)
                Text(
                  email,
                  style: AppText.regular.textStyle(
                    size: AppFontSize.s13,
                    color: muted,
                  ),
                ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<bool>(
          value: true,
          child: Row(
            spacing: 12,
            children: [Icon(LucideIcons.logOut, size: 18), Text('Sign out')],
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: showDetails
            ? SizedBox(
                width: 200,
                child: Row(
                  spacing: 12,
                  children: [
                    _Initials(user: user),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.semiBold.textStyle(
                              size: AppFontSize.s14,
                            ),
                          ),
                          if (user.email case final email?)
                            Text(
                              email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.regular.textStyle(
                                size: AppFontSize.s12,
                                color: muted,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Icon(LucideIcons.chevronsUpDown, size: 16, color: muted),
                  ],
                ),
              )
            : _Initials(user: user),
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final initials = user.displayName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    return CircleAvatar(
      radius: 18,
      backgroundColor: colors.primaryContainer,
      child: Text(
        initials,
        style: AppText.semiBold.textStyle(
          size: AppFontSize.s13,
          color: colors.onPrimaryContainer,
        ),
      ),
    );
  }
}
