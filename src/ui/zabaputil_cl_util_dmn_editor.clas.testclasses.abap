" The editor driven through the framework by z2ui5_cl_frontend_sim of
" abap2UI5/headless-frontend. Every roundtrip of the simulator saves the app
" as a draft in the framework's draft table, hence the risk level.
CLASS ltcl_editor DEFINITION FINAL
  FOR TESTING RISK LEVEL DANGEROUS DURATION SHORT.

  PRIVATE SECTION.
    DATA mo_test TYPE REF TO z2ui5_cl_frontend_sim.

    METHODS setup.

    METHODS app
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_editor.

    "! a model with two decision tables, a diagram and a business knowledge model
    METHODS two_tables
      RETURNING
        VALUE(result) TYPE string.

    "! the data URL the last roundtrip sent the browser to download under
    "! the file name - fails when it sent none
    METHODS downloaded
      IMPORTING
        file_name     TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS starts_with_the_example FOR TESTING.
    METHODS evaluates_a_changed_cell FOR TESTING.
    METHODS messages_of_a_bad_cell FOR TESTING.
    METHODS adds_a_rule FOR TESTING.
    METHODS moves_and_deletes_rules FOR TESTING.
    METHODS keeps_the_hit_policy FOR TESTING.
    METHODS downloads_the_file FOR TESTING.
    METHODS loads_the_xml_of_the_dialog FOR TESTING.
    METHODS switches_the_decision FOR TESTING.
    METHODS uploads_a_file FOR TESTING.
    METHODS refuses_what_is_no_model FOR TESTING.
    METHODS example_again FOR TESTING.

ENDCLASS.


CLASS ltcl_editor IMPLEMENTATION.

  METHOD setup.

    DATA temp1 TYPE REF TO zabaputil_cl_util_dmn_editor.
    CREATE OBJECT temp1 TYPE zabaputil_cl_util_dmn_editor.
    mo_test = z2ui5_cl_frontend_sim=>start_instance( temp1 ).

  ENDMETHOD.

  METHOD app.

    " the instance of the last roundtrip - an older one is a dead copy
    DATA temp2 TYPE REF TO zabaputil_cl_util_dmn_editor.
    temp2 ?= mo_test->get_app_instance( ).
    result = temp2.

  ENDMETHOD.

  METHOD two_tables.

    result =
      |<definitions xmlns="https://www.omg.org/spec/DMN/20211108/MODEL/"| &&
      | xmlns:dmndi="https://www.omg.org/spec/DMN/20191111/DMNDI/" name="Shipping">| &&
      |<inputData id="i_country" name="Country"><variable name="Country" typeRef="string"/></inputData>| &&
      |<inputData id="i_weight" name="Weight"><variable name="Weight" typeRef="number"/></inputData>| &&
      |<decision id="d_zone" name="Zone"><variable name="Zone" typeRef="string"/>| &&
      |<informationRequirement><requiredInput href="#i_country"/></informationRequirement>| &&
      |<decisionTable hitPolicy="FIRST"><input><inputExpression><text>Country</text></inputExpression></input>| &&
      |<output name="Zone"/>| &&
      |<rule id="z1"><inputEntry><text>"DE"</text></inputEntry><outputEntry><text>"home"</text></outputEntry></rule>| &&
      |<rule id="z2"><inputEntry><text>-</text></inputEntry><outputEntry><text>"abroad"</text></outputEntry></rule>| &&
      |</decisionTable></decision>| &&
      |<decision id="d_cost" name="Cost"><variable name="Cost" typeRef="number"/>| &&
      |<informationRequirement><requiredDecision href="#d_zone"/></informationRequirement>| &&
      |<informationRequirement><requiredInput href="#i_weight"/></informationRequirement>| &&
      |<decisionTable hitPolicy="UNIQUE"><input><inputExpression><text>Zone</text></inputExpression></input>| &&
      |<input><inputExpression><text>Weight</text></inputExpression></input><output name="Cost"/>| &&
      |<rule id="c1"><inputEntry><text>"home"</text></inputEntry><inputEntry><text>-</text></inputEntry>| &&
      |<outputEntry><text>5</text></outputEntry></rule>| &&
      |<rule id="c2"><inputEntry><text>"abroad"</text></inputEntry><inputEntry><text>&lt;= 10</text></inputEntry>| &&
      |<outputEntry><text>15</text></outputEntry></rule>| &&
      |<rule id="c3"><inputEntry><text>"abroad"</text></inputEntry><inputEntry><text>&gt; 10</text></inputEntry>| &&
      |<outputEntry><text>40</text></outputEntry></rule>| &&
      |</decisionTable></decision>| &&
      |<businessKnowledgeModel id="b1" name="Round"/>| &&
      |<dmndi:DMNDI><dmndi:DMNDiagram/></dmndi:DMNDI>| &&
      |</definitions>|.

  ENDMETHOD.

  METHOD downloaded.

    " the response is read as text: the table types of the simulator have no
    " form the 7.02 lint of this repository can read
    DATA lv_response TYPE string.
    DATA lv_prefix TYPE string.
    DATA temp1 TYPE xsdboolean.
    lv_response = mo_test->get_response_json( ).
    lv_prefix = `data:application/xml;base64,`.

    temp1 = boolc( lv_response CS z2ui5_if_client=>cs_event-download_b64_file
AND lv_response CS lv_prefix
AND lv_response CS |"{ file_name }"| ).
    cl_abap_unit_assert=>assert_true( temp1 ).
    result = lv_prefix && substring_before( val = substring_after( val = lv_response
                                                                   sub = lv_prefix )
                                            sub = `"` ).

  ENDMETHOD.

  METHOD starts_with_the_example.

    DATA lo_app TYPE REF TO zabaputil_cl_util_dmn_editor.
    FIELD-SYMBOLS <temp3> LIKE LINE OF lo_app->t_row.
    DATA temp4 LIKE sy-tabix.
    FIELD-SYMBOLS <temp1> LIKE LINE OF <temp3>-t_input.
    DATA temp2 LIKE sy-tabix.
    FIELD-SYMBOLS <temp5> LIKE LINE OF lo_app->t_row.
    DATA temp6 LIKE sy-tabix.
    FIELD-SYMBOLS <temp4> LIKE LINE OF <temp5>-t_annotation.
    DATA temp5 LIKE sy-tabix.
    DATA lv_view TYPE string.
    DATA temp3 TYPE xsdboolean.
    lo_app = app( ).

    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lo_app->t_row ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1`
                                        act = lo_app->decision_key ).
    cl_abap_unit_assert=>assert_equals( exp = `UNIQUE`
                                        act = lo_app->hit_policy ).
    temp4 = sy-tabix.
    READ TABLE lo_app->t_row INDEX 1 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp2 = sy-tabix.
    READ TABLE <temp3>-t_input INDEX 2 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `>= 1000`
                                        act = <temp1>-text ).
    temp6 = sy-tabix.
    READ TABLE lo_app->t_row INDEX 1 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp5 = sy-tabix.
    READ TABLE <temp5>-t_annotation INDEX 1 ASSIGNING <temp4>.
    sy-tabix = temp5.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `large orders`
                                        act = <temp4>-text ).
    cl_abap_unit_assert=>assert_false( lo_app->note_visible ).
    lv_view = mo_test->get_view( z2ui5_if_client=>cs_view-main ).
    temp3 = boolc( lv_view CS `When Customer`
AND lv_view CS `Then Discount` ).
    cl_abap_unit_assert=>assert_true( temp3 ).

  ENDMETHOD.

  METHOD evaluates_a_changed_cell.
    DATA temp7 TYPE zabaputil_cl_util_dmn_editor=>ty_t_result.
    DATA temp8 LIKE LINE OF temp7.

    mo_test->click( `EVALUATE` ).
    cl_abap_unit_assert=>assert_equals( exp = `0.1`
                                        act = app( )->result ).
    cl_abap_unit_assert=>assert_initial( app( )->t_message ).

    " the user types another discount into the first rule
    mo_test->set_value( name  = `/T_ROW/0/T_OUTPUT/0/TEXT`
                        value = `0.25` )->click( `EVALUATE` ).

    cl_abap_unit_assert=>assert_equals( exp = `0.25`
                                        act = app( )->result ).
    CLEAR temp7.
    temp8-name = `Discount`.
    temp8-value = `0.25`.
    INSERT temp8 INTO TABLE temp7.
    cl_abap_unit_assert=>assert_equals(
      exp = temp7
      act = app( )->t_result ).

    " and other inputs
    mo_test->set_value( name  = `/T_TEST/0/VALUE`
                        value = `"Private"` )->click( `EVALUATE` ).
    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = app( )->result ).

  ENDMETHOD.

  METHOD messages_of_a_bad_cell.
    DATA lo_app TYPE REF TO zabaputil_cl_util_dmn_editor.
    FIELD-SYMBOLS <temp9> LIKE LINE OF lo_app->t_message.
    DATA temp10 LIKE sy-tabix.

    mo_test->set_value( name  = `/T_ROW/0/T_OUTPUT/0/TEXT`
                        value = `1 +` )->click( `EVALUATE` ).

    " a table expression on the result of a method call does not transpile
    lo_app = app( ).
    cl_abap_unit_assert=>assert_equals( exp = `null`
                                        act = lo_app->result ).
    temp10 = sy-tabix.
    READ TABLE lo_app->t_message INDEX 1 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `PARSE_ERROR`
                                        act = <temp9>-code ).

  ENDMETHOD.

  METHOD adds_a_rule.
    DATA lo_app TYPE REF TO zabaputil_cl_util_dmn_editor.
    DATA temp11 TYPE zabaputil_cl_util_dmn_editor=>ty_s_row.
    DATA temp6 TYPE zabaputil_cl_util_dmn_editor=>ty_t_cell.
    DATA temp7 LIKE LINE OF temp6.
    DATA temp8 TYPE zabaputil_cl_util_dmn_editor=>ty_t_cell.
    DATA temp9 LIKE LINE OF temp8.
    DATA temp10 TYPE zabaputil_cl_util_dmn_editor=>ty_t_cell.
    DATA temp12 LIKE LINE OF temp10.
    FIELD-SYMBOLS <temp13> LIKE LINE OF lo_app->t_row.
    DATA temp14 LIKE sy-tabix.

    mo_test->click( `RULE_ADD` ).

    lo_app = app( ).
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lines( lo_app->t_row ) ).
    CLEAR temp11.
    temp11-rule = 4.
    temp11-id = `rule_4`.
    CLEAR temp6.
    temp7-text = `-`.
    INSERT temp7 INTO TABLE temp6.
    temp7-text = `-`.
    INSERT temp7 INTO TABLE temp6.
    temp11-t_input = temp6.
    CLEAR temp8.
    temp9-text = ``.
    INSERT temp9 INTO TABLE temp8.
    temp11-t_output = temp8.
    CLEAR temp10.
    temp12-text = ``.
    INSERT temp12 INTO TABLE temp10.
    temp11-t_annotation = temp10.
    temp14 = sy-tabix.
    READ TABLE lo_app->t_row INDEX 4 ASSIGNING <temp13>.
    sy-tabix = temp14.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
      exp = temp11
      act = <temp13> ).

  ENDMETHOD.

  METHOD moves_and_deletes_rules.

    " a cell typed before the move goes with its rule
    DATA temp12 TYPE string_table.
    DATA lo_app TYPE REF TO zabaputil_cl_util_dmn_editor.
    FIELD-SYMBOLS <temp14> LIKE LINE OF lo_app->t_row.
    DATA temp15 LIKE sy-tabix.
    FIELD-SYMBOLS <temp16> LIKE LINE OF lo_app->t_row.
    DATA temp17 LIKE sy-tabix.
    FIELD-SYMBOLS <temp15> LIKE LINE OF <temp16>-t_output.
    DATA temp16 LIKE sy-tabix.
    FIELD-SYMBOLS <temp18> LIKE LINE OF lo_app->t_row.
    DATA temp19 LIKE sy-tabix.
    DATA temp20 TYPE string_table.
    FIELD-SYMBOLS <temp22> LIKE LINE OF lo_app->t_row.
    DATA temp23 LIKE sy-tabix.
    DATA temp24 TYPE string_table.
    DATA temp26 TYPE string_table.
    FIELD-SYMBOLS <temp28> LIKE LINE OF lo_app->t_row.
    DATA temp29 LIKE sy-tabix.
    DATA temp30 TYPE string_table.
    FIELD-SYMBOLS <temp32> LIKE LINE OF lo_app->t_row.
    DATA temp33 LIKE sy-tabix.
    FIELD-SYMBOLS <temp34> LIKE LINE OF lo_app->t_row.
    DATA temp35 LIKE sy-tabix.
    CLEAR temp12.
    INSERT `3` INTO TABLE temp12.
    mo_test->set_value( name  = `/T_ROW/2/T_OUTPUT/0/TEXT`
                        value = `0.01` )->click( event = `RULE_UP`
                                                t_arg = temp12 ).
    lo_app = app( ).
    temp15 = sy-tabix.
    READ TABLE lo_app->t_row INDEX 2 ASSIGNING <temp14>.
    sy-tabix = temp15.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `r3`
                                        act = <temp14>-id ).
    temp17 = sy-tabix.
    READ TABLE lo_app->t_row INDEX 2 ASSIGNING <temp16>.
    sy-tabix = temp17.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp16 = sy-tabix.
    READ TABLE <temp16>-t_output INDEX 1 ASSIGNING <temp15>.
    sy-tabix = temp16.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `0.01`
                                        act = <temp15>-text ).
    temp19 = sy-tabix.
    READ TABLE lo_app->t_row INDEX 2 ASSIGNING <temp18>.
    sy-tabix = temp19.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = <temp18>-rule ).

    CLEAR temp20.
    INSERT `1` INTO TABLE temp20.
    mo_test->click( event = `RULE_DOWN`
                    t_arg = temp20 ).
    lo_app = app( ).
    temp23 = sy-tabix.
    READ TABLE lo_app->t_row INDEX 2 ASSIGNING <temp22>.
    sy-tabix = temp23.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `r1`
                                        act = <temp22>-id ).

    " the first rule cannot go further up, the last not further down
    CLEAR temp24.
    INSERT `1` INTO TABLE temp24.
    mo_test->click( event = `RULE_UP`
                    t_arg = temp24 ).
    CLEAR temp26.
    INSERT `3` INTO TABLE temp26.
    mo_test->click( event = `RULE_DOWN`
                    t_arg = temp26 ).
    lo_app = app( ).
    temp29 = sy-tabix.
    READ TABLE lo_app->t_row INDEX 1 ASSIGNING <temp28>.
    sy-tabix = temp29.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `r3`
                                        act = <temp28>-id ).

    CLEAR temp30.
    INSERT `1` INTO TABLE temp30.
    mo_test->click( event = `RULE_DELETE`
                    t_arg = temp30 ).
    lo_app = app( ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_app->t_row ) ).
    temp33 = sy-tabix.
    READ TABLE lo_app->t_row INDEX 1 ASSIGNING <temp32>.
    sy-tabix = temp33.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `r1`
                                        act = <temp32>-id ).
    temp35 = sy-tabix.
    READ TABLE lo_app->t_row INDEX 1 ASSIGNING <temp34>.
    sy-tabix = temp35.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = <temp34>-rule ).

  ENDMETHOD.

  METHOD keeps_the_hit_policy.
    DATA temp4 TYPE xsdboolean.
    DATA temp5 TYPE xsdboolean.

    mo_test->set_value( name  = `/HIT_POLICY`
                        value = `COLLECT` ).
    mo_test->set_value( name  = `/AGGREGATION`
                        value = `SUM` )->click( `SOURCE` ).
    temp4 = boolc( app( )->source CS `hitPolicy="COLLECT" aggregation="SUM"` ).
    cl_abap_unit_assert=>assert_true( temp4 ).

    " an aggregation belongs to COLLECT only - the dialog is closed first, as
    " its Close button does in the browser, so that the edit is one of the page
    mo_test->close_layer( z2ui5_if_client=>cs_view-popup ).
    mo_test->set_value( name  = `/HIT_POLICY`
                        value = `FIRST` )->click( `SOURCE` ).
    temp5 = boolc( app( )->source CS `hitPolicy="FIRST">` ).
    cl_abap_unit_assert=>assert_true( temp5 ).

  ENDMETHOD.

  METHOD downloads_the_file.
    DATA lv_uri TYPE string.
    DATA lv_xml TYPE string.
    DATA ls_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    FIELD-SYMBOLS <temp36> LIKE LINE OF ls_model-t_decision.
    DATA temp37 LIKE sy-tabix.
    FIELD-SYMBOLS <temp17> LIKE LINE OF <temp36>-decision_table-t_rule.
    DATA temp18 LIKE sy-tabix.
    FIELD-SYMBOLS <temp1> LIKE LINE OF <temp17>-t_output_entry.
    DATA temp2 LIKE sy-tabix.

    mo_test->set_value( name  = `/T_ROW/0/T_OUTPUT/0/TEXT`
                        value = `0.25` )->click( `DOWNLOAD` ).

    " declared: the downport writes the inferred type without its class
    lv_uri = downloaded( `discount.dmn` ).

    " the file is the model with the cell typed
    lv_xml = zabaputil_cl_util_dmn_context=>conv_get_string_by_xstring(
                       zabaputil_cl_util_dmn_context=>conv_get_xstring_by_data_uri( lv_uri ) ).
    ls_model = zabaputil_cl_util_dmn_parse=>parse( lv_xml ).
    temp37 = sy-tabix.
    READ TABLE ls_model-t_decision INDEX 1 ASSIGNING <temp36>.
    sy-tabix = temp37.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp18 = sy-tabix.
    READ TABLE <temp36>-decision_table-t_rule INDEX 1 ASSIGNING <temp17>.
    sy-tabix = temp18.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp2 = sy-tabix.
    READ TABLE <temp17>-t_output_entry INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
      exp = `0.25`
      act = <temp1> ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_model-t_decision ) ).

  ENDMETHOD.

  METHOD loads_the_xml_of_the_dialog.
    DATA temp6 TYPE xsdboolean.
    DATA temp7 TYPE xsdboolean.
    DATA lo_app TYPE REF TO zabaputil_cl_util_dmn_editor.
    DATA temp38 TYPE zabaputil_cl_util_dmn_editor=>ty_t_option.
    DATA temp39 LIKE LINE OF temp38.
    DATA temp8 TYPE xsdboolean.
    DATA temp9 TYPE xsdboolean.

    mo_test->click( `SOURCE` ).
    temp6 = boolc( mo_test->get_popup( ) CS `Load this XML` ).
    cl_abap_unit_assert=>assert_true( temp6 ).
    temp7 = boolc( app( )->source CS `<decisionTable` ).
    cl_abap_unit_assert=>assert_true( temp7 ).

    mo_test->set_value( name  = `/SOURCE`
                        value = two_tables( ) )->click( `SOURCE_APPLY` ).

    lo_app = app( ).
    CLEAR temp38.
    temp39-key = `1`.
    temp39-text = `Zone`.
    INSERT temp39 INTO TABLE temp38.
    temp39-key = `2`.
    temp39-text = `Cost`.
    INSERT temp39 INTO TABLE temp38.
    cl_abap_unit_assert=>assert_equals(
      exp = temp38
      act = lo_app->t_decision ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_app->t_row ) ).
    cl_abap_unit_assert=>assert_equals( exp = `FIRST`
                                        act = lo_app->hit_policy ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_app->t_test ) ).
    " what this file holds and a download loses
    cl_abap_unit_assert=>assert_true( lo_app->note_visible ).
    temp8 = boolc( lo_app->note CS `the diagram`
AND lo_app->note CS `businessKnowledgeModel` ).
    cl_abap_unit_assert=>assert_true( temp8 ).
    temp9 = boolc( mo_test->get_view( z2ui5_if_client=>cs_view-main ) CS `When Country` ).
    cl_abap_unit_assert=>assert_true( temp9 ).

  ENDMETHOD.

  METHOD switches_the_decision.
    DATA lo_app TYPE REF TO zabaputil_cl_util_dmn_editor.
    DATA temp10 TYPE xsdboolean.
    DATA temp40 TYPE zabaputil_cl_util_dmn_editor=>ty_t_result.
    DATA temp41 LIKE LINE OF temp40.
    FIELD-SYMBOLS <temp42> LIKE LINE OF lo_app->t_row.
    DATA temp43 LIKE sy-tabix.
    FIELD-SYMBOLS <temp19> LIKE LINE OF <temp42>-t_output.
    DATA temp20 LIKE sy-tabix.

    mo_test->click( `SOURCE` ).
    mo_test->set_value( name  = `/SOURCE`
                        value = two_tables( ) )->click( `SOURCE_APPLY` ).

    " a cell of the first table, then the second table chosen: the Select
    " has written the new key when the event arrives
    mo_test->set_value( name  = `/T_ROW/1/T_OUTPUT/0/TEXT`
                        value = `"far"` ).
    mo_test->set_value( name  = `/DECISION_KEY`
                        value = `2` )->click( `DECISION` ).

    lo_app = app( ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lo_app->t_row ) ).
    cl_abap_unit_assert=>assert_equals( exp = `UNIQUE`
                                        act = lo_app->hit_policy ).
    temp10 = boolc( mo_test->get_view( z2ui5_if_client=>cs_view-main ) CS `When Weight` ).
    cl_abap_unit_assert=>assert_true( temp10 ).

    " the cell of the first table was kept: Cost sees the new zone
    mo_test->set_value( name  = `/T_ROW/1/T_INPUT/0/TEXT`
                        value = `"far"` ).
    mo_test->set_value( name  = `/T_TEST/0/VALUE`
                        value = `"FR"` ).
    mo_test->set_value( name  = `/T_TEST/1/VALUE`
                        value = `3` )->click( `EVALUATE` ).
    lo_app = app( ).
    cl_abap_unit_assert=>assert_equals( exp = `15`
                                        act = lo_app->result ).
    CLEAR temp40.
    temp41-name = `Zone`.
    temp41-value = `"far"`.
    INSERT temp41 INTO TABLE temp40.
    temp41-name = `Cost`.
    temp41-value = `15`.
    INSERT temp41 INTO TABLE temp40.
    cl_abap_unit_assert=>assert_equals(
      exp = temp40
      act = lo_app->t_result ).

    mo_test->set_value( name  = `/DECISION_KEY`
                        value = `1` )->click( `DECISION` ).
    lo_app = app( ).
    temp43 = sy-tabix.
    READ TABLE lo_app->t_row INDEX 2 ASSIGNING <temp42>.
    sy-tabix = temp43.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp20 = sy-tabix.
    READ TABLE <temp42>-t_output INDEX 1 ASSIGNING <temp19>.
    sy-tabix = temp20.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `"far"`
                                        act = <temp19>-text ).

  ENDMETHOD.

  METHOD uploads_a_file.

    DATA lv_uri TYPE string.
    DATA lo_app TYPE REF TO zabaputil_cl_util_dmn_editor.
    lv_uri = `data:application/octet-stream;base64,` &&
                   zabaputil_cl_util_dmn_context=>conv_encode_x_base64(
                       zabaputil_cl_util_dmn_context=>conv_get_xstring_by_string( two_tables( ) ) ).

    mo_test->set_value( name  = `/UPLOAD`
                        value = lv_uri ).
    mo_test->set_value( name  = `/UPLOAD_NAME`
                        value = `shipping.dmn` )->click( `UPLOAD` ).

    lo_app = app( ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_app->t_decision ) ).
    cl_abap_unit_assert=>assert_initial( lo_app->upload ).

    " the download carries the name of the file opened
    mo_test->click( `DOWNLOAD` ).
    cl_abap_unit_assert=>assert_not_initial( downloaded( `shipping.dmn` ) ).

  ENDMETHOD.

  METHOD refuses_what_is_no_model.
    DATA lv_response TYPE string.
    DATA temp11 TYPE xsdboolean.

    mo_test->click( `SOURCE` ).
    mo_test->set_value( name  = `/SOURCE`
                        value = `<html><body>no model</body></html>` )->click( `SOURCE_APPLY` ).

    " an error box (the response is read as text: the table types of the
    " simulator have no form the 7.02 lint of this repository can read)
    lv_response = mo_test->get_response_json( ).
    temp11 = boolc( lv_response CS `"MESSAGE_BOX","error"` ).
    cl_abap_unit_assert=>assert_true( temp11 ).
    " the model shown stays
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( app( )->t_row ) ).

  ENDMETHOD.

  METHOD example_again.

    DATA temp44 TYPE string_table.
    CLEAR temp44.
    INSERT `1` INTO TABLE temp44.
    mo_test->click( event = `RULE_DELETE`
                    t_arg = temp44 ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( app( )->t_row ) ).

    mo_test->click( `EXAMPLE` ).

    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( app( )->t_row ) ).

  ENDMETHOD.

ENDCLASS.
