CLASS ltcl_model DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS build FOR TESTING.

ENDCLASS.


CLASS ltcl_model IMPLEMENTATION.

  METHOD build.

    DATA(ls_model) = VALUE zabaputil_cl_util_dmn_model=>ty_s_definitions(
      id                = `d_discount`
      name              = `Discount`
      namespace         = `https://example.com/dmn/discount`
      version           = zabaputil_cl_util_dmn_model=>cs_version-v15
      t_input_data      = VALUE #( ( id = `i_customer` name = `Customer` type_ref = `tCustomer` )
                                   ( id = `i_amount` name = `Order Amount` type_ref = `number` ) )
      t_item_definition = VALUE #( ( name = `tCustomer` type_ref = `string`
                                     allowed_values = `"Business","Private"` ) )
      t_decision        = VALUE #(
        ( id               = `d_disc`
          name             = `Discount`
          type_ref         = `number`
          t_required_input = VALUE #( ( `i_customer` ) ( `i_amount` ) )
          kind             = zabaputil_cl_util_dmn_model=>cs_kind-decision_table
          decision_table   = VALUE #(
            hit_policy = zabaputil_cl_util_dmn_model=>cs_hit_policy-unique
            t_input    = VALUE #( ( label = `Customer` expression = `Customer` )
                                  ( label = `Order Amount` expression = `Order Amount` ) )
            t_output   = VALUE #( ( name = `Discount` type_ref = `number` ) )
            t_rule     = VALUE #( ( t_input_entry  = VALUE #( ( `"Business"` ) ( `>= 1000` ) )
                                    t_output_entry = VALUE #( ( `0.10` ) ) )
                                  ( t_input_entry  = VALUE #( ( `"Private"` ) ( `-` ) )
                                    t_output_entry = VALUE #( ( `0` ) ) ) ) ) ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_model-t_input_data ) ).
    cl_abap_unit_assert=>assert_equals( exp = `>= 1000`
                                        act = ls_model-t_decision[ 1 ]-decision_table-t_rule[ 1 ]-t_input_entry[ 2 ] ).
    cl_abap_unit_assert=>assert_equals( exp = `decisionTable`
                                        act = ls_model-t_decision[ 1 ]-kind ).

  ENDMETHOD.

ENDCLASS.
