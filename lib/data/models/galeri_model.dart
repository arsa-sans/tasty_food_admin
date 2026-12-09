import '../../core/utils/formatters.dart';

class GaleriModel {
  final int id;
  final String? image;
  final String? imageUrl;
  final String judul;
  final String? deskripsi;
  final DateTime? createdAt;

  GaleriModel({
    required this.id,
    this.image,
    this.imageUrl,
    required this.judul,
    this.deskripsi,
    this.createdAt,
  });

  factory GaleriModel.fromJson(Map<String, dynamic> json) {
    return GaleriModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      image: json['image']?.toString(),
      imageUrl: json['image_url']?.toString(),
      judul: json['judul']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString(),
      createdAt: Formatters.parseDate(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image': image,
      'image_url': imageUrl,
      'judul': judul,
      'deskripsi': deskripsi,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
