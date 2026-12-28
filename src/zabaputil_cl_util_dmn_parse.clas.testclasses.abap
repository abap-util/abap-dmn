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

    DATA(ls_model) = zabaputil_cl_util_dmn_parse=>parse( model( ) ).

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

    DATA(ls_model) = zabaputil_cl_util_dmn_parse=>parse( model( ) ).

    cl_abap_unit_assert=>assert_equals(
      exp = VALUE zabaputil_cl_util_dmn_model=>ty_t_input_data(
                ( id = `i_customer` name = `Customer` type_ref = `tCustomer` )
                ( id = `i_amount` name = `Order Amount` type_ref = `number` ) )
      act = ls_model-t_input_data ).

  ENDMETHOD.

  METHOD requirements.

    DATA(ls_model) = zabaputil_cl_util_dmn_parse=>parse( model( ) ).
    DATA(ls_discount) = ls_model-t_decision[ 1 ].
    DATA(ls_message) = ls_model-t_decision[ 2 ].

    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `i_customer` ) ( `i_amount` ) )
                                        act = ls_discount-t_required_input ).
    cl_abap_unit_assert=>assert_initial( ls_discount-t_required_decision ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `d_disc` ) )
                                        act = ls_message-t_required_decision ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `b_round` ) )
                                        act = ls_message-t_required_knowledge ).

  ENDMETHOD.

  METHOD literal_expression.

    DATA(ls_model) = zabaputil_cl_util_dmn_parse=>parse( model( ) ).
    DATA(ls_message) = ls_model-t_decision[ 2 ].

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

    DATA(ls_model) = zabaputil_cl_util_dmn_parse=>parse( model( ) ).
    DATA(ls_discount) = ls_model-t_decision[ 1 ].
    DATA(ls_table) = ls_discount-decision_table.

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
    cl_abap_unit_assert=>assert_equals(
      exp = VALUE zabaputil_cl_util_dmn_model=>ty_t_input(
                ( id = `in1` label = `Customer` expression = `Customer` type_ref = `string`
                  input_values = `"Business","Private"` )
                ( id = `in2` label = `Order Amount` expression = `Order Amount` type_ref = `number` ) )
      act = ls_table-t_input ).
    cl_abap_unit_assert=>assert_equals(
      exp = VALUE zabaputil_cl_util_dmn_model=>ty_t_output(
                ( id = `out1` name = `Discount` type_ref = `number` default_output = `0` ) )
      act = ls_table-t_output ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `Why` ) )
                                        act = ls_table-t_annotation ).

  ENDMETHOD.

  METHOD rules.

    DATA(ls_model) = zabaputil_cl_util_dmn_parse=>parse( model( ) ).
    DATA(ls_table) = ls_model-t_decision[ 1 ]-decision_table.

    cl_abap_unit_assert=>assert_equals(
      exp = VALUE zabaputil_cl_util_dmn_model=>ty_t_rule(
                ( id             = `r1`
                  t_input_entry  = VALUE #( ( `"Business"` ) ( `>= 1000` ) )
                  t_output_entry = VALUE #( ( `0.10` ) )
                  t_annotation   = VALUE #( ( `large orders` ) ) )
                ( id             = `r2`
                  t_input_entry  = VALUE #( ( `"Business"` ) ( `< 1000` ) )
                  t_output_entry = VALUE #( ( `0.05` ) )
                  t_annotation   = VALUE #( ( `` ) ) ) )
      act = ls_table-t_rule ).

  ENDMETHOD.

  METHOD item_definitions.

    DATA(ls_model) = zabaputil_cl_util_dmn_parse=>parse( model( ) ).

    cl_abap_unit_assert=>assert_equals(
      exp = VALUE zabaputil_cl_util_dmn_model=>ty_t_item_definition(
                ( id = `t_customer` name = `tCustomer` type_ref = `string` allowed_values = `"Business","Private"` )
                ( name = `tOrder` )
                ( name = `Amount` parent = `tOrder` type_ref = `number` )
                ( name = `Lines` parent = `tOrder` is_collection = abap_true )
                ( name = `Quantity` parent = `tOrder.Lines` type_ref = `number` ) )
      act = ls_model-t_item_definition ).

  ENDMETHOD.

  METHOD skipped.

    DATA(ls_model) = zabaputil_cl_util_dmn_parse=>parse( model( ) ).

    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `businessKnowledgeModel` ) )
                                        act = ls_model-t_skipped ).

  ENDMETHOD.

  METHOD no_dmn.

    TRY.
        zabaputil_cl_util_dmn_parse=>parse( `<order><amount>1</amount></order>` ).
        cl_abap_unit_assert=>fail( `a file that is no DMN model raises` ).
      CATCH zabaputil_cx_util_dmn_error INTO DATA(lx_error).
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

    " DMN 1.2 is not read
    TRY.
        zabaputil_cl_util_dmn_parse=>parse( model( `http://www.omg.org/spec/DMN/20180521/MODEL/` ) ).
        cl_abap_unit_assert=>fail( `a model of DMN 1.2 raises` ).
      CATCH zabaputil_cx_util_dmn_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_char_cp( act = lx_error->get_text( )
                                             exp = `DMN_VERSION*` ).
    ENDTRY.

  ENDMETHOD.

  METHOD unknown_kind.

    DATA(ls_model) = zabaputil_cl_util_dmn_parse=>parse(
      |<definitions xmlns="{ zabaputil_cl_util_dmn_parse=>cs_namespace-v14 }" name="Boxed">| &&
      |<decision id="d1" name="Total"><variable name="Total"/>| &&
      |<context><contextEntry><variable name="a"/><literalExpression><text>1</text></literalExpression>| &&
      |</contextEntry></context></decision>| &&
      |<decision id="d2" name="Empty"/></definitions>| ).

    cl_abap_unit_assert=>assert_equals( exp = `context`
                                        act = ls_model-t_decision[ 1 ]-kind ).
    cl_abap_unit_assert=>assert_initial( ls_model-t_decision[ 1 ]-text ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_dmn_model=>cs_kind-none
                                        act = ls_model-t_decision[ 2 ]-kind ).

  ENDMETHOD.

ENDCLASS.
