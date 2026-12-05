# NewPipeExtractor decodes playlist continuations with protobuf-lite. R8 must
# not rename or strip the generated message fields it reads reflectively.
-keepclassmembers class * extends com.google.protobuf.GeneratedMessageLite {
    <fields>;
}

# Rules for NewPipeExtractor (Rhino JavaScript engine).
-keep class org.mozilla.javascript.** { *; }
-keep class org.mozilla.classfile.ClassFileWriter
-dontwarn org.mozilla.javascript.tools.**
-dontwarn java.beans.**
-dontwarn javax.script.**
-dontwarn jdk.dynalink.**
