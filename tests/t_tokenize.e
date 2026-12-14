include std/unittest.e

include euphoria/tokenize.e

sequence tokens

tokens = tokenize_string("abc+=10")

test_equal("tok_parse id #1",   T_IDENTIFIER, tokens[1][1][TTYPE])
test_equal("tok_parse +=",      T_PLUSEQ,     tokens[1][2][TTYPE])
test_equal("tok_parse integer", T_NUMBER,     tokens[1][3][TTYPE])

tokens = tokenize_string(`abc = "John"`)
test_equal("tok_parse id #2", T_IDENTIFIER, tokens[1][1][TTYPE])
test_equal("tok_parse =",     T_EQ,         tokens[1][2][TTYPE])
test_equal("tok_parse str",   T_STRING,     tokens[1][3][TTYPE])
test_equal("tok_parse str val", "John",     tokens[1][3][TDATA])

-- ticket:429
tokens = tokenize_string("puts(1, `hello`)")
test_equal("tok_parse `hello` (#429)", "hello", tokens[1][5][TDATA])

-- ticket:430
tokens = tokenize_string("`\\n\nHello`")
test_equal("tok_parse `\\nHello` (#430)", "\\n\nHello", tokens[1][1][TDATA])

-- ticket:431
tokenize:keep_newlines()
tokens = tokenize_string("abc=`\\x44Hello`\n? abc")
test_equal("tok_parse (#431) #1", 7, length(tokens[1]))
test_equal("tok_parse (#431) #2", `\x44Hello`, tokens[1][3][TDATA])
test_equal("tok_parse (#431) #3", T_QPRINT, tokens[1][5][TTYPE])

-- ticket:434
tokenize:string_numbers()
tokens = tokenize_string("integer a = #00A, b = 003")
test_equal("tok_parse (#434) #1", "#00A", tokens[1][4][TDATA])
test_equal("tok_parse (#434) #2", "003", tokens[1][8][TDATA])

-- ticket:435
tokenize:string_numbers()
tokens = tokenize_string("0b010, 0t017, 0d019, 0x01F")
test_equal("tok_parse (#435) #1", "0b010", tokens[1][1][TDATA])
test_equal("tok_parse (#435) #2", "0t017", tokens[1][3][TDATA])
test_equal("tok_parse (#435) #3", "0d019", tokens[1][5][TDATA])
test_equal("tok_parse (#435) #4", "0x01F", tokens[1][7][TDATA])

-- ticket:439
tokenize:string_numbers() 
tokens = tokenize_string("abc = x[1..5]") 
 
test_equal("tok_parse 1..5 #1",   "1", tokens[1][5][TDATA]) 
test_equal("tok_parse 1..5 #2",   "..", tokens[1][6][TDATA]) 
test_equal("tok_parse 1..5 #3",   "5", tokens[1][7][TDATA]) 
 
tokenize:string_numbers() 
tokens = tokenize_string("abc = x[1..$]") 
 
test_equal("tok_parse [1..$] #1",   "$", tokens[1][7][TDATA]) 

-- ticket:440
tokenize:string_numbers(0) 
tokens = tokenize_string("abc = 21 * .001 + 1e-1") 
 
test_equal("tok_parse 1e #1", 21, tokens[1][3][TDATA]) 
test_equal("tok_parse 1e #2", 0.001, tokens[1][5][TDATA]) 
test_equal("tok_parse 1e #3", 1e-1, tokens[1][7][TDATA]) 

tokenize:string_numbers(0)
tokenize:keep_newlines(0)
tokens = tokenize_string("\n\np[1][2..3]")
test_equal("tokenize_string ticket #549, 1", 9, length(tokens[1]))
test_equal("tokenize_string ticket #549, 2", 2, tokens[1][6][TDATA])
test_equal("tokenize_string ticket #549, 3", T_SLICE, tokens[1][7][TTYPE])
test_equal("tokenize_string ticket #549, 4", 3, tokens[1][8][TDATA])

tokenize_string( "'\\" )
test_pass("no infinite loop with a line ending in singlequote-backslash")
tokenize_string( `"\` )
test_pass("no infinite loop with a line ending in singlequote-backslash")

string_numbers( 1 )
{ tokens } = tokenize_string( ".1" )
test_equal( "don't prepend zero to FP numbers", ".1", tokens[1][TDATA] )

-- ticket 902: block comments nest, as they do in the interpreter
keep_comments( 1 )
constant nested = "/* one /* two */ still one */"
{ tokens } = tokenize_string( nested & " x" )
test_equal( "nested block comment is one token #902", 2, length( tokens ) )
test_equal( "nested block comment type #902", T_COMMENT, tokens[1][TTYPE] )
test_equal( "nested block comment text #902", nested, tokens[1][TDATA] )
test_equal( "token after nested block comment #902", "x", tokens[2][TDATA] )

{ tokens } = tokenize_string( "/* a */ x /* b */" )
test_equal( "two separate block comments #902", { T_COMMENT, T_IDENTIFIER, T_COMMENT },
	{ tokens[1][TTYPE], tokens[2][TTYPE], tokens[3][TTYPE] } )

{ tokens } = tokenize_string( "/*/ x */ y" )
test_equal( "/*/ does not close the comment it opens #902", "/*/ x */", tokens[1][TDATA] )

-- a nested comment left open on one line continues on the next
{ tokens } = tokenize_string( "/* one /* two" )
test_equal( "open nested comment: multiline token #902", TF_COMMENT_MULTIPLE, last_multiline_token() )
test_equal( "open nested comment: depth #902", 2, last_multiline_depth() )
{ tokens } = tokenize_string( "two */ still one */ x", , , TF_COMMENT_MULTIPLE, 2 )
test_equal( "resumed nested comment closes at depth 0 #902", "x", tokens[$][TDATA] )
test_equal( "resumed nested comment: no longer open #902", 0, last_multiline_token() )
{ tokens } = tokenize_string( "still open */ x", , , TF_COMMENT_MULTIPLE )
test_equal( "resume without depth closes after one */ #902", "x", tokens[$][TDATA] )
keep_comments( 0 )

test_report()

