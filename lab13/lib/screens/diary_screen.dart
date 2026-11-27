import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/diary_entry.dart';
import '../services/location_service.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  final _picker = ImagePicker();
  final _locationService = LocationService();
  final _captionController = TextEditingController();

  File? _image;
  Position? _position;
  DateTime? _timestamp;
  bool _loadingGps = false;
  final List<DiaryEntry> _entries = [];

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }


  Future<void> _pickImage(ImageSource source) async {
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (status.isPermanentlyDenied) {
        _showSettingsDialog(
          title: 'Camera access blocked',
          message: 'Camera permission was permanently denied. '
              'Open app settings and allow Camera.',
          onOpen: openAppSettings,
        );
        return;
      }
      if (!status.isGranted) {
        _snack('Camera permission is required to take a photo');
        return;
      }
    }

    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1080,
      );
      if (picked == null) return;

      setState(() {
        _image = File(picked.path);
        _timestamp = DateTime.now();
      });

      await _fetchLocation();
    } on PlatformException catch (e) {
      _snack('Cannot open ${source.name}: ${e.message ?? e.code}');
    }
  }


  Future<void> _fetchLocation() async {
    if (_loadingGps) return;
    setState(() => _loadingGps = true);
    try {
      final position = await _locationService.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _position = position;
        _timestamp = DateTime.now();
      });
    } on LocationException catch (e) {
      if (!mounted) return;
      _handleLocationProblem(e.problem);
    } finally {
      if (mounted) setState(() => _loadingGps = false);
    }
  }

  void _handleLocationProblem(LocationProblem problem) {
    switch (problem) {
      case LocationProblem.serviceDisabled:
        _showSettingsDialog(
          title: 'GPS is turned off',
          message: 'Please enable location services on your device.',
          onOpen: Geolocator.openLocationSettings,
        );
      case LocationProblem.denied:
        _snack('Location permission denied. Tap "Fetch GPS" to try again.');
      case LocationProblem.deniedForever:
        _showSettingsDialog(
          title: 'Location access blocked',
          message: 'Location permission was permanently denied '
              '("Don\'t ask again"). Allow it in app settings.',
          onOpen: Geolocator.openAppSettings,
        );
      case LocationProblem.failed:
        _snack('Could not get GPS position. Try again outdoors.');
    }
  }

  void _showSettingsDialog({
    required String title,
    required String message,
    required Future<bool> Function() onOpen,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              onOpen();
            },
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
  }


  void _saveEntry() {
    if (_image == null) {
      _snack('Take or pick a photo first');
      return;
    }
    final caption = _captionController.text.trim();
    setState(() {
      _entries.insert(
        0,
        DiaryEntry(
          imagePath: _image!.path,
          caption: caption.isEmpty ? 'Untitled' : caption,
          timestamp: _timestamp ?? DateTime.now(),
          latitude: _position?.latitude,
          longitude: _position?.longitude,
        ),
      );
      _image = null;
      _position = null;
      _timestamp = null;
      _captionController.clear();
    });
    FocusScope.of(context).unfocus();
    _snack('Entry saved to diary');
  }


  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('📸 Narxoz Photo Journal')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildPreview(scheme),
            const SizedBox(height: 16),
            _buildInfoCard(scheme),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera),
                    label: const Text('Take Photo'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Pick Gallery'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              child: _loadingGps
                  ? const Center(child: CircularProgressIndicator())
                  : OutlinedButton.icon(
                      onPressed: _fetchLocation,
                      icon: const Icon(Icons.my_location),
                      label: const Text('Fetch Current GPS Location'),
                    ),
            ),
            const Divider(height: 32),
            TextField(
              controller: _captionController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Caption',
                hintText: 'Campus Quad at Narxoz',
                prefixIcon: Icon(Icons.edit_note),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: _saveEntry,
                icon: const Icon(Icons.save),
                label: const Text('Save Entry to Diary'),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Diary Entries (${_entries.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (_entries.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text('No entries yet')),
              )
            else
              ..._entries.map(_buildEntryTile),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview(ColorScheme scheme) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: _image != null
            ? Image.file(File(_image!.path), fit: BoxFit.cover)
            : Container(
                color: scheme.surfaceContainerHighest,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.photo_camera_outlined,
                        size: 64, color: scheme.outline),
                    const SizedBox(height: 8),
                    Text('No photo selected',
                        style: TextStyle(color: scheme.outline)),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildInfoCard(ColorScheme scheme) {
    final p = _position;
    String dash(String? v) => v ?? '—';

    Widget row(IconData icon, String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Icon(icon, size: 18, color: scheme.primary),
              const SizedBox(width: 8),
              Text('$label ', style: const TextStyle(fontWeight: FontWeight.w600)),
              Expanded(child: Text(value)),
            ],
          ),
        );

    return Card(
      elevation: 0,
      color: scheme.secondaryContainer.withValues(alpha: 0.5),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            row(Icons.place, 'Latitude:',
                dash(p?.latitude.toStringAsFixed(6))),
            row(Icons.place, 'Longitude:',
                dash(p?.longitude.toStringAsFixed(6))),
            row(Icons.gps_fixed, 'Accuracy:',
                p == null ? '—' : '± ${p.accuracy.toStringAsFixed(1)} m'),
            row(Icons.terrain, 'Altitude:',
                p == null ? '—' : '${p.altitude.toStringAsFixed(1)} m'),
            row(Icons.schedule, 'Timestamp:',
                _timestamp == null ? '—' : formatTimestamp(_timestamp!)),
          ],
        ),
      ),
    );
  }

  Widget _buildEntryTile(DiaryEntry e) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(e.imagePath),
            width: 60,
            height: 60,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                const SizedBox(width: 60, height: 60, child: Icon(Icons.broken_image)),
          ),
        ),
        title: Text(e.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${e.coordinatesText}\n${formatTimestamp(e.timestamp)}'),
        isThreeLine: true,
      ),
    );
  }
}
