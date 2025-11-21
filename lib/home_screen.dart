import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';
import 'package:http/http.dart' as http;
import 'package:sltbtransportservice_pro1/landing/sign_in_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  Barcode? result;
  QRViewController? controller;

  String _fullName = '';
  String _school = '';
  String _fromPlace = '';
  String _toPlace = '';
  String _exchangeStation = '';
  String _seasonType = '';
  int _tripCount = 0;
  List<bool> _options = [false, false];

  @override
  void reassemble() {
    super.reassemble();
    if (Platform.isAndroid) {
      controller?.pauseCamera();
    } else if (Platform.isIOS) {
      controller?.resumeCamera();
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  void _resetState() {
    setState(() {
      result = null;
      _fullName = '';
      _school = '';
      _fromPlace = '';
      _toPlace = '';
      _exchangeStation = '';
      _seasonType = '';
      _tripCount = 0;
      _options = [false, false];
    });
    controller?.resumeCamera();
  }

  void _onQRViewCreated(QRViewController qrController) {
    controller = qrController;
    controller!.scannedDataStream.listen((scanData) async {
      controller!.pauseCamera();
      setState(() {
        result = scanData;
      });
      await _fetchSeasonData(scanData.code ?? '');
    });
  }

  Future<void> _fetchSeasonData(String qrCode) async {
    try {
      final match = RegExp(r'^([a-zA-Z]+)(\d+)$').firstMatch(qrCode.trim());
      if (match == null) {
        throw 'Invalid QR Code Format';
      }

      final username = match.group(1);
      final password = match.group(2);

      final response = await http.post(
        Uri.parse('http://172.20.10.4/validateSeason.php'),
        // Uri.parse('http://localhost/validateSeason.php'),

        body: {'Username': username, 'Password': password},
      );

      final data = jsonDecode(response.body);

      log(data.toString());

      if (data['status'] == 'success') {
        final user = data['data'];
        setState(() {
          _fullName = '${user['FirstName']} ${user['LastName']}';
          _school = user['WorkPlace'] ?? '';
          _fromPlace = user['FromLocation'] ?? '';
          _toPlace = user['ToLocation'] ?? '';
          _exchangeStation = user['Exchange'] ?? '';
          _seasonType = user['Season_type'] ?? '';
          _tripCount = int.tryParse(user['trip_count'].toString()) ?? 0;
          _options = List.generate(2, (index) => index < _tripCount);
        });
      } else {
        log("DDDDDDD");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? 'User not found')),
        );
      }
    } catch (e) {
      log("EEEEEEEEEEEEEEEEEEEE");
      print('Error: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Error processing QR code')));
    }
  }

  // Future<void> _fetchSeasonData(String id) async {
  //   try {
  //     final response = await http.post(
  //       Uri.parse('http://192.168.8.181/validateSeason.php'),
  //       body: {'id': id},
  //     );

  //     final data = jsonDecode(response.body);
  //     if (data['status'] == 'success') {
  //       final user = data['data'];
  //       setState(() {
  //         _fullName = user['full_name'];
  //         _school = user['school'];
  //         _fromPlace = user['from_place'];
  //         _toPlace = user['to_place'];
  //         _exchangeStation = user['exchange_station'];
  //         _seasonType = user['season_type'];
  //         _tripCount = int.tryParse(user['trip_count'].toString()) ?? 0;
  //         _options = List.generate(2, (index) => index < _tripCount);
  //       });
  //     } else {
  //       print(data);
  //       print("SSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSS");
  //       final user = data['data'];
  //       setState(() {
  //         _fullName = user['full_name'];
  //         _school = user['school'];
  //         _fromPlace = user['from_place'];
  //         _toPlace = user['to_place'];
  //         _exchangeStation = user['exchange_station'];
  //         _seasonType = user['season_type'];
  //         _tripCount = int.tryParse(user['trip_count'].toString()) ?? 0;
  //         _options = List.generate(2, (index) => index < _tripCount);
  //       });
  //       ScaffoldMessenger.of(
  //         context,
  //       ).showSnackBar(SnackBar(content: Text(data['message'])));
  //       // _resetState();
  //     }
  //   } catch (e) {
  //     print(e);
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(const SnackBar(content: Text('Error fetching data')));
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('SLTB Transport Service'),
        backgroundColor: const Color.fromARGB(255, 62, 127, 189),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () {
              // Implement your logout logic here

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const SignInScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                height: 250,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [Colors.green[50]!, Colors.green[100]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: QRView(key: qrKey, onQRViewCreated: _onQRViewCreated),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  color: result != null ? Colors.green[50] : Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        result != null ? Colors.green[300]! : Colors.grey[300]!,
                    width: 1.2,
                  ),
                ),
                child: Text(
                  result != null
                      ? 'Scanned: Username: ${RegExp(r'^([a-zA-Z]+)').stringMatch(result!.code ?? '')}'
                      : 'Scan a code',

                  // result != null
                  //     ? 'Barcode Type: ${describeEnum(result!.format)}\nData: ${result!.code}'
                  //     : 'Scan a code',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    color: result != null
                        ? const Color.fromARGB(255, 73, 138, 180)
                        : Colors.grey[700],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 18,
                  horizontal: 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: Text(
                        'Select Options',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 24,
                      runSpacing: 8,
                      children: List.generate(2, (index) {
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Checkbox(
                              value: _options[index],
                              onChanged: null,
                              activeColor:
                                  const Color.fromARGB(255, 85, 121, 201),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            Text(
                              'Trip ${index + 1}',
                              style: const TextStyle(fontSize: 15),
                            ),
                          ],
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 24,
                  horizontal: 18,
                ),
                child: Column(
                  children: [
                    // _buildInfoRow('Season Category:', _seasonType),
                    _buildInfoRow(
                      'Season Category:',
                      _seasonType == "0"
                          ? "Student"
                          : _seasonType == "1"
                              ? "Technical Collage"
                              : _seasonType == "2"
                                  ? "Workplace"
                                  : "",
                    ),
                    _buildInfoRow('Name:', _fullName),
                    _buildInfoRow('School:', _school),
                    _buildInfoRow('From:', _fromPlace),
                    _buildInfoRow('To:', _toPlace),
                    _buildInfoRow('Exchange Station:', _exchangeStation),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 72, 144, 185),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: _resetState,
            icon: const Icon(Icons.refresh),
            label: const Text(
              'Reset',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                  fontSize: 17, color: Color.fromARGB(255, 78, 133, 184)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
