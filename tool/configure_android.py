import json
from pathlib import Path


def configure_manifest() -> None:
    manifest = Path("android/app/src/main/AndroidManifest.xml")
    content = manifest.read_text()
    permission = '<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />'
    if permission not in content:
        application_index = content.find("<application")
        if application_index < 0:
            raise SystemExit(f"Could not find <application> in {manifest}")
        line_start = content.rfind("\n", 0, application_index) + 1
        indent = content[line_start:application_index]
        content = (
            content[:line_start]
            + indent
            + permission
            + "\n"
            + content[line_start:]
        )
        manifest.write_text(content)


def configure_gradle() -> None:
    kotlin_file = Path("android/app/build.gradle.kts")
    groovy_file = Path("android/app/build.gradle")
    gradle_file = kotlin_file if kotlin_file.exists() else groovy_file
    if not gradle_file.exists():
        raise SystemExit("Could not find the generated Android app Gradle file")

    content = gradle_file.read_text()
    is_kotlin = gradle_file.suffix == ".kts"
    content = set_compile_sdk(gradle_file, content, is_kotlin)

    setting = (
        "        isCoreLibraryDesugaringEnabled = true\n"
        if is_kotlin
        else "        coreLibraryDesugaringEnabled true\n"
    )
    compile_options = "    compileOptions {\n"
    if setting.strip() not in content:
        if compile_options not in content:
            raise SystemExit(f"Could not find compileOptions in {gradle_file}")
        content = content.replace(
            compile_options,
            compile_options + setting,
            1,
        )

    dependency = (
        '    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")'
        if is_kotlin
        else "    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'"
    )
    has_desugaring_dependency = (
        "coreLibraryDesugaring(" in content
        or "coreLibraryDesugaring '" in content
    )
    if not has_desugaring_dependency:
        if "dependencies {\n" in content:
            content = content.replace(
                "dependencies {\n",
                f"dependencies {{\n{dependency}\n",
                1,
            )
        else:
            content += f"\ndependencies {{\n{dependency}\n}}\n"
    gradle_file.write_text(content)


def set_compile_sdk(gradle_file: Path, content: str, is_kotlin: bool) -> str:
    compile_sdk = (
        ("    compileSdk = flutter.compileSdkVersion\n", "    compileSdk = 36\n")
        if is_kotlin
        else (
            "    compileSdkVersion flutter.compileSdkVersion\n",
            "    compileSdkVersion 36\n",
        )
    )
    if compile_sdk[0] in content:
        return content.replace(*compile_sdk, 1)
    if compile_sdk[1] not in content:
        raise SystemExit(f"Could not find compileSdk setting in {gradle_file}")
    return content


def configure_image_picker_plugin() -> None:
    plugin_file = Path(".flutter-plugins-dependencies")
    if not plugin_file.exists():
        raise SystemExit(f"Could not find generated plugin metadata: {plugin_file}")
    plugins = json.loads(plugin_file.read_text()).get("plugins", {}).get("android", [])
    for plugin in plugins:
        if plugin.get("name") != "image_picker_android":
            continue
        android_directory = Path(plugin["path"]) / "android"
        gradle_file = next(
            (
                path
                for path in (
                    android_directory / "build.gradle.kts",
                    android_directory / "build.gradle",
                )
                if path.exists()
            ),
            None,
        )
        if gradle_file is None:
            raise SystemExit(
                f"Could not find image_picker_android Gradle file in {android_directory}"
            )
        content = gradle_file.read_text()
        content = set_compile_sdk(
            gradle_file,
            content,
            gradle_file.suffix == ".kts",
        )
        if gradle_file.suffix == ".kts":
            lint_block = "    lint {\n"
            lint_setting = (
                '        disable.addAll(setOf("EasterEgg", "StopShip"))\n'
            )
        else:
            lint_block = "    lintOptions {\n"
            lint_setting = "        disable 'EasterEgg', 'StopShip'\n"
        if "EasterEgg" not in content and "StopShip" not in content:
            if lint_block not in content:
                raise SystemExit(
                    f"Could not find lint configuration in {gradle_file}"
                )
            content = content.replace(
                lint_block,
                lint_block + lint_setting,
                1,
            )
        gradle_file.write_text(content)
        return
    raise SystemExit("image_picker_android was not found in generated plugin metadata")


if __name__ == "__main__":
    configure_manifest()
    configure_gradle()
    configure_image_picker_plugin()
