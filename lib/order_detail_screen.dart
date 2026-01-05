import 'package:flutter/material.dart';

class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF135BEC);
    return Scaffold(
      appBar: AppBar(title: const Text('Sipariş #24819'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha((0.05 * 255).round()),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.local_laundry_service,
                      color: primaryColor,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Yıkanıyor',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      Text(
                        'Tahmini Teslim: Bugün, 17:00',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildStatusStep(true, "Sipariş Alındı", "10:30", true),
            _buildStatusStep(true, "Teslim Alındı", "11:15", true),
            _buildStatusStep(true, "Yıkanıyor", "İşlemde", false),
            _buildStatusStep(false, "Ütüleniyor", "Bekliyor", false),
            _buildStatusStep(false, "Teslimatta", "Bekliyor", false),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusStep(
    bool isActive,
    String title,
    String time,
    bool isCompleted,
  ) {
    const primaryColor = Color(0xFF135BEC);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              isCompleted
                  ? Icons.check_circle
                  : (isActive
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked),
              color: isActive ? primaryColor : Colors.grey,
            ),
            Container(
              width: 2,
              height: 40,
              color: isActive ? primaryColor : Colors.grey[300],
            ),
          ],
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isActive ? primaryColor : Colors.grey,
              ),
            ),
            Text(
              time,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ],
    );
  }
}
