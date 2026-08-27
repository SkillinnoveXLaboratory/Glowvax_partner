// Run: dart run tool/partner_api_test_runner.dart
import 'dart:io';
import 'package:glowvax_partner/core/network/api_client.dart';
import 'package:glowvax_partner/core/network/api_constants.dart';
import 'package:glowvax_partner/core/storage/token_storage.dart';
import 'package:glowvax_partner/data/repositories/api_auth_repository.dart';

const testPhone = '9876543103';
const testOtp = '123456';

Future<void> main() async {
  final storage = TokenStorage();
  final client = ApiClient(tokenStorage: storage);
  final auth = ApiAuthRepository(client: client, tokenStorage: storage);

  var passed = 0;
  var failed = 0;
  var skipped = 0;
  String? partnerId;
  String? staffId;
  String? serviceId;
  String? bookingId;
  var authenticated = false;

  Future<void> run(String name, Future<void> Function() fn, {bool requiresAuth = false}) async {
    if (requiresAuth && !authenticated) {
      skipped++;
      print('  $name ... ⏭️  SKIP (no auth)');
      return;
    }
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

  print('\n═══ Glowvax Partner API Tests ═══');
  print('Base: ${ApiConstants.baseUrl}\n');

  print('── Auth ──');
  await run('POST /auth/send-otp', () async {
    if (!await auth.sendOtp(testPhone).then((r) => r.success)) throw Exception('failed');
  });

  await run('POST /auth/verify-otp', () async {
    try {
      final p = await auth.verifyOtp(testPhone, testOtp);
      partnerId = p.id;
      authenticated = partnerId != null && partnerId != 'pending';
    } catch (e) {
      print('⚠️  verify failed ($e)');
      rethrow;
    }
  });

  print('\n── Partner Profile ──');
  await run('GET /partners/{id}', () async {
    if (partnerId == null) throw Exception('no partnerId');
    final r = await client.get('${ApiConstants.partners}/$partnerId', auth: true);
    if (r['success'] != true) throw Exception('failed');
  }, requiresAuth: true);

  await run('GET /partners/{id}/kyc', () async {
    final r = await client.get('${ApiConstants.partners}/$partnerId/kyc', auth: true);
    if (r['success'] != true) throw Exception('failed');
  }, requiresAuth: true);

  await run('GET /partners/{id}/stats', () async {
    final r = await client.get(ApiConstants.partnerStats(partnerId!), auth: true);
    if (r['success'] != true) throw Exception('failed');
  }, requiresAuth: true);

  await run('GET /partners/{id}/availability', () async {
    final r = await client.get(ApiConstants.partnerAvailability(partnerId!), auth: true);
    if (r['success'] != true) throw Exception('failed');
  }, requiresAuth: true);

  await run('GET /partners/{id}/gallery', () async {
    final r = await client.get(ApiConstants.partnerGallery(partnerId!), auth: true);
    if (r['success'] != true) throw Exception('failed');
  }, requiresAuth: true);

  print('\n── Bookings ──');
  await run('GET /bookings/partner/{id}', () async {
    final r = await client.get(ApiConstants.partnerBookings(partnerId!), auth: true);
    if (r['success'] != true) throw Exception('failed');
    final data = r['data'] as List?;
    if (data != null && data.isNotEmpty) bookingId = (data.first as Map)['_id']?.toString();
  }, requiresAuth: true);

  print('\n── Staff ──');
  await run('GET /staff/partner/{id}', () async {
    final r = await client.get(ApiConstants.staffPartner(partnerId!), auth: true);
    if (r['success'] != true) throw Exception('failed');
    final data = r['data'] as List?;
    if (data != null && data.isNotEmpty) staffId = (data.first as Map)['_id']?.toString();
  }, requiresAuth: true);

  if (staffId != null) {
    await run('GET /staff/partner/{id}/{staffId}', () async {
      final r = await client.get(ApiConstants.staffMember(partnerId!, staffId!), auth: true);
      if (r['success'] != true) throw Exception('failed');
    }, requiresAuth: true);

    await run('GET /staff/.../schedule', () async {
      final r = await client.get(ApiConstants.staffSchedule(partnerId!, staffId!), auth: true);
      if (r['success'] != true) throw Exception('failed');
    }, requiresAuth: true);

    await run('GET /staff/.../leaves', () async {
      final r = await client.get(ApiConstants.staffLeaves(partnerId!, staffId!), auth: true);
      if (r['success'] != true) throw Exception('failed');
    }, requiresAuth: true);
  }

  print('\n── Services ──');
  await run('GET /services/partner/{id}', () async {
    final r = await client.get(ApiConstants.partnerServices(partnerId!), auth: true);
    if (r['success'] != true) throw Exception('failed');
    final data = r['data'] as List?;
    if (data != null && data.isNotEmpty) serviceId = (data.first as Map)['_id']?.toString();
  }, requiresAuth: true);

  print('\n── Reviews ──');
  await run('GET /reviews/partner/{id}', () async {
    final r = await client.get(ApiConstants.partnerReviews(partnerId!), auth: true);
    if (r['success'] != true) throw Exception('failed');
  }, requiresAuth: true);

  await run('GET /reviews/partner/{id}/summary', () async {
    final r = await client.get(ApiConstants.partnerReviewSummary(partnerId!), auth: true);
    if (r['success'] != true) throw Exception('failed');
  }, requiresAuth: true);

  print('\n── Earnings ──');
  await run('GET /wallet/partner/{id}', () async {
    final r = await client.get(ApiConstants.partnerWallet(partnerId!), auth: true);
    if (r['success'] != true) throw Exception('failed');
  }, requiresAuth: true);

  await run('GET /partners/{id}/earnings', () async {
    final r = await client.get(ApiConstants.partnerEarnings(partnerId!), auth: true);
    if (r['success'] != true) throw Exception('failed');
  }, requiresAuth: true);

  await run('GET /partners/{id}/earnings/transactions', () async {
    final r = await client.get(ApiConstants.partnerEarningTransactions(partnerId!), auth: true);
    if (r['success'] != true) throw Exception('failed');
  }, requiresAuth: true);

  await run('GET /partners/{id}/tips', () async {
    final r = await client.get(ApiConstants.partnerTips(partnerId!), auth: true);
    if (r['success'] != true) throw Exception('failed');
  }, requiresAuth: true);

  await run('GET /analytics/partner/{id}', () async {
    final r = await client.get(ApiConstants.partnerAnalytics(partnerId!), auth: true);
    if (r['success'] != true) throw Exception('failed');
  }, requiresAuth: true);

  await run('GET /search/filters (categories)', () async {
    final r = await client.get('/search/filters');
    if (r['success'] != true) throw Exception('failed');
  });

  client.dispose();
  print('\n═══ Results: $passed passed, $failed failed, $skipped skipped ═══\n');
  exit(failed > 0 ? 1 : 0);
}
