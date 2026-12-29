#!/usr/bin/env python3
"""Configure the generated Flutter Android project for ZoolFast releases.

Patches:
- Permanent applicationId (`com.zoolfast.app`) while preserving Kotlin namespace.
- App label (`ZoolFast`), INTERNET permission, and HTTPS <queries> for url_launcher.
- Release signingConfig backed by `android/key.properties` when present.
"""

from __future__ import annotations

import os
import re
import sys
from pathlib import Path

APP_ID = os.environ.get("ZOOLFAST_APP_ID", "com.zoolfast.app")
APP_LABEL = os.environ.get("ZOOLFAST_APP_LABEL", "ZoolFast")
ROOT = Path(os.environ.get("ANDROID_DIR", "android"))


def patch_manifest(manifest_path: Path) -> None:
    text = manifest_path.read_text(encoding="utf-8")

    # Set clean app label.
    text = re.sub(
        r'android:label="[^"]*"',
        f'android:label="{APP_LABEL}"',
        text,
        count=1,
    )

    # Ensure INTERNET permission exists in main manifest (required for release APKs).
    internet_perm = '    <uses-permission android:name="android.permission.INTERNET"/>'
    if 'android.permission.INTERNET' not in text:
        text = re.sub(
            r'(<manifest\b[^>]*>\s*)',
            r'\1' + internet_perm + '\n',
            text,
            count=1,
        )

    # Ensure HTTPS <queries> intent exists for url_launcher on Android 11+.
    https_query = (
        '        <intent>\n'
        '            <action android:name="android.intent.action.VIEW" />\n'
        '            <data android:scheme="https" />\n'
        '        </intent>\n'
    )
    if 'android:scheme="https"' not in text:
        if '<queries>' in text:
            text = text.replace('<queries>\n', '<queries>\n' + https_query, 1)
        else:
            block = f'    <queries>\n{https_query}    </queries>\n'
            text = text.replace('</manifest>', block + '</manifest>', 1)

    manifest_path.write_text(text, encoding="utf-8")
    print(f"Patched manifest: {manifest_path}")


def patch_groovy_gradle(gradle_path: Path, has_key_props: bool) -> None:
    text = gradle_path.read_text(encoding="utf-8")

    # Set permanent applicationId.
    updated, count = re.subn(
        r'applicationId\s*=?\s*"[^"]+"',
        f'applicationId = "{APP_ID}"',
        text,
        count=1,
    )
    if count == 0:
        raise RuntimeError(f"Could not find applicationId in {gradle_path}")
    text = updated

    if not has_key_props:
        print(
            "::warning::Release keystore secrets are not configured yet; "
            "building with temporary debug signing key. Configure "
            "ANDROID_KEYSTORE_BASE64, ANDROID_KEYSTORE_PASSWORD, "
            "ANDROID_KEY_ALIAS, and ANDROID_KEY_PASSWORD in GitHub Secrets "
            "to enable permanent in-place updates."
        )
        gradle_path.write_text(text, encoding="utf-8")
        return

    # Load android/key.properties AFTER plugins {} (right before android {}).
    if "keystoreProperties" not in text:
        loader = (
            "def keystoreProperties = new Properties()\n"
            "def keystorePropertiesFile = rootProject.file('key.properties')\n"
            "if (keystorePropertiesFile.exists()) {\n"
            "    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))\n"
            "}\n\n"
        )
        if re.search(r'^android\s*\{', text, flags=re.MULTILINE):
            text = re.sub(
                r'^(android\s*\{)',
                loader + r'\1',
                text,
                count=1,
                flags=re.MULTILINE,
            )
        else:
            raise RuntimeError(f"Could not find android {{ block in {gradle_path}")

    # Inject release signingConfig inside android { ... } block (idempotent).
    if "signingConfigs {" not in text:
        signing_block = (
            "\n    signingConfigs {\n"
            "        release {\n"
            "            if (keystorePropertiesFile.exists()) {\n"
            "                keyAlias keystoreProperties['keyAlias']\n"
            "                keyPassword keystoreProperties['keyPassword']\n"
            "                storeFile file(keystoreProperties['storeFile'])\n"
            "                storePassword keystoreProperties['storePassword']\n"
            "            }\n"
            "        }\n"
            "    }\n"
        )
        if "buildTypes {" in text:
            text = text.replace("    buildTypes {", signing_block + "\n    buildTypes {", 1)
        else:
            raise RuntimeError(f"Could not find buildTypes block in {gradle_path}")

    # Switch release buildType from debug signingConfig to release.
    text = re.sub(
        r'(buildTypes\s*\{[\s\S]*?release\s*\{[\s\S]*?)signingConfig\s*=?\s*signingConfigs\.debug',
        r'\1signingConfig = signingConfigs.release',
        text,
        count=1,
    )

    gradle_path.write_text(text, encoding="utf-8")
    print(f"Patched Groovy Gradle with release signing: {gradle_path}")


def patch_kts_gradle(gradle_path: Path, has_key_props: bool) -> None:
    text = gradle_path.read_text(encoding="utf-8")

    updated, count = re.subn(
        r'applicationId\s*=\s*"[^"]+"',
        f'applicationId = "{APP_ID}"',
        text,
        count=1,
    )
    if count == 0:
        raise RuntimeError(f"Could not find applicationId in {gradle_path}")
    text = updated

    if not has_key_props:
        print(
            "::warning::Release keystore secrets are not configured yet; "
            "building with temporary debug signing key."
        )
        gradle_path.write_text(text, encoding="utf-8")
        return

    if "keystoreProperties" not in text:
        imports = (
            "import java.util.Properties\n"
            "import java.io.FileInputStream\n\n"
        )
        loader = (
            "val keystoreProperties = Properties()\n"
            "val keystorePropertiesFile = rootProject.file(\"key.properties\")\n"
            "if (keystorePropertiesFile.exists()) {\n"
            "    keystoreProperties.load(FileInputStream(keystorePropertiesFile))\n"
            "}\n\n"
        )
        text = imports + text
        if re.search(r'^android\s*\{', text, flags=re.MULTILINE):
            text = re.sub(
                r'^(android\s*\{)',
                loader + r'\1',
                text,
                count=1,
                flags=re.MULTILINE,
            )
        else:
            raise RuntimeError(f"Could not find android {{ block in {gradle_path}")

    if "signingConfigs {" not in text:
        signing_block = (
            "\n    signingConfigs {\n"
            "        create(\"release\") {\n"
            "            if (keystorePropertiesFile.exists()) {\n"
            "                keyAlias = keystoreProperties.getProperty(\"keyAlias\")\n"
            "                keyPassword = keystoreProperties.getProperty(\"keyPassword\")\n"
            "                storeFile = file(keystoreProperties.getProperty(\"storeFile\"))\n"
            "                storePassword = keystoreProperties.getProperty(\"storePassword\")\n"
            "            }\n"
            "        }\n"
            "    }\n"
        )
        if "buildTypes {" in text:
            text = text.replace("    buildTypes {", signing_block + "\n    buildTypes {", 1)
        else:
            raise RuntimeError(f"Could not find buildTypes block in {gradle_path}")

    text = re.sub(
        r'(buildTypes\s*\{[\s\S]*?release\s*\{[\s\S]*?)signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)',
        r'\1signingConfig = signingConfigs.getByName("release")',
        text,
        count=1,
    )

    gradle_path.write_text(text, encoding="utf-8")
    print(f"Patched Kotlin Gradle with release signing: {gradle_path}")


def main() -> int:
    manifest_path = ROOT / "app" / "src" / "main" / "AndroidManifest.xml"
    groovy_gradle = ROOT / "app" / "build.gradle"
    kts_gradle = ROOT / "app" / "build.gradle.kts"
    key_props = ROOT / "key.properties"

    if not manifest_path.exists():
        print(f"Error: {manifest_path} not found", file=sys.stderr)
        return 1

    patch_manifest(manifest_path)

    has_key_props = key_props.exists()
    if groovy_gradle.exists():
        patch_groovy_gradle(groovy_gradle, has_key_props)
    elif kts_gradle.exists():
        patch_kts_gradle(kts_gradle, has_key_props)
    else:
        print(f"Error: neither {groovy_gradle} nor {kts_gradle} found", file=sys.stderr)
        return 1

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
