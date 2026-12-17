import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// بيتقفل لما المشاركة نفسها مش متاحة (share_plus مش مضاف).
class HasadakShareUnavailable implements Exception {
  const HasadakShareUnavailable();
}

/// بيصوّر الكارت اللي جوه [boundaryKey] كـ PNG.
///
/// ده بيشتغل من غير أي dependency جديدة: الكارت متقاس 1080×1920،
/// فالتصوير بـ pixelRatio = 1 بيطلع بنفس مقاس الستوري بالظبط.
Future<Uint8List?> captureHasadakCard(GlobalKey boundaryKey) async {
  final context = boundaryKey.currentContext;
  if (context == null) return null;

  final object = context.findRenderObject();
  if (object is! RenderRepaintBoundary) return null;

  final image = await object.toImage(pixelRatio: 1);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) return null;
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  } finally {
    image.dispose();
  }
}

/// مشاركة الصورة.
///
/// دلوقتي بترمي [HasadakShareUnavailable]، والشاشة بتقول للمستخدم إن
/// المشاركة محتاجة share_plus. أول ما يتضاف في pubspec، الدالة دي
/// بتتنفذ في 3 سطور وبس:
///
///   final file = File('${Directory.systemTemp.path}/hasadak.png');
///   await file.writeAsBytes(bytes);
///   await Share.shareXFiles([XFile(file.path)], text: text);
///
/// (محتاج imports: dart:io, share_plus)
class HasadakShareService {
  const HasadakShareService();

  Future<void> shareCardPng(Uint8List bytes, {required String text}) async {
    throw const HasadakShareUnavailable();
  }
}

final hasadakShareServiceProvider = Provider<HasadakShareService>((ref) {
  return const HasadakShareService();
});
