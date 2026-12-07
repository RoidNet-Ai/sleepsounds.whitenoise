# Flutter core and engine
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod
-dontwarn com.google.android.play.core.**

# Firebase and Google Play services
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# In-app purchases and billing (RevenueCat)
-keep class com.android.billingclient.** { *; }
-dontwarn com.android.billingclient.**
-keep class com.revenuecat.purchases.** { *; }
-dontwarn com.revenuecat.purchases.**

# HTTP stack
-dontwarn okhttp3.**
-dontwarn okio.**

# Google Mobile Ads, UMP and mediation adapters
-keep class com.google.android.gms.ads.** { *; }
-dontwarn com.google.android.gms.ads.**
-keep class com.google.android.ump.** { *; }
-dontwarn com.google.android.ump.**
-keep class com.unity3d.ads.** { *; }
-keep class com.google.ads.mediation.unity.** { *; }
-dontwarn com.unity3d.ads.**
-dontwarn com.google.ads.mediation.unity.**

# Generic serialization
-keepclassmembers enum * { *; }
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# Audio plugins (just_audio / audio_session)
-keep class com.ryanheise.just_audio.** { *; }
-dontwarn com.ryanheise.just_audio.**
-keep class com.ryanheise.audio_session.** { *; }
-dontwarn com.ryanheise.audio_session.**

# audio_service background playback (AudioService + MediaButtonReceiver are
# manifest-declared and bound by reflection; stripped by R8 without this)
-keep class com.ryanheise.** { *; }
-dontwarn com.ryanheise.**

# WorkManager + Room: WorkDatabase_Impl is instantiated via reflection
# (Class.forName); stripped/renamed by R8 without these. AdMob SDK pulls in
# androidx.work, so this affects every app with google_mobile_ads.
-keep class androidx.work.** { *; }
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keepclasseswithmembernames class * { @androidx.room.* <methods>; }
-dontwarn androidx.work.**
-dontwarn androidx.room.**
