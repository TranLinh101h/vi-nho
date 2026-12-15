# The Flutter ML Kit plugin references optional recognition scripts. Sổ Cún
# invokes only the Latin recognizer, which is bundled in the Android app.
-dontwarn com.google.mlkit.vision.text.chinese.ChineseTextRecognizerOptions**
-dontwarn com.google.mlkit.vision.text.devanagari.DevanagariTextRecognizerOptions**
-dontwarn com.google.mlkit.vision.text.japanese.JapaneseTextRecognizerOptions**
-dontwarn com.google.mlkit.vision.text.korean.KoreanTextRecognizerOptions**

# ML Kit discovers these registrars by manifest class name and invokes their
# zero-argument constructors reflectively.
-keep class com.google.mlkit.** implements com.google.firebase.components.ComponentRegistrar {
    public <init>();
}
