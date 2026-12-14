"""Generate Minou's prebuilt APK templates from the pinned Godot Android templates."""

import argparse
from pathlib import Path
from struct import pack
from zipfile import ZipFile


def patch_splash_theme(source: Path, output: Path) -> None:
    # API 31+ requires a color for windowSplashScreenBackground. The stock
    # prebuilt theme supplies the adaptive icon bitmap, which the Redmi ignores.
    background_attribute = 0x0101062C
    bitmap_reference = pack("<IHBBI", background_attribute, 8, 0, 1, 0x7F0A0001)
    deep_space = pack("<IHBBI", background_attribute, 8, 0, 0x1C, 0xFF080D19)

    with ZipFile(source) as template:
        resources = template.read("resources.arsc")
        if resources.count(bitmap_reference) != 1:
            raise ValueError(f"Unexpected Android splash theme in {source}")

        with ZipFile(output, "w") as patched:
            for entry in template.infolist():
                contents = (
                    resources.replace(bitmap_reference, deep_space, 1)
                    if entry.filename == "resources.arsc"
                    else template.read(entry)
                )
                patched.writestr(entry, contents)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("godot_template_directory", type=Path)
    args = parser.parse_args()
    output_directory = Path(__file__).resolve().parents[1] / "project" / ".godot"
    output_directory.mkdir(parents=True, exist_ok=True)
    for build in ("debug", "release"):
        patch_splash_theme(
            args.godot_template_directory / f"android_{build}.apk",
            output_directory / f"minou-android-{build}.apk",
        )
