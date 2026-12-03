#!/system/bin/sh
umask 077
MODDIR=${0%/*}
i=0
while [ "$(getprop sys.boot_completed)" != 1 ]; do
 [ "$i" -ge 120 ] && { echo BOOT_INCOMPLETE_REBOOT_TO_ROLLBACK > "$MODDIR/status"; exit 1; }
 sleep 2; i=$((i+1))
done
sleep 60
[ -e "$MODDIR/disable" ] && exit 0
[ -e "$MODDIR/remove" ] && exit 0
case "$(getprop ro.build.version.incremental)" in
  OS4.0.1.0.XOMMIXM|OS4.0.3.0.XOMMIXM) ;;
  *) touch "$MODDIR/disable"; echo AUTO_DISABLED_SCAN_FAILED_REBOOT_TO_RESTORE_STOCK > "$MODDIR/status"; exit 0 ;;
esac
info=$(dumpsys package com.miui.tsmclient)
if echo "$info" | grep -q 'versionName=26.10.09.4.f' && echo "$info" | grep -q 'appId=1027' && [ "$(sha256sum /product/app/MITSMClientGlobal/MITSMClientGlobal.apk | cut -d' ' -f1)" = b54d9c4594a9b586fccbda23d88084f59e5f06e61d44946b604087991c8bb7f2 ]; then
 rm -f "$MODDIR/pending_boot"
 if [ -n "$(pm path local.wallet.modelprobe 2>/dev/null)" ]; then
  echo CN_CLIENT_READY_MODEL_PACKAGE_PRESENT_SCOPE_AND_UI_REQUIRE_VERIFICATION > "$MODDIR/status"
 else
  echo CN_CLIENT_READY_MODEL_COMPAT_PACKAGE_MISSING > "$MODDIR/status"
 fi
else
 touch "$MODDIR/disable"
 echo AUTO_DISABLED_SCAN_FAILED_REBOOT_TO_RESTORE_STOCK > "$MODDIR/status"
fi
