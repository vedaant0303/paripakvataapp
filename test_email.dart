import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

/// Quick test to verify Gmail SMTP is working
///
/// HOW TO USE:
/// 1. Update the email and password below
/// 2. Run: dart run test_email.dart
/// 3. Check if email is received
///
void main() async {
  print('');
  print('═══════════════════════════════════════');
  print('🧪 EMAIL CONFIGURATION TEST');
  print('═══════════════════════════════════════');
  print('');

  // ⚠️ UPDATE THESE WITH YOUR CREDENTIALS
  const String senderEmail = '10.vedaantambolkaryhs@gmail.com';
  const String appPassword = 'abcdefghijklmnop'; // ← UPDATE THIS!
  const String testRecipient = 'your-test-email@gmail.com'; // ← UPDATE THIS!

  print('📧 Sender: $senderEmail');
  print('📥 Recipient: $testRecipient');
  print('🔑 Password: ${appPassword.substring(0, 4)}************');
  print('');
  print('⏳ Sending test email...');
  print('');

  try {
    // Configure Gmail SMTP
    final smtpServer = gmail(senderEmail, appPassword);

    // Create test email
    final message = Message()
      ..from = Address(senderEmail, 'Paripakvata Test')
      ..recipients.add(testRecipient)
      ..subject = '🧪 Test Email - Paripakvata Configuration'
      ..html = '''
<!DOCTYPE html>
<html>
<head>
  <style>
    body {
      font-family: Arial, sans-serif;
      background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
      padding: 20px;
    }
    .container {
      max-width: 600px;
      margin: 0 auto;
      background: white;
      border-radius: 20px;
      padding: 40px;
      box-shadow: 0 10px 40px rgba(0,0,0,0.2);
    }
    .success {
      background: #d4edda;
      color: #155724;
      padding: 20px;
      border-radius: 10px;
      border: 2px solid #28a745;
      text-align: center;
    }
    h1 {
      color: #667eea;
      margin: 0 0 20px 0;
    }
    .emoji {
      font-size: 48px;
      margin-bottom: 20px;
    }
  </style>
</head>
<body>
  <div class="container">
    <div class="emoji">✅</div>
    <h1>Email Configuration Successful!</h1>
    <div class="success">
      <h2>🎉 Great News!</h2>
      <p><strong>Your Gmail SMTP is configured correctly!</strong></p>
      <p>This means your Paripakvata app can now send Patient ID emails successfully.</p>
    </div>
    <hr style="margin: 30px 0; border: 1px solid #eee;">
    <h3>✅ What Works Now:</h3>
    <ul>
      <li>✅ Gmail SMTP connection established</li>
      <li>✅ App password is valid</li>
      <li>✅ Email sending is functional</li>
      <li>✅ Ready to send Patient ID emails</li>
    </ul>
    <h3>🎯 Next Steps:</h3>
    <ol>
      <li>Run <code>fix_patient_id_system_complete.sql</code> in Supabase</li>
      <li>Restart your Flutter app</li>
      <li>Test patient signup</li>
      <li>Check for welcome email with Patient ID</li>
    </ol>
    <p style="margin-top: 30px; color: #666; font-size: 12px;">
      This is an automated test email from Paripakvata Email Configuration Test
    </p>
  </div>
</body>
</html>
      ''';

    // Send the email
    final sendReport = await send(message, smtpServer);

    print('═══════════════════════════════════════');
    print('✅ SUCCESS!');
    print('═══════════════════════════════════════');
    print('');
    print('📧 Email sent successfully!');
    print('📊 Details: ${sendReport.toString()}');
    print('');
    print('✅ What this means:');
    print('   - Gmail SMTP is working correctly');
    print('   - Your app password is valid');
    print('   - Email configuration is correct');
    print('');
    print('🎯 Next steps:');
    print('   1. Check your inbox: $testRecipient');
    print('   2. Look in SPAM folder if not in inbox');
    print('   3. If email received, your system is ready!');
    print('   4. Run fix_patient_id_system_complete.sql');
    print('   5. Test patient signup in app');
    print('');
    print('═══════════════════════════════════════');
  } on MailerException catch (e) {
    print('═══════════════════════════════════════');
    print('❌ EMAIL SENDING FAILED');
    print('═══════════════════════════════════════');
    print('');
    print('Error: ${e.message}');
    print('');

    if (e.message.contains('Invalid credentials') ||
        e.message.contains('Authentication failed')) {
      print('🔴 PROBLEM: Gmail App Password is Invalid');
      print('');
      print('🔧 SOLUTION:');
      print('   1. Go to: https://myaccount.google.com');
      print('   2. Security → 2-Step Verification');
      print('   3. App passwords → Generate new password');
      print('   4. Copy the 16-character password');
      print('   5. Update this file with new password');
      print('   6. Run this test again');
      print('');
    } else if (e.message.contains('Connection') ||
        e.message.contains('timeout')) {
      print('🔴 PROBLEM: Network/Connection Issue');
      print('');
      print('🔧 SOLUTION:');
      print('   1. Check your internet connection');
      print('   2. Try different network (WiFi/Mobile)');
      print('   3. Check if SMTP port 587 is blocked');
      print('   4. Disable VPN if using one');
      print('');
    } else {
      print('🔴 PROBLEM: Unknown Error');
      print('');
      print('🔧 SOLUTIONS TO TRY:');
      print('   1. Verify sender email is correct');
      print('   2. Verify recipient email is valid');
      print('   3. Generate new Gmail app password');
      print('   4. Check Gmail security settings');
      print('');
    }

    print('📋 Full error details:');
    print(e.toString());
    print('');
    print('═══════════════════════════════════════');
  } catch (e) {
    print('═══════════════════════════════════════');
    print('❌ UNEXPECTED ERROR');
    print('═══════════════════════════════════════');
    print('');
    print('Error: $e');
    print('');
    print('🔧 Make sure you have:');
    print('   1. mailer package installed (flutter pub get)');
    print('   2. Internet connection active');
    print('   3. Valid Gmail credentials');
    print('');
    print('═══════════════════════════════════════');
  }
}
