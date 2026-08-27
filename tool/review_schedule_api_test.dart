// Tests: partner review reply + staff schedule edit
// Run: dart run tool/review_schedule_api_test.dart
import 'dart:io';
import 'package:glowvax_partner/core/network/api_client.dart';
import 'package:glowvax_partner/core/network/api_constants.dart';
import 'package:glowvax_partner/core/storage/token_storage.dart';
import 'package:glowvax_partner/data/repositories/api_auth_repository.dart';

const partnerPhone = '9876543103';
const testOtp = '123456';

Future<void> main() async {
  var passed = 0;
  var failed = 0;

  Future<void> run(String name, Future<void> Function() fn) async {
    stdout.write('  $name ... ');
    try {
      await fn();
      passed++;
      print('✅ PASS');
    } catch (e) {
      failed++;
      print('❌ FAIL — $e');
    }
  }

  print('\n═══ Partner Review Reply + Schedule API Tests ═══');
  print('Base: ${ApiConstants.baseUrl}\n');

  final storage = TokenStorage();
  final client = ApiClient(tokenStorage: storage);
  final auth = ApiAuthRepository(client: client, tokenStorage: storage);

  String? partnerId;
  String? reviewId;
  String? staffId;

  print('── Auth ──');
  await run('Partner send-otp', () async {
    final r = await auth.sendOtp(partnerPhone);
    if (!r.success) throw Exception('send-otp failed');
  });
  await run('Partner verify-otp', () async {
    final p = await auth.verifyOtp(partnerPhone, testOtp);
    partnerId = p.id;
    if (partnerId == null || partnerId == 'pending') throw Exception('no partner id');
  });

  print('\n── Review reply ──');
  await run('GET /reviews/partner/{id}', () async {
    final r = await client.get(ApiConstants.partnerReviews(partnerId!), auth: true);
    if (r['success'] != true) throw Exception(r['message']);
    final data = r['data'] as List?;
    if (data != null && data.isNotEmpty) {
      reviewId = (data.first as Map)['_id']?.toString();
    }
    if (reviewId == null) throw Exception('no reviews found for partner');
  });

  await run('POST /reviews/{id}/reply', () async {
    final r = await client.post(
      ApiConstants.reviewReply(reviewId!),
      body: {'text': 'Thank you for your feedback! (API test)'},
      auth: true,
    );
    if (r['success'] != true) throw Exception(r['message']);
    final reply = (r['data'] as Map?)?['reply'];
    if (reply == null) throw Exception('no reply in response');
  });

  print('\n── Staff schedule ──');
  await run('GET /staff/partner/{id}', () async {
    final r = await client.get(ApiConstants.staffPartner(partnerId!), auth: true);
    if (r['success'] != true) throw Exception(r['message']);
    final data = r['data'] as List?;
    if (data != null && data.isNotEmpty) {
      staffId = (data.first as Map)['_id']?.toString();
    }
    if (staffId == null) throw Exception('no staff found');
  });

  await run('GET staff schedule', () async {
    final r = await client.get(ApiConstants.staffSchedule(partnerId!, staffId!), auth: true);
    if (r['success'] != true) throw Exception(r['message']);
  });

  await run('PUT staff schedule (edit)', () async {
    final getR = await client.get(ApiConstants.staffSchedule(partnerId!, staffId!), auth: true);
    final existing = getR['data'] as List? ?? [];
    List<Map<String, dynamic>> schedule;
    if (existing.isEmpty) {
      schedule = [
        {'day': 'mon', 'startTime': '09:00', 'endTime': '17:00', 'isOff': false},
        {'day': 'tue', 'startTime': '09:00', 'endTime': '17:00', 'isOff': false},
      ];
    } else {
      schedule = existing.map((e) {
        final m = Map<String, dynamic>.from(e as Map);
        m.remove('_id');
        m['startTime'] = '10:00';
        m['endTime'] = '16:00';
        m['isOff'] = m['isOff'] ?? false;
        return m;
      }).toList();
    }
    final r = await client.put(
      ApiConstants.staffSchedule(partnerId!, staffId!),
      body: schedule,
      auth: true,
    );
    if (r['success'] != true) throw Exception(r['message']);
  });

  client.dispose();
  print('\n═══ Results: $passed passed, $failed failed ═══\n');
  exit(failed > 0 ? 1 : 0);
}
