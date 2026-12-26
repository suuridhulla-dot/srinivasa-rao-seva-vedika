import 'dart:async';
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

const String kSupabaseUrl = 'https://zhdqnsoymoubmkywmcnx.supabase.co';

Future<void> sendOtpWithRetry(String phoneE164) async {
  final cleanPhone = phoneE164.replaceAll(' ', '').trim();
  const maxAttempts = 3;

  for (var attempt = 1; attempt <= maxAttempts; attempt++) {
    try {
      await Supabase.instance.client.auth.signInWithOtp(phone: cleanPhone);
      return;
    } on AuthRetryableFetchException catch (e) {
      final isDnsError = e.message.contains('Failed host lookup') ||
          e.message.contains('SocketException');
      if (attempt == maxAttempts || !isDnsError) {
        throw Exception(
          isDnsError
              ? 'సర్వర్ DNS ఇంకా అందుబాటులోకి రాలేదు (కొద్దిసేపటి తర్వాత మళ్లీ ప్రయత్నించండి).'
              : 'OTP పంపలేకపోయాం: ${e.message}',
        );
      }
      await Future.delayed(Duration(seconds: attempt * 3));
    } on SocketException {
      if (attempt == maxAttempts) {
        throw Exception('నెట్‌వర్క్ కనెక్షన్ సమస్య ఉంది. ఇంటర్నెట్ చెక్ చేయండి.');
      }
      await Future.delayed(Duration(seconds: attempt * 3));
    }
  }
}
