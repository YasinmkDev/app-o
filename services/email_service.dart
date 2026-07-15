import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import '../global/global_vars.dart';
import '../repositories/mail_server/mail_server_repository.dart';
import 'log_service.dart';

class EmailService {
  final MailServerRepository _repository = MailServerRepository();

  /// Get the default mail server (first one with defaultAccount=true, or first one)
  Future<Map<String, dynamic>?> _getDefaultMailServer() async {
    try {
      final branchIdValue = signedBranch?['branchId'] ?? branchId;
      if (branchIdValue == null || branchIdValue.toString().isEmpty) {
        return null;
      }

      final mailServers = await _repository.getAllByBranchId(
        branchId: branchIdValue.toString(),
      );

      if (mailServers.isEmpty) return null;

      // Try to find one with defaultAccount = true
      final defaultServer = mailServers.firstWhere(
        (server) => server['defaultAccount'] == true,
        orElse: () => null,
      );

      // If found, return it; otherwise return the first one
      return defaultServer ?? mailServers.first;
    } catch (e) {
      await LogService()
          .log('ERROR', 'Get default mail server', stackTrace: e.toString());
      return null;
    }
  }

  /// Send email using SMTP configuration
  Future<bool> sendEmail({
    required String to,
    required String subject,
    required String body,
    String? htmlBody,
    List<Attachment>? attachments,
    Map<String, dynamic>? mailServerConfig,
  }) async {
    try {
      // Get mail server config if not provided
      Map<String, dynamic>? config = mailServerConfig;
      if (config == null) {
        config = await _getDefaultMailServer();
        if (config == null) {
          throw Exception('No mail server configured');
        }
      }

      // Check if using SendGrid
      final useSendgrid = config['useSendgridEmails'] == true;
      if (useSendgrid) {
        return await _sendViaSendGrid(
          config: config,
          to: to,
          subject: subject,
          body: body,
          htmlBody: htmlBody,
          attachments: attachments,
        );
      }

      // Use SMTP
      return await _sendViaSMTP(
        config: config,
        to: to,
        subject: subject,
        body: body,
        htmlBody: htmlBody,
        attachments: attachments,
      );
    } catch (e) {
      await LogService().log('ERROR', 'Send email', stackTrace: e.toString());
      rethrow;
    }
  }

  /// Send email via SMTP
  Future<bool> _sendViaSMTP({
    required Map<String, dynamic> config,
    required String to,
    required String subject,
    required String body,
    String? htmlBody,
    List<Attachment>? attachments,
  }) async {
    try {
      final emailUsername = config['emailUsername']?.toString() ?? '';
      final emailPassword = config['emailPassword']?.toString() ?? '';
      final emailServer = config['emailServer']?.toString() ?? 'smtp.gmail.com';
      final emailPort = config['emailPort'] is int
          ? config['emailPort'] as int
          : int.tryParse(config['emailPort']?.toString() ?? '587') ?? 587;
      final emailUseSSL = config['emailUseSSL'] == true;
      final emailSender = config['emailSender']?.toString() ?? emailUsername;

      /// The mailer package: `ssl: true` = immediate TLS (SMTPS), typical for port **465** only.
      /// Port **587** uses plain connect then **STARTTLS** — use `ssl: false`; encryption still applies
      /// when [emailUseSSL] is true (see mailer `SmtpServer` docs). Using `ssl: true` on 587 causes
      /// `HandshakeException: WRONG_VERSION_NUMBER` against most servers.
      final implicitTls =
          emailUseSSL && (emailPort == 465 || emailPort == 2465);

      // Create SMTP server configuration
      SmtpServer smtpServer;

      if (emailServer.toLowerCase().contains('gmail')) {
        smtpServer = SmtpServer(
          'smtp.gmail.com',
          username: emailUsername,
          password: emailPassword,
          port: emailPort,
          ssl: implicitTls,
          allowInsecure: !emailUseSSL,
        );
      } else {
        smtpServer = SmtpServer(
          emailServer,
          username: emailUsername,
          password: emailPassword,
          port: emailPort,
          ssl: implicitTls,
          allowInsecure: !emailUseSSL,
        );
      }

      // Create email message
      final message = Message()
        ..from = Address(emailSender, emailUsername)
        ..recipients.add(to)
        ..subject = subject
        ..text = body;

      if (htmlBody != null && htmlBody.isNotEmpty) {
        message.html = htmlBody;
      }

      if (attachments != null && attachments.isNotEmpty) {
        message.attachments.addAll(attachments);
      }

      // Send email
      final sendReport = await send(message, smtpServer);

      return sendReport.toString().contains('Message sent');
    } catch (e) {
      await LogService()
          .log('ERROR', 'Send email via SMTP', stackTrace: e.toString());
      rethrow;
    }
  }

  /// Send email via SendGrid (if implemented)
  Future<bool> _sendViaSendGrid({
    required Map<String, dynamic> config,
    required String to,
    required String subject,
    required String body,
    String? htmlBody,
    List<Attachment>? attachments,
  }) async {
    // For now, fallback to SMTP
    // SendGrid API integration can be added later if needed
    return await _sendViaSMTP(
      config: config,
      to: to,
      subject: subject,
      body: body,
      htmlBody: htmlBody,
      attachments: attachments,
    );
  }

  /// Send test email
  Future<bool> sendTestEmail({
    required String to,
    required Map<String, dynamic> mailServerConfig,
  }) async {
    return await sendEmail(
      to: to,
      subject:
          'Test Email from ${mailServerConfig['mailServerName'] ?? 'POS System'}',
      body:
          'This is a test email to verify your mail server configuration is working correctly.',
      htmlBody: '''
      <html>
        <body>
          <h2>Test Email</h2>
          <p>This is a test email to verify your mail server configuration is working correctly.</p>
          <p><strong>Mail Server:</strong> ${mailServerConfig['mailServerName'] ?? 'N/A'}</p>
          <p><strong>Server:</strong> ${mailServerConfig['emailServer'] ?? 'N/A'}</p>
          <p><strong>Port:</strong> ${mailServerConfig['emailPort'] ?? 'N/A'}</p>
          <p><strong>SSL:</strong> ${mailServerConfig['emailUseSSL'] == true ? 'Enabled' : 'Disabled'}</p>
          <p>If you received this email, your configuration is working correctly!</p>
        </body>
      </html>
      ''',
      mailServerConfig: mailServerConfig,
    );
  }

  /// Send receipt email with PDF attachment
  Future<bool> sendReceiptEmail({
    required String to,
    required String orderId,
    required String orderNo,
    Uint8List? pdfBytes,
    String? pdfBase64,
    Map<String, dynamic>? mailServerConfig,
  }) async {
    try {
      List<Attachment>? attachments;

      // Convert PDF to attachment if provided
      if (pdfBytes != null) {
        attachments = [
          StreamAttachment(
            Stream.fromIterable([pdfBytes]),
            'receipt_$orderNo.pdf',
          ),
        ];
      } else if (pdfBase64 != null && pdfBase64.isNotEmpty) {
        try {
          final bytes = base64Decode(pdfBase64);
          attachments = [
            StreamAttachment(
              Stream.fromIterable([bytes]),
              'receipt_$orderNo.pdf',
            ),
          ];
        } catch (e) {
          await LogService()
              .log('ERROR', 'Decode PDF base64', stackTrace: e.toString());
        }
      }

      final companyName = defaultCompany?['companyName'] ?? 'Our Company';
      final subject = 'Receipt for Order #$orderNo';
      final body = '''
Dear Customer,

Thank you for your purchase!

Order Number: $orderNo
Order ID: $orderId

Please find your receipt attached to this email.

Thank you for choosing $companyName!

Best regards,
$companyName
      ''';

      final htmlBody = '''
      <html>
        <body style="font-family: Arial, sans-serif;">
          <h2 style="color: #333;">Thank you for your purchase!</h2>
          <p>Dear Customer,</p>
          <p>Thank you for your purchase. Please find your receipt details below:</p>
          <div style="background-color: #f5f5f5; padding: 15px; border-radius: 5px; margin: 20px 0;">
            <p><strong>Order Number:</strong> $orderNo</p>
            <p><strong>Order ID:</strong> $orderId</p>
          </div>
          <p>Please find your receipt attached to this email.</p>
          <p>Thank you for choosing <strong>$companyName</strong>!</p>
          <p>Best regards,<br>$companyName</p>
        </body>
      </html>
      ''';

      return await sendEmail(
        to: to,
        subject: subject,
        body: body,
        htmlBody: htmlBody,
        attachments: attachments,
        mailServerConfig: mailServerConfig,
      );
    } catch (e) {
      await LogService()
          .log('ERROR', 'Send receipt email', stackTrace: e.toString());
      rethrow;
    }
  }
}
