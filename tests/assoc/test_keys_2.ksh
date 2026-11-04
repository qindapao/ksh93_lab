#!/usr/bin/env ksh

source ../../src/libs/common.ksh
source ../../src/libs/assoc.ksh
source ../libs/common.ksh

function test_1 {
    echo '============ test with special key:`][`  compound with assoc ======='
    typeset -A test_db

    typeset -C test_db['][']=()

    test_db[']['].lev1=1

    typeset out1
    typeset test_db_serialization
    test_db_serialization=${ typeset -p test_db ;}
    eval -- "${test_db_serialization/test_db/out1}"

    echo "primitive"
    print -v test_db
    echo "serialized and then deserialized"
    print -v out1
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
    eval -- "${test_db2_serialization/test_db2/out2}"


    echo "primitive"
    print -v test_db2
    echo "serialized and then deserialized"
    print -v out2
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
    eval -- "${test_db_serialization/test_db/out3}"


    echo "primitive"
    print -v test_db
    echo "serialized and then deserialized"
    print -v out3
}

test_1
test_2
test_3


exit 0

