import os
import shutil

CWD = os.path.dirname(os.path.abspath(__file__))
SOURCE_DIR = os.path.join(CWD, "src")

ENTRY_POINT = os.path.join(SOURCE_DIR, "main.gsc")
OUTPUT_NAME = "waw-community-patch.gsc"
OUTPUT_PATH = os.path.join(CWD, "build", OUTPUT_NAME)

LOCALAPPDATA = os.environ.get("LOCALAPPDATA") or ""
SCRIPTS_ZOM_DIR = os.path.join(LOCALAPPDATA, "Plutonium-staging", "storage", "t4", "raw", "scripts", "sp", "zom")

def copy_to_pluto():
    os.makedirs(SCRIPTS_ZOM_DIR, exist_ok=True)
    shutil.copyfile(OUTPUT_PATH, os.path.join(SCRIPTS_ZOM_DIR, OUTPUT_NAME))

def compile_source_files(files, output_path):
    os.makedirs(os.path.dirname(output_path), exist_ok=True)

    output = []
    for file in files:
        relative_path = os.path.relpath(file, SOURCE_DIR)

        print(f"Including {relative_path}")

        # exclude entry point from the output header, it looks ugly that way
        if file != ENTRY_POINT:
            output.append(f"\n//\n// {relative_path}\n//\n")

        with open(file, "r", encoding="utf-8") as f:
            output.append(f.read())

        with open(output_path, "w", encoding="utf-8") as f:
            f.write("\n".join(output))

def gather_source_files():
    files = []

    if not os.path.exists(SOURCE_DIR):
        raise FileNotFoundError(f"Source directory '{SOURCE_DIR}' does not exist.")
    
    files.append(ENTRY_POINT) # this must go first, it has the script includes

    for root, _, filenames in os.walk(SOURCE_DIR):
        for filename in filenames:
            if not filename.endswith(".gsc"):
                continue

            path = os.path.join(root, filename)
            if os.path.abspath(path) == os.path.abspath(ENTRY_POINT):
                continue # skip the entry point, it's already added

            files.append(path)

    return files

def main():
    files = gather_source_files()
    compile_source_files(files, OUTPUT_PATH)
    copy_to_pluto()

    print(f"Compiled {OUTPUT_NAME}")

if __name__ == "__main__":
    main()