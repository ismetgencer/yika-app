import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrderListScreen extends StatelessWidget {
  const OrderListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text("Giriş yapmalısınız"));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Siparişlerim"), centerTitle: true),
      body: StreamBuilder<QuerySnapshot>(
        // 'snapshots()' sayesinde veritabanındaki her değişiklik anında buraya yansır (CANLI)
        // NOT: Bu sorgu (where + orderBy) Firebase'de INDEX gerektirir.
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: user.uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          // 1. HATA YAKALAMA (Index linkini görmek için burası ŞART)
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: SelectableText(
                  // Linki kopyalayabilmen için Selectable yaptık
                  "Hata Oluştu! (Index Eksik Olabilir):\n\n${snapshot.error}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "Henüz siparişiniz yok",
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          final orders = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index].data() as Map<String, dynamic>;

              // Tarih ve Tutar Güvenliği
              DateTime date = DateTime.now();
              if (order['date'] != null) {
                date = DateTime.parse(order['date']);
              }

              final status = order['status'] ?? 'Bekleniyor';
              final serviceType = order['serviceType'] ?? 'Hizmet';
              final price = order['price'] ?? 0;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    // Yeni Flutter sürümlerine uygun şeffaflık ayarı
                    backgroundColor: _getStatusColor(
                      status,
                    ).withAlpha((0.1 * 255).round()),
                    child: Icon(
                      Icons.local_laundry_service,
                      color: _getStatusColor(status),
                    ),
                  ),
                  title: Text(
                    serviceType,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "${date.day}.${date.month}.${date.year} • ${order['timeSlot']}",
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "$price TL",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        status,
                        style: TextStyle(
                          color: _getStatusColor(status),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    if (status.contains("Teslim")) return Colors.green;
    if (status.contains("Yolda")) return Colors.orange;
    return const Color(0xFF135BEC);
  }
}
