#!/usr/bin/env bash
# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.
#
# Builds encriox's release from this commit and packs it with everything that signs it, into a kit for the machine
# holding the keys, then rehearses the kit (W37). Encri Images' kit.sh (encri D141), but for one build, which encriox
# does not reproduce: scripts/build's release, the APK and the Play bundle from one Gradle run, so one version code.
#
#   scripts/release/kit.sh <firefox checkout>
#
# The kit is build/sign-kit/encriox-<version>-<commit>/, and the same directory as one file, its .tar:
#
#   README.txt              what to do with it on the key machine
#   sign.sh                 scripts/release/sign.sh, which refuses to run anywhere but in a kit
#   compare-builds.py       and its compare-builds.py
#   expected-certificates   config/release-certificates: the only keys sign.sh keeps a signature by
#   tools/apksigner.jar     build-tools 36.0.0's, held to the SHA-256 below
#   tools/bundletool/       bundletool's release jar, held to the SHA-256 below, and CLASSPATH naming it
#   unsigned/               the build: the unsigned APK and bundle, SHA256SUMS and provenance.txt
#   KIT-SHA256SUMS          every file above
#
# Back from the key machine, check the signed files here, with this copy of the kit, before anything is uploaded:
#
#   bash build/sign-kit/<kit>/sign.sh --verify <the signed/ that came back>
#
# Exit status: 0 the kit is made and its rehearsal passed; 1 the rehearsal found something, and no kit is kept;
# 2 a refusal.
set -uo pipefail

REFUSED=2
FOUND=1
HERE=$(cd "$(dirname "$0")" && pwd)
REPO=$(cd "$HERE/../.." && pwd)
refuse() { echo "REFUSED: $*" >&2; exit $REFUSED; }

FIREFOX=$(cd "${1:?usage: kit.sh <firefox checkout>}" 2> /dev/null && pwd) || refuse "no directory $1"
# The build-tools release compare-builds.py was measured against (encri D116), and the apksigner.jar it ships.
BUILD_TOOLS_VERSION=36.0.0
APKSIGNER_SHA256=3716d9311e55d2b0918a2fd9d54ba9e406c5f6abeea700b287f11259bc163dec
# Google's bundletool-all 1.18.3, the jar the build itself uses (scripts/build, scripts/spike/stage-1/README.md).
BUNDLETOOL_VERSION=1.18.3
BUNDLETOOL_SHA256=a099cfa1543f55593bc2ed16a70a7c67fe54b1747bb7301f37fdfd6d91028e29
BUNDLETOOL_JAR=${ANDROID_BUNDLETOOL_PATH:-$HOME/.mozbuild/bundletool.jar}
SDK=$HOME/.mozbuild/android-sdk-linux
PACKAGE=com.systemhalted.encriox

# --- what is built: a commit, nothing beside it ---------------------------------------------------------------------
[ -z "$(git -C "$REPO" status --porcelain)" ] || refuse "commit everything first: the kit names the commit it was built from"
COMMIT=$(git -C "$REPO" rev-parse HEAD)
CERTIFICATES=$REPO/config/release-certificates
for key in app-signing upload transparency; do
    [[ $(sed -n "s/^$key=//p" "$CERTIFICATES" 2> /dev/null | tail -n 1) =~ ^[0-9a-f]{64}$ ]] \
        || refuse "$CERTIFICATES names no $key certificate"
done
APKSIGNER_JAR=$SDK/build-tools/$BUILD_TOOLS_VERSION/lib/apksigner.jar
[ "$(sha256sum "$APKSIGNER_JAR" 2> /dev/null | cut -d' ' -f1)" = "$APKSIGNER_SHA256" ] \
    || refuse "$APKSIGNER_JAR is not the apksigner.jar build-tools $BUILD_TOOLS_VERSION shipped"
[ "$(sha256sum "$BUNDLETOOL_JAR" 2> /dev/null | cut -d' ' -f1)" = "$BUNDLETOOL_SHA256" ] \
    || refuse "$BUNDLETOOL_JAR is not bundletool-all $BUNDLETOOL_VERSION"

WORK=$(mktemp -d "${TMPDIR:-/tmp}/encriox-kit.XXXXXX") || refuse "no temporary directory"
STAGE=
trap 'rm -rf -- "$WORK" ${STAGE:+"$STAGE"}' EXIT

# --- the build ------------------------------------------------------------------------------------------------------
OUTPUTS=$FIREFOX/obj-encriox/gradle/build/mobile/android/fenix/app/outputs
touch "$WORK/start"
# The release is arm64's, the one ABI the bundle is for, whatever builds the environment names (W37).
unset ENCRIOX_TARGET
echo "== building encriox's release from $COMMIT"
"$REPO/scripts/build" "$FIREFOX" release > "$WORK/build.log" 2>&1
s=$?
[ $s -eq 0 ] || { tail -n 40 "$WORK/build.log" >&2; refuse "scripts/build failed"; }
# build warns, and builds, a checkout that is not patches/ or an encri-api not at its pin: a release refuses both.
! grep '^build: warning:' "$WORK/build.log" >&2 || refuse "the build was not of this commit's patches/ and pin"
one_new() { # the one file a glob names, written by this build
    local found=
    for f in "$@"; do
        [ -f "$f" ] && [ "$f" -nt "$WORK/start" ] || continue
        [ -z "$found" ] || refuse "the build wrote more than one of $*"
        found=$f
    done
    [ -n "$found" ] || refuse "the build wrote none of $*"
    echo "$found"
}
BUILT_APK=$(one_new "$OUTPUTS"/apk/release/*-release-unsigned.apk) || exit $REFUSED
BUILT_AAB=$(one_new "$OUTPUTS"/bundle/release/*.aab) || exit $REFUSED

# --- what it is: the bundle's manifest says ---------------------------------------------------------------------------
manifest() { java -jar "$BUNDLETOOL_JAR" dump manifest --bundle "$BUILT_AAB" --xpath "/manifest/@$1" 2> /dev/null; }
[ "$(manifest package)" = "$PACKAGE" ] || refuse "the bundle is not $PACKAGE"
VERSION_NAME=$(manifest android:versionName)
VERSION_CODE=$(manifest android:versionCode)
[[ $VERSION_CODE =~ ^[0-9]+$ ]] && [ -n "$VERSION_NAME" ] || refuse "could not read the bundle's version"
NAME=encriox-$VERSION_NAME-${COMMIT:0:12}

KITS=$REPO/build/sign-kit
KIT=$KITS/$NAME
{ [ -e "$KIT" ] || [ -e "$KIT.tar" ]; } && refuse "$KIT or its .tar exists; move both aside to make the kit again"
mkdir -p "$KITS" || refuse "cannot make $KITS"
STAGE=$(mktemp -d "$KITS/.$NAME.XXXXXX") || refuse "cannot make a directory under $KITS"
mkdir "$STAGE/unsigned" "$STAGE/tools" "$STAGE/tools/bundletool"
cp "$BUILT_APK" "$STAGE/unsigned/$NAME-unsigned.apk" && cp "$BUILT_AAB" "$STAGE/unsigned/$NAME-unsigned.aab" \
    || refuse "could not copy the build"
. "$REPO/firefox-release"
cat > "$STAGE/unsigned/provenance.txt" << EOF
encriox $VERSION_NAME, version code $VERSION_CODE, $PACKAGE
commit: $COMMIT
firefox: $FIREFOX_TAG $FIREFOX_COMMIT
encri-api: $(sed -n 's/^commit=//p' "$REPO/config/encri-api.pin")
built: $(date -u +%Y-%m-%dT%H:%MZ)
the build: once, by scripts/release/kit.sh
EOF
(cd "$STAGE/unsigned" && sha256sum "$NAME-unsigned.apk" "$NAME-unsigned.aab" > SHA256SUMS) || refuse "could not list the build's SHA-256s"

# --- the scripts, the tools, and what the signatures must be ---------------------------------------------------------
cp "$HERE/sign.sh" "$HERE/compare-builds.py" "$STAGE/" || refuse "could not copy the scripts"
cp "$CERTIFICATES" "$STAGE/expected-certificates" || refuse "could not copy $CERTIFICATES"
cp "$APKSIGNER_JAR" "$STAGE/tools/apksigner.jar" || refuse "could not copy apksigner.jar"
cp "$BUNDLETOOL_JAR" "$STAGE/tools/bundletool/bundletool-all-$BUNDLETOOL_VERSION.jar" || refuse "could not copy bundletool"
echo "bundletool-all-$BUNDLETOOL_VERSION.jar" > "$STAGE/tools/bundletool/CLASSPATH"

cat > "$STAGE/README.txt" << EOF
encriox $VERSION_NAME, version code $VERSION_CODE, from $COMMIT, unsigned, with what signs it (W37)

Made $(date -u +%Y-%m-%d) by scripts/release/kit.sh, with bundletool $BUNDLETOOL_VERSION and apksigner from build-tools
$BUILD_TOOLS_VERSION. Rehearsed there with throwaway keys before it was kept.

The machine that signs needs bash, a JDK 17 or later (java, jarsigner, keytool) and python3. It needs no Android
SDK, no Gradle and no network. Run sign.sh with bash, as below: a stick formatted FAT drops the execute bit.

1. Check this copy and this machine, with throwaway keys. Nothing is kept:

     bash sign.sh --rehearse

2. Sign. With the suite's password store unlocked (bash keys/keys.sh unlock, in your own terminal), sign.sh takes
   each password from it and nothing asks; without one, run it at a terminal, where apksigner, bundletool and
   jarsigner each ask for their key's password:

     bash sign.sh /path/to/the/keys

   The directory holds encriox-app-signing.p12, encriox-upload.p12 and encriox-transparency.p12, each under its
   name as its alias. It refuses a key whose certificate is not the one expected-certificates names, and writes
   signed/ here. bundletool's SLF4J lines and jarsigner's warning that the certificate is self-signed are expected.

3. Bring signed/ back, all three files: $NAME.aab goes to Play's internal testing track, $NAME.apk to
   the phones by hand and nowhere else (W18), and SIGNED.txt records both. Where the kit was made, check them before
   uploading:

     bash build/sign-kit/$NAME/sign.sh --verify <the signed/ that came back>

The first upload to Play sets the app signing key: choose "Export and upload a key from Java keystore" and give it
encriox-app-signing through Play's PEPK, which is the certificate encri-api's registry names (L28).

KIT-SHA256SUMS lists every file here, and sign.sh refuses a copy that does not match it.
EOF

(cd "$STAGE" && find . -type f | sed 's|^\./||' | LC_ALL=C sort | xargs sha256sum) > "$WORK/KIT-SHA256SUMS" \
    && mv "$WORK/KIT-SHA256SUMS" "$STAGE/KIT-SHA256SUMS" || refuse "could not list the kit's SHA-256s"

# --- a kit that exists has signed once --------------------------------------------------------------------------------
echo "== rehearsing the kit with throwaway keys"
bash "$STAGE/sign.sh" --rehearse
s=$?
if [ $s -ne 0 ]; then
    [ $s -eq 1 ] && { echo "FOUND: the kit's rehearsal failed; no kit is kept" >&2; exit $FOUND; }
    refuse "the kit's rehearsal refused; no kit is kept"
fi
(cd "$STAGE" && sha256sum --quiet --check KIT-SHA256SUMS) || refuse "the rehearsal changed a file in the kit"
[ "$(cd "$STAGE" && find . -type f ! -name KIT-SHA256SUMS | wc -l)" -eq "$(wc -l < "$STAGE/KIT-SHA256SUMS")" ] \
    || refuse "the rehearsal left a file in the kit"

chmod 755 "$STAGE"
mv "$STAGE" "$KIT" || refuse "could not move the kit to $KIT"
STAGE=
tar -C "$KITS" -cf "$KIT.tar" "$NAME" || { rm -f -- "$KIT.tar"; refuse "could not write $KIT.tar"; }

echo
echo "== $KIT.tar, $(du -h "$KIT.tar" | cut -f1): carry it to the key machine, and there:"
echo "     tar -xf $NAME.tar && cd $NAME && bash sign.sh --rehearse && bash sign.sh <the directory holding the keys>"
echo "   then bring signed/ back, and before uploading:"
echo "     bash $KIT/sign.sh --verify <the signed/ that came back>"
exit 0
