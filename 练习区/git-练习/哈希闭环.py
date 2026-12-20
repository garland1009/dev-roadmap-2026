# -*- coding: utf-8 -*-
"""哈希闭环演示：Git 的每个 ID，都是对象原始字节的 SHA-1。

用法：python 哈希闭环.py
（在 练习区\git-练习 目录下运行，它会自动找到 sandbox）"""
import hashlib
import os
import subprocess
import sys

def git(*args, repo=None):
    return subprocess.check_output(["git", "-C", repo] + list(args))

def object_id(kind, raw):
    """Git 计算对象 ID 的公式： <类型> <字节数>\0<内容> 的 SHA-1"""
    header = ("%s %d\0" % (kind, len(raw))).encode()
    return hashlib.sha1(header + raw).hexdigest()

def main():
    here = os.path.dirname(os.path.abspath(__file__))
    repo = os.path.join(here, "sandbox")
    if not os.path.isdir(os.path.join(repo, ".git")):
        print("找不到 sandbox，请先在 练习区\\git-练习 目录运行 开始练习.ps1")
        return 1

    head = git("rev-parse", "HEAD", repo=repo).decode().strip()
    print("=" * 60)
    print("当前 HEAD 提交 ID :", head)
    print("=" * 60)

    # 1) 提交对象
    raw = git("cat-file", "commit", head, repo=repo)
    print()
    print("[1] 提交对象 commit")
    print("    原始内容（前 3 行）：")
    for line in raw.split(b"\n")[:3]:
        print("      ", line.decode("utf-8", "replace"))
    print("    重新计算的 ID   :", object_id("commit", raw))
    print("    Git 记录的 ID   :", head)
    print("    是否一致        :", object_id("commit", raw) == head)

    # 2) 树对象
    tree_raw = git("cat-file", "tree", head + "^{tree}", repo=repo)
    tree_id = git("rev-parse", head + "^{tree}", repo=repo).decode().strip()
    print()
    print("[2] 树对象 tree（这一版的文件清单）")
    print("    重新计算的 ID   :", object_id("tree", tree_raw))
    print("    Git 记录的 ID   :", tree_id)
    print("    是否一致        :", object_id("tree", tree_raw) == tree_id)

    # 3) blob 对象
    blob_raw = git("cat-file", "blob", head + ":notes.txt", repo=repo)
    blob_id = git("rev-parse", head + ":notes.txt", repo=repo).decode().strip()
    print()
    print("[3] 内容对象 blob（notes.txt 的内容）")
    print("    重新计算的 ID   :", object_id("blob", blob_raw))
    print("    Git 记录的 ID   :", blob_id)
    print("    是否一致        :", object_id("blob", blob_raw) == blob_id)

    # 4) 为什么 Git 说 my-first-commit.txt 是二进制
    path = os.path.join(repo, "my-first-commit.txt")
    if os.path.exists(path):
        with open(path, "rb") as f:
            head_bytes = f.read(4)
        has_bom = head_bytes[:2] == b"\xff\xfe"
        has_nul = b"\x00" in open(path, "rb").read()
        print()
        print("[4] 编码体检：my-first-commit.txt")
        print("    前 4 字节       :", head_bytes.hex(" "))
        print("    UTF-16 BOM      :", has_bom, "(FF FE = PowerShell echo 默认写的 UTF-16LE)")
        print("    含 NUL 字节     :", has_nul, "(Git 看到 NUL 就判定为二进制)")
        print("    结论            : 文件内容没问题，但编码是 UTF-16，所以 Git 说它是二进制。")
        print("    正确写法        : 用 VS Code 建文件，或")
        print("                      [System.IO.File]::WriteAllText('a.txt', '内容')")

    print()
    print("=" * 60)
    print("结论：Git 的所有 ID = 对象原始字节的 SHA-1，算式完全公开。")
    print("      内容变一个字节 -> ID 面目全非 -> 历史无法伪造。")
    print("=" * 60)
    return 0

if __name__ == "__main__":
    sys.exit(main())
