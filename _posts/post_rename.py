"""将 post md 重命名为 2024-02-14-"""

import os


def rename_md_files(post_dir: str):
    flag = 0
    for dirpath, _, filenames in os.walk(post_dir):
        for file in filenames:
            if file.endswith(".md") and not file[0].isdigit():
                old_path = os.path.join(dirpath, file)
                new_fn = "2024-02-14-" + file
                new_path = os.path.join(dirpath, new_fn)

                os.rename(old_path, new_path)

                flag += 1

    if flag:
        print(f"Total {flag} post mds renamed!")
    else:
        print(f"No post mds need renamed!")


post_dir = os.getcwd()
rename_md_files(post_dir=post_dir)

print(f"\nWork done!")
