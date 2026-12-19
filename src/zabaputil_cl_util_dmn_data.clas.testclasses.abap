CLASS ltcl_data DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_s_line,
        quantity TYPE i,
        item     TYPE string,
      END OF ty_s_line.
    TYPES ty_t_line TYPE STANDARD TABLE OF ty_s_line WITH DEFAULT KEY.
    TYPES:
      BEGIN OF ty_s_order,
        customer     TYPE string,
        order_amount TYPE p LENGTH 15 DECIMALS 2,
        express      TYPE abap_bool,
        ordered_on   TYPE d,
        region       TYPE c LENGTH 4,
        t_line       TYPE ty_t_line,
      END OF ty_s_order.

    METHODS numbers FOR TESTING.
    METHODS texts FOR TESTING.
    METHODS booleans FOR TESTING.
    METHODS dates FOR TESTING.
    METHODS structure FOR TESTING.
    METHODS structure_back FOR TESTING.
    METHODS table FOR TESTING.
    METHODS reference FOR TESTING.
    METHODS nulls FOR TESTING.
    METHODS mismatch FOR TESTING.
    METHODS normalize FOR TESTING.

ENDCLASS.


CLASS ltcl_data IMPLEMENTATION.

  METHOD numbers.

    DATA lv_int    TYPE i VALUE -7.
    DATA lv_packed TYPE p LENGTH 10 DECIMALS 3 VALUE `12.500`.
    DATA lv_float  TYPE f VALUE `0.5`.
    DATA lv_dec    TYPE decfloat34 VALUE `0.1`.
    DATA temp1 TYPE decfloat34.
    DATA lo_number TYPE REF TO zabaputil_cl_util_dmn_value.
    DATA lv_text TYPE string.

    cl_abap_unit_assert=>assert_equals( exp = `-7`
                                        act = zabaputil_cl_util_dmn_data=>from_abap( lv_int )->to_string( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `12.5`
                                        act = zabaputil_cl_util_dmn_data=>from_abap( lv_packed )->to_string( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0.5`
                                        act = zabaputil_cl_util_dmn_data=>from_abap( lv_float )->to_string( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0.1`
                                        act = zabaputil_cl_util_dmn_data=>from_abap( lv_dec )->to_string( ) ).

    temp1 = `1234.567`.
    lo_number = zabaputil_cl_util_dmn_value=>number( temp1 ).
    zabaputil_cl_util_dmn_data=>to_abap( EXPORTING value = lo_number
                                         CHANGING  data  = lv_packed ).
    cl_abap_unit_assert=>assert_equals( exp = `1234.567`
                                        act = lv_packed ).
    zabaputil_cl_util_dmn_data=>to_abap( EXPORTING value = lo_number
                                         CHANGING  data  = lv_int ).
    cl_abap_unit_assert=>assert_equals( exp = 1235
                                        act = lv_int ).
    zabaputil_cl_util_dmn_data=>to_abap( EXPORTING value = lo_number
                                         CHANGING  data  = lv_text ).
    cl_abap_unit_assert=>assert_equals( exp = `1234.567`
                                        act = lv_text ).

  ENDMETHOD.

  METHOD texts.

    DATA lv_string TYPE string VALUE `ACME GmbH`.
    DATA lv_char   TYPE c LENGTH 10 VALUE `Example`.

    cl_abap_unit_assert=>assert_equals( exp = `"ACME GmbH"`
                                        act = zabaputil_cl_util_dmn_data=>from_abap( lv_string )->to_string( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `"Example"`
                                        act = zabaputil_cl_util_dmn_data=>from_abap( lv_char )->to_string( ) ).

    zabaputil_cl_util_dmn_data=>to_abap( EXPORTING value = zabaputil_cl_util_dmn_value=>string( `Example AG` )
                                         CHANGING  data  = lv_string ).
    cl_abap_unit_assert=>assert_equals( exp = `Example AG`
                                        act = lv_string ).

  ENDMETHOD.

  METHOD booleans.

    DATA lv_bool TYPE abap_bool VALUE abap_true.
    DATA lv_text TYPE string.

    cl_abap_unit_assert=>assert_equals( exp = `true`
                                        act = zabaputil_cl_util_dmn_data=>from_abap( lv_bool )->to_string( ) ).
    zabaputil_cl_util_dmn_data=>to_abap( EXPORTING value = zabaputil_cl_util_dmn_value=>boolean( abap_false )
                                         CHANGING  data  = lv_bool ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = lv_bool ).
    zabaputil_cl_util_dmn_data=>to_abap( EXPORTING value = zabaputil_cl_util_dmn_value=>boolean( abap_true )
                                         CHANGING  data  = lv_text ).
    cl_abap_unit_assert=>assert_equals( exp = `true`
                                        act = lv_text ).

  ENDMETHOD.

  METHOD dates.

    DATA lv_date TYPE d VALUE '20240131'.
    DATA lv_text TYPE string.

    cl_abap_unit_assert=>assert_equals( exp = `date("2024-01-31")`
                                        act = zabaputil_cl_util_dmn_data=>from_abap( lv_date )->to_string( ) ).
    zabaputil_cl_util_dmn_data=>to_abap( EXPORTING value = zabaputil_cl_util_dmn_value=>date( '20250228' )
                                         CHANGING  data  = lv_date ).
    cl_abap_unit_assert=>assert_equals( exp = '20250228'
                                        act = lv_date ).
    zabaputil_cl_util_dmn_data=>to_abap( EXPORTING value = zabaputil_cl_util_dmn_value=>date( '20250228' )
                                         CHANGING  data  = lv_text ).
    cl_abap_unit_assert=>assert_equals( exp = `2025-02-28`
                                        act = lv_text ).

  ENDMETHOD.

  METHOD structure.

    DATA temp2 TYPE ty_s_order.
    DATA temp1 TYPE ltcl_data=>ty_t_line.
    DATA temp4 LIKE LINE OF temp1.
    DATA ls_order LIKE temp2.
    DATA temp3 TYPE string_table.
    DATA lo_value TYPE REF TO zabaputil_cl_util_dmn_value.
    CLEAR temp2.
    temp2-customer = `ACME GmbH`.
    temp2-order_amount = `1500.00`.
    temp2-express = abap_true.
    temp2-ordered_on = '20240131'.
    temp2-region = `EU`.
    CLEAR temp1.
    temp4-quantity = 2.
    temp4-item = `Pump`.
    INSERT temp4 INTO TABLE temp1.
    temp4-quantity = 1.
    temp4-item = `Valve`.
    INSERT temp4 INTO TABLE temp1.
    temp2-t_line = temp1.
    ls_order = temp2.

    CLEAR temp3.
    INSERT `Customer` INTO TABLE temp3.
    INSERT `Order Amount` INTO TABLE temp3.
    INSERT `Quantity` INTO TABLE temp3.
    lo_value = zabaputil_cl_util_dmn_data=>from_abap(
                         data   = ls_order
                         t_name = temp3 ).

    cl_abap_unit_assert=>assert_equals(
      exp = `{Customer: "ACME GmbH", Order Amount: 1500, express: true, ordered_on: date("2024-01-31"), ` &&
            `region: "EU", t_line: [{Quantity: 2, item: "Pump"}, {Quantity: 1, item: "Valve"}]}`
      act = lo_value->to_string( ) ).

  ENDMETHOD.

  METHOD structure_back.

    DATA ls_order TYPE ty_s_order.

    DATA temp5 TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.
    DATA temp6 LIKE LINE OF temp5.
    DATA temp8 TYPE decfloat34.
    DATA temp9 TYPE zabaputil_cl_util_dmn_value=>ty_t_value.
    DATA temp1 TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.
    DATA temp2 LIKE LINE OF temp1.
    DATA lo_value TYPE REF TO zabaputil_cl_util_dmn_value.
    DATA temp7 TYPE ty_s_order.
    DATA temp11 TYPE ltcl_data=>ty_t_line.
    DATA temp12 LIKE LINE OF temp11.
    CLEAR temp5.
    temp6-name = `Customer`.
    temp6-value = zabaputil_cl_util_dmn_value=>string( `Example AG` ).
    INSERT temp6 INTO TABLE temp5.
    temp6-name = `Order Amount`.
    temp8 = `99.5`.
    temp6-value = zabaputil_cl_util_dmn_value=>number( temp8 ).
    INSERT temp6 INTO TABLE temp5.
    temp6-name = `Unknown`.
    temp6-value = zabaputil_cl_util_dmn_value=>number( 1 ).
    INSERT temp6 INTO TABLE temp5.
    temp6-name = `t_line`.
    CLEAR temp9.
    CLEAR temp1.
    temp2-name = `quantity`.
    temp2-value = zabaputil_cl_util_dmn_value=>number( 3 ).
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `item`.
    temp2-value = zabaputil_cl_util_dmn_value=>string( `Pump` ).
    INSERT temp2 INTO TABLE temp1.
    INSERT zabaputil_cl_util_dmn_value=>context( temp1 ) INTO TABLE temp9.
    temp6-value = zabaputil_cl_util_dmn_value=>list( temp9 ).
    INSERT temp6 INTO TABLE temp5.
    lo_value = zabaputil_cl_util_dmn_value=>context( temp5 ).

    lo_value->to_abap( CHANGING data = ls_order ).

    CLEAR temp7.
    temp7-customer = `Example AG`.
    temp7-order_amount = `99.50`.
    CLEAR temp11.
    temp12-quantity = 3.
    temp12-item = `Pump`.
    INSERT temp12 INTO TABLE temp11.
    temp7-t_line = temp11.
    cl_abap_unit_assert=>assert_equals(
      exp = temp7
      act = ls_order ).

  ENDMETHOD.

  METHOD table.

    DATA lt_number TYPE STANDARD TABLE OF i WITH DEFAULT KEY.

    DATA temp8 LIKE lt_number.
    DATA lo_list TYPE REF TO zabaputil_cl_util_dmn_value.
    CLEAR temp8.
    INSERT 1 INTO TABLE temp8.
    INSERT 2 INTO TABLE temp8.
    INSERT 3 INTO TABLE temp8.
    lt_number = temp8.
    lo_list = zabaputil_cl_util_dmn_data=>from_abap( lt_number ).
    cl_abap_unit_assert=>assert_equals( exp = `[1, 2, 3]`
                                        act = lo_list->to_string( ) ).
    CLEAR lt_number.
    lo_list->to_abap( CHANGING data = lt_number ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_number ) ).

  ENDMETHOD.

  METHOD reference.

    DATA lr_number TYPE REF TO decfloat34.
    DATA lr_unbound TYPE REF TO data.
    CREATE DATA lr_number TYPE decfloat34.
    lr_number->* = 42.

    cl_abap_unit_assert=>assert_equals( exp = `42`
                                        act = zabaputil_cl_util_dmn_data=>from_abap( lr_number )->to_string( ) ).
    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_dmn_data=>from_abap( lr_unbound )->is_null( ) ).

  ENDMETHOD.

  METHOD nulls.

    DATA lv_date   TYPE d.
    DATA lv_number TYPE i VALUE 5.

    cl_abap_unit_assert=>assert_true( zabaputil_cl_util_dmn_data=>from_abap( lv_date )->is_null( ) ).
    zabaputil_cl_util_dmn_data=>to_abap( EXPORTING value = zabaputil_cl_util_dmn_value=>null( )
                                         CHANGING  data  = lv_number ).
    cl_abap_unit_assert=>assert_initial( lv_number ).

  ENDMETHOD.

  METHOD mismatch.

    DATA lv_number TYPE i VALUE 5.

    zabaputil_cl_util_dmn_data=>to_abap( EXPORTING value = zabaputil_cl_util_dmn_value=>string( `no number` )
                                         CHANGING  data  = lv_number ).
    cl_abap_unit_assert=>assert_initial( lv_number ).

  ENDMETHOD.

  METHOD normalize.

    cl_abap_unit_assert=>assert_equals( exp = `ORDERAMOUNT`
                                        act = zabaputil_cl_util_dmn_data=>normalize( `Order Amount` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ORDERAMOUNT`
                                        act = zabaputil_cl_util_dmn_data=>normalize( `ORDER_AMOUNT` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `ORDERAMOUNT`
                                        act = zabaputil_cl_util_dmn_data=>normalize( `order-amount` ) ).

  ENDMETHOD.

ENDCLASS.
