import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../data/models/berita_model.dart';
import '../../data/models/galeri_model.dart';
import '../../data/models/menu_model.dart';
import '../../data/models/message_model.dart';
import '../../data/models/order_model.dart';
import '../constants/app_colors.dart';
import 'formatters.dart';

class ChartPoint {
  final String label;
  final String fullLabel;
  final double value;
  final String detailText;

  const ChartPoint({
    required this.label,
    required this.fullLabel,
    required this.value,
    required this.detailText,
  });
}

class LineChartSeriesData {
  final String title;
  final String subtitle;
  final String unitSuffix;
  final List<ChartPoint> points;
  final Color accentColor;
  final bool integerValues;

  const LineChartSeriesData({
    required this.title,
    required this.subtitle,
    required this.unitSuffix,
    required this.points,
    required this.accentColor,
    this.integerValues = true,
  });
}

class DonutSegment {
  final String label;
  final double value;
  final Color color;
  final String detailText;

  const DonutSegment({
    required this.label,
    required this.value,
    required this.color,
    required this.detailText,
  });
}

class DonutChartSeriesData {
  final String title;
  final String subtitle;
  final String centerValue;
  final String centerLabel;
  final List<DonutSegment> segments;

  const DonutChartSeriesData({
    required this.title,
    required this.subtitle,
    required this.centerValue,
    required this.centerLabel,
    required this.segments,
  });
}

class DatasetChartPair {
  final LineChartSeriesData line;
  final DonutChartSeriesData donut;

  const DatasetChartPair({
    required this.line,
    required this.donut,
  });
}

class DashboardChartBuilder {
  // Colors chosen to meet WCAG 3:1 non-text contrast against #FFFFFF and #F8FAFC.
  static const Color _orange = Color(0xFFEA580C);
  static const Color _blue = Color(0xFF0369A1);
  static const Color _green = Color(0xFF047857);
  static const Color _amber = Color(0xFFB45309);
  static const Color _red = Color(0xFFDC2626);
  static const Color _purple = Color(0xFF7E22CE);
  static const Color _teal = Color(0xFF0F766E);
  static const Color _slate = Color(0xFF475569);

  static String _dayKey(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }

  static String _shortDay(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m';
  }

  static int _wordCount(String text) {
    final cleaned = text.replaceAll(RegExp(r'<[^>]*>'), ' ').trim();
    if (cleaned.isEmpty) return 0;
    return cleaned.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  }

  static DatasetChartPair buildMenuCharts(List<MenuModel> menus) {
    if (menus.isEmpty) {
      return const DatasetChartPair(
        line: LineChartSeriesData(
          title: 'Sebaran Menu per Rentang Harga',
          subtitle: 'Belum ada item menu untuk dianalisis',
          unitSuffix: 'menu',
          points: [],
          accentColor: _orange,
        ),
        donut: DonutChartSeriesData(
          title: 'Komposisi Kategori Menu',
          subtitle: 'Belum ada kategori menu terdaftar',
          centerValue: '0',
          centerLabel: 'Menu',
          segments: [],
        ),
      );
    }

    int tier1 = 0;
    int tier2 = 0;
    int tier3 = 0;
    int tier4 = 0;
    double minPrice = menus.first.harga;
    double maxPrice = menus.first.harga;
    int availableCount = 0;
    final categoryCounts = <String, int>{};

    for (final menu in menus) {
      minPrice = math.min(minPrice, menu.harga);
      maxPrice = math.max(maxPrice, menu.harga);
      if (menu.isTersedia) availableCount++;

      if (menu.harga <= 15000) {
        tier1++;
      } else if (menu.harga <= 25000) {
        tier2++;
      } else if (menu.harga <= 35000) {
        tier3++;
      } else {
        tier4++;
      }

      final cat = menu.kategori.trim().isEmpty ? 'Lainnya' : menu.kategori.trim();
      categoryCounts[cat] = (categoryCounts[cat] ?? 0) + 1;
    }

    final linePoints = [
      ChartPoint(
        label: '<=15rb',
        fullLabel: 'Harga <= Rp 15.000',
        value: tier1.toDouble(),
        detailText: '$tier1 menu',
      ),
      ChartPoint(
        label: '16-25rb',
        fullLabel: 'Harga Rp 16.000 - 25.000',
        value: tier2.toDouble(),
        detailText: '$tier2 menu',
      ),
      ChartPoint(
        label: '26-35rb',
        fullLabel: 'Harga Rp 26.000 - 35.000',
        value: tier3.toDouble(),
        detailText: '$tier3 menu',
      ),
      ChartPoint(
        label: '>35rb',
        fullLabel: 'Harga > Rp 35.000',
        value: tier4.toDouble(),
        detailText: '$tier4 menu',
      ),
    ];

    final sortedCats = categoryCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    const catPalette = [_orange, _blue, _green, _purple, _slate];
    final segments = <DonutSegment>[];
    if (sortedCats.length <= 4) {
      for (int i = 0; i < sortedCats.length; i++) {
        final entry = sortedCats[i];
        segments.add(
          DonutSegment(
            label: entry.key,
            value: entry.value.toDouble(),
            color: catPalette[i % catPalette.length],
            detailText: '${entry.value} item',
          ),
        );
      }
    } else {
      for (int i = 0; i < 3; i++) {
        final entry = sortedCats[i];
        segments.add(
          DonutSegment(
            label: entry.key,
            value: entry.value.toDouble(),
            color: catPalette[i],
            detailText: '${entry.value} item',
          ),
        );
      }
      final otherSum = sortedCats.skip(3).fold<int>(0, (sum, e) => sum + e.value);
      segments.add(
        DonutSegment(
          label: 'Lainnya',
          value: otherSum.toDouble(),
          color: _slate,
          detailText: '$otherSum item',
        ),
      );
    }

    final unavailableCount = menus.length - availableCount;

    return DatasetChartPair(
      line: LineChartSeriesData(
        title: 'Sebaran Menu per Rentang Harga',
        subtitle: '${Formatters.formatRupiah(minPrice)} - ${Formatters.formatRupiah(maxPrice)}',
        unitSuffix: 'menu',
        points: linePoints,
        accentColor: _orange,
      ),
      donut: DonutChartSeriesData(
        title: 'Komposisi Kategori Menu',
        subtitle: '$availableCount tersedia, $unavailableCount habis',
        centerValue: '${menus.length}',
        centerLabel: 'Menu',
        segments: segments,
      ),
    );
  }

  static DatasetChartPair buildGaleriCharts(List<GaleriModel> galeris) {
    if (galeris.isEmpty) {
      return const DatasetChartPair(
        line: LineChartSeriesData(
          title: 'Aktivitas Koleksi Galeri',
          subtitle: 'Belum ada foto galeri untuk ditampilkan',
          unitSuffix: 'foto',
          points: [],
          accentColor: _blue,
        ),
        donut: DonutChartSeriesData(
          title: 'Kelengkapan Keterangan Galeri',
          subtitle: 'Belum ada foto galeri terdaftar',
          centerValue: '0',
          centerLabel: 'Foto',
          segments: [],
        ),
      );
    }

    final datedItems = galeris.where((g) => g.createdAt != null).toList();
    final distinctDays = datedItems.map((g) => _dayKey(g.createdAt!)).toSet();

    late final LineChartSeriesData lineData;
    if (distinctDays.length >= 2) {
      final byDay = <String, int>{};
      final dayDates = <String, DateTime>{};
      for (final item in datedItems) {
        final key = _dayKey(item.createdAt!);
        byDay[key] = (byDay[key] ?? 0) + 1;
        dayDates[key] = item.createdAt!;
      }
      final sortedKeys = byDay.keys.toList()..sort();
      final recentKeys = sortedKeys.length > 7
          ? sortedKeys.sublist(sortedKeys.length - 7)
          : sortedKeys;

      lineData = LineChartSeriesData(
        title: 'Tren Unggahan Galeri per Tanggal',
        subtitle: 'Jumlah foto ditambahkan pada ${recentKeys.length} tanggal aktif',
        unitSuffix: 'foto',
        accentColor: _blue,
        points: recentKeys.map((key) {
          final dt = dayDates[key]!;
          final count = byDay[key]!;
          return ChartPoint(
            label: _shortDay(dt),
            fullLabel: Formatters.formatDate(dt),
            value: count.toDouble(),
            detailText: '$count foto diunggah',
          );
        }).toList(),
      );
    } else {
      // When all items share one timestamp or lack dates, measure caption richness per item.
      final ordered = List<GaleriModel>.from(galeris)
        ..sort((a, b) => a.id.compareTo(b.id));
      final recent = ordered.length > 6 ? ordered.sublist(ordered.length - 6) : ordered;

      lineData = LineChartSeriesData(
        title: 'Panjang Keterangan per Foto Galeri',
        subtitle: 'Jumlah karakter deskripsi pada ${recent.length} foto',
        unitSuffix: 'kar',
        accentColor: _blue,
        points: recent.asMap().entries.map((entry) {
          final item = entry.value;
          final len = item.deskripsi?.trim().length ?? 0;
          return ChartPoint(
            label: '#${entry.key + 1}',
            fullLabel: item.judul,
            value: len.toDouble(),
            detailText: '$len karakter',
          );
        }).toList(),
      );
    }

    int detailCount = 0;
    int briefCount = 0;
    int emptyDescCount = 0;
    for (final g in galeris) {
      final len = g.deskripsi?.trim().length ?? 0;
      if (len == 0) {
        emptyDescCount++;
      } else if (len <= 45) {
        briefCount++;
      } else {
        detailCount++;
      }
    }

    final segments = <DonutSegment>[
      if (detailCount > 0)
        DonutSegment(
          label: 'Detail (>45 kar)',
          value: detailCount.toDouble(),
          color: _green,
          detailText: '$detailCount foto',
        ),
      if (briefCount > 0)
        DonutSegment(
          label: 'Singkat (1-45 kar)',
          value: briefCount.toDouble(),
          color: _orange,
          detailText: '$briefCount foto',
        ),
      if (emptyDescCount > 0)
        DonutSegment(
          label: 'Tanpa Keterangan',
          value: emptyDescCount.toDouble(),
          color: _slate,
          detailText: '$emptyDescCount foto',
        ),
    ];

    return DatasetChartPair(
      line: lineData,
      donut: DonutChartSeriesData(
        title: 'Kelengkapan Keterangan Galeri',
        subtitle: '$detailCount deskripsi detail, ${briefCount + emptyDescCount} ringkas/kosong',
        centerValue: '${galeris.length}',
        centerLabel: 'Foto',
        segments: segments,
      ),
    );
  }

  static DatasetChartPair buildBeritaCharts(List<BeritaModel> beritas) {
    if (beritas.isEmpty) {
      return const DatasetChartPair(
        line: LineChartSeriesData(
          title: 'Publikasi Berita per Tanggal',
          subtitle: 'Belum ada artikel berita untuk dianalisis',
          unitSuffix: 'artikel',
          points: [],
          accentColor: _green,
        ),
        donut: DonutChartSeriesData(
          title: 'Status Publikasi Berita',
          subtitle: 'Belum ada artikel berita terdaftar',
          centerValue: '0',
          centerLabel: 'Artikel',
          segments: [],
        ),
      );
    }

    final dated = beritas.where((b) => b.tanggal != null).toList();
    final distinctDays = dated.map((b) => _dayKey(b.tanggal!)).toSet();

    late final LineChartSeriesData lineData;
    if (distinctDays.length >= 2) {
      final byDay = <String, int>{};
      final dayDates = <String, DateTime>{};
      for (final b in dated) {
        final key = _dayKey(b.tanggal!);
        byDay[key] = (byDay[key] ?? 0) + 1;
        dayDates[key] = b.tanggal!;
      }
      final sortedKeys = byDay.keys.toList()..sort();
      final recentKeys = sortedKeys.length > 7
          ? sortedKeys.sublist(sortedKeys.length - 7)
          : sortedKeys;

      lineData = LineChartSeriesData(
        title: 'Publikasi Berita per Tanggal',
        subtitle: 'Jumlah artikel pada ${recentKeys.length} tanggal rilis',
        unitSuffix: 'artikel',
        accentColor: _green,
        points: recentKeys.map((key) {
          final dt = dayDates[key]!;
          final count = byDay[key]!;
          return ChartPoint(
            label: _shortDay(dt),
            fullLabel: Formatters.formatDate(dt),
            value: count.toDouble(),
            detailText: '$count artikel',
          );
        }).toList(),
      );
    } else {
      final recent = beritas.take(6).toList().reversed.toList();
      lineData = LineChartSeriesData(
        title: 'Panjang Konten Artikel Berita',
        subtitle: 'Jumlah kata pada ${recent.length} artikel terbaru',
        unitSuffix: 'kata',
        accentColor: _green,
        points: recent.asMap().entries.map((entry) {
          final words = _wordCount(entry.value.konten);
          return ChartPoint(
            label: '#${entry.key + 1}',
            fullLabel: entry.value.judul,
            value: words.toDouble(),
            detailText: '$words kata',
          );
        }).toList(),
      );
    }

    final publishedCount = beritas.where((b) => b.isPublished).length;
    final draftCount = beritas.length - publishedCount;
    final segments = <DonutSegment>[
      if (publishedCount > 0)
        DonutSegment(
          label: 'Terbit (Published)',
          value: publishedCount.toDouble(),
          color: _green,
          detailText: '$publishedCount artikel',
        ),
      if (draftCount > 0)
        DonutSegment(
          label: 'Draf',
          value: draftCount.toDouble(),
          color: _amber,
          detailText: '$draftCount artikel',
        ),
    ];

    return DatasetChartPair(
      line: lineData,
      donut: DonutChartSeriesData(
        title: 'Status Publikasi Berita',
        subtitle: '$publishedCount terbit, $draftCount draf',
        centerValue: '${beritas.length}',
        centerLabel: 'Artikel',
        segments: segments,
      ),
    );
  }

  static DatasetChartPair buildKontakCharts(List<MessageModel> messages) {
    if (messages.isEmpty) {
      return const DatasetChartPair(
        line: LineChartSeriesData(
          title: 'Tren Pesan Kontak Masuk',
          subtitle: 'Belum ada pesan kontak dari pelanggan',
          unitSuffix: 'pesan',
          points: [],
          accentColor: _purple,
        ),
        donut: DonutChartSeriesData(
          title: 'Status Baca Pesan Kontak',
          subtitle: 'Belum ada pesan masuk di kotak masuk',
          centerValue: '0',
          centerLabel: 'Pesan',
          segments: [],
        ),
      );
    }

    final dated = messages.where((m) => m.createdAt != null).toList();
    final distinctDays = dated.map((m) => _dayKey(m.createdAt!)).toSet();

    late final LineChartSeriesData lineData;
    if (distinctDays.length >= 2) {
      final byDay = <String, int>{};
      final dayDates = <String, DateTime>{};
      for (final msg in dated) {
        final key = _dayKey(msg.createdAt!);
        byDay[key] = (byDay[key] ?? 0) + 1;
        dayDates[key] = msg.createdAt!;
      }
      final sortedKeys = byDay.keys.toList()..sort();
      final recentKeys = sortedKeys.length > 7
          ? sortedKeys.sublist(sortedKeys.length - 7)
          : sortedKeys;

      lineData = LineChartSeriesData(
        title: 'Tren Pesan Kontak per Hari',
        subtitle: 'Pesan masuk pada ${recentKeys.length} hari tercatat',
        unitSuffix: 'pesan',
        accentColor: _purple,
        points: recentKeys.map((key) {
          final dt = dayDates[key]!;
          final count = byDay[key]!;
          return ChartPoint(
            label: _shortDay(dt),
            fullLabel: Formatters.formatDate(dt),
            value: count.toDouble(),
            detailText: '$count pesan',
          );
        }).toList(),
      );
    } else if (dated.length >= 2) {
      final sorted = List<MessageModel>.from(dated)
        ..sort((a, b) => a.createdAt!.compareTo(b.createdAt!));
      final recent = sorted.length > 6 ? sorted.sublist(sorted.length - 6) : sorted;

      lineData = LineChartSeriesData(
        title: 'Panjang Pesan Kontak Masuk',
        subtitle: 'Jumlah kata per pesan diurutkan waktu tiba',
        unitSuffix: 'kata',
        accentColor: _purple,
        points: recent.map((m) {
          final words = _wordCount(m.pesan);
          return ChartPoint(
            label: Formatters.formatTime(m.createdAt),
            fullLabel: '${m.nama} (${m.subjek})',
            value: words.toDouble(),
            detailText: '$words kata',
          );
        }).toList(),
      );
    } else {
      final recent = messages.take(6).toList().reversed.toList();
      lineData = LineChartSeriesData(
        title: 'Panjang Pesan Kontak Masuk',
        subtitle: 'Jumlah kata pada ${recent.length} pesan terbaru',
        unitSuffix: 'kata',
        accentColor: _purple,
        points: recent.asMap().entries.map((entry) {
          final words = _wordCount(entry.value.pesan);
          return ChartPoint(
            label: '#${entry.key + 1}',
            fullLabel: entry.value.nama,
            value: words.toDouble(),
            detailText: '$words kata',
          );
        }).toList(),
      );
    }

    final unreadCount = messages.where((m) => m.isUnread).length;
    final readCount = messages.length - unreadCount;
    final segments = <DonutSegment>[
      if (unreadCount > 0)
        DonutSegment(
          label: 'Belum Dibaca',
          value: unreadCount.toDouble(),
          color: _red,
          detailText: '$unreadCount pesan',
        ),
      if (readCount > 0)
        DonutSegment(
          label: 'Sudah Dibaca',
          value: readCount.toDouble(),
          color: _blue,
          detailText: '$readCount pesan',
        ),
    ];

    return DatasetChartPair(
      line: lineData,
      donut: DonutChartSeriesData(
        title: 'Status Baca Pesan Kontak',
        subtitle: '$unreadCount belum dibaca, $readCount sudah dibaca',
        centerValue: '${messages.length}',
        centerLabel: 'Pesan',
        segments: segments,
      ),
    );
  }

  static DatasetChartPair buildPesananCharts(List<OrderModel> orders) {
    if (orders.isEmpty) {
      return const DatasetChartPair(
        line: LineChartSeriesData(
          title: 'Tren Nilai Pesanan Pelanggan',
          subtitle: 'Belum ada transaksi pesanan masuk',
          unitSuffix: 'rb',
          points: [],
          accentColor: AppColors.primaryDark,
        ),
        donut: DonutChartSeriesData(
          title: 'Distribusi Status Pesanan',
          subtitle: 'Belum ada pesanan untuk dikelompokkan',
          centerValue: '0',
          centerLabel: 'Pesanan',
          segments: [],
        ),
      );
    }

    final dated = orders.where((o) => o.createdAt != null).toList();
    final distinctDays = dated.map((o) => _dayKey(o.createdAt!)).toSet();

    late final LineChartSeriesData lineData;
    if (distinctDays.length >= 2) {
      final sumByDay = <String, double>{};
      final countByDay = <String, int>{};
      final dayDates = <String, DateTime>{};

      for (final o in dated) {
        final key = _dayKey(o.createdAt!);
        sumByDay[key] = (sumByDay[key] ?? 0) + o.totalHarga;
        countByDay[key] = (countByDay[key] ?? 0) + 1;
        dayDates[key] = o.createdAt!;
      }

      final sortedKeys = sumByDay.keys.toList()..sort();
      final recentKeys = sortedKeys.length > 7
          ? sortedKeys.sublist(sortedKeys.length - 7)
          : sortedKeys;

      lineData = LineChartSeriesData(
        title: 'Tren Nilai Pesanan per Hari',
        subtitle: 'Total omzet harian dalam ribuan rupiah (rb)',
        unitSuffix: 'rb',
        accentColor: _orange,
        integerValues: false,
        points: recentKeys.map((key) {
          final dt = dayDates[key]!;
          final total = sumByDay[key]!;
          final count = countByDay[key]!;
          return ChartPoint(
            label: _shortDay(dt),
            fullLabel: Formatters.formatDate(dt),
            value: total / 1000.0,
            detailText: '$count pesanan, ${Formatters.formatRupiah(total)}',
          );
        }).toList(),
      );
    } else {
      final sorted = List<OrderModel>.from(orders)
        ..sort((a, b) {
          if (a.createdAt != null && b.createdAt != null) {
            return a.createdAt!.compareTo(b.createdAt!);
          }
          return a.id.compareTo(b.id);
        });
      final recent = sorted.length > 7 ? sorted.sublist(sorted.length - 7) : sorted;

      lineData = LineChartSeriesData(
        title: 'Nilai Pesanan Terbaru (Kronologis)',
        subtitle: 'Nominal per transaksi dalam ribuan rupiah (rb)',
        unitSuffix: 'rb',
        accentColor: _orange,
        integerValues: false,
        points: recent.map((o) {
          final timeLabel = o.createdAt != null
              ? Formatters.formatTime(o.createdAt)
              : '#${o.id}';
          return ChartPoint(
            label: timeLabel,
            fullLabel: '${o.orderCode} (${o.namaPelanggan})',
            value: o.totalHarga / 1000.0,
            detailText: Formatters.formatRupiah(o.totalHarga),
          );
        }).toList(),
      );
    }

    final statusDefs = [
      ('menunggu_konfirmasi', 'Menunggu', _orange),
      ('dikonfirmasi', 'Dikonfirmasi', _blue),
      ('sedang_dimasak', 'Dimasak', _purple),
      ('dalam_pengiriman', 'Dikirim', _teal),
      ('selesai', 'Selesai', _green),
      ('dibatalkan', 'Dibatalkan', _red),
    ];

    final segments = <DonutSegment>[];
    for (final (key, label, color) in statusDefs) {
      final count = orders.where((o) => o.status == key).length;
      if (count > 0) {
        segments.add(
          DonutSegment(
            label: label,
            value: count.toDouble(),
            color: color,
            detailText: '$count tiket',
          ),
        );
      }
    }

    final totalRevenue = orders.fold<double>(0, (sum, o) => sum + o.totalHarga);

    return DatasetChartPair(
      line: lineData,
      donut: DonutChartSeriesData(
        title: 'Distribusi Status Pesanan',
        subtitle: 'Total nilai ${Formatters.formatRupiah(totalRevenue)}',
        centerValue: '${orders.length}',
        centerLabel: 'Pesanan',
        segments: segments,
      ),
    );
  }
}
