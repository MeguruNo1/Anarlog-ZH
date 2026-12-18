#!/bin/bash
set -euo pipefail
v=$(cat out/version)
sha=$(cat out/sha)
[[ "$v" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && "$sha" =~ ^[a-f0-9]{40}$ ]]
test "$(uname -m)" = arm64
app=stage/Anarlog.app
d="$app/Contents"
r="$d/Resources"
f="$d/Frameworks"
u="$f/AnarlogUpdater.bundle/Contents"
a=upstream/apps/desktop-gpui/packaging
mkdir -p "$d/MacOS" "$r/icons" "$u/MacOS" "$r/mlx-swift_Cmlx.bundle/Contents/Resources" dist
install -m 755 out/Anarlog "$d/MacOS/Anarlog"
cp out/mlx.metallib "$r/mlx-swift_Cmlx.bundle/Contents/Resources/default.metallib"
cp "$a/resources/stable/AppIcon.icns" "$r/"
for icon in "$a"/resources/*/AppIcon.icns; do
  cp "$icon" "$r/icons/$(basename "$(dirname "$icon")").icns"
done
cp -R "$a/resources/notification-icons" "$r/"
cp upstream/LICENSE "$r/Anarlog-LICENSE.txt"
cp upstream/crates/cloudsync/vendor/cloudsync/LICENSE "$r/sqlite-sync-LICENSE.txt"
cp sparkle/LICENSE "$r/Sparkle-LICENSE.txt"
ditto sparkle/Sparkle.framework "$f/Sparkle.framework"
clang -fobjc-arc -bundle -mmacosx-version-min=15.0 Updater.m -Fsparkle -framework Sparkle -framework Cocoa -framework CoreAudio -lsqlite3 -Wl,-rpath,@loader_path/../../.. -o "$u/MacOS/Updater"
python3 - "$d" "$v" "$u" "$a" <<'PY'
import plistlib,sys
_,d,v,u,a=sys.argv
p=plistlib.load(open(a+'/Info.plist','rb'))
p.update(CFBundleIdentifier='com.anarlog.gpui.sandbox',CFBundleName='Anarlog',CFBundleDisplayName='Anarlog',CFBundleExecutable='Anarlog',CFBundlePackageType='APPL',CFBundleVersion=v+'.'+__import__('os').environ['REVISION'],CFBundleShortVersionString=v,CFBundleDevelopmentRegion='zh_CN',CFBundleLocalizations=['zh-Hans','en'],NSHighResolutionCapable=True,NSMicrophoneUsageDescription='使用麦克风录制你的声音并转录会议。',NSAudioCaptureUsageDescription='录制系统音频，以便转录其他参会者的发言。',NSContactsUsageDescription='将参会者与通讯录中的姓名和邮箱匹配。',NSCalendarsFullAccessUsageDescription='读取日历中的会议安排。',NSRemindersFullAccessUsageDescription='同步并管理提醒事项。',NSLocalNetworkUsageDescription='连接局域网内的服务。',SUFeedURL='https://github.com/MeguruNo1/Anarlog-ZH/releases/latest/download/appcast.xml',SUPublicEDKey=open('sparkle.pub').read().strip(),SUEnableAutomaticChecks=True,SUScheduledCheckInterval=86400,SUAutomaticallyUpdate=False)
plistlib.dump(p,open(d+'/Info.plist','wb'))
plistlib.dump(dict(CFBundleIdentifier='com.anarlog.zh.updater',CFBundleExecutable='Updater',NSPrincipalClass='AnarlogZHUpdater',CFBundlePackageType='BNDL',CFBundleVersion='1'),open(u+'/Info.plist','wb'))
PY
codesign --force --sign - "$f/AnarlogUpdater.bundle"
codesign --force --sign - --entitlements "$a/Entitlements.plist" "$app"
codesign --verify --deep --strict "$app"
clang -fobjc-arc check-updater.m -framework Cocoa -o out/check-updater
out/check-updater "$PWD/$f/AnarlogUpdater.bundle"
"$d/MacOS/Anarlog" --help | grep 'anarlog-gpui-sandbox'
python3 verify.py "$d/MacOS/Anarlog"
ditto -c -k --keepParent "$app" dist/Anarlog-arm64.zip
ln -s /Applications stage/Applications
hdiutil create -quiet -volname Anarlog -srcfolder stage -format UDZO dist/Anarlog-arm64.dmg
hdiutil verify dist/Anarlog-arm64.dmg >/dev/null
