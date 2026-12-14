-- used by t_defparms.e

include defparam2.e

export function defparams( integer a = DEFPARAM1, integer b = DEFPARAM2 )
	return a + b
end function

constant DEFPARAM1 = 1

-- ticket 977: defaults that call a routine from another include file
-- with a constant argument
export function defparams_977( integer a = defparam_double( DEFPARAM1 ),
		integer b = defparam_sum( { DEFPARAM1, DEFPARAM2 } ) )
	return { a, b }
end function
