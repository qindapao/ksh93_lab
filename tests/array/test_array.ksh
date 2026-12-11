#!/usr/bin/env ksh

source ../../src/libs/common.ksh
source ../../src/libs/array.ksh
source ../libs/common.ksh

function test_array_sort_dict {

    typeset -a target_arr=( "banana" "apple" "orange" "grape" "cherry" )
    typeset -a spec_arr=("apple" "banana" "cherry" "grape" "orange")

    array_sort_dict target_arr
    if assert_array_equals spec_arr target_arr ; then
        echo "test pass."
    else
        echo "test fail."
    fi

    typeset -A dict1=([$'\t\n ()$[]']=1 )
    typeset -A dict1_spec=([$'\t\n ()$[]']=1 )
    if assert_array_equals dict1 dict1_spec ; then
        echo "test pass."
    else
        echo "test fail."
    fi

}

function test_array_sort_dict_c_locale {
    # C/ASCII order, including punctuation and leading-dash values.
    typeset -a got=( "Z" "a" "!" "0" "_" "[" "~" "A" "z" )
    typeset -a want=( "!" "0" "A" "Z" "[" "_" "a" "z" "~" )
    array_sort_dict got
    assert_array_equals want got "C locale ordering" || return 1

    typeset -a got_dash=( "-b" "--" "a" "" "-a" )
    typeset -a want_dash=( "" "--" "-a" "-b" "a" )
    array_sort_dict got_dash
    assert_array_equals want_dash got_dash "leading dash/empty ordering" || return 1

    print "test pass."
}

function test_array_sort_dict_edges {
    # Whitespace, punctuation and duplicate values under C byte order.
    typeset -a got=( "b" "a" "A" "a b" "a-b" "a_b" "aa" "" " " $'\t' )
    typeset -a want=( "" $'\t' " " "A" "a" "a b" "a-b" "a_b" "aa" "b" )
    array_sort_dict got
    assert_array_equals want got "whitespace/punctuation ordering" || return 1

    # Lexicographic, not numeric: 10 sorts before 2.
    typeset -a nums=( "10" "2" "1" "02" "1" )
    typeset -a nums_want=( "02" "1" "1" "10" "2" )
    array_sort_dict nums
    assert_array_equals nums_want nums "numeric-looking strings" || return 1

    # Empty array must remain empty and not fail.
    typeset -a empty=()
    array_sort_dict empty
    assert_array_equals empty empty "empty array" || return 1

    print "test pass."
}

function test_array_sort_dict_keeps_lc_all {
    typeset -a got=( "b" "a" )
    typeset old_lc_all=${LC_ALL-}
    typeset had_lc_all=${LC_ALL+x}

    export LC_ALL=C.UTF-8
    array_sort_dict got
    typeset after_lc_all=${LC_ALL-}

    if [[ -n "$had_lc_all" ]] ; then
        LC_ALL=$old_lc_all
    else
        unset LC_ALL
    fi

    if [[ "$after_lc_all" != "C.UTF-8" ]] ; then
        print -u2 "FAIL: array_sort_dict changed caller LC_ALL to $after_lc_all"
        return 1
    fi
    if [[ "${got[0]}" != "a" || "${got[1]}" != "b" ]] ; then
        print -u2 "FAIL: array_sort_dict did not sort under local LC_ALL"
        return 1
    fi

    print "test pass."
}

test_array_sort_dict
test_array_sort_dict_c_locale || exit 1
test_array_sort_dict_edges || exit 1
test_array_sort_dict_keeps_lc_all || exit 1

exit 0

