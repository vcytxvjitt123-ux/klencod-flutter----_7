
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'offline_service.dart';

class WebPage extends StatefulWidget {
  const WebPage({super.key});

  @override
  State<WebPage> createState() => _WebPageState();
}

class _WebPageState extends State<WebPage> {
  late final WebViewController controller;

  bool loading = true;
  String status = 'افتح قصة وسيتم حفظ نصها تلقائياً';

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            if (mounted) {
              setState(() {
                loading = true;
                status = 'جارٍ فتح الصفحة...';
              });
            }
          },
          onPageFinished: (url) async {
            if (mounted) {
              setState(() => loading = false);
            }

            await autoSaveStory();
          },
        ),
      )
      ..loadRequest(
        Uri.parse('https://10000.business.blog/'),
      );
  }

  Future<void> autoSaveStory() async {
    try {
      const script = r'''
        (() => {
          const contentElement =
            document.querySelector('.entry-content') ||
            document.querySelector('article .post-content') ||
            document.querySelector('article.type-post');

          if (!contentElement) {
            return JSON.stringify({isStory: false});
          }

          const content = contentElement.innerText.trim();
          const titleElement =
            document.querySelector('h1.entry-title') ||
            document.querySelector('article h1') ||
            document.querySelector('h1');

          if (content.length < 80) {
            return JSON.stringify({isStory: false});
          }

          return JSON.stringify({
            isStory: true,
            title: titleElement
              ? titleElement.innerText.trim()
              : document.title,
            url: location.href,
            content: content
          });
        })()
      ''';

      final result =
          await controller.runJavaScriptReturningResult(
        script,
      );

      dynamic decoded = result;

      if (decoded is String) {
        decoded = jsonDecode(decoded);
      }

      if (decoded is String) {
        decoded = jsonDecode(decoded);
      }

      if (decoded is! Map) return;

      if (decoded['isStory'] != true) return;

      final title = decoded['title']?.toString() ?? '';
      final url = decoded['url']?.toString() ?? '';
      final content = decoded['content']?.toString() ?? '';

      if (url.isEmpty || content.isEmpty) return;

      await OfflineService.saveStory(
        title: title,
        url: url,
        content: content,
      );

      if (mounted) {
        setState(() {
          status = 'تم حفظ القصة تلقائياً للقراءة دون إنترنت';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          status = 'تعذر حفظ القصة تلقائياً';
        });
      }
    }
  }

  Future<void> reloadPage() async {
    await controller.reload();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (loading)
          const LinearProgressIndicator(
            minHeight: 3,
          ),
        Expanded(
          child: WebViewWidget(
            controller: controller,
          ),
        ),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  status,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              IconButton(
                onPressed: reloadPage,
                icon: const Icon(Icons.refresh),
                tooltip: 'تحديث الموقع',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
