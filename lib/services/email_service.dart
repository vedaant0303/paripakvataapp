import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class EmailService {
  // SMTP Configuration for sending emails
  static const String _senderEmail = '10.vedaantambolkaryhs@gmail.com';
  static const String _senderPassword =
      'abcdefghijklmnop'; // Your actual app password

  /// Send welcome email to patient with unique ID
  ///
  /// To use Gmail SMTP:
  /// 1. Go to Google Account Settings
  /// 2. Enable 2-Step Verification
  /// 3. Generate App Password (not your regular Gmail password)
  /// 4. Replace _senderPassword with the generated app password
  static Future<bool> sendWelcomeEmail({
    required String recipientEmail,
    required String patientName,
    required String uniquePatientId,
  }) async {
    try {
      // Create SMTP server configuration
      final smtpServer = gmail(_senderEmail, _senderPassword);
      // Alternative for other SMTP servers:
      // final smtpServer = SmtpServer(
      //   _smtpHost,
      //   port: _smtpPort,
      //   username: _senderEmail,
      //   password: _senderPassword,
      //   ssl: false,
      //   allowInsecure: true,
      // );

      // Create email message
      final message = Message()
        ..from = Address(_senderEmail, 'Paripakvata Team')
        ..recipients.add(recipientEmail)
        ..subject = '🎉 Welcome to Paripakvata - Your Journey Begins!'
        ..html = _buildWelcomeEmailHtml(
            patientName, uniquePatientId, recipientEmail);

      // Send email
      final sendReport = await send(message, smtpServer);
      print('✅ Welcome email sent: ${sendReport.toString()}');
      return true;
    } catch (e) {
      print('❌ Error sending welcome email: $e');
      return false;
    }
  }

  /// Build HTML email template
  static String _buildWelcomeEmailHtml(
      String patientName, String uniquePatientId, String recipientEmail) {
    return '''
<!DOCTYPE html>
<html>
<head>
    <style>
        body {
            font-family: 'Arial', sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            margin: 0;
            padding: 20px;
        }
        .container {
            max-width: 600px;
            margin: 0 auto;
            background: white;
            border-radius: 20px;
            overflow: hidden;
            box-shadow: 0 10px 40px rgba(0,0,0,0.2);
        }
        .header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            padding: 40px 20px;
            text-align: center;
            color: white;
        }
        .header h1 {
            margin: 0;
            font-size: 32px;
        }
        .logo {
            font-size: 60px;
            margin-bottom: 10px;
        }
        .content {
            padding: 40px 30px;
        }
        .greeting {
            font-size: 24px;
            color: #333;
            margin-bottom: 20px;
        }
        .message {
            font-size: 16px;
            color: #666;
            line-height: 1.6;
            margin-bottom: 30px;
        }
        .patient-id-box {
            background: linear-gradient(135deg, #84fab0 0%, #8fd3f4 100%);
            border-radius: 15px;
            padding: 30px;
            text-align: center;
            margin: 30px 0;
            box-shadow: 0 5px 20px rgba(0,0,0,0.1);
        }
        .patient-id-label {
            font-size: 14px;
            color: #333;
            font-weight: bold;
            margin-bottom: 10px;
            text-transform: uppercase;
            letter-spacing: 1px;
        }
        .patient-id {
            font-size: 36px;
            font-weight: bold;
            color: #2d3748;
            letter-spacing: 4px;
            font-family: 'Courier New', monospace;
            margin: 10px 0;
        }
        .important-note {
            background: #fff3cd;
            border-left: 4px solid #ffc107;
            padding: 15px;
            margin: 20px 0;
            border-radius: 5px;
        }
        .important-note strong {
            color: #856404;
        }
        .features {
            background: #f8f9fa;
            padding: 20px;
            border-radius: 10px;
            margin: 20px 0;
        }
        .features h3 {
            color: #667eea;
            margin-top: 0;
        }
        .features ul {
            list-style: none;
            padding: 0;
        }
        .features li {
            padding: 8px 0;
            color: #555;
        }
        .features li:before {
            content: "✓ ";
            color: #4caf50;
            font-weight: bold;
            margin-right: 10px;
        }
        .footer {
            background: #f8f9fa;
            padding: 30px;
            text-align: center;
            color: #666;
            font-size: 14px;
        }
        .cta-button {
            display: inline-block;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 15px 40px;
            text-decoration: none;
            border-radius: 25px;
            margin: 20px 0;
            font-weight: bold;
            box-shadow: 0 5px 15px rgba(102, 126, 234, 0.4);
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <div class="logo">🤰💝</div>
            <h1>Welcome to Paripakvata</h1>
            <p style="margin: 10px 0 0 0; opacity: 0.9;">Your Pregnancy Wellness Companion</p>
        </div>
        
        <div class="content">
            <div class="greeting">Hello $patientName! 👋</div>
            
            <div class="message">
                We're thrilled to have you join the Paripakvata family! Your journey to a healthy and happy pregnancy starts here. We're here to support you every step of the way.
            </div>
            
            <div class="patient-id-box">
                <div class="patient-id-label">🔑 Your Unique Patient ID</div>
                <div class="patient-id">$uniquePatientId</div>
                <p style="margin: 15px 0 0 0; color: #555; font-size: 14px;">
                    Save this ID - you'll need it for doctor access!
                </p>
            </div>
            
            <div class="important-note">
                <strong>⚠️ Important:</strong> This unique Patient ID allows your healthcare provider to access your health records and provide personalized care. Keep it safe and share it only with your trusted doctors.
            </div>
            
            <div class="features">
                <h3>🌟 What You Can Do with Paripakvata:</h3>
                <ul>
                    <li>Track your pregnancy week by week</li>
                    <li>Get personalized AI-powered diet plans</li>
                    <li>Practice safe prenatal yoga exercises</li>
                    <li>Enjoy relaxing music therapy</li>
                    <li>Read informative pregnancy books</li>
                    <li>Schedule video consultations with doctors</li>
                    <li>Upload and manage your medical reports</li>
                </ul>
            </div>
            
            <div style="text-align: center;">
                <a href="#" class="cta-button">Start Your Journey</a>
            </div>
            
            <div class="message" style="margin-top: 30px;">
                If you have any questions or need assistance, feel free to reach out to us. We're here to help!
            </div>
        </div>
        
        <div class="footer">
            <p><strong>Paripakvata Team</strong></p>
            <p>Your Trusted Partner in Maternal Health</p>
            <p style="margin-top: 20px; color: #999; font-size: 12px;">
                This email was sent to $recipientEmail<br>
                © 2025 Paripakvata. All rights reserved.
            </p>
        </div>
    </div>
</body>
</html>
    ''';
  }

  /// Send patient ID sharing notification to doctor
  static Future<bool> sendDoctorPatientAddedEmail({
    required String doctorEmail,
    required String doctorName,
    required String patientName,
    required String patientId,
  }) async {
    try {
      final smtpServer = gmail(_senderEmail, _senderPassword);

      final message = Message()
        ..from = Address(_senderEmail, 'Paripakvata System')
        ..recipients.add(doctorEmail)
        ..subject = '✅ Patient Added Successfully - $patientName'
        ..html = '''
<!DOCTYPE html>
<html>
<body style="font-family: Arial, sans-serif; padding: 20px;">
    <h2 style="color: #667eea;">Patient Added to Your Dashboard</h2>
    <p>Dear Dr. $doctorName,</p>
    <p>You have successfully added a new patient to your dashboard:</p>
    <div style="background: #f0f4ff; padding: 20px; border-radius: 10px; margin: 20px 0;">
        <strong>Patient Name:</strong> $patientName<br>
        <strong>Patient ID:</strong> $patientId
    </div>
    <p>You can now access this patient's reports and diet plans from your dashboard.</p>
    <p>Best regards,<br>Paripakvata Team</p>
</body>
</html>
        ''';

      await send(message, smtpServer);
      return true;
    } catch (e) {
      print('Error sending doctor notification: $e');
      return false;
    }
  }
}
