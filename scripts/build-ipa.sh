#!/bin/sh
set -ex
cd "$(dirname "$0")/.."
python3 scripts/make-icon.py
xcodegen generate
xcodebuild -project LoginTheaterApp.xcodeproj -list
xcodebuild -project LoginTheaterApp.xcodeproj -scheme LoginTheaterApp -configuration Release -destination "generic/platform=iOS" -derivedDataPath build/derived CODE_SIGNING_ALLOWED=NO build
rm -rf build/Payload build/LoginTheaterApp.ipa
mkdir build/Payload
cp -R build/derived/Build/Products/Release-iphoneos/LoginTheaterApp.app build/Payload/
(cd build && zip -qry LoginTheaterApp.ipa Payload && rm -r Payload)
echo "build/LoginTheaterApp.ipa"
