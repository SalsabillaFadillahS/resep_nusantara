import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Kanal (channel) notifikasi Android.
enum KanalNotifikasi { pengingat, timer, cuaca }

/// Pembungkus flutter_local_notifications:
/// notifikasi langsung, notifikasi terjadwal, dan notifikasi harian.
class NotifikasiService {
  NotifikasiService._();
  static final NotifikasiService instance = NotifikasiService._();

  // Id notifikasi tetap
  static const int idCuaca = 9000;
  static const int idPengingatPagi = 9001;
  static const int idUji = 9002;
  static int idTimer(int resepId) => 5000 + resepId;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Payload notifikasi yang membuka aplikasi dari keadaan tertutup.
  String? payloadAwal;

  Future<void> init({void Function(String? payload)? onTap}) async {
    // Zona waktu untuk notifikasi terjadwal.
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation(_namaZonaWaktu()));

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      settings: const InitializationSettings(android: android, iOS: darwin),
      onDidReceiveNotificationResponse: (respon) => onTap?.call(respon.payload),
    );

    final detail = await _plugin.getNotificationAppLaunchDetails();
    if (detail?.didNotificationLaunchApp ?? false) {
      payloadAwal = detail!.notificationResponse?.payload;
    }
  }

  /// Zona waktu Indonesia berdasarkan selisih jam perangkat.
  String _namaZonaWaktu() {
    switch (DateTime.now().timeZoneOffset.inHours) {
      case 8:
        return 'Asia/Makassar'; // WITA
      case 9:
        return 'Asia/Jayapura'; // WIT
      default:
        return 'Asia/Jakarta'; // WIB
    }
  }

  /// Meminta izin notifikasi (Android 13+ dan iOS).
  Future<bool> mintaIzin() async {
    if (kIsWeb) return false;
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? true;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      return await ios?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    return true;
  }

  NotificationDetails _detail(KanalNotifikasi kanal, String isi) {
    final (id, nama, deskripsi) = switch (kanal) {
      KanalNotifikasi.pengingat => (
        'pengingat_masak',
        'Jadwal masak',
        'Pengingat jadwal memasak yang kamu buat',
      ),
      KanalNotifikasi.timer => (
        'timer_masak',
        'Timer masak',
        'Pemberitahuan saat waktu memasak selesai',
      ),
      KanalNotifikasi.cuaca => (
        'info_cuaca',
        'Rekomendasi cuaca',
        'Rekomendasi resep sesuai cuaca di lokasimu',
      ),
    };
    return NotificationDetails(
      android: AndroidNotificationDetails(
        id,
        nama,
        channelDescription: deskripsi,
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(isi),
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }

  /// Menampilkan notifikasi saat ini juga.
  Future<void> tampilkan({
    required int id,
    required String judul,
    required String isi,
    KanalNotifikasi kanal = KanalNotifikasi.cuaca,
    String? payload,
  }) {
    return _plugin.show(
      id: id,
      title: judul,
      body: isi,
      notificationDetails: _detail(kanal, isi),
      payload: payload,
    );
  }

  /// Menjadwalkan notifikasi pada [waktu]. Jika [harian] true, notifikasi
  /// diulang setiap hari pada jam yang sama.
  Future<void> jadwalkan({
    required int id,
    required String judul,
    required String isi,
    required DateTime waktu,
    bool harian = false,
    KanalNotifikasi kanal = KanalNotifikasi.pengingat,
    String? payload,
  }) async {
    final target = tz.TZDateTime.from(waktu, tz.local);
    final ulang = harian ? DateTimeComponents.time : null;
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: judul,
        body: isi,
        scheduledDate: target,
        notificationDetails: _detail(kanal, isi),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: ulang,
        payload: payload,
      );
    } on PlatformException {
      // Izin alarm tepat waktu tidak ada: pakai jadwal biasa
      // (bisa terlambat beberapa menit).
      await _plugin.zonedSchedule(
        id: id,
        title: judul,
        body: isi,
        scheduledDate: target,
        notificationDetails: _detail(kanal, isi),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: ulang,
        payload: payload,
      );
    }
  }

  Future<void> batalkan(int id) => _plugin.cancel(id: id);
}
