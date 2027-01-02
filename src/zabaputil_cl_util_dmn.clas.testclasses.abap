CLASS ltcl_dmn DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_s_order,
        customer     TYPE string,
        order_amount TYPE p LENGTH 15 DECIMALS 2,
      END OF ty_s_order.

    "! The model of README: a decision table Discount over Customer and
    "! Order Amount, and a literal expression Net Amount that requires it
    METHODS model
      RETURNING
        VALUE(result) TYPE string.

    METHODS product FOR TESTING.
    METHODS readme FOR TESTING.
    METHODS pairs FOR TESTING.
    METHODS values FOR TESTING.
    METHODS chain FOR TESTING.
    METHODS messages FOR TESTING.
    METHODS no_input FOR TESTING.
    METHODS component_named_as_input FOR TESTING.
    METHODS no_model FOR TESTING.

ENDCLASS.


CLASS ltcl_dmn IMPLEMENTATION.

  METHOD model.

    result =
      |<?xml version="1.0" encoding="UTF-8"?>\n| &&
      |<definitions xmlns="https://www.omg.org/spec/DMN/20230324/MODEL/" id="discount" name="Discount"\n| &&
      |    namespace="https://example.com/dmn/discount">\n| &&
      |  <inputData id="i_customer" name="Customer"><variable name="Customer" typeRef="string"/></inputData>\n| &&
      |  <inputData id="i_amount" name="Order Amount"><variable name="Order Amount" typeRef="number"/></inputData>\n| &&
      |  <decision id="d_discount" name="Discount">\n| &&
      |    <variable name="Discount" typeRef="number"/>\n| &&
      |    <informationRequirement><requiredInput href="#i_customer"/></informationRequirement>\n| &&
      |    <informationRequirement><requiredInput href="#i_amount"/></informationRequirement>\n| &&
      |    <decisionTable hitPolicy="UNIQUE">\n| &&
      |      <input label="Customer"><inputExpression typeRef="string"><text>Customer</text></inputExpression></input>\n| &&
      |      <input label="Order Amount"><inputExpression typeRef="number"><text>Order Amount</text></inputExpression></input>\n| &&
      |      <output name="Discount" typeRef="number"/>\n| &&
      |      <rule><inputEntry><text>"Business"</text></inputEntry><inputEntry><text>&gt;= 1000</text></inputEntry>| &&
      |<outputEntry><text>0.10</text></outputEntry></rule>\n| &&
      |      <rule><inputEntry><text>"Business"</text></inputEntry><inputEntry><text>&lt; 1000</text></inputEntry>| &&
      |<outputEntry><text>0.05</text></outputEntry></rule>\n| &&
      |      <rule><inputEntry><text>"Private"</text></inputEntry><inputEntry><text>-</text></inputEntry>| &&
      |<outputEntry><text>0</text></outputEntry></rule>\n| &&
      |    </decisionTable>\n| &&
      |  </decision>\n| &&
      |  <decision id="d_net" name="Net Amount">\n| &&
      |    <variable name="Net Amount" typeRef="number"/>\n| &&
      |    <informationRequirement><requiredDecision href="#d_discount"/></informationRequirement>\n| &&
      |    <informationRequirement><requiredInput href="#i_amount"/></informationRequirement>\n| &&
      |    <literalExpression><text>Order Amount * (1 - Discount)</text></literalExpression>\n| &&
      |  </decision>\n| &&
      |</definitions>\n|.

  ENDMETHOD.

  METHOD product.

    cl_abap_unit_assert=>assert_equals( exp = `app-dmn`
                                        act = zabaputil_cl_util_dmn=>product ).

  ENDMETHOD.

  METHOD readme.

    DATA lo_dmn TYPE REF TO zabaputil_cl_util_dmn.
    DATA temp1 TYPE ty_s_order.
    DATA ls_result TYPE zabaputil_cl_util_dmn=>ty_s_result.
    DATA lv_discount TYPE p LENGTH 5 DECIMALS 2.
    lo_dmn = zabaputil_cl_util_dmn=>load( model( ) ).

    CLEAR temp1.
    temp1-customer = `Business`.
    temp1-order_amount = `1500.00`.
    ls_result = lo_dmn->evaluate( decision = `Discount`
                                        input    = temp1 ).

    ls_result-value->to_abap( CHANGING data = lv_discount ).
    cl_abap_unit_assert=>assert_equals( exp = `0.10`
                                        act = lv_discount ).
    cl_abap_unit_assert=>assert_initial( ls_result-t_message ).

  ENDMETHOD.

  METHOD pairs.

    DATA lo_dmn TYPE REF TO zabaputil_cl_util_dmn.
    DATA temp2 TYPE zabaputil_cl_util_dmn=>ty_t_pair.
    DATA temp3 LIKE LINE OF temp2.
    DATA ls_result TYPE zabaputil_cl_util_dmn=>ty_s_result.
    lo_dmn = zabaputil_cl_util_dmn=>load( model( ) ).

    CLEAR temp2.
    temp3-name = `Customer`.
    temp3-value = `"Business"`.
    INSERT temp3 INTO TABLE temp2.
    temp3-name = `Order Amount`.
    temp3-value = `999.99`.
    INSERT temp3 INTO TABLE temp2.
    ls_result = lo_dmn->evaluate_pairs(
      decision = `Discount`
      t_pair   = temp2 ).

    cl_abap_unit_assert=>assert_equals( exp = `0.05`
                                        act = ls_result-value->to_string( ) ).

  ENDMETHOD.

  METHOD values.

    DATA lo_dmn TYPE REF TO zabaputil_cl_util_dmn.
    DATA temp4 TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.
    DATA temp5 LIKE LINE OF temp4.
    DATA ls_result TYPE zabaputil_cl_util_dmn=>ty_s_result.
    lo_dmn = zabaputil_cl_util_dmn=>load( model( ) ).

    CLEAR temp4.
    temp5-name = `customer`.
    temp5-value = zabaputil_cl_util_dmn_value=>string( `Private` ).
    INSERT temp5 INTO TABLE temp4.
    temp5-name = `ORDER_AMOUNT`.
    temp5-value = zabaputil_cl_util_dmn_value=>number( 50 ).
    INSERT temp5 INTO TABLE temp4.
    ls_result = lo_dmn->evaluate_values(
      decision = `Discount`
      t_value  = temp4 ).

    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = ls_result-value->to_string( ) ).

  ENDMETHOD.

  METHOD chain.

    DATA lo_dmn TYPE REF TO zabaputil_cl_util_dmn.
    DATA temp6 TYPE ty_s_order.
    DATA ls_result TYPE zabaputil_cl_util_dmn=>ty_s_result.
    FIELD-SYMBOLS <temp7> LIKE LINE OF ls_result-t_decision.
    DATA temp8 LIKE sy-tabix.
    lo_dmn = zabaputil_cl_util_dmn=>load( model( ) ).

    CLEAR temp6.
    temp6-customer = `Business`.
    temp6-order_amount = `2000`.
    ls_result = lo_dmn->evaluate( decision = `Net Amount`
                                        input    = temp6 ).

    cl_abap_unit_assert=>assert_equals( exp = `1800`
                                        act = ls_result-value->to_string( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_result-t_decision ) ).
    temp8 = sy-tabix.
    READ TABLE ls_result-t_decision INDEX 1 ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Discount`
                                        act = <temp7>-name ).

  ENDMETHOD.

  METHOD messages.

    DATA lo_dmn TYPE REF TO zabaputil_cl_util_dmn.
    DATA temp9 TYPE zabaputil_cl_util_dmn=>ty_t_pair.
    DATA temp10 LIKE LINE OF temp9.
    DATA ls_result TYPE zabaputil_cl_util_dmn=>ty_s_result.
    FIELD-SYMBOLS <temp11> LIKE LINE OF ls_result-t_message.
    DATA temp12 LIKE sy-tabix.
    lo_dmn = zabaputil_cl_util_dmn=>load( model( ) ).

    " no rule for a customer that is neither: null, without a message;
    " a pair that is no FEEL: null and a message
    CLEAR temp9.
    temp10-name = `Customer`.
    temp10-value = `Example AG`.
    INSERT temp10 INTO TABLE temp9.
    temp10-name = `Order Amount`.
    temp10-value = `100`.
    INSERT temp10 INTO TABLE temp9.
    ls_result = lo_dmn->evaluate_pairs(
      decision = `Discount`
      t_pair   = temp9 ).

    cl_abap_unit_assert=>assert_true( ls_result-value->is_null( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( ls_result-t_message ) ).
    temp12 = sy-tabix.
    READ TABLE ls_result-t_message INDEX 1 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Customer`
                                        act = <temp11>-element ).

  ENDMETHOD.

  METHOD no_input.

    DATA ls_result TYPE zabaputil_cl_util_dmn=>ty_s_result.
    ls_result = zabaputil_cl_util_dmn=>load( model( ) )->evaluate( `Discount` ).
    cl_abap_unit_assert=>assert_true( ls_result-value->is_null( ) ).

  ENDMETHOD.

  METHOD component_named_as_input.

    " the input data Customer and the component customer of Order differ in
    " their case only: each keeps its own name
    DATA:
      BEGIN OF ls_input,
        customer TYPE string,
        BEGIN OF order,
          customer TYPE string,
        END OF order,
      END OF ls_input.

    DATA lo_dmn TYPE REF TO zabaputil_cl_util_dmn.
    DATA ls_result TYPE zabaputil_cl_util_dmn=>ty_s_result.
    lo_dmn = zabaputil_cl_util_dmn=>load(
      |<definitions xmlns="https://www.omg.org/spec/DMN/20230324/MODEL/" name="Names" namespace="n">\n| &&
      |  <itemDefinition name="tOrder">\n| &&
      |    <itemComponent name="customer"><typeRef>string</typeRef></itemComponent>\n| &&
      |  </itemDefinition>\n| &&
      |  <inputData id="i1" name="Customer"><variable name="Customer" typeRef="string"/></inputData>\n| &&
      |  <inputData id="i2" name="Order"><variable name="Order" typeRef="tOrder"/></inputData>\n| &&
      |  <decision id="d1" name="Both">\n| &&
      |    <informationRequirement><requiredInput href="#i1"/></informationRequirement>\n| &&
      |    <informationRequirement><requiredInput href="#i2"/></informationRequirement>\n| &&
      |    <literalExpression><text>Customer + "/" + Order.customer</text></literalExpression>\n| &&
      |  </decision>\n| &&
      |</definitions>| ).

    ls_input-customer       = `ACME GmbH`.
    ls_input-order-customer = `Example AG`.
    ls_result = lo_dmn->evaluate( decision = `Both`
                                        input    = ls_input ).

    cl_abap_unit_assert=>assert_equals( exp = `"ACME GmbH/Example AG"`
                                        act = ls_result-value->to_string( ) ).

  ENDMETHOD.

  METHOD no_model.

    TRY.
        zabaputil_cl_util_dmn=>load( `<order/>` ).
        cl_abap_unit_assert=>fail( `a file that is no DMN model raises` ).
      CATCH zabaputil_cx_util_dmn_error.
        RETURN.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
