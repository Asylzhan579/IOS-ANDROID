import 'dart:async';

import 'package:flutter/material.dart';

import '../services/catalog.dart';

class Catalog extends StatefulWidget {
  const Catalog({super.key});
  @override
  State<Catalog> createState() => _CatalogState();
}

class _CatalogState extends State<Catalog> {
  late Future<List<String>> request = fetchNames();
  String query = '';
  Timer? delay;
  @override
  void dispose() {
    delay?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Справочник')),
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Поиск на английском',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                delay?.cancel();
                delay = Timer(
                  const Duration(milliseconds: 300),
                  () => setState(() => query = value.trim().toLowerCase()),
                );
              },
            ),
          ),
          const Text('Направления OpenAlex · 100 подсказок'),
          Expanded(
            child: FutureBuilder<List<String>>(
              future: request,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        const Text(
                          'Не удалось загрузить список',
                          textAlign: TextAlign.center,
                        ),
                        TextButton(
                          onPressed: () =>
                              setState(() => request = fetchNames()),
                          child: const Text('Повторить'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Ввести вручную'),
                        ),
                      ],
                    ),
                  );
                }
                final list = snapshot.data!
                    .where((n) => n.toLowerCase().contains(query))
                    .toList();
                if (list.isEmpty) {
                  return const Center(child: Text('Совпадений нет'));
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    setState(() => request = fetchNames());
                    try {
                      await request;
                    } catch (_) {
                      return;
                    }
                  },
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: list.length,
                    itemBuilder: (_, i) => ListTile(
                      title: Text(list[i]),
                      onTap: () => Navigator.pop(context, list[i]),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
