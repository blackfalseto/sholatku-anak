import 'package:flutter/material.dart';

import '../core/cities.dart';
import '../core/theme.dart';

Future<City?> showCityPicker(
  BuildContext context, {
  String? selectedId,
}) {
  return showModalBottomSheet<City>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _CitySheet(selectedId: selectedId),
  );
}

class _CitySheet extends StatefulWidget {
  final String? selectedId;

  const _CitySheet({this.selectedId});

  @override
  State<_CitySheet> createState() => _CitySheetState();
}

class _CitySheetState extends State<_CitySheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final results = searchCities(_query);
    final height = MediaQuery.of(context).size.height;
    return Container(
      height: height * 0.82,
      decoration: const BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.locked,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                const Text('Pilih kotamu',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              autofocus: false,
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                hintText: 'Cari kota atau provinsi...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: results.isEmpty
                ? const Center(
                    child: Text('Kota tidak ditemukan',
                        style: TextStyle(color: AppColors.inkSoft)),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                    itemCount: results.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final city = results[index];
                      final selected = city.id == widget.selectedId;
                      return Material(
                        type: MaterialType.transparency,
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          leading: Text(
                            city.timezoneHours == 7
                                ? '🌴'
                                : city.timezoneHours == 8
                                    ? '🏝️'
                                    : '🌊',
                            style: const TextStyle(fontSize: 22),
                          ),
                          title: Text(city.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700)),
                          subtitle:
                              Text('${city.province} · ${city.timezoneLabel}'),
                          trailing: selected
                              ? const Icon(Icons.check_circle_rounded,
                                  color: AppColors.teal)
                              : null,
                          onTap: () => Navigator.of(context).pop(city),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
