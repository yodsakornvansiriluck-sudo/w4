import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Snack Shop',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFF7F3),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFB6A5),
          primary: const Color(0xFFFF8A65),
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF6B3E26),
          ),
        ),
      ),
      home: const MyHomePage(title: '🍪 ร้านขนมหวาน'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _snackNameCtrl = TextEditingController();
  final _snackTypeCtrl = TextEditingController();
  final _snackPriceCtrl = TextEditingController();

  void addSnack() async {
    String _name = _snackNameCtrl.text;
    String _type = _snackTypeCtrl.text;
    String _price = _snackPriceCtrl.text;

    try {
      await FirebaseFirestore.instance.collection("snacks").add({
        "snackName": _name,
        "snackType": _type,
        "snackPrice": _price,
      });

      _snackNameCtrl.clear();
      _snackTypeCtrl.clear();
      _snackPriceCtrl.clear();
    } catch (e) {
      print("error : $e");
    }
  }

  InputDecoration _input(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFFFF8A65)),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(25),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            /// 🧁 INPUT
            TextField(
              controller: _snackNameCtrl,
              decoration: _input("ชื่อขนม", Icons.cookie),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _snackTypeCtrl,
              decoration: _input("ประเภทขนม", Icons.icecream),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _snackPriceCtrl,
              decoration: _input("ราคา", Icons.attach_money),
            ),
            const SizedBox(height: 20),

            /// 🍰 BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF8A65),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                onPressed: addSnack,
                child: const Text(
                  "เพิ่มขนม",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// 🍩 GRID
            Expanded(
              child: StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection("snacks")
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;

                  return GridView.builder(
                    itemCount: docs.length,
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 15,
                      crossAxisSpacing: 15,
                      childAspectRatio: 1.1,
                    ),
                    itemBuilder: (context, index) {
                      final s =
                      docs[index].data() as Map<String, dynamic>;

                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  SnackDetailPage(snack: s),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.orange.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.cake,
                                  color: Color(0xFFFF8A65),
                                  size: 40),
                              const SizedBox(height: 10),
                              Text(
                                s["snackName"],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Color(0xFF6B3E26),
                                ),
                              ),
                              Text(
                                "฿ ${s["snackPrice"]}",
                                style: const TextStyle(
                                  color: Colors.brown,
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
            ),
          ],
        ),
      ),
    );
  }
}

class SnackDetailPage extends StatelessWidget {
  final snack;
  const SnackDetailPage({super.key, required this.snack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("🍮 รายละเอียดขนม")),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(30),
          margin: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.brown.withOpacity(0.1),
                blurRadius: 20,
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cake,
                  size: 60, color: Color(0xFFFF8A65)),
              const SizedBox(height: 20),
              Text(snack["snackName"],
                  style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text("ประเภท: ${snack["snackType"]}"),
              Text("ราคา: ฿${snack["snackPrice"]}"),
            ],
          ),
        ),
      ),
    );
  }
}
