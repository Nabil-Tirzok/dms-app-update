import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/pages/connection/set_connection.dart';
import 'package:dms_app/pages/login/login_screen.dart';
import 'package:dms_app/pages/settings/edit_profile_dialog.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/language_provider.dart';
import 'package:dms_app/providers/server_notifier.dart';
import 'package:dms_app/providers/settings_provider.dart';
import 'package:dms_app/repositories/settings_repo.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/app_avatar.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';

class Settings extends ConsumerStatefulWidget {
  final bool? shouldHaveBackButton;
  const Settings({super.key, this.shouldHaveBackButton = false});

  @override
  ConsumerState<Settings> createState() => _SettingsState();
}

class _SettingsState extends ConsumerState<Settings> {
  bool _loading = false;

  // Controllers for Change Password
  final _oldPassController = TextEditingController();
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _oldPassController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  Future<bool?> _showChangePasswordDialog(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) async {
    // Clear controllers before showing dialog
    _oldPassController.clear();
    _newPassController.clear();
    _confirmPassController.clear();

    return await showDialog(
      context: context,
      builder: (context) {
        return _ChangePasswordDialog(
          token: ref.read(authProvider).token,
          colorScheme: colorScheme,
          textTheme: textTheme,
          oldPassController: _oldPassController,
          newPassController: _newPassController,
          confirmPassController: _confirmPassController,
        );
      },
    );
  }

  Future<void> _showEditProfileDialog(
    String currentName,
    String imageUrl,
    String token,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) async {
    final bool? isUpdated = await showDialog<bool>(
      context: context,
      builder: (context) {
        return EditProfileDialog(
          currentName: currentName,
          imageUrl: imageUrl,
          token: token,
          colorScheme: colorScheme,
          textTheme: textTheme,
        );
      },
    );

    if (isUpdated == true) {
      ref.invalidate(profileInfoProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    final profileInfoProviderAsync = ref.watch(profileInfoProvider);
    final currentLanguage = ref.watch(languageProvider);

    return Scaffold(
      backgroundColor: themeData.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          appText.settings,
          style: textTheme.headlineMedium!.copyWith(
            color: colorScheme.primary,
            fontSize: 18,
          ),
        ),
        leadingWidth: widget.shouldHaveBackButton == true ? 56 : 0,
        leading: widget.shouldHaveBackButton == true
            ? IconButton(
                icon: Icon(Icons.arrow_back, color: colorScheme.primary),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        backgroundColor: themeData.scaffoldBackgroundColor,
        elevation: 0,
        centerTitle: true,
      ),
      body: profileInfoProviderAsync.when(
        loading: () => Center(child: ApiLoader(height: 400, width: 400)),
        error: (error, stack) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 150,
                width: 150,
                child: Lottie.asset(
                  Constants.errorLoadingDataAnimation,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                appText.dealerFailedToLoadProfileInformation,
                style: textTheme.bodyLarge!.copyWith(
                  color: colorScheme.onSecondaryContainer,
                ),
              ),
            ],
          ),
        ),
        data: (data) {
          String imageUrl = data.data?.profileImage == null
              ? ""
              : ref.read(serverProvider).baseUrl! + data.data!.profileImage!;
          String token = ref.read(authProvider).token;
          return SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: colorScheme.primary.withAlpha(
                                    (0.2 * 255).round(),
                                  ),
                                  width: 1,
                                ),
                              ),
                              child: AuthenticatedUserAvatar(
                                avatarUrl: imageUrl,
                                token: token,
                                size: 80,
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 4,
                              child: GestureDetector(
                                onTap: () {
                                  _showEditProfileDialog(
                                    data.data?.name ?? "",
                                    imageUrl,
                                    token,
                                    colorScheme,
                                    textTheme,
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: colorScheme.tertiaryFixed,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: colorScheme.surface,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.edit,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          data.data?.name ?? appText.noName,
                          style: textTheme.headlineMedium!.copyWith(
                            color: colorScheme.onSecondaryContainer,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          data.data?.email ?? appText.noEmail,
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.secondaryFixedDim,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  GestureDetector(
                    onTap: () async {
                      final result = await _showChangePasswordDialog(
                        colorScheme,
                        textTheme,
                      );
                      if (result == true) {
                        ref.read(authProvider.notifier).clearAuthData();
                        if (mounted) {
                          Navigator.of(
                            context,
                          ).pushReplacement(ScaleRoute(page: LoginScreen()));
                        }
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 20,
                        horizontal: 15,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha((0.08 * 255).round()),
                            blurRadius: 12,
                            spreadRadius: 1,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: colorScheme.tertiaryFixed.withAlpha(
                                (0.1 * 255).round(),
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.lock,
                              color: colorScheme.tertiaryFixed,
                            ),
                          ),
                          const SizedBox(width: 15),
                          Text(
                            appText.changePassword,
                            style: textTheme.bodyLarge!.copyWith(
                              color: colorScheme.onSecondaryContainer,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.arrow_forward_ios,
                            color: colorScheme.tertiaryFixed.withAlpha(
                              (0.5 * 255).round(),
                            ),
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  Text(
                    appText.appPreferences,
                    style: textTheme.bodySmall!.copyWith(
                      color: colorScheme.tertiaryFixed,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 15,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha((0.08 * 255).round()),
                          blurRadius: 12,
                          spreadRadius: 1,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildSettingsTile(
                          icon: Icons.language,
                          title: appText.language,
                          // Dynamic Subtitle
                          subtitle: currentLanguage == AppLanguageType.english
                              ? "English"
                              : appText.bangla,
                          colorScheme: colorScheme,
                          textTheme: textTheme,
                          // Open Dialog on Tap
                          onTap: () => _showLanguageDialog(
                            colorScheme,
                            textTheme,
                            currentLanguage,
                            appText,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 50),
                          child: Divider(
                            thickness: .5,
                            color: colorScheme.secondaryFixedDim.withAlpha(
                              (0.2 * 255).round(),
                            ),
                          ),
                        ),
                        _buildSettingsTile(
                          icon: Icons.dns_rounded,
                          title: "Server Connect",
                          subtitle: "Reconnect",
                          colorScheme: colorScheme,
                          textTheme: textTheme,
                          onTap: () => Navigator.of(context).push(
                            FadeRoute(page: ServerConnect(isSettings: true)),
                          ),
                        ),
                        // _buildSettingsTile(
                        //   icon: Icons.notifications,
                        //   title: "Notifications",
                        //   subtitle: "On",
                        //   colorScheme: colorScheme,
                        //   textTheme: textTheme,
                        // ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),
                  AppButton(
                    label: "Logout",
                    onPressed: () async {
                      try {
                        setState(() => _loading = true);

                        await ref.read(authProvider.notifier).logout();

                        if (!mounted) return;

                        Navigator.of(
                          context,
                        ).pushReplacement(ScaleRoute(page: LoginScreen()));
                      } catch (e) {
                        debugPrint("Logout failed: $e");
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Failed to logout. Try again."),
                            ),
                          );
                        }
                      } finally {
                        if (mounted) setState(() => _loading = false);
                      }
                    },
                    bgColor: colorScheme.tertiaryFixed,
                    textColor: colorScheme.surface,
                    borderRadius: BorderRadius.circular(15),
                    loaderColor: colorScheme.surface,
                    loading: _loading,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showLanguageDialog(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLanguageType currentLanguage,
    AppLocalizations appText,
  ) async {
    await showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: colorScheme.surface,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appText.selectLanguage,
                  style: textTheme.headlineMedium!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 20),
                _buildLanguageOption(
                  context: context,
                  title: "English",
                  value: AppLanguageType.english,
                  groupValue: currentLanguage,
                  colorScheme: colorScheme,
                  textTheme: textTheme,
                ),
                const SizedBox(height: 10),
                _buildLanguageOption(
                  context: context,
                  title: "Bangla",
                  value: AppLanguageType.bangla,
                  groupValue: currentLanguage,
                  colorScheme: colorScheme,
                  textTheme: textTheme,
                ),
                const SizedBox(height: 15),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      appText.cancel,
                      style: TextStyle(color: colorScheme.secondaryFixedDim),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLanguageOption({
    required BuildContext context,
    required String title,
    required AppLanguageType value,
    required AppLanguageType groupValue,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    final isSelected = value == groupValue;
    return InkWell(
      onTap: () {
        // Update Language Provider
        ref.read(languageProvider.notifier).state = value;
        Navigator.pop(context);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primary.withAlpha((0.1 * 255).round())
              : colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: colorScheme.primary, width: 1)
              : Border.all(color: Colors.transparent),
        ),
        child: Row(
          children: [
            Text(
              title,
              style: textTheme.bodyLarge!.copyWith(
                color: isSelected
                    ? colorScheme.primary
                    : colorScheme.onSecondaryContainer,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            const Spacer(),
            if (isSelected)
              Icon(Icons.check_circle, color: colorScheme.primary, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.tertiaryFixed.withAlpha((0.1 * 255).round()),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: colorScheme.tertiaryFixed),
            ),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.bodyLarge!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle,
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.secondaryFixedDim,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Icon(
              Icons.arrow_forward_ios,
              color: colorScheme.tertiaryFixed.withAlpha((0.5 * 255).round()),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  final ColorScheme colorScheme;
  final TextTheme textTheme;
  final String token;
  final TextEditingController oldPassController;
  final TextEditingController newPassController;
  final TextEditingController confirmPassController;

  const _ChangePasswordDialog({
    required this.token,
    required this.colorScheme,
    required this.textTheme,
    required this.oldPassController,
    required this.newPassController,
    required this.confirmPassController,
  });

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  bool obscureOld = true;
  bool obscureNew = true;
  bool obscureConfirm = true;
  String? confirmPassError;

  void _validatePasswords() {
    setState(() {
      if (widget.confirmPassController.text.isEmpty) {
        confirmPassError = null;
      } else if (widget.confirmPassController.text !=
          widget.newPassController.text) {
        confirmPassError = "Passwords do not match";
      } else {
        confirmPassError = null;
      }
    });
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool isObscured,
    required VoidCallback onToggleVisibility,
    String? errorText,
  }) {
    return TextField(
      controller: controller,
      obscureText: isObscured,
      onChanged: (_) => _validatePasswords(),
      style: widget.textTheme.bodyMedium!.copyWith(
        color: widget.colorScheme.primary,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: widget.colorScheme.tertiaryFixed,
          fontSize: 14,
        ),
        filled: true,
        fillColor: widget.colorScheme.surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        suffixIcon: IconButton(
          icon: Icon(
            isObscured ? Icons.visibility_off : Icons.visibility,
            color: widget.colorScheme.tertiaryFixed,
          ),
          onPressed: onToggleVisibility,
        ),
        errorText: errorText,
        errorStyle: TextStyle(color: widget.colorScheme.error, fontSize: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: widget.colorScheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: widget.colorScheme.error, width: 1.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: widget.colorScheme.error, width: 1.5),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    AppLocalizations appText = AppLocalizations.of(context)!;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: widget.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appText.changePassword,
              style: widget.textTheme.headlineMedium!.copyWith(
                color: widget.colorScheme.onSecondaryContainer,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 20),

            // OLD PASSWORD
            _buildPasswordField(
              controller: widget.oldPassController,
              label: "Old Password",
              isObscured: obscureOld,
              onToggleVisibility: () =>
                  setState(() => obscureOld = !obscureOld),
            ),
            const SizedBox(height: 15),

            // NEW PASSWORD
            _buildPasswordField(
              controller: widget.newPassController,
              label: "New Password",
              isObscured: obscureNew,
              onToggleVisibility: () =>
                  setState(() => obscureNew = !obscureNew),
            ),
            const SizedBox(height: 15),

            // CONFIRM PASSWORD
            _buildPasswordField(
              controller: widget.confirmPassController,
              label: "Confirm Password",
              isObscured: obscureConfirm,
              errorText: confirmPassError,
              onToggleVisibility: () =>
                  setState(() => obscureConfirm = !obscureConfirm),
            ),

            const SizedBox(height: 25),

            // ACTIONS
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    appText.cancel,
                    style: TextStyle(
                      color: widget.colorScheme.secondaryFixedDim,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () async {
                    // Validation
                    if (widget.oldPassController.text.isEmpty) {
                      CustomSnackBar.showError(
                        context,
                        "Please enter your old password",
                      );
                      return;
                    }

                    if (widget.newPassController.text.isEmpty) {
                      CustomSnackBar.showError(
                        context,
                        "Please enter a new password",
                      );
                      return;
                    }

                    if (widget.newPassController.text !=
                        widget.confirmPassController.text) {
                      setState(() {
                        confirmPassError = "Passwords do not match";
                      });
                      return;
                    }

                    ApiResult apiResult = await SettingsRepo().changePassword(
                      oldPassword: widget.oldPassController.text,
                      newPassword: widget.newPassController.text,
                      token: widget.token,
                    );

                    Navigator.pop(context, apiResult.isSuccess);
                    if (apiResult.isSuccess) {
                      CustomSnackBar.showSuccess(
                        context,
                        "Password changed successfully.",
                      );
                    } else {
                      CustomSnackBar.showError(
                        context,
                        apiResult.errorMessage ?? "Failed to change password.",
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.colorScheme.primary,
                    foregroundColor: widget.colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(appText.update),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
