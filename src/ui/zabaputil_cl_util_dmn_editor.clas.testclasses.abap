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

    mo_test = z2ui5_cl_frontend_sim=>start_instance( NEW zabaputil_cl_util_dmn_editor( ) ).

  ENDMETHOD.

  METHOD app.

    " the instance of the last roundtrip - an older one is a dead copy
    result = CAST #( mo_test->get_app_instance( ) ).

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
    DATA(lv_response) = mo_test->get_response_json( ).
    DATA(lv_prefix) = `data:application/xml;base64,`.

    cl_abap_unit_assert=>assert_true( xsdbool( lv_response CS z2ui5_if_client=>cs_event-download_b64_file
                                           AND lv_response CS lv_prefix
                                           AND lv_response CS |"{ file_name }"| ) ).
    result = lv_prefix && substring_before( val = substring_after( val = lv_response
                                                                   sub = lv_prefix )
                                            sub = `"` ).

  ENDMETHOD.

  METHOD starts_with_the_example.

    DATA(lo_app) = app( ).

    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lo_app->t_row ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1`
                                        act = lo_app->decision_key ).
    cl_abap_unit_assert=>assert_equals( exp = `UNIQUE`
                                        act = lo_app->hit_policy ).
    cl_abap_unit_assert=>assert_equals( exp = `>= 1000`
                                        act = lo_app->t_row[ 1 ]-t_input[ 2 ]-text ).
    cl_abap_unit_assert=>assert_equals( exp = `large orders`
                                        act = lo_app->t_row[ 1 ]-t_annotation[ 1 ]-text ).
    cl_abap_unit_assert=>assert_false( lo_app->note_visible ).
    DATA(lv_view) = mo_test->get_view( z2ui5_if_client=>cs_view-main ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_view CS `When Customer`
                                           AND lv_view CS `Then Discount` ) ).

  ENDMETHOD.

  METHOD evaluates_a_changed_cell.

    mo_test->click( `EVALUATE` ).
    cl_abap_unit_assert=>assert_equals( exp = `0.1`
                                        act = app( )->result ).
    cl_abap_unit_assert=>assert_initial( app( )->t_message ).

    " the user types another discount into the first rule
    mo_test->set_value( name  = `/T_ROW/0/T_OUTPUT/0/TEXT`
                        value = `0.25` )->click( `EVALUATE` ).

    cl_abap_unit_assert=>assert_equals( exp = `0.25`
                                        act = app( )->result ).
    cl_abap_unit_assert=>assert_equals(
      exp = VALUE zabaputil_cl_util_dmn_editor=>ty_t_result( ( name = `Discount` value = `0.25` ) )
      act = app( )->t_result ).

    " and other inputs
    mo_test->set_value( name  = `/T_TEST/0/VALUE`
                        value = `"Private"` )->click( `EVALUATE` ).
    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = app( )->result ).

  ENDMETHOD.

  METHOD messages_of_a_bad_cell.

    mo_test->set_value( name  = `/T_ROW/0/T_OUTPUT/0/TEXT`
                        value = `1 +` )->click( `EVALUATE` ).

    " a table expression on the result of a method call does not transpile
    DATA(lo_app) = app( ).
    cl_abap_unit_assert=>assert_equals( exp = `null`
                                        act = lo_app->result ).
    cl_abap_unit_assert=>assert_equals( exp = `PARSE_ERROR`
                                        act = lo_app->t_message[ 1 ]-code ).

  ENDMETHOD.

  METHOD adds_a_rule.

    mo_test->click( `RULE_ADD` ).

    DATA(lo_app) = app( ).
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lines( lo_app->t_row ) ).
    cl_abap_unit_assert=>assert_equals(
      exp = VALUE zabaputil_cl_util_dmn_editor=>ty_s_row(
                rule         = 4
                id           = `rule_4`
                t_input      = VALUE #( ( text = `-` ) ( text = `-` ) )
                t_output     = VALUE #( ( text = `` ) )
                t_annotation = VALUE #( ( text = `` ) ) )
      act = lo_app->t_row[ 4 ] ).

  ENDMETHOD.

  METHOD moves_and_deletes_rules.

    " a cell typed before the move goes with its rule
    mo_test->set_value( name  = `/T_ROW/2/T_OUTPUT/0/TEXT`
                        value = `0.01` )->click( event = `RULE_UP`
                                                t_arg = VALUE #( ( `3` ) ) ).
    DATA(lo_app) = app( ).
    cl_abap_unit_assert=>assert_equals( exp = `r3`
                                        act = lo_app->t_row[ 2 ]-id ).
    cl_abap_unit_assert=>assert_equals( exp = `0.01`
                                        act = lo_app->t_row[ 2 ]-t_output[ 1 ]-text ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lo_app->t_row[ 2 ]-rule ).

    mo_test->click( event = `RULE_DOWN`
                    t_arg = VALUE #( ( `1` ) ) ).
    lo_app = app( ).
    cl_abap_unit_assert=>assert_equals( exp = `r1`
                                        act = lo_app->t_row[ 2 ]-id ).

    " the first rule cannot go further up, the last not further down
    mo_test->click( event = `RULE_UP`
                    t_arg = VALUE #( ( `1` ) ) ).
    mo_test->click( event = `RULE_DOWN`
                    t_arg = VALUE #( ( `3` ) ) ).
    lo_app = app( ).
    cl_abap_unit_assert=>assert_equals( exp = `r3`
                                        act = lo_app->t_row[ 1 ]-id ).

    mo_test->click( event = `RULE_DELETE`
                    t_arg = VALUE #( ( `1` ) ) ).
    lo_app = app( ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_app->t_row ) ).
    cl_abap_unit_assert=>assert_equals( exp = `r1`
                                        act = lo_app->t_row[ 1 ]-id ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lo_app->t_row[ 1 ]-rule ).

  ENDMETHOD.

  METHOD keeps_the_hit_policy.

    mo_test->set_value( name  = `/HIT_POLICY`
                        value = `COLLECT` ).
    mo_test->set_value( name  = `/AGGREGATION`
                        value = `SUM` )->click( `SOURCE` ).
    cl_abap_unit_assert=>assert_true( xsdbool( app( )->source CS `hitPolicy="COLLECT" aggregation="SUM"` ) ).

    " an aggregation belongs to COLLECT only - the dialog is closed first, as
    " its Close button does in the browser, so that the edit is one of the page
    mo_test->close_layer( z2ui5_if_client=>cs_view-popup ).
    mo_test->set_value( name  = `/HIT_POLICY`
                        value = `FIRST` )->click( `SOURCE` ).
    cl_abap_unit_assert=>assert_true( xsdbool( app( )->source CS `hitPolicy="FIRST">` ) ).

  ENDMETHOD.

  METHOD downloads_the_file.

    mo_test->set_value( name  = `/T_ROW/0/T_OUTPUT/0/TEXT`
                        value = `0.25` )->click( `DOWNLOAD` ).

    " declared: the downport writes the inferred type without its class
    DATA(lv_uri) = downloaded( `discount.dmn` ).

    " the file is the model with the cell typed
    DATA(lv_xml) = zabaputil_cl_util_dmn_context=>conv_get_string_by_xstring(
                       zabaputil_cl_util_dmn_context=>conv_get_xstring_by_data_uri( lv_uri ) ).
    DATA(ls_model) = zabaputil_cl_util_dmn_parse=>parse( lv_xml ).
    cl_abap_unit_assert=>assert_equals(
      exp = `0.25`
      act = ls_model-t_decision[ 1 ]-decision_table-t_rule[ 1 ]-t_output_entry[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_model-t_decision ) ).

  ENDMETHOD.

  METHOD loads_the_xml_of_the_dialog.

    mo_test->click( `SOURCE` ).
    cl_abap_unit_assert=>assert_true( xsdbool( mo_test->get_popup( ) CS `Load this XML` ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( app( )->source CS `<decisionTable` ) ).

    mo_test->set_value( name  = `/SOURCE`
                        value = two_tables( ) )->click( `SOURCE_APPLY` ).

    DATA(lo_app) = app( ).
    cl_abap_unit_assert=>assert_equals(
      exp = VALUE zabaputil_cl_util_dmn_editor=>ty_t_option( ( key = `1` text = `Zone` )
                                                             ( key = `2` text = `Cost` ) )
      act = lo_app->t_decision ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_app->t_row ) ).
    cl_abap_unit_assert=>assert_equals( exp = `FIRST`
                                        act = lo_app->hit_policy ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_app->t_test ) ).
    " what this file holds and a download loses
    cl_abap_unit_assert=>assert_true( lo_app->note_visible ).
    cl_abap_unit_assert=>assert_true( xsdbool( lo_app->note CS `the diagram`
                                           AND lo_app->note CS `businessKnowledgeModel` ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( mo_test->get_view( z2ui5_if_client=>cs_view-main ) CS `When Country` ) ).

  ENDMETHOD.

  METHOD switches_the_decision.

    mo_test->click( `SOURCE` ).
    mo_test->set_value( name  = `/SOURCE`
                        value = two_tables( ) )->click( `SOURCE_APPLY` ).

    " a cell of the first table, then the second table chosen: the Select
    " has written the new key when the event arrives
    mo_test->set_value( name  = `/T_ROW/1/T_OUTPUT/0/TEXT`
                        value = `"far"` ).
    mo_test->set_value( name  = `/DECISION_KEY`
                        value = `2` )->click( `DECISION` ).

    DATA(lo_app) = app( ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lo_app->t_row ) ).
    cl_abap_unit_assert=>assert_equals( exp = `UNIQUE`
                                        act = lo_app->hit_policy ).
    cl_abap_unit_assert=>assert_true( xsdbool( mo_test->get_view( z2ui5_if_client=>cs_view-main ) CS `When Weight` ) ).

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
    cl_abap_unit_assert=>assert_equals(
      exp = VALUE zabaputil_cl_util_dmn_editor=>ty_t_result( ( name = `Zone` value = `"far"` )
                                                             ( name = `Cost` value = `15` ) )
      act = lo_app->t_result ).

    mo_test->set_value( name  = `/DECISION_KEY`
                        value = `1` )->click( `DECISION` ).
    lo_app = app( ).
    cl_abap_unit_assert=>assert_equals( exp = `"far"`
                                        act = lo_app->t_row[ 2 ]-t_output[ 1 ]-text ).

  ENDMETHOD.

  METHOD uploads_a_file.

    DATA(lv_uri) = `data:application/octet-stream;base64,` &&
                   zabaputil_cl_util_dmn_context=>conv_encode_x_base64(
                       zabaputil_cl_util_dmn_context=>conv_get_xstring_by_string( two_tables( ) ) ).

    mo_test->set_value( name  = `/UPLOAD`
                        value = lv_uri ).
    mo_test->set_value( name  = `/UPLOAD_NAME`
                        value = `shipping.dmn` )->click( `UPLOAD` ).

    DATA(lo_app) = app( ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lo_app->t_decision ) ).
    cl_abap_unit_assert=>assert_initial( lo_app->upload ).

    " the download carries the name of the file opened
    mo_test->click( `DOWNLOAD` ).
    cl_abap_unit_assert=>assert_not_initial( downloaded( `shipping.dmn` ) ).

  ENDMETHOD.

  METHOD refuses_what_is_no_model.

    mo_test->click( `SOURCE` ).
    mo_test->set_value( name  = `/SOURCE`
                        value = `<html><body>no model</body></html>` )->click( `SOURCE_APPLY` ).

    " an error box (the response is read as text: the table types of the
    " simulator have no form the 7.02 lint of this repository can read)
    DATA(lv_response) = mo_test->get_response_json( ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_response CS `"MESSAGE_BOX","error"` ) ).
    " the model shown stays
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( app( )->t_row ) ).

  ENDMETHOD.

  METHOD example_again.

    mo_test->click( event = `RULE_DELETE`
                    t_arg = VALUE #( ( `1` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( app( )->t_row ) ).

    mo_test->click( `EXAMPLE` ).

    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( app( )->t_row ) ).

  ENDMETHOD.

ENDCLASS.
