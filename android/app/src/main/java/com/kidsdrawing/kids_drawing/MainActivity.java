package com.kidsdrawing.kids_drawing;

import android.os.Bundle;

import io.flutter.embedding.android.FlutterActivity;

/**
 * Android entry point for the Kids Drawing app.
 *
 * <p>This class is the activity named {@code .MainActivity} in
 * AndroidManifest.xml. Without it the APK installs fine but crashes the
 * instant it is opened, with:
 *
 * <pre>
 * android.content.ActivityNotFoundException / ClassNotFoundException:
 *   com.kidsdrawing.kids_drawing.MainActivity
 * </pre>
 *
 * <p>It simply hands over to the Flutter engine, which loads
 * lib/main.dart (Dart) and the bundled assets.
 */
public class MainActivity extends FlutterActivity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        // Flutter handles engine creation, plugin registration
        // (audioplayers, shared_preferences) and the splash theme swap.
        super.onCreate(savedInstanceState);
    }
}
