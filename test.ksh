#!/usr/bin/env ksh
#
# test.ksh - 运行 tests/ 下所有 test_*.ksh
#
# 用法:
#   ./test.ksh                 用 PATH 里的 ksh 跑全部
#   ./test.ksh -k /path/to/ksh 指定 ksh
#   ./test.ksh -x tests/assoc  排除某个目录（可多次）
#   ./test.ksh -h              帮助
#
# 说明: 每个测试文件在它自己所在的目录里运行，退出码非 0 即失败。

set -o globstar

typeset PROG=${0##*/}
typeset KSH_BIN=${KSH_BIN:-ksh}
typeset -a EXCLUDE=()

function usage {
    print -r -- "用法: $PROG [-k ksh路径] [-x 排除目录] [-h]"
    print -r -- ""
    print -r -- "  -k  指定 ksh 解释器，默认 PATH 里的 ksh"
    print -r -- "  -x  排除目录（相对仓库根，如 tests/assoc），可多次"
    print -r -- "  -h  显示帮助"
}

while getopts "k:x:h" opt; do
    case $opt in
        k) KSH_BIN=$OPTARG ;;
        x) EXCLUDE+=("${OPTARG%/}") ;;
        h) usage; exit 0 ;;
        *) usage >&2; exit 2 ;;
    esac
done

typeset ROOT=$(cd "$(dirname "$0")" && pwd)
cd "$ROOT" || exit 1

# 找出所有测试文件
typeset -a all=(**/test_*.ksh)
if (( ${#all[@]} == 0 )) || [[ ! -f ${all[0]} ]]; then
    print -u2 "没有找到测试文件（tests/**/test_*.ksh）"
    exit 1
fi

# 按 -x 过滤
typeset -a files=()
typeset f x skip
for f in "${all[@]}"; do
    skip=0
    for x in "${EXCLUDE[@]}"; do
        [[ $f == "$x"/* ]] && { skip=1; break; }
    done
    (( skip )) || files+=("$f")
done

print -r -- "ksh     : $KSH_BIN"
print -r -- "version : $("$KSH_BIN" -c 'print -r -- "${.sh.version}"' 2>/dev/null)"
print -r -- "root    : $ROOT"
print -r -- "files   : ${#files[@]}"
print -r -- "start   : $(printf '%(%Y-%m-%d %H:%M:%S)T')"
print -r -- ""

typeset -i pass=0 fail=0
typeset -a failed=()
typeset t_all0=${SECONDS}

for f in "${files[@]}"; do
    typeset dir=${f%/*} base=${f##*/}
    typeset t0=${SECONDS} out rc ms

    out=$( cd "$dir" && "$KSH_BIN" "$base" 2>&1 )
    rc=$?
    ms=$(( (SECONDS - t0) * 1000 ))

    if (( rc == 0 )); then
        printf '[PASS] %-38s %6d ms\n' "$f" "$ms"
        (( pass++ ))
    else
        printf '[FAIL] %-38s %6d ms  exit=%d\n' "$f" "$ms" "$rc"
        (( fail++ ))
        failed+=("$f")

        # 打印失败输出，最多 40 行
        typeset -i n=0
        typeset line
        while IFS= read -r line; do
            (( n++ ))
            if (( n > 40 )); then
                print -r -- "    | ..."
                break
            fi
            printf '    | %s\n' "$line"
        done <<< "$out"
        print -r -- ""
    fi
done

typeset elapsed=$(( SECONDS - t_all0 ))

print -r -- "------------------------------------------------------------"
printf '结果: 通过 %d, 失败 %d, 共 %d, 用时 %.2fs\n' "$pass" "$fail" "${#files[@]}" "$elapsed"

if (( fail )); then
    print -r -- ""
    print -r -- "失败用例（可直接复制重跑）:"
    for f in "${failed[@]}"; do
        printf '  %s\n' "$f"
        # 用子 shell 包起来：跑完自动回到当前目录，不依赖 OLDPWD
        printf '    ( cd %s && %s %s )\n' "${f%/*}" "$KSH_BIN" "${f##*/}"
    done
    exit 1
fi

print -r -- "全部通过。"
exit 0
