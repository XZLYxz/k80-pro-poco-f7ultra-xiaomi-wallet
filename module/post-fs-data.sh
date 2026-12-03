#!/system/bin/sh
umask 077
MODDIR=${0%/*}
BOOTID=$(cat /proc/sys/kernel/random/boot_id)
# This stage precedes Magisk's overlay mount; the path must still be stock.
if [ -s "$MODDIR/pending_boot" ] && [ "$(cat "$MODDIR/pending_boot")" != "$BOOTID" ]; then
 touch "$MODDIR/disable"
 echo AUTO_DISABLED_INCOMPLETE_BOOT > "$MODDIR/status"
 exit 0
fi
case "$(getprop ro.build.version.incremental)" in
  OS4.0.1.0.XOMMIXM|OS4.0.3.0.XOMMIXM) ;;
  *) touch "$MODDIR/disable"; echo VERSION_OR_APK_HASH_MISMATCH > "$MODDIR/status"; exit 0 ;;
esac
if [ "$(getprop ro.product.device)" != miro ] || [ "$(sha256sum /product/app/MITSMClientGlobal/MITSMClientGlobal.apk | cut -d' ' -f1)" != 16d75f4f7521f33cf02f41a6b1a8f6a68a94a42da785d70f02f8bc520c8b0cdf ] || [ "$(sha256sum "$MODDIR/system/product/app/MITSMClientGlobal/MITSMClientGlobal.apk" | cut -d' ' -f1)" != b54d9c4594a9b586fccbda23d88084f59e5f06e61d44946b604087991c8bb7f2 ]; then
 touch "$MODDIR/disable"
 echo VERSION_OR_APK_HASH_MISMATCH > "$MODDIR/status"
 exit 0
fi
resetprop -n ro.vendor.se.type HCE,UICC,eSE || {
 touch "$MODDIR/disable"
 echo SE_TYPE_OVERRIDE_FAILED > "$MODDIR/status"
 exit 1
}
echo "$BOOTID" > "$MODDIR/pending_boot"
echo WAITING_FOR_FACTORY_SCAN > "$MODDIR/status"
sync
