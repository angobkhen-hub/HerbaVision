r"""
Prints a dataset table like:

    Class        Training  Validation  Test  Total
    ...

Usage (from the backend folder, with the venv active):

    python app/ml/count_split_table.py
    python app/ml/count_split_table.py "C:\Users\user\Downloads\dataset"

The dataset folder must look like this:

    dataset/
        train/<class>/*.jpg
        val/<class>/*.jpg
        test/<class>/*.jpg

It also saves the table as dataset_split_table.csv next to this file.
"""

import csv
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
DEFAULT_DATA = r"C:\Users\user\Downloads\dataset"
IMAGE_EXTS = (".jpg", ".jpeg", ".png", ".webp", ".bmp")

# (column title, folder name) in the order shown in the table
SPLITS = [("Training", "train"), ("Validation", "val"), ("Test", "test")]


def count_images(folder):
    if not os.path.isdir(folder):
        return 0
    return sum(1 for f in os.listdir(folder) if f.lower().endswith(IMAGE_EXTS))


def class_names(root):
    names = set()
    for _title, split in SPLITS:
        split_dir = os.path.join(root, split)
        if os.path.isdir(split_dir):
            for name in os.listdir(split_dir):
                if os.path.isdir(os.path.join(split_dir, name)):
                    names.add(name)
    return sorted(names)


def pretty(name):
    return "Other" if name == "Other_plants" else name.replace("_", " ")


def main():
    root = sys.argv[1] if len(sys.argv) > 1 else DEFAULT_DATA
    if not os.path.isdir(root):
        sys.exit(f"Dataset folder not found: {root}")

    missing = [s for _t, s in SPLITS if not os.path.isdir(os.path.join(root, s))]
    if missing:
        print(f"Note: these split folders were not found and count as 0: {', '.join(missing)}")

    classes = class_names(root)
    if not classes:
        sys.exit(f"No class folders found under {root}\\train, \\val or \\test")

    rows = []
    for cls in classes:
        counts = [count_images(os.path.join(root, split, cls)) for _t, split in SPLITS]
        rows.append([pretty(cls)] + counts + [sum(counts)])

    totals = [sum(r[i] for r in rows) for i in range(1, len(SPLITS) + 2)]
    rows.append(["Total"] + totals)

    header = ["Class"] + [t for t, _s in SPLITS] + ["Total"]
    widths = [max(len(str(r[i])) for r in [header] + rows) for i in range(len(header))]

    def line(cells):
        first = str(cells[0]).ljust(widths[0])
        rest = [str(c).rjust(widths[i + 1]) for i, c in enumerate(cells[1:])]
        return "| " + " | ".join([first] + rest) + " |"

    bar = "+-" + "-+-".join("-" * w for w in widths) + "-+"
    print(bar)
    print(line(header))
    print(bar)
    for r in rows[:-1]:
        print(line(r))
    print(bar)
    print(line(rows[-1]))
    print(bar)

    out = os.path.join(HERE, "dataset_split_table.csv")
    with open(out, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(header)
        w.writerows(rows)
    print(f"\nSaved: {out}")


if __name__ == "__main__":
    main()