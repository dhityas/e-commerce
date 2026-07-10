import 'package:apk_marketplace_tidiart/shared/models/product_model.dart';

final List<ProductModel> mockProducts = [
  ProductModel(
    id: 'kujang',
    name: 'Kujang Pajajaran',
    subtitle: 'Miniatur Artefak Budaya',
    price: 1250000,
    imageUrl: 'assets/images/kujang.webp',
    description:
        'Miniatur kujang premium dengan detail ukiran halus dan finishing antique brass untuk koleksi ruang kerja eksekutif.',
    history:
        'Kujang adalah simbol kehormatan Sunda. Filosofinya merepresentasikan keberanian, ketegasan, dan kebijaksanaan pemimpin.',
    specifications: [
      'Material: Brass + Kayu Sonokeling',
      'Ukuran: 28 x 8 cm',
      'Finishing: Antique Gold',
      'Packaging: Kotak Kayu Premium',
    ],
    material: 'Brass',
    materialGroup: 'Kombinasi',
    shapeGroup: 'Miniatur Senjata',
    rating: 4.9,
    stock: 14,
    soldCount: 138,
    releaseDate: DateTime(2025, 11, 9),
  ),
  ProductModel(
    id: 'keris',
    name: 'Keris Nusantara',
    subtitle: 'Souvenir Budaya Eksklusif',
    price: 1725000,
    imageUrl: 'assets/images/keris.jpg',
    description:
        'Replika keris dengan sarung kayu ukir handmade, ideal untuk corporate gifting dan koleksi heritage.',
    history:
        'Keris dikenal sebagai simbol identitas spiritual dan kebudayaan Jawa dengan filosofi keseimbangan kekuatan dan etika.',
    specifications: [
      'Material: Resin Cast + Kayu Mahoni',
      'Ukuran: 32 x 6 cm',
      'Teknik: Hand-finished',
      'Sertifikat: Included',
    ],
    material: 'Wood',
    materialGroup: 'Kombinasi',
    shapeGroup: 'Miniatur Senjata',
    rating: 4.8,
    stock: 9,
    soldCount: 116,
    releaseDate: DateTime(2025, 8, 21),
  ),
  ProductModel(
    id: 'wayang',
    name: 'Wayang',
    subtitle: 'Artefak Seni Tradisi',
    price: 980000,
    imageUrl: 'assets/images/wayang.webp',
    description:
        'Wayang dengan sentuhan batik kontemporer yang memperkuat nuansa budaya pada interior modern.',
    history:
        'Wayang melambangkan siklus kehidupan, harmoni alam, dan perjalanan manusia menuju kebijaksanaan.',
    specifications: [
      'Material: Kayu Jati + Pewarna Alami',
      'Ukuran: 40 x 22 cm',
      'Teknik: Handmade oleh pengrajin lokal',
      'Display stand termasuk',
    ],
    material: 'Batik',
    materialGroup: 'Kayu',
    shapeGroup: 'Pewayangan',
    rating: 4.7,
    stock: 18,
    soldCount: 102,
    releaseDate: DateTime(2025, 4, 15),
  ),
  ProductModel(
    id: 'angklung-mini',
    name: 'Miniatur Angklung',
    subtitle: 'Miniatur Alat Musik Tradisional',
    price: 745000,
    imageUrl: 'assets/images/angklung.webp',
    description:
        'Miniatur angklung handcrafted untuk dekorasi ruang tamu, ruang kerja, atau hadiah institusional.',
    history:
        'Angklung merupakan alat musik bambu khas Sunda yang sarat nilai gotong royong dan harmoni.',
    specifications: [
      'Material: Bambu + Kayu',
      'Ukuran: 35 x 15 cm',
      'Finishing: Natural coat',
      'Termasuk stand display',
    ],
    material: 'Wood',
    materialGroup: 'Kayu',
    shapeGroup: 'Miniatur Alat Musik',
    rating: 4.6,
    stock: 26,
    soldCount: 81,
    releaseDate: DateTime(2025, 12, 3),
  ),
  ProductModel(
    id: 'plakat-custom',
    name: 'Plakat Custom Corporate',
    subtitle: 'Made-to-Order Premium Plaque',
    price: 2150000,
    imageUrl: 'assets/images/custom.jpg',
    description:
        'Plakat custom bergaya museum dengan engraving nama perusahaan, pilihan material brass, resin, atau kayu eksotis.',
    history:
        'Plakat budaya menggabungkan nilai apresiasi modern dengan simbol warisan Nusantara, cocok untuk penghargaan institusional.',
    specifications: [
      'Material: Custom (Wood / Brass / Resin)',
      'Ukuran: 30 x 20 cm',
      'Engraving laser included',
      'Lead time produksi: 7-14 hari',
    ],
    material: 'Resin',
    materialGroup: 'Kombinasi',
    shapeGroup: 'Plakat',
    rating: 5,
    stock: 999,
    soldCount: 220,
    releaseDate: DateTime(2026, 1, 5),
  ),
];
