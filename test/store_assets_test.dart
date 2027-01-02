import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// The store listing is material a reviewer reads and Play's form validates.
/// A wrong-sized icon or a description one character over the limit is a
/// rejected submission, found 24 hours later. These are the checks that can be
/// made without the Play Console.
///
/// Screenshots are the one part that genuinely needs a device, and they are
/// listed as outstanding rather than pretended.

/// Reads the pixel size from a PNG's IHDR chunk (bytes 16..24, big endian).
({int width, int height}) pngSize(String path) {
  final bytes = File(path).readAsBytesSync();
  expect(bytes.length, greaterThan(24), reason: '$path is not a PNG');
  expect(bytes[1], 0x50, reason: '$path is not a PNG'); // 'P'
  expect(bytes[2], 0x4E); // 'N'
  expect(bytes[3], 0x47); // 'G'
  final data = ByteData.sublistView(Uint8List.fromList(bytes.sublist(16, 24)));
  return (width: data.getUint32(0), height: data.getUint32(4));
}

/// The text under a `## heading` in a markdown file, trimmed.
String section(String markdown, String heading) {
  final lines = markdown.split('\n');
  final start = lines.indexWhere((l) => l.trim().toLowerCase() ==
      '## ${heading.toLowerCase()}');
  expect(start, isNot(-1), reason: 'listing is missing the "$heading" section');
  final body = <String>[];
  for (final line in lines.skip(start + 1)) {
    if (line.startsWith('## ')) break;
    body.add(line);
  }
  return body.join('\n').trim();
}

void main() {
  group('store images are the size Play demands', () {
    test('the 512 icon exists and is exactly 512×512', () {
      final size = pngSize('docs/store/play-icon-512.png');
      expect(size.width, 512);
      expect(size.height, 512);
      expect(File('docs/store/play-icon-512.png').lengthSync(),
          lessThan(1024 * 1024),
          reason: 'Play refuses an icon over 1 MB');
    });

    test('the feature graphic is exactly 1024×500', () {
      final size = pngSize('docs/store/feature-graphic-1024x500.png');
      expect(size.width, 1024);
      expect(size.height, 500);
      expect(File('docs/store/feature-graphic-1024x500.png').lengthSync(),
          lessThan(15 * 1024 * 1024));
    });

    test('the images can be rebuilt from the repository', () {
      final script = File('tool/store/make_store_images.py');
      expect(script.existsSync(), isTrue,
          reason: 'store art that cannot be regenerated rots');
      final text = script.readAsStringSync();
      // It must draw from the bundled fonts and the launcher palette, not from
      // a picture somebody pasted in once.
      expect(text, contains('ci-assets'));
      expect(text, contains('Fredoka'));
      expect(text, contains('android/app/src/main/res')); // documented source
      expect(text, contains('DOTS'));
    });
  });

  group('the listing fits Play’s limits', () {
    late String listing;

    setUpAll(() => listing = File('docs/store/listing.md').readAsStringSync());

    test('the title is not longer than 30 characters', () {
      final title = section(listing, 'Title (max 30)');
      expect(title, isNotEmpty);
      expect(title.length, lessThanOrEqualTo(30), reason: '"$title"');
    });

    test('the short description is not longer than 80 characters', () {
      final short = section(listing, 'Short description (max 80)');
      expect(short, isNotEmpty);
      expect(short.length, lessThanOrEqualTo(80),
          reason: '"$short" is ${80 - short.length} over');
    });

    test('both full descriptions are not longer than 4000 characters', () {
      final english = section(listing, 'Full description (max 4000)');
      final urdu = section(listing, 'Full description — اردو (max 4000)');
      expect(english.length, inInclusiveRange(400, 4000),
          reason: 'Play wants a real description, under 4000 characters');
      expect(urdu.length, inInclusiveRange(200, 4000));
      expect(urdu.contains('اردو'), isTrue,
          reason: 'the Urdu description must be in Urdu');
    });

    test('the listing does not promise anything the app cannot do', () {
      // The two claims that would be a store violation if false, and that were
      // true only after the Urdu font work.
      expect(listing.toLowerCase(), contains('no ads'));
      expect(listing, contains('Nastaliq'));
      // ...and the honest sentence about Urdu voice, so nobody is misled.
      expect(listing.toLowerCase(), contains('no voice recordings yet'));
    });

    test('the content rating answers are filled in, not blank', () {
      final rating = section(listing, 'Content rating questionnaire');
      expect(rating.toLowerCase(), contains('no'));
      expect(rating.split('\n').where((l) => l.contains('|')).length,
          greaterThan(8),
          reason: 'every question needs an answer');
    });
  });

  group('the privacy policy is publishable', () {
    late String policy;

    setUpAll(() => policy = File('docs/privacy-policy.md').readAsStringSync());

    test('it says the app collects nothing, and keeps it short', () {
      final lower = policy.toLowerCase();
      expect(lower, contains('nothing'));
      // Line wrapping must not decide whether the claim is present.
      expect(RegExp(r'no\s+internet\s+permission').hasMatch(lower), isTrue,
          reason: 'the policy must say the app cannot reach the network');
      expect(policy.length, lessThan(12000), reason: 'a parent should read it');
    });

    test('it tells a parent how to delete what is stored', () {
      final lower = policy.toLowerCase();
      expect(lower, contains('clear storage'));
      expect(lower, contains('uninstall'));
    });

    test('the date and the placeholder are explicit', () {
      expect(policy, contains('Last updated'));
      expect(policy.toLowerCase(), contains('hosting note'),
          reason: 'the missing public URL must be impossible to forget');
    });
  });
}
