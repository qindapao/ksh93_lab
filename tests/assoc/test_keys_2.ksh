#!/usr/bin/env ksh

source ../../src/libs/common.ksh
source ../../src/libs/assoc.ksh
source ../libs/common.ksh

function assert_roundtrip {
    typeset label=$1 src=$2 dst=$3
    typeset src_text dst_text
    src_text=${ print -v "$src"; }
    dst_text=${ print -v "$dst"; }
    if [[ "$src_text" != "$dst_text" ]] ; then
        print -u2 "FAIL: $label: serialized value differs from primitive"
        return 1
    fi
    return 0
}

function test_1 {
    echo '============ test with special key:`][`  compound with assoc ======='
    typeset -A test_db

    typeset -C test_db['][']=()

    test_db[']['].lev1=1

    typeset out1
    typeset test_db_serialization
    test_db_serialization=${ typeset -p test_db ;}
    eval -- "${test_db_serialization/test_db/out1}" || {
        print -u2 "FAIL: test_1: eval failed"
        return 1
    }

    echo "primitive"
    print -v test_db
    echo "serialized and then deserialized"
    print -v out1

    assert_roundtrip "test_1" test_db out1 || return 1
    if [[ "${out1[']['].lev1}" != "1" ]] ; then
        print -u2 "FAIL: test_1: out1[']['].lev1 is not 1"
        return 1
    fi
    print "test_1 pass."
    return 0
}

function test_2 {
    echo '============ test with special key:`][`  only assoc ======='
    typeset -A test_db2
    typeset -A test_db2['[]']=()

    typeset -A test_db2['[]']['][']=()
    test_db2['[]'][']['][key1]=1

    typeset out2
    typeset test_db2_serialization
    test_db2_serialization=${ typeset -p test_db2 ;}
    eval -- "${test_db2_serialization/test_db2/out2}" || {
        print -u2 "FAIL: test_2: eval failed"
        return 1
    }


    echo "primitive"
    print -v test_db2
    echo "serialized and then deserialized"
    print -v out2

    assert_roundtrip "test_2" test_db2 out2 || return 1
    if [[ "${out2['[]'][']['][key1]}" != "1" ]] ; then
        print -u2 "FAIL: test_2: nested out2 key1 is not 1"
        return 1
    fi
    print "test_2 pass."
    return 0
}

function test_3 {
    echo '============ test with special key:`]\[` compound with assoc ======='
    typeset -C test_db
    typeset -C test_db.lev1
    typeset -C test_db.lev1.lev2
    typeset -A test_db.lev1.lev2.lev3
    typeset -A test_db.lev1.lev2.lev3[']\/@[[!\[]]']=()
    typeset -C test_db.lev1.lev2.lev3[']\/@[[!\[]]'][']\[']=()
    nameref ref=test_db.lev1.lev2.lev3['\]\\/@\[\[!\\\[\]\]']['\]\\\[']
    ref.key1=2
    ref.key2=3


    typeset out3
    typeset test_db_serialization
    test_db_serialization=${ typeset -p test_db ;}
    eval -- "${test_db_serialization/test_db/out3}" || {
        print -u2 "FAIL: test_3: eval failed"
        return 1
    }


    echo "primitive"
    print -v test_db
    echo "serialized and then deserialized"
    print -v out3

    assert_roundtrip "test_3" test_db out3 || return 1
    if [[ "${out3.lev1.lev2.lev3[']\/@[[!\[]]'][']\['].key1}" != "2" ]] ; then
        print -u2 "FAIL: test_3: nested key1 is not 2"
        return 1
    fi
    if [[ "${out3.lev1.lev2.lev3[']\/@[[!\[]]'][']\['].key2}" != "3" ]] ; then
        print -u2 "FAIL: test_3: nested key2 is not 3"
        return 1
    fi
    print "test_3 pass."
    return 0
}

test_1 || exit 1
test_2 || exit 1
test_3 || exit 1


exit 0

