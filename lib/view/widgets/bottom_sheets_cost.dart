part of 'widgets.dart';

class BottomSheetCost extends StatelessWidget {
  final Costs cost;

  const BottomSheetCost({super.key, required this.cost});

  // Helper: Format Currency
  String _rupiahMoneyFormatter(int? value) {
    if (value == null) return "Rp0,00";
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );
    return formatter.format(value);
  }

  // Helper: Format ETD
  String _formatEtd(String? etd) {
    if (etd == null || etd.isEmpty) return '-';
    // Handle cases like "1-2 days" or just "1 day"
    return etd.replaceAll('days', 'hari').replaceAll('day', 'hari');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Drag Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // 2. Header: Name (e.g., Jalur Nugraha Ekakurir)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.blue[50],
                child: Icon(Icons.local_shipping, color: Colors.blue[800]),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  cost.name ?? "Unknown Courier",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          
          const Divider(height: 32),

          // 3. Complete Detail Section (All Fields)
          // Displays: Code, Service, Description, ETD
          
          _buildDetailRow("Kode", cost.code?.toUpperCase() ?? "-"), // Added Code
          const SizedBox(height: 12),
          
          _buildDetailRow("Layanan", cost.service ?? "-"), // Service
          const SizedBox(height: 12),
          
          _buildDetailRow("Deskripsi", cost.description ?? "-"), // Description
          const SizedBox(height: 12),
          
          _buildDetailRow("Estimasi Waktu", _formatEtd(cost.etd)), // ETD
          
          const Divider(height: 32),

          // 4. Total Cost Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Total Biaya",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              ),
              Text(
                _rupiahMoneyFormatter(cost.cost),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // 5. Close Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[800],
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                "Tutup", 
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start, // Handles long descriptions better
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey, fontSize: 14),
        ),
        const SizedBox(width: 16), // Spacing
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: Colors.black, 
              fontSize: 14, 
              fontWeight: FontWeight.w500
            ),
          ),
        ),
      ],
    );
  }
}