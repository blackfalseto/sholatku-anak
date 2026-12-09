import 'package:flutter/material.dart';

import '../core/cities.dart';
import '../core/prayer_times.dart';
import '../core/theme.dart';
import '../main.dart' show AppScope;
import 'city_picker.dart';
import 'widgets.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _name;
  late City _city;
  late CalcMethod _method;
  late int _offset;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final state = AppScope.read(context);
    _name = TextEditingController(text: state.data.name);
    _city = state.city;
    _method = state.method;
    _offset = state.data.hijriOffset;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama tidak boleh kosong')),
      );
      return;
    }
    await AppScope.read(context).saveProfile(
      name: name,
      cityId: _city.id,
      methodId: _method.name,
      hijriOffset: _offset,
    );
    if (!mounted) return;
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pengaturan tersimpan')),
    );
  }

  Future<void> _confirmReset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Hapus semua catatan?'),
        content: const Text(
          'Semua centang sholat, catatan puasa, dan bintang akan dihapus. '
          'Nama dan kota tetap disimpan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.rose),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    {
      final state = AppScope.read(context);
      await state.resetAll();
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Catatan berhasil dihapus')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Pengaturan',
            style: TextStyle(fontWeight: FontWeight.w800)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          const SectionHeader(title: 'Profil'),
          SoftCard(
            child: Column(
              children: [
                TextField(
                  controller: _name,
                  maxLength: 16,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama panggilan',
                    prefixIcon: Icon(Icons.child_care_rounded),
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () async {
                    final picked = await showCityPicker(
                      context,
                      selectedId: _city.id,
                    );
                    if (picked != null) setState(() => _city = picked);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on_rounded,
                            color: AppColors.teal, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Kota',
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.inkSoft)),
                              const SizedBox(height: 2),
                              Text(
                                '${_city.name}, ${_city.province}',
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded,
                            color: AppColors.inkSoft),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'Perhitungan waktu'),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Metode',
                    style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                for (final method in CalcMethod.values)
                  // Material transparan supaya ListTile punya ancestor
                  // Material dan tidak bentrok dengan latar SoftCard.
                  Material(
                    type: MaterialType.transparency,
                    child: RadioListTile<CalcMethod>(
                      value: method,
                      groupValue: _method,
                      onChanged: (value) {
                        if (value != null) setState(() => _method = value);
                      },
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      activeColor: AppColors.teal,
                      title: Text(method.label,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700)),
                      subtitle: Text(method.hint,
                          style: const TextStyle(fontSize: 11.5)),
                    ),
                  ),
                const Divider(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Koreksi tanggal hijriah',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(
                            _offset == 0
                                ? 'Sesuai kalender Umm al-Qura'
                                : '${_offset > 0 ? '+' : ''}$_offset hari dari kalender',
                            style: kCaptionStyle,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _offset <= -2
                          ? null
                          : () => setState(() => _offset--),
                      icon: const Icon(Icons.remove_circle_outline_rounded),
                    ),
                    Text('${_offset > 0 ? '+' : ''}$_offset',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800)),
                    IconButton(
                      onPressed: _offset >= 2
                          ? null
                          : () => setState(() => _offset++),
                      icon: const Icon(Icons.add_circle_outline_rounded),
                    ),
                  ],
                ),
                const Text(
                  'Ubah bila tanggal hijriah di kotamu berbeda 1 hari dengan '
                  'pengumuman resmi.',
                  style: kCaptionStyle,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _save,
            child: Text(_saved ? 'Tersimpan ✓' : 'Simpan Pengaturan'),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Tentang'),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: Image.asset('assets/icons/nav_fasting.png'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Sholatyuknak',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800)),
                          Text('Versi 1.2.0',
                              style: kCaptionStyle),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Aplikasi jadwal sholat dan puasa untuk anak. Semua data '
                  'tersimpan di perangkat, tanpa akun dan tanpa iklan. '
                  'Waktu sholat dihitung secara astronomis dan bisa berbeda '
                  '1-2 menit dari jadwal masjid setempat.',
                  style: kBodyStyle,
                ),
                const SizedBox(height: 8),
                Text(
                  'Metode aktif: ${_method.label}',
                  style: kCaptionStyle,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.rose,
              side: const BorderSide(color: AppColors.rose),
            ),
            onPressed: _confirmReset,
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('Hapus semua catatan'),
          ),
          const SizedBox(height: 10),
          const Center(
            child: Text('Dibuat dengan niat baik untuk anak-anak kita.',
                style: kCaptionStyle),
          ),
        ],
      ),
    );
  }
}
