import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'cart_model.dart';

class SchedulePickupScreen extends StatefulWidget {
  const SchedulePickupScreen({super.key});

  @override
  State<SchedulePickupScreen> createState() => _SchedulePickupScreenState();
}

class _SchedulePickupScreenState extends State<SchedulePickupScreen> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String _selectedTime = "09:00 - 11:00";
  bool _isLoading = false;

  final List<String> _timeSlots = [
    "09:00 - 11:00",
    "11:00 - 13:00",
    "13:00 - 15:00",
    "15:00 - 17:00",
    "17:00 - 19:00",
  ];

  Future<void> _createOrder() async {
    setState(() => _isLoading = true);
    final user = FirebaseAuth.instance.currentUser;

    String serviceSummary = Cart.items.map((e) => e['name']).join(", ");
    double totalPrice = Cart.getTotal();

    try {
      await FirebaseFirestore.instance.collection('orders').add({
        'userId': user!.uid,
        'date': _selectedDate.toIso8601String(),
        'timeSlot': _selectedTime,
        'status': 'Sipariş Alındı',
        'serviceType': serviceSummary,
        'items': Cart.items,
        'price': totalPrice,
        'createdAt': FieldValue.serverTimestamp(),
      });

      Cart.clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Sipariş başarıyla oluşturuldu!")),
        );
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Hata: $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (Cart.items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text("Hata")),
        body: Center(
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Sepet Boş, Geri Dön"),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Teslimat Zamanı")),
      // Column kullandık ama yapıyı değiştirdik
      body: Column(
        children: [
          // 1. KISIM: KAYDIRILABİLİR ALAN (Expanded ile kalan boşluğu kaplar)
          Expanded(
            child: SingleChildScrollView(
              // İçeriği kaydırılabilir yapar
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ÖZET KUTUSU
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.blue.withAlpha((0.1 * 255).round()),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "Toplam Tutar",
                          style: TextStyle(color: Colors.blue[800]),
                        ),
                        Text(
                          "${Cart.getTotal()} TL",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[800],
                          ),
                        ),
                        Text(
                          "${Cart.items.length} Parça Ürün",
                          style: TextStyle(color: Colors.blue[800]),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    "Tarih Seçin",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: CalendarDatePicker(
                      initialDate: _selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 14)),
                      onDateChanged: (date) =>
                          setState(() => _selectedDate = date),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Saat Aralığı",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10, // Alt satıra geçerse araya boşluk koy
                    children: _timeSlots.map((time) {
                      final isSelected = _selectedTime == time;
                      return ChoiceChip(
                        label: Text(time),
                        selected: isSelected,
                        selectedColor: const Color(0xFF135BEC),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                        ),
                        onSelected: (selected) =>
                            setState(() => _selectedTime = time),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20), // En altta biraz boşluk bırak
                ],
              ),
            ),
          ),

          // 2. KISIM: SABİT BUTON (Kaydırma alanının dışında, en altta durur)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha((0.05 * 255).round()),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _createOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF135BEC),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Siparişi Onayla",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
