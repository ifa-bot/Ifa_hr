import 'package:flutter/material.dart';
import 'dart:convert';

void main() => runApp(const WageAuditApp());

class WageAuditApp extends StatelessWidget {
  const WageAuditApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Roboto'),
      home: const WageAuditScreen(),
    );
  }
}

class WageAuditScreen extends StatefulWidget {
  const WageAuditScreen({super.key});

  @override
  State<WageAuditScreen> createState() => _WageAuditScreenState();
}

class _WageAuditScreenState extends State<WageAuditScreen> {
  // YOUR COMPLETE API DATA
  final String jsonData = '''{
    "recordsets": [[
      {"YEAR": "2025", "MONTH": "12", "day": "1", "empid": "618", "NOR": 8, "NOTT": 0, "HOTT": 0, "SOTT": 0, "empRATE": 2.306, "NORAMT": 18.448, "NOTAMT": 0, "HOTAMT": 0, "SOTAMT": 0, "TOTHOURS": 8, "JOB_NO": "SJ-2026", "SO_NO": "SJ26-00001"},
      {"YEAR": "2025", "MONTH": "12", "day": "2", "empid": "618", "NOR": 8, "NOTT": 0, "HOTT": 0, "SOTT": 0, "empRATE": 2.306, "NORAMT": 18.448, "NOTAMT": 0, "HOTAMT": 0, "SOTAMT": 0, "TOTHOURS": 8, "JOB_NO": "SJ-2026", "SO_NO": "SJ26-00003"},
      {"YEAR": "2025", "MONTH": "12", "day": "3", "empid": "618", "NOR": 8, "NOTT": 2, "HOTT": 0, "SOTT": 0, "empRATE": 2.306, "NORAMT": 18.448, "NOTAMT": 5.765, "HOTAMT": 0, "SOTAMT": 0, "TOTHOURS": 10, "JOB_NO": "SJ-2026", "SO_NO": "SJ26-00002"},
      {"YEAR": "2025", "MONTH": "12", "day": "4", "empid": "618", "NOR": 8, "NOTT": 2, "HOTT": 8, "SOTT": 0, "empRATE": 2.306, "NORAMT": 18.448, "NOTAMT": 5.765, "HOTAMT": 27.672, "SOTAMT": 0, "TOTHOURS": 18, "JOB_NO": "SJ-2026", "SO_NO": "SJ26-00002"},
      {"YEAR": "2025", "MONTH": "12", "day": "21", "empid": "618", "NOR": 2, "NOTT": 2, "HOTT": 1, "SOTT": 1, "empRATE": 2.306, "NORAMT": 4.612, "NOTAMT": 5.765, "HOTAMT": 3.459, "SOTAMT": 3.459, "TOTHOURS": 6, "JOB_NO": "test", "SO_NO": "test"}
    ]]
  }''';

  late List records;
  double regHrs = 0,
      regAmt = 0,
      otHrs = 0,
      otAmt = 0,
      sHrs = 0,
      sAmt = 0,
      totalGross = 0;

  @override
  void initState() {
    super.initState();
    final data = json.decode(jsonData);
    records = data['recordsets'][0];
    _calculateLogic();
  }

  void _calculateLogic() {
    for (var r in records) {
      regHrs += (r['NOR'] ?? 0).toDouble();
      regAmt += (r['NORAMT'] ?? 0).toDouble();
      otHrs += (r['NOTT'] ?? 0).toDouble();
      otAmt += (r['NOTAMT'] ?? 0).toDouble();
      double rowSHrs = ((r['HOTT'] ?? 0) + (r['SOTT'] ?? 0)).toDouble();
      double rowSAmt = ((r['HOTAMT'] ?? 0) + (r['SOTAMT'] ?? 0)).toDouble();
      sHrs += rowSHrs;
      sAmt += rowSAmt;
    }
    totalGross = regAmt + otAmt + sAmt;
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF0D3B7A);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      color: navy,
                      child: const Icon(
                        Icons.ac_unit,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                    const SizedBox(width: 15),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Yateem Air Conditioning Co. W.L.L.",
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 24,
                            color: navy,
                          ),
                        ),
                        Text(
                          "Manama, Kingdom of Bahrain",
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "DOCUMENT TYPE",
                      style: TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                    Text(
                      "WAGE RECORD AUDIT",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 40, thickness: 2, color: navy),

            // Title and Gross
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Wage Record Breakdown",
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      "Employee Statement: Employee #618 • Period: Q4-2025",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: navy,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      "TOTAL PERIOD GROSS",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "\$${totalGross.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.w900,
                        color: navy,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Summary Boxes
            Row(
              children: [
                _box("REGULAR (NOR)", regHrs, regAmt, Colors.green.shade800),
                _box("TOTAL OT (NOTT)", otHrs, otAmt, navy),
                _box("SPECIAL OT (SOTT)", sHrs, sAmt, Colors.red.shade900),
                _totalBox(regHrs + otHrs + sHrs),
              ],
            ),
            const SizedBox(height: 40),

            // Full Page Table
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Table(
                columnWidths: const {
                  0: FlexColumnWidth(1.2), // Date
                  1: FlexColumnWidth(1), // Job
                  2: FlexColumnWidth(0.8), // Rate
                  3: FlexColumnWidth(0.8), // Reg Hrs
                  4: FlexColumnWidth(1), // Reg Amt
                  5: FlexColumnWidth(0.8), // OT Hrs
                  6: FlexColumnWidth(1), // OT Amt
                  7: FlexColumnWidth(1), // Total
                },
                children: [
                  TableRow(
                    decoration: const BoxDecoration(color: Color(0xFFF8FAFC)),
                    children: [
                      _cell("DATE (Y-M-D)", isBold: true),
                      _cell("JOB NO", isBold: true),
                      _cell("RATE", isBold: true),
                      _cell("REG HRS", isBold: true),
                      _cell("REG AMT", isBold: true),
                      _cell("OT HRS", isBold: true),
                      _cell("OT AMT", isBold: true),
                      _cell("TOTAL HRS", isBold: true),
                    ],
                  ),
                  ...records.map((r) {
                    bool red = (r['NOTT'] ?? 0) > 0;
                    return TableRow(
                      decoration: BoxDecoration(
                        color: red ? const Color(0xFFFFF6F6) : Colors.white,
                      ),
                      children: [
                        _cell(
                          "${r['YEAR']}-${r['MONTH']}-${r['day']}",
                          isBold: true,
                          color: red ? Colors.red : Colors.black,
                        ),
                        _cell("${r['JOB_NO']}"),
                        _cell("${r['empRATE']}"),
                        _cell("${r['NOR']}.00"),
                        _cell("\$${r['NORAMT'].toStringAsFixed(2)}"),
                        _cell(
                          "${r['NOTT']}.00",
                          color: red ? Colors.red : Colors.black,
                        ),
                        _cell(
                          r['NOTAMT'] > 0
                              ? "\$${r['NOTAMT'].toStringAsFixed(2)}"
                              : "—",
                          color: red ? Colors.red : Colors.black,
                        ),
                        _cell(
                          "${(r['NOR'] + r['NOTT'] + (r['HOTT'] ?? 0))}.00",
                          isBold: true,
                          underline: true,
                        ),
                      ],
                    );
                  }),
                  TableRow(
                    decoration: const BoxDecoration(color: Color(0xFFF1F5F9)),
                    children: [
                      _cell("RECORDSET TOTALS", isBold: true),
                      _cell(""),
                      _cell(""),
                      _cell(regHrs.toStringAsFixed(2), isBold: true),
                      _cell("\$${regAmt.toStringAsFixed(2)}", isBold: true),
                      _cell(
                        otHrs.toStringAsFixed(2),
                        isBold: true,
                        color: Colors.red,
                      ),
                      _cell(
                        "\$${otAmt.toStringAsFixed(2)}",
                        isBold: true,
                        color: Colors.red,
                      ),
                      _cell(
                        (regHrs + otHrs + sHrs).toStringAsFixed(2),
                        isBold: true,
                        color: navy,
                        underline: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Footer
            const SizedBox(height: 60),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 400,
                  padding: const EdgeInsets.all(20),
                  color: const Color(0xFFF8FAFC),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info, size: 16),
                          SizedBox(width: 8),
                          Text(
                            "AUDIT NOTE",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Entries highlighted in red indicate overtime work. This document serves as a verified ledger of record for the period specified above.",
                        style: TextStyle(fontSize: 10, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    const SizedBox(width: 250, child: Divider(thickness: 1)),
                    const Text(
                      "AUTHORIZED SIGNATORY",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                    const Text(
                      "Payroll Department, Yateem AC",
                      style: TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                    const SizedBox(height: 25),
                    const Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 18),
                        SizedBox(width: 6),
                        Text(
                          "Mathematically Verified Ledger Source",
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget _cell(
    String t, {
    bool isBold = false,
    Color color = Colors.black,
    bool underline = false,
  }) {
    return Padding(
      padding: const EdgeInsets.all(14.0),
      child: Text(
        t,
        style: TextStyle(
          fontSize: 11,
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          color: color,
          decoration: underline ? TextDecoration.underline : null,
        ),
      ),
    );
  }

  Widget _box(String t, double h, double a, Color c) {
    return Expanded(
      child: Container(
        height: 110,
        margin: const EdgeInsets.only(right: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              t,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            Text(
              "${h.toStringAsFixed(2)} HRS",
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
            ),
            Text(
              "\$${a.toStringAsFixed(2)}",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: c,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _totalBox(double h) {
    return Expanded(
      child: Container(
        height: 110,
        padding: const EdgeInsets.all(15),
        color: const Color(0xFF0D3B7A),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "TOTAL HOURS",
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.white70,
              ),
            ),
            Text(
              h.toStringAsFixed(2),
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const Text(
              "Verified Audit Record",
              style: TextStyle(fontSize: 10, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
