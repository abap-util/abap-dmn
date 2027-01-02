CLASS ltcl_model DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS build FOR TESTING.

ENDCLASS.


CLASS ltcl_model IMPLEMENTATION.

  METHOD build.

    DATA temp1 TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    DATA temp2 TYPE zabaputil_cl_util_dmn_model=>ty_t_input_data.
    DATA temp4 LIKE LINE OF temp2.
    DATA temp6 TYPE zabaputil_cl_util_dmn_model=>ty_t_item_definition.
    DATA temp7 LIKE LINE OF temp6.
    DATA temp8 TYPE zabaputil_cl_util_dmn_model=>ty_t_decision.
    DATA temp9 LIKE LINE OF temp8.
    DATA temp10 TYPE zabaputil_cl_util_dmn_model=>ty_t_id.
    DATA temp12 TYPE zabaputil_cl_util_dmn_model=>ty_t_input.
    DATA temp13 LIKE LINE OF temp12.
    DATA temp15 TYPE zabaputil_cl_util_dmn_model=>ty_t_output.
    DATA temp16 LIKE LINE OF temp15.
    DATA temp17 TYPE zabaputil_cl_util_dmn_model=>ty_t_rule.
    DATA temp18 LIKE LINE OF temp17.
    DATA temp19 TYPE string_table.
    DATA temp21 TYPE string_table.
    DATA temp23 TYPE string_table.
    DATA temp25 TYPE string_table.
    DATA ls_model LIKE temp1.
    FIELD-SYMBOLS <temp2> LIKE LINE OF ls_model-t_decision.
    DATA temp3 LIKE sy-tabix.
    FIELD-SYMBOLS <temp10> LIKE LINE OF <temp2>-decision_table-t_rule.
    DATA temp11 LIKE sy-tabix.
    FIELD-SYMBOLS <temp13> LIKE LINE OF <temp10>-t_input_entry.
    DATA temp14 LIKE sy-tabix.
    FIELD-SYMBOLS <temp4> LIKE LINE OF ls_model-t_decision.
    DATA temp5 LIKE sy-tabix.
    CLEAR temp1.
    temp1-id = `d_discount`.
    temp1-name = `Discount`.
    temp1-namespace = `https://example.com/dmn/discount`.
    temp1-version = zabaputil_cl_util_dmn_model=>cs_version-v15.
    CLEAR temp2.
    temp4-id = `i_customer`.
    temp4-name = `Customer`.
    temp4-type_ref = `tCustomer`.
    INSERT temp4 INTO TABLE temp2.
    temp4-id = `i_amount`.
    temp4-name = `Order Amount`.
    temp4-type_ref = `number`.
    INSERT temp4 INTO TABLE temp2.
    temp1-t_input_data = temp2.
    CLEAR temp6.
    temp7-name = `tCustomer`.
    temp7-type_ref = `string`.
    temp7-allowed_values = `"Business","Private"`.
    INSERT temp7 INTO TABLE temp6.
    temp1-t_item_definition = temp6.
    CLEAR temp8.
    temp9-id = `d_disc`.
    temp9-name = `Discount`.
    temp9-type_ref = `number`.
    CLEAR temp10.
    INSERT `i_customer` INTO TABLE temp10.
    INSERT `i_amount` INTO TABLE temp10.
    temp9-t_required_input = temp10.
    temp9-kind = zabaputil_cl_util_dmn_model=>cs_kind-decision_table.
    CLEAR temp9-decision_table.
    temp9-decision_table-hit_policy = zabaputil_cl_util_dmn_model=>cs_hit_policy-unique.
    CLEAR temp12.
    temp13-label = `Customer`.
    temp13-expression = `Customer`.
    INSERT temp13 INTO TABLE temp12.
    temp13-label = `Order Amount`.
    temp13-expression = `Order Amount`.
    INSERT temp13 INTO TABLE temp12.
    temp9-decision_table-t_input = temp12.
    CLEAR temp15.
    temp16-name = `Discount`.
    temp16-type_ref = `number`.
    INSERT temp16 INTO TABLE temp15.
    temp9-decision_table-t_output = temp15.
    CLEAR temp17.
    CLEAR temp19.
    INSERT `"Business"` INTO TABLE temp19.
    INSERT `>= 1000` INTO TABLE temp19.
    temp18-t_input_entry = temp19.
    CLEAR temp21.
    INSERT `0.10` INTO TABLE temp21.
    temp18-t_output_entry = temp21.
    INSERT temp18 INTO TABLE temp17.
    CLEAR temp23.
    INSERT `"Private"` INTO TABLE temp23.
    INSERT `-` INTO TABLE temp23.
    temp18-t_input_entry = temp23.
    CLEAR temp25.
    INSERT `0` INTO TABLE temp25.
    temp18-t_output_entry = temp25.
    INSERT temp18 INTO TABLE temp17.
    temp9-decision_table-t_rule = temp17.
    INSERT temp9 INTO TABLE temp8.
    temp1-t_decision = temp8.
    ls_model = temp1.

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_model-t_input_data ) ).
    temp3 = sy-tabix.
    READ TABLE ls_model-t_decision INDEX 1 ASSIGNING <temp2>.
    sy-tabix = temp3.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp11 = sy-tabix.
    READ TABLE <temp2>-decision_table-t_rule INDEX 1 ASSIGNING <temp10>.
    sy-tabix = temp11.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp14 = sy-tabix.
    READ TABLE <temp10>-t_input_entry INDEX 2 ASSIGNING <temp13>.
    sy-tabix = temp14.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `>= 1000`
                                        act = <temp13> ).
    temp5 = sy-tabix.
    READ TABLE ls_model-t_decision INDEX 1 ASSIGNING <temp4>.
    sy-tabix = temp5.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `decisionTable`
                                        act = <temp4>-kind ).

  ENDMETHOD.

ENDCLASS.
