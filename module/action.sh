#!/system/bin/sh
MODDIR=${0%/*}
touch "$MODDIR/disable"
for cache in /data/system/package_cache/*/MITSMClientGlobal-*; do
 [ -f "$cache" ] || continue
 rm -f "$cache"
done
echo DISABLED_REBOOT_TO_RESTORE_GLOBAL_APK > "$MODDIR/status"
echo 'Overlay disabled. Reboot normally to restore stock APK and SE-type property.'
echo 'SE synchronization changes and cards are not restored by disabling this module.'
echo 'Reverse UID migration and restoration of old app data are not guaranteed.'
