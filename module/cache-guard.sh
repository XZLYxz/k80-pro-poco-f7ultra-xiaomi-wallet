#!/system/bin/sh
# Installed outside the module so it also runs when the overlay is disabled.
# Clears this APK's parse cache only; never application data, cards or SE state.
[ "$(getprop ro.product.device)" = miro ] || exit 0
if [ ! -d /data/adb/modules/k80_wallet_cn ]; then
 rm -f /data/adb/post-fs-data.d/k80-wallet-parse-cache.sh
 exit 0
fi
for cache in /data/system/package_cache/*/MITSMClientGlobal-*; do
 [ -f "$cache" ] || continue
 rm -f "$cache"
done
