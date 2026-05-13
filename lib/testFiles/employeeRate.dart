import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

/// ROOT APP
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Employee Salary',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const EmployeeSearchScreen(),
    );
  }
}

/// MODEL
class Employee {
  final String name;
  final String designation;
  final String department;
  final double hourlyRate;

  Employee({
    required this.name,
    required this.designation,
    required this.department,
    required this.hourlyRate,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      name: json['empname'] ?? '',
      designation: json['designation_name'] ?? '',
      department: json['department_name'] ?? '',
      hourlyRate: (json['emprate'] ?? 0).toDouble(),
    );
  }
}

/// API CALL
Future<Employee?> fetchEmployee(String empcd) async {
  final url = "https://ifayacapi.theworkpc.com/api/reports/searchEmp/$empcd";

  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    final data = json.decode(response.body);

    if (data['recordset'] == null || data['recordset'].isEmpty) {
      return null;
    }

    return Employee.fromJson(data['recordset'][0]);
  } else {
    throw Exception("API Error");
  }
}

/// MAIN SCREEN
class EmployeeSearchScreen extends StatefulWidget {
  const EmployeeSearchScreen({super.key});

  @override
  State<EmployeeSearchScreen> createState() => _EmployeeSearchScreenState();
}

class _EmployeeSearchScreenState extends State<EmployeeSearchScreen> {
  final TextEditingController controller = TextEditingController();

  Employee? employee;
  bool isLoading = false;
  String? error;

  /// SALARY CALCULATIONS
  double getDaily(double hourly) => hourly * 8;
  double getMonthly(double hourly) => hourly * 240;

  /// SEARCH FUNCTION
  void searchEmployee() async {
    final code = controller.text.trim();

    if (code.isEmpty) {
      setState(() => error = "Enter employee code");
      return;
    }

    setState(() {
      isLoading = true;
      error = null;
      employee = null;
    });

    try {
      final result = await fetchEmployee(code);

      if (result == null) {
        setState(() => error = "Employee not found");
      } else {
        setState(() => employee = result);
      }
    } catch (e) {
      setState(() => error = "Something went wrong");
    }

    setState(() => isLoading = false);
  }

  /// SALARY TILE UI
  Widget salaryTile(String title, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title),
            Text(
              value.toStringAsFixed(2),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Employee Salary"), centerTitle: true),
      backgroundColor: Colors.grey[100],

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            /// SEARCH BAR
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: "Enter emp code (e.g. 650)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: searchEmployee,
                  child: const Text("Search"),
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// LOADING
            if (isLoading) const CircularProgressIndicator(),

            /// ERROR
            if (error != null)
              Text(error!, style: const TextStyle(color: Colors.red)),

            /// RESULT CARD
            if (employee != null)
              Container(
                margin: const EdgeInsets.only(top: 20),
                padding: const EdgeInsets.all(20),
                width: 350,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 10),
                  ],
                ),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 35,
                      child: Icon(Icons.person, size: 35),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      employee!.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(employee!.designation),
                    Text(
                      employee!.department,
                      style: const TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 20),

                    /// 💰 SALARY DATA
                    salaryTile("Hourly (BHD)", employee!.hourlyRate),
                    salaryTile("Daily (BHD)", getDaily(employee!.hourlyRate)),
                    salaryTile(
                      "Monthly (BHD)",
                      getMonthly(employee!.hourlyRate),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
