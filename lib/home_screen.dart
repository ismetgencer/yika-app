import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_model.dart'; // Sepet modelini çağırdık

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    if (user == null) {
      return const Scaffold(body: Center(child: Text("Oturum açın")));
    }

    return Scaffold(
      // SAĞ ALT KÖŞEYE SEPET BUTONU
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/cart');
        },
        backgroundColor: const Color(0xFF135BEC),
        icon: const Icon(Icons.shopping_cart, color: Colors.white),
        label: Text(
          "Sepetim (${Cart.items.length})",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          String displayName = "Misafir";
          if (snapshot.hasData && snapshot.data!.data() != null) {
            var data = snapshot.data!.data() as Map<String, dynamic>;
            displayName = (data['fullName'] ?? "Misafir").split(' ')[0];
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Başlık
                  Text(
                    "Merhaba, $displayName 👋",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode
                          ? Colors.white
                          : const Color(0xFF1E293B),
                    ),
                  ),
                  const Text(
                    "Sepetini oluşturmaya başla!",
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 30),

                  // Hizmetler Başlığı
                  Text(
                    "Hizmetler & Fiyatlar",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode
                          ? Colors.white
                          : const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Hizmet Listesi (Fiyatlarıyla)
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 0.9, // Kartları biraz uzattık
                    children: [
                      _buildServiceCard(
                        "Yıkama & Ütü",
                        150.0,
                        Icons.local_laundry_service,
                        Colors.blue,
                        context,
                      ),
                      _buildServiceCard(
                        "Kuru Temizleme",
                        200.0,
                        Icons.dry_cleaning,
                        Colors.purple,
                        context,
                      ),
                      _buildServiceCard(
                        "Sadece Ütü",
                        100.0,
                        Icons.iron,
                        Colors.orange,
                        context,
                      ),
                      _buildServiceCard(
                        "Yorgan Yıkama",
                        300.0,
                        Icons.bed,
                        Colors.teal,
                        context,
                      ),
                    ],
                  ),
                  const SizedBox(height: 80), // Sepet butonu altında boşluk
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildServiceCard(
    String title,
    double price,
    IconData icon,
    Color color,
    BuildContext context,
  ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        // --- SEPETE EKLEME İŞLEMİ ---
        setState(() {
          Cart.addItem(title, price);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("$title sepete eklendi!"),
            duration: const Duration(milliseconds: 800),
            backgroundColor: Colors.green,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha((0.05 * 255).round()),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withAlpha((0.1 * 255).round()),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              "$price TL",
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "+ Sepete Ekle",
              style: TextStyle(color: Colors.blue, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
