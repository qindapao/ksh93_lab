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

}

test_1

exit 0

