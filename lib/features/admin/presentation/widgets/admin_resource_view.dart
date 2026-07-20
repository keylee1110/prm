import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/json_map.dart';

class AdminResourceView extends StatelessWidget {
  const AdminResourceView({
    required this.value,
    required this.onRefresh,
    required this.emptyText,
    required this.title,
    required this.subtitle,
    this.leading,
    this.trailing,
    super.key,
  });

  final AsyncValue<List<JsonMap>> value;
  final Future<void> Function() onRefresh;
  final String emptyText;
  final String Function(JsonMap) title;
  final String Function(JsonMap) subtitle;
  final Widget Function(JsonMap)? leading;
  final Widget Function(JsonMap)? trailing;

  @override
  Widget build(BuildContext context) => value.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error.toString(), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh),
                label: const Text('Tải lại'),
              ),
            ],
          ),
        ),
        data: (items) => RefreshIndicator(
          onRefresh: onRefresh,
          child: items.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 160),
                    Center(child: Text(emptyText)),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return ListTile(
                      leading: leading?.call(item),
                      title: Text(title(item)),
                      subtitle: Text(subtitle(item)),
                      trailing: trailing?.call(item),
                    );
                  },
                ),
        ),
      );
}

String adminText(JsonMap item, String key, {String fallback = ''}) =>
    item[key]?.toString() ?? fallback;
