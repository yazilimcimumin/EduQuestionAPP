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
    compile_sdk = (
        ("    compileSdk = flutter.compileSdkVersion\n", "    compileSdk = 36\n")
        if is_kotlin
        else (
            "    compileSdkVersion flutter.compileSdkVersion\n",
            "    compileSdkVersion 36\n",
        )
    )
    if compile_sdk[0] not in content and compile_sdk[1] not in content:
        raise SystemExit(f"Could not find compileSdk setting in {gradle_file}")
    content = content.replace(*compile_sdk, 1)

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


if __name__ == "__main__":
    configure_manifest()
    configure_gradle()
