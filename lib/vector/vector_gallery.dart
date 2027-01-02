import 'animals/animal_library.dart';
import 'animals/animal_recipes.dart';
import 'illustrations/elephant.dart';
import 'vector_art.dart';

/// The Vector Art Engine's library.
///
/// Page one is the hand-authored baby elephant prototype; after it come the
/// twenty animal pages generated from recipes. Buttons, fruit, vehicles,
/// flowers and nature join the same list as they are authored — the colouring
/// screen, the store and the validation gate never change.
final List<VectorArt> kVectorArtLibrary = <VectorArt>[
  babyElephantArt,
  ...kAnimalArts,
];

/// Prototype #1. Lazily built once: parse + validation happen at first use,
/// then every screen shares the same immutable artwork.
final VectorArt babyElephantArt = VectorArt.fromSvg(
  id: 'baby-elephant',
  titleEn: 'Baby Elephant',
  titleUr: 'ننھا ہاتھی',
  svg: kBabyElephantSvg,
);

/// Titles for the library screen: the elephant plus every animal recipe.
List<({VectorArt art, AnimalRecipe? recipe})> get kVectorLibraryEntries => <({VectorArt art, AnimalRecipe? recipe})>[
      (art: babyElephantArt, recipe: null),
      for (final recipe in kAnimalRecipes) (art: animalArt(recipe), recipe: recipe),
    ];
