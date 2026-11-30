import 'produk.dart';
import 'transaksi.dart';
import 'exceptions.dart';

class Keranjang {
  final List<Produk> isi = [];
  final Map<String, int> jumlahPerProduk = {};

  void tambah(Produk produk, {int jumlah = 1}) {
    if (jumlah <= 0) {
      throw ArgumentError('Jumlah harus lebih dari nol');
    }

    if (!jumlahPerProduk.containsKey(produk.kode)) {
      isi.add(produk);
      jumlahPerProduk[produk.kode] = jumlah;
    } else {
      jumlahPerProduk[produk.kode] =
          jumlahPerProduk[produk.kode]! + jumlah;
    }
  }

  void kosongkan() {
    isi.clear();
    jumlahPerProduk.clear();
  }

  Transaksi checkout() {
    if (isi.isEmpty) {
      throw KeranjangKosongException(
        'Keranjang masih kosong, tidak bisa checkout',
      );
    }

    // Memeriksa kecukupan stok semua produk
    for (final produk in isi) {
      final jumlah = jumlahPerProduk[produk.kode] ?? 0;

      if (jumlah > produk.stok) {
        throw StokTidakCukupException(
          'Stok ${produk.nama} tidak cukup '
              '(tersedia: ${produk.stok}, diminta: $jumlah)',
        );
      }
    }

    final transaksi =
    Transaksi('TRX${DateTime.now().millisecondsSinceEpoch}');

    // Mengurangi stok dan memasukkan produk ke transaksi
    for (final produk in isi) {
      final jumlah = jumlahPerProduk[produk.kode] ?? 0;

      produk.kurangiStok(jumlah);

      transaksi.tambahItem(produk, jumlah);
    }

    kosongkan();
    return transaksi;
  }
}