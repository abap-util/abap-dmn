"! <p class="shorttext synchronized">dmn - FEEL expressions and unary tests</p>
"! FEEL, the expression language of DMN, parsed and evaluated. This is
"! S-FEEL - what the cells of a decision table use: literals, names with
"! blanks, paths, arithmetic, comparisons, and / or, not( ), date( ) and
"! the unary tests of an input entry. Every other construct of FEEL
"! yields null and a message of code UNSUPPORTED.
"!
"! An instance collects the messages of every evaluation it runs - an
"! expression that cannot be evaluated gives null and a message, it does
"! not raise.
CLASS zabaputil_cl_util_dmn_feel DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! The codes of the messages
    CONSTANTS:
      BEGIN OF cs_code,
        unsupported      TYPE string VALUE `UNSUPPORTED`,
        parse_error      TYPE string VALUE `PARSE_ERROR`,
        type_error       TYPE string VALUE `TYPE_ERROR`,
        division_by_zero TYPE string VALUE `DIVISION_BY_ZERO`,
        arithmetic_error TYPE string VALUE `ARITHMETIC_ERROR`,
        unknown_name     TYPE string VALUE `UNKNOWN_NAME`,
      END OF cs_code.

    "! the messages of every evaluation so far, in their order
    DATA t_message TYPE zabaputil_cl_util_dmn_model=>ty_t_message READ-ONLY.

    "! An expression evaluated: its value, or null and a message.
    "! @parameter expression | the text of the expression
    "! @parameter scope      | a context: the names the expression sees
    "! @parameter element    | the element the expression belongs to, for the messages
    "! @parameter result     | the value
    METHODS evaluate
      IMPORTING
        expression    TYPE string
        scope         TYPE REF TO zabaputil_cl_util_dmn_value OPTIONAL
        element       TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    "! Unary tests - an input entry of a decision table - applied to a
    "! value: -, a list of tests separated by commas, not( tests ), a
    "! comparison (&lt; 5), an interval ([1..5]), an expression the input
    "! is compared with. In the tests the name ? stands for the input.
    "! @parameter tests   | the text of the unary tests
    "! @parameter input   | the value they are applied to
    "! @parameter scope   | a context: the names the tests see
    "! @parameter element | the element the tests belong to, for the messages
    "! @parameter result  | true, false, or null when they cannot be evaluated
    METHODS test
      IMPORTING
        tests         TYPE string
        input         TYPE REF TO zabaputil_cl_util_dmn_value
        scope         TYPE REF TO zabaputil_cl_util_dmn_value OPTIONAL
        element       TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    "! Adds a message, as the evaluation does - for the classes that use
    "! this one and evaluate around it
    "! @parameter code    | a value of cs_code, or a code of the caller
    "! @parameter element | the element the message is about
    "! @parameter text    | the text
    METHODS add_message
      IMPORTING
        code    TYPE string
        element TYPE string OPTIONAL
        text    TYPE string.

  PRIVATE SECTION.

    TYPES ty_t_index TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    "! A node of the syntax tree
    TYPES:
      BEGIN OF ty_s_node,
        "! literal, name, path, negate, binary, and, or, call, test_compare,
        "! test_interval, test_equal, test_not, tests
        kind    TYPE string,
        "! the operator, the name, the function, the text of a string
        text    TYPE string,
        "! the literal value
        value   TYPE REF TO zabaputil_cl_util_dmn_value,
        t_child TYPE ty_t_index,
      END OF ty_s_node.
    TYPES ty_t_node TYPE STANDARD TABLE OF ty_s_node WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_s_token,
        "! number, string, name, op, end
        kind TYPE string,
        text TYPE string,
        "! the position behind the token
        end  TYPE i,
      END OF ty_s_token.

    DATA mt_node    TYPE ty_t_node.
    DATA mv_text    TYPE string.
    DATA mv_pos     TYPE i.
    DATA mt_name    TYPE string_table.
    DATA mv_element TYPE string.
    "! abap_true while the endpoint of an interval is read: a [ behind it
    "! closes the interval, it is no filter
    DATA mv_endpoint TYPE abap_bool.

    "! The functions of the standard library whose names hold blanks - the
    "! parser has to know them to read get value( ... ) as one name
    CLASS-METHODS functions
      RETURNING
        VALUE(result) TYPE string_table.

    METHODS prepare
      IMPORTING
        text  TYPE string
        scope TYPE REF TO zabaputil_cl_util_dmn_value.

    METHODS collect_names
      IMPORTING
        value TYPE REF TO zabaputil_cl_util_dmn_value
        depth TYPE i.

    METHODS peek
      RETURNING
        VALUE(result) TYPE ty_s_token.

    METHODS next
      RETURNING
        VALUE(result) TYPE ty_s_token.

    METHODS accept
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS expect
      IMPORTING
        text TYPE string.

    METHODS match_name
      IMPORTING
        pos           TYPE i
      RETURNING
        VALUE(result) TYPE i.

    METHODS add_node
      IMPORTING
        kind          TYPE string
        text          TYPE string OPTIONAL
        value         TYPE REF TO zabaputil_cl_util_dmn_value OPTIONAL
        t_child       TYPE ty_t_index OPTIONAL
      RETURNING
        VALUE(result) TYPE i.

    METHODS parse_expression
      RETURNING
        VALUE(result) TYPE i.

    METHODS parse_disjunction
      RETURNING
        VALUE(result) TYPE i.

    METHODS parse_conjunction
      RETURNING
        VALUE(result) TYPE i.

    METHODS parse_comparison
      RETURNING
        VALUE(result) TYPE i.

    METHODS parse_additive
      RETURNING
        VALUE(result) TYPE i.

    METHODS parse_multiplicative
      RETURNING
        VALUE(result) TYPE i.

    METHODS parse_unary
      RETURNING
        VALUE(result) TYPE i.

    METHODS parse_power
      RETURNING
        VALUE(result) TYPE i.

    METHODS parse_postfix
      RETURNING
        VALUE(result) TYPE i.

    METHODS parse_primary
      RETURNING
        VALUE(result) TYPE i.

    METHODS parse_tests
      RETURNING
        VALUE(result) TYPE i.

    METHODS parse_positive_test
      RETURNING
        VALUE(result) TYPE i.

    METHODS unsupported
      IMPORTING
        what TYPE string.

    METHODS eval
      IMPORTING
        node          TYPE i
        scope         TYPE REF TO zabaputil_cl_util_dmn_value
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    METHODS eval_binary
      IMPORTING
        operator      TYPE string
        left          TYPE REF TO zabaputil_cl_util_dmn_value
        right         TYPE REF TO zabaputil_cl_util_dmn_value
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    METHODS eval_call
      IMPORTING
        name          TYPE string
        t_argument    TYPE zabaputil_cl_util_dmn_value=>ty_t_value
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    "! Whether an expression reads the input of the test, the name ?
    METHODS uses_input
      IMPORTING
        node          TYPE i
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS eval_test
      IMPORTING
        node          TYPE i
        input         TYPE REF TO zabaputil_cl_util_dmn_value
        scope         TYPE REF TO zabaputil_cl_util_dmn_value
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    METHODS power
      IMPORTING
        base          TYPE decfloat34
        exponent      TYPE decfloat34
      RETURNING
        VALUE(result) TYPE decfloat34.

    METHODS date_from_text
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    "! The character of a Unicode code point
    CLASS-METHODS code_point
      IMPORTING
        value         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! The value of a text of hex digits, upper case; -1 for a text that is none
    CLASS-METHODS hex_value
      IMPORTING
        hex           TYPE string
      RETURNING
        VALUE(result) TYPE i.

    METHODS char_at
      IMPORTING
        pos           TYPE i
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS is_name_char
      IMPORTING
        char          TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS is_name_start
      IMPORTING
        char          TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS is_digit
      IMPORTING
        char          TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS truth
      IMPORTING
        value         TYPE REF TO zabaputil_cl_util_dmn_value
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS zabaputil_cl_util_dmn_feel IMPLEMENTATION.

  METHOD evaluate.

    DATA(lo_scope) = COND #( WHEN scope IS BOUND THEN scope
                             ELSE zabaputil_cl_util_dmn_value=>context( ) ).
    mv_element = element.
    TRY.
        prepare( text  = expression
                 scope = lo_scope ).
        DATA(lv_root) = parse_expression( ).
        IF peek( )-kind <> `end`.
          RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
            EXPORTING
              val = |{ cs_code-parse_error } - unexpected { peek( )-text } at { mv_pos + 1 }|.
        ENDIF.
        result = eval( node  = lv_root
                       scope = lo_scope ).
      CATCH zabaputil_cx_util_dmn_error INTO DATA(lx_error).
        DATA(lv_text) = lx_error->get_text( ).
        add_message( code    = substring_before( val = lv_text
                                                 sub = ` - ` )
                     element = element
                     text    = |{ substring_after( val = lv_text
                                                   sub = ` - ` ) }: { expression }| ).
        result = zabaputil_cl_util_dmn_value=>null( ).
    ENDTRY.

  ENDMETHOD.

  METHOD test.

    DATA(lo_scope) = COND #( WHEN scope IS BOUND THEN scope
                             ELSE zabaputil_cl_util_dmn_value=>context( ) ).
    DATA(lo_input) = COND #( WHEN input IS BOUND THEN input
                             ELSE zabaputil_cl_util_dmn_value=>null( ) ).
    mv_element = element.

    " - matches anything, an empty entry as well; line breaks and tabs
    " around it do not count
    DATA(lv_tests) = condense( val = tests
                               del = | \t\n\r| ).
    IF lv_tests IS INITIAL OR lv_tests = `-`.
      result = zabaputil_cl_util_dmn_value=>boolean( abap_true ).
      RETURN.
    ENDIF.

    " the input under the name ?
    DATA(lt_entry) = lo_scope->t_entry.
    INSERT VALUE #( name  = `?`
                    value = lo_input ) INTO TABLE lt_entry.
    lo_scope = zabaputil_cl_util_dmn_value=>context( lt_entry ).

    TRY.
        prepare( text  = tests
                 scope = lo_scope ).
        DATA(lv_root) = parse_tests( ).
        IF peek( )-kind <> `end`.
          RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
            EXPORTING
              val = |{ cs_code-parse_error } - unexpected { peek( )-text } at { mv_pos + 1 }|.
        ENDIF.
        result = eval_test( node  = lv_root
                            input = lo_input
                            scope = lo_scope ).
      CATCH zabaputil_cx_util_dmn_error INTO DATA(lx_error).
        DATA(lv_text) = lx_error->get_text( ).
        add_message( code    = substring_before( val = lv_text
                                                 sub = ` - ` )
                     element = element
                     text    = |{ substring_after( val = lv_text
                                                   sub = ` - ` ) }: { tests }| ).
        result = zabaputil_cl_util_dmn_value=>null( ).
    ENDTRY.

  ENDMETHOD.

  METHOD add_message.

    INSERT VALUE #( severity = `E`
                    code     = code
                    element  = element
                    text     = text ) INTO TABLE t_message.

  ENDMETHOD.

  METHOD prepare.

    CLEAR mt_node.
    CLEAR mt_name.
    mv_endpoint = abap_false.
    mv_text = text.
    mv_pos  = 0.
    collect_names( value = scope
                   depth = 0 ).
    INSERT LINES OF functions( ) INTO TABLE mt_name.
    SORT mt_name BY table_line.
    DELETE ADJACENT DUPLICATES FROM mt_name.
    " the longest name first: Order Amount before Order
    DATA(lt_sorted) = VALUE string_table( ).
    WHILE mt_name IS NOT INITIAL.
      DATA(lv_longest) = 1.
      LOOP AT mt_name INTO DATA(lv_name).
        IF strlen( lv_name ) > strlen( mt_name[ lv_longest ] ).
          lv_longest = sy-tabix.
        ENDIF.
      ENDLOOP.
      INSERT mt_name[ lv_longest ] INTO TABLE lt_sorted.
      DELETE mt_name INDEX lv_longest.
    ENDWHILE.
    mt_name = lt_sorted.

  ENDMETHOD.

  METHOD functions.

    result = VALUE #(
      ( `date and time` ) ( `years and months duration` ) ( `string length` ) ( `upper case` )
      ( `lower case` ) ( `substring before` ) ( `substring after` ) ( `starts with` ) ( `ends with` )
      ( `string join` ) ( `list contains` ) ( `insert before` ) ( `index of` ) ( `distinct values` )
      ( `list replace` ) ( `round up` ) ( `round down` ) ( `round half up` ) ( `round half down` )
      ( `day of year` ) ( `day of week` ) ( `month of year` ) ( `week of year` ) ( `get value` )
      ( `get entries` ) ( `context put` ) ( `context merge` ) ( `met by` ) ( `overlaps before` )
      ( `overlaps after` ) ( `finished by` ) ( `started by` ) ( `is defined` ) ).

  ENDMETHOD.

  METHOD collect_names.

    " the names the scope holds, and the names of the entries of its
    " contexts - a path (Applicant.Monthly Income) needs them as well
    IF value IS NOT BOUND OR depth > 5.
      RETURN.
    ENDIF.
    CASE value->kind.
      WHEN zabaputil_cl_util_dmn_value=>cs_kind-context.
        LOOP AT value->t_entry INTO DATA(ls_entry).
          IF ls_entry-name CA ` `.
            INSERT ls_entry-name INTO TABLE mt_name.
          ENDIF.
          collect_names( value = ls_entry-value
                         depth = depth + 1 ).
        ENDLOOP.
      WHEN zabaputil_cl_util_dmn_value=>cs_kind-list.
        LOOP AT value->t_item INTO DATA(lo_item).
          collect_names( value = lo_item
                         depth = depth + 1 ).
        ENDLOOP.
    ENDCASE.

  ENDMETHOD.

  METHOD code_point.

    " the code point written as UTF-8, its bytes read as text
    DATA lv_hex  TYPE string.
    DATA lv_byte TYPE x LENGTH 1.

    DATA(lv_value) = value.

    IF lv_value < 128.
      lv_byte = lv_value.
      lv_hex = |{ lv_byte }|.
    ELSEIF lv_value < 2048.
      lv_byte = 192 + lv_value DIV 64.
      lv_hex = |{ lv_byte }|.
      lv_byte = 128 + lv_value MOD 64.
      lv_hex = |{ lv_hex }{ lv_byte }|.
    ELSEIF lv_value < 65536.
      lv_byte = 224 + lv_value DIV 4096.
      lv_hex = |{ lv_byte }|.
      lv_byte = 128 + ( lv_value DIV 64 ) MOD 64.
      lv_hex = |{ lv_hex }{ lv_byte }|.
      lv_byte = 128 + lv_value MOD 64.
      lv_hex = |{ lv_hex }{ lv_byte }|.
    ELSE.
      lv_byte = 240 + lv_value DIV 262144.
      lv_hex = |{ lv_byte }|.
      lv_byte = 128 + ( lv_value DIV 4096 ) MOD 64.
      lv_hex = |{ lv_hex }{ lv_byte }|.
      lv_byte = 128 + ( lv_value DIV 64 ) MOD 64.
      lv_hex = |{ lv_hex }{ lv_byte }|.
      lv_byte = 128 + lv_value MOD 64.
      lv_hex = |{ lv_hex }{ lv_byte }|.
    ENDIF.

    result = zabaputil_cl_util_dmn_context=>conv_get_string_by_xstring(
                 zabaputil_cl_util_dmn_context=>conv_get_xstring_by_hex( lv_hex ) ).

  ENDMETHOD.

  METHOD hex_value.

    DATA(lv_digits) = hex.
    IF lv_digits IS INITIAL OR lv_digits CN `0123456789ABCDEF`.
      result = -1.
      RETURN.
    ENDIF.
    WHILE strlen( lv_digits ) > 0.
      result = result * 16 + find( val = `0123456789ABCDEF`
                                   sub = lv_digits(1) ).
      lv_digits = substring( val = lv_digits
                             off = 1 ).
    ENDWHILE.

  ENDMETHOD.

  METHOD char_at.

    IF pos >= 0 AND pos < strlen( mv_text ).
      result = mv_text+pos(1).
    ENDIF.

  ENDMETHOD.

  METHOD is_name_char.

    result = xsdbool( char CA `abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_?`
                      OR char > `~` ).

  ENDMETHOD.

  METHOD is_name_start.

    result = xsdbool( is_name_char( char ) = abap_true AND is_digit( char ) = abap_false ).

  ENDMETHOD.

  METHOD is_digit.

    result = xsdbool( char CA `0123456789` AND strlen( char ) = 1 ).

  ENDMETHOD.

  METHOD match_name.

    " the length of the longest name of the scope that starts at pos - a
    " blank of the name matches any run of blanks of the text
    DATA(lv_length) = strlen( mv_text ).
    LOOP AT mt_name INTO DATA(lv_name).
      DATA(lv_i) = 0.
      DATA(lv_j) = pos.
      DATA(lv_ok) = abap_true.
      WHILE lv_i < strlen( lv_name ).
        IF lv_j >= lv_length.
          lv_ok = abap_false.
          EXIT.
        ENDIF.
        DATA(lv_char) = substring( val = lv_name
                                   off = lv_i
                                   len = 1 ).
        IF lv_char = ` `.
          IF char_at( lv_j ) <> ` `.
            lv_ok = abap_false.
            EXIT.
          ENDIF.
          WHILE lv_j < lv_length AND char_at( lv_j ) = ` `.
            lv_j = lv_j + 1.
          ENDWHILE.
        ELSEIF char_at( lv_j ) = lv_char.
          lv_j = lv_j + 1.
        ELSE.
          lv_ok = abap_false.
          EXIT.
        ENDIF.
        lv_i = lv_i + 1.
      ENDWHILE.
      IF lv_ok = abap_true AND ( lv_j >= lv_length OR is_name_char( char_at( lv_j ) ) = abap_false ).
        result = lv_j - pos.
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD peek.

    DATA(lv_length) = strlen( mv_text ).
    DATA(lv_pos) = mv_pos.
    WHILE lv_pos < lv_length AND char_at( lv_pos ) CA | \t\n\r|.
      lv_pos = lv_pos + 1.
    ENDWHILE.
    mv_pos = lv_pos.
    IF lv_pos >= lv_length.
      result = VALUE #( kind = `end`
                        end  = lv_pos ).
      RETURN.
    ENDIF.

    DATA(lv_char) = char_at( lv_pos ).
    DATA(lv_next) = COND string( WHEN lv_pos + 1 < lv_length THEN mv_text+lv_pos(2) ).
    DATA(lv_end) = lv_pos.

    IF is_digit( lv_char ) = abap_true
        OR ( lv_char = `.` AND strlen( lv_next ) = 2 AND is_digit( substring( val = lv_next
                                                                               off = 1 ) ) = abap_true ).
      " a number: digits, a dot only when a digit follows
      WHILE lv_end < lv_length AND is_digit( char_at( lv_end ) ) = abap_true.
        lv_end = lv_end + 1.
      ENDWHILE.
      IF lv_end + 1 < lv_length AND char_at( lv_end ) = `.`.
        DATA(lv_after) = lv_end + 1.
        IF is_digit( char_at( lv_after ) ) = abap_true.
          lv_end = lv_after.
          WHILE lv_end < lv_length AND is_digit( char_at( lv_end ) ) = abap_true.
            lv_end = lv_end + 1.
          ENDWHILE.
        ENDIF.
      ENDIF.
      result = VALUE #( kind = `number`
                        text = substring( val = mv_text
                                          off = lv_pos
                                          len = lv_end - lv_pos )
                        end  = lv_end ).

    ELSEIF lv_char = `"`.
      " a string, with its escapes
      DATA(lv_value) = ``.
      lv_end = lv_pos + 1.
      DO.
        IF lv_end >= lv_length.
          RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
            EXPORTING
              val = |{ cs_code-parse_error } - a string is not closed|.
        ENDIF.
        DATA(lv_c) = char_at( lv_end ).
        IF lv_c = `"`.
          lv_end = lv_end + 1.
          EXIT.
        ELSEIF lv_c = `\` AND lv_end + 1 < lv_length.
          lv_end = lv_end + 1.
          CASE char_at( lv_end ).
            WHEN `n`.
              lv_value = lv_value && |\n|.
            WHEN `t`.
              lv_value = lv_value && |\t|.
            WHEN `r`.
              lv_value = lv_value && |\r|.
            WHEN `"` OR `\` OR `'`.
              lv_value = lv_value && char_at( lv_end ).
            WHEN `u` OR `U`.
              " \u and four hex digits, \U and six
              DATA(lv_digits) = COND i( WHEN char_at( lv_end ) = `u` THEN 4 ELSE 6 ).
              DATA(lv_hex) = to_upper( substring( val = mv_text
                                                  off = lv_end + 1
                                                  len = nmin( val1 = lv_digits
                                                              val2 = lv_length - lv_end - 1 ) ) ).
              IF strlen( lv_hex ) <> lv_digits OR lv_hex CN `0123456789ABCDEF`.
                RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
                  EXPORTING
                    val = |{ cs_code-parse_error } - \\{ char_at( lv_end ) } needs { lv_digits } hex digits|.
              ENDIF.
              DATA(lv_code) = hex_value( lv_hex ).
              lv_end = lv_end + lv_digits.
              " a high surrogate and the low one behind it are one code point
              IF lv_code >= 55296 AND lv_code <= 56319 AND lv_end + 6 < lv_length
                  AND char_at( lv_end + 1 ) = `\` AND to_upper( char_at( lv_end + 2 ) ) = `U`.
                DATA(lv_low) = hex_value( to_upper( substring( val = mv_text
                                                               off = lv_end + 3
                                                               len = 4 ) ) ).
                IF lv_low >= 56320 AND lv_low <= 57343.
                  lv_code = 65536 + ( lv_code - 55296 ) * 1024 + ( lv_low - 56320 ).
                  lv_end = lv_end + 6.
                ENDIF.
              ENDIF.
              lv_value = lv_value && code_point( lv_code ).
            WHEN OTHERS.
              lv_value = lv_value && `\` && char_at( lv_end ).
          ENDCASE.
        ELSE.
          lv_value = lv_value && lv_c.
        ENDIF.
        lv_end = lv_end + 1.
      ENDDO.
      result = VALUE #( kind = `string`
                        text = lv_value
                        end  = lv_end ).

    ELSEIF is_name_start( lv_char ) = abap_true.
      " a name of the scope, with blanks - else one word
      DATA(lv_match) = match_name( lv_pos ).
      IF lv_match > 0.
        lv_end = lv_pos + lv_match.
      ELSE.
        WHILE lv_end < lv_length AND is_name_char( char_at( lv_end ) ) = abap_true.
          lv_end = lv_end + 1.
        ENDWHILE.
      ENDIF.
      result = VALUE #( kind = `name`
                        text = condense( substring( val = mv_text
                                                    off = lv_pos
                                                    len = lv_end - lv_pos ) )
                        end  = lv_end ).

    ELSE.
      " an operator: the two-character ones first
      IF lv_next = `**` OR lv_next = `<=` OR lv_next = `>=` OR lv_next = `!=` OR lv_next = `..`.
        result = VALUE #( kind = `op`
                          text = lv_next
                          end  = lv_pos + 2 ).
      ELSE.
        result = VALUE #( kind = `op`
                          text = lv_char
                          end  = lv_pos + 1 ).
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD next.

    result = peek( ).
    mv_pos = result-end.

  ENDMETHOD.

  METHOD accept.

    DATA(ls_token) = peek( ).
    IF ( ls_token-kind = `op` OR ls_token-kind = `name` ) AND ls_token-text = text.
      mv_pos = ls_token-end.
      result = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD expect.

    IF accept( text ) = abap_false.
      RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
        EXPORTING
          val = |{ cs_code-parse_error } - { text } expected at { mv_pos + 1 }|.
    ENDIF.

  ENDMETHOD.

  METHOD unsupported.

    RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
      EXPORTING
        val = |{ cs_code-unsupported } - { what } is not supported yet|.

  ENDMETHOD.

  METHOD add_node.

    INSERT VALUE #( kind    = kind
                    text    = text
                    value   = value
                    t_child = t_child ) INTO TABLE mt_node.
    result = lines( mt_node ).

  ENDMETHOD.

  METHOD parse_expression.

    DATA(ls_token) = peek( ).
    IF ls_token-kind = `name`.
      CASE ls_token-text.
        WHEN `if` OR `for` OR `some` OR `every` OR `function`.
          unsupported( |{ ls_token-text } ...| ).
      ENDCASE.
    ENDIF.
    result = parse_disjunction( ).

  ENDMETHOD.

  METHOD parse_disjunction.

    result = parse_conjunction( ).
    WHILE accept( `or` ) = abap_true.
      result = add_node( kind    = `or`
                         t_child = VALUE #( ( result ) ( parse_conjunction( ) ) ) ).
    ENDWHILE.

  ENDMETHOD.

  METHOD parse_conjunction.

    result = parse_comparison( ).
    WHILE accept( `and` ) = abap_true.
      result = add_node( kind    = `and`
                         t_child = VALUE #( ( result ) ( parse_comparison( ) ) ) ).
    ENDWHILE.

  ENDMETHOD.

  METHOD parse_comparison.

    result = parse_additive( ).
    DATA(ls_token) = peek( ).
    IF ls_token-kind = `op`.
      CASE ls_token-text.
        WHEN `=` OR `!=` OR `<` OR `<=` OR `>` OR `>=`.
          mv_pos = ls_token-end.
          result = add_node( kind    = `binary`
                             text    = ls_token-text
                             t_child = VALUE #( ( result ) ( parse_additive( ) ) ) ).
      ENDCASE.
    ELSEIF ls_token-kind = `name`.
      CASE ls_token-text.
        WHEN `between` OR `in` OR `instance`.
          unsupported( ls_token-text ).
      ENDCASE.
    ENDIF.

  ENDMETHOD.

  METHOD parse_additive.

    result = parse_multiplicative( ).
    DO.
      DATA(ls_token) = peek( ).
      IF ls_token-kind <> `op` OR ( ls_token-text <> `+` AND ls_token-text <> `-` ).
        EXIT.
      ENDIF.
      mv_pos = ls_token-end.
      result = add_node( kind    = `binary`
                         text    = ls_token-text
                         t_child = VALUE #( ( result ) ( parse_multiplicative( ) ) ) ).
    ENDDO.

  ENDMETHOD.

  METHOD parse_multiplicative.

    result = parse_power( ).
    DO.
      DATA(ls_token) = peek( ).
      IF ls_token-kind <> `op` OR ( ls_token-text <> `*` AND ls_token-text <> `/` ).
        EXIT.
      ENDIF.
      mv_pos = ls_token-end.
      result = add_node( kind    = `binary`
                         text    = ls_token-text
                         t_child = VALUE #( ( result ) ( parse_power( ) ) ) ).
    ENDDO.

  ENDMETHOD.

  METHOD parse_unary.

    " the minus binds tighter than **: -3 ** 2 is 9
    IF accept( `-` ) = abap_true.
      result = add_node( kind    = `negate`
                         t_child = VALUE #( ( parse_unary( ) ) ) ).
    ELSE.
      result = parse_postfix( ).
    ENDIF.

  ENDMETHOD.

  METHOD parse_power.

    " ** is left-associative: 3 ** 4 ** 5 is (3 ** 4) ** 5
    result = parse_unary( ).
    WHILE accept( `**` ) = abap_true.
      result = add_node( kind    = `binary`
                         text    = `**`
                         t_child = VALUE #( ( result ) ( parse_unary( ) ) ) ).
    ENDWHILE.

  ENDMETHOD.

  METHOD parse_postfix.

    result = parse_primary( ).
    DO.
      IF accept( `.` ) = abap_true.
        DATA(ls_token) = next( ).
        IF ls_token-kind <> `name`.
          RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
            EXPORTING
              val = |{ cs_code-parse_error } - a name expected after the dot at { mv_pos + 1 }|.
        ENDIF.
        result = add_node( kind    = `path`
                           text    = ls_token-text
                           t_child = VALUE #( ( result ) ) ).
      ELSEIF peek( )-kind = `op` AND peek( )-text = `[` AND mv_endpoint = abap_false.
        unsupported( `a filter` ).
      ELSE.
        EXIT.
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD parse_primary.

    DATA lt_child TYPE ty_t_index.

    DATA(ls_token) = next( ).
    CASE ls_token-kind.
      WHEN `number`.
        DATA(lv_number) = ls_token-text.
        IF lv_number(1) = `.`.
          lv_number = `0` && lv_number.
        ENDIF.
        result = add_node( kind  = `literal`
                           value = zabaputil_cl_util_dmn_value=>number( CONV decfloat34( lv_number ) ) ).
      WHEN `string`.
        result = add_node( kind  = `literal`
                           value = zabaputil_cl_util_dmn_value=>string( ls_token-text ) ).
      WHEN `name`.
        CASE ls_token-text.
          WHEN `true` OR `false`.
            DATA(lv_true) = xsdbool( ls_token-text = `true` ).
            result = add_node( kind  = `literal`
                               value = zabaputil_cl_util_dmn_value=>boolean( lv_true ) ).
            RETURN.
          WHEN `null`.
            result = add_node( kind  = `literal`
                               value = zabaputil_cl_util_dmn_value=>null( ) ).
            RETURN.
        ENDCASE.
        IF accept( `(` ) = abap_true.
          " a function invocation
          IF accept( `)` ) = abap_false.
            DO.
              INSERT parse_expression( ) INTO TABLE lt_child.
              IF accept( `,` ) = abap_false.
                EXIT.
              ENDIF.
            ENDDO.
            expect( `)` ).
          ENDIF.
          result = add_node( kind    = `call`
                             text    = ls_token-text
                             t_child = lt_child ).
        ELSE.
          result = add_node( kind = `name`
                             text = ls_token-text ).
        ENDIF.
      WHEN `op`.
        CASE ls_token-text.
          WHEN `(`.
            result = parse_expression( ).
            expect( `)` ).
          WHEN `[`.
            unsupported( `a list` ).
          WHEN `{`.
            unsupported( `a context` ).
          WHEN `@`.
            unsupported( `a temporal literal` ).
          WHEN OTHERS.
            RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
              EXPORTING
                val = |{ cs_code-parse_error } - unexpected { ls_token-text } at { ls_token-end - strlen( ls_token-text ) + 1 }|.
        ENDCASE.
      WHEN OTHERS.
        RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
          EXPORTING
            val = |{ cs_code-parse_error } - the expression ends too early|.
    ENDCASE.

  ENDMETHOD.

  METHOD parse_tests.

    DATA lt_child TYPE ty_t_index.

    " not( tests )
    DATA(lv_start) = mv_pos.
    IF accept( `not` ) = abap_true.
      IF accept( `(` ) = abap_true.
        DATA(lv_inner) = parse_tests( ).
        expect( `)` ).
        IF peek( )-kind = `end`.
          result = add_node( kind    = `test_not`
                             t_child = VALUE #( ( lv_inner ) ) ).
          RETURN.
        ENDIF.
      ENDIF.
      " not( ... ) was the start of an expression after all
      mv_pos = lv_start.
    ENDIF.

    DO.
      INSERT parse_positive_test( ) INTO TABLE lt_child.
      IF accept( `,` ) = abap_false.
        EXIT.
      ENDIF.
    ENDDO.
    result = add_node( kind    = `tests`
                       t_child = lt_child ).

  ENDMETHOD.

  METHOD parse_positive_test.

    DATA(ls_token) = peek( ).

    IF ls_token-kind = `op`.
      CASE ls_token-text.
        WHEN `<` OR `<=` OR `>` OR `>=` OR `=` OR `!=`.
          " a comparison with an endpoint
          mv_pos = ls_token-end.
          result = add_node( kind    = `test_compare`
                             text    = ls_token-text
                             t_child = VALUE #( ( parse_additive( ) ) ) ).
          RETURN.
        WHEN `[` OR `(` OR `]`.
          " an interval - or an expression in parentheses
          DATA(lv_start) = mv_pos.
          mv_pos = ls_token-end.
          TRY.
              mv_endpoint = abap_true.
              DATA(lv_low) = parse_additive( ).
              IF accept( `..` ) = abap_true.
                DATA(lv_high) = parse_additive( ).
                mv_endpoint = abap_false.
                DATA(ls_close) = next( ).
                IF ls_close-kind <> `op` OR ( ls_close-text <> `]` AND ls_close-text <> `)` AND ls_close-text <> `[` ).
                  RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
                    EXPORTING
                      val = |{ cs_code-parse_error } - an interval is not closed|.
                ENDIF.
                result = add_node( kind    = `test_interval`
                                   text    = ls_token-text && ls_close-text
                                   t_child = VALUE #( ( lv_low ) ( lv_high ) ) ).
                RETURN.
              ENDIF.
            CATCH zabaputil_cx_util_dmn_error INTO DATA(lx_error).
              mv_endpoint = abap_false.
              IF ls_token-text <> `(`.
                RAISE EXCEPTION lx_error.
              ENDIF.
          ENDTRY.
          mv_endpoint = abap_false.
          IF ls_token-text <> `(`.
            RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
              EXPORTING
                val = |{ cs_code-parse_error } - .. expected in an interval|.
          ENDIF.
          mv_pos = lv_start.
      ENDCASE.
    ENDIF.

    " an expression the input is compared with
    result = add_node( kind    = `test_equal`
                       t_child = VALUE #( ( parse_expression( ) ) ) ).

  ENDMETHOD.

  METHOD eval.

    DATA lt_argument TYPE zabaputil_cl_util_dmn_value=>ty_t_value.

    DATA(ls_node) = mt_node[ node ].
    CASE ls_node-kind.

      WHEN `literal`.
        result = ls_node-value.

      WHEN `name`.
        IF scope->has( ls_node-text ) = abap_false.
          add_message( code    = cs_code-unknown_name
                       element = mv_element
                       text    = |the name { ls_node-text } is not known| ).
          result = zabaputil_cl_util_dmn_value=>null( ).
          RETURN.
        ENDIF.
        result = scope->get( ls_node-text ).

      WHEN `path`.
        DATA(lo_base) = eval( node  = ls_node-t_child[ 1 ]
                              scope = scope ).
        IF lo_base->kind = zabaputil_cl_util_dmn_value=>cs_kind-date.
          unsupported( |the property { ls_node-text } of a date| ).
        ENDIF.
        result = lo_base->get( ls_node-text ).

      WHEN `negate`.
        DATA(lo_operand) = eval( node  = ls_node-t_child[ 1 ]
                                 scope = scope ).
        IF lo_operand->kind = zabaputil_cl_util_dmn_value=>cs_kind-number.
          result = zabaputil_cl_util_dmn_value=>number( 0 - lo_operand->value_number ).
        ELSE.
          IF lo_operand->is_null( ) = abap_false.
            add_message( code    = cs_code-type_error
                         element = mv_element
                         text    = |- of a { lo_operand->kind }| ).
          ENDIF.
          result = zabaputil_cl_util_dmn_value=>null( ).
        ENDIF.

      WHEN `binary`.
        result = eval_binary( operator = ls_node-text
                              left     = eval( node  = ls_node-t_child[ 1 ]
                                               scope = scope )
                              right    = eval( node  = ls_node-t_child[ 2 ]
                                               scope = scope ) ).

      WHEN `and` OR `or`.
        " ternary logic: false wins for and, true for or; else null
        DATA(lv_left) = truth( eval( node  = ls_node-t_child[ 1 ]
                                     scope = scope ) ).
        DATA(lv_right) = truth( eval( node  = ls_node-t_child[ 2 ]
                                      scope = scope ) ).
        DATA(lv_wins) = COND string( WHEN ls_node-kind = `and` THEN `false` ELSE `true` ).
        IF lv_left = lv_wins OR lv_right = lv_wins.
          DATA(lv_bool) = xsdbool( lv_wins = `true` ).
          result = zabaputil_cl_util_dmn_value=>boolean( lv_bool ).
        ELSEIF lv_left = `null` OR lv_right = `null`.
          result = zabaputil_cl_util_dmn_value=>null( ).
        ELSE.
          lv_bool = xsdbool( lv_wins = `false` ).
          result = zabaputil_cl_util_dmn_value=>boolean( lv_bool ).
        ENDIF.

      WHEN `call`.
        LOOP AT ls_node-t_child INTO DATA(lv_child).
          INSERT eval( node  = lv_child
                       scope = scope ) INTO TABLE lt_argument.
        ENDLOOP.
        result = eval_call( name       = ls_node-text
                            t_argument = lt_argument ).

      WHEN OTHERS.
        result = zabaputil_cl_util_dmn_value=>null( ).

    ENDCASE.

  ENDMETHOD.

  METHOD truth.

    IF value->kind = zabaputil_cl_util_dmn_value=>cs_kind-boolean.
      result = COND #( WHEN value->value_boolean = abap_true THEN `true` ELSE `false` ).
    ELSE.
      result = `null`.
    ENDIF.

  ENDMETHOD.

  METHOD eval_binary.

    CASE operator.
      WHEN `=`.
        result = left->equals( right ).
        RETURN.
      WHEN `!=`.
        DATA(lo_equal) = left->equals( right ).
        IF lo_equal->kind = zabaputil_cl_util_dmn_value=>cs_kind-boolean.
          DATA(lv_differs) = xsdbool( lo_equal->value_boolean = abap_false ).
          result = zabaputil_cl_util_dmn_value=>boolean( lv_differs ).
        ELSE.
          result = lo_equal.
        ENDIF.
        RETURN.
      WHEN `<` OR `<=` OR `>` OR `>=`.
        DATA(lv_order) = left->compare( right ).
        IF lv_order = zabaputil_cl_util_dmn_value=>cv_incomparable.
          IF left->is_null( ) = abap_false AND right->is_null( ) = abap_false.
            add_message( code    = cs_code-type_error
                         element = mv_element
                         text    = |{ left->kind } { operator } { right->kind }| ).
          ENDIF.
          result = zabaputil_cl_util_dmn_value=>null( ).
          RETURN.
        ENDIF.
        DATA(lv_holds) = SWITCH abap_bool( operator
                                           WHEN `<`  THEN xsdbool( lv_order < 0 )
                                           WHEN `<=` THEN xsdbool( lv_order <= 0 )
                                           WHEN `>`  THEN xsdbool( lv_order > 0 )
                                           ELSE xsdbool( lv_order >= 0 ) ).
        result = zabaputil_cl_util_dmn_value=>boolean( lv_holds ).
        RETURN.
    ENDCASE.

    " arithmetic: null in, null out
    IF left->is_null( ) = abap_true OR right->is_null( ) = abap_true.
      result = zabaputil_cl_util_dmn_value=>null( ).
      RETURN.
    ENDIF.

    IF operator = `+` AND left->kind = zabaputil_cl_util_dmn_value=>cs_kind-string
                      AND right->kind = zabaputil_cl_util_dmn_value=>cs_kind-string.
      result = zabaputil_cl_util_dmn_value=>string( left->value_string && right->value_string ).
      RETURN.
    ENDIF.

    IF left->kind <> zabaputil_cl_util_dmn_value=>cs_kind-number
        OR right->kind <> zabaputil_cl_util_dmn_value=>cs_kind-number.
      add_message( code    = cs_code-type_error
                   element = mv_element
                   text    = |{ left->kind } { operator } { right->kind }| ).
      result = zabaputil_cl_util_dmn_value=>null( ).
      RETURN.
    ENDIF.

    DATA(lv_left) = left->value_number.
    DATA(lv_right) = right->value_number.
    DATA lv_result TYPE decfloat34.
    TRY.
        CASE operator.
          WHEN `+`.
            lv_result = lv_left + lv_right.
          WHEN `-`.
            lv_result = lv_left - lv_right.
          WHEN `*`.
            lv_result = lv_left * lv_right.
          WHEN `/`.
            IF lv_right = 0.
              add_message( code    = cs_code-division_by_zero
                           element = mv_element
                           text    = |division by zero| ).
              result = zabaputil_cl_util_dmn_value=>null( ).
              RETURN.
            ENDIF.
            lv_result = lv_left / lv_right.
          WHEN `**`.
            lv_result = power( base     = lv_left
                               exponent = lv_right ).
        ENDCASE.
        result = zabaputil_cl_util_dmn_value=>number( lv_result ).
      CATCH cx_sy_arithmetic_error INTO DATA(lx_arithmetic).
        add_message( code    = cs_code-arithmetic_error
                     element = mv_element
                     text    = lx_arithmetic->get_text( ) ).
        result = zabaputil_cl_util_dmn_value=>null( ).
    ENDTRY.

  ENDMETHOD.

  METHOD power.

    " an integral exponent by multiplication - exact in 34 digits; any
    " other through the power of the runtime
    IF frac( exponent ) = 0 AND abs( exponent ) <= 10000.
      result = 1.
      DATA(lv_count) = CONV i( abs( exponent ) ).
      DO lv_count TIMES.
        result = result * base.
      ENDDO.
      IF exponent < 0.
        result = 1 / result.
      ENDIF.
    ELSE.
      result = base ** exponent.
    ENDIF.

  ENDMETHOD.

  METHOD eval_call.

    DATA(lv_count) = lines( t_argument ).
    CASE name.
      WHEN `not`.
        IF lv_count <> 1.
          add_message( code    = cs_code-type_error
                       element = mv_element
                       text    = |not( ) takes one parameter| ).
          result = zabaputil_cl_util_dmn_value=>null( ).
          RETURN.
        ENDIF.
        DATA(lv_truth) = truth( t_argument[ 1 ] ).
        IF lv_truth = `null`.
          result = zabaputil_cl_util_dmn_value=>null( ).
        ELSE.
          DATA(lv_not) = xsdbool( lv_truth = `false` ).
          result = zabaputil_cl_util_dmn_value=>boolean( lv_not ).
        ENDIF.
      WHEN `date`.
        DATA(lo_first) = COND #( WHEN lv_count = 1 THEN t_argument[ 1 ]
                                 ELSE zabaputil_cl_util_dmn_value=>null( ) ).
        IF lo_first->kind = zabaputil_cl_util_dmn_value=>cs_kind-string.
          result = date_from_text( lo_first->value_string ).
        ELSEIF lo_first->kind = zabaputil_cl_util_dmn_value=>cs_kind-date.
          result = lo_first.
        ELSE.
          unsupported( `date( ) with these parameters` ).
        ENDIF.
      WHEN OTHERS.
        unsupported( |the function { name }( )| ).
    ENDCASE.

  ENDMETHOD.

  METHOD date_from_text.

    " YYYY-MM-DD, a date of the calendar
    DATA lv_date TYPE d.
    DATA(lv_text) = condense( text ).
    IF strlen( lv_text ) <> 10 OR lv_text+4(1) <> `-` OR lv_text+7(1) <> `-`
        OR lv_text(4) CN `0123456789` OR lv_text+5(2) CN `0123456789` OR lv_text+8(2) CN `0123456789`.
      add_message( code    = cs_code-type_error
                   element = mv_element
                   text    = |{ text } is no date| ).
      result = zabaputil_cl_util_dmn_value=>null( ).
      RETURN.
    ENDIF.
    DATA(lv_year) = CONV i( lv_text(4) ).
    DATA(lv_month) = CONV i( lv_text+5(2) ).
    DATA(lv_day) = CONV i( lv_text+8(2) ).
    DATA(lv_leap) = xsdbool( ( lv_year MOD 4 = 0 AND lv_year MOD 100 <> 0 ) OR lv_year MOD 400 = 0 ).
    DATA(lv_days) = SWITCH i( lv_month
                              WHEN 2 THEN COND #( WHEN lv_leap = abap_true THEN 29 ELSE 28 )
                              WHEN 4 OR 6 OR 9 OR 11 THEN 30
                              ELSE 31 ).
    IF lv_month < 1 OR lv_month > 12 OR lv_day < 1 OR lv_day > lv_days.
      add_message( code    = cs_code-type_error
                   element = mv_element
                   text    = |{ text } is no date| ).
      result = zabaputil_cl_util_dmn_value=>null( ).
      RETURN.
    ENDIF.
    lv_date = lv_text(4) && lv_text+5(2) && lv_text+8(2).
    result = zabaputil_cl_util_dmn_value=>date( lv_date ).

  ENDMETHOD.

  METHOD uses_input.

    DATA(ls_node) = mt_node[ node ].
    IF ls_node-kind = `name` AND ls_node-text = `?`.
      result = abap_true.
      RETURN.
    ENDIF.
    LOOP AT ls_node-t_child INTO DATA(lv_child).
      IF uses_input( lv_child ) = abap_true.
        result = abap_true.
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD eval_test.

    DATA(ls_node) = mt_node[ node ].
    CASE ls_node-kind.

      WHEN `test_not`.
        DATA(lo_inner) = eval_test( node  = ls_node-t_child[ 1 ]
                                    input = input
                                    scope = scope ).
        IF lo_inner->kind = zabaputil_cl_util_dmn_value=>cs_kind-boolean.
          DATA(lv_not) = xsdbool( lo_inner->value_boolean = abap_false ).
          result = zabaputil_cl_util_dmn_value=>boolean( lv_not ).
        ELSE.
          result = lo_inner.
        ENDIF.

      WHEN `tests`.
        " true when one test is true; null when none is and one is null
        DATA(lv_null) = abap_false.
        LOOP AT ls_node-t_child INTO DATA(lv_child).
          DATA(lo_one) = eval_test( node  = lv_child
                                    input = input
                                    scope = scope ).
          IF lo_one->kind = zabaputil_cl_util_dmn_value=>cs_kind-boolean AND lo_one->value_boolean = abap_true.
            result = lo_one.
            RETURN.
          ELSEIF lo_one->kind <> zabaputil_cl_util_dmn_value=>cs_kind-boolean.
            lv_null = abap_true.
          ENDIF.
        ENDLOOP.
        result = COND #( WHEN lv_null = abap_true THEN zabaputil_cl_util_dmn_value=>null( )
                         ELSE zabaputil_cl_util_dmn_value=>boolean( abap_false ) ).

      WHEN `test_compare`.
        result = eval_binary( operator = ls_node-text
                              left     = input
                              right    = eval( node  = ls_node-t_child[ 1 ]
                                               scope = scope ) ).

      WHEN `test_interval`.
        DATA(lv_open) = substring( val = ls_node-text
                                   len = 1 ).
        DATA(lv_close) = substring( val = ls_node-text
                                    off = 1 ).
        DATA(lo_low) = eval_binary( operator = COND #( WHEN lv_open = `[` THEN `>=` ELSE `>` )
                                    left     = input
                                    right    = eval( node  = ls_node-t_child[ 1 ]
                                                     scope = scope ) ).
        DATA(lo_high) = eval_binary( operator = COND #( WHEN lv_close = `]` THEN `<=` ELSE `<` )
                                     left     = input
                                     right    = eval( node  = ls_node-t_child[ 2 ]
                                                      scope = scope ) ).
        IF truth( lo_low ) = `false` OR truth( lo_high ) = `false`.
          result = zabaputil_cl_util_dmn_value=>boolean( abap_false ).
        ELSEIF truth( lo_low ) = `null` OR truth( lo_high ) = `null`.
          result = zabaputil_cl_util_dmn_value=>null( ).
        ELSE.
          result = zabaputil_cl_util_dmn_value=>boolean( abap_true ).
        ENDIF.

      WHEN `test_equal`.
        DATA(lv_messages) = lines( t_message ).
        DATA(lo_value) = eval( node  = ls_node-t_child[ 1 ]
                               scope = scope ).
        " an expression that cannot be evaluated: no match, even for null
        IF lo_value->is_null( ) = abap_true AND lines( t_message ) > lv_messages.
          result = lo_value.
          RETURN.
        ENDIF.
        " an expression over the input (? > 5, ? = false) answers itself,
        " with null as well; a ? alone is compared as any other value
        DATA(lv_expression) = ls_node-t_child[ 1 ].
        IF ( lo_value->kind = zabaputil_cl_util_dmn_value=>cs_kind-boolean OR lo_value->is_null( ) = abap_true )
            AND mt_node[ lv_expression ]-kind <> `name` AND uses_input( lv_expression ) = abap_true.
          result = lo_value.
          RETURN.
        ENDIF.
        " an expression that is true matches an input that is no boolean
        IF lo_value->kind = zabaputil_cl_util_dmn_value=>cs_kind-boolean
            AND input->kind <> zabaputil_cl_util_dmn_value=>cs_kind-boolean.
          result = lo_value.
          RETURN.
        ENDIF.
        " an expression that gives a list: the input is one of its items
        IF lo_value->kind = zabaputil_cl_util_dmn_value=>cs_kind-list
            AND input->kind <> zabaputil_cl_util_dmn_value=>cs_kind-list.
          LOOP AT lo_value->t_item INTO DATA(lo_item).
            DATA(lo_same) = input->equals( lo_item ).
            IF lo_same->kind = zabaputil_cl_util_dmn_value=>cs_kind-boolean AND lo_same->value_boolean = abap_true.
              result = lo_same.
              RETURN.
            ENDIF.
          ENDLOOP.
          result = zabaputil_cl_util_dmn_value=>boolean( abap_false ).
          RETURN.
        ENDIF.
        result = input->equals( lo_value ).
        IF result->is_null( ) = abap_true.
          " values of different kinds: no match
          result = zabaputil_cl_util_dmn_value=>boolean( abap_false ).
        ENDIF.

      WHEN OTHERS.
        result = zabaputil_cl_util_dmn_value=>null( ).

    ENDCASE.

  ENDMETHOD.

ENDCLASS.
