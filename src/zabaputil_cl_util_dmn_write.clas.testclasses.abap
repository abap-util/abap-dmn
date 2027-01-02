CLASS ltcl_write DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS file
      RETURNING
        VALUE(result) TYPE string.

    METHODS model
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.

    METHODS round_trip_of_a_file FOR TESTING.
    METHODS round_trip_of_a_model FOR TESTING.
    METHODS special_characters FOR TESTING.
    METHODS line_breaks FOR TESTING.
    METHODS versions FOR TESTING.
    METHODS unknown_kind FOR TESTING.
    METHODS empty_model FOR TESTING.
    METHODS evaluates FOR TESTING.

ENDCLASS.


CLASS ltcl_write IMPLEMENTATION.

  METHOD file.

    " a file as a modeller writes it: with a description, a diagram and a
    " business knowledge model - what the model does not hold
    result =
      |<?xml version="1.0" encoding="UTF-8"?>\n| &&
      |<definitions xmlns="https://www.omg.org/spec/DMN/20211108/MODEL/"\n| &&
      |    xmlns:dmndi="https://www.omg.org/spec/DMN/20191111/DMNDI/"\n| &&
      |    id="d_shipping" name="Shipping" namespace="https://example.com/dmn/shipping">\n| &&
      |  <itemDefinition id="t_country" name="tCountry">\n| &&
      |    <typeRef>string</typeRef>\n| &&
      |    <allowedValues><text>"DE","FR","US"</text></allowedValues>\n| &&
      |  </itemDefinition>\n| &&
      |  <itemDefinition name="tParcel">\n| &&
      |    <itemComponent name="Weight"><typeRef>number</typeRef></itemComponent>\n| &&
      |    <itemComponent name="Items" isCollection="true">\n| &&
      |      <itemComponent name="Fragile"><typeRef>boolean</typeRef></itemComponent>\n| &&
      |    </itemComponent>\n| &&
      |  </itemDefinition>\n| &&
      |  <inputData id="i_country" name="Country"><variable name="Country" typeRef="tCountry"/></inputData>\n| &&
      |  <inputData id="i_weight" name="Weight"><variable name="Weight" typeRef="number"/></inputData>\n| &&
      |  <decision id="d_cost" name="Shipping Cost">\n| &&
      |    <description>What a parcel costs</description>\n| &&
      |    <variable name="Shipping Cost" typeRef="number"/>\n| &&
      |    <informationRequirement><requiredInput href="#i_country"/></informationRequirement>\n| &&
      |    <informationRequirement><requiredInput href="#i_weight"/></informationRequirement>\n| &&
      |    <decisionTable id="dt_cost" hitPolicy="FIRST" outputLabel="Cost">\n| &&
      |      <input id="in1" label="Destination">\n| &&
      |        <inputExpression typeRef="string"><text>Country</text></inputExpression>\n| &&
      |        <inputValues><text>"DE","FR","US"</text></inputValues>\n| &&
      |      </input>\n| &&
      |      <input id="in2">\n| &&
      |        <inputExpression typeRef="number"><text>Weight</text></inputExpression>\n| &&
      |      </input>\n| &&
      |      <output id="out1" name="Cost" typeRef="number">\n| &&
      |        <outputValues><text>4.90, 9.90, 29</text></outputValues>\n| &&
      |        <defaultOutputEntry><text>29</text></defaultOutputEntry>\n| &&
      |      </output>\n| &&
      |      <annotation name="Why"/>\n| &&
      |      <rule id="r1">\n| &&
      |        <inputEntry><text>"DE"</text></inputEntry>\n| &&
      |        <inputEntry><text>&lt;= 5</text></inputEntry>\n| &&
      |        <outputEntry><text>4.90</text></outputEntry>\n| &&
      |        <annotationEntry><text>small &amp; national</text></annotationEntry>\n| &&
      |      </rule>\n| &&
      |      <rule id="r2">\n| &&
      |        <inputEntry><text>"DE","FR"</text></inputEntry>\n| &&
      |        <inputEntry><text>-</text></inputEntry>\n| &&
      |        <outputEntry><text>9.90</text></outputEntry>\n| &&
      |        <annotationEntry><text></text></annotationEntry>\n| &&
      |      </rule>\n| &&
      |    </decisionTable>\n| &&
      |  </decision>\n| &&
      |  <decision id="d_label" name="Label">\n| &&
      |    <variable name="Label" typeRef="string"/>\n| &&
      |    <informationRequirement><requiredDecision href="#d_cost"/></informationRequirement>\n| &&
      |    <knowledgeRequirement><requiredKnowledge href="#b_format"/></knowledgeRequirement>\n| &&
      |    <literalExpression><text>"Cost: " + string(Shipping Cost)</text></literalExpression>\n| &&
      |  </decision>\n| &&
      |  <businessKnowledgeModel id="b_format" name="Format"/>\n| &&
      |  <dmndi:DMNDI><dmndi:DMNDiagram/></dmndi:DMNDI>\n| &&
      |</definitions>\n|.

  ENDMETHOD.

  METHOD model.
    DATA temp1 TYPE zabaputil_cl_util_dmn_model=>ty_t_input_data.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 TYPE zabaputil_cl_util_dmn_model=>ty_t_decision.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp5 TYPE zabaputil_cl_util_dmn_model=>ty_t_id.
    DATA temp6 TYPE zabaputil_cl_util_dmn_model=>ty_t_input.
    DATA temp7 LIKE LINE OF temp6.
    DATA temp8 TYPE zabaputil_cl_util_dmn_model=>ty_t_output.
    DATA temp9 LIKE LINE OF temp8.
    DATA temp10 TYPE zabaputil_cl_util_dmn_model=>ty_t_rule.
    DATA temp11 LIKE LINE OF temp10.
    DATA temp12 TYPE string_table.
    DATA temp14 TYPE string_table.
    DATA temp16 TYPE string_table.
    DATA temp18 TYPE string_table.
    DATA temp20 TYPE string_table.
    DATA temp22 TYPE string_table.

    CLEAR result.
    result-id = `d_discount`.
    result-name = `Discount`.
    result-namespace = `https://example.com/dmn/discount`.
    result-version = zabaputil_cl_util_dmn_model=>cs_version-v15.
    CLEAR temp1.
    temp2-id = `i_customer`.
    temp2-name = `Customer`.
    temp2-type_ref = `string`.
    INSERT temp2 INTO TABLE temp1.
    temp2-id = `i_amount`.
    temp2-name = `Order Amount`.
    temp2-type_ref = `number`.
    INSERT temp2 INTO TABLE temp1.
    result-t_input_data = temp1.
    CLEAR temp3.
    temp4-id = `d_disc`.
    temp4-name = `Discount`.
    temp4-type_ref = `number`.
    CLEAR temp5.
    INSERT `i_customer` INTO TABLE temp5.
    INSERT `i_amount` INTO TABLE temp5.
    temp4-t_required_input = temp5.
    temp4-kind = zabaputil_cl_util_dmn_model=>cs_kind-decision_table.
    CLEAR temp4-decision_table.
    temp4-decision_table-id = `dt_disc`.
    temp4-decision_table-hit_policy = zabaputil_cl_util_dmn_model=>cs_hit_policy-unique.
    CLEAR temp6.
    temp7-id = `in1`.
    temp7-label = `Customer`.
    temp7-expression = `Customer`.
    temp7-type_ref = `string`.
    INSERT temp7 INTO TABLE temp6.
    temp7-id = `in2`.
    temp7-label = `Amount`.
    temp7-expression = `Order Amount`.
    temp7-type_ref = `number`.
    INSERT temp7 INTO TABLE temp6.
    temp4-decision_table-t_input = temp6.
    CLEAR temp8.
    temp9-id = `out1`.
    temp9-name = `Discount`.
    temp9-type_ref = `number`.
    INSERT temp9 INTO TABLE temp8.
    temp4-decision_table-t_output = temp8.
    CLEAR temp10.
    temp11-id = `r1`.
    CLEAR temp12.
    INSERT `"Business"` INTO TABLE temp12.
    INSERT `>= 1000` INTO TABLE temp12.
    temp11-t_input_entry = temp12.
    CLEAR temp14.
    INSERT `0.10` INTO TABLE temp14.
    temp11-t_output_entry = temp14.
    INSERT temp11 INTO TABLE temp10.
    temp11-id = `r2`.
    CLEAR temp16.
    INSERT `"Business"` INTO TABLE temp16.
    INSERT `< 1000` INTO TABLE temp16.
    temp11-t_input_entry = temp16.
    CLEAR temp18.
    INSERT `0.05` INTO TABLE temp18.
    temp11-t_output_entry = temp18.
    INSERT temp11 INTO TABLE temp10.
    temp11-id = `r3`.
    CLEAR temp20.
    INSERT `"Private"` INTO TABLE temp20.
    INSERT `-` INTO TABLE temp20.
    temp11-t_input_entry = temp20.
    CLEAR temp22.
    INSERT `0` INTO TABLE temp22.
    temp11-t_output_entry = temp22.
    INSERT temp11 INTO TABLE temp10.
    temp4-decision_table-t_rule = temp10.
    INSERT temp4 INTO TABLE temp3.
    result-t_decision = temp3.

  ENDMETHOD.

  METHOD round_trip_of_a_file.

    DATA ls_read TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    DATA lv_xml TYPE string.
    DATA ls_again TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    DATA temp1 TYPE string_table.
    DATA temp2 TYPE xsdboolean.
    ls_read = zabaputil_cl_util_dmn_parse=>parse( file( ) ).
    lv_xml = zabaputil_cl_util_dmn_write=>write( ls_read ).
    ls_again = zabaputil_cl_util_dmn_parse=>parse( lv_xml ).

    " the business knowledge model is not in the model, so not written
    CLEAR temp1.
    INSERT `businessKnowledgeModel` INTO TABLE temp1.
    cl_abap_unit_assert=>assert_equals( exp = temp1
                                        act = ls_read-t_skipped ).
    cl_abap_unit_assert=>assert_initial( ls_again-t_skipped ).
    CLEAR ls_read-t_skipped.
    cl_abap_unit_assert=>assert_equals( exp = ls_read
                                        act = ls_again ).
    " and what is written is stable
    cl_abap_unit_assert=>assert_equals( exp = lv_xml
                                        act = zabaputil_cl_util_dmn_write=>write( ls_again ) ).
    temp2 = boolc( lv_xml CS `DMNDI` OR lv_xml CS `description` ).
    cl_abap_unit_assert=>assert_false( temp2 ).

  ENDMETHOD.

  METHOD round_trip_of_a_model.

    DATA ls_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    ls_model = model( ).

    cl_abap_unit_assert=>assert_equals(
      exp = ls_model
      act = zabaputil_cl_util_dmn_parse=>parse( zabaputil_cl_util_dmn_write=>write( ls_model ) ) ).

  ENDMETHOD.

  METHOD special_characters.

    DATA ls_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    FIELD-SYMBOLS <ls_decision> TYPE zabaputil_cl_util_dmn_model=>ty_s_decision.
    DATA temp3 TYPE string_table.
    FIELD-SYMBOLS <ls_rule> TYPE zabaputil_cl_util_dmn_model=>ty_s_rule.
    DATA temp5 TYPE string_table.
    DATA temp7 TYPE string_table.
    DATA temp9 TYPE string_table.
    DATA lv_xml TYPE string.
    DATA temp4 TYPE xsdboolean.
    DATA temp6 TYPE xsdboolean.
    ls_model = model( ).
    ls_model-name = `Discount & "more" <now>`.
    READ TABLE ls_model-t_decision INDEX 1 ASSIGNING <ls_decision>.
    <ls_decision>-name = `A < B & "C"`.
    CLEAR temp3.
    INSERT `Why "so"` INTO TABLE temp3.
    INSERT `` INTO TABLE temp3.
    <ls_decision>-decision_table-t_annotation = temp3.
    READ TABLE <ls_decision>-decision_table-t_rule INDEX 1 ASSIGNING <ls_rule>.
    CLEAR temp5.
    INSERT `"R&D", "<none>"` INTO TABLE temp5.
    INSERT `[1..10) ` INTO TABLE temp5.
    <ls_rule>-t_input_entry  = temp5.
    CLEAR temp7.
    INSERT `if a < b then "x" else "y & z"` INTO TABLE temp7.
    <ls_rule>-t_output_entry = temp7.
    CLEAR temp9.
    INSERT `5 > 3` INTO TABLE temp9.
    INSERT `` INTO TABLE temp9.
    <ls_rule>-t_annotation   = temp9.

    lv_xml = zabaputil_cl_util_dmn_write=>write( ls_model ).

    temp4 = boolc( lv_xml CS `name="A &lt; B &amp; &quot;C&quot;"` ).
    cl_abap_unit_assert=>assert_true( temp4 ).
    temp6 = boolc( lv_xml CS `<text>"R&amp;D", "&lt;none&gt;"</text>` ).
    cl_abap_unit_assert=>assert_true( temp6 ).
    cl_abap_unit_assert=>assert_equals( exp = ls_model
                                        act = zabaputil_cl_util_dmn_parse=>parse( lv_xml ) ).

  ENDMETHOD.

  METHOD line_breaks.

    " a modeller writes a name of two lines - a reader of XML turns a line
    " break or a tab written as such in an attribute into a blank, and a
    " carriage return in a text into a line feed
    DATA ls_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    FIELD-SYMBOLS <ls_decision> TYPE zabaputil_cl_util_dmn_model=>ty_s_decision.
    DATA temp11 TYPE string_table.
    DATA temp5 LIKE LINE OF temp11.
    FIELD-SYMBOLS <ls_rule> TYPE zabaputil_cl_util_dmn_model=>ty_s_rule.
    DATA temp13 TYPE string_table.
    DATA temp6 LIKE LINE OF temp13.
    DATA lv_xml TYPE string.
    DATA temp7 TYPE xsdboolean.
    DATA temp8 TYPE xsdboolean.
    DATA temp9 TYPE xsdboolean.
    ls_model = model( ).
    READ TABLE ls_model-t_decision INDEX 1 ASSIGNING <ls_decision>.
    <ls_decision>-name = |Shipping\nCost|.
    CLEAR temp11.
    temp5 = |Why\tso|.
    INSERT temp5 INTO TABLE temp11.
    INSERT `` INTO TABLE temp11.
    <ls_decision>-decision_table-t_annotation = temp11.
    READ TABLE <ls_decision>-decision_table-t_rule INDEX 1 ASSIGNING <ls_rule>.
    CLEAR temp13.
    temp6 = |one\r\ntwo|.
    INSERT temp6 INTO TABLE temp13.
    INSERT `` INTO TABLE temp13.
    <ls_rule>-t_annotation = temp13.

    lv_xml = zabaputil_cl_util_dmn_write=>write( ls_model ).

    temp7 = boolc( lv_xml CS `name="Shipping&#10;Cost"` ).
    cl_abap_unit_assert=>assert_true( temp7 ).
    temp8 = boolc( lv_xml CS `name="Why&#9;so"` ).
    cl_abap_unit_assert=>assert_true( temp8 ).
    temp9 = boolc( lv_xml CS |<text>one&#13;\ntwo</text>| ).
    cl_abap_unit_assert=>assert_true( temp9 ).

  ENDMETHOD.

  METHOD versions.

    DATA ls_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    ls_model = model( ).

    ls_model-version = zabaputil_cl_util_dmn_model=>cs_version-v13.
    cl_abap_unit_assert=>assert_equals(
      exp = `1.3`
      act = zabaputil_cl_util_dmn_parse=>version( zabaputil_cl_util_dmn_write=>write( ls_model ) ) ).
    ls_model-version = zabaputil_cl_util_dmn_model=>cs_version-v14.
    cl_abap_unit_assert=>assert_equals(
      exp = `1.4`
      act = zabaputil_cl_util_dmn_parse=>version( zabaputil_cl_util_dmn_write=>write( ls_model ) ) ).
    " a model that names no version is written as DMN 1.5
    CLEAR ls_model-version.
    cl_abap_unit_assert=>assert_equals(
      exp = `1.5`
      act = zabaputil_cl_util_dmn_parse=>version( zabaputil_cl_util_dmn_write=>write( ls_model ) ) ).

  ENDMETHOD.

  METHOD unknown_kind.

    DATA temp15 TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    DATA temp7 TYPE zabaputil_cl_util_dmn_model=>ty_t_decision.
    DATA temp8 LIKE LINE OF temp7.
    DATA ls_model LIKE temp15.
    DATA lv_xml TYPE string.
    DATA temp10 TYPE xsdboolean.
    CLEAR temp15.
    temp15-name = `Boxed`.
    temp15-version = zabaputil_cl_util_dmn_model=>cs_version-v15.
    CLEAR temp7.
    CLEAR temp8.
    temp8-id = `d1`.
    temp8-name = `Total`.
    temp8-kind = `context`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-id = `d2`.
    temp8-name = `Empty`.
    INSERT temp8 INTO TABLE temp7.
    temp15-t_decision = temp7.
    ls_model = temp15.

    lv_xml = zabaputil_cl_util_dmn_write=>write( ls_model ).

    temp10 = boolc( lv_xml CS `<context/>` ).
    cl_abap_unit_assert=>assert_true( temp10 ).
    cl_abap_unit_assert=>assert_equals( exp = ls_model
                                        act = zabaputil_cl_util_dmn_parse=>parse( lv_xml ) ).

  ENDMETHOD.

  METHOD empty_model.

    DATA temp16 TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    DATA ls_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    CLEAR temp16.
    ls_model = zabaputil_cl_util_dmn_parse=>parse(
      zabaputil_cl_util_dmn_write=>write( temp16 ) ).

    cl_abap_unit_assert=>assert_equals( exp = `1.5`
                                        act = ls_model-version ).
    cl_abap_unit_assert=>assert_initial( ls_model-t_decision ).

  ENDMETHOD.

  METHOD evaluates.

    DATA lo_dmn TYPE REF TO zabaputil_cl_util_dmn.
    DATA temp17 TYPE zabaputil_cl_util_dmn=>ty_t_pair.
    DATA temp18 LIKE LINE OF temp17.
    DATA ls_result TYPE zabaputil_cl_util_dmn=>ty_s_result.
    lo_dmn = zabaputil_cl_util_dmn=>load( zabaputil_cl_util_dmn_write=>write( model( ) ) ).
    CLEAR temp17.
    temp18-name = `Customer`.
    temp18-value = `"Business"`.
    INSERT temp18 INTO TABLE temp17.
    temp18-name = `Order Amount`.
    temp18-value = `1500`.
    INSERT temp18 INTO TABLE temp17.
    ls_result = lo_dmn->evaluate_pairs(
      decision = `Discount`
      t_pair   = temp17 ).

    cl_abap_unit_assert=>assert_initial( ls_result-t_message ).
    cl_abap_unit_assert=>assert_equals( exp = `0.1`
                                        act = ls_result-value->to_string( ) ).

  ENDMETHOD.

ENDCLASS.
