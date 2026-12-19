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
    DATA temp1 TYPE zabaputil_cl_util_dmn_model=>ty_t_input_data.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 TYPE zabaputil_cl_util_dmn_model=>ty_t_decision.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp5 TYPE zabaputil_cl_util_dmn_model=>ty_t_id.
    DATA temp7 TYPE zabaputil_cl_util_dmn_model=>ty_t_id.
    DATA temp9 TYPE zabaputil_cl_util_dmn_model=>ty_t_id.
    DATA temp6 TYPE zabaputil_cl_util_dmn_model=>ty_t_input.
    DATA temp8 LIKE LINE OF temp6.
    DATA temp10 TYPE zabaputil_cl_util_dmn_model=>ty_t_output.
    DATA temp12 LIKE LINE OF temp10.
    DATA temp13 TYPE zabaputil_cl_util_dmn_model=>ty_t_rule.
    DATA temp14 LIKE LINE OF temp13.
    DATA temp15 TYPE string_table.
    DATA temp17 TYPE string_table.
    DATA temp19 TYPE string_table.
    DATA temp21 TYPE string_table.
    DATA temp11 TYPE zabaputil_cl_util_dmn_model=>ty_t_id.

    CLEAR result.
    CLEAR temp1.
    temp2-id = `i_amount`.
    temp2-name = `Amount`.
    INSERT temp2 INTO TABLE temp1.
    temp2-id = `i_customer`.
    temp2-name = `Customer`.
    INSERT temp2 INTO TABLE temp1.
    result-t_input_data = temp1.
    CLEAR temp3.
    CLEAR temp4.
    temp4-id = `d_total`.
    temp4-name = `Total`.
    CLEAR temp5.
    INSERT `d_price` INTO TABLE temp5.
    INSERT `d_discount` INTO TABLE temp5.
    temp4-t_required_decision = temp5.
    temp4-kind = zabaputil_cl_util_dmn_model=>cs_kind-literal.
    temp4-text = `Price * (1 - Discount)`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-id = `d_discount`.
    temp4-name = `Discount`.
    CLEAR temp7.
    INSERT `d_price` INTO TABLE temp7.
    temp4-t_required_decision = temp7.
    CLEAR temp9.
    INSERT `i_customer` INTO TABLE temp9.
    temp4-t_required_input = temp9.
    temp4-kind = zabaputil_cl_util_dmn_model=>cs_kind-decision_table.
    CLEAR temp4-decision_table.
    temp4-decision_table-hit_policy = zabaputil_cl_util_dmn_model=>cs_hit_policy-first.
    CLEAR temp6.
    temp8-expression = `Customer`.
    INSERT temp8 INTO TABLE temp6.
    temp8-expression = `Price`.
    INSERT temp8 INTO TABLE temp6.
    temp4-decision_table-t_input = temp6.
    CLEAR temp10.
    temp12-name = `Discount`.
    INSERT temp12 INTO TABLE temp10.
    temp4-decision_table-t_output = temp10.
    CLEAR temp13.
    CLEAR temp15.
    INSERT `"Business"` INTO TABLE temp15.
    INSERT `>= 1000` INTO TABLE temp15.
    temp14-t_input_entry = temp15.
    CLEAR temp17.
    INSERT `0.1` INTO TABLE temp17.
    temp14-t_output_entry = temp17.
    INSERT temp14 INTO TABLE temp13.
    CLEAR temp19.
    INSERT `-` INTO TABLE temp19.
    INSERT `-` INTO TABLE temp19.
    temp14-t_input_entry = temp19.
    CLEAR temp21.
    INSERT `0` INTO TABLE temp21.
    temp14-t_output_entry = temp21.
    INSERT temp14 INTO TABLE temp13.
    temp4-decision_table-t_rule = temp13.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-id = `d_price`.
    temp4-name = `Price`.
    CLEAR temp11.
    INSERT `i_amount` INTO TABLE temp11.
    temp4-t_required_input = temp11.
    temp4-kind = zabaputil_cl_util_dmn_model=>cs_kind-literal.
    temp4-text = `Amount * 10`.
    INSERT temp4 INTO TABLE temp3.
    result-t_decision = temp3.

  ENDMETHOD.

  METHOD input.

    DATA temp1 TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.
    DATA temp2 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2-name = `Amount`.
    temp2-value = zabaputil_cl_util_dmn_value=>number( 150 ).
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `Customer`.
    temp2-value = zabaputil_cl_util_dmn_value=>string( `Business` ).
    INSERT temp2 INTO TABLE temp1.
    result = zabaputil_cl_util_dmn_value=>context( temp1 ).

  ENDMETHOD.

  METHOD three_decisions.

    DATA lo_graph TYPE REF TO zabaputil_cl_util_dmn_graph.
    CREATE OBJECT lo_graph TYPE zabaputil_cl_util_dmn_graph EXPORTING model = chain( ) input = input( ).
    cl_abap_unit_assert=>assert_equals( exp = `1350`
                                        act = lo_graph->evaluate( `Total` )->to_string( ) ).
    cl_abap_unit_assert=>assert_initial( lo_graph->feel( )->t_message ).

  ENDMETHOD.

  METHOD each_once.

    DATA lo_graph TYPE REF TO zabaputil_cl_util_dmn_graph.
    FIELD-SYMBOLS <temp3> LIKE LINE OF lo_graph->t_result.
    DATA temp4 LIKE sy-tabix.
    FIELD-SYMBOLS <temp5> LIKE LINE OF lo_graph->t_result.
    DATA temp6 LIKE sy-tabix.
    CREATE OBJECT lo_graph TYPE zabaputil_cl_util_dmn_graph EXPORTING model = chain( ) input = input( ).
    lo_graph->evaluate( `Total` ).
    " Price is required twice and evaluated once, before what requires it
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lo_graph->t_result ) ).
    temp4 = sy-tabix.
    READ TABLE lo_graph->t_result INDEX 1 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Price`
                                        act = <temp3>-name ).
    temp6 = sy-tabix.
    READ TABLE lo_graph->t_result INDEX 3 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Total`
                                        act = <temp5>-name ).

  ENDMETHOD.

  METHOD by_id.

    DATA lo_graph TYPE REF TO zabaputil_cl_util_dmn_graph.
    CREATE OBJECT lo_graph TYPE zabaputil_cl_util_dmn_graph EXPORTING model = chain( ) input = input( ).
    cl_abap_unit_assert=>assert_equals( exp = `0.1`
                                        act = lo_graph->evaluate( `d_discount` )->to_string( ) ).

  ENDMETHOD.

  METHOD cycle.

    DATA ls_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    FIELD-SYMBOLS <price> TYPE zabaputil_cl_util_dmn_model=>ty_s_decision.
    DATA lo_graph TYPE REF TO zabaputil_cl_util_dmn_graph.
    DATA lt_message TYPE zabaputil_cl_util_dmn_model=>ty_t_message.
    FIELD-SYMBOLS <temp7> LIKE LINE OF lt_message.
    DATA temp8 LIKE sy-tabix.
    ls_model = chain( ).
    READ TABLE ls_model-t_decision WITH KEY id = `d_price` ASSIGNING <price>.
    INSERT `d_total` INTO TABLE <price>-t_required_decision.
    <price>-text = `Amount * 10 + Total`.
    CREATE OBJECT lo_graph TYPE zabaputil_cl_util_dmn_graph EXPORTING model = ls_model input = input( ).
    cl_abap_unit_assert=>assert_equals( exp = `null`
                                        act = lo_graph->evaluate( `Total` )->to_string( ) ).
    lt_message = lo_graph->feel( )->t_message.
    temp8 = sy-tabix.
    READ TABLE lt_message INDEX 1 ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `CYCLE`
                                        act = <temp7>-code ).

  ENDMETHOD.

  METHOD missing.

    DATA ls_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    FIELD-SYMBOLS <total> TYPE zabaputil_cl_util_dmn_model=>ty_s_decision.
    DATA lo_graph TYPE REF TO zabaputil_cl_util_dmn_graph.
    DATA lt_message TYPE zabaputil_cl_util_dmn_model=>ty_t_message.
    FIELD-SYMBOLS <temp9> LIKE LINE OF lt_message.
    DATA temp10 LIKE sy-tabix.
    ls_model = chain( ).
    READ TABLE ls_model-t_decision WITH KEY id = `d_total` ASSIGNING <total>.
    INSERT `d_gone` INTO TABLE <total>-t_required_decision.
    CREATE OBJECT lo_graph TYPE zabaputil_cl_util_dmn_graph EXPORTING model = ls_model input = input( ).
    lo_graph->evaluate( `Total` ).
    lt_message = lo_graph->feel( )->t_message.
    temp10 = sy-tabix.
    READ TABLE lt_message INDEX 1 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `MISSING_REQUIREMENT`
                                        act = <temp9>-code ).

  ENDMETHOD.

  METHOD unknown.

    DATA lo_graph TYPE REF TO zabaputil_cl_util_dmn_graph.
    DATA lt_message TYPE zabaputil_cl_util_dmn_model=>ty_t_message.
    FIELD-SYMBOLS <temp11> LIKE LINE OF lt_message.
    DATA temp12 LIKE sy-tabix.
    CREATE OBJECT lo_graph TYPE zabaputil_cl_util_dmn_graph EXPORTING MODEL = chain( ).
    cl_abap_unit_assert=>assert_true( lo_graph->evaluate( `Nothing` )->is_null( ) ).
    lt_message = lo_graph->feel( )->t_message.
    temp12 = sy-tabix.
    READ TABLE lt_message INDEX 1 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `UNKNOWN_DECISION`
                                        act = <temp11>-code ).

  ENDMETHOD.

  METHOD unsupported.

    DATA ls_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    FIELD-SYMBOLS <price> TYPE zabaputil_cl_util_dmn_model=>ty_s_decision.
    DATA lo_graph TYPE REF TO zabaputil_cl_util_dmn_graph.
    DATA lt_message TYPE zabaputil_cl_util_dmn_model=>ty_t_message.
    FIELD-SYMBOLS <temp13> LIKE LINE OF lt_message.
    DATA temp14 LIKE sy-tabix.
    ls_model = chain( ).
    READ TABLE ls_model-t_decision WITH KEY id = `d_price` ASSIGNING <price>.
    <price>-kind = `context`.
    CREATE OBJECT lo_graph TYPE zabaputil_cl_util_dmn_graph EXPORTING model = ls_model input = input( ).
    cl_abap_unit_assert=>assert_true( lo_graph->evaluate( `Price` )->is_null( ) ).
    lt_message = lo_graph->feel( )->t_message.
    temp14 = sy-tabix.
    READ TABLE lt_message INDEX 1 ASSIGNING <temp13>.
    sy-tabix = temp14.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `UNSUPPORTED`
                                        act = <temp13>-code ).

  ENDMETHOD.

  METHOD no_input.

    " an input data not handed in is null
    DATA lo_graph TYPE REF TO zabaputil_cl_util_dmn_graph.
    CREATE OBJECT lo_graph TYPE zabaputil_cl_util_dmn_graph EXPORTING MODEL = chain( ).
    cl_abap_unit_assert=>assert_true( lo_graph->evaluate( `Price` )->is_null( ) ).
    cl_abap_unit_assert=>assert_initial( lo_graph->feel( )->t_message ).

  ENDMETHOD.

ENDCLASS.
