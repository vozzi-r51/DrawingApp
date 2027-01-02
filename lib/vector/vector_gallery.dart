import 'illustrations/elephant.dart';
import 'vector_art.dart';

/// The Vector Art Engine's library. One illustration for now — the baby
/// elephant prototype — and the list is where animals, birds, fruit,
/// vehicles, flowers and nature pages will register as they are authored.
final List<VectorArt> kVectorArtLibrary = <VectorArt>[babyElephantArt];

/// Prototype #1. Lazily built once: parse + validation happen at first use,
/// then every screen shares the same immutable artwork.
final VectorArt babyElephantArt = VectorArt.fromSvg(
  id: 'baby-elephant',
  titleEn: 'Baby Elephant',
  titleUr: 'ننھا ہاتھی',
  svg: kBabyElephantSvg,
);
