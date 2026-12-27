#!/bin/bash
set -euo pipefail
mkdir -p out
export HOMEBREW_NO_AUTO_UPDATE=1
exec > >(tee -a out/build.log) 2>&1
export DEVELOPER_DIR=/Applications/Xcode_16.4.app/Contents/Developer
if [[ $1 == prepare ]]; then
sw_vers
xcodebuild -version
xcrun simctl list runtimes
if [[ -f Tiboutchou.xcodeproj/project.pbxproj ]] && bash project-inputs.sh | cmp -s - project-inputs.txt; then
  echo "Projet Xcode déjà généré"
else
  command -v xcodegen || brew install xcodegen
  xcodegen generate
fi
ditto -c -k --keepParent Tiboutchou.xcodeproj out/Projet-Xcode.zip
exit
fi
if [[ ! -d Tiboutchou.xcodeproj ]]; then bash ci.sh prepare; fi
build=(xcodebuild -project Tiboutchou.xcodeproj -scheme Tiboutchou -derivedDataPath DerivedData)
if [[ $1 == release ]]; then
  "${build[@]}" archive -destination 'generic/platform=iOS' -archivePath out/Unsigned.xcarchive CODE_SIGNING_ALLOWED=NO
  exit
fi
id=$(xcrun simctl list devices available -j | python3 -c '
import sys,json
phones=[d for k,v in json.load(sys.stdin)["devices"].items() if "iOS-18-" in k for d in v if d["name"].startswith("iPhone")]
print(sorted(phones,key=lambda d:("Pro Max" in d["name"],d["name"]))[-1 if sys.argv[1]=="dark" else 0]["udid"])' "${2:-light}")
if [[ $1 == boot ]]; then
  xcrun simctl bootstatus "$id" -b
  exit
fi
xcrun simctl bootstatus "$id" -b
xcrun simctl ui "$id" appearance "${2:-light}"
build+=(-destination "platform=iOS Simulator,id=$id" -parallel-testing-enabled NO)
case "$1" in
ci)
  "${build[@]}" build
  xcrun simctl install "$id" DerivedData/Build/Products/Debug-iphonesimulator/Tiboutchou.app
  xcrun simctl launch "$id" fr.tiboutchou.app
  sleep 3
  xcrun simctl io "$id" screenshot out/start.png ;;
tests) "${build[@]}" test -resultBundlePath out/tests.xcresult ;;
screenshots)
  "${build[@]}" test -only-testing:Journey -resultBundlePath out/ui.xcresult
  xcrun xcresulttool export attachments --path out/ui.xcresult --output-path out/screens ;;
esac
