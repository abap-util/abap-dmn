CLASS ltcl_parse DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PUBLIC SECTION.
    "! A model of this repository's own: a decision table, a literal
    "! expression that requires it, input data, item definitions, a
    "! business knowledge model and a diagram
    CLASS-METHODS model
      IMPORTING
        namespace     TYPE string DEFAULT `https://www.omg.org/spec/DMN/20230324/MODEL/`
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
    METHODS definitions FOR TESTING.
    METHODS input_data FOR TESTING.
    METHODS requirements FOR TESTING.
    METHODS literal_expression FOR TESTING.
    METHODS decision_table FOR TESTING.
    METHODS rules FOR TESTING.
    METHODS item_definitions FOR TESTING.
    METHODS skipped FOR TESTING.
    METHODS no_dmn FOR TESTING.
    METHODS versions FOR TESTING.
    METHODS no_version FOR TESTING.
    METHODS unknown_kind FOR TESTING.

ENDCLASS.


CLASS ltcl_parse IMPLEMENTATION.

  METHOD model.

    result =
      |<?xml version="1.0" encoding="UTF-8"?>\n| &&
      |<definitions xmlns="{ namespace }" xmlns:dmndi="https://www.omg.org/spec/DMN/20230324/DMNDI/"\n| &&
      |    xmlns:dc="http://www.omg.org/spec/DMN/20180521/DC/"\n| &&
      |    id="d_discount" name="Discount" namespace="https://example.com/dmn/discount">\n| &&
      |  <itemDefinition id="t_customer" name="tCustomer">\n| &&
      |    <typeRef>string</typeRef>\n| &&
      |    <allowedValues><text>"Business","Private"</text></allowedValues>\n| &&
      |  </itemDefinition>\n| &&
      |  <itemDefinition name="tOrder">\n| &&
      |    <itemComponent name="Amount"><typeRef>number</typeRef></itemComponent>\n| &&
      |    <itemComponent name="Lines" isCollection="true">\n| &&
      |      <itemComponent name="Quantity"><typeRef>number</typeRef></itemComponent>\n| &&
      |    </itemComponent>\n| &&
      |  </itemDefinition>\n| &&
      |  <inputData id="i_customer" name="Customer">\n| &&
      |    <variable name="Customer" typeRef="tCustomer"/>\n| &&
      |  </inputData>\n| &&
      |  <inputData id="i_amount" name="Order Amount">\n| &&
      |    <variable name="Order Amount" typeRef="number"/>\n| &&
      |  </inputData>\n| &&
      |  <decision id="d_disc" name="Discount">\n| &&
      |    <description>The discount of an order</description>\n| &&
      |    <variable name="Discount" typeRef="number"/>\n| &&
      |    <informationRequirement id="ir1"><requiredInput href="#i_customer"/></informationRequirement>\n| &&
      |    <informationRequirement id="ir2"><requiredInput href="#i_amount"/></informationRequirement>\n| &&
      |    <decisionTable id="dt_disc" hitPolicy="COLLECT" aggregation="SUM" outputLabel="Discount">\n| &&
      |      <input id="in1" label="Customer">\n| &&
      |        <inputExpression typeRef="string"><text>Customer</text></inputExpression>\n| &&
      |        <inputValues><text>"Business","Private"</text></inputValues>\n| &&
      |      </input>\n| &&
      |      <input id="in2">\n| &&
      |        <inputExpression typeRef="number"><text>Order Amount</text></inputExpression>\n| &&
      |      </input>\n| &&
      |      <output id="out1" name="Discount" typeRef="number">\n| &&
      |        <defaultOutputEntry><text>0</text></defaultOutputEntry>\n| &&
      |      </output>\n| &&
      |      <annotation name="Why"/>\n| &&
      |      <rule id="r1">\n| &&
      |        <inputEntry><text>"Business"</text></inputEntry>\n| &&
      |        <inputEntry><text>&gt;= 1000</text></inputEntry>\n| &&
      |        <outputEntry><text>0.10</text></outputEntry>\n| &&
      |        <annotationEntry><text>large orders</text></annotationEntry>\n| &&
      |      </rule>\n| &&
      |      <rule id="r2">\n| &&
      |        <inputEntry><text>"Business"</text></inputEntry>\n| &&
      |        <inputEntry><text>&lt; 1000</text></inputEntry>\n| &&
      |        <outputEntry><text>0.05</text></outputEntry>\n| &&
      |        <annotationEntry><text></text></annotationEntry>\n| &&
      |      </rule>\n| &&
      |    </decisionTable>\n| &&
      |  </decision>\n| &&
      |  <decision id="d_msg" name="Message">\n| &&
      |    <variable name="Message" typeRef="string"/>\n| &&
      |    <informationRequirement id="ir3"><requiredDecision href="#d_disc"/></informationRequirement>\n| &&
      |    <knowledgeRequirement id="kr1"><requiredKnowledge href="#b_round"/></knowledgeRequirement>\n| &&
      |    <literalExpression><text>"Discount: " + string(Discount)</text></literalExpression>\n| &&
      |  </decision>\n| &&
      |  <businessKnowledgeModel id="b_round" name="Round"/>\n| &&
      |  <dmndi:DMNDI><dmndi:DMNDiagram><dmndi:DMNShape dmnElementRef="d_disc">| &&
      |<dc:Bounds height="80" width="180" x="150" y="80"/></dmndi:DMNShape></dmndi:DMNDiagram></dmndi:DMNDI>\n| &&
      |</definitions>\n|.

  ENDMETHOD.

  METHOD definitions.

    DATA ls_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    ls_model = zabaputil_cl_util_dmn_parse=>parse( model( ) ).

    cl_abap_unit_assert=>assert_equals( exp = `d_discount`
                                        act = ls_model-id ).
    cl_abap_unit_assert=>assert_equals( exp = `Discount`
                                        act = ls_model-name ).
    cl_abap_unit_assert=>assert_equals( exp = `https://example.com/dmn/discount`
                                        act = ls_model-namespace ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_model-t_decision ) ).

  ENDMETHOD.

  METHOD input_data.

    DATA ls_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    DATA temp1 TYPE zabaputil_cl_util_dmn_model=>ty_t_input_data.
    DATA temp2 LIKE LINE OF temp1.
    ls_model = zabaputil_cl_util_dmn_parse=>parse( model( ) ).

    CLEAR temp1.
    temp2-id = `i_customer`.
    temp2-name = `Customer`.
    temp2-type_ref = `tCustomer`.
    INSERT temp2 INTO TABLE temp1.
    temp2-id = `i_amount`.
    temp2-name = `Order Amount`.
    temp2-type_ref = `number`.
    INSERT temp2 INTO TABLE temp1.
    cl_abap_unit_assert=>assert_equals(
      exp = temp1
      act = ls_model-t_input_data ).

  ENDMETHOD.

  METHOD requirements.

    DATA ls_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    DATA ls_discount TYPE zabaputil_cl_util_dmn_model=>ty_s_decision.
    FIELD-SYMBOLS <temp1> LIKE LINE OF ls_model-t_decision.
    DATA temp2 LIKE sy-tabix.
    DATA ls_message TYPE zabaputil_cl_util_dmn_model=>ty_s_decision.
    FIELD-SYMBOLS <temp3> LIKE LINE OF ls_model-t_decision.
    DATA temp4 LIKE sy-tabix.
    DATA temp3 TYPE string_table.
    DATA temp5 TYPE string_table.
    DATA temp7 TYPE string_table.
    ls_model = zabaputil_cl_util_dmn_parse=>parse( model( ) ).
    temp2 = sy-tabix.
    READ TABLE ls_model-t_decision INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_discount = <temp1>.
    temp4 = sy-tabix.
    READ TABLE ls_model-t_decision INDEX 2 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_message = <temp3>.

    CLEAR temp3.
    INSERT `i_customer` INTO TABLE temp3.
    INSERT `i_amount` INTO TABLE temp3.
    cl_abap_unit_assert=>assert_equals( exp = temp3
                                        act = ls_discount-t_required_input ).
    cl_abap_unit_assert=>assert_initial( ls_discount-t_required_decision ).
    CLEAR temp5.
    INSERT `d_disc` INTO TABLE temp5.
    cl_abap_unit_assert=>assert_equals( exp = temp5
                                        act = ls_message-t_required_decision ).
    CLEAR temp7.
    INSERT `b_round` INTO TABLE temp7.
    cl_abap_unit_assert=>assert_equals( exp = temp7
                                        act = ls_message-t_required_knowledge ).

  ENDMETHOD.

  METHOD literal_expression.

    DATA ls_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    DATA ls_message TYPE zabaputil_cl_util_dmn_model=>ty_s_decision.
    FIELD-SYMBOLS <temp5> LIKE LINE OF ls_model-t_decision.
    DATA temp6 LIKE sy-tabix.
    ls_model = zabaputil_cl_util_dmn_parse=>parse( model( ) ).
    temp6 = sy-tabix.
    READ TABLE ls_model-t_decision INDEX 2 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_message = <temp5>.

    cl_abap_unit_assert=>assert_equals( exp = `Message`
                                        act = ls_message-name ).
    cl_abap_unit_assert=>assert_equals( exp = `string`
                                        act = ls_message-type_ref ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_dmn_model=>cs_kind-literal
                                        act = ls_message-kind ).
    cl_abap_unit_assert=>assert_equals( exp = `"Discount: " + string(Discount)`
                                        act = ls_message-text ).

  ENDMETHOD.

  METHOD decision_table.

    DATA ls_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    DATA ls_discount TYPE zabaputil_cl_util_dmn_model=>ty_s_decision.
    FIELD-SYMBOLS <temp7> LIKE LINE OF ls_model-t_decision.
    DATA temp8 LIKE sy-tabix.
    DATA ls_table LIKE ls_discount-decision_table.
    DATA temp9 TYPE zabaputil_cl_util_dmn_model=>ty_t_input.
    DATA temp10 LIKE LINE OF temp9.
    DATA temp11 TYPE zabaputil_cl_util_dmn_model=>ty_t_output.
    DATA temp12 LIKE LINE OF temp11.
    DATA temp13 TYPE string_table.
    ls_model = zabaputil_cl_util_dmn_parse=>parse( model( ) ).
    temp8 = sy-tabix.
    READ TABLE ls_model-t_decision INDEX 1 ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_discount = <temp7>.
    ls_table = ls_discount-decision_table.

    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_dmn_model=>cs_kind-decision_table
                                        act = ls_discount-kind ).
    cl_abap_unit_assert=>assert_equals( exp = `number`
                                        act = ls_discount-type_ref ).
    cl_abap_unit_assert=>assert_equals( exp = `COLLECT`
                                        act = ls_table-hit_policy ).
    cl_abap_unit_assert=>assert_equals( exp = `SUM`
                                        act = ls_table-aggregation ).
    cl_abap_unit_assert=>assert_equals( exp = `Discount`
                                        act = ls_table-output_label ).
    CLEAR temp9.
    CLEAR temp10.
    temp10-id = `in1`.
    temp10-label = `Customer`.
    temp10-expression = `Customer`.
    temp10-type_ref = `string`.
    temp10-input_values = `"Business","Private"`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-id = `in2`.
    temp10-label = `Order Amount`.
    temp10-expression = `Order Amount`.
    temp10-type_ref = `number`.
    INSERT temp10 INTO TABLE temp9.
    cl_abap_unit_assert=>assert_equals(
      exp = temp9
      act = ls_table-t_input ).
    CLEAR temp11.
    temp12-id = `out1`.
    temp12-name = `Discount`.
    temp12-type_ref = `number`.
    temp12-default_output = `0`.
    INSERT temp12 INTO TABLE temp11.
    cl_abap_unit_assert=>assert_equals(
      exp = temp11
      act = ls_table-t_output ).
    CLEAR temp13.
    INSERT `Why` INTO TABLE temp13.
    cl_abap_unit_assert=>assert_equals( exp = temp13
                                        act = ls_table-t_annotation ).

  ENDMETHOD.

  METHOD rules.

    DATA ls_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    DATA ls_table TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    FIELD-SYMBOLS <temp9> LIKE LINE OF ls_model-t_decision.
    DATA temp10 LIKE sy-tabix.
    DATA temp15 TYPE zabaputil_cl_util_dmn_model=>ty_t_rule.
    DATA temp16 LIKE LINE OF temp15.
    DATA temp11 TYPE string_table.
    DATA temp13 TYPE string_table.
    DATA temp17 TYPE string_table.
    DATA temp19 TYPE string_table.
    DATA temp21 TYPE string_table.
    DATA temp23 TYPE string_table.
    ls_model = zabaputil_cl_util_dmn_parse=>parse( model( ) ).
    temp10 = sy-tabix.
    READ TABLE ls_model-t_decision INDEX 1 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_table = <temp9>-decision_table.

    CLEAR temp15.
    temp16-id = `r1`.
    CLEAR temp11.
    INSERT `"Business"` INTO TABLE temp11.
    INSERT `>= 1000` INTO TABLE temp11.
    temp16-t_input_entry = temp11.
    CLEAR temp13.
    INSERT `0.10` INTO TABLE temp13.
    temp16-t_output_entry = temp13.
    CLEAR temp17.
    INSERT `large orders` INTO TABLE temp17.
    temp16-t_annotation = temp17.
    INSERT temp16 INTO TABLE temp15.
    temp16-id = `r2`.
    CLEAR temp19.
    INSERT `"Business"` INTO TABLE temp19.
    INSERT `< 1000` INTO TABLE temp19.
    temp16-t_input_entry = temp19.
    CLEAR temp21.
    INSERT `0.05` INTO TABLE temp21.
    temp16-t_output_entry = temp21.
    CLEAR temp23.
    INSERT `` INTO TABLE temp23.
    temp16-t_annotation = temp23.
    INSERT temp16 INTO TABLE temp15.
    cl_abap_unit_assert=>assert_equals(
      exp = temp15
      act = ls_table-t_rule ).

  ENDMETHOD.

  METHOD item_definitions.

    DATA ls_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    DATA temp17 TYPE zabaputil_cl_util_dmn_model=>ty_t_item_definition.
    DATA temp18 LIKE LINE OF temp17.
    ls_model = zabaputil_cl_util_dmn_parse=>parse( model( ) ).

    CLEAR temp17.
    CLEAR temp18.
    temp18-id = `t_customer`.
    temp18-name = `tCustomer`.
    temp18-type_ref = `string`.
    temp18-allowed_values = `"Business","Private"`.
    INSERT temp18 INTO TABLE temp17.
    CLEAR temp18.
    temp18-name = `tOrder`.
    INSERT temp18 INTO TABLE temp17.
    CLEAR temp18.
    temp18-name = `Amount`.
    temp18-parent = `tOrder`.
    temp18-type_ref = `number`.
    INSERT temp18 INTO TABLE temp17.
    CLEAR temp18.
    temp18-name = `Lines`.
    temp18-parent = `tOrder`.
    temp18-is_collection = abap_true.
    INSERT temp18 INTO TABLE temp17.
    CLEAR temp18.
    temp18-name = `Quantity`.
    temp18-parent = `tOrder.Lines`.
    temp18-type_ref = `number`.
    INSERT temp18 INTO TABLE temp17.
    cl_abap_unit_assert=>assert_equals(
      exp = temp17
      act = ls_model-t_item_definition ).

  ENDMETHOD.

  METHOD skipped.

    DATA ls_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    DATA temp19 TYPE string_table.
    ls_model = zabaputil_cl_util_dmn_parse=>parse( model( ) ).

    CLEAR temp19.
    INSERT `businessKnowledgeModel` INTO TABLE temp19.
    cl_abap_unit_assert=>assert_equals( exp = temp19
                                        act = ls_model-t_skipped ).

  ENDMETHOD.

  METHOD no_dmn.
        DATA lx_error TYPE REF TO zabaputil_cx_util_dmn_error.

    TRY.
        zabaputil_cl_util_dmn_parse=>parse( `<order><amount>1</amount></order>` ).
        cl_abap_unit_assert=>fail( `a file that is no DMN model raises` ).
      CATCH zabaputil_cx_util_dmn_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( act = lx_error->get_text( )
                                             exp = `DMN_NO_MODEL*` ).
    ENDTRY.

    TRY.
        zabaputil_cl_util_dmn_parse=>parse( `<definitions><decision>` ).
        cl_abap_unit_assert=>fail( `XML that is not well-formed raises` ).
      CATCH zabaputil_cx_util_dmn_error.
        RETURN.
    ENDTRY.

  ENDMETHOD.

  METHOD versions.

    cl_abap_unit_assert=>assert_equals(
      exp = `1.3`
      act = zabaputil_cl_util_dmn_parse=>parse( model( zabaputil_cl_util_dmn_parse=>cs_namespace-v13 ) )-version ).
    cl_abap_unit_assert=>assert_equals(
      exp = `1.4`
      act = zabaputil_cl_util_dmn_parse=>parse( model( zabaputil_cl_util_dmn_parse=>cs_namespace-v14 ) )-version ).
    cl_abap_unit_assert=>assert_equals(
      exp = `1.5`
      act = zabaputil_cl_util_dmn_parse=>parse( model( zabaputil_cl_util_dmn_parse=>cs_namespace-v15 ) )-version ).

  ENDMETHOD.

  METHOD no_version.
        DATA lx_error TYPE REF TO zabaputil_cx_util_dmn_error.

    " DMN 1.2 is not read
    TRY.
        zabaputil_cl_util_dmn_parse=>parse( model( `http://www.omg.org/spec/DMN/20180521/MODEL/` ) ).
        cl_abap_unit_assert=>fail( `a model of DMN 1.2 raises` ).
      CATCH zabaputil_cx_util_dmn_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( act = lx_error->get_text( )
                                             exp = `DMN_VERSION*` ).
    ENDTRY.

  ENDMETHOD.

  METHOD unknown_kind.

    DATA ls_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    FIELD-SYMBOLS <temp21> LIKE LINE OF ls_model-t_decision.
    DATA temp22 LIKE sy-tabix.
    FIELD-SYMBOLS <temp23> LIKE LINE OF ls_model-t_decision.
    DATA temp24 LIKE sy-tabix.
    FIELD-SYMBOLS <temp25> LIKE LINE OF ls_model-t_decision.
    DATA temp26 LIKE sy-tabix.
    ls_model = zabaputil_cl_util_dmn_parse=>parse(
      |<definitions xmlns="{ zabaputil_cl_util_dmn_parse=>cs_namespace-v14 }" name="Boxed">| &&
      |<decision id="d1" name="Total"><variable name="Total"/>| &&
      |<context><contextEntry><variable name="a"/><literalExpression><text>1</text></literalExpression>| &&
      |</contextEntry></context></decision>| &&
      |<decision id="d2" name="Empty"/></definitions>| ).

    temp22 = sy-tabix.
    READ TABLE ls_model-t_decision INDEX 1 ASSIGNING <temp21>.
    sy-tabix = temp22.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `context`
                                        act = <temp21>-kind ).
    temp24 = sy-tabix.
    READ TABLE ls_model-t_decision INDEX 1 ASSIGNING <temp23>.
    sy-tabix = temp24.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp23>-text ).
    temp26 = sy-tabix.
    READ TABLE ls_model-t_decision INDEX 2 ASSIGNING <temp25>.
    sy-tabix = temp26.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_dmn_model=>cs_kind-none
                                        act = <temp25>-kind ).

  ENDMETHOD.

ENDCLASS.
