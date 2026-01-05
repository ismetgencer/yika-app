// SEPET MANTIĞINI TUTAN BASİT SINIF
class Cart {
  // Sepetteki ürünlerin listesi (Adı ve Fiyatı)
  static List<Map<String, dynamic>> items = [];

  // Sepete Ekle
  static void addItem(String name, double price) {
    items.add({'name': name, 'price': price});
  }

  // Sepetten Çıkar
  static void removeItem(int index) {
    items.removeAt(index);
  }

  // Sepeti Boşalt (Siparişten sonra)
  static void clear() {
    items.clear();
  }

  // Toplam Tutarı Hesapla
  static double getTotal() {
    double total = 0;
    for (var item in items) {
      total += item['price'];
    }
    return total;
  }
}
