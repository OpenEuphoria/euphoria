-- used by t_defparms.e

export constant DEFPARAM2  = 2

export function defparam_double( atom x )
	return x * 2
end function

export function defparam_sum( sequence s )
	atom total = 0
	for i = 1 to length( s ) do
		total += s[i]
	end for
	return total
end function
