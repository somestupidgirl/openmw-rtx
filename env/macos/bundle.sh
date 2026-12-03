#!/bin/sh
# bundle.sh <khronos-loader.dylib>: OpenMW-RTX.app (the launcher, the game, the wizard, the importer) and OpenMW-RTX-CS.app
# (the editor) in out/mac/bundles, from out/mac/build as configure.sh builds it.
#
# Each program sits in the bundle's Contents/MacOS beside what the build lays out next to it (openmw.cfg, the defaults,
# resources) and the Khronos loader, behind a script, the bundle's executable, that runs it from there: the macOS port
# finds its local openmw.cfg in the working folder, as Linux's does where it reads no /proc, and Finder starts an app
# in /. The script names the loader and the installed RDNA4 driver's ICD, which README.md's step 4 sets by hand; a
# VK_ICD_FILENAMES set already is kept.
set -eu
cd "$(dirname "$0")/../.."
LOADER=$1
BUILD=out/mac/build
OUT=out/mac/bundles
ICD=/Library/GPUBundles/AMDRadeonRDNA4MTLDriver.bundle/Contents/Resources/radeon_icd.json
VERSION=$(git describe --tags --match 'rtx-v*' | sed 's/^rtx-v//')
SHORT=$(git describe --tags --abbrev=0 --match 'rtx-v*' | sed 's/^rtx-v//')

# bundle <name> <identifier> <icon> <program> <programs and files...>
bundle() {
    name=$1 id=$2 icon=$3 program=$4
    shift 4
    app=$OUT/$name.app
    rm -rf "$app"
    mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
    for f in "$@"; do cp -R "$BUILD/$f" "$app/Contents/MacOS/"; done
    cp "$LOADER" "$app/Contents/MacOS/libvulkan.1.dylib"
    cp "env/macos/$icon" "$app/Contents/Resources/$icon"
    cat > "$app/Contents/MacOS/$name" <<EOF
#!/bin/sh
cd "\$(dirname "\$0")"
export DYLD_LIBRARY_PATH="\$PWD"
export SDL_VULKAN_LIBRARY="\$PWD/libvulkan.1.dylib"
export VK_ICD_FILENAMES="\${VK_ICD_FILENAMES:-$ICD}"
exec ./$program "\$@"
EOF
    chmod +x "$app/Contents/MacOS/$name"
    cat > "$app/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "https://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleExecutable</key>
	<string>$name</string>
	<key>CFBundleIconFile</key>
	<string>$icon</string>
	<key>CFBundleIdentifier</key>
	<string>$id</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleName</key>
	<string>$name</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>CFBundleShortVersionString</key>
	<string>$SHORT</string>
	<key>CFBundleVersion</key>
	<string>$VERSION</string>
	<key>LSApplicationCategoryType</key>
	<string>public.app-category.role-playing-games</string>
	<key>LSArchitecturePriority</key>
	<array>
		<string>x86_64</string>
	</array>
	<key>NSHighResolutionCapable</key>
	<true/>
</dict>
</plist>
EOF
}

SHARED="openmw.cfg defaults.bin gamecontrollerdb.txt resources"
# shellcheck disable=SC2086 # SHARED is a list of words
bundle OpenMW-RTX org.openmw-rtx.openmw openmw.icns openmw-launcher \
    openmw-launcher openmw openmw-wizard openmw-iniimporter $SHARED
# shellcheck disable=SC2086
bundle OpenMW-RTX-CS org.openmw-rtx.openmw-cs openmw-cs.icns openmw-cs openmw-cs defaults-cs.bin $SHARED
