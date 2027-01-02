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

    TYPES ty_t_index TYPE STANDARD TABLE OF i WITH DEFAULT KEY.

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
    TYPES ty_t_node TYPE STANDARD TABLE OF ty_s_node WITH DEFAULT KEY.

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

    DATA temp19 TYPE REF TO zabaputil_cl_util_dmn_value.
    DATA lo_scope LIKE temp19.
        DATA lv_root TYPE i.
        DATA lx_error TYPE REF TO zabaputil_cx_util_dmn_error.
        DATA lv_text TYPE string.
    IF scope IS BOUND.
      temp19 = scope.
    ELSE.
      temp19 = zabaputil_cl_util_dmn_value=>context( ).
    ENDIF.
    lo_scope = temp19.
    mv_element = element.
    TRY.
        prepare( text  = expression
                 scope = lo_scope ).
        lv_root = parse_expression( ).
        IF peek( )-kind <> `end`.
          RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
            EXPORTING
              val = |{ cs_code-parse_error } - unexpected { peek( )-text } at { mv_pos + 1 }|.
        ENDIF.
        result = eval( node  = lv_root
                       scope = lo_scope ).
      CATCH zabaputil_cx_util_dmn_error INTO lx_error.
        lv_text = lx_error->get_text( ).
        add_message( code    = substring_before( val = lv_text
                                                 sub = ` - ` )
                     element = element
                     text    = |{ substring_after( val = lv_text
                                                   sub = ` - ` ) }: { expression }| ).
        result = zabaputil_cl_util_dmn_value=>null( ).
    ENDTRY.

  ENDMETHOD.

  METHOD test.

    DATA temp20 TYPE REF TO zabaputil_cl_util_dmn_value.
    DATA lo_scope LIKE temp20.
    DATA temp21 TYPE REF TO zabaputil_cl_util_dmn_value.
    DATA lo_input LIKE temp21.
    DATA lv_tests TYPE string.
    DATA lt_entry LIKE lo_scope->t_entry.
    DATA temp22 TYPE zabaputil_cl_util_dmn_value=>ty_s_entry.
        DATA lv_root TYPE i.
        DATA lx_error TYPE REF TO zabaputil_cx_util_dmn_error.
        DATA lv_text TYPE string.
    IF scope IS BOUND.
      temp20 = scope.
    ELSE.
      temp20 = zabaputil_cl_util_dmn_value=>context( ).
    ENDIF.
    lo_scope = temp20.
    IF input IS BOUND.
      temp21 = input.
    ELSE.
      temp21 = zabaputil_cl_util_dmn_value=>null( ).
    ENDIF.
    lo_input = temp21.
    mv_element = element.

    " - matches anything, an empty entry as well; line breaks and tabs
    " around it do not count
    lv_tests = condense( val = tests
                               del = | \t\n\r| ).
    IF lv_tests IS INITIAL OR lv_tests = `-`.
      result = zabaputil_cl_util_dmn_value=>boolean( abap_true ).
      RETURN.
    ENDIF.

    " the input under the name ?
    lt_entry = lo_scope->t_entry.
    CLEAR temp22.
    temp22-name = `?`.
    temp22-value = lo_input.
    INSERT temp22 INTO TABLE lt_entry.
    lo_scope = zabaputil_cl_util_dmn_value=>context( lt_entry ).

    TRY.
        prepare( text  = tests
                 scope = lo_scope ).
        lv_root = parse_tests( ).
        IF peek( )-kind <> `end`.
          RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
            EXPORTING
              val = |{ cs_code-parse_error } - unexpected { peek( )-text } at { mv_pos + 1 }|.
        ENDIF.
        result = eval_test( node  = lv_root
                            input = lo_input
                            scope = lo_scope ).
      CATCH zabaputil_cx_util_dmn_error INTO lx_error.
        lv_text = lx_error->get_text( ).
        add_message( code    = substring_before( val = lv_text
                                                 sub = ` - ` )
                     element = element
                     text    = |{ substring_after( val = lv_text
                                                   sub = ` - ` ) }: { tests }| ).
        result = zabaputil_cl_util_dmn_value=>null( ).
    ENDTRY.

  ENDMETHOD.

  METHOD add_message.

    DATA temp23 TYPE zabaputil_cl_util_dmn_model=>ty_s_message.
    CLEAR temp23.
    temp23-severity = `E`.
    temp23-code = code.
    temp23-element = element.
    temp23-text = text.
    INSERT temp23 INTO TABLE t_message.

  ENDMETHOD.

  METHOD prepare.
    DATA temp24 TYPE string_table.
    DATA lt_sorted LIKE temp24.
      DATA lv_longest TYPE i.
      DATA lv_name LIKE LINE OF mt_name.
        FIELD-SYMBOLS <temp25> LIKE LINE OF mt_name.
        DATA temp26 LIKE sy-tabix.
      FIELD-SYMBOLS <temp27> LIKE LINE OF mt_name.
      DATA temp28 LIKE sy-tabix.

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
    CLEAR temp24.
    lt_sorted = temp24.
    WHILE mt_name IS NOT INITIAL.
      lv_longest = 1.
      LOOP AT mt_name INTO lv_name.
        temp26 = sy-tabix.
        READ TABLE mt_name INDEX lv_longest ASSIGNING <temp25>.
        sy-tabix = temp26.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF strlen( lv_name ) > strlen( <temp25> ).
          lv_longest = sy-tabix.
        ENDIF.
      ENDLOOP.
      temp28 = sy-tabix.
      READ TABLE mt_name INDEX lv_longest ASSIGNING <temp27>.
      sy-tabix = temp28.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      INSERT <temp27> INTO TABLE lt_sorted.
      DELETE mt_name INDEX lv_longest.
    ENDWHILE.
    mt_name = lt_sorted.

  ENDMETHOD.

  METHOD functions.

    DATA temp29 TYPE string_table.
    CLEAR temp29.
    INSERT `date and time` INTO TABLE temp29.
    INSERT `years and months duration` INTO TABLE temp29.
    INSERT `string length` INTO TABLE temp29.
    INSERT `upper case` INTO TABLE temp29.
    INSERT `lower case` INTO TABLE temp29.
    INSERT `substring before` INTO TABLE temp29.
    INSERT `substring after` INTO TABLE temp29.
    INSERT `starts with` INTO TABLE temp29.
    INSERT `ends with` INTO TABLE temp29.
    INSERT `string join` INTO TABLE temp29.
    INSERT `list contains` INTO TABLE temp29.
    INSERT `insert before` INTO TABLE temp29.
    INSERT `index of` INTO TABLE temp29.
    INSERT `distinct values` INTO TABLE temp29.
    INSERT `list replace` INTO TABLE temp29.
    INSERT `round up` INTO TABLE temp29.
    INSERT `round down` INTO TABLE temp29.
    INSERT `round half up` INTO TABLE temp29.
    INSERT `round half down` INTO TABLE temp29.
    INSERT `day of year` INTO TABLE temp29.
    INSERT `day of week` INTO TABLE temp29.
    INSERT `month of year` INTO TABLE temp29.
    INSERT `week of year` INTO TABLE temp29.
    INSERT `get value` INTO TABLE temp29.
    INSERT `get entries` INTO TABLE temp29.
    INSERT `context put` INTO TABLE temp29.
    INSERT `context merge` INTO TABLE temp29.
    INSERT `met by` INTO TABLE temp29.
    INSERT `overlaps before` INTO TABLE temp29.
    INSERT `overlaps after` INTO TABLE temp29.
    INSERT `finished by` INTO TABLE temp29.
    INSERT `started by` INTO TABLE temp29.
    INSERT `is defined` INTO TABLE temp29.
    result = temp29.

  ENDMETHOD.

  METHOD collect_names.
        DATA ls_entry LIKE LINE OF value->t_entry.
        DATA lo_item LIKE LINE OF value->t_item.

    " the names the scope holds, and the names of the entries of its
    " contexts - a path (Applicant.Monthly Income) needs them as well
    IF value IS NOT BOUND OR depth > 5.
      RETURN.
    ENDIF.
    CASE value->kind.
      WHEN zabaputil_cl_util_dmn_value=>cs_kind-context.
        LOOP AT value->t_entry INTO ls_entry.
          IF ls_entry-name CA ` `.
            INSERT ls_entry-name INTO TABLE mt_name.
          ENDIF.
          collect_names( value = ls_entry-value
                         depth = depth + 1 ).
        ENDLOOP.
      WHEN zabaputil_cl_util_dmn_value=>cs_kind-list.
        LOOP AT value->t_item INTO lo_item.
          collect_names( value = lo_item
                         depth = depth + 1 ).
        ENDLOOP.
    ENDCASE.

  ENDMETHOD.

  METHOD code_point.

    " the code point written as UTF-8, its bytes read as text
    DATA lv_hex  TYPE string.
    DATA lv_byte TYPE x LENGTH 1.

    DATA lv_value LIKE value.
    lv_value = value.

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

    DATA lv_digits LIKE hex.
    lv_digits = hex.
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

    DATA temp1 TYPE xsdboolean.
    temp1 = boolc( char CA `abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_?`
OR char > `~` ).
    result = temp1.

  ENDMETHOD.

  METHOD is_name_start.

    DATA temp2 TYPE xsdboolean.
    temp2 = boolc( is_name_char( char ) = abap_true AND is_digit( char ) = abap_false ).
    result = temp2.

  ENDMETHOD.

  METHOD is_digit.

    DATA temp3 TYPE xsdboolean.
    temp3 = boolc( char CA `0123456789` AND strlen( char ) = 1 ).
    result = temp3.

  ENDMETHOD.

  METHOD match_name.

    " the length of the longest name of the scope that starts at pos - a
    " blank of the name matches any run of blanks of the text
    DATA lv_length TYPE i.
    DATA lv_name LIKE LINE OF mt_name.
      DATA lv_i TYPE i.
      DATA lv_j LIKE pos.
      DATA lv_ok LIKE abap_true.
        DATA lv_char TYPE string.
    lv_length = strlen( mv_text ).
    LOOP AT mt_name INTO lv_name.
      lv_i = 0.
      lv_j = pos.
      lv_ok = abap_true.
      WHILE lv_i < strlen( lv_name ).
        IF lv_j >= lv_length.
          lv_ok = abap_false.
          EXIT.
        ENDIF.
        lv_char = substring( val = lv_name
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

    DATA lv_length TYPE i.
    DATA lv_pos LIKE mv_pos.
    DATA lv_char TYPE string.
    DATA temp31 TYPE string.
    DATA lv_next LIKE temp31.
    DATA lv_end LIKE lv_pos.
        DATA lv_after TYPE i.
      DATA lv_value TYPE string.
        DATA lv_c TYPE string.
              DATA temp32 TYPE i.
              DATA lv_digits LIKE temp32.
              DATA lv_hex TYPE string.
              DATA lv_code TYPE i.
                DATA lv_low TYPE i.
      DATA lv_match TYPE i.
    lv_length = strlen( mv_text ).
    lv_pos = mv_pos.
    WHILE lv_pos < lv_length AND char_at( lv_pos ) CA | \t\n\r|.
      lv_pos = lv_pos + 1.
    ENDWHILE.
    mv_pos = lv_pos.
    IF lv_pos >= lv_length.
      CLEAR result.
      result-kind = `end`.
      result-end = lv_pos.
      RETURN.
    ENDIF.

    lv_char = char_at( lv_pos ).
    IF lv_pos + 1 < lv_length.
      temp31 = mv_text+lv_pos(2).
    ELSE.
      CLEAR temp31.
    ENDIF.
    lv_next = temp31.
    lv_end = lv_pos.

    IF is_digit( lv_char ) = abap_true
        OR ( lv_char = `.` AND strlen( lv_next ) = 2 AND is_digit( substring( val = lv_next
                                                                               off = 1 ) ) = abap_true ).
      " a number: digits, a dot only when a digit follows
      WHILE lv_end < lv_length AND is_digit( char_at( lv_end ) ) = abap_true.
        lv_end = lv_end + 1.
      ENDWHILE.
      IF lv_end + 1 < lv_length AND char_at( lv_end ) = `.`.
        lv_after = lv_end + 1.
        IF is_digit( char_at( lv_after ) ) = abap_true.
          lv_end = lv_after.
          WHILE lv_end < lv_length AND is_digit( char_at( lv_end ) ) = abap_true.
            lv_end = lv_end + 1.
          ENDWHILE.
        ENDIF.
      ENDIF.
      CLEAR result.
      result-kind = `number`.
      result-text = substring( val = mv_text
off = lv_pos
len = lv_end - lv_pos ).
      result-end = lv_end.

    ELSEIF lv_char = `"`.
      " a string, with its escapes
      lv_value = ``.
      lv_end = lv_pos + 1.
      DO.
        IF lv_end >= lv_length.
          RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
            EXPORTING
              val = |{ cs_code-parse_error } - a string is not closed|.
        ENDIF.
        lv_c = char_at( lv_end ).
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
              IF char_at( lv_end ) = `u`.
                temp32 = 4.
              ELSE.
                temp32 = 6.
              ENDIF.
              lv_digits = temp32.
              lv_hex = to_upper( substring( val = mv_text
                                                  off = lv_end + 1
                                                  len = nmin( val1 = lv_digits
                                                              val2 = lv_length - lv_end - 1 ) ) ).
              IF strlen( lv_hex ) <> lv_digits OR lv_hex CN `0123456789ABCDEF`.
                RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
                  EXPORTING
                    val = |{ cs_code-parse_error } - \\{ char_at( lv_end ) } needs { lv_digits } hex digits|.
              ENDIF.
              lv_code = hex_value( lv_hex ).
              lv_end = lv_end + lv_digits.
              " a high surrogate and the low one behind it are one code point
              IF lv_code >= 55296 AND lv_code <= 56319 AND lv_end + 6 < lv_length
                  AND char_at( lv_end + 1 ) = `\` AND to_upper( char_at( lv_end + 2 ) ) = `U`.
                lv_low = hex_value( to_upper( substring( val = mv_text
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
      CLEAR result.
      result-kind = `string`.
      result-text = lv_value.
      result-end = lv_end.

    ELSEIF is_name_start( lv_char ) = abap_true.
      " a name of the scope, with blanks - else one word
      lv_match = match_name( lv_pos ).
      IF lv_match > 0.
        lv_end = lv_pos + lv_match.
      ELSE.
        WHILE lv_end < lv_length AND is_name_char( char_at( lv_end ) ) = abap_true.
          lv_end = lv_end + 1.
        ENDWHILE.
      ENDIF.
      CLEAR result.
      result-kind = `name`.
      result-text = condense( substring( val = mv_text
off = lv_pos
len = lv_end - lv_pos ) ).
      result-end = lv_end.

    ELSE.
      " an operator: the two-character ones first
      IF lv_next = `**` OR lv_next = `<=` OR lv_next = `>=` OR lv_next = `!=` OR lv_next = `..`.
        CLEAR result.
        result-kind = `op`.
        result-text = lv_next.
        result-end = lv_pos + 2.
      ELSE.
        CLEAR result.
        result-kind = `op`.
        result-text = lv_char.
        result-end = lv_pos + 1.
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD next.

    result = peek( ).
    mv_pos = result-end.

  ENDMETHOD.

  METHOD accept.

    DATA ls_token TYPE zabaputil_cl_util_dmn_feel=>ty_s_token.
    ls_token = peek( ).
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

    DATA temp33 TYPE zabaputil_cl_util_dmn_feel=>ty_s_node.
    CLEAR temp33.
    temp33-kind = kind.
    temp33-text = text.
    temp33-value = value.
    temp33-t_child = t_child.
    INSERT temp33 INTO TABLE mt_node.
    result = lines( mt_node ).

  ENDMETHOD.

  METHOD parse_expression.

    DATA ls_token TYPE zabaputil_cl_util_dmn_feel=>ty_s_token.
    ls_token = peek( ).
    IF ls_token-kind = `name`.
      CASE ls_token-text.
        WHEN `if` OR `for` OR `some` OR `every` OR `function`.
          unsupported( |{ ls_token-text } ...| ).
      ENDCASE.
    ENDIF.
    result = parse_disjunction( ).

  ENDMETHOD.

  METHOD parse_disjunction.
      DATA temp34 TYPE zabaputil_cl_util_dmn_feel=>ty_t_index.

    result = parse_conjunction( ).
    WHILE accept( `or` ) = abap_true.
      CLEAR temp34.
      INSERT result INTO TABLE temp34.
      INSERT parse_conjunction( ) INTO TABLE temp34.
      result = add_node( kind    = `or`
                         t_child = temp34 ).
    ENDWHILE.

  ENDMETHOD.

  METHOD parse_conjunction.
      DATA temp36 TYPE zabaputil_cl_util_dmn_feel=>ty_t_index.

    result = parse_comparison( ).
    WHILE accept( `and` ) = abap_true.
      CLEAR temp36.
      INSERT result INTO TABLE temp36.
      INSERT parse_comparison( ) INTO TABLE temp36.
      result = add_node( kind    = `and`
                         t_child = temp36 ).
    ENDWHILE.

  ENDMETHOD.

  METHOD parse_comparison.
    DATA ls_token TYPE zabaputil_cl_util_dmn_feel=>ty_s_token.
          DATA temp38 TYPE zabaputil_cl_util_dmn_feel=>ty_t_index.

    result = parse_additive( ).
    ls_token = peek( ).
    IF ls_token-kind = `op`.
      CASE ls_token-text.
        WHEN `=` OR `!=` OR `<` OR `<=` OR `>` OR `>=`.
          mv_pos = ls_token-end.
          CLEAR temp38.
          INSERT result INTO TABLE temp38.
          INSERT parse_additive( ) INTO TABLE temp38.
          result = add_node( kind    = `binary`
                             text    = ls_token-text
                             t_child = temp38 ).
      ENDCASE.
    ELSEIF ls_token-kind = `name`.
      CASE ls_token-text.
        WHEN `between` OR `in` OR `instance`.
          unsupported( ls_token-text ).
      ENDCASE.
    ENDIF.

  ENDMETHOD.

  METHOD parse_additive.
      DATA ls_token TYPE zabaputil_cl_util_dmn_feel=>ty_s_token.
      DATA temp40 TYPE zabaputil_cl_util_dmn_feel=>ty_t_index.

    result = parse_multiplicative( ).
    DO.
      ls_token = peek( ).
      IF ls_token-kind <> `op` OR ( ls_token-text <> `+` AND ls_token-text <> `-` ).
        EXIT.
      ENDIF.
      mv_pos = ls_token-end.
      CLEAR temp40.
      INSERT result INTO TABLE temp40.
      INSERT parse_multiplicative( ) INTO TABLE temp40.
      result = add_node( kind    = `binary`
                         text    = ls_token-text
                         t_child = temp40 ).
    ENDDO.

  ENDMETHOD.

  METHOD parse_multiplicative.
      DATA ls_token TYPE zabaputil_cl_util_dmn_feel=>ty_s_token.
      DATA temp42 TYPE zabaputil_cl_util_dmn_feel=>ty_t_index.

    result = parse_power( ).
    DO.
      ls_token = peek( ).
      IF ls_token-kind <> `op` OR ( ls_token-text <> `*` AND ls_token-text <> `/` ).
        EXIT.
      ENDIF.
      mv_pos = ls_token-end.
      CLEAR temp42.
      INSERT result INTO TABLE temp42.
      INSERT parse_power( ) INTO TABLE temp42.
      result = add_node( kind    = `binary`
                         text    = ls_token-text
                         t_child = temp42 ).
    ENDDO.

  ENDMETHOD.

  METHOD parse_unary.
      DATA temp44 TYPE zabaputil_cl_util_dmn_feel=>ty_t_index.

    " the minus binds tighter than **: -3 ** 2 is 9
    IF accept( `-` ) = abap_true.
      CLEAR temp44.
      INSERT parse_unary( ) INTO TABLE temp44.
      result = add_node( kind    = `negate`
                         t_child = temp44 ).
    ELSE.
      result = parse_postfix( ).
    ENDIF.

  ENDMETHOD.

  METHOD parse_power.
      DATA temp46 TYPE zabaputil_cl_util_dmn_feel=>ty_t_index.

    " ** is left-associative: 3 ** 4 ** 5 is (3 ** 4) ** 5
    result = parse_unary( ).
    WHILE accept( `**` ) = abap_true.
      CLEAR temp46.
      INSERT result INTO TABLE temp46.
      INSERT parse_unary( ) INTO TABLE temp46.
      result = add_node( kind    = `binary`
                         text    = `**`
                         t_child = temp46 ).
    ENDWHILE.

  ENDMETHOD.

  METHOD parse_postfix.
        DATA ls_token TYPE zabaputil_cl_util_dmn_feel=>ty_s_token.
        DATA temp48 TYPE zabaputil_cl_util_dmn_feel=>ty_t_index.

    result = parse_primary( ).
    DO.
      IF accept( `.` ) = abap_true.
        ls_token = next( ).
        IF ls_token-kind <> `name`.
          RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
            EXPORTING
              val = |{ cs_code-parse_error } - a name expected after the dot at { mv_pos + 1 }|.
        ENDIF.
        CLEAR temp48.
        INSERT result INTO TABLE temp48.
        result = add_node( kind    = `path`
                           text    = ls_token-text
                           t_child = temp48 ).
      ELSEIF peek( )-kind = `op` AND peek( )-text = `[` AND mv_endpoint = abap_false.
        unsupported( `a filter` ).
      ELSE.
        EXIT.
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD parse_primary.

    DATA lt_child TYPE ty_t_index.

    DATA ls_token TYPE zabaputil_cl_util_dmn_feel=>ty_s_token.
        DATA lv_number LIKE ls_token-text.
        DATA temp50 TYPE decfloat34.
            DATA lv_true TYPE abap_bool.
            DATA temp4 TYPE xsdboolean.
    ls_token = next( ).
    CASE ls_token-kind.
      WHEN `number`.
        lv_number = ls_token-text.
        IF lv_number(1) = `.`.
          lv_number = `0` && lv_number.
        ENDIF.
        temp50 = lv_number.
        result = add_node( kind  = `literal`
                           value = zabaputil_cl_util_dmn_value=>number( temp50 ) ).
      WHEN `string`.
        result = add_node( kind  = `literal`
                           value = zabaputil_cl_util_dmn_value=>string( ls_token-text ) ).
      WHEN `name`.
        CASE ls_token-text.
          WHEN `true` OR `false`.
            temp4 = boolc( ls_token-text = `true` ).
            lv_true = temp4.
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
    DATA lv_start LIKE mv_pos.
        DATA lv_inner TYPE i.
          DATA temp51 TYPE zabaputil_cl_util_dmn_feel=>ty_t_index.
    lv_start = mv_pos.
    IF accept( `not` ) = abap_true.
      IF accept( `(` ) = abap_true.
        lv_inner = parse_tests( ).
        expect( `)` ).
        IF peek( )-kind = `end`.
          CLEAR temp51.
          INSERT lv_inner INTO TABLE temp51.
          result = add_node( kind    = `test_not`
                             t_child = temp51 ).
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

    DATA ls_token TYPE zabaputil_cl_util_dmn_feel=>ty_s_token.
          DATA temp53 TYPE zabaputil_cl_util_dmn_feel=>ty_t_index.
          DATA lv_start LIKE mv_pos.
              DATA lv_low TYPE i.
                DATA lv_high TYPE i.
                DATA ls_close TYPE zabaputil_cl_util_dmn_feel=>ty_s_token.
                DATA temp55 TYPE zabaputil_cl_util_dmn_feel=>ty_t_index.
              DATA lx_error TYPE REF TO zabaputil_cx_util_dmn_error.
    DATA temp57 TYPE zabaputil_cl_util_dmn_feel=>ty_t_index.
    ls_token = peek( ).

    IF ls_token-kind = `op`.
      CASE ls_token-text.
        WHEN `<` OR `<=` OR `>` OR `>=` OR `=` OR `!=`.
          " a comparison with an endpoint
          mv_pos = ls_token-end.
          CLEAR temp53.
          INSERT parse_additive( ) INTO TABLE temp53.
          result = add_node( kind    = `test_compare`
                             text    = ls_token-text
                             t_child = temp53 ).
          RETURN.
        WHEN `[` OR `(` OR `]`.
          " an interval - or an expression in parentheses
          lv_start = mv_pos.
          mv_pos = ls_token-end.
          TRY.
              mv_endpoint = abap_true.
              lv_low = parse_additive( ).
              IF accept( `..` ) = abap_true.
                lv_high = parse_additive( ).
                mv_endpoint = abap_false.
                ls_close = next( ).
                IF ls_close-kind <> `op` OR ( ls_close-text <> `]` AND ls_close-text <> `)` AND ls_close-text <> `[` ).
                  RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
                    EXPORTING
                      val = |{ cs_code-parse_error } - an interval is not closed|.
                ENDIF.
                CLEAR temp55.
                INSERT lv_low INTO TABLE temp55.
                INSERT lv_high INTO TABLE temp55.
                result = add_node( kind    = `test_interval`
                                   text    = ls_token-text && ls_close-text
                                   t_child = temp55 ).
                RETURN.
              ENDIF.
            CATCH zabaputil_cx_util_dmn_error INTO lx_error.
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
    CLEAR temp57.
    INSERT parse_expression( ) INTO TABLE temp57.
    result = add_node( kind    = `test_equal`
                       t_child = temp57 ).

  ENDMETHOD.

  METHOD eval.

    DATA lt_argument TYPE zabaputil_cl_util_dmn_value=>ty_t_value.

    DATA ls_node LIKE LINE OF mt_node.
    FIELD-SYMBOLS <temp7> LIKE LINE OF mt_node.
    DATA temp8 LIKE sy-tabix.
        DATA lo_base TYPE REF TO zabaputil_cl_util_dmn_value.
        FIELD-SYMBOLS <temp9> LIKE LINE OF ls_node-t_child.
        DATA temp10 LIKE sy-tabix.
        DATA lo_operand TYPE REF TO zabaputil_cl_util_dmn_value.
        FIELD-SYMBOLS <temp11> LIKE LINE OF ls_node-t_child.
        DATA temp12 LIKE sy-tabix.
        FIELD-SYMBOLS <temp59> LIKE LINE OF ls_node-t_child.
        DATA temp60 LIKE sy-tabix.
        FIELD-SYMBOLS <temp13> LIKE LINE OF ls_node-t_child.
        DATA temp14 LIKE sy-tabix.
        DATA lv_left TYPE string.
        FIELD-SYMBOLS <temp15> LIKE LINE OF ls_node-t_child.
        DATA temp16 LIKE sy-tabix.
        DATA lv_right TYPE string.
        FIELD-SYMBOLS <temp17> LIKE LINE OF ls_node-t_child.
        DATA temp18 LIKE sy-tabix.
        DATA temp61 TYPE string.
        DATA lv_wins LIKE temp61.
          DATA lv_bool TYPE abap_bool.
          DATA temp5 TYPE xsdboolean.
          DATA temp6 TYPE xsdboolean.
        DATA lv_child LIKE LINE OF ls_node-t_child.
    temp8 = sy-tabix.
    READ TABLE mt_node INDEX node ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_node = <temp7>.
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
        temp10 = sy-tabix.
        READ TABLE ls_node-t_child INDEX 1 ASSIGNING <temp9>.
        sy-tabix = temp10.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lo_base = eval( node  = <temp9>
                              scope = scope ).
        IF lo_base->kind = zabaputil_cl_util_dmn_value=>cs_kind-date.
          unsupported( |the property { ls_node-text } of a date| ).
        ENDIF.
        result = lo_base->get( ls_node-text ).

      WHEN `negate`.
        temp12 = sy-tabix.
        READ TABLE ls_node-t_child INDEX 1 ASSIGNING <temp11>.
        sy-tabix = temp12.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lo_operand = eval( node  = <temp11>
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
        temp60 = sy-tabix.
        READ TABLE ls_node-t_child INDEX 1 ASSIGNING <temp59>.
        sy-tabix = temp60.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        temp14 = sy-tabix.
        READ TABLE ls_node-t_child INDEX 2 ASSIGNING <temp13>.
        sy-tabix = temp14.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        result = eval_binary( operator = ls_node-text
                              left     = eval( node  = <temp59>
                                               scope = scope )
                              right    = eval( node  = <temp13>
                                               scope = scope ) ).

      WHEN `and` OR `or`.
        " ternary logic: false wins for and, true for or; else null
        temp16 = sy-tabix.
        READ TABLE ls_node-t_child INDEX 1 ASSIGNING <temp15>.
        sy-tabix = temp16.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_left = truth( eval( node  = <temp15>
                                     scope = scope ) ).
        temp18 = sy-tabix.
        READ TABLE ls_node-t_child INDEX 2 ASSIGNING <temp17>.
        sy-tabix = temp18.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_right = truth( eval( node  = <temp17>
                                      scope = scope ) ).
        IF ls_node-kind = `and`.
          temp61 = `false`.
        ELSE.
          temp61 = `true`.
        ENDIF.
        lv_wins = temp61.
        IF lv_left = lv_wins OR lv_right = lv_wins.
          temp5 = boolc( lv_wins = `true` ).
          lv_bool = temp5.
          result = zabaputil_cl_util_dmn_value=>boolean( lv_bool ).
        ELSEIF lv_left = `null` OR lv_right = `null`.
          result = zabaputil_cl_util_dmn_value=>null( ).
        ELSE.
          temp6 = boolc( lv_wins = `false` ).
          lv_bool = temp6.
          result = zabaputil_cl_util_dmn_value=>boolean( lv_bool ).
        ENDIF.

      WHEN `call`.
        LOOP AT ls_node-t_child INTO lv_child.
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
      DATA temp62 TYPE string.

    IF value->kind = zabaputil_cl_util_dmn_value=>cs_kind-boolean.
      IF value->value_boolean = abap_true.
        temp62 = `true`.
      ELSE.
        temp62 = `false`.
      ENDIF.
      result = temp62.
    ELSE.
      result = `null`.
    ENDIF.

  ENDMETHOD.

  METHOD eval_binary.
        DATA lo_equal TYPE REF TO zabaputil_cl_util_dmn_value.
          DATA lv_differs TYPE abap_bool.
          DATA temp7 TYPE xsdboolean.
        DATA lv_order TYPE i.
        DATA temp63 TYPE abap_bool.
            DATA temp8 TYPE xsdboolean.
            DATA temp9 TYPE xsdboolean.
            DATA temp10 TYPE xsdboolean.
            DATA temp11 TYPE xsdboolean.
        DATA lv_holds LIKE temp63.
    DATA lv_left LIKE left->value_number.
    DATA lv_right LIKE right->value_number.
    DATA lv_result TYPE decfloat34.
        DATA lx_arithmetic TYPE REF TO cx_sy_arithmetic_error.

    CASE operator.
      WHEN `=`.
        result = left->equals( right ).
        RETURN.
      WHEN `!=`.
        lo_equal = left->equals( right ).
        IF lo_equal->kind = zabaputil_cl_util_dmn_value=>cs_kind-boolean.
          temp7 = boolc( lo_equal->value_boolean = abap_false ).
          lv_differs = temp7.
          result = zabaputil_cl_util_dmn_value=>boolean( lv_differs ).
        ELSE.
          result = lo_equal.
        ENDIF.
        RETURN.
      WHEN `<` OR `<=` OR `>` OR `>=`.
        lv_order = left->compare( right ).
        IF lv_order = zabaputil_cl_util_dmn_value=>cv_incomparable.
          IF left->is_null( ) = abap_false AND right->is_null( ) = abap_false.
            add_message( code    = cs_code-type_error
                         element = mv_element
                         text    = |{ left->kind } { operator } { right->kind }| ).
          ENDIF.
          result = zabaputil_cl_util_dmn_value=>null( ).
          RETURN.
        ENDIF.
        CASE operator.
          WHEN `<`.
            temp8 = boolc( lv_order < 0 ).
            temp63 = temp8.
          WHEN `<=`.
            temp9 = boolc( lv_order <= 0 ).
            temp63 = temp9.
          WHEN `>`.
            temp10 = boolc( lv_order > 0 ).
            temp63 = temp10.
          WHEN OTHERS.
            temp11 = boolc( lv_order >= 0 ).
            temp63 = temp11.
        ENDCASE.
        lv_holds = temp63.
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

    lv_left = left->value_number.
    lv_right = right->value_number.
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
      CATCH cx_sy_arithmetic_error INTO lx_arithmetic.
        add_message( code    = cs_code-arithmetic_error
                     element = mv_element
                     text    = lx_arithmetic->get_text( ) ).
        result = zabaputil_cl_util_dmn_value=>null( ).
    ENDTRY.

  ENDMETHOD.

  METHOD power.
      DATA temp64 TYPE i.
      DATA lv_count LIKE temp64.

    " an integral exponent by multiplication - exact in 34 digits; any
    " other through the power of the runtime
    IF frac( exponent ) = 0 AND abs( exponent ) <= 10000.
      result = 1.
      temp64 = abs( exponent ).
      lv_count = temp64.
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

    DATA lv_count TYPE i.
        DATA lv_truth TYPE string.
        FIELD-SYMBOLS <temp19> LIKE LINE OF t_argument.
        DATA temp20 LIKE sy-tabix.
          DATA lv_not TYPE abap_bool.
          DATA temp12 TYPE xsdboolean.
        DATA temp65 TYPE REF TO zabaputil_cl_util_dmn_value.
          FIELD-SYMBOLS <temp21> LIKE LINE OF t_argument.
          DATA temp22 LIKE sy-tabix.
        DATA lo_first LIKE temp65.
    lv_count = lines( t_argument ).
    CASE name.
      WHEN `not`.
        IF lv_count <> 1.
          add_message( code    = cs_code-type_error
                       element = mv_element
                       text    = |not( ) takes one parameter| ).
          result = zabaputil_cl_util_dmn_value=>null( ).
          RETURN.
        ENDIF.
        temp20 = sy-tabix.
        READ TABLE t_argument INDEX 1 ASSIGNING <temp19>.
        sy-tabix = temp20.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_truth = truth( <temp19> ).
        IF lv_truth = `null`.
          result = zabaputil_cl_util_dmn_value=>null( ).
        ELSE.
          temp12 = boolc( lv_truth = `false` ).
          lv_not = temp12.
          result = zabaputil_cl_util_dmn_value=>boolean( lv_not ).
        ENDIF.
      WHEN `date`.
        IF lv_count = 1.
          temp22 = sy-tabix.
          READ TABLE t_argument INDEX 1 ASSIGNING <temp21>.
          sy-tabix = temp22.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp65 = <temp21>.
        ELSE.
          temp65 = zabaputil_cl_util_dmn_value=>null( ).
        ENDIF.
        lo_first = temp65.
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
    DATA lv_text TYPE string.
    DATA temp66 TYPE i.
    DATA lv_year LIKE temp66.
    DATA temp67 TYPE i.
    DATA lv_month LIKE temp67.
    DATA temp68 TYPE i.
    DATA lv_day LIKE temp68.
    DATA lv_leap TYPE abap_bool.
    DATA temp13 TYPE xsdboolean.
    DATA temp69 TYPE i.
        DATA temp23 TYPE i.
    DATA lv_days LIKE temp69.
    lv_text = condense( text ).
    IF strlen( lv_text ) <> 10 OR lv_text+4(1) <> `-` OR lv_text+7(1) <> `-`
        OR lv_text(4) CN `0123456789` OR lv_text+5(2) CN `0123456789` OR lv_text+8(2) CN `0123456789`.
      add_message( code    = cs_code-type_error
                   element = mv_element
                   text    = |{ text } is no date| ).
      result = zabaputil_cl_util_dmn_value=>null( ).
      RETURN.
    ENDIF.
    temp66 = lv_text(4).
    lv_year = temp66.
    temp67 = lv_text+5(2).
    lv_month = temp67.
    temp68 = lv_text+8(2).
    lv_day = temp68.
    temp13 = boolc( ( lv_year MOD 4 = 0 AND lv_year MOD 100 <> 0 ) OR lv_year MOD 400 = 0 ).
    lv_leap = temp13.
    CASE lv_month.
      WHEN 2.
        IF lv_leap = abap_true.
          temp23 = 29.
        ELSE.
          temp23 = 28.
        ENDIF.
        temp69 = temp23.
      WHEN 4 OR 6 OR 9 OR 11.
        temp69 = 30.
      WHEN OTHERS.
        temp69 = 31.
    ENDCASE.
    lv_days = temp69.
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

    DATA ls_node LIKE LINE OF mt_node.
    FIELD-SYMBOLS <temp24> LIKE LINE OF mt_node.
    DATA temp25 LIKE sy-tabix.
    DATA lv_child LIKE LINE OF ls_node-t_child.
    temp25 = sy-tabix.
    READ TABLE mt_node INDEX node ASSIGNING <temp24>.
    sy-tabix = temp25.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_node = <temp24>.
    IF ls_node-kind = `name` AND ls_node-text = `?`.
      result = abap_true.
      RETURN.
    ENDIF.
    LOOP AT ls_node-t_child INTO lv_child.
      IF uses_input( lv_child ) = abap_true.
        result = abap_true.
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD eval_test.

    DATA ls_node LIKE LINE OF mt_node.
    FIELD-SYMBOLS <temp26> LIKE LINE OF mt_node.
    DATA temp27 LIKE sy-tabix.
        DATA lo_inner TYPE REF TO zabaputil_cl_util_dmn_value.
        FIELD-SYMBOLS <temp28> LIKE LINE OF ls_node-t_child.
        DATA temp29 LIKE sy-tabix.
          DATA lv_not TYPE abap_bool.
          DATA temp14 TYPE xsdboolean.
        DATA lv_null LIKE abap_false.
        DATA lv_child LIKE LINE OF ls_node-t_child.
          DATA lo_one TYPE REF TO zabaputil_cl_util_dmn_value.
        DATA temp70 TYPE REF TO zabaputil_cl_util_dmn_value.
        FIELD-SYMBOLS <temp71> LIKE LINE OF ls_node-t_child.
        DATA temp72 LIKE sy-tabix.
        DATA lv_open TYPE string.
        DATA lv_close TYPE string.
        DATA temp73 TYPE string.
        DATA lo_low TYPE REF TO zabaputil_cl_util_dmn_value.
        FIELD-SYMBOLS <temp1> LIKE LINE OF ls_node-t_child.
        DATA temp2 LIKE sy-tabix.
        DATA temp74 TYPE string.
        DATA lo_high TYPE REF TO zabaputil_cl_util_dmn_value.
        FIELD-SYMBOLS <temp3> LIKE LINE OF ls_node-t_child.
        DATA temp4 LIKE sy-tabix.
        DATA lv_messages TYPE i.
        DATA lo_value TYPE REF TO zabaputil_cl_util_dmn_value.
        FIELD-SYMBOLS <temp30> LIKE LINE OF ls_node-t_child.
        DATA temp31 LIKE sy-tabix.
        DATA lv_expression TYPE i.
        FIELD-SYMBOLS <temp32> LIKE LINE OF ls_node-t_child.
        DATA temp33 LIKE sy-tabix.
        FIELD-SYMBOLS <temp75> LIKE LINE OF mt_node.
        DATA temp76 LIKE sy-tabix.
          DATA lo_item LIKE LINE OF lo_value->t_item.
            DATA lo_same TYPE REF TO zabaputil_cl_util_dmn_value.
    temp27 = sy-tabix.
    READ TABLE mt_node INDEX node ASSIGNING <temp26>.
    sy-tabix = temp27.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_node = <temp26>.
    CASE ls_node-kind.

      WHEN `test_not`.
        temp29 = sy-tabix.
        READ TABLE ls_node-t_child INDEX 1 ASSIGNING <temp28>.
        sy-tabix = temp29.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lo_inner = eval_test( node  = <temp28>
                                    input = input
                                    scope = scope ).
        IF lo_inner->kind = zabaputil_cl_util_dmn_value=>cs_kind-boolean.
          temp14 = boolc( lo_inner->value_boolean = abap_false ).
          lv_not = temp14.
          result = zabaputil_cl_util_dmn_value=>boolean( lv_not ).
        ELSE.
          result = lo_inner.
        ENDIF.

      WHEN `tests`.
        " true when one test is true; null when none is and one is null
        lv_null = abap_false.
        LOOP AT ls_node-t_child INTO lv_child.
          lo_one = eval_test( node  = lv_child
                                    input = input
                                    scope = scope ).
          IF lo_one->kind = zabaputil_cl_util_dmn_value=>cs_kind-boolean AND lo_one->value_boolean = abap_true.
            result = lo_one.
            RETURN.
          ELSEIF lo_one->kind <> zabaputil_cl_util_dmn_value=>cs_kind-boolean.
            lv_null = abap_true.
          ENDIF.
        ENDLOOP.
        IF lv_null = abap_true.
          temp70 = zabaputil_cl_util_dmn_value=>null( ).
        ELSE.
          temp70 = zabaputil_cl_util_dmn_value=>boolean( abap_false ).
        ENDIF.
        result = temp70.

      WHEN `test_compare`.
        temp72 = sy-tabix.
        READ TABLE ls_node-t_child INDEX 1 ASSIGNING <temp71>.
        sy-tabix = temp72.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        result = eval_binary( operator = ls_node-text
                              left     = input
                              right    = eval( node  = <temp71>
                                               scope = scope ) ).

      WHEN `test_interval`.
        lv_open = substring( val = ls_node-text
                                   len = 1 ).
        lv_close = substring( val = ls_node-text
                                    off = 1 ).
        IF lv_open = `[`.
          temp73 = `>=`.
        ELSE.
          temp73 = `>`.
        ENDIF.
        temp2 = sy-tabix.
        READ TABLE ls_node-t_child INDEX 1 ASSIGNING <temp1>.
        sy-tabix = temp2.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lo_low = eval_binary( operator = temp73
                                    left     = input
                                    right    = eval( node  = <temp1>
                                                     scope = scope ) ).
        IF lv_close = `]`.
          temp74 = `<=`.
        ELSE.
          temp74 = `<`.
        ENDIF.
        temp4 = sy-tabix.
        READ TABLE ls_node-t_child INDEX 2 ASSIGNING <temp3>.
        sy-tabix = temp4.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lo_high = eval_binary( operator = temp74
                                     left     = input
                                     right    = eval( node  = <temp3>
                                                      scope = scope ) ).
        IF truth( lo_low ) = `false` OR truth( lo_high ) = `false`.
          result = zabaputil_cl_util_dmn_value=>boolean( abap_false ).
        ELSEIF truth( lo_low ) = `null` OR truth( lo_high ) = `null`.
          result = zabaputil_cl_util_dmn_value=>null( ).
        ELSE.
          result = zabaputil_cl_util_dmn_value=>boolean( abap_true ).
        ENDIF.

      WHEN `test_equal`.
        lv_messages = lines( t_message ).
        temp31 = sy-tabix.
        READ TABLE ls_node-t_child INDEX 1 ASSIGNING <temp30>.
        sy-tabix = temp31.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lo_value = eval( node  = <temp30>
                               scope = scope ).
        " an expression that cannot be evaluated: no match, even for null
        IF lo_value->is_null( ) = abap_true AND lines( t_message ) > lv_messages.
          result = lo_value.
          RETURN.
        ENDIF.
        " an expression over the input (? > 5, ? = false) answers itself,
        " with null as well; a ? alone is compared as any other value
        temp33 = sy-tabix.
        READ TABLE ls_node-t_child INDEX 1 ASSIGNING <temp32>.
        sy-tabix = temp33.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_expression = <temp32>.
        temp76 = sy-tabix.
        READ TABLE mt_node INDEX lv_expression ASSIGNING <temp75>.
        sy-tabix = temp76.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF ( lo_value->kind = zabaputil_cl_util_dmn_value=>cs_kind-boolean OR lo_value->is_null( ) = abap_true )
            AND <temp75>-kind <> `name` AND uses_input( lv_expression ) = abap_true.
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
          LOOP AT lo_value->t_item INTO lo_item.
            lo_same = input->equals( lo_item ).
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
