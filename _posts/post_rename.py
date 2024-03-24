"""将 post md 重命名为 2024-02-14-"""

import os

post_list = os.listdir(os.getcwd())
# 筛选不是以数字开头的文件
post_list = [post for post in post_list if not post[0].isdigit() and post != "post_rename.py"]

if post_list:
    for post in post_list:
        post_new = "2024-02-14-" + post
        os.rename(post, post_new)
else:
    print("No post file to rename.")
