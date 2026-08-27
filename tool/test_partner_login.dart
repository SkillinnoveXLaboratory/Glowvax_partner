// Run: dart run tool/test_partner_login.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

const base = 'https://glow.digitalleadpro.com/api/v1';
const phone = '9876543103';
const otp = '123456';

Future<void> main() async {
  for (final otp in ['123456', '000000']) {
    print('=== VERIFY without send ($otp) ===');
    final v = await http.post(
      Uri.parse('$base/auth/verify-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phone': phone, 'otp': otp}),
    );
    print('${v.statusCode} ${v.body}');
  }

  print('\n=== SEND OTP for $phone ===');
  final s = await http.post(
    Uri.parse('$base/auth/send-otp'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'phone': phone}),
  );
  print('${s.statusCode} ${s.body}');
  final sendData = jsonDecode(s.body) as Map<String, dynamic>;
  final returnedOtp = (sendData['data'] as Map?)?['otp'];
  if (returnedOtp != null) print('Returned OTP: $returnedOtp');

  print('\n=== VERIFY after send (123456) ===');
  final v2 = await http.post(
    Uri.parse('$base/auth/verify-otp'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'phone': phone, 'otp': '123456'}),
  );
  print('${v2.statusCode} ${v2.body}');

  if (v2.statusCode >= 200 && v2.statusCode < 300) {
    await _probeSession(jsonDecode(v2.body) as Map<String, dynamic>);
  }
}

Future<void> _probeSession(Map<String, dynamic> v) async {
  final data = v['data'] as Map<String, dynamic>;
  final token = data['accessToken'] as String;
  print('\nVerify data keys: ${data.keys.toList()}');
  if (data['user'] != null) {
    print('user in verify response: ${jsonEncode(data['user'])}');
  }
  if (data['partnerId'] != null) {
    print('partnerId in verify response: ${data['partnerId']}');
  }

  print('\n=== GET /users/me ===');
  final me = await http.get(
    Uri.parse('$base/users/me'),
    headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
  );
  print('Status: ${me.statusCode}');
  print(me.body);

  final user = (jsonDecode(me.body) as Map)['data'] as Map<String, dynamic>;
  final partnerId = user['partnerId']?.toString();
  final userId = user['_id']?.toString();
  print('\nuser.partnerId = $partnerId');
  print('user._id = $userId');

  for (final id in [partnerId, userId, '6a4355795d9035bf760568df']) {
    if (id == null) continue;
    print('\n=== GET /partners/$id ===');
    final p = await http.get(
      Uri.parse('$base/partners/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    print('Status: ${p.statusCode}');
    print(p.body.length > 500 ? '${p.body.substring(0, 500)}...' : p.body);
  }
}
