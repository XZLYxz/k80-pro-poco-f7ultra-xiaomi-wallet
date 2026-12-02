#!/system/bin/sh
for cache in /data/system/package_cache/*/MITSMClientGlobal-*; do
 [ -f "$cache" ] || continue
 rm -f "$cache"
done
rm -f /data/adb/post-fs-data.d/k80-wallet-parse-cache.sh
echo 'Reboot to restore stock APK; this does not restore app data or undo SE changes.'
