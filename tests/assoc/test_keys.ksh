#!/usr/bin/env ksh

source ../../src/libs/common.ksh
source ../../src/libs/assoc.ksh
source ../libs/common.ksh

function test_1 {
    echo "============ test with special key:][  test_db1 ==================="
    typeset -A test_db1
    typeset -A test_db1['].[]\\\l ev2.[']=([x]=1 [y]=2)
    typeset -A test_db1['a b']=2
    test_db1['].[]\\\l ev2.[']['][ .\\\[]][]']=4
    typeset mx=']['
    typeset -A test_db1['].[]\\\l ev2.[']['][ .\\\[]][]']=([x]=1 [y]=2)

    print -v test_db1

    key1='].[]\\\l ev2.['
    key2='][ .\\\[]][]'

    assoc_unset test_db1[ "$key1" ][ "$key2" ][ x ]
    assoc_unset test_db1[ 'a b' ]

    print -v test_db1

    # Expected: two leaves removed:
    #   top-level 'a b'
    #   key1/key2/x
    # Remaining: key1/x, key1/y, key1/key2/y
    if (( ${#test_db1[@]} != 1 )) ; then
        print -u2 "FAIL: expected 1 top-level key, got ${#test_db1[@]}"
        return 1
    fi
    if [[ -n "${test_db1['a b']+_}" ]] ; then
        print -u2 "FAIL: top-level 'a b' was not removed"
        return 1
    fi
    if [[ -n "${test_db1["$key1"]["$key2"][x]+_}" ]] ; then
        print -u2 "FAIL: key1/key2/x was not removed"
        return 1
    fi
    if [[ -z "${test_db1["$key1"]["$key2"][y]+_}" ]] ; then
        print -u2 "FAIL: key1/key2/y should remain"
        return 1
    fi
    if [[ -z "${test_db1["$key1"][x]+_}" ]] ; then
        print -u2 "FAIL: key1/x should remain"
        return 1
    fi
    print "PASS: test_db1 removed 2 keys, 3 remaining leaves"
}

test_1 || exit 1

exit 0

