import 'package:flutter/material.dart';

class NearbyCentersScreen extends StatefulWidget {
  const NearbyCentersScreen({super.key});

  @override
  State<NearbyCentersScreen> createState() => _NearbyCentersScreenState();
}

class _NearbyCentersScreenState extends State<NearbyCentersScreen> {
  String selectedCity = "Delhi";
  String searchQuery = "";

  /// 🔥 22 CITIES WITH RATINGS & REVIEWS
  final Map<String, List<Map<String, dynamic>>> cityCenters = {
    "Delhi": [
      {"name": "Eco E-Waste Recycler", "address": "Rohini, Delhi", "phone": "+91 9876543210", "rating": 4.6, "reviews": 120},
      {"name": "Green Tech Recyclers", "address": "Lajpat Nagar, Delhi", "phone": "+91 9123456789", "rating": 4.4, "reviews": 95},
    ],
    "Noida": [
      {"name": "Green Recycle Hub", "address": "Sector 18, Noida", "phone": "+91 9988776655", "rating": 4.7, "reviews": 140},
      {"name": "EcoCare Recycling", "address": "Sector 62, Noida", "phone": "+91 9090909090", "rating": 4.3, "reviews": 80},
    ],
    "Agra": [
      {"name": "Agra E-Waste Center", "address": "Sikandra, Agra", "phone": "+91 8888777766", "rating": 4.5, "reviews": 70},
      {"name": "Clean Earth Recycler", "address": "Shahganj, Agra", "phone": "+91 7777666655", "rating": 4.2, "reviews": 60},
    ],
    "Lucknow": [
      {"name": "Lucknow Green Recycling", "address": "Alambagh", "phone": "+91 9898981212", "rating": 4.6, "reviews": 110},
      {"name": "EcoCare Lucknow", "address": "Gomti Nagar", "phone": "+91 9797973434", "rating": 4.3, "reviews": 75},
    ],
    "Kanpur": [
      {"name": "Kanpur E-Waste Hub", "address": "Kalyanpur", "phone": "+91 9696965656", "rating": 4.4, "reviews": 68},
      {"name": "Green Earth Kanpur", "address": "Rawatpur", "phone": "+91 9595957878", "rating": 4.1, "reviews": 52},
    ],
    "Meerut": [
      {"name": "Meerut Green Recycling", "address": "Shastri Nagar", "phone": "+91 9090807070", "rating": 4.3, "reviews": 64},
      {"name": "EcoCare Meerut", "address": "Ganga Nagar", "phone": "+91 8989706060", "rating": 4.2, "reviews": 58},
    ],
    "Ghaziabad": [
      {"name": "Ghaziabad E-Waste Hub", "address": "Raj Nagar", "phone": "+91 8877669988", "rating": 4.5, "reviews": 90},
      {"name": "Green Tech Ghaziabad", "address": "Indirapuram", "phone": "+91 8766554433", "rating": 4.4, "reviews": 85},
    ],
    "Jaipur": [
      {"name": "Jaipur Eco Recycling", "address": "Malviya Nagar", "phone": "+91 8655443322", "rating": 4.6, "reviews": 100},
      {"name": "Pink City Green Center", "address": "Vaishali Nagar", "phone": "+91 8544332211", "rating": 4.3, "reviews": 78},
    ],
    "Chandigarh": [
      {"name": "Chandigarh E-Waste Center", "address": "Sector 17", "phone": "+91 8433221100", "rating": 4.7, "reviews": 130},
      {"name": "Green Vision Chandigarh", "address": "Sector 35", "phone": "+91 8322110099", "rating": 4.5, "reviews": 105},
    ],
    "Bhopal": [
      {"name": "Bhopal Eco Recycling", "address": "MP Nagar", "phone": "+91 8211009988", "rating": 4.4, "reviews": 72},
      {"name": "Green Earth Bhopal", "address": "Arera Colony", "phone": "+91 8100998877", "rating": 4.2, "reviews": 60},
    ],
    "Indore": [
      {"name": "Indore Green Recycle", "address": "Vijay Nagar", "phone": "+91 8099887766", "rating": 4.6, "reviews": 98},
      {"name": "Clean Indore Hub", "address": "Palasia", "phone": "+91 7988776655", "rating": 4.3, "reviews": 70},
    ],
    "Gwalior": [
      {"name": "Gwalior Eco Center", "address": "City Center", "phone": "+91 7877665544", "rating": 4.2, "reviews": 55},
      {"name": "Green Earth Gwalior", "address": "Lashkar", "phone": "+91 7766554433", "rating": 4.1, "reviews": 48},
    ],
    "Patna": [
      {"name": "Patna E-Waste Hub", "address": "Boring Road", "phone": "+91 7655443322", "rating": 4.4, "reviews": 82},
      {"name": "Green Bihar Recycling", "address": "Kankarbagh", "phone": "+91 7544332211", "rating": 4.3, "reviews": 76},
    ],
    "Ranchi": [
      {"name": "Ranchi Green Recycling", "address": "Main Road", "phone": "+91 7433221100", "rating": 4.2, "reviews": 50},
      {"name": "EcoCare Ranchi", "address": "Doranda", "phone": "+91 7322110099", "rating": 4.1, "reviews": 46},
    ],
    "Varanasi": [
      {"name": "Varanasi Eco Recycle", "address": "Lanka", "phone": "+91 7211009988", "rating": 4.5, "reviews": 88},
      {"name": "Green Ganga Recycler", "address": "Sigra", "phone": "+91 7100998877", "rating": 4.4, "reviews": 80},
    ],
    "Prayagraj": [
      {"name": "Prayagraj E-Waste Center", "address": "Civil Lines", "phone": "+91 7099887766", "rating": 4.3, "reviews": 66},
      {"name": "Green Sangam Hub", "address": "Naini", "phone": "+91 6988776655", "rating": 4.2, "reviews": 60},
    ],
    "Udaipur": [
      {"name": "Udaipur Eco Recycling", "address": "Hiran Magri", "phone": "+91 6877665544", "rating": 4.6, "reviews": 92},
      {"name": "Green Lake Recyclers", "address": "Fatehpura", "phone": "+91 6766554433", "rating": 4.4, "reviews": 85},
    ],
    "Jodhpur": [
      {"name": "Jodhpur Green Recycling", "address": "Ratanada", "phone": "+91 6655443322", "rating": 4.3, "reviews": 63},
      {"name": "EcoCare Jodhpur", "address": "Paota", "phone": "+91 6544332211", "rating": 4.2, "reviews": 58},
    ],
    "Ajmer": [
      {"name": "Ajmer Eco Center", "address": "Civil Lines", "phone": "+91 6433221100", "rating": 4.2, "reviews": 52},
      {"name": "Green Earth Ajmer", "address": "Vaishali Nagar", "phone": "+91 6322110099", "rating": 4.1, "reviews": 47},
    ],
  };

  @override
  Widget build(BuildContext context) {
    final allCenters = cityCenters[selectedCity]!;
    final filteredCenters = allCenters.where((center) {
      final name = center["name"].toString().toLowerCase();
      final address = center["address"].toString().toLowerCase();
      return name.contains(searchQuery) || address.contains(searchQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Nearby Recycling Centers"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // CITY DROPDOWN
            DropdownButtonFormField<String>(
              value: selectedCity,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              items: cityCenters.keys
                  .map((city) => DropdownMenuItem(value: city, child: Text(city)))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedCity = value!;
                  searchQuery = "";
                });
              },
            ),
            const SizedBox(height: 14),

            // SEARCH
            TextField(
              onChanged: (value) => setState(() => searchQuery = value.toLowerCase()),
              decoration: InputDecoration(
                hintText: "Search center or area...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // LIST
            Expanded(
              child: filteredCenters.isEmpty
                  ? const Center(child: Text("No centers found"))
                  : ListView.builder(
                itemCount: filteredCenters.length,
                itemBuilder: (context, index) {
                  final c = filteredCenters[index];
                  return Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18)),
                    child: ListTile(
                      leading: const Icon(Icons.recycling,
                          color: Colors.green),
                      title: Text(c["name"],
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                          "${c["address"]}\n⭐ ${c["rating"]} (${c["reviews"]} reviews)\n📞 ${c["phone"]}"),
                      isThreeLine: true,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
