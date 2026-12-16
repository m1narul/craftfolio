// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

final Set<String> _registeredViews = <String>{};

String _resolveSrc(String raw) {
  final s = raw.trim();
  if (s.startsWith('http://') || s.startsWith('https://') || s.startsWith('/')) {
    if (s.contains('drive.google.com/file/d/') && s.contains('/view')) {
      return s.replaceFirst('/view', '/preview');
    }
    return s;
  }
  if (s.startsWith('assets/')) {
    return 'assets/$s';
  }
  return s;
}

Widget buildEmbeddedMediaPlayer({
  required String source,
  required bool isVideo,
  double? height,
}) {
  final resolved = _resolveSrc(source);
  final isDrive = resolved.contains('drive.google.com/');
  final viewType = 'cf-media-${isVideo ? 'v' : 'a'}-${resolved.hashCode}';

  if (!_registeredViews.contains(viewType)) {
    _registeredViews.add(viewType);
    ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
      if (isDrive) {
        final iframe = html.IFrameElement()
          ..src = resolved
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '100%'
          ..style.borderRadius = '10px'
          ..style.backgroundColor = '#0B0F17'
          ..allow = 'autoplay'
          ..allowFullscreen = true;
        return iframe;
      }
      if (isVideo) {
        final video = html.VideoElement()
          ..src = resolved
          ..controls = true
          ..preload = 'metadata'
          ..style.width = '100%'
          ..style.height = '100%'
          ..style.borderRadius = '10px'
          ..style.backgroundColor = '#0B0F17'
          ..style.objectFit = 'contain';
        video.setAttribute('playsinline', 'true');
        return video;
      }
      final audio = html.AudioElement()
        ..src = resolved
        ..controls = true
        ..preload = 'metadata'
        ..style.width = '100%'
        ..style.height = '100%';
      return audio;
    });
  }

  final boxHeight = height ?? (isVideo ? 360.0 : (isDrive ? 96.0 : 54.0));
  return ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: Container(
      width: double.infinity,
      height: boxHeight,
      color: const Color(0xFF0B0F17),
      child: HtmlElementView(viewType: viewType),
    ),
  );
}
