#!/bin/sh
# CLI smoke check against fixtures. Usage: scripts/smoke.sh [path-to-mobiconkit]
set -eu
bin=${1:-./mobiconkit}

android=$("$bin" android fixtures/android-app)
printf '%s' "$android" | grep -q '"platform":"android"'
printf '%s' "$android" | grep -q '"modulePath":"android/app/"'
printf '%s' "$android" | grep -q '"background":"#112233ff"'
printf '%s' "$android" | grep -q '"type":"linear"'
printf '%s' "$android" | grep -q 'translate(2.0 3.0)'
printf '%s' "$android" | grep -q '"monochrome":{'
printf '%s' "$android" | grep -q 'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png'
printf '%s' "$android" | grep -q 'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_round.png'

ios=$("$bin" ios fixtures/ios-app)
printf '%s' "$ios" | grep -q '"platform":"ios"'
printf '%s' "$ios" | grep -q 'icon-1024.png'
printf '%s' "$ios" | grep -q 'icon-60@3x.png'
printf '%s' "$ios" | grep -q 'icon-60@2x.png'
if printf '%s' "$ios" | grep -q 'icon-60@3x-dark.png'; then
    echo "smoke: dark appearance icon should be skipped" >&2
    exit 1
fi

composer=$("$bin" ios fixtures/ios-composer-app)
printf '%s' "$composer" | grep -q '"composer":{"fill":"#ff8000ff"'
printf '%s' "$composer" | grep -q 'AppIcon.icon/Assets/glyph.png'

binary=$("$bin" ios fixtures/ios-binary-app)
printf '%s' "$binary" | grep -q 'Icon-60@2x.png'
printf '%s' "$binary" | grep -q 'Alt-60@2x.png'

bundle=$("$bin" app fixtures/ios-binary-app)
printf '%s' "$bundle" | grep -q '"artifact":"fixtures/ios-binary-app"'
printf '%s' "$bundle" | grep -q 'Icon-60@2x.png'

all=$("$bin" all fixtures/android-app)
printf '%s' "$all" | grep -q '"platform":"all"'
printf '%s' "$all" | grep -q '"android":\[{'

if command -v aapt2 >/dev/null 2>&1; then
    empty_apk=fixtures/empty.apk
    if [ -f "$empty_apk" ]; then
        if "$bin" apk "$empty_apk" >/dev/null 2>&1; then :; fi
    fi
fi

"$bin" --version | grep -q '^0.2.0$'
"$bin" --help | grep -q 'mobiconkit'
if "$bin" >/dev/null 2>&1; then
    echo "smoke: expected non-zero exit without a command" >&2
    exit 1
fi

echo "smoke ok"
