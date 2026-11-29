import 'package:flutter/material.dart';

import '../../models/content_item.dart';
import '../content/content_list_screen.dart';

/// Artikel kesehatan mental (konten diacak setiap dibuka).
class ArticleScreen extends StatelessWidget {
  final String? initialCategory;

  const ArticleScreen({super.key, this.initialCategory});

  @override
  Widget build(BuildContext context) {
    return ContentListScreen(
      kind: ContentKind.article,
      initialCategory: initialCategory,
    );
  }
}
