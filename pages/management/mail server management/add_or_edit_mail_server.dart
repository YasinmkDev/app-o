import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/repositories/mail_server/mail_server_repository.dart';
import 'package:resturantpos/services/email_service.dart';
import 'package:resturantpos/services/log_service.dart';
import 'package:resturantpos/widgets/reusable_input.dart';

class AddOrEditMailServerPage extends ConsumerStatefulWidget {
  final Map<String, dynamic>? mailServer;

  const AddOrEditMailServerPage({Key? key, this.mailServer}) : super(key: key);

  @override
  ConsumerState<AddOrEditMailServerPage> createState() =>
      _AddOrEditMailServerPageState();
}

class _AddOrEditMailServerPageState
    extends ConsumerState<AddOrEditMailServerPage> {
  final _formKey = GlobalKey<FormState>();
  final _repository = MailServerRepository();
  bool _isLoading = false;

  // Controllers
  final _mailServerNameController = TextEditingController();
  final _emailPasswordController = TextEditingController();
  final _emailSenderController = TextEditingController();
  final _emailUsernameController = TextEditingController();
  final _emailServerController = TextEditingController();
  final _emailPortController = TextEditingController();
  final _sendgridKeyController = TextEditingController();
  final _jsonFileNameController = TextEditingController();
  final _testEmailController = TextEditingController();

  // Boolean values
  bool _emailUseSSL = true;
  bool _defaultAccount = false;
  bool _useSendgridEmails = false;
  bool _isSendingTestEmail = false;

  // Optional fields
  String? _jsonFile;

  bool get isEditMode => widget.mailServer != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      _populateFields();
    } else {
      // Set default values from global vars
      _emailUsernameController.text = signedUser?.username ?? '';
      if (defaultCompany != null && defaultCompany!['companyEmail'] != null) {
        _emailSenderController.text = defaultCompany!['companyEmail'];
      }
      _emailPortController.text = '587';
      _emailServerController.text = 'smtp.gmail.com';
    }
  }

  void _populateFields() {
    final mailServer = widget.mailServer!;
    _mailServerNameController.text = mailServer['mailServerName'] ?? '';
    _emailPasswordController.text = mailServer['emailPassword'] ?? '';
    _emailSenderController.text = mailServer['emailSender'] ?? '';
    _emailUsernameController.text = mailServer['emailUsername'] ?? '';
    _emailServerController.text = mailServer['emailServer'] ?? '';
    _emailPortController.text = mailServer['emailPort']?.toString() ?? '587';
    _sendgridKeyController.text = mailServer['sendgridKey'] ?? '';
    _jsonFileNameController.text = mailServer['jsonFileName'] ?? '';

    _emailUseSSL = mailServer['emailUseSSL'] ?? true;
    _defaultAccount = mailServer['defaultAccount'] ?? false;
    _useSendgridEmails = mailServer['useSendgridEmails'] ?? false;
    _jsonFile = mailServer['jsonFile'];
  }

  @override
  void dispose() {
    _mailServerNameController.dispose();
    _emailPasswordController.dispose();
    _emailSenderController.dispose();
    _emailUsernameController.dispose();
    _emailServerController.dispose();
    _emailPortController.dispose();
    _sendgridKeyController.dispose();
    _jsonFileNameController.dispose();
    _testEmailController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _buildMailServerData() {
    // Get values from global vars
    final branchIdValue = signedBranch?['branchId'] ?? branchId;
    final companyIdValue = signedBranch?['companyId'] ??
        defaultCompany?['companyId'] ??
        '00000000-0000-0000-0000-000000000000';

    return {
      if (isEditMode) 'mailServerId': widget.mailServer!['mailServerId'],
      'companyId': companyIdValue,
      'mailServerName': _mailServerNameController.text.trim(),
      'emailPassword': _emailPasswordController.text.trim(),
      'emailSender': _emailSenderController.text.trim(),
      'emailUsername': _emailUsernameController.text.trim(),
      'emailServer': _emailServerController.text.trim(),
      'emailPort': int.tryParse(_emailPortController.text.trim()) ?? 587,
      'emailUseSSL': _emailUseSSL,
      'defaultAccount': _defaultAccount,
      'useSendgridEmails': _useSendgridEmails,
      'sendgridKey': _sendgridKeyController.text.trim().isEmpty
          ? null
          : _sendgridKeyController.text.trim(),
      'jsonFile': _jsonFile,
      'jsonFileName': _jsonFileNameController.text.trim().isEmpty
          ? null
          : _jsonFileNameController.text.trim(),
      'employeeId': signedUser?.employeeId ?? nullId,
      'branchId': branchIdValue ?? nullId,
    };
  }

  Future<void> _saveMailServer() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validate port number
    final port = int.tryParse(_emailPortController.text.trim());
    if (port == null || port < 1 || port > 65535) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: LocaleText('invalid_port_number'),
          backgroundColor: kRedColor,
        ),
      );
      return;
    }

    // Validate email format for sender
    if (!_emailSenderController.text.trim().contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: LocaleText('invalid_email_format'),
          backgroundColor: kRedColor,
        ),
      );
      return;
    }

    // Validate branch ID from global vars
    final branchIdValue = signedBranch?['branchId'] ?? branchId;
    if (branchIdValue == null || branchIdValue.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: LocaleText('please_select_a_branch'),
          backgroundColor: kRedColor,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final mailServerData = _buildMailServerData();
      Map<String, dynamic> result;

      if (isEditMode) {
        result = await _repository.update(mailServerData);
      } else {
        result = await _repository.create(mailServerData);
      }

      if (result['isSuccessful'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: LocaleText(isEditMode
                  ? 'mail_server_updated_successfully'
                  : 'mail_server_created_successfully'),
              backgroundColor: kGreenColor,
            ),
          );

          // Show dialog asking if user wants to send test email
          final shouldSendEmail = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const LocaleText('send_test_email'),
              content: const LocaleText('do_you_want_to_send_test_email'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const LocaleText('no'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                  ),
                  child: const LocaleText('yes'),
                ),
              ],
            ),
          );

          if (shouldSendEmail == true) {
            // Show dialog to enter test email address
            await _showTestEmailDialog();
          } else {
            Navigator.pop(context, true);
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: LocaleText(result['message'] ??
                  (isEditMode
                      ? 'failed_to_update_mail_server'
                      : 'failed_to_create_mail_server')),
              backgroundColor: kRedColor,
            ),
          );
        }
      }
    } catch (e) {
      await LogService()
          .log('ERROR', 'Save mail server', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocaleText('error'),
            backgroundColor: kRedColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildResponsiveRow({
    required double screenWidth,
    required List<Widget> children,
    bool fullWidth = false,
  }) {
    if (fullWidth || screenWidth < 600) {
      final spaced = <Widget>[];
      for (var i = 0; i < children.length; i++) {
        if (i > 0) spaced.add(const SizedBox(height: 14));
        spaced.add(children[i]);
      }
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: spaced);
    }

    int columns = screenWidth > 1200 ? 3 : 2;
    List<Widget> rows = [];
    for (int i = 0; i < children.length; i += columns) {
      List<Widget> rowChildren = [];
      for (int j = 0; j < columns && i + j < children.length; j++) {
        rowChildren.add(Expanded(child: children[i + j]));
        if (j < columns - 1 && i + j < children.length - 1) {
          rowChildren.add(const SizedBox(width: 16));
        }
      }
      rows.add(Row(children: rowChildren));
      if (i + columns < children.length) {
        rows.add(const SizedBox(height: 14));
      }
    }
    return Column(children: rows);
  }

  Future<void> _sendTestEmail() async {
    final testEmail = _testEmailController.text.trim();
    if (testEmail.isEmpty || !testEmail.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: LocaleText('please_enter_valid_email_address'),
          backgroundColor: kRedColor,
        ),
      );
      return;
    }

    setState(() => _isSendingTestEmail = true);

    try {
      final mailServerConfig = _buildMailServerData();
      final emailService = EmailService();

      final success = await emailService.sendTestEmail(
        to: testEmail,
        mailServerConfig: mailServerConfig,
      );

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: LocaleText('test_email_sent_successfully'),
              backgroundColor: kGreenColor,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: LocaleText('failed_to_send_test_email'),
              backgroundColor: kRedColor,
            ),
          );
        }
      }
    } catch (e) {
      await LogService()
          .log('ERROR', 'Send test email', stackTrace: e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                '${Locales.string(context, 'error_sending_test_email')}: ${e.toString()}'),
            backgroundColor: kRedColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSendingTestEmail = false);
      }
    }
  }

  Future<void> _showTestEmailDialog() async {
    _testEmailController.clear();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocaleText('send_test_email'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LocaleText(
              'enter_test_email_address',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _testEmailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText:
                    Locales.string(context, 'test_email_address'),
                hintText: 'example@email.com',
                border: OutlineInputBorder(
                  borderRadius: appSurfaceRadius,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const LocaleText('cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final t = _testEmailController.text.trim();
              if (t.isEmpty || !t.contains('@')) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content:
                        LocaleText('please_enter_valid_email_address'),
                    backgroundColor: kRedColor,
                  ),
                );
                return;
              }
              Navigator.pop(context);
              await _sendTestEmail();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
            ),
            child: const LocaleText('send_test'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor:
            isDark ? theme.appBarTheme.backgroundColor : kWhiteColor,
        foregroundColor:
            isDark ? theme.textTheme.titleLarge?.color : kTextColor,
        title: LocaleText(
          isEditMode ? 'edit_mail_server' : 'create_mail_server',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? theme.textTheme.titleLarge?.color : kTextColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(kPaddingMedium),
          children: [
            _buildResponsiveRow(
              screenWidth: screenWidth,
              children: [
                ReusableInput(
                  controller: _mailServerNameController,
                  labelText: 'mail_server_name',
                  errorText:
                      Locales.string(context, 'mail_server_name_cant_be_empty'),
                ),
                ReusableInput(
                  controller: _emailServerController,
                  labelText: 'email_server',
                  errorText:
                      Locales.string(context, 'email_server_cant_be_empty'),
                ),
              ],
            ),
            sizedBoxHeight(14),
            _buildResponsiveRow(
              screenWidth: screenWidth,
              children: [
                ReusableInput(
                  controller: _emailPortController,
                  labelText: 'email_port',
                  keyboardType: TextInputType.number,
                  errorText:
                      Locales.string(context, 'email_port_cant_be_empty'),
                ),
                ReusableInput(
                  controller: _emailUsernameController,
                  labelText: 'email_username',
                  errorText:
                      Locales.string(context, 'email_username_cant_be_empty'),
                ),
              ],
            ),
            sizedBoxHeight(14),
            _buildResponsiveRow(
              screenWidth: screenWidth,
              children: [
                ReusableInput(
                  controller: _emailPasswordController,
                  labelText: 'email_password',
                  eyeVisible: true,
                  errorText:
                      Locales.string(context, 'email_password_cant_be_empty'),
                ),
                ReusableInput(
                  controller: _emailSenderController,
                  labelText: 'email_sender',
                  errorText:
                      Locales.string(context, 'email_sender_cant_be_empty'),
                ),
              ],
            ),
            sizedBoxHeight(14),
            // Switches
            SwitchListTile(
              title: const LocaleText('email_use_ssl'),
              value: _emailUseSSL,
              onChanged: (value) {
                setState(() {
                  _emailUseSSL = value;
                });
              },
            ),
            SwitchListTile(
              title: const LocaleText('default_account'),
              value: _defaultAccount,
              onChanged: (value) {
                setState(() {
                  _defaultAccount = value;
                });
              },
            ),
            SwitchListTile(
              title: const LocaleText('use_sendgrid_emails'),
              value: _useSendgridEmails,
              onChanged: (value) {
                setState(() {
                  _useSendgridEmails = value;
                });
              },
            ),
            sizedBoxHeight(14),
            // Sendgrid key (conditional)
            if (_useSendgridEmails)
              _buildResponsiveRow(
                screenWidth: screenWidth,
                children: [
                  ReusableInput(
                    controller: _sendgridKeyController,
                    labelText: 'sendgrid_key',
                    eyeVisible: true,
                  ),
                ],
              ),
            sizedBoxHeight(14),
            // Optional fields
            _buildResponsiveRow(
              screenWidth: screenWidth,
              children: [
                ReusableInput(
                  controller: _jsonFileNameController,
                  labelText: 'json_file_name',
                ),
              ],
            ),
            sizedBoxHeight(20),
            // Test Email — theme-aware panel
            DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHigh,
                borderRadius: appSurfaceRadius,
                border: Border.all(
                  color: theme.colorScheme.outlineVariant
                      .withValues(alpha: 0.55),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(kPaddingMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.email_outlined,
                          color: theme.colorScheme.primary,
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        LocaleText(
                          'test_email',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (screenWidth < 560) ...[
                      TextField(
                        controller: _testEmailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: Locales.string(
                              context, 'test_email_address'),
                          hintText: 'example@email.com',
                          filled: true,
                          fillColor: theme.colorScheme.surface,
                          border: OutlineInputBorder(
                            borderRadius: appSurfaceRadius,
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed:
                              _isSendingTestEmail ? null : _sendTestEmail,
                          icon: _isSendingTestEmail
                              ? SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CupertinoActivityIndicator(
                                    color:
                                        theme.colorScheme.onPrimary,
                                  ),
                                )
                              : Icon(Icons.send,
                                  size: 18,
                                  color: theme.colorScheme.onPrimary),
                          label: LocaleText(
                            _isSendingTestEmail ? 'sending' : 'send_test',
                            style: TextStyle(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                            padding: EdgeInsets.symmetric(
                              horizontal: kPaddingMedium,
                              vertical: 14,
                            ),
                          ),
                        ),
                      ),
                    ] else ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _testEmailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: Locales.string(
                                    context, 'test_email_address'),
                                hintText: 'example@email.com',
                                filled: true,
                                fillColor: theme.colorScheme.surface,
                                border: OutlineInputBorder(
                                  borderRadius: appSurfaceRadius,
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Padding(
                            padding: EdgeInsets.only(top: 6),
                            child: ElevatedButton.icon(
                              onPressed:
                                  _isSendingTestEmail ? null : _sendTestEmail,
                              icon: _isSendingTestEmail
                                  ? SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CupertinoActivityIndicator(
                                        color:
                                            theme.colorScheme.onPrimary,
                                      ),
                                    )
                                  : Icon(Icons.send,
                                      size: 18,
                                      color: theme.colorScheme.onPrimary),
                              label: LocaleText(
                                _isSendingTestEmail
                                    ? 'sending'
                                    : 'send_test',
                                style: TextStyle(
                                  color: theme.colorScheme.onPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.colorScheme.primary,
                                foregroundColor: theme.colorScheme.onPrimary,
                                padding: EdgeInsets.symmetric(
                                  horizontal: kPaddingMedium,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveMailServer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: appSurfaceRadius,
                  ),
                ),
                child: _isLoading
                    ? const CupertinoActivityIndicator(color: kWhiteColor)
                    : LocaleText(
                        isEditMode ? 'update' : 'create',
                        style: const TextStyle(
                          color: kWhiteColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
