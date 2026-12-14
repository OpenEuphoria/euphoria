-- used by t_routine_id.e
include std/unittest.e

-- ticket:939 a routine_id() call with a computed name, in an included file,
-- must also see local routines declared after it in that file (translated)
function rid_939_default( sequence name, integer rid = routine_id( name ) )
	return rid
end function

function rid_939_body( sequence name )
	return routine_id( name )
end function

test_not_equal( "ticket:939 computed routine id as default argument in include file", -1,
	rid_939_default( "rid_939_target" ) )
test_not_equal( "ticket:939 computed routine id in include file", -1,
	rid_939_body( "rid_939_target" ) )

function rid_939_target()
	return 939
end function
