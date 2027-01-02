CLASS ltcl_expression DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PUBLIC SECTION.
    "! The names the tests see
    CLASS-METHODS scope
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

  PRIVATE SECTION.
    DATA mo_feel TYPE REF TO zabaputil_cl_util_dmn_feel.

    METHODS setup.

    METHODS assert
      IMPORTING
        expression TYPE string
        exp        TYPE string.

    METHODS literals FOR TESTING.
    METHODS names FOR TESTING.
    METHODS paths FOR TESTING.
    METHODS arithmetic FOR TESTING.
    METHODS precedence FOR TESTING.
    METHODS strings FOR TESTING.
    METHODS comparisons FOR TESTING.
    METHODS ternary_logic FOR TESTING.
    METHODS nulls FOR TESTING.
    METHODS division_by_zero FOR TESTING.
    METHODS dates FOR TESTING.
    METHODS unsupported FOR TESTING.
    METHODS errors FOR TESTING.

ENDCLASS.


CLASS ltcl_expression IMPLEMENTATION.

  METHOD scope.

    DATA temp1 TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 TYPE zabaputil_cl_util_dmn_value=>ty_t_value.
    DATA temp5 TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.
    DATA temp6 LIKE LINE OF temp5.
    CLEAR temp1.
    temp2-name = `Age`.
    temp2-value = zabaputil_cl_util_dmn_value=>number( 18 ).
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `Order Amount`.
    temp2-value = zabaputil_cl_util_dmn_value=>number( 1500 ).
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `Order`.
    temp2-value = zabaputil_cl_util_dmn_value=>number( 7 ).
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `Customer`.
    temp2-value = zabaputil_cl_util_dmn_value=>string( `Business` ).
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `Limit`.
    temp2-value = zabaputil_cl_util_dmn_value=>number( 1000 ).
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `isAffordable`.
    temp2-value = zabaputil_cl_util_dmn_value=>boolean( abap_true ).
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `Nothing`.
    temp2-value = zabaputil_cl_util_dmn_value=>null( ).
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `Since`.
    temp2-value = zabaputil_cl_util_dmn_value=>date( '20240131' ).
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `Sizes`.
    CLEAR temp3.
    INSERT zabaputil_cl_util_dmn_value=>number( 5 ) INTO TABLE temp3.
    INSERT zabaputil_cl_util_dmn_value=>number( 7 ) INTO TABLE temp3.
    temp2-value = zabaputil_cl_util_dmn_value=>list( temp3 ).
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `Applicant`.
    CLEAR temp5.
    temp6-name = `Monthly Income`.
    temp6-value = zabaputil_cl_util_dmn_value=>number( 2000 ).
    INSERT temp6 INTO TABLE temp5.
    temp6-name = `name`.
    temp6-value = zabaputil_cl_util_dmn_value=>string( `ACME GmbH` ).
    INSERT temp6 INTO TABLE temp5.
    temp2-value = zabaputil_cl_util_dmn_value=>context( temp5 ).
    INSERT temp2 INTO TABLE temp1.
    result = zabaputil_cl_util_dmn_value=>context( temp1 ).

  ENDMETHOD.

  METHOD setup.

    CREATE OBJECT mo_feel.

  ENDMETHOD.

  METHOD assert.

    cl_abap_unit_assert=>assert_equals( exp = exp
                                        act = mo_feel->evaluate( expression = expression
                                                                 scope      = scope( ) )->to_string( )
                                        msg = expression ).

  ENDMETHOD.

  METHOD literals.

    assert( expression = `50`                exp = `50` ).
    assert( expression = `-125.4321987654`   exp = `-125.4321987654` ).
    assert( expression = `.872`              exp = `0.872` ).
    assert( expression = `-.872`             exp = `-0.872` ).
    assert( expression = `"foo bar"`         exp = `"foo bar"` ).
    assert( expression = `"横綱"`            exp = `"横綱"` ).
    assert( expression = `true`              exp = `true` ).
    assert( expression = `false`             exp = `false` ).
    assert( expression = `null`              exp = `null` ).
    cl_abap_unit_assert=>assert_initial( mo_feel->t_message ).

  ENDMETHOD.

  METHOD names.

    assert( expression = `Age`           exp = `18` ).
    " a name with a blank, beside a name that is its first word
    assert( expression = `Order Amount`  exp = `1500` ).
    assert( expression = `Order`         exp = `7` ).
    assert( expression = `Order  Amount` exp = `1500` ).
    assert( expression = `Order Amount - Order` exp = `1493` ).
    assert( expression = `isAffordable`  exp = `true` ).

  ENDMETHOD.

  METHOD paths.

    assert( expression = `Applicant.name`           exp = `"ACME GmbH"` ).
    assert( expression = `Applicant.Monthly Income` exp = `2000` ).
    assert( expression = `Applicant.Monthly Income * 12` exp = `24000` ).
    " a path into something that has no such entry is null
    assert( expression = `Age.name`                 exp = `null` ).

  ENDMETHOD.

  METHOD arithmetic.

    assert( expression = `10+5`         exp = `15` ).
    assert( expression = `10-5`         exp = `5` ).
    assert( expression = `10*5`         exp = `50` ).
    assert( expression = `10/5`         exp = `2` ).
    assert( expression = `(-10)/(-5)`   exp = `2` ).
    assert( expression = `-10--5`       exp = `-5` ).
    assert( expression = `-10*-5`       exp = `50` ).
    assert( expression = `10**5`        exp = `100000` ).
    assert( expression = `10**-5`       exp = `0.00001` ).
    assert( expression = `(5+2)**5`     exp = `16807` ).
    assert( expression = `1.2*10**3`    exp = `1200` ).
    assert( expression = `1/3`          exp = `0.3333333333333333333333333333333333` ).
    assert( expression = `(10+20)/(-5*3)` exp = `-2` ).

  ENDMETHOD.

  METHOD precedence.

    assert( expression = `5+2**5+3`          exp = `40` ).
    assert( expression = `5+2**(5+3)`        exp = `261` ).
    assert( expression = `10 + 20 / -5 - 3`  exp = `3` ).
    assert( expression = `10 + 20 / (-5 - 3)` exp = `7.5` ).
    assert( expression = `1 + 2 = 3 and 2 < 3` exp = `true` ).
    " ** is left-associative, and the minus binds tighter
    assert( expression = `3 ** 4 ** 5`         exp = `3486784401` ).
    assert( expression = `-3 ** 2`             exp = `9` ).
    assert( expression = `2 * -3 ** 2`         exp = `18` ).

  ENDMETHOD.

  METHOD strings.
    FIELD-SYMBOLS <temp3> LIKE LINE OF mo_feel->t_message.
    DATA temp4 LIKE sy-tabix.

    assert( expression = `"You are " + Customer`    exp = `"You are Business"` ).
    assert( expression = `"say \"hi\""`             exp = `"say \"hi\""` ).
    assert( expression = `"\u00e4" = "ä"`           exp = `true` ).
    assert( expression = `"\U0000E4" = "ä"`         exp = `true` ).
    assert( expression = `"\u20AC1"`                exp = `"€1"` ).
    " a surrogate pair is one character
    assert( expression = `"\uD83D\uDCA9" = "\U01F4A9"` exp = `true` ).
    assert( expression = `"a" + 1`                  exp = `null` ).
    temp4 = sy-tabix.
    READ TABLE mo_feel->t_message INDEX 1 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `TYPE_ERROR`
                                        act = <temp3>-code ).

  ENDMETHOD.

  METHOD comparisons.

    assert( expression = `Age >= 18`             exp = `true` ).
    assert( expression = `Age < 18`              exp = `false` ).
    assert( expression = `Age = 18`              exp = `true` ).
    assert( expression = `Age != 18`             exp = `false` ).
    assert( expression = `Customer = "Business"` exp = `true` ).
    assert( expression = `Customer > "A"`        exp = `true` ).
    assert( expression = `Age = "18"`            exp = `null` ).
    assert( expression = `Age < "18"`            exp = `null` ).

  ENDMETHOD.

  METHOD ternary_logic.

    assert( expression = `true and false`  exp = `false` ).
    assert( expression = `true or false`   exp = `true` ).
    assert( expression = `true and null`   exp = `null` ).
    assert( expression = `false and null`  exp = `false` ).
    assert( expression = `true or null`    exp = `true` ).
    assert( expression = `false or null`   exp = `null` ).
    assert( expression = `true and 1`      exp = `null` ).
    assert( expression = `not(true)`       exp = `false` ).
    assert( expression = `not(null)`       exp = `null` ).
    assert( expression = `not(isAffordable) or Age > 10` exp = `true` ).

  ENDMETHOD.

  METHOD nulls.

    assert( expression = `10 * null`   exp = `null` ).
    assert( expression = `null + 10`   exp = `null` ).
    assert( expression = `10 / null`   exp = `null` ).
    assert( expression = `-Nothing`    exp = `null` ).
    assert( expression = `Nothing = null` exp = `true` ).
    assert( expression = `Age = null`  exp = `false` ).
    assert( expression = `Nothing > 1` exp = `null` ).
    cl_abap_unit_assert=>assert_initial( mo_feel->t_message ).

  ENDMETHOD.

  METHOD division_by_zero.
    FIELD-SYMBOLS <temp5> LIKE LINE OF mo_feel->t_message.
    DATA temp6 LIKE sy-tabix.

    assert( expression = `(10+20)/0` exp = `null` ).
    temp6 = sy-tabix.
    READ TABLE mo_feel->t_message INDEX 1 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `DIVISION_BY_ZERO`
                                        act = <temp5>-code ).

  ENDMETHOD.

  METHOD dates.
    FIELD-SYMBOLS <temp7> LIKE LINE OF mo_feel->t_message.
    DATA temp8 LIKE sy-tabix.

    assert( expression = `date("2024-02-29")`                       exp = `date("2024-02-29")` ).
    assert( expression = `Since < date("2024-02-01")`               exp = `true` ).
    assert( expression = `Since = date("2024-01-31")`               exp = `true` ).
    assert( expression = `date("2023-02-29")`                       exp = `null` ).
    temp8 = sy-tabix.
    READ TABLE mo_feel->t_message INDEX 1 ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `TYPE_ERROR`
                                        act = <temp7>-code ).

  ENDMETHOD.

  METHOD unsupported.
    DATA ls_message LIKE LINE OF mo_feel->t_message.

    assert( expression = `if Age > 18 then 1 else 0`  exp = `null` ).
    assert( expression = `[1, 2, 3]`                  exp = `null` ).
    assert( expression = `{a: 1}`                     exp = `null` ).
    assert( expression = `sum(1, 2)`                  exp = `null` ).
    assert( expression = `Age between 1 and 2`        exp = `null` ).
    assert( expression = `get value({a: 1}, "a")`     exp = `null` ).
    assert( expression = `Since.year`                 exp = `null` ).
    LOOP AT mo_feel->t_message INTO ls_message.
      cl_abap_unit_assert=>assert_equals( exp = `UNSUPPORTED`
                                          act = ls_message-code
                                          msg = ls_message-text ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( exp = 7
                                        act = lines( mo_feel->t_message ) ).

  ENDMETHOD.

  METHOD errors.
    FIELD-SYMBOLS <temp9> LIKE LINE OF mo_feel->t_message.
    DATA temp10 LIKE sy-tabix.
    FIELD-SYMBOLS <temp11> LIKE LINE OF mo_feel->t_message.
    DATA temp12 LIKE sy-tabix.
    FIELD-SYMBOLS <temp13> LIKE LINE OF mo_feel->t_message.
    DATA temp14 LIKE sy-tabix.

    assert( expression = `Age +`        exp = `null` ).
    assert( expression = `(Age`         exp = `null` ).
    assert( expression = `"open`        exp = `null` ).
    assert( expression = `Age Age`      exp = `null` ).
    assert( expression = `Unknown + 1`  exp = `null` ).
    temp10 = sy-tabix.
    READ TABLE mo_feel->t_message INDEX 1 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `PARSE_ERROR`
                                        act = <temp9>-code ).
    temp12 = sy-tabix.
    READ TABLE mo_feel->t_message INDEX 5 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `UNKNOWN_NAME`
                                        act = <temp11>-code ).

    " the position of the operator that cannot start an operand: its first character
    assert( expression = `1 + ** 2`     exp = `null` ).
    temp14 = sy-tabix.
    READ TABLE mo_feel->t_message INDEX 6 ASSIGNING <temp13>.
    sy-tabix = temp14.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `unexpected ** at 5: 1 + ** 2`
                                        act = <temp13>-text ).

  ENDMETHOD.

ENDCLASS.


CLASS ltcl_test DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    DATA mo_feel TYPE REF TO zabaputil_cl_util_dmn_feel.

    METHODS setup.

    METHODS assert
      IMPORTING
        tests TYPE string
        input TYPE REF TO zabaputil_cl_util_dmn_value
        exp   TYPE string.

    METHODS any FOR TESTING.
    METHODS numbers FOR TESTING.
    METHODS intervals FOR TESTING.
    METHODS strings FOR TESTING.
    METHODS booleans FOR TESTING.
    METHODS dates FOR TESTING.
    METHODS lists FOR TESTING.
    METHODS negation FOR TESTING.
    METHODS names FOR TESTING.
    METHODS nulls FOR TESTING.
    METHODS input_in_expression FOR TESTING.
    METHODS not_evaluated_null_input FOR TESTING.
    METHODS errors FOR TESTING.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD setup.

    CREATE OBJECT mo_feel.

  ENDMETHOD.

  METHOD assert.

    cl_abap_unit_assert=>assert_equals( exp = exp
                                        act = mo_feel->test( tests = tests
                                                             input = input
                                                             scope = ltcl_expression=>scope( ) )->to_string( )
                                        msg = |{ tests } for { input->to_string( ) }| ).

  ENDMETHOD.

  METHOD any.

    assert( tests = `-`  input = zabaputil_cl_util_dmn_value=>number( 1 )   exp = `true` ).
    assert( tests = ` `  input = zabaputil_cl_util_dmn_value=>null( )       exp = `true` ).
    " a file with its elements on lines of their own
    assert( tests = |\n  -\n  | input = zabaputil_cl_util_dmn_value=>number( 1 ) exp = `true` ).
    assert( tests = |\n\t|      input = zabaputil_cl_util_dmn_value=>number( 1 ) exp = `true` ).
    cl_abap_unit_assert=>assert_initial( mo_feel->t_message ).

  ENDMETHOD.

  METHOD numbers.

    DATA lo_18 TYPE REF TO zabaputil_cl_util_dmn_value.
    lo_18 = zabaputil_cl_util_dmn_value=>number( 18 ).
    assert( tests = `>=18`   input = lo_18 exp = `true` ).
    assert( tests = `<18`    input = lo_18 exp = `false` ).
    assert( tests = `> 17.5` input = lo_18 exp = `true` ).
    assert( tests = `18`     input = lo_18 exp = `true` ).
    assert( tests = `-18`    input = zabaputil_cl_util_dmn_value=>number( -18 ) exp = `true` ).
    assert( tests = `= 18`   input = lo_18 exp = `true` ).
    assert( tests = `!= 18`  input = lo_18 exp = `false` ).
    assert( tests = `6*3`    input = lo_18 exp = `true` ).

  ENDMETHOD.

  METHOD intervals.

    DATA lo_5 TYPE REF TO zabaputil_cl_util_dmn_value.
    lo_5 = zabaputil_cl_util_dmn_value=>number( 5 ).
    assert( tests = `[1..5]` input = lo_5 exp = `true` ).
    assert( tests = `[1..5)` input = lo_5 exp = `false` ).
    assert( tests = `[1..5[` input = lo_5 exp = `false` ).
    assert( tests = `(5..10]` input = lo_5 exp = `false` ).
    assert( tests = `]5..10]` input = lo_5 exp = `false` ).
    assert( tests = `[5..10]` input = lo_5 exp = `true` ).
    assert( tests = `[Age-14..Age]` input = lo_5 exp = `true` ).
    assert( tests = `["a".."m"]` input = zabaputil_cl_util_dmn_value=>string( `f` ) exp = `true` ).
    " an expression in parentheses is no interval
    assert( tests = `(2+3)` input = lo_5 exp = `true` ).

  ENDMETHOD.

  METHOD strings.

    DATA lo_low TYPE REF TO zabaputil_cl_util_dmn_value.
    lo_low = zabaputil_cl_util_dmn_value=>string( `Low` ).
    assert( tests = `"Medium","Low"` input = lo_low exp = `true` ).
    assert( tests = `"High"`         input = lo_low exp = `false` ).
    assert( tests = `"low"`          input = lo_low exp = `false` ).

  ENDMETHOD.

  METHOD booleans.

    assert( tests = `true`  input = zabaputil_cl_util_dmn_value=>boolean( abap_true )  exp = `true` ).
    assert( tests = `false` input = zabaputil_cl_util_dmn_value=>boolean( abap_true )  exp = `false` ).
    assert( tests = `false` input = zabaputil_cl_util_dmn_value=>boolean( abap_false ) exp = `true` ).

  ENDMETHOD.

  METHOD dates.

    DATA lo_date TYPE REF TO zabaputil_cl_util_dmn_value.
    lo_date = zabaputil_cl_util_dmn_value=>date( '20240131' ).
    assert( tests = `< date("2024-02-01")` input = lo_date exp = `true` ).
    assert( tests = `[date("2024-01-01")..date("2024-01-31")]` input = lo_date exp = `true` ).
    assert( tests = `date("2024-01-30")` input = lo_date exp = `false` ).

  ENDMETHOD.

  METHOD lists.

    DATA lo_7 TYPE REF TO zabaputil_cl_util_dmn_value.
    lo_7 = zabaputil_cl_util_dmn_value=>number( 7 ).
    assert( tests = `<5, [6..8], >100` input = lo_7 exp = `true` ).
    assert( tests = `<5, >100`         input = lo_7 exp = `false` ).
    " an expression that gives a list: the input is one of its items
    assert( tests = `Sizes`            input = lo_7 exp = `true` ).
    assert( tests = `Sizes`            input = zabaputil_cl_util_dmn_value=>number( 8 ) exp = `false` ).

  ENDMETHOD.

  METHOD negation.

    DATA lo_low TYPE REF TO zabaputil_cl_util_dmn_value.
    lo_low = zabaputil_cl_util_dmn_value=>string( `Low` ).
    assert( tests = `not("High")`         input = lo_low exp = `true` ).
    assert( tests = `not("Medium","Low")` input = lo_low exp = `false` ).
    assert( tests = `not(<5, >10)` input = zabaputil_cl_util_dmn_value=>number( 7 ) exp = `true` ).

  ENDMETHOD.

  METHOD names.

    DATA lo_1500 TYPE REF TO zabaputil_cl_util_dmn_value.
    lo_1500 = zabaputil_cl_util_dmn_value=>number( 1500 ).
    assert( tests = `>= Limit`         input = lo_1500 exp = `true` ).
    assert( tests = `Order Amount`     input = lo_1500 exp = `true` ).
    assert( tests = `? > Limit`        input = lo_1500 exp = `true` ).
    assert( tests = `? < Limit`        input = lo_1500 exp = `false` ).

  ENDMETHOD.

  METHOD nulls.

    DATA lo_null TYPE REF TO zabaputil_cl_util_dmn_value.
    lo_null = zabaputil_cl_util_dmn_value=>null( ).
    assert( tests = `null`     input = lo_null exp = `true` ).
    assert( tests = `>5`       input = lo_null exp = `null` ).
    assert( tests = `5`        input = lo_null exp = `false` ).
    assert( tests = `not(null)` input = lo_null exp = `false` ).
    assert( tests = `null` input = zabaputil_cl_util_dmn_value=>number( 5 ) exp = `false` ).
    " a test that cannot decide on the input: no match, no message
    assert( tests = `"High"` input = zabaputil_cl_util_dmn_value=>number( 5 ) exp = `false` ).

  ENDMETHOD.

  METHOD input_in_expression.

    " an expression over ? answers itself - its value is not compared with
    " the input, whatever that is
    DATA lo_false TYPE REF TO zabaputil_cl_util_dmn_value.
    DATA lo_null TYPE REF TO zabaputil_cl_util_dmn_value.
    lo_false = zabaputil_cl_util_dmn_value=>boolean( abap_false ).
    lo_null = zabaputil_cl_util_dmn_value=>null( ).
    assert( tests = `? = false`           input = lo_false exp = `true` ).
    assert( tests = `? != true`           input = lo_false exp = `true` ).
    assert( tests = `? = true`            input = lo_false exp = `false` ).
    assert( tests = `not(? = true)`       input = lo_false exp = `true` ).
    assert( tests = `?`                   input = zabaputil_cl_util_dmn_value=>boolean( abap_true ) exp = `true` ).
    assert( tests = `? > 5`               input = lo_null  exp = `null` ).
    assert( tests = `? >= 5 and ? < 10`   input = lo_null  exp = `null` ).
    assert( tests = `? = null`            input = lo_null  exp = `true` ).
    cl_abap_unit_assert=>assert_initial( mo_feel->t_message ).

  ENDMETHOD.

  METHOD not_evaluated_null_input.

    " an entry that cannot be evaluated does not match - a null input
    " included; a name that is null does match it
    DATA lo_null TYPE REF TO zabaputil_cl_util_dmn_value.
    FIELD-SYMBOLS <temp15> LIKE LINE OF mo_feel->t_message.
    DATA temp16 LIKE sy-tabix.
    lo_null = zabaputil_cl_util_dmn_value=>null( ).
    assert( tests = `Private` input = lo_null exp = `null` ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( mo_feel->t_message ) ).
    temp16 = sy-tabix.
    READ TABLE mo_feel->t_message INDEX 1 ASSIGNING <temp15>.
    sy-tabix = temp16.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `UNKNOWN_NAME`
                                        act = <temp15>-code ).
    assert( tests = `Nothing` input = lo_null exp = `true` ).

  ENDMETHOD.

  METHOD errors.
    FIELD-SYMBOLS <temp17> LIKE LINE OF mo_feel->t_message.
    DATA temp18 LIKE sy-tabix.

    assert( tests = `[1..5`  input = zabaputil_cl_util_dmn_value=>number( 1 ) exp = `null` ).
    assert( tests = `>`      input = zabaputil_cl_util_dmn_value=>number( 1 ) exp = `null` ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( mo_feel->t_message ) ).
    temp18 = sy-tabix.
    READ TABLE mo_feel->t_message INDEX 1 ASSIGNING <temp17>.
    sy-tabix = temp18.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `PARSE_ERROR`
                                        act = <temp17>-code ).

  ENDMETHOD.

ENDCLASS.
