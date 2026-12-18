CLASS ltcl_data DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_s_line,
        quantity TYPE i,
        item     TYPE string,
      END OF ty_s_line.
    TYPES ty_t_line TYPE STANDARD TABLE OF ty_s_line WITH EMPTY KEY.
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

    cl_abap_unit_assert=>assert_equals( exp = `-7`
                                        act = zabaputil_cl_util_dmn_data=>from_abap( lv_int )->to_string( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `12.5`
                                        act = zabaputil_cl_util_dmn_data=>from_abap( lv_packed )->to_string( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0.5`
                                        act = zabaputil_cl_util_dmn_data=>from_abap( lv_float )->to_string( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0.1`
                                        act = zabaputil_cl_util_dmn_data=>from_abap( lv_dec )->to_string( ) ).

    DATA(lo_number) = zabaputil_cl_util_dmn_value=>number( CONV decfloat34( `1234.567` ) ).
    zabaputil_cl_util_dmn_data=>to_abap( EXPORTING value = lo_number
                                         CHANGING  data  = lv_packed ).
    cl_abap_unit_assert=>assert_equals( exp = `1234.567`
                                        act = lv_packed ).
    zabaputil_cl_util_dmn_data=>to_abap( EXPORTING value = lo_number
                                         CHANGING  data  = lv_int ).
    cl_abap_unit_assert=>assert_equals( exp = 1235
                                        act = lv_int ).
    DATA lv_text TYPE string.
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

    DATA(ls_order) = VALUE ty_s_order( customer     = `ACME GmbH`
                                       order_amount = `1500.00`
                                       express      = abap_true
                                       ordered_on   = '20240131'
                                       region       = `EU`
                                       t_line       = VALUE #( ( quantity = 2 item = `Pump` )
                                                               ( quantity = 1 item = `Valve` ) ) ).

    DATA(lo_value) = zabaputil_cl_util_dmn_data=>from_abap(
                         data   = ls_order
                         t_name = VALUE #( ( `Customer` ) ( `Order Amount` ) ( `Quantity` ) ) ).

    cl_abap_unit_assert=>assert_equals(
      exp = `{Customer: "ACME GmbH", Order Amount: 1500, express: true, ordered_on: date("2024-01-31"), ` &&
            `region: "EU", t_line: [{Quantity: 2, item: "Pump"}, {Quantity: 1, item: "Valve"}]}`
      act = lo_value->to_string( ) ).

  ENDMETHOD.

  METHOD structure_back.

    DATA ls_order TYPE ty_s_order.

    DATA(lo_value) = zabaputil_cl_util_dmn_value=>context( VALUE #(
      ( name = `Customer` value = zabaputil_cl_util_dmn_value=>string( `Example AG` ) )
      ( name = `Order Amount` value = zabaputil_cl_util_dmn_value=>number( CONV decfloat34( `99.5` ) ) )
      ( name = `Unknown` value = zabaputil_cl_util_dmn_value=>number( 1 ) )
      ( name = `t_line` value = zabaputil_cl_util_dmn_value=>list( VALUE #(
          ( zabaputil_cl_util_dmn_value=>context( VALUE #(
              ( name = `quantity` value = zabaputil_cl_util_dmn_value=>number( 3 ) )
              ( name = `item` value = zabaputil_cl_util_dmn_value=>string( `Pump` ) ) ) ) ) ) ) ) ) ).

    lo_value->to_abap( CHANGING data = ls_order ).

    cl_abap_unit_assert=>assert_equals(
      exp = VALUE ty_s_order( customer     = `Example AG`
                              order_amount = `99.50`
                              t_line       = VALUE #( ( quantity = 3 item = `Pump` ) ) )
      act = ls_order ).

  ENDMETHOD.

  METHOD table.

    DATA lt_number TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    lt_number = VALUE #( ( 1 ) ( 2 ) ( 3 ) ).
    DATA(lo_list) = zabaputil_cl_util_dmn_data=>from_abap( lt_number ).
    cl_abap_unit_assert=>assert_equals( exp = `[1, 2, 3]`
                                        act = lo_list->to_string( ) ).
    CLEAR lt_number.
    lo_list->to_abap( CHANGING data = lt_number ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_number ) ).

  ENDMETHOD.

  METHOD reference.

    DATA(lr_number) = NEW decfloat34( 42 ).
    DATA lr_unbound TYPE REF TO data.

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
