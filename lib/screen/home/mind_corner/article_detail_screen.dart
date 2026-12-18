part of '../home_screen.dart';

class ArticleDetailScreen extends StatelessWidget {
  final RowData article;
  const ArticleDetailScreen(this.article, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mind corner')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          sub(article['category'] ?? ''),
          gap,
          title(article['title']),
          divider,
          SelectableText(
            article['content'] ?? '',
            style: const TextStyle(fontSize: 17, height: 1.65),
          ),
        ],
      ),
    ),
  );
}
