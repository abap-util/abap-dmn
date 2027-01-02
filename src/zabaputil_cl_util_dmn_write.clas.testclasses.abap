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

    result = VALUE #(
      id           = `d_discount`
      name         = `Discount`
      namespace    = `https://example.com/dmn/discount`
      version      = zabaputil_cl_util_dmn_model=>cs_version-v15
      t_input_data = VALUE #( ( id = `i_customer` name = `Customer` type_ref = `string` )
                              ( id = `i_amount` name = `Order Amount` type_ref = `number` ) )
      t_decision   = VALUE #(
        ( id               = `d_disc`
          name             = `Discount`
          type_ref         = `number`
          t_required_input = VALUE #( ( `i_customer` ) ( `i_amount` ) )
          kind             = zabaputil_cl_util_dmn_model=>cs_kind-decision_table
          decision_table   = VALUE #(
            id         = `dt_disc`
            hit_policy = zabaputil_cl_util_dmn_model=>cs_hit_policy-unique
            t_input    = VALUE #( ( id = `in1` label = `Customer` expression = `Customer` type_ref = `string` )
                                  ( id = `in2` label = `Amount` expression = `Order Amount` type_ref = `number` ) )
            t_output   = VALUE #( ( id = `out1` name = `Discount` type_ref = `number` ) )
            t_rule     = VALUE #( ( id             = `r1`
                                    t_input_entry  = VALUE #( ( `"Business"` ) ( `>= 1000` ) )
                                    t_output_entry = VALUE #( ( `0.10` ) ) )
                                  ( id             = `r2`
                                    t_input_entry  = VALUE #( ( `"Business"` ) ( `< 1000` ) )
                                    t_output_entry = VALUE #( ( `0.05` ) ) )
                                  ( id             = `r3`
                                    t_input_entry  = VALUE #( ( `"Private"` ) ( `-` ) )
                                    t_output_entry = VALUE #( ( `0` ) ) ) ) ) ) ) ).

  ENDMETHOD.

  METHOD round_trip_of_a_file.

    DATA(ls_read) = zabaputil_cl_util_dmn_parse=>parse( file( ) ).
    DATA(lv_xml) = zabaputil_cl_util_dmn_write=>write( ls_read ).
    DATA(ls_again) = zabaputil_cl_util_dmn_parse=>parse( lv_xml ).

    " the business knowledge model is not in the model, so not written
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `businessKnowledgeModel` ) )
                                        act = ls_read-t_skipped ).
    cl_abap_unit_assert=>assert_initial( ls_again-t_skipped ).
    CLEAR ls_read-t_skipped.
    cl_abap_unit_assert=>assert_equals( exp = ls_read
                                        act = ls_again ).
    " and what is written is stable
    cl_abap_unit_assert=>assert_equals( exp = lv_xml
                                        act = zabaputil_cl_util_dmn_write=>write( ls_again ) ).
    cl_abap_unit_assert=>assert_false( xsdbool( lv_xml CS `DMNDI` OR lv_xml CS `description` ) ).

  ENDMETHOD.

  METHOD round_trip_of_a_model.

    DATA(ls_model) = model( ).

    cl_abap_unit_assert=>assert_equals(
      exp = ls_model
      act = zabaputil_cl_util_dmn_parse=>parse( zabaputil_cl_util_dmn_write=>write( ls_model ) ) ).

  ENDMETHOD.

  METHOD special_characters.

    DATA(ls_model) = model( ).
    ls_model-name = `Discount & "more" <now>`.
    ASSIGN ls_model-t_decision[ 1 ] TO FIELD-SYMBOL(<ls_decision>).
    <ls_decision>-name = `A < B & "C"`.
    <ls_decision>-decision_table-t_annotation = VALUE #( ( `Why "so"` ) ( `` ) ).
    ASSIGN <ls_decision>-decision_table-t_rule[ 1 ] TO FIELD-SYMBOL(<ls_rule>).
    <ls_rule>-t_input_entry  = VALUE #( ( `"R&D", "<none>"` ) ( `[1..10) ` ) ).
    <ls_rule>-t_output_entry = VALUE #( ( `if a < b then "x" else "y & z"` ) ).
    <ls_rule>-t_annotation   = VALUE #( ( `5 > 3` ) ( `` ) ).

    DATA(lv_xml) = zabaputil_cl_util_dmn_write=>write( ls_model ).

    cl_abap_unit_assert=>assert_true( xsdbool( lv_xml CS `name="A &lt; B &amp; &quot;C&quot;"` ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_xml CS `<text>"R&amp;D", "&lt;none&gt;"</text>` ) ).
    cl_abap_unit_assert=>assert_equals( exp = ls_model
                                        act = zabaputil_cl_util_dmn_parse=>parse( lv_xml ) ).

  ENDMETHOD.

  METHOD line_breaks.

    " a modeller writes a name of two lines - a reader of XML turns a line
    " break or a tab written as such in an attribute into a blank, and a
    " carriage return in a text into a line feed
    DATA(ls_model) = model( ).
    ASSIGN ls_model-t_decision[ 1 ] TO FIELD-SYMBOL(<ls_decision>).
    <ls_decision>-name = |Shipping\nCost|.
    <ls_decision>-decision_table-t_annotation = VALUE #( ( |Why\tso| ) ( `` ) ).
    ASSIGN <ls_decision>-decision_table-t_rule[ 1 ] TO FIELD-SYMBOL(<ls_rule>).
    <ls_rule>-t_annotation = VALUE #( ( |one\r\ntwo| ) ( `` ) ).

    DATA(lv_xml) = zabaputil_cl_util_dmn_write=>write( ls_model ).

    cl_abap_unit_assert=>assert_true( xsdbool( lv_xml CS `name="Shipping&#10;Cost"` ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_xml CS `name="Why&#9;so"` ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_xml CS |<text>one&#13;\ntwo</text>| ) ).

  ENDMETHOD.

  METHOD versions.

    DATA(ls_model) = model( ).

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

    DATA(ls_model) = VALUE zabaputil_cl_util_dmn_model=>ty_s_definitions(
      name       = `Boxed`
      version    = zabaputil_cl_util_dmn_model=>cs_version-v15
      t_decision = VALUE #( ( id = `d1` name = `Total` kind = `context` )
                            ( id = `d2` name = `Empty` ) ) ).

    DATA(lv_xml) = zabaputil_cl_util_dmn_write=>write( ls_model ).

    cl_abap_unit_assert=>assert_true( xsdbool( lv_xml CS `<context/>` ) ).
    cl_abap_unit_assert=>assert_equals( exp = ls_model
                                        act = zabaputil_cl_util_dmn_parse=>parse( lv_xml ) ).

  ENDMETHOD.

  METHOD empty_model.

    DATA(ls_model) = zabaputil_cl_util_dmn_parse=>parse(
      zabaputil_cl_util_dmn_write=>write( VALUE #( ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `1.5`
                                        act = ls_model-version ).
    cl_abap_unit_assert=>assert_initial( ls_model-t_decision ).

  ENDMETHOD.

  METHOD evaluates.

    DATA(lo_dmn) = zabaputil_cl_util_dmn=>load( zabaputil_cl_util_dmn_write=>write( model( ) ) ).
    DATA(ls_result) = lo_dmn->evaluate_pairs(
      decision = `Discount`
      t_pair   = VALUE #( ( name = `Customer` value = `"Business"` )
                          ( name = `Order Amount` value = `1500` ) ) ).

    cl_abap_unit_assert=>assert_initial( ls_result-t_message ).
    cl_abap_unit_assert=>assert_equals( exp = `0.1`
                                        act = ls_result-value->to_string( ) ).

  ENDMETHOD.

ENDCLASS.
