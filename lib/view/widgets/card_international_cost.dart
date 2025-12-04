
// lib/view/widgets/card_international_cost.dart
part of 'widgets.dart';

class CardInternationalCost extends StatelessWidget {
  final InternationalCost cost;
  const CardInternationalCost(this.cost, {super.key});

  String _formatCurrency(int? value, String? currencyCode) {
    if (value == null) return "-";
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: '${currencyCode ?? "IDR"} ', // Menggunakan mata uang dari API
      decimalDigits: 0,
    );
    return formatter.format(value);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    cost.name ?? "Unknown Courier",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    cost.code?.toUpperCase() ?? "-",
                    style: TextStyle(color: Colors.blue[800], fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text("${cost.service} (${cost.description})"),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "ETD: ${cost.etd?.isEmpty == true ? '-' : cost.etd} hari",
                  style: TextStyle(color: Colors.grey[600]),
                ),
                Text(
                  _formatCurrency(cost.cost, cost.currency),
                  style: TextStyle(
                    color: Colors.blue[800],
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}