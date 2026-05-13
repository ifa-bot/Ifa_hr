import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TimeWageUI extends StatefulWidget {
  const TimeWageUI({super.key});

  @override
  State<TimeWageUI> createState() => _TimeWageUIState();
}

class _TimeWageUIState extends State<TimeWageUI> {
  final dio = Dio();

  List data = [];
  bool loading = false;

  String empCode = "";
  String empName = "";

  final searchController = TextEditingController();

  List searchResults = [];

  // ================= FETCH =================
  Future<void> fetchData() async {
    if (empCode.isEmpty) return;

    setState(() => loading = true);

    final res = await dio.get(
      "https://ifayacapi.theworkpc.com/api/reports/empYacAttReport/$empCode/2025-03-01/2025-03-30",
    );

    setState(() {
      data = res.data;
      loading = false;
    });
  }

  // ================= SEARCH =================
  Future<void> searchEmp(String q) async {
    if (q.isEmpty) {
      setState(() => searchResults = []);
      return;
    }

    final res = await dio.get(
      "https://ifayacapi.theworkpc.com/api/reports/searchEmp/$q",
    );

    setState(() {
      searchResults = res.data;
    });
  }

  void selectEmp(e) {
    setState(() {
      empCode = e['EmpCd'];
      empName = e['Name'];
      searchController.text = "$empCode - $empName";
      searchResults = [];
    });

    fetchData();
  }

  String fDate(String d) => DateFormat("dd-MM-yyyy").format(DateTime.parse(d));

  String fTime(String d) => DateFormat("HH:mm").format(DateTime.parse(d));

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff3e4a5a),
      body: Column(
        children: [
          _topBar(),
          _filterBar(),
          Expanded(
            child: Row(
              children: [
                Expanded(flex: 2, child: _leftTable()),
                Expanded(flex: 1, child: _rightPanel()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= HEADER =================
  Widget _topBar() {
    return Container(
      height: 70,
      color: const Color(0xff1d2a3a),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: const Row(
        children: [
          Icon(Icons.menu, color: Colors.white),
          SizedBox(width: 20),
          Text(
            "Time & Wagesheet Allocation",
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
        ],
      ),
    );
  }

  // ================= FILTER =================
  Widget _filterBar() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              _box(searchController, "Emp Code / Name", onChanged: searchEmp),
              const SizedBox(width: 10),
              _staticBox(empName.isEmpty ? "Employee Name" : empName),
              const SizedBox(width: 10),
              _staticBox("March 2025"),
              const SizedBox(width: 10),
              ElevatedButton(onPressed: fetchData, child: const Text("Filter")),
            ],
          ),

          // dropdown
          if (searchResults.isNotEmpty)
            Container(
              color: Colors.white,
              height: 150,
              child: ListView.builder(
                itemCount: searchResults.length,
                itemBuilder: (_, i) {
                  final e = searchResults[i];
                  return ListTile(
                    title: Text("${e['EmpCd']} - ${e['Name']}"),
                    onTap: () => selectEmp(e),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _box(controller, hint, {onChanged}) {
    return SizedBox(
      width: 200,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(5)),
        ),
      ),
    );
  }

  Widget _staticBox(String text) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(12),
      color: Colors.white,
      child: Text(text),
    );
  }

  // ================= LEFT TABLE =================
  Widget _leftTable() {
    return Container(
      margin: const EdgeInsets.all(12),
      color: Colors.white,
      child: Column(
        children: [
          _headerRow(),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: data.length,
                    itemBuilder: (_, i) => _dataRow(data[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _headerRow() {
    return Container(
      color: Colors.grey.shade300,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: const [
          SizedBox(width: 100, child: Text("Date")),
          SizedBox(width: 100, child: Text("Day")),
          SizedBox(width: 80, child: Text("In")),
          SizedBox(width: 80, child: Text("Out")),
          SizedBox(width: 80, child: Text("Hours")),
          SizedBox(width: 100, child: Text("Status")),
          Spacer(),
          SizedBox(width: 50),
        ],
      ),
    );
  }

  Widget _dataRow(e) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey)),
      ),
      child: Row(
        children: [
          SizedBox(width: 100, child: Text(fDate(e['AttendanceDate']))),
          SizedBox(width: 100, child: Text(e['DayOfWeek'])),
          SizedBox(width: 80, child: Text(fTime(e['CheckinTime']))),
          SizedBox(width: 80, child: Text(fTime(e['CheckoutTime']))),
          SizedBox(width: 80, child: Text(e['TotalHoursWorked'].toString())),
          SizedBox(width: 100, child: Text(e['AttendanceStatus'])),
          const Spacer(),
          Container(
            width: 40,
            height: 40,
            color: Colors.cyan,
            child: const Icon(Icons.arrow_forward, color: Colors.white),
          ),
        ],
      ),
    );
  }

  // ================= RIGHT PANEL =================
  Widget _rightPanel() {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(12),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Wage Breakdown - 01-12-2025"),
          const SizedBox(height: 10),

          Row(
            children: const [
              Expanded(child: Text("Project")),
              Expanded(child: Text("SO No")),
              Expanded(child: Text("NOR")),
              Expanded(child: Text("NOTT")),
              Expanded(child: Text("HOTT")),
              Expanded(child: Text("SOTT")),
            ],
          ),

          const SizedBox(height: 5),

          Row(
            children: [
              _input(),
              _input(),
              _input("3"),
              _input("4"),
              _input("5"),
              _input("6"),
            ],
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                color: Colors.orange,
                child: const Icon(Icons.add),
              ),
              const SizedBox(width: 10),
              Container(
                width: 50,
                height: 50,
                color: Colors.green,
                child: const Icon(Icons.check),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _input([String val = ""]) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: TextField(
          controller: TextEditingController(text: val),
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
      ),
    );
  }
}
