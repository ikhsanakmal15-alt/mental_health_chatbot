import 'package:flutter/material.dart';

import '../../models/content_item.dart';
import '../content/content_list_screen.dart';

/// Tips Harian (konten diacak setiap dibuka; lihat ContentRepository).
class TipsScreen extends StatelessWidget {
  final String? initialCategory;

  const TipsScreen({super.key, this.initialCategory});

  @override
  Widget build(BuildContext context) {
    return ContentListScreen(
      kind: ContentKind.tip,
      initialCategory: initialCategory,
    );
  }
}
