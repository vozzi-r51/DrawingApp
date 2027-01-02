/// The animal library: twenty pages, each generated from a recipe in a few
/// milliseconds and parsed once, then shared by every screen.
///
/// Nothing here is an asset. The whole library is code: roughly 240 KB of SVG
/// across twenty pages, most of it numbers. That is the point of the Vector
/// Art Engine — a 500-page library stays tiny, offline and instantly
/// recolourable, and a new animal costs a recipe rather than an illustration.
library;
import '../vector_art.dart';
import 'animal_recipes.dart';



/// Cache so a page is composed and parsed once per app run.
final Map<String, VectorArt> _cache = <String, VectorArt>{};

/// Builds (or returns the cached) artwork for [recipe].
VectorArt animalArt(AnimalRecipe recipe) {
  final cached = _cache[recipe.id];
  if (cached != null) return cached;
  final art = VectorArt.fromSvg(
    id: recipe.id,
    titleEn: recipe.titleEn,
    titleUr: recipe.titleUr,
    svg: recipe.build(),
  );
  _cache[recipe.id] = art;
  return art;
}

/// Every animal page, built lazily on first use and cached afterwards.
List<VectorArt> get kAnimalArts =>
    kAnimalRecipes.map(animalArt).toList(growable: false);

/// Looks a page up by id; null when the id is not in the library.
AnimalRecipe? animalRecipeById(String id) {
  for (final recipe in kAnimalRecipes) {
    if (recipe.id == id) return recipe;
  }
  return null;
}

/// Pages grouped by where the animal lives — handy for a future "Farm",
/// "Jungle", "Sea" filter without touching a single illustration.
Map<String, List<AnimalRecipe>> get kAnimalsByHabitat {
  final grouped = <String, List<AnimalRecipe>>{};
  for (final recipe in kAnimalRecipes) {
    grouped.putIfAbsent(recipe.habitatEn, () => <AnimalRecipe>[]).add(recipe);
  }
  return grouped;
}
