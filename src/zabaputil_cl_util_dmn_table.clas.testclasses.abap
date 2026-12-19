CLASS ltcl_table DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    DATA mo_feel TYPE REF TO zabaputil_cl_util_dmn_feel.

    METHODS setup.

    "! A table over Age and Risk with the outputs Status and Rate; the rules
    "! of this one overlap on purpose:
    "! 1 >= 18  "Low"     "Approved" "Best"
    "! 2 >= 18  -         "Approved" "Standard"
    "! 3 < 18   -         "Declined" "Standard"
    "! 4 -      "High"    "Declined" "Standard"
    METHODS table
      IMPORTING
        hit_policy    TYPE string
        aggregation   TYPE string OPTIONAL
        outputs       TYPE i DEFAULT 2
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.

    METHODS run
      IMPORTING
        table         TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table
        age           TYPE i
        risk          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS unique FOR TESTING.
    METHODS unique_violated FOR TESTING.
    METHODS any FOR TESTING.
    METHODS any_violated FOR TESTING.
    METHODS first FOR TESTING.
    METHODS priority FOR TESTING.
    METHODS rule_order FOR TESTING.
    METHODS output_order FOR TESTING.
    METHODS collect FOR TESTING.
    METHODS collect_sum FOR TESTING.
    METHODS collect_min_max FOR TESTING.
    METHODS collect_count FOR TESTING.
    METHODS defaults FOR TESTING.
    METHODS no_hit FOR TESTING.
    METHODS bad_entry FOR TESTING.
    METHODS split FOR TESTING.

ENDCLASS.


CLASS ltcl_table IMPLEMENTATION.

  METHOD setup.

    CREATE OBJECT mo_feel.

  ENDMETHOD.

  METHOD table.
    DATA temp1 TYPE zabaputil_cl_util_dmn_model=>ty_t_input.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 TYPE zabaputil_cl_util_dmn_model=>ty_t_output.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp5 TYPE zabaputil_cl_util_dmn_model=>ty_t_rule.
    DATA temp6 LIKE LINE OF temp5.
    DATA temp7 TYPE string_table.
    DATA temp9 TYPE string_table.
    DATA temp11 TYPE string_table.
    DATA temp13 TYPE string_table.
    DATA temp15 TYPE string_table.
    DATA temp17 TYPE string_table.
    DATA temp19 TYPE string_table.
    DATA temp21 TYPE string_table.
      FIELD-SYMBOLS <rule> LIKE LINE OF result-t_rule.

    CLEAR result.
    result-hit_policy = hit_policy.
    result-aggregation = aggregation.
    CLEAR temp1.
    temp2-label = `Age`.
    temp2-expression = `Age`.
    INSERT temp2 INTO TABLE temp1.
    temp2-label = `Risk`.
    temp2-expression = `Risk`.
    INSERT temp2 INTO TABLE temp1.
    result-t_input = temp1.
    CLEAR temp3.
    temp4-name = `Status`.
    temp4-output_values = `"Declined","Approved"`.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Rate`.
    temp4-output_values = `"Best","Standard"`.
    INSERT temp4 INTO TABLE temp3.
    result-t_output = temp3.
    CLEAR temp5.
    temp6-id = `r1`.
    CLEAR temp7.
    INSERT `>= 18` INTO TABLE temp7.
    INSERT `"Low"` INTO TABLE temp7.
    temp6-t_input_entry = temp7.
    CLEAR temp9.
    INSERT `"Approved"` INTO TABLE temp9.
    INSERT `"Best"` INTO TABLE temp9.
    temp6-t_output_entry = temp9.
    INSERT temp6 INTO TABLE temp5.
    temp6-id = `r2`.
    CLEAR temp11.
    INSERT `>= 18` INTO TABLE temp11.
    INSERT `-` INTO TABLE temp11.
    temp6-t_input_entry = temp11.
    CLEAR temp13.
    INSERT `"Approved"` INTO TABLE temp13.
    INSERT `"Standard"` INTO TABLE temp13.
    temp6-t_output_entry = temp13.
    INSERT temp6 INTO TABLE temp5.
    temp6-id = `r3`.
    CLEAR temp15.
    INSERT `< 18` INTO TABLE temp15.
    INSERT `-` INTO TABLE temp15.
    temp6-t_input_entry = temp15.
    CLEAR temp17.
    INSERT `"Declined"` INTO TABLE temp17.
    INSERT `"Standard"` INTO TABLE temp17.
    temp6-t_output_entry = temp17.
    INSERT temp6 INTO TABLE temp5.
    temp6-id = `r4`.
    CLEAR temp19.
    INSERT `-` INTO TABLE temp19.
    INSERT `"High"` INTO TABLE temp19.
    temp6-t_input_entry = temp19.
    CLEAR temp21.
    INSERT `"Declined"` INTO TABLE temp21.
    INSERT `"Standard"` INTO TABLE temp21.
    temp6-t_output_entry = temp21.
    INSERT temp6 INTO TABLE temp5.
    result-t_rule = temp5.

    IF outputs = 1.
      DELETE result-t_output INDEX 2.
      LOOP AT result-t_rule ASSIGNING <rule>.
        DELETE <rule>-t_output_entry INDEX 2.
      ENDLOOP.
    ENDIF.

  ENDMETHOD.

  METHOD run.

    DATA temp1 TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp7 TYPE decfloat34.
    DATA lo_scope TYPE REF TO zabaputil_cl_util_dmn_value.
    CLEAR temp1.
    temp2-name = `Age`.
    temp7 = age.
    temp2-value = zabaputil_cl_util_dmn_value=>number( temp7 ).
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `Risk`.
    temp2-value = zabaputil_cl_util_dmn_value=>string( risk ).
    INSERT temp2 INTO TABLE temp1.
    lo_scope = zabaputil_cl_util_dmn_value=>context( temp1 ).
    result = zabaputil_cl_util_dmn_table=>evaluate( table   = table
                                                    scope   = lo_scope
                                                    feel    = mo_feel
                                                    element = `Approval` )->to_string( ).

  ENDMETHOD.

  METHOD unique.

    DATA ls_table TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    ls_table = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-unique ).
    cl_abap_unit_assert=>assert_equals( exp = `{Status: "Declined", Rate: "Standard"}`
                                        act = run( table = ls_table
                                                   age   = 17
                                                   risk  = `Low` ) ).
    cl_abap_unit_assert=>assert_initial( mo_feel->t_message ).

  ENDMETHOD.

  METHOD unique_violated.

    DATA ls_table TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    FIELD-SYMBOLS <temp3> LIKE LINE OF mo_feel->t_message.
    DATA temp4 LIKE sy-tabix.
    ls_table = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-unique ).
    cl_abap_unit_assert=>assert_equals( exp = `null`
                                        act = run( table = ls_table
                                                   age   = 18
                                                   risk  = `Low` ) ).
    temp4 = sy-tabix.
    READ TABLE mo_feel->t_message INDEX 1 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `HIT_POLICY`
                                        act = <temp3>-code ).

  ENDMETHOD.

  METHOD any.

    " rules 3 and 4 match with the same output
    DATA ls_table TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    ls_table = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-any ).
    cl_abap_unit_assert=>assert_equals( exp = `{Status: "Declined", Rate: "Standard"}`
                                        act = run( table = ls_table
                                                   age   = 17
                                                   risk  = `High` ) ).

  ENDMETHOD.

  METHOD any_violated.

    DATA ls_table TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    FIELD-SYMBOLS <temp5> LIKE LINE OF mo_feel->t_message.
    DATA temp6 LIKE sy-tabix.
    ls_table = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-any ).
    cl_abap_unit_assert=>assert_equals( exp = `null`
                                        act = run( table = ls_table
                                                   age   = 18
                                                   risk  = `High` ) ).
    temp6 = sy-tabix.
    READ TABLE mo_feel->t_message INDEX 1 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `HIT_POLICY`
                                        act = <temp5>-code ).

  ENDMETHOD.

  METHOD first.

    DATA ls_table TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    ls_table = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-first ).
    cl_abap_unit_assert=>assert_equals( exp = `{Status: "Approved", Rate: "Best"}`
                                        act = run( table = ls_table
                                                   age   = 18
                                                   risk  = `Low` ) ).

  ENDMETHOD.

  METHOD priority.

    " rules 2 and 4 match: Declined comes first in the output values
    DATA ls_table TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    ls_table = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-priority ).
    cl_abap_unit_assert=>assert_equals( exp = `{Status: "Declined", Rate: "Standard"}`
                                        act = run( table = ls_table
                                                   age   = 18
                                                   risk  = `High` ) ).
    " rules 1 and 2: the same status, Best before Standard
    cl_abap_unit_assert=>assert_equals( exp = `{Status: "Approved", Rate: "Best"}`
                                        act = run( table = ls_table
                                                   age   = 18
                                                   risk  = `Low` ) ).

  ENDMETHOD.

  METHOD rule_order.

    DATA ls_table TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    ls_table = table( hit_policy = zabaputil_cl_util_dmn_model=>cs_hit_policy-rule_order
                            outputs    = 1 ).
    cl_abap_unit_assert=>assert_equals( exp = `["Approved", "Declined"]`
                                        act = run( table = ls_table
                                                   age   = 18
                                                   risk  = `High` ) ).

  ENDMETHOD.

  METHOD output_order.

    DATA ls_table TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    ls_table = table( hit_policy = zabaputil_cl_util_dmn_model=>cs_hit_policy-output_order
                            outputs    = 1 ).
    cl_abap_unit_assert=>assert_equals( exp = `["Declined", "Approved"]`
                                        act = run( table = ls_table
                                                   age   = 18
                                                   risk  = `High` ) ).

  ENDMETHOD.

  METHOD collect.

    DATA ls_table TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    ls_table = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-collect ).
    cl_abap_unit_assert=>assert_equals(
      exp = `[{Status: "Approved", Rate: "Best"}, {Status: "Approved", Rate: "Standard"}]`
      act = run( table = ls_table
                 age   = 18
                 risk  = `Low` ) ).

  ENDMETHOD.

  METHOD collect_sum.

    DATA temp7 TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    DATA temp8 TYPE zabaputil_cl_util_dmn_model=>ty_t_input.
    DATA temp9 LIKE LINE OF temp8.
    DATA temp10 TYPE zabaputil_cl_util_dmn_model=>ty_t_output.
    DATA temp11 LIKE LINE OF temp10.
    DATA temp12 TYPE zabaputil_cl_util_dmn_model=>ty_t_rule.
    DATA temp13 LIKE LINE OF temp12.
    DATA temp23 TYPE string_table.
    DATA temp25 TYPE string_table.
    DATA temp27 TYPE string_table.
    DATA temp29 TYPE string_table.
    DATA temp31 TYPE string_table.
    DATA temp33 TYPE string_table.
    DATA ls_table LIKE temp7.
    CLEAR temp7.
    temp7-hit_policy = zabaputil_cl_util_dmn_model=>cs_hit_policy-collect.
    temp7-aggregation = zabaputil_cl_util_dmn_model=>cs_aggregation-sum.
    CLEAR temp8.
    temp9-expression = `Age`.
    INSERT temp9 INTO TABLE temp8.
    temp7-t_input = temp8.
    CLEAR temp10.
    temp11-name = `Points`.
    INSERT temp11 INTO TABLE temp10.
    temp7-t_output = temp10.
    CLEAR temp12.
    CLEAR temp23.
    INSERT `> 10` INTO TABLE temp23.
    temp13-t_input_entry = temp23.
    CLEAR temp25.
    INSERT `1.5` INTO TABLE temp25.
    temp13-t_output_entry = temp25.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp27.
    INSERT `> 15` INTO TABLE temp27.
    temp13-t_input_entry = temp27.
    CLEAR temp29.
    INSERT `2` INTO TABLE temp29.
    temp13-t_output_entry = temp29.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp31.
    INSERT `> 99` INTO TABLE temp31.
    temp13-t_input_entry = temp31.
    CLEAR temp33.
    INSERT `100` INTO TABLE temp33.
    temp13-t_output_entry = temp33.
    INSERT temp13 INTO TABLE temp12.
    temp7-t_rule = temp12.
    ls_table = temp7.
    cl_abap_unit_assert=>assert_equals( exp = `3.5`
                                        act = run( table = ls_table
                                                   age   = 18
                                                   risk  = `` ) ).

  ENDMETHOD.

  METHOD collect_min_max.

    DATA temp8 TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    DATA temp14 TYPE zabaputil_cl_util_dmn_model=>ty_t_input.
    DATA temp15 LIKE LINE OF temp14.
    DATA temp16 TYPE zabaputil_cl_util_dmn_model=>ty_t_output.
    DATA temp17 LIKE LINE OF temp16.
    DATA temp18 TYPE zabaputil_cl_util_dmn_model=>ty_t_rule.
    DATA temp19 LIKE LINE OF temp18.
    DATA temp35 TYPE string_table.
    DATA temp37 TYPE string_table.
    DATA temp39 TYPE string_table.
    DATA temp41 TYPE string_table.
    DATA temp43 TYPE string_table.
    DATA temp45 TYPE string_table.
    DATA ls_table LIKE temp8.
    CLEAR temp8.
    temp8-hit_policy = zabaputil_cl_util_dmn_model=>cs_hit_policy-collect.
    temp8-aggregation = zabaputil_cl_util_dmn_model=>cs_aggregation-min.
    CLEAR temp14.
    temp15-expression = `Age`.
    INSERT temp15 INTO TABLE temp14.
    temp8-t_input = temp14.
    CLEAR temp16.
    temp17-name = `Points`.
    INSERT temp17 INTO TABLE temp16.
    temp8-t_output = temp16.
    CLEAR temp18.
    CLEAR temp35.
    INSERT `> 10` INTO TABLE temp35.
    temp19-t_input_entry = temp35.
    CLEAR temp37.
    INSERT `7` INTO TABLE temp37.
    temp19-t_output_entry = temp37.
    INSERT temp19 INTO TABLE temp18.
    CLEAR temp39.
    INSERT `> 15` INTO TABLE temp39.
    temp19-t_input_entry = temp39.
    CLEAR temp41.
    INSERT `2` INTO TABLE temp41.
    temp19-t_output_entry = temp41.
    INSERT temp19 INTO TABLE temp18.
    CLEAR temp43.
    INSERT `> 16` INTO TABLE temp43.
    temp19-t_input_entry = temp43.
    CLEAR temp45.
    INSERT `5` INTO TABLE temp45.
    temp19-t_output_entry = temp45.
    INSERT temp19 INTO TABLE temp18.
    temp8-t_rule = temp18.
    ls_table = temp8.
    cl_abap_unit_assert=>assert_equals( exp = `2`
                                        act = run( table = ls_table
                                                   age   = 18
                                                   risk  = `` ) ).
    ls_table-aggregation = zabaputil_cl_util_dmn_model=>cs_aggregation-max.
    cl_abap_unit_assert=>assert_equals( exp = `7`
                                        act = run( table = ls_table
                                                   age   = 18
                                                   risk  = `` ) ).

  ENDMETHOD.

  METHOD collect_count.

    DATA ls_table TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    ls_table = table( hit_policy  = zabaputil_cl_util_dmn_model=>cs_hit_policy-collect
                            aggregation = zabaputil_cl_util_dmn_model=>cs_aggregation-count
                            outputs     = 1 ).
    cl_abap_unit_assert=>assert_equals( exp = `2`
                                        act = run( table = ls_table
                                                   age   = 18
                                                   risk  = `High` ) ).
    " nothing matches: a count of 0
    DELETE ls_table-t_rule WHERE id <> `r1`.
    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = run( table = ls_table
                                                   age   = 3
                                                   risk  = `High` ) ).

  ENDMETHOD.

  METHOD defaults.

    DATA ls_table TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    FIELD-SYMBOLS <temp9> LIKE LINE OF ls_table-t_output.
    DATA temp10 LIKE sy-tabix.
    ls_table = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-unique ).
    DELETE ls_table-t_rule WHERE id <> `r1`.
    temp10 = sy-tabix.
    READ TABLE ls_table-t_output INDEX 1 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp9>-default_output = `"Pending"`.
    cl_abap_unit_assert=>assert_equals( exp = `{Status: "Pending", Rate: null}`
                                        act = run( table = ls_table
                                                   age   = 3
                                                   risk  = `High` ) ).

  ENDMETHOD.

  METHOD no_hit.

    DATA ls_table TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    ls_table = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-unique ).
    DELETE ls_table-t_rule WHERE id <> `r1`.
    cl_abap_unit_assert=>assert_equals( exp = `null`
                                        act = run( table = ls_table
                                                   age   = 3
                                                   risk  = `High` ) ).
    cl_abap_unit_assert=>assert_initial( mo_feel->t_message ).

  ENDMETHOD.

  METHOD bad_entry.

    " an input entry that does not parse: its rule does not match, a message says why
    DATA ls_table TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    FIELD-SYMBOLS <temp11> LIKE LINE OF ls_table-t_rule.
    DATA temp12 LIKE sy-tabix.
    FIELD-SYMBOLS <temp20> LIKE LINE OF <temp11>-t_input_entry.
    DATA temp21 LIKE sy-tabix.
    FIELD-SYMBOLS <temp13> LIKE LINE OF mo_feel->t_message.
    DATA temp14 LIKE sy-tabix.
    FIELD-SYMBOLS <temp15> LIKE LINE OF mo_feel->t_message.
    DATA temp16 LIKE sy-tabix.
    ls_table = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-first ).
    temp12 = sy-tabix.
    READ TABLE ls_table-t_rule INDEX 1 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp21 = sy-tabix.
    READ TABLE <temp11>-t_input_entry INDEX 1 ASSIGNING <temp20>.
    sy-tabix = temp21.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp20> = `>= `.
    cl_abap_unit_assert=>assert_equals( exp = `{Status: "Approved", Rate: "Standard"}`
                                        act = run( table = ls_table
                                                   age   = 18
                                                   risk  = `Low` ) ).
    temp14 = sy-tabix.
    READ TABLE mo_feel->t_message INDEX 1 ASSIGNING <temp13>.
    sy-tabix = temp14.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `PARSE_ERROR`
                                        act = <temp13>-code ).
    temp16 = sy-tabix.
    READ TABLE mo_feel->t_message INDEX 1 ASSIGNING <temp15>.
    sy-tabix = temp16.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Approval r1`
                                        act = <temp15>-element ).

  ENDMETHOD.

  METHOD split.

    DATA temp17 TYPE string_table.
    DATA temp19 TYPE string_table.
    CLEAR temp17.
    INSERT `"a,b"` INTO TABLE temp17.
    INSERT `[1..5]` INTO TABLE temp17.
    INSERT `f(1, 2)` INTO TABLE temp17.
    INSERT `"say \"x, y\""` INTO TABLE temp17.
    cl_abap_unit_assert=>assert_equals(
      exp = temp17
      act = zabaputil_cl_util_dmn_table=>split( ` "a,b", [1..5],f(1, 2) , "say \"x, y\"" ` ) ).
    CLEAR temp19.
    INSERT `"High  Risk"` INTO TABLE temp19.
    INSERT `"Low"` INTO TABLE temp19.
    cl_abap_unit_assert=>assert_equals(
      exp = temp19
      act = zabaputil_cl_util_dmn_table=>split( `  "High  Risk",  "Low"  ` ) ).

  ENDMETHOD.

ENDCLASS.
