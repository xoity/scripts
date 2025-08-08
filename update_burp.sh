#!/bin/bash
set -e

# Requirements: jq must be installed (sudo apt install jq)

BURP_DIR="$HOME/Documents/burp"
DESKTOP_FILE="$HOME/.local/share/applications/BurpSuiteProfessional.desktop"
JSON_URL="https://portswigger.net/burp/releases/data?pageSize=5"

echo "🔍 Fetching latest Burp Suite Pro version info..."

# Download JSON data
json_data=$(curl -s "$JSON_URL")

# Parse JSON with jq:
# Filter for Professional category, exclude Early Adopter releases unless you want them (set ALLOW_EARLY=1)
ALLOW_EARLY=0

VERSION=$(echo "$json_data" | jq -r --argjson allow_early $ALLOW_EARLY '
  .ResultSet.Results[]
  | select(.categories[] == "Professional")
  | select((.releaseChannels[0] != "Early Adopter") or $allow_early == 1)
  | .version
' | head -n 1)

if [[ -z "$VERSION" || "$VERSION" == "null" ]]; then
  echo "❌ Failed to extract latest Burp Pro version."
  exit 1
fi

echo "✅ Latest Burp Pro version found: $VERSION"

# Construct download URL (same as Java)
JAR_URL="https://portswigger-cdn.net/burp/releases/download?product=pro&type=Jar&version=${VERSION}"

echo "⬇️ Download URL: $JAR_URL"

# Clean old JAR files
echo "🧹 Removing old Burp JAR files..."
rm -f "$BURP_DIR"/burpsuite_pro_v*.jar

# Download new JAR
OUT_FILE="$BURP_DIR/burpsuite_pro_v${VERSION//-/.}.jar"

curl -L "$JAR_URL" -o "$OUT_FILE"

if [[ ! -f "$OUT_FILE" ]]; then
  echo "❌ Download failed."
  exit 1
fi

echo "✅ Downloaded to $OUT_FILE"

# Update .desktop launcher file to point to new JAR
ESCAPED_JAR=$(printf '%s\n' "$OUT_FILE" | sed 's:/:\\/:g')

sed -i -E "s|(-jar )\".*burpsuite_pro_v[0-9.]+\.jar\"|\1\"$ESCAPED_JAR\"|" "$DESKTOP_FILE"

echo "✅ Updated desktop launcher to new JAR."


