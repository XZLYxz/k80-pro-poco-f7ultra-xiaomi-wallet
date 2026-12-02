.class public final Llocal/wallet/modelprobe/SessionHook;
.super Lde/robv/android/xposed/XC_MethodHook;
.method public constructor <init>(Ljava/lang/ClassLoader;)V
 .locals 0
 invoke-direct {p0}, Lde/robv/android/xposed/XC_MethodHook;-><init>()V
 return-void
.end method
.method protected afterHookedMethod(Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;)V
 .locals 3
 invoke-virtual {p1}, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->hasThrowable()Z
 move-result v0
 if-nez v0,:done
 invoke-virtual {p1}, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->getResult()Ljava/lang/Object;
 move-result-object v0
 if-eqz v0,:done
 const-string v1,"getResult"
 invoke-static {v0,v1}, Llocal/wallet/modelprobe/Entry;->noargs(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;
 move-result-object v0
 new-instance v1,Ljava/lang/StringBuilder;
 const-string v2,"WalletModelProbe: SERVER_CREATE_SESSION_RESULT="
 invoke-direct {v1,v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V
 invoke-virtual {v1,v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;
 invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
 move-result-object v0
 invoke-static {v0}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V
 :done
 return-void
.end method
