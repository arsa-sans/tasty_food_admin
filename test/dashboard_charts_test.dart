import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tasty_food_admin/core/constants/api_constants.dart';
import 'package:tasty_food_admin/core/theme/app_theme.dart';
import 'package:tasty_food_admin/core/utils/dashboard_chart_data.dart';
import 'package:tasty_food_admin/core/widgets/analytics_donut_chart.dart';
import 'package:tasty_food_admin/core/widgets/analytics_line_chart.dart';
import 'package:tasty_food_admin/data/models/berita_model.dart';
import 'package:tasty_food_admin/data/models/galeri_model.dart';
import 'package:tasty_food_admin/data/models/menu_model.dart';
import 'package:tasty_food_admin/data/models/message_model.dart';
import 'package:tasty_food_admin/data/models/order_model.dart';
import 'package:tasty_food_admin/data/services/api_service.dart';
import 'package:tasty_food_admin/data/services/storage_service.dart';
import 'package:tasty_food_admin/viewmodels/berita_viewmodel.dart';
import 'package:tasty_food_admin/viewmodels/dashboard_viewmodel.dart';
import 'package:tasty_food_admin/viewmodels/galeri_viewmodel.dart';
import 'package:tasty_food_admin/viewmodels/menu_viewmodel.dart';
import 'package:tasty_food_admin/viewmodels/message_viewmodel.dart';
import 'package:tasty_food_admin/viewmodels/order_viewmodel.dart';
import 'package:tasty_food_admin/views/dashboard/dashboard_view.dart';

class _FakeApiService extends ApiService {
  _FakeApiService(super.storage);

  @override
  Future<dynamic> get(String endpoint, {Map<String, dynamic>? queryParams}) async {
    if (endpoint == ApiConstants.dashboard) {
      return {
        'totalBerita': 4,
        'totalGaleri': 3,
        'unreadMessagesCount': 2,
        'totalMenu': 5,
        'totalOrders': 4,
        'unconfirmedOrdersCount': 1,
        'latestOrders': [
          {
            'id': 1,
            'order_code': 'TF-20261208-AAA11',
            'nama_pelanggan': 'Arsa Prayata',
            'telepon': '08516114767',
            'alamat_lengkap': 'Jl. Terusan Mars Utara No. 8D',
            'total_harga': 125000,
            'status': 'menunggu_konfirmasi',
            'status_pembayaran': 'menunggu_verifikasi',
            'tipe_pembayaran': 'e_wallet',
            'created_at': '2026-12-08T10:15:00Z',
            'items': [],
          },
        ],
        'latestGaleri': [],
        'latestMessages': [
          {
            'id': 1,
            'nama': 'Bunga Citra',
            'email': 'bunga@example.com',
            'subjek': 'Pemesanan Menu Katering Prasmanan',
            'pesan': 'Apakah tersedia paket nasi kotak untuk acara kantor?',
            'status': 'belum_dibaca',
            'created_at': '2026-12-08T09:00:00Z',
          },
        ],
      };
    }

    if (endpoint == ApiConstants.menus) {
      return [
        {
          'id': 1,
          'nama': 'Nasi Goreng Spesial',
          'slug': 'nasi-goreng-spesial',
          'kategori': 'Makanan Utama',
          'harga': 28000,
          'is_tersedia': true,
        },
        {
          'id': 2,
          'nama': 'Rendang Sapi',
          'slug': 'rendang-sapi',
          'kategori': 'Makanan Utama',
          'harga': 38000,
          'is_tersedia': true,
        },
        {
          'id': 3,
          'nama': 'Es Teh Manis',
          'slug': 'es-teh-manis',
          'kategori': 'Minuman',
          'harga': 6000,
          'is_tersedia': true,
        },
        {
          'id': 4,
          'nama': 'Jus Alpukat',
          'slug': 'jus-alpukat',
          'kategori': 'Minuman',
          'harga': 18000,
          'is_tersedia': false,
        },
        {
          'id': 5,
          'nama': 'Martabak Telur',
          'slug': 'martabak-telur',
          'kategori': 'Camilan',
          'harga': 32000,
          'is_tersedia': true,
        },
      ];
    }

    if (endpoint == ApiConstants.galeris) {
      return [
        {
          'id': 1,
          'judul': 'Suasana Restoran Cozy',
          'deskripsi': 'Interior modern bernuansa hangat dan nyaman untuk keluarga',
          'created_at': '2026-12-06T10:00:00Z',
        },
        {
          'id': 2,
          'judul': 'Dapur Higienis',
          'deskripsi': 'Dapur bersih berstandar tinggi',
          'created_at': '2026-12-07T11:00:00Z',
        },
        {
          'id': 3,
          'judul': 'Sajian Nusantara',
          'deskripsi': '',
          'created_at': '2026-12-08T08:00:00Z',
        },
      ];
    }

    if (endpoint == ApiConstants.beritas) {
      return [
        {
          'id': 1,
          'judul': 'Mie Ayam Favorit Pelanggan',
          'slug': 'mie-ayam-favorit',
          'konten': 'Mie ayam dengan kuah kaldu gurih dan topping pangsit renyah.',
          'status': 'published',
          'tanggal': '2026-12-06',
        },
        {
          'id': 2,
          'judul': 'Promo Akhir Pekan',
          'slug': 'promo-akhir-pekan',
          'konten': 'Draf promo menu keluarga untuk akhir pekan ini.',
          'status': 'draft',
          'tanggal': '2026-12-07',
        },
        {
          'id': 3,
          'judul': 'Rahasia Bumbu Rendang',
          'slug': 'rahasia-bumbu-rendang',
          'konten': 'Rempah pilihan dimasak perlahan bersama santan kelapa murni.',
          'status': 'published',
          'tanggal': '2026-12-08',
        },
      ];
    }

    if (endpoint == ApiConstants.messages) {
      return [
        {
          'id': 1,
          'nama': 'Bunga Citra',
          'email': 'bunga@example.com',
          'subjek': 'Pemesanan Menu Katering',
          'pesan': 'Halo admin, saya ingin menanyakan paket katering 50 porsi.',
          'status': 'belum_dibaca',
          'created_at': '2026-12-08T09:00:00Z',
        },
        {
          'id': 2,
          'nama': 'Ikmal Ramadhan',
          'email': 'ikmal@example.com',
          'subjek': 'Reservasi Meja',
          'pesan': 'Apakah tersedia meja keluarga untuk 8 orang malam ini?',
          'status': 'belum_dibaca',
          'created_at': '2026-12-08T07:00:00Z',
        },
        {
          'id': 3,
          'nama': 'Iko Johansyah',
          'email': 'iko@example.com',
          'subjek': 'Penawaran Bahan Segar',
          'pesan': 'Kami menawarkan pasokan sayuran hidroponik segar.',
          'status': 'dibaca',
          'created_at': '2026-12-07T14:00:00Z',
        },
      ];
    }

    if (endpoint == ApiConstants.orders) {
      return [
        {
          'id': 1,
          'order_code': 'TF-20261206-001',
          'nama_pelanggan': 'Dian Permata',
          'telepon': '08120000001',
          'alamat_lengkap': 'Jl. KH Abdullah Bin Nuh',
          'total_harga': 90000,
          'status': 'selesai',
          'status_pembayaran': 'lunas',
          'tipe_pembayaran': 'cash',
          'created_at': '2026-12-06T12:00:00Z',
          'items': [],
        },
        {
          'id': 2,
          'order_code': 'TF-20261207-002',
          'nama_pelanggan': 'Siti Rahma',
          'telepon': '08120000002',
          'alamat_lengkap': 'Perumahan Indah Blok B2',
          'total_harga': 228000,
          'status': 'dalam_pengiriman',
          'status_pembayaran': 'lunas',
          'tipe_pembayaran': 'bank',
          'created_at': '2026-12-07T15:30:00Z',
          'items': [],
        },
        {
          'id': 3,
          'order_code': 'TF-20261208-003',
          'nama_pelanggan': 'Budi Santoso',
          'telepon': '08120000003',
          'alamat_lengkap': 'Jl. RE Martadinata No. 45',
          'total_harga': 152000,
          'status': 'sedang_dimasak',
          'status_pembayaran': 'lunas',
          'tipe_pembayaran': 'e_wallet',
          'created_at': '2026-12-08T09:15:00Z',
          'items': [],
        },
        {
          'id': 4,
          'order_code': 'TF-20261208-004',
          'nama_pelanggan': 'Arsa Prayata',
          'telepon': '08516114767',
          'alamat_lengkap': 'Jl. Terusan Mars Utara No. 8D',
          'total_harga': 125000,
          'status': 'menunggu_konfirmasi',
          'status_pembayaran': 'menunggu_verifikasi',
          'tipe_pembayaran': 'e_wallet',
          'created_at': '2026-12-08T10:15:00Z',
          'items': [],
        },
      ];
    }

    return [];
  }
}

Future<Widget> _buildTestDashboard({
  required double width,
  required double height,
  double textScale = 1.0,
}) async {
  SharedPreferences.setMockInitialValues({});
  final storage = await StorageService.init();
  final api = _FakeApiService(storage);

  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => DashboardViewModel(api)),
      ChangeNotifierProvider(create: (_) => MenuViewModel(api)),
      ChangeNotifierProvider(create: (_) => GaleriViewModel(api)),
      ChangeNotifierProvider(create: (_) => BeritaViewModel(api)),
      ChangeNotifierProvider(create: (_) => MessageViewModel(api)),
      ChangeNotifierProvider(create: (_) => OrderViewModel(api)),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: MediaQuery(
        data: MediaQueryData(
          size: Size(width, height),
          textScaler: TextScaler.linear(textScale),
        ),
        child: const Scaffold(
          body: DashboardView(),
        ),
      ),
    ),
  );
}

Future<void> _pumpFrames(WidgetTester tester, {int count = 14}) async {
  for (int i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });
  group('DashboardChartBuilder real data aggregation', () {
    test('handles empty lists for all 5 datasets', () {
      expect(DashboardChartBuilder.buildMenuCharts([]).line.points, isEmpty);
      expect(DashboardChartBuilder.buildMenuCharts([]).donut.segments, isEmpty);
      expect(DashboardChartBuilder.buildGaleriCharts([]).line.points, isEmpty);
      expect(DashboardChartBuilder.buildGaleriCharts([]).donut.segments, isEmpty);
      expect(DashboardChartBuilder.buildBeritaCharts([]).line.points, isEmpty);
      expect(DashboardChartBuilder.buildBeritaCharts([]).donut.segments, isEmpty);
      expect(DashboardChartBuilder.buildKontakCharts([]).line.points, isEmpty);
      expect(DashboardChartBuilder.buildKontakCharts([]).donut.segments, isEmpty);
      expect(DashboardChartBuilder.buildPesananCharts([]).line.points, isEmpty);
      expect(DashboardChartBuilder.buildPesananCharts([]).donut.segments, isEmpty);
    });

    test('aggregates menu price tiers and top categories accurately', () {
      final menus = [
        MenuModel(id: 1, nama: 'A', slug: 'a', kategori: 'Utama', harga: 12000, isTersedia: true),
        MenuModel(id: 2, nama: 'B', slug: 'b', kategori: 'Utama', harga: 25000, isTersedia: true),
        MenuModel(id: 3, nama: 'C', slug: 'c', kategori: 'Minuman', harga: 30000, isTersedia: false),
        MenuModel(id: 4, nama: 'D', slug: 'd', kategori: 'Camilan', harga: 42000, isTersedia: true),
        MenuModel(id: 5, nama: 'E', slug: 'e', kategori: 'Paket', harga: 50000, isTersedia: true),
        MenuModel(id: 6, nama: 'F', slug: 'f', kategori: 'Dessert', harga: 20000, isTersedia: true),
      ];
      final pair = DashboardChartBuilder.buildMenuCharts(menus);
      expect(pair.line.points.map((p) => p.value), [1, 2, 1, 2]);
      expect(pair.donut.centerValue, '6');
      expect(pair.donut.segments.length, 4);
      expect(pair.donut.segments.last.label, 'Lainnya');
      expect(pair.donut.segments.last.value, 2);
    });

    test('aggregates galeri, berita, kontak, and pesanan metrics', () {
      final galeris = [
        GaleriModel(
          id: 1,
          judul: 'Foto 1',
          deskripsi: 'Deskripsi yang cukup panjang dan detail lebih dari empat puluh lima karakter',
          createdAt: DateTime(2026, 12, 6),
        ),
        GaleriModel(
          id: 2,
          judul: 'Foto 2',
          deskripsi: 'Singkat saja',
          createdAt: DateTime(2026, 12, 7),
        ),
      ];
      final galeriPair = DashboardChartBuilder.buildGaleriCharts(galeris);
      expect(galeriPair.line.points.length, 2);
      expect(galeriPair.donut.segments.length, 2);

      final beritas = [
        BeritaModel(
          id: 1,
          judul: 'Judul 1',
          slug: 'judul-1',
          konten: 'Isi berita pertama',
          status: 'published',
          tanggal: DateTime(2026, 12, 7),
        ),
        BeritaModel(
          id: 2,
          judul: 'Judul 2',
          slug: 'judul-2',
          konten: 'Draf kedua',
          status: 'draft',
          tanggal: DateTime(2026, 12, 8),
        ),
      ];
      final beritaPair = DashboardChartBuilder.buildBeritaCharts(beritas);
      expect(beritaPair.line.points.length, 2);
      expect(beritaPair.donut.segments.length, 2);

      final messages = [
        MessageModel(
          id: 1,
          nama: 'A',
          email: 'a@example.com',
          subjek: 'S1',
          pesan: 'Pesan satu dua tiga',
          status: 'belum_dibaca',
          createdAt: DateTime(2026, 12, 8, 9),
        ),
        MessageModel(
          id: 2,
          nama: 'B',
          email: 'b@example.com',
          subjek: 'S2',
          pesan: 'Pesan empat lima',
          status: 'dibaca',
          createdAt: DateTime(2026, 12, 8, 11),
        ),
      ];
      final kontakPair = DashboardChartBuilder.buildKontakCharts(messages);
      expect(kontakPair.line.points.length, 2);
      expect(kontakPair.donut.segments.length, 2);

      final orders = [
        OrderModel(
          id: 1,
          orderCode: 'TF-1',
          namaPelanggan: 'A',
          telepon: '081',
          alamatLengkap: 'Alamat 1',
          totalHarga: 100000,
          status: 'menunggu_konfirmasi',
          statusPembayaran: 'belum_bayar',
          createdAt: DateTime(2026, 12, 7),
        ),
        OrderModel(
          id: 2,
          orderCode: 'TF-2',
          namaPelanggan: 'B',
          telepon: '082',
          alamatLengkap: 'Alamat 2',
          totalHarga: 150000,
          status: 'selesai',
          statusPembayaran: 'lunas',
          createdAt: DateTime(2026, 12, 8),
        ),
      ];
      final orderPair = DashboardChartBuilder.buildPesananCharts(orders);
      expect(orderPair.line.points.map((p) => p.value), [100.0, 150.0]);
      expect(orderPair.donut.segments.length, 2);
    });
  });

  group('DashboardView chart integration and no-overflow verification', () {
    for (final config in [
      (name: 'narrow phone 320px', width: 320.0, height: 640.0, scale: 1.0),
      (name: 'narrow phone 320px 1.6x text', width: 320.0, height: 640.0, scale: 1.6),
      (name: 'standard phone 375px', width: 375.0, height: 812.0, scale: 1.0),
      (name: 'tablet 768px', width: 768.0, height: 1024.0, scale: 1.0),
      (name: 'desktop 1280px', width: 1280.0, height: 800.0, scale: 1.0),
    ]) {
      testWidgets('renders all 5 datasets (10 charts) with zero overflow on ${config.name}', (tester) async {
        tester.view.physicalSize = Size(config.width, config.height);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final app = await _buildTestDashboard(
          width: config.width,
          height: config.height,
          textScale: config.scale,
        );

        await tester.pumpWidget(app);
        await _pumpFrames(tester);

        expect(find.text('Analitik Data & Grafik'), findsOneWidget);
        expect(find.byType(AnalyticsLineChart), findsNWidgets(5));
        expect(find.byType(AnalyticsDonutChart), findsNWidgets(5));
      });
    }

    testWidgets('filters datasets interactively and updates chart selection', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final app = await _buildTestDashboard(width: 390, height: 844);
      await tester.pumpWidget(app);
      await _pumpFrames(tester);

      expect(find.byType(AnalyticsLineChart), findsNWidgets(5));
      expect(find.byType(AnalyticsDonutChart), findsNWidgets(5));

      await tester.ensureVisible(find.text('Galeri'));
      await tester.tap(find.text('Galeri'));
      await _pumpFrames(tester, count: 4);

      expect(find.byType(AnalyticsLineChart), findsOneWidget);
      expect(find.byType(AnalyticsDonutChart), findsOneWidget);
      expect(find.text('Galeri Restoran'), findsOneWidget);

      await tester.ensureVisible(find.text('Semua (5)'));
      await tester.tap(find.text('Semua (5)'));
      await _pumpFrames(tester, count: 6);
      expect(find.byType(AnalyticsLineChart), findsNWidgets(5));
      expect(find.byType(AnalyticsDonutChart), findsNWidgets(5));

      // Test Donut legend tap updates center readout.
      await tester.ensureVisible(find.text('Makanan Utama'));
      await tester.tap(find.text('Makanan Utama'));
      await _pumpFrames(tester, count: 4);
      expect(find.text('40%'), findsOneWidget);

      // Test Line chart keyboard stepper button updates active point readout.
      final prevButton = find.byTooltip('Titik sebelumnya').first;
      await tester.ensureVisible(prevButton);
      await tester.tap(prevButton);
      await _pumpFrames(tester, count: 4);
      expect(find.textContaining('Harga Rp 26.000 - 35.000'), findsOneWidget);
    });

    testWidgets('chart widgets render loading, error, and empty states properly', (tester) async {
      bool retried = false;
      bool emptyActionTriggered = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const AnalyticsLineChart(
                    data: LineChartSeriesData(
                      title: 'Tes Loading',
                      subtitle: 'Sub',
                      unitSuffix: 'item',
                      points: [],
                      accentColor: Color(0xFFEA580C),
                    ),
                    isLoading: true,
                  ),
                  AnalyticsDonutChart(
                    data: const DonutChartSeriesData(
                      title: 'Tes Error',
                      subtitle: 'Sub',
                      centerValue: '0',
                      centerLabel: 'Item',
                      segments: [],
                    ),
                    errorMessage: 'Gagal mengambil data',
                    onRetry: () => retried = true,
                  ),
                  AnalyticsLineChart(
                    data: const LineChartSeriesData(
                      title: 'Tes Kosong',
                      subtitle: 'Belum ada data tercatat',
                      unitSuffix: 'item',
                      points: [],
                      accentColor: Color(0xFF0369A1),
                    ),
                    emptyActionLabel: 'Tambah Data',
                    onEmptyAction: () => emptyActionTriggered = true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Memuat data grafik garis...'), findsOneWidget);
      expect(find.text('Gagal mengambil data'), findsOneWidget);
      await tester.tap(find.text('Muat Ulang'));
      await tester.pump();
      expect(retried, isTrue);

      await tester.tap(find.text('Tambah Data'));
      await tester.pump();
      expect(emptyActionTriggered, isTrue);
    });
  });
}
