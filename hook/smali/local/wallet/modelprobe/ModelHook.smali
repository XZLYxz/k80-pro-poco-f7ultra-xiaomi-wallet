.class public final Llocal/wallet/modelprobe/ModelHook;
.super Lde/robv/android/xposed/XC_MethodHook;
.field private static logged:Z
.method public constructor <init>()V
 .locals 0
 invoke-direct {p0}, Lde/robv/android/xposed/XC_MethodHook;-><init>()V
 return-void
.end method
.method protected afterHookedMethod(Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;)V
 .locals 3
 invoke-virtual {p1}, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->hasThrowable()Z
 move-result v0
 if-nez v0, :done
 invoke-virtual {p1}, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->getResult()Ljava/lang/Object;
 move-result-object v0
 const-string v1, "miro_global"
 invoke-virtual {v1,v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
 move-result v0
 if-eqz v0, :done
 const-string v0, "miro"
 invoke-virtual {p1,v0}, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->setResult(Ljava/lang/Object;)V
 sget-boolean v0, Llocal/wallet/modelprobe/ModelHook;->logged:Z
 if-nez v0, :done
 const-string v0, "WalletModelProbe: MODEL_CHANGED miro_global -> miro (getter only)"
 invoke-static {v0}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V
 const/4 v0, 0x1
 sput-boolean v0, Llocal/wallet/modelprobe/ModelHook;->logged:Z
 :done
 return-void
.end method
