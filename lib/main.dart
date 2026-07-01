
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'database/database_helper.dart';
import 'model/kunjungan.dart';
import 'pages/riwayat_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pencatatan Kunjungan Teknisi',
      theme: ThemeData(
        primarySwatch: Colors.blue,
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

  //=========================
  // Controller
  //=========================

  final TextEditingController namaTeknisiController =
  TextEditingController();

  final TextEditingController namaSiteController =
  TextEditingController();

  final TextEditingController keteranganController =
  TextEditingController();

  //=========================
  // Dropdown
  //=========================

  String jenisPekerjaan = "Maintenance";

  final List<String> daftarPekerjaan = [
    "Maintenance",
    "Instalasi",
    "Troubleshooting",
    "Survey",
  ];

  //=========================
  // GPS
  //=========================

  String latitude = "Belum diambil";
  String longitude = "Belum diambil";

  File? foto;

  final ImagePicker picker = ImagePicker();

  final DatabaseHelper dbHelper = DatabaseHelper();

  Future<void> ambilLokasi() async {

    LocationPermission permission;

    permission = await Geolocator.requestPermission();

    if (permission == LocationPermission.denied) {
      return;
    }

    Position posisi = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      latitude = posisi.latitude.toString();
      longitude = posisi.longitude.toString();
    });
  }


  Future<void> ambilFoto() async {

    final XFile? hasil = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );

    if (hasil != null) {
      setState(() {
        foto = File(hasil.path);
      });
    }

  }
  //=========================
  // Simpan (sementara)
  //=========================

  Future<void> simpanData() async {

    if (namaTeknisiController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Nama Teknisi wajib diisi"),
        ),
      );
      return;
    }

    if (namaSiteController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Nama Site wajib diisi"),
        ),
      );
      return;
    }

    if (foto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Silakan ambil foto terlebih dahulu"),
        ),
      );
      return;
    }

    Kunjungan data = Kunjungan(
      teknisi: namaTeknisiController.text,
      site: namaSiteController.text,
      pekerjaan: jenisPekerjaan,
      keterangan: keteranganController.text,
      latitude: latitude,
      longitude: longitude,
      foto: foto!.path,
      tanggal: DateTime.now().toString(),
    );

    await dbHelper.insertKunjungan(data.toMap());

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Data berhasil disimpan"),
      ),
    );

    namaTeknisiController.clear();
    namaSiteController.clear();
    keteranganController.clear();

    setState(() {
      latitude = "Belum diambil";
      longitude = "Belum diambil";
      foto = null;
      jenisPekerjaan = "Maintenance";
    });
    }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Pencatatan Kunjungan Teknisi"),
        centerTitle: true,
      ),

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(16),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            const Text(
              "Nama Teknisi",
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: namaTeknisiController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Masukkan nama teknisi",
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Nama Site",
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: namaSiteController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Masukkan nama site",
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Jenis Pekerjaan",
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: jenisPekerjaan,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: daftarPekerjaan.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  jenisPekerjaan = value!;
                });
              },
            ),

            const SizedBox(height: 20),

            const Text(
              "Keterangan",
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: keteranganController,
              maxLines: 3,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Contoh : Maintenance Access Point",
              ),
            ),

            const SizedBox(height: 20),

            const Divider(),

            const SizedBox(height: 10),

            const Text(
              "Lokasi GPS",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              "Latitude : $latitude",
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 8),

            Text(
              "Longitude : $longitude",
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: ambilLokasi,
                icon: const Icon(Icons.location_on),
                label: const Text("Ambil Lokasi GPS"),
              ),
            ),

            const SizedBox(height: 25),

            const Divider(),

            const SizedBox(height: 10),

            const Text(
              "Foto Dokumentasi",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 10),

            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
              ),
              child: foto == null
                  ? const Center(
                child: Text("Belum ada foto"),
              )
                  : Image.file(
                foto!,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: ambilFoto,
                icon: const Icon(Icons.camera_alt),
                label: const Text("Ambil Foto"),
              ),
            ),

            const SizedBox(height: 25),

            const Divider(),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: simpanData,
                icon: const Icon(Icons.save),
                label: const Text("Simpan Kunjungan"),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RiwayatPage(),
                    ),
                  );

                },
                icon: const Icon(Icons.list),
                label: const Text("Lihat Riwayat"),
              ),
            ),

          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    namaTeknisiController.dispose();
    namaSiteController.dispose();
    keteranganController.dispose();
    super.dispose();
  }
}