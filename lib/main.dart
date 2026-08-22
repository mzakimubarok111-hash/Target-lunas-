import 'package:flutter/material.dart';

void main() {
  runApp(const TargetLunasApp());
}

class TargetLunasApp extends StatelessWidget {
  const TargetLunasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Target Lunas',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  double target = 0;
  int days = 0;
  double progress = 0;
  double income = 0;
  double expense = 0;
  double debt = 0;

  double get remaining => (target - progress).clamp(0, double.infinity);
  double get dailyNeed => days > 0 ? remaining / days : 0;

  String money(double value) {
    final s = value.round().toString();
    final out = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) out.write('.');
      out.write(s[i]);
    }
    return 'Rp$out';
  }

  Future<void> setTarget() async {
    final targetCtl = TextEditingController(text: target == 0 ? '' : target.round().toString());
    final daysCtl = TextEditingController(text: days == 0 ? '' : days.toString());
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Atur Target Lunas'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: targetCtl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Target uang (Rp)'),
            ),
            TextField(
              controller: daysCtl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Target berapa hari'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              setState(() {
                target = double.tryParse(targetCtl.text) ?? 0;
                days = int.tryParse(daysCtl.text) ?? 0;
              });
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> addTransaction() async {
    final amountCtl = TextEditingController();
    String type = 'Pemasukan';
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: const Text('Tambah Transaksi'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: type,
                items: const [
                  DropdownMenuItem(value: 'Pemasukan', child: Text('Pemasukan')),
                  DropdownMenuItem(value: 'Pengeluaran', child: Text('Pengeluaran')),
                  DropdownMenuItem(value: 'Bayar Hutang', child: Text('Bayar Hutang')),
                ],
                onChanged: (v) => setLocal(() => type = v ?? 'Pemasukan'),
              ),
              TextField(
                controller: amountCtl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Nominal (Rp)'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Simpan')),
          ],
        ),
      ),
    );
    if (ok == true) {
      final amount = double.tryParse(amountCtl.text) ?? 0;
      setState(() {
        if (type == 'Pemasukan') {
          income += amount;
          progress += amount;
        } else if (type == 'Pengeluaran') {
          expense += amount;
          progress = (progress - amount).clamp(0, double.infinity);
        } else {
          debt = (debt - amount).clamp(0, double.infinity);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pct = target > 0 ? (progress / target).clamp(0, 1) : 0.0;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Target Lunas', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addTransaction,
        icon: const Icon(Icons.add),
        label: const Text('Transaksi'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('🎯 Target Lunas', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(target > 0 ? money(target) : 'Belum ada target', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  if (target > 0) ...[
                    const SizedBox(height: 12),
                    LinearProgressIndicator(value: pct, minHeight: 10),
                    const SizedBox(height: 8),
                    Text('${(pct * 100).toStringAsFixed(0)}% tercapai • ${money(progress)} dari ${money(target)}'),
                    Text('Sisa: ${money(remaining)}'),
                  ],
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: setTarget,
                    icon: const Icon(Icons.flag),
                    label: const Text('Atur Target & Hari'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (target > 0 && days > 0)
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_month),
                title: Text('Target $days hari'),
                subtitle: Text('Perlu sekitar ${money(dailyNeed)} per hari untuk mencapai target.'),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _stat('Pemasukan', money(income), Icons.arrow_downward)),
              const SizedBox(width: 8),
              Expanded(child: _stat('Pengeluaran', money(expense), Icons.arrow_upward)),
            ],
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.credit_card),
              title: const Text('Hutang'),
              trailing: Text(money(debt), style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Cara pakai', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text('1. Atur target uang dan jumlah hari.\n2. Tambahkan pemasukan untuk menambah progres.\n3. Tambahkan pengeluaran untuk mengurangi progres.\n4. Gunakan Bayar Hutang untuk mencatat pembayaran hutang.'),
        ],
      ),
    );
  }

  Widget _stat(String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Icon(icon),
            const SizedBox(height: 5),
            Text(title),
            const SizedBox(height: 3),
            FittedBox(child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
          ],
        ),
      ),
    );
  }
}
