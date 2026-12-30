# ==============================================================================
# 0. R8 OBFUSCATION & OPTIMIZATION ENABLED + IGNORE HARMLESS WARNINGS
# ==============================================================================
-ignorewarnings

# ==============================================================================
# 1. FLUTTER ENGINE, EMBEDDING, METHOD CHANNELS & YOUR APP
# ==============================================================================
-keep class io.flutter.** { *; }
-keep class dev.fluttercommunity.** { *; }
-keep class com.AidBinder.aidbinder.** { *; }

# Keep all native JNI methods, Enums, Parcelables & Serializables
-keepclasseswithmembernames class * {
    native <methods>;
}
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}
-keepclassmembers class * implements android.os.Parcelable {
    public static final ** CREATOR;
}
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# ==============================================================================
# 2. KOTLIN, COROUTINES, REFLECTION & ANNOTATIONS
# ==============================================================================
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod, SourceFile, LineNumberTable
-keepclassmembers class * {
    @androidx.annotation.Keep <fields>;
    @androidx.annotation.Keep <methods>;
}
-keep @androidx.annotation.Keep class *
-keep class kotlin.** { *; }
-keep class kotlinx.** { *; }
-keepclassmembers class **$WhenMappings {
    <fields>;
}

# ==============================================================================
# 3. ANDROIDX, JETPACK, BIOMETRICS, FILEPROVIDER & SYSTEM APIS
# ==============================================================================
-keep class androidx.** { *; }
-keep class android.webkit.** { *; }
-keep class android.net.** { *; }
-keep class android.content.** { *; }

# ==============================================================================
# 4. SECURITY & CRYPTOGRAPHY (flutter_secure_storage, Tink, BouncyCastle, Conscrypt)
# ==============================================================================
-keep class com.it_nomads.fluttersecurestorage.** { *; }
-keep class com.google.crypto.tink.** { *; }
-keep class org.conscrypt.** { *; }
-keep class org.bouncycastle.** { *; }
-keep class org.openjsse.** { *; }

# ==============================================================================
# 5. NETWORKING, DOWNLOADERS & SERIALIZATION (ota_update, OkHttp, Retrofit, JSON)
# ==============================================================================
-keep class sk.fourq.otaupdate.** { *; }
-keep class okhttp3.** { *; }
-keep class okio.** { *; }
-keep class retrofit2.** { *; }
-keep class com.google.gson.** { *; }
-keep class * implements com.google.gson.TypeAdapter
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer
-keep class com.squareup.moshi.** { *; }
-keep class com.fasterxml.jackson.** { *; }
-keep class com.google.protobuf.** { *; }
-keep class org.json.** { *; }

# ==============================================================================
# 6. FIREBASE, GOOGLE PLAY SERVICES, ML KIT, MAPS & ADMOB
# ==============================================================================
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-keep class com.google.android.play.** { *; }
-keep class com.google.mlkit.** { *; }
-keep class com.google.zxing.** { *; }

# ==============================================================================
# 7. DATABASES & STORAGE (SQLite, SQLCipher, ObjectBox, Isar, Realm)
# ==============================================================================
-keep class com.tekartik.sqflite.** { *; }
-keep class net.sqlcipher.** { *; }
-keep class io.objectbox.** { *; }
-keep class dev.isar.** { *; }
-keep class io.realm.** { *; }

# ==============================================================================
# 8. MEDIA, CAMERA, AUDIO, PDF, IMAGES & SHARE / PICKER PLUGINS
# ==============================================================================
-keep class com.mr.flutter.plugin.filepicker.** { *; }
-keep class com.baseflow.permissionhandler.** { *; }
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class vn.hunghd.flutterdownloader.** { *; }
-keep class com.ryanheise.** { *; }
-keep class com.arthenica.** { *; }
-keep class com.crazecoder.openfile.** { *; }
-keep class net.nfet.flutter.printing.** { *; }
-keep class com.bumptech.glide.** { *; }
-keep class coil.** { *; }
-keep class com.yalantis.ucrop.** { *; }
-keep class io.sentry.** { *; }
-keep class com.pichillilorenzo.flutter_inappwebview.** { *; }
-keep class com.pravera.flutter_foreground_task.** { *; }
-keep class com.transistorsoft.** { *; }
-keep class com.revenuecat.** { *; }
-keep class com.onesignal.** { *; }
-keep class io.branch.** { *; }
