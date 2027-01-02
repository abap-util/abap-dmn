CLASS ltcl_value DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES ty_value TYPE REF TO zabaputil_cl_util_dmn_value.

    METHODS kinds FOR TESTING.
    METHODS format_number FOR TESTING.
    METHODS text FOR TESTING.
    METHODS equals_null FOR TESTING.
    METHODS equals_kinds FOR TESTING.
    METHODS equals_list FOR TESTING.
    METHODS equals_context FOR TESTING.
    METHODS compare FOR TESTING.
    METHODS context FOR TESTING.
    METHODS from_string FOR TESTING.
    METHODS quoted_names FOR TESTING.

    METHODS assert_equals
      IMPORTING
        a   TYPE ty_value
        b   TYPE ty_value
        exp TYPE string.

ENDCLASS.


CLASS ltcl_value IMPLEMENTATION.

  METHOD assert_equals.

    cl_abap_unit_assert=>assert_equals( exp = exp
                                        act = a->equals( b )->to_string( )
                                        msg = |{ a->to_string( ) } = { b->to_string( ) }| ).

  ENDMETHOD.

  METHOD kinds.

    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_dmn_value=>null( )->is_null( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `number`
                                        act = zabaputil_cl_util_dmn_value=>number( 1 )->kind ).
    cl_abap_unit_assert=>assert_equals( exp = `string`
                                        act = zabaputil_cl_util_dmn_value=>string( `a` )->kind ).
    cl_abap_unit_assert=>assert_equals( exp = `boolean`
                                        act = zabaputil_cl_util_dmn_value=>boolean( abap_true )->kind ).
    cl_abap_unit_assert=>assert_equals( exp = `date`
                                        act = zabaputil_cl_util_dmn_value=>date( '20240131' )->kind ).
    cl_abap_unit_assert=>assert_equals( exp = `list`
                                        act = zabaputil_cl_util_dmn_value=>list( )->kind ).
    cl_abap_unit_assert=>assert_equals( exp = `context`
                                        act = zabaputil_cl_util_dmn_value=>context( )->kind ).
    cl_abap_unit_assert=>assert_false( zabaputil_cl_util_dmn_value=>number( 0 )->is_null( ) ).

  ENDMETHOD.

  METHOD format_number.
    DATA temp1 TYPE decfloat34.
    DATA temp2 TYPE decfloat34.
    DATA temp3 TYPE decfloat34.
    DATA temp4 TYPE decfloat34.
    DATA temp5 TYPE decfloat34.
    DATA lv_third TYPE decfloat34.

    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = zabaputil_cl_util_dmn_value=>format_number( 0 ) ).
    temp1 = `1.50`.
    cl_abap_unit_assert=>assert_equals( exp = `1.5`
                                        act = zabaputil_cl_util_dmn_value=>format_number( temp1 ) ).
    temp2 = `-1500`.
    cl_abap_unit_assert=>assert_equals( exp = `-1500`
                                        act = zabaputil_cl_util_dmn_value=>format_number( temp2 ) ).
    temp3 = `0.000001`.
    cl_abap_unit_assert=>assert_equals( exp = `0.000001`
                                        act = zabaputil_cl_util_dmn_value=>format_number( temp3 ) ).
    temp4 = `1000000000000000000000`.
    cl_abap_unit_assert=>assert_equals(
      exp = `1000000000000000000000`
      act = zabaputil_cl_util_dmn_value=>format_number( temp4 ) ).
    temp5 = 1.
    lv_third = temp5 / 3.
    cl_abap_unit_assert=>assert_equals( exp = `0.3333333333333333333333333333333333`
                                        act = zabaputil_cl_util_dmn_value=>format_number( lv_third ) ).

  ENDMETHOD.

  METHOD text.

    DATA temp6 TYPE zabaputil_cl_util_dmn_value=>ty_t_value.
    DATA temp7 LIKE LINE OF temp6.
    DATA lo_list TYPE REF TO zabaputil_cl_util_dmn_value.
    DATA temp8 TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.
    DATA temp9 LIKE LINE OF temp8.
    DATA lo_context TYPE REF TO zabaputil_cl_util_dmn_value.
    CLEAR temp6.
    INSERT zabaputil_cl_util_dmn_value=>number( 1 ) INTO TABLE temp6.
    INSERT zabaputil_cl_util_dmn_value=>string( `say "hi"` ) INTO TABLE temp6.
    INSERT zabaputil_cl_util_dmn_value=>null( ) INTO TABLE temp6.
    INSERT temp7 INTO TABLE temp6.
    lo_list = zabaputil_cl_util_dmn_value=>list( temp6 ).
    cl_abap_unit_assert=>assert_equals( exp = `[1, "say \"hi\"", null, null]`
                                        act = lo_list->to_string( ) ).

    CLEAR temp8.
    temp9-name = `Status`.
    temp9-value = zabaputil_cl_util_dmn_value=>string( `Approved` ).
    INSERT temp9 INTO TABLE temp8.
    temp9-name = `Valid`.
    temp9-value = zabaputil_cl_util_dmn_value=>boolean( abap_false ).
    INSERT temp9 INTO TABLE temp8.
    temp9-name = `Since`.
    temp9-value = zabaputil_cl_util_dmn_value=>date( '20240131' ).
    INSERT temp9 INTO TABLE temp8.
    lo_context = zabaputil_cl_util_dmn_value=>context( temp8 ).
    cl_abap_unit_assert=>assert_equals( exp = `{Status: "Approved", Valid: false, Since: date("2024-01-31")}`
                                        act = lo_context->to_string( ) ).

  ENDMETHOD.

  METHOD equals_null.

    DATA lo_null TYPE REF TO zabaputil_cl_util_dmn_value.
    lo_null = zabaputil_cl_util_dmn_value=>null( ).
    assert_equals( a   = lo_null
                   b   = zabaputil_cl_util_dmn_value=>null( )
                   exp = `true` ).
    assert_equals( a   = lo_null
                   b   = zabaputil_cl_util_dmn_value=>number( 0 )
                   exp = `false` ).
    assert_equals( a   = zabaputil_cl_util_dmn_value=>string( `` )
                   b   = lo_null
                   exp = `false` ).

  ENDMETHOD.

  METHOD equals_kinds.

    DATA temp10 TYPE decfloat34.
    temp10 = `1.0`.
    assert_equals( a   = zabaputil_cl_util_dmn_value=>number( temp10 )
                   b   = zabaputil_cl_util_dmn_value=>number( 1 )
                   exp = `true` ).
    assert_equals( a   = zabaputil_cl_util_dmn_value=>string( `a` )
                   b   = zabaputil_cl_util_dmn_value=>string( `A` )
                   exp = `false` ).
    assert_equals( a   = zabaputil_cl_util_dmn_value=>boolean( abap_true )
                   b   = zabaputil_cl_util_dmn_value=>boolean( abap_true )
                   exp = `true` ).
    assert_equals( a   = zabaputil_cl_util_dmn_value=>date( '20240131' )
                   b   = zabaputil_cl_util_dmn_value=>date( '20240201' )
                   exp = `false` ).
    " values of different kinds have no equality
    assert_equals( a   = zabaputil_cl_util_dmn_value=>number( 1 )
                   b   = zabaputil_cl_util_dmn_value=>string( `1` )
                   exp = `null` ).

  ENDMETHOD.

  METHOD equals_list.

    DATA temp11 TYPE zabaputil_cl_util_dmn_value=>ty_t_value.
    DATA lo_a TYPE REF TO zabaputil_cl_util_dmn_value.
    DATA temp13 TYPE zabaputil_cl_util_dmn_value=>ty_t_value.
    DATA lo_b TYPE REF TO zabaputil_cl_util_dmn_value.
    DATA temp15 TYPE zabaputil_cl_util_dmn_value=>ty_t_value.
    DATA lo_c TYPE REF TO zabaputil_cl_util_dmn_value.
    CLEAR temp11.
    INSERT zabaputil_cl_util_dmn_value=>number( 1 ) INTO TABLE temp11.
    INSERT zabaputil_cl_util_dmn_value=>number( 2 ) INTO TABLE temp11.
    lo_a = zabaputil_cl_util_dmn_value=>list( temp11 ).
    CLEAR temp13.
    INSERT zabaputil_cl_util_dmn_value=>number( 1 ) INTO TABLE temp13.
    INSERT zabaputil_cl_util_dmn_value=>number( 2 ) INTO TABLE temp13.
    lo_b = zabaputil_cl_util_dmn_value=>list( temp13 ).
    CLEAR temp15.
    INSERT zabaputil_cl_util_dmn_value=>number( 1 ) INTO TABLE temp15.
    lo_c = zabaputil_cl_util_dmn_value=>list( temp15 ).
    assert_equals( a   = lo_a
                   b   = lo_b
                   exp = `true` ).
    assert_equals( a   = lo_a
                   b   = lo_c
                   exp = `false` ).

  ENDMETHOD.

  METHOD equals_context.

    DATA temp17 TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.
    DATA temp18 LIKE LINE OF temp17.
    DATA lo_a TYPE REF TO zabaputil_cl_util_dmn_value.
    DATA temp19 TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.
    DATA temp20 LIKE LINE OF temp19.
    DATA lo_b TYPE REF TO zabaputil_cl_util_dmn_value.
    DATA temp21 TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.
    DATA temp22 LIKE LINE OF temp21.
    DATA lo_c TYPE REF TO zabaputil_cl_util_dmn_value.
    CLEAR temp17.
    temp18-name = `a`.
    temp18-value = zabaputil_cl_util_dmn_value=>number( 1 ).
    INSERT temp18 INTO TABLE temp17.
    temp18-name = `b`.
    temp18-value = zabaputil_cl_util_dmn_value=>string( `x` ).
    INSERT temp18 INTO TABLE temp17.
    lo_a = zabaputil_cl_util_dmn_value=>context( temp17 ).
    " the order of the entries does not count
    CLEAR temp19.
    temp20-name = `b`.
    temp20-value = zabaputil_cl_util_dmn_value=>string( `x` ).
    INSERT temp20 INTO TABLE temp19.
    temp20-name = `a`.
    temp20-value = zabaputil_cl_util_dmn_value=>number( 1 ).
    INSERT temp20 INTO TABLE temp19.
    lo_b = zabaputil_cl_util_dmn_value=>context( temp19 ).
    CLEAR temp21.
    temp22-name = `a`.
    temp22-value = zabaputil_cl_util_dmn_value=>number( 1 ).
    INSERT temp22 INTO TABLE temp21.
    temp22-name = `c`.
    temp22-value = zabaputil_cl_util_dmn_value=>string( `x` ).
    INSERT temp22 INTO TABLE temp21.
    lo_c = zabaputil_cl_util_dmn_value=>context( temp21 ).
    assert_equals( a   = lo_a
                   b   = lo_b
                   exp = `true` ).
    assert_equals( a   = lo_a
                   b   = lo_c
                   exp = `false` ).

  ENDMETHOD.

  METHOD compare.

    cl_abap_unit_assert=>assert_equals(
      exp = -1
      act = zabaputil_cl_util_dmn_value=>number( 1 )->compare( zabaputil_cl_util_dmn_value=>number( 2 ) ) ).
    cl_abap_unit_assert=>assert_equals(
      exp = 1
      act = zabaputil_cl_util_dmn_value=>string( `b` )->compare( zabaputil_cl_util_dmn_value=>string( `a` ) ) ).
    cl_abap_unit_assert=>assert_equals(
      exp = 0
      act = zabaputil_cl_util_dmn_value=>date( '20240131' )->compare( zabaputil_cl_util_dmn_value=>date( '20240131' ) ) ).
    cl_abap_unit_assert=>assert_equals(
      exp = zabaputil_cl_util_dmn_value=>cv_incomparable
      act = zabaputil_cl_util_dmn_value=>number( 1 )->compare( zabaputil_cl_util_dmn_value=>string( `1` ) ) ).
    cl_abap_unit_assert=>assert_equals(
      exp = zabaputil_cl_util_dmn_value=>cv_incomparable
      act = zabaputil_cl_util_dmn_value=>boolean( abap_true )->compare( zabaputil_cl_util_dmn_value=>boolean( abap_false ) ) ).

  ENDMETHOD.

  METHOD context.

    DATA temp23 TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.
    DATA temp24 LIKE LINE OF temp23.
    DATA lo_context TYPE REF TO zabaputil_cl_util_dmn_value.
    CLEAR temp23.
    CLEAR temp24.
    temp24-name = `a`.
    temp24-value = zabaputil_cl_util_dmn_value=>number( 1 ).
    INSERT temp24 INTO TABLE temp23.
    CLEAR temp24.
    temp24-name = `b`.
    INSERT temp24 INTO TABLE temp23.
    CLEAR temp24.
    temp24-name = `a`.
    temp24-value = zabaputil_cl_util_dmn_value=>number( 3 ).
    INSERT temp24 INTO TABLE temp23.
    lo_context = zabaputil_cl_util_dmn_value=>context( temp23 ).
    cl_abap_unit_assert=>assert_equals( exp = `{a: 3, b: null}`
                                        act = lo_context->to_string( ) ).
    cl_abap_unit_assert=>assert_true( lo_context->has( `b` ) ).
    cl_abap_unit_assert=>assert_false( lo_context->has( `c` ) ).
    cl_abap_unit_assert=>assert_true( lo_context->get( `c` )->is_null( ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_dmn_value=>number( 1 )->get( `a` )->is_null( ) ).

  ENDMETHOD.

  METHOD from_string.

    DATA temp25 TYPE string_table.
    DATA lt_text LIKE temp25.
    DATA lv_text LIKE LINE OF lt_text.
    DATA temp1 TYPE string_table.
    DATA temp27 LIKE temp1.
    CLEAR temp25.
    INSERT `null` INTO TABLE temp25.
    INSERT `true` INTO TABLE temp25.
    INSERT `false` INTO TABLE temp25.
    INSERT `-1500.25` INTO TABLE temp25.
    INSERT `0` INTO TABLE temp25.
    INSERT `"say \"hi\""` INTO TABLE temp25.
    INSERT `date("2024-01-31")` INTO TABLE temp25.
    INSERT `[]` INTO TABLE temp25.
    INSERT `{}` INTO TABLE temp25.
    INSERT `[1, "a", null, [true]]` INTO TABLE temp25.
    INSERT `{Status: "Approved", Order Amount: 1500, Lines: [{Quantity: 2}, {Quantity: 1}]}` INTO TABLE temp25.
    INSERT `{Order  Amount: 1500}` INTO TABLE temp25.
    lt_text = temp25.
    LOOP AT lt_text INTO lv_text.
      cl_abap_unit_assert=>assert_equals( exp = lv_text
                                          act = zabaputil_cl_util_dmn_value=>from_string( lv_text )->to_string( )
                                          msg = lv_text ).
    ENDLOOP.

    " other spellings of the same value
    cl_abap_unit_assert=>assert_equals( exp = `{a: 1.5, b: [1, 2]}`
                                        act = zabaputil_cl_util_dmn_value=>from_string( ` { "a" : 1.50 ,b:[ 1,2 ] } ` )->to_string( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1000`
                                        act = zabaputil_cl_util_dmn_value=>from_string( `1E3` )->to_string( ) ).

    " no value
    CLEAR temp1.
    INSERT `` INTO TABLE temp1.
    INSERT `[1, 2` INTO TABLE temp1.
    INSERT `{a 1}` INTO TABLE temp1.
    INSERT `1-2` INTO TABLE temp1.
    INSERT `"open` INTO TABLE temp1.
    INSERT `1 2` INTO TABLE temp1.
    INSERT `nothing` INTO TABLE temp1.
    temp27 = temp1.
    LOOP AT temp27 INTO lv_text.
      cl_abap_unit_assert=>assert_true( act = zabaputil_cl_util_dmn_value=>from_string( lv_text )->is_null( )
                                        msg = lv_text ).
    ENDLOOP.

  ENDMETHOD.

  METHOD quoted_names.

    DATA temp28 TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.
    DATA temp29 LIKE LINE OF temp28.
    DATA lo_context TYPE REF TO zabaputil_cl_util_dmn_value.
    CLEAR temp28.
    temp29-name = `a: b`.
    temp29-value = zabaputil_cl_util_dmn_value=>number( 1 ).
    INSERT temp29 INTO TABLE temp28.
    temp29-name = ``.
    temp29-value = zabaputil_cl_util_dmn_value=>number( 2 ).
    INSERT temp29 INTO TABLE temp28.
    lo_context = zabaputil_cl_util_dmn_value=>context( temp28 ).
    cl_abap_unit_assert=>assert_equals( exp = `{"a: b": 1, "": 2}`
                                        act = lo_context->to_string( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{"a: b": 1, "": 2}`
                                        act = zabaputil_cl_util_dmn_value=>from_string( lo_context->to_string( ) )->to_string( ) ).

  ENDMETHOD.

ENDCLASS.
