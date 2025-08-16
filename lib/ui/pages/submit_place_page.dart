import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/place.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';

class SubmitPlacePage extends StatefulWidget {
  const SubmitPlacePage({super.key});

  @override
  State<SubmitPlacePage> createState() => _SubmitPlacePageState();
}

class _SubmitPlacePageState extends State<SubmitPlacePage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _lat = TextEditingController();
  final _lng = TextEditingController();
  String? _districtId; // selected from DB
  String _type = 'tourist';
  final _fs = FirestoreService();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Submit a Place')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // District dropdown from Firestore
                StreamBuilder(
                  stream: _fs.streamDistricts(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const LinearProgressIndicator();
                    }
                    final districts = snapshot.data!;
                    if (_districtId == null && districts.isNotEmpty) {
                      _districtId = districts.first.id;
                    }
                    return DropdownButtonFormField<String>(
                      value: _districtId,
                      decoration: const InputDecoration(labelText: 'District'),
                      items: [
                        for (final d in districts)
                          DropdownMenuItem(value: d.id, child: Text(d.name)),
                      ],
                      onChanged: (v) => setState(() => _districtId = v),
                      validator: (v) => v == null ? 'Select a district' : null,
                    );
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Place name'),
                  validator: (v) => (v == null || v.isEmpty) ? 'Enter name' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: const [
                    DropdownMenuItem(value: 'tourist', child: Text('Tourist Spot')),
                    DropdownMenuItem(value: 'restaurant', child: Text('Restaurant')),
                    DropdownMenuItem(value: 'tea', child: Text('Tea Spot')),
                  ],
                  onChanged: (v) => setState(() => _type = v ?? 'tourist'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _desc,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _lat,
                  decoration: const InputDecoration(labelText: 'Latitude'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) => (v == null || double.tryParse(v) == null) ? 'Enter valid latitude' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _lng,
                  decoration: const InputDecoration(labelText: 'Longitude'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) => (v == null || double.tryParse(v) == null) ? 'Enter valid longitude' : null,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;
                      if (_districtId == null || auth.user == null) return;

                      final place = Place(
                        id: '',
                        name: _name.text.trim(),
                        type: _type,
                        district: _districtId!,
                        description: _desc.text.trim(),
                        lat: double.parse(_lat.text),
                        lng: double.parse(_lng.text),
                        imageUrl: null,
                        createdBy: auth.user!.uid,
                        status: 'pending',
                      );

                      await _fs.submitPlace(_districtId!, place);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Submitted for approval')), 
                        );
                        Navigator.pop(context);
                      }
                    },
                    child: const Text('Submit for Approval'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}