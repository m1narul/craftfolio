// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

void openExternalUrl(String url) {
  if (url.trim().isEmpty) return;
  html.window.open(url, '_blank');
}
