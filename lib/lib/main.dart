import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MakkahPOSApp());
}

class MakkahPOSApp extends StatelessWidget {
  const MakkahPOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Makkah Kiryana POS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1E1E1E),
        cardColor: const Color(0xFF252526),
      ),
      home: const POSHomeScreen(),
    );
  }
}

class POSHomeScreen extends StatefulWidget {
  const POSHomeScreen({super.key});

  @override
  State<POSHomeScreen> createState() => _POSHomeScreenState();
}

class _POSHomeScreenState extends State<POSHomeScreen> {
  List<Map<String, dynamic>> cart = [];
  double grandTotal = 0.0;

  final TextEditingController productCtrl = TextEditingController();
  final TextEditingController priceCtrl = TextEditingController();
  final TextEditingController qtyCtrl = TextEditingController(text: '1');

  void addItem() {
    if (productCtrl.text.isEmpty || priceCtrl.text.isEmpty) return;
    double price = double.tryParse(priceCtrl.text) ?? 0.0;
    int qty = int.tryParse(qtyCtrl.text) ?? 1;
    double total = price * qty;

    setState(() {
      cart.add({
        'name': productCtrl.text,
        'price': price,
        'qty': qty,
        'total': total,
      });
      grandTotal += total;
      productCtrl.clear();
      priceCtrl.clear();
      qtyCtrl.text = '1';
    });
  }

  @override
  Widget build(BuildContext context) {
    // Screen width check for Desktop vs Mobile UI
    bool isDesktop = MediaQuery.of(context).size.width > 800;

    return Shortcuts(
      shortcuts: <LogicalKeySet, Intent>{
        LogicalKeySet(LogicalKeyboardKey.f2): const ClearCartIntent(),
        LogicalKeySet(LogicalKeyboardKey.f5): const CompleteSaleIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          ClearCartIntent: CallbackAction<ClearCartIntent>(
            onInvoke: (intent) => setState(() {
              cart.clear();
              grandTotal = 0.0;
            }),
          ),
          CompleteSaleIntent: CallbackAction<CompleteSaleIntent>(
            onInvoke: (intent) => showCheckoutDialog(),
          ),
        },
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: const Color(0xFF111111),
            title: const Text('MAKKAH KIRYANA POS', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
            actions: [
              Chip(
                label: Text(isDesktop ? "DESKTOP MODE [F2: New, F5: Pay]" : "MOBILE TOUCH MODE"),
                backgroundColor: Colors.blueGrey,
              ),
              const SizedBox(width: 10),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              children: [
                // Input Controls Section
                Container(
                  padding: const EdgeInsets.all(10),
                  color: const Color(0xFF252526),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: productCtrl,
                          decoration: const InputDecoration(labelText: 'Product Name / Barcode', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 1,
                        child: TextField(
                          controller: qtyCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Qty', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: priceCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Price (Rs)', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: addItem,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black, padding: const EdgeInsets.all(18)),
                        child: const Text('ADD ITEM', style: TextStyle(fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Cart Grid (Bright Yellow Table Layout)
                Expanded(
                  child: Container(
                    color: const Color(0xFFFFF2A8),
                    child: ListView.builder(
                      itemCount: cart.length,
                      itemBuilder: (context, index) {
                        final item = cart[index];
                        return Container(
                          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.black26))),
                          child: ListTile(
                            title: Text(item['name'], style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                            subtitle: Text("Qty: ${item['qty']} x Rs. ${item['price']}", style: const TextStyle(color: Colors.black87)),
                            trailing: Text("Rs. ${item['total']}", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Footer Total & Actions
                Container(
                  padding: const EdgeInsets.all(15),
                  color: const Color(0xFF252526),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("TOTAL ITEMS: ${cart.length}", style: const TextStyle(color: Colors.grey)),
                          Text("GRAND TOTAL: Rs. ${grandTotal.toStringAsFixed(2)}", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.redAccent)),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: showCheckoutDialog,
                        icon: const Icon(Icons.check_circle),
                        label: const Text("COMPLETE SALE (F5)"),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15)),
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  void showCheckoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Sale Checkout"),
        content: Text("Total Payment Received: Rs. ${grandTotal.toStringAsFixed(2)}"),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                cart.clear();
                grandTotal = 0.0;
              });
              Navigator.pop(context);
            },
            child: const Text("PRINT & CLOSE"),
          )
        ],
      ),
    );
  }
}

class ClearCartIntent extends Intent { const ClearCartIntent(); }
class CompleteSaleIntent extends Intent { const CompleteSaleIntent(); }
