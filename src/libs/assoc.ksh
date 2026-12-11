((_INCLUDED.src_libs_assoc++)) && return 0

#-------------------------------------------------------------------------------

function assoc_unset_key {
    REPLY=
    typeset part=
    typeset -i is_odd_param=1
    for part in "$@" ; do
        if ((is_odd_param)) ; then
            REPLY+=$part
        else
            REPLY+=${part//@(['[]\'])/\\\1}
        fi
        (( is_odd_param^=1 ))
    done
}

#-------------------------------------------------------------------------------

assoc_unset ()
{
    assoc_unset_key "$@"
    unset -v "$REPLY"
}

#-------------------------------------------------------------------------------

return 0

