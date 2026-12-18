CLASS ltcl_graph DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    "! Price -> Discount -> Total over the input data Amount and Customer
    METHODS chain
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.

    METHODS input
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    METHODS three_decisions FOR TESTING.
    METHODS each_once FOR TESTING.
    METHODS by_id FOR TESTING.
    METHODS cycle FOR TESTING.
    METHODS missing FOR TESTING.
    METHODS unknown FOR TESTING.
    METHODS unsupported FOR TESTING.
    METHODS no_input FOR TESTING.

ENDCLASS.


CLASS ltcl_graph IMPLEMENTATION.

  METHOD chain.

    result = VALUE #(
      t_input_data = VALUE #( ( id = `i_amount` name = `Amount` )
                              ( id = `i_customer` name = `Customer` ) )
      t_decision   = VALUE #(
        ( id                  = `d_total`
          name                = `Total`
          t_required_decision = VALUE #( ( `d_price` ) ( `d_discount` ) )
          kind                = zabaputil_cl_util_dmn_model=>cs_kind-literal
          text                = `Price * (1 - Discount)` )
        ( id                  = `d_discount`
          name                = `Discount`
          t_required_decision = VALUE #( ( `d_price` ) )
          t_required_input    = VALUE #( ( `i_customer` ) )
          kind                = zabaputil_cl_util_dmn_model=>cs_kind-decision_table
          decision_table      = VALUE #(
            hit_policy = zabaputil_cl_util_dmn_model=>cs_hit_policy-first
            t_input    = VALUE #( ( expression = `Customer` ) ( expression = `Price` ) )
            t_output   = VALUE #( ( name = `Discount` ) )
            t_rule     = VALUE #( ( t_input_entry  = VALUE #( ( `"Business"` ) ( `>= 1000` ) )
                                    t_output_entry = VALUE #( ( `0.1` ) ) )
                                  ( t_input_entry  = VALUE #( ( `-` ) ( `-` ) )
                                    t_output_entry = VALUE #( ( `0` ) ) ) ) ) )
        ( id               = `d_price`
          name             = `Price`
          t_required_input = VALUE #( ( `i_amount` ) )
          kind             = zabaputil_cl_util_dmn_model=>cs_kind-literal
          text             = `Amount * 10` ) ) ).

  ENDMETHOD.

  METHOD input.

    result = zabaputil_cl_util_dmn_value=>context( VALUE #(
                 ( name = `Amount` value = zabaputil_cl_util_dmn_value=>number( 150 ) )
                 ( name = `Customer` value = zabaputil_cl_util_dmn_value=>string( `Business` ) ) ) ).

  ENDMETHOD.

  METHOD three_decisions.

    DATA(lo_graph) = NEW zabaputil_cl_util_dmn_graph( model = chain( )
                                                      input = input( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1350`
                                        act = lo_graph->evaluate( `Total` )->to_string( ) ).
    cl_abap_unit_assert=>assert_initial( lo_graph->feel( )->t_message ).

  ENDMETHOD.

  METHOD each_once.

    DATA(lo_graph) = NEW zabaputil_cl_util_dmn_graph( model = chain( )
                                                      input = input( ) ).
    lo_graph->evaluate( `Total` ).
    " Price is required twice and evaluated once, before what requires it
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lo_graph->t_result ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Price`
                                        act = lo_graph->t_result[ 1 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = `Total`
                                        act = lo_graph->t_result[ 3 ]-name ).

  ENDMETHOD.

  METHOD by_id.

    DATA(lo_graph) = NEW zabaputil_cl_util_dmn_graph( model = chain( )
                                                      input = input( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0.1`
                                        act = lo_graph->evaluate( `d_discount` )->to_string( ) ).

  ENDMETHOD.

  METHOD cycle.

    DATA(ls_model) = chain( ).
    ASSIGN ls_model-t_decision[ id = `d_price` ] TO FIELD-SYMBOL(<price>).
    INSERT `d_total` INTO TABLE <price>-t_required_decision.
    <price>-text = `Amount * 10 + Total`.
    DATA(lo_graph) = NEW zabaputil_cl_util_dmn_graph( model = ls_model
                                                      input = input( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `null`
                                        act = lo_graph->evaluate( `Total` )->to_string( ) ).
    DATA(lt_message) = lo_graph->feel( )->t_message.
    cl_abap_unit_assert=>assert_equals( exp = `CYCLE`
                                        act = lt_message[ 1 ]-code ).

  ENDMETHOD.

  METHOD missing.

    DATA(ls_model) = chain( ).
    ASSIGN ls_model-t_decision[ id = `d_total` ] TO FIELD-SYMBOL(<total>).
    INSERT `d_gone` INTO TABLE <total>-t_required_decision.
    DATA(lo_graph) = NEW zabaputil_cl_util_dmn_graph( model = ls_model
                                                      input = input( ) ).
    lo_graph->evaluate( `Total` ).
    DATA(lt_message) = lo_graph->feel( )->t_message.
    cl_abap_unit_assert=>assert_equals( exp = `MISSING_REQUIREMENT`
                                        act = lt_message[ 1 ]-code ).

  ENDMETHOD.

  METHOD unknown.

    DATA(lo_graph) = NEW zabaputil_cl_util_dmn_graph( model = chain( ) ).
    cl_abap_unit_assert=>assert_true( lo_graph->evaluate( `Nothing` )->is_null( ) ).
    DATA(lt_message) = lo_graph->feel( )->t_message.
    cl_abap_unit_assert=>assert_equals( exp = `UNKNOWN_DECISION`
                                        act = lt_message[ 1 ]-code ).

  ENDMETHOD.

  METHOD unsupported.

    DATA(ls_model) = chain( ).
    ASSIGN ls_model-t_decision[ id = `d_price` ] TO FIELD-SYMBOL(<price>).
    <price>-kind = `context`.
    DATA(lo_graph) = NEW zabaputil_cl_util_dmn_graph( model = ls_model
                                                      input = input( ) ).
    cl_abap_unit_assert=>assert_true( lo_graph->evaluate( `Price` )->is_null( ) ).
    DATA(lt_message) = lo_graph->feel( )->t_message.
    cl_abap_unit_assert=>assert_equals( exp = `UNSUPPORTED`
                                        act = lt_message[ 1 ]-code ).

  ENDMETHOD.

  METHOD no_input.

    " an input data not handed in is null
    DATA(lo_graph) = NEW zabaputil_cl_util_dmn_graph( model = chain( ) ).
    cl_abap_unit_assert=>assert_true( lo_graph->evaluate( `Price` )->is_null( ) ).
    cl_abap_unit_assert=>assert_initial( lo_graph->feel( )->t_message ).

  ENDMETHOD.

ENDCLASS.
