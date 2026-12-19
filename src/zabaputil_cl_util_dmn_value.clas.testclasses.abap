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

    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = zabaputil_cl_util_dmn_value=>format_number( 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1.5`
                                        act = zabaputil_cl_util_dmn_value=>format_number( CONV decfloat34( `1.50` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `-1500`
                                        act = zabaputil_cl_util_dmn_value=>format_number( CONV decfloat34( `-1500` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0.000001`
                                        act = zabaputil_cl_util_dmn_value=>format_number( CONV decfloat34( `0.000001` ) ) ).
    cl_abap_unit_assert=>assert_equals(
      exp = `1000000000000000000000`
      act = zabaputil_cl_util_dmn_value=>format_number( CONV decfloat34( `1000000000000000000000` ) ) ).
    DATA(lv_third) = CONV decfloat34( 1 ) / 3.
    cl_abap_unit_assert=>assert_equals( exp = `0.3333333333333333333333333333333333`
                                        act = zabaputil_cl_util_dmn_value=>format_number( lv_third ) ).

  ENDMETHOD.

  METHOD text.

    DATA(lo_list) = zabaputil_cl_util_dmn_value=>list( VALUE #(
                        ( zabaputil_cl_util_dmn_value=>number( 1 ) )
                        ( zabaputil_cl_util_dmn_value=>string( `say "hi"` ) )
                        ( zabaputil_cl_util_dmn_value=>null( ) )
                        ( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `[1, "say \"hi\"", null, null]`
                                        act = lo_list->to_string( ) ).

    DATA(lo_context) = zabaputil_cl_util_dmn_value=>context( VALUE #(
                           ( name = `Status` value = zabaputil_cl_util_dmn_value=>string( `Approved` ) )
                           ( name = `Valid` value = zabaputil_cl_util_dmn_value=>boolean( abap_false ) )
                           ( name = `Since` value = zabaputil_cl_util_dmn_value=>date( '20240131' ) ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{Status: "Approved", Valid: false, Since: date("2024-01-31")}`
                                        act = lo_context->to_string( ) ).

  ENDMETHOD.

  METHOD equals_null.

    DATA(lo_null) = zabaputil_cl_util_dmn_value=>null( ).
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

    assert_equals( a   = zabaputil_cl_util_dmn_value=>number( CONV decfloat34( `1.0` ) )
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

    DATA(lo_a) = zabaputil_cl_util_dmn_value=>list( VALUE #( ( zabaputil_cl_util_dmn_value=>number( 1 ) )
                                                             ( zabaputil_cl_util_dmn_value=>number( 2 ) ) ) ).
    DATA(lo_b) = zabaputil_cl_util_dmn_value=>list( VALUE #( ( zabaputil_cl_util_dmn_value=>number( 1 ) )
                                                             ( zabaputil_cl_util_dmn_value=>number( 2 ) ) ) ).
    DATA(lo_c) = zabaputil_cl_util_dmn_value=>list( VALUE #( ( zabaputil_cl_util_dmn_value=>number( 1 ) ) ) ).
    assert_equals( a   = lo_a
                   b   = lo_b
                   exp = `true` ).
    assert_equals( a   = lo_a
                   b   = lo_c
                   exp = `false` ).

  ENDMETHOD.

  METHOD equals_context.

    DATA(lo_a) = zabaputil_cl_util_dmn_value=>context( VALUE #(
                     ( name = `a` value = zabaputil_cl_util_dmn_value=>number( 1 ) )
                     ( name = `b` value = zabaputil_cl_util_dmn_value=>string( `x` ) ) ) ).
    " the order of the entries does not count
    DATA(lo_b) = zabaputil_cl_util_dmn_value=>context( VALUE #(
                     ( name = `b` value = zabaputil_cl_util_dmn_value=>string( `x` ) )
                     ( name = `a` value = zabaputil_cl_util_dmn_value=>number( 1 ) ) ) ).
    DATA(lo_c) = zabaputil_cl_util_dmn_value=>context( VALUE #(
                     ( name = `a` value = zabaputil_cl_util_dmn_value=>number( 1 ) )
                     ( name = `c` value = zabaputil_cl_util_dmn_value=>string( `x` ) ) ) ).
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

    DATA(lo_context) = zabaputil_cl_util_dmn_value=>context( VALUE #(
                           ( name = `a` value = zabaputil_cl_util_dmn_value=>number( 1 ) )
                           ( name = `b` )
                           ( name = `a` value = zabaputil_cl_util_dmn_value=>number( 3 ) ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{a: 3, b: null}`
                                        act = lo_context->to_string( ) ).
    cl_abap_unit_assert=>assert_true( lo_context->has( `b` ) ).
    cl_abap_unit_assert=>assert_false( lo_context->has( `c` ) ).
    cl_abap_unit_assert=>assert_true( lo_context->get( `c` )->is_null( ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_dmn_value=>number( 1 )->get( `a` )->is_null( ) ).

  ENDMETHOD.

  METHOD from_string.

    DATA(lt_text) = VALUE string_table(
      ( `null` ) ( `true` ) ( `false` ) ( `-1500.25` ) ( `0` ) ( `"say \"hi\""` ) ( `date("2024-01-31")` )
      ( `[]` ) ( `{}` ) ( `[1, "a", null, [true]]` )
      ( `{Status: "Approved", Order Amount: 1500, Lines: [{Quantity: 2}, {Quantity: 1}]}` )
      ( `{Order  Amount: 1500}` ) ).
    LOOP AT lt_text INTO DATA(lv_text).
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
    LOOP AT VALUE string_table( ( `` ) ( `[1, 2` ) ( `{a 1}` ) ( `1-2` ) ( `"open` ) ( `1 2` ) ( `nothing` ) ) INTO lv_text.
      cl_abap_unit_assert=>assert_true( act = zabaputil_cl_util_dmn_value=>from_string( lv_text )->is_null( )
                                        msg = lv_text ).
    ENDLOOP.

  ENDMETHOD.

  METHOD quoted_names.

    DATA(lo_context) = zabaputil_cl_util_dmn_value=>context( VALUE #(
                           ( name = `a: b` value = zabaputil_cl_util_dmn_value=>number( 1 ) )
                           ( name = `` value = zabaputil_cl_util_dmn_value=>number( 2 ) ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{"a: b": 1, "": 2}`
                                        act = lo_context->to_string( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{"a: b": 1, "": 2}`
                                        act = zabaputil_cl_util_dmn_value=>from_string( lo_context->to_string( ) )->to_string( ) ).

  ENDMETHOD.

ENDCLASS.
