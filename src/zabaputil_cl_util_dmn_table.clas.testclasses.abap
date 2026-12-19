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

    mo_feel = NEW #( ).

  ENDMETHOD.

  METHOD table.

    result = VALUE #(
      hit_policy  = hit_policy
      aggregation = aggregation
      t_input     = VALUE #( ( label = `Age` expression = `Age` )
                             ( label = `Risk` expression = `Risk` ) )
      t_output    = VALUE #( ( name = `Status` output_values = `"Declined","Approved"` )
                             ( name = `Rate` output_values = `"Best","Standard"` ) )
      t_rule      = VALUE #(
        ( id = `r1` t_input_entry = VALUE #( ( `>= 18` ) ( `"Low"` ) )  t_output_entry = VALUE #( ( `"Approved"` ) ( `"Best"` ) ) )
        ( id = `r2` t_input_entry = VALUE #( ( `>= 18` ) ( `-` ) )      t_output_entry = VALUE #( ( `"Approved"` ) ( `"Standard"` ) ) )
        ( id = `r3` t_input_entry = VALUE #( ( `< 18` ) ( `-` ) )       t_output_entry = VALUE #( ( `"Declined"` ) ( `"Standard"` ) ) )
        ( id = `r4` t_input_entry = VALUE #( ( `-` ) ( `"High"` ) )     t_output_entry = VALUE #( ( `"Declined"` ) ( `"Standard"` ) ) ) ) ).

    IF outputs = 1.
      DELETE result-t_output INDEX 2.
      LOOP AT result-t_rule ASSIGNING FIELD-SYMBOL(<rule>).
        DELETE <rule>-t_output_entry INDEX 2.
      ENDLOOP.
    ENDIF.

  ENDMETHOD.

  METHOD run.

    DATA(lo_scope) = zabaputil_cl_util_dmn_value=>context( VALUE #(
                         ( name = `Age` value = zabaputil_cl_util_dmn_value=>number( CONV decfloat34( age ) ) )
                         ( name = `Risk` value = zabaputil_cl_util_dmn_value=>string( risk ) ) ) ).
    result = zabaputil_cl_util_dmn_table=>evaluate( table   = table
                                                    scope   = lo_scope
                                                    feel    = mo_feel
                                                    element = `Approval` )->to_string( ).

  ENDMETHOD.

  METHOD unique.

    DATA(ls_table) = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-unique ).
    cl_abap_unit_assert=>assert_equals( exp = `{Status: "Declined", Rate: "Standard"}`
                                        act = run( table = ls_table
                                                   age   = 17
                                                   risk  = `Low` ) ).
    cl_abap_unit_assert=>assert_initial( mo_feel->t_message ).

  ENDMETHOD.

  METHOD unique_violated.

    DATA(ls_table) = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-unique ).
    cl_abap_unit_assert=>assert_equals( exp = `null`
                                        act = run( table = ls_table
                                                   age   = 18
                                                   risk  = `Low` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `HIT_POLICY`
                                        act = mo_feel->t_message[ 1 ]-code ).

  ENDMETHOD.

  METHOD any.

    " rules 3 and 4 match with the same output
    DATA(ls_table) = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-any ).
    cl_abap_unit_assert=>assert_equals( exp = `{Status: "Declined", Rate: "Standard"}`
                                        act = run( table = ls_table
                                                   age   = 17
                                                   risk  = `High` ) ).

  ENDMETHOD.

  METHOD any_violated.

    DATA(ls_table) = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-any ).
    cl_abap_unit_assert=>assert_equals( exp = `null`
                                        act = run( table = ls_table
                                                   age   = 18
                                                   risk  = `High` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `HIT_POLICY`
                                        act = mo_feel->t_message[ 1 ]-code ).

  ENDMETHOD.

  METHOD first.

    DATA(ls_table) = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-first ).
    cl_abap_unit_assert=>assert_equals( exp = `{Status: "Approved", Rate: "Best"}`
                                        act = run( table = ls_table
                                                   age   = 18
                                                   risk  = `Low` ) ).

  ENDMETHOD.

  METHOD priority.

    " rules 2 and 4 match: Declined comes first in the output values
    DATA(ls_table) = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-priority ).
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

    DATA(ls_table) = table( hit_policy = zabaputil_cl_util_dmn_model=>cs_hit_policy-rule_order
                            outputs    = 1 ).
    cl_abap_unit_assert=>assert_equals( exp = `["Approved", "Declined"]`
                                        act = run( table = ls_table
                                                   age   = 18
                                                   risk  = `High` ) ).

  ENDMETHOD.

  METHOD output_order.

    DATA(ls_table) = table( hit_policy = zabaputil_cl_util_dmn_model=>cs_hit_policy-output_order
                            outputs    = 1 ).
    cl_abap_unit_assert=>assert_equals( exp = `["Declined", "Approved"]`
                                        act = run( table = ls_table
                                                   age   = 18
                                                   risk  = `High` ) ).

  ENDMETHOD.

  METHOD collect.

    DATA(ls_table) = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-collect ).
    cl_abap_unit_assert=>assert_equals(
      exp = `[{Status: "Approved", Rate: "Best"}, {Status: "Approved", Rate: "Standard"}]`
      act = run( table = ls_table
                 age   = 18
                 risk  = `Low` ) ).

  ENDMETHOD.

  METHOD collect_sum.

    DATA(ls_table) = VALUE zabaputil_cl_util_dmn_model=>ty_s_decision_table(
      hit_policy  = zabaputil_cl_util_dmn_model=>cs_hit_policy-collect
      aggregation = zabaputil_cl_util_dmn_model=>cs_aggregation-sum
      t_input     = VALUE #( ( expression = `Age` ) )
      t_output    = VALUE #( ( name = `Points` ) )
      t_rule      = VALUE #( ( t_input_entry = VALUE #( ( `> 10` ) )  t_output_entry = VALUE #( ( `1.5` ) ) )
                             ( t_input_entry = VALUE #( ( `> 15` ) )  t_output_entry = VALUE #( ( `2` ) ) )
                             ( t_input_entry = VALUE #( ( `> 99` ) )  t_output_entry = VALUE #( ( `100` ) ) ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `3.5`
                                        act = run( table = ls_table
                                                   age   = 18
                                                   risk  = `` ) ).

  ENDMETHOD.

  METHOD collect_min_max.

    DATA(ls_table) = VALUE zabaputil_cl_util_dmn_model=>ty_s_decision_table(
      hit_policy  = zabaputil_cl_util_dmn_model=>cs_hit_policy-collect
      aggregation = zabaputil_cl_util_dmn_model=>cs_aggregation-min
      t_input     = VALUE #( ( expression = `Age` ) )
      t_output    = VALUE #( ( name = `Points` ) )
      t_rule      = VALUE #( ( t_input_entry = VALUE #( ( `> 10` ) )  t_output_entry = VALUE #( ( `7` ) ) )
                             ( t_input_entry = VALUE #( ( `> 15` ) )  t_output_entry = VALUE #( ( `2` ) ) )
                             ( t_input_entry = VALUE #( ( `> 16` ) )  t_output_entry = VALUE #( ( `5` ) ) ) ) ).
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

    DATA(ls_table) = table( hit_policy  = zabaputil_cl_util_dmn_model=>cs_hit_policy-collect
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

    DATA(ls_table) = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-unique ).
    DELETE ls_table-t_rule WHERE id <> `r1`.
    ls_table-t_output[ 1 ]-default_output = `"Pending"`.
    cl_abap_unit_assert=>assert_equals( exp = `{Status: "Pending", Rate: null}`
                                        act = run( table = ls_table
                                                   age   = 3
                                                   risk  = `High` ) ).

  ENDMETHOD.

  METHOD no_hit.

    DATA(ls_table) = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-unique ).
    DELETE ls_table-t_rule WHERE id <> `r1`.
    cl_abap_unit_assert=>assert_equals( exp = `null`
                                        act = run( table = ls_table
                                                   age   = 3
                                                   risk  = `High` ) ).
    cl_abap_unit_assert=>assert_initial( mo_feel->t_message ).

  ENDMETHOD.

  METHOD bad_entry.

    " an input entry that does not parse: its rule does not match, a message says why
    DATA(ls_table) = table( zabaputil_cl_util_dmn_model=>cs_hit_policy-first ).
    ls_table-t_rule[ 1 ]-t_input_entry[ 1 ] = `>= `.
    cl_abap_unit_assert=>assert_equals( exp = `{Status: "Approved", Rate: "Standard"}`
                                        act = run( table = ls_table
                                                   age   = 18
                                                   risk  = `Low` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `PARSE_ERROR`
                                        act = mo_feel->t_message[ 1 ]-code ).
    cl_abap_unit_assert=>assert_equals( exp = `Approval r1`
                                        act = mo_feel->t_message[ 1 ]-element ).

  ENDMETHOD.

  METHOD split.

    cl_abap_unit_assert=>assert_equals(
      exp = VALUE string_table( ( `"a,b"` ) ( `[1..5]` ) ( `f(1, 2)` ) ( `"say \"x, y\""` ) )
      act = zabaputil_cl_util_dmn_table=>split( ` "a,b", [1..5],f(1, 2) , "say \"x, y\"" ` ) ).
    cl_abap_unit_assert=>assert_equals(
      exp = VALUE string_table( ( `"High  Risk"` ) ( `"Low"` ) )
      act = zabaputil_cl_util_dmn_table=>split( `  "High  Risk",  "Low"  ` ) ).

  ENDMETHOD.

ENDCLASS.
