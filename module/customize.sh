[ "$BOOTMODE" = true ] || abort 'Install through Magisk.'
[ "$(getprop ro.product.device)" = miro ] || abort 'Device mismatch.'
case "$(getprop ro.build.version.incremental)" in
  OS4.0.1.0.XOMMIXM|OS4.0.3.0.XOMMIXM) ;;
  *) abort 'ROM mismatch.' ;;
esac
[ -s /data/adb/k80-wallet-backup/backup.tar ] || abort 'Root-private application backup is required.'
[ -e /data/adb/k80-wallet-backup/migration-approved ] || abort 'Explicit shared-UID migration acknowledgement required.'
[ "$(sha256sum /product/app/MITSMClientGlobal/MITSMClientGlobal.apk | cut -d' ' -f1)" = 16d75f4f7521f33cf02f41a6b1a8f6a68a94a42da785d70f02f8bc520c8b0cdf ] || abort 'Stock global APK mismatch. Do not install over an active overlay.'
[ "$(sha256sum "$MODPATH/system/product/app/MITSMClientGlobal/MITSMClientGlobal.apk" | cut -d' ' -f1)" = b54d9c4594a9b586fccbda23d88084f59e5f06e61d44946b604087991c8bb7f2 ] || abort 'CN APK mismatch.'
set_perm_recursive "$MODPATH" 0 0 0755 0644
for f in post-fs-data.sh service.sh action.sh uninstall.sh cache-guard.sh; do set_perm "$MODPATH/$f" 0 0 0755; done
mkdir -p /data/adb/post-fs-data.d
cp "$MODPATH/cache-guard.sh" /data/adb/post-fs-data.d/k80-wallet-parse-cache.sh
set_perm /data/adb/post-fs-data.d/k80-wallet-parse-cache.sh 0 0 0700
ui_print 'Version-locked shared-NFC-UID migration. Read README before rebooting.'
ui_print 'Backups cannot restore eSE cards. Model compatibility needs a separate scoped module.'
