import 'dart:io';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';


class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {

  final DatabaseHelper dbHelper = DatabaseHelper();

  List<Map<String, dynamic>> data = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    data = await dbHelper.getKunjungan();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Riwayat Kunjungan"),
      ),

      body: data.isEmpty
          ? const Center(
        child: Text("Belum ada data"),
      )
          : ListView.builder(
        itemCount: data.length,
        itemBuilder: (context, index) {

          return Card(
            margin: const EdgeInsets.all(8),

            child: ListTile(

              leading: const Icon(Icons.engineering),

              title: Text(data[index]["site"]),

              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  if (data[index]["foto"] != null &&
                      data[index]["foto"].toString().isNotEmpty)
                    Image.file(
                      File(data[index]["foto"]),
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),

                  const SizedBox(height: 10),

                  Text("Teknisi : ${data[index]["teknisi"]}"),

                  Text("Pekerjaan : ${data[index]["pekerjaan"]}"),

                  Text("Keterangan : ${data[index]["keterangan"]}"),

                  const SizedBox(height: 5),

                  Text("Latitude : ${data[index]["latitude"]}"),

                  Text("Longitude : ${data[index]["longitude"]}"),

                  const SizedBox(height: 5),

                  Text("Tanggal : ${data[index]["tanggal"]}"),

                ],
              ),

              trailing: IconButton(

                icon: const Icon(Icons.delete,color: Colors.red),

                onPressed: () async {

                  await dbHelper.hapusKunjungan(
                    data[index]["id"],
                  );

                  loadData();

                },

              ),

            ),

          );

        },
      ),
    );
  }
}