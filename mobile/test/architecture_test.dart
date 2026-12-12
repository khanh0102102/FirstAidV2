import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

String layer(String path) {
  if (path.contains('/domain/')) return 'domain';
  if (path.contains('/data/') ||
      path.startsWith('core/network/') ||
      path.startsWith('core/storage/')) {
    return 'data';
  }
  if (path.contains('/presentation/') ||
      path.startsWith('core/theme/') ||
      path.startsWith('core/widgets/')) {
    return 'presentation';
  }
  return 'composition';
}

bool allowed(String file, String spec) {
  final from = layer(file);
  if (from == 'composition') return true;
  if (spec.startsWith('dart:')) {
    return from != 'domain' ||
        const {
          'dart:async',
          'dart:math',
          'dart:typed_data',
          'dart:collection',
          'dart:core',
        }.contains(spec);
  }
  if (spec.startsWith('package:') && !spec.startsWith('package:mobile/')) {
    final package = spec.split('/').first;
    if (from == 'domain') return false;
    if (from == 'presentation') {
      return const {
        'package:flutter',
        'package:flutter_bloc',
        'package:url_launcher',
      }.contains(package);
    }
    return !{'package:bloc', 'package:flutter_bloc'}.contains(package) &&
        !RegExp(
          r'^package:flutter/(material|widgets|cupertino)\.dart',
        ).hasMatch(spec);
  }
  final target = spec.startsWith('package:mobile/')
      ? spec.substring('package:mobile/'.length)
      : Uri.parse(file).resolve(spec).path;
  return layer(target) == 'domain' || layer(target) == from;
}

void main() {
  test(
    'Production imports, exports and parts respect dependency direction',
    () {
      final violations = <String>[];
      final directives = RegExp(
        r'''(?:^|\n)\s*(?:import|export|part)\s+([^;]+);''',
      );
      final quoted = RegExp(r'''['"]([^'"]+)['"]''');
      for (final file in Directory(
        'lib',
      ).listSync(recursive: true).whereType<File>()) {
        if (!file.path.endsWith('.dart')) continue;
        final path = file.path.replaceAll('\\', '/').substring(4);
        if (layer(path) == 'composition' &&
            !{'app.dart', 'main.dart'}.contains(path)) {
          violations.add('Unclassified $path');
        }
        final source = file.readAsStringSync();
        for (final directive in directives.allMatches(source)) {
          for (final spec in quoted.allMatches(directive.group(1)!)) {
            if (!allowed(path, spec.group(1)!)) {
              violations.add('$path -> ${spec.group(1)!}');
            }
          }
        }
        if (layer(path) == 'presentation' &&
            source.contains('Image.network(')) {
          violations.add('$path loads network media directly');
        }
      }
      expect(violations, isEmpty);
    },
  );

  test('Guard rejects common shortcuts', () {
    for (final spec in [
      'package:flutter/material.dart',
      'dart:ui',
      'package:bloc/bloc.dart',
      'package:mobile/features/x/data/api.dart',
      '../presentation/view.dart',
      'package:dio/dio.dart',
    ]) {
      expect(allowed('features/x/domain/model.dart', spec), isFalse);
    }
    expect(
      allowed(
        'features/x/presentation/view.dart',
        '../../../core/storage/snapshot_store.dart',
      ),
      isFalse,
    );
    expect(
      allowed('features/x/data/r.dart', '../presentation/view.dart'),
      isFalse,
    );
  });
}
