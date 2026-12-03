.class public final Llocal/wallet/modelprobe/Entry;
.super Ljava/lang/Object;
.implements Lde/robv/android/xposed/IXposedHookLoadPackage;

.method public constructor <init>()V
 .locals 0
 invoke-direct {p0}, Ljava/lang/Object;-><init>()V
 return-void
.end method

.method public handleLoadPackage(Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;)V
 .locals 8
 :try_start
 const-string v0, "com.miui.tsmclient"
 iget-object v1, p1, Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;->packageName:Ljava/lang/String;
 invoke-virtual {v0,v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
 move-result v1
 if-eqz v1, :done
 iget-object v1, p1, Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;->processName:Ljava/lang/String;
 invoke-virtual {v0,v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
 move-result v1
 if-eqz v1, :done
 const-string v0, "miro"
 sget-object v1, Landroid/os/Build;->DEVICE:Ljava/lang/String;
 invoke-virtual {v0,v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
 move-result v1
 if-eqz v1, :done
 sget-object v1, Landroid/os/Build$VERSION;->INCREMENTAL:Ljava/lang/String;
 const-string v0, "OS4.0.1.0.XOMMIXM"
 invoke-virtual {v0,v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
 move-result v2
 if-nez v2, :rom_ok
 const-string v0, "OS4.0.3.0.XOMMIXM"
 invoke-virtual {v0,v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
 move-result v2
 if-eqz v2, :done
 :rom_ok
 invoke-static {}, Llocal/wallet/modelprobe/Entry;->apkMatches()Z
 move-result v1
 if-nez v1, :hash_ok
 const-string v0, "WalletModelProbe: APK_HASH_REJECTED"
 invoke-static {v0}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V
 return-void
 :hash_ok
 iget-object v0, p1, Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;->classLoader:Ljava/lang/ClassLoader;
 const-string v1, "com.miui.tsmclient.entity.CardInfo"
 invoke-static {v1,v0}, Lde/robv/android/xposed/XposedHelpers;->findClass(Ljava/lang/String;Ljava/lang/ClassLoader;)Ljava/lang/Class;
 move-result-object v1
 const/4 v2, 0x3
 new-array v2, v2, [Ljava/lang/Object;
 const/4 v3, 0x0
 const-class v4, Landroid/content/Context;
 aput-object v4, v2, v3
 const/4 v3, 0x1
 aput-object v1, v2, v3
 const/4 v3, 0x2
 new-instance v4, Llocal/wallet/modelprobe/SessionHook;
 invoke-direct {v4,v0}, Llocal/wallet/modelprobe/SessionHook;-><init>(Ljava/lang/ClassLoader;)V
 aput-object v4, v2, v3
 const-string v1, "com.miui.tsmclient.seitsm.a"
 const-string v3, "k"
 invoke-static {v1,v0,v3,v2}, Lde/robv/android/xposed/XposedHelpers;->findAndHookMethod(Ljava/lang/String;Ljava/lang/ClassLoader;Ljava/lang/String;[Ljava/lang/Object;)Lde/robv/android/xposed/XC_MethodHook$Unhook;
 # Session logging is installed first; the compatibility version has no diagnostic stop.
 const/4 v2, 0x1
 new-array v2, v2, [Ljava/lang/Object;
 new-instance v4, Llocal/wallet/modelprobe/ModelHook;
 invoke-direct {v4}, Llocal/wallet/modelprobe/ModelHook;-><init>()V
 const/4 v3, 0x0
 aput-object v4, v2, v3
 const-string v1, "com.miui.tsmclient.mitsmsdk.DeviceInfoImpl"
 const-string v3, "getDeviceModel"
 invoke-static {v1,v0,v3,v2}, Lde/robv/android/xposed/XposedHelpers;->findAndHookMethod(Ljava/lang/String;Ljava/lang/ClassLoader;Ljava/lang/String;[Ljava/lang/Object;)Lde/robv/android/xposed/XC_MethodHook$Unhook;
 const-string v0, "WalletModelProbe: READY exact_4230 main_process model_compat_v12_no_diagnostic_stop"
 invoke-static {v0}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V
 :try_end
 .catch Ljava/lang/Throwable; {:try_start .. :try_end} :failed
 :done
 return-void
 :failed
 move-exception v0
 const-string v0, "WalletModelProbe: HOOK_SETUP_FAILED model_change_not_guaranteed"
 invoke-static {v0}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V
 return-void
.end method

.method private static apkMatches()Z
 .locals 7
 :start
 const-string v0, "SHA-256"
 invoke-static {v0}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;
 move-result-object v0
 new-instance v1, Ljava/io/FileInputStream;
 const-string v2, "/product/app/MITSMClientGlobal/MITSMClientGlobal.apk"
 invoke-direct {v1,v2}, Ljava/io/FileInputStream;-><init>(Ljava/lang/String;)V
 const/16 v2, 0x2000
 new-array v2, v2, [B
 :read
 invoke-virtual {v1,v2}, Ljava/io/FileInputStream;->read([B)I
 move-result v3
 if-ltz v3, :eof
 const/4 v4, 0x0
 invoke-virtual {v0,v2,v4,v3}, Ljava/security/MessageDigest;->update([BII)V
 goto :read
 :eof
 invoke-virtual {v1}, Ljava/io/FileInputStream;->close()V
 invoke-virtual {v0}, Ljava/security/MessageDigest;->digest()[B
 move-result-object v0
 const/16 v1, 0x20
 new-array v1, v1, [B
 fill-array-data v1, :expected
 invoke-static {v0,v1}, Ljava/util/Arrays;->equals([B[B)Z
 move-result v0
 :end
 return v0
 .catch Ljava/lang/Throwable; {:start .. :end} :error
 :error
 move-exception v0
 const/4 v0, 0x0
 return v0
 :expected
 .array-data 1
  0xb5t
  0x4dt
  0x9ct
  0x45t
  0x94t
  0xa9t
  0xb5t
  0x86t
  0xfct
  0xcbt
  0xdat
  0x23t
  0xd8t
  0x80t
  0x84t
  0xf5t
  0x9et
  0x5ft
  0x06t
  0xe6t
  0x1dt
  0x44t
  0x94t
  0x6bt
  0x60t
  0x40t
  0x87t
  0x99t
  0x1ct
  0x8bt
  0xb7t
  0xf2t
 .end array-data
.end method

.method public static noargs(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;
 .locals 3
 invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;
 move-result-object v0
 const/4 v1, 0x0
 new-array v2, v1, [Ljava/lang/Class;
 invoke-virtual {v0,p1,v2}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;
 move-result-object v0
 new-array v2, v1, [Ljava/lang/Object;
 invoke-virtual {v0,p0,v2}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
 move-result-object v0
 return-object v0
.end method
