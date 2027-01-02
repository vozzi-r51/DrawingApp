# R8 rules for the release build.
#
# Flutter and its plugins ship their own consumer rules, but the ones below
# are the classes that are reached by reflection at runtime and that would
# otherwise be stripped — a stripped plugin does not fail the build, it fails
# on a child's phone when the music or a saved picture is missing.

# The Flutter engine and the embedding talk to these by name.
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }

# audioplayers: the platform view and its handler are looked up reflectively.
-keep class xyz.luan.audioplayers.** { *; }

# path_provider / shared_preferences register through the plugin registrar.
-keep class io.flutter.plugins.pathprovider.** { *; }
-keep class io.flutter.plugins.sharedpreferences.** { *; }

# Keep annotations used by the embedding.
-keepattributes *Annotation*
-keepattributes Signature
-dontwarn io.flutter.embedding.**
