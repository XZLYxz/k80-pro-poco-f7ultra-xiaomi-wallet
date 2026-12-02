#!/system/bin/sh
# Run locally on the phone as root, after manually checking there are no needed NFC cards.
set -e
[ "${1:-}" = --acknowledge-shared-uid-and-no-cards ] || {
 echo 'Read README first. This application backup cannot restore eSE cards.'
 echo 'To acknowledge the migration risk and no needed NFC cards, pass --acknowledge-shared-uid-and-no-cards.'
 exit 1
}
[ "$(id -u)" = 0 ] || { echo 'Root required'; exit 1; }
[ "$(getprop ro.product.device)" = miro ] || exit 1
[ "$(getprop ro.build.version.incremental)" = OS4.0.1.0.XOMMIXM ] || exit 1
APK=/product/app/MITSMClientGlobal/MITSMClientGlobal.apk
[ "$(sha256sum "$APK" | cut -d' ' -f1)" = 16d75f4f7521f33cf02f41a6b1a8f6a68a94a42da785d70f02f8bc520c8b0cdf ] || { echo 'Stock APK mismatch'; exit 1; }
BACKUP=/data/adb/k80-wallet-backup
[ ! -e "$BACKUP/backup.tar" ] || { echo 'Existing backup found; preserve it and review manually'; exit 1; }
umask 077
mkdir -p "$BACKUP"
chmod 700 "$BACKUP"
am force-stop com.miui.tsmclient
tar -cpf "$BACKUP/backup.tar" -C / data/user/0/com.miui.tsmclient data/user_de/0/com.miui.tsmclient
cp "$APK" "$BACKUP/original-global.apk"
dumpsys package com.miui.tsmclient > "$BACKUP/package-before.txt"
printf 'Operator acknowledged shared-UID migration and no needed NFC cards.\n' > "$BACKUP/migration-approved"
chmod 600 "$BACKUP/backup.tar" "$BACKUP/original-global.apk" "$BACKUP/package-before.txt" "$BACKUP/migration-approved"
echo 'Root-private application backup completed. This does not back up eSE cards.'
