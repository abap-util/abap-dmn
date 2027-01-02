"! <p class="shorttext synchronized">dmn - evaluate decision models</p>
"! The facade of the DMN classes: a DMN file loaded once, its decisions
"! evaluated with data from ABAP - a structure, name/value pairs or FEEL
"! values. An evaluation does not raise: what cannot be evaluated is null
"! and a message in the result. Only load( ) of a file that is no DMN
"! model raises zabaputil_cx_util_dmn_error.
CLASS zabaputil_cl_util_dmn DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    "! The name of the package, for a caller that asks what is installed
    CONSTANTS product TYPE string VALUE `app-dmn`.

    "! An input as a name and a FEEL literal: "Business", 1500, true,
    "! date("2024-01-31"), null
    TYPES:
      BEGIN OF ty_s_pair,
        name  TYPE string,
        value TYPE string,
      END OF ty_s_pair.
    TYPES ty_t_pair TYPE STANDARD TABLE OF ty_s_pair WITH EMPTY KEY.

    "! The result of an evaluation
    TYPES:
      BEGIN OF ty_s_result,
        "! the value of the decision asked for
        value      TYPE REF TO zabaputil_cl_util_dmn_value,
        "! the values of every decision evaluated on the way, that one last
        t_decision TYPE zabaputil_cl_util_dmn_graph=>ty_t_result,
        "! what could not be evaluated, and why
        t_message  TYPE zabaputil_cl_util_dmn_model=>ty_t_message,
      END OF ty_s_result.

    "! A DMN file read. Raises zabaputil_cx_util_dmn_error when it is no
    "! DMN model of version 1.3, 1.4 or 1.5.
    "! @parameter xml    | the DMN file as text
    "! @parameter result | the model, ready to evaluate
    CLASS-METHODS load
      IMPORTING
        xml           TYPE string
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn.

    "! The model as ABAP data
    "! @parameter result | the model
    METHODS model
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.

    "! A decision evaluated with the input from a structure: a component
    "! matches an input data by its name, case, blanks, underscores and
    "! hyphens aside (ORDER_AMOUNT is Order Amount).
    "! @parameter decision | the name or id of the decision
    "! @parameter input    | a structure with the input data
    "! @parameter result   | the value, the decisions on the way, the messages
    METHODS evaluate
      IMPORTING
        decision      TYPE clike
        input         TYPE any OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_s_result.

    "! A decision evaluated with the input from name/value pairs; each
    "! value is a FEEL literal. A name matches an input data as in evaluate( ).
    "! @parameter decision | the name or id of the decision
    "! @parameter t_pair   | the inputs
    "! @parameter result   | the value, the decisions on the way, the messages
    METHODS evaluate_pairs
      IMPORTING
        decision      TYPE clike
        t_pair        TYPE ty_t_pair
      RETURNING
        VALUE(result) TYPE ty_s_result.

    "! A decision evaluated with the input as FEEL values - lists and
    "! contexts included. A name matches an input data as in evaluate( ).
    "! @parameter decision | the name or id of the decision
    "! @parameter t_value  | the inputs: a name and a value each
    "! @parameter result   | the value, the decisions on the way, the messages
    METHODS evaluate_values
      IMPORTING
        decision      TYPE clike
        t_value       TYPE zabaputil_cl_util_dmn_value=>ty_t_entry
      RETURNING
        VALUE(result) TYPE ty_s_result.

  PRIVATE SECTION.

    DATA ms_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.

    METHODS names
      RETURNING
        VALUE(result) TYPE string_table.

    METHODS run
      IMPORTING
        decision      TYPE clike
        t_value       TYPE zabaputil_cl_util_dmn_value=>ty_t_entry
        feel          TYPE REF TO zabaputil_cl_util_dmn_feel
      RETURNING
        VALUE(result) TYPE ty_s_result.

ENDCLASS.


CLASS zabaputil_cl_util_dmn IMPLEMENTATION.

  METHOD load.

    result = NEW #( ).
    result->ms_model = zabaputil_cl_util_dmn_parse=>parse( xml ).

  ENDMETHOD.

  METHOD model.

    result = ms_model.

  ENDMETHOD.

  METHOD names.

    " the components of the types first: an input data of the same name in
    " another case (Customer, Order.customer) would take their place - and
    " run( ) gives the inputs the names of the input data anyway
    LOOP AT ms_model-t_item_definition INTO DATA(ls_item) WHERE parent IS NOT INITIAL.
      INSERT ls_item-name INTO TABLE result.
    ENDLOOP.
    LOOP AT ms_model-t_input_data INTO DATA(ls_input).
      INSERT ls_input-name INTO TABLE result.
    ENDLOOP.
    LOOP AT ms_model-t_item_definition INTO ls_item WHERE parent IS INITIAL.
      INSERT ls_item-name INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD evaluate.

    DATA lt_value TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.

    IF input IS SUPPLIED.
      DATA(lo_input) = zabaputil_cl_util_dmn_data=>from_abap( data   = input
                                                              t_name = names( ) ).
      lt_value = lo_input->t_entry.
    ENDIF.
    result = run( decision = decision
                  t_value  = lt_value
                  feel     = NEW zabaputil_cl_util_dmn_feel( ) ).

  ENDMETHOD.

  METHOD evaluate_pairs.

    DATA lt_value TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.

    DATA(lo_feel) = NEW zabaputil_cl_util_dmn_feel( ).
    LOOP AT t_pair INTO DATA(ls_pair).
      INSERT VALUE #( name  = ls_pair-name
                      value = lo_feel->evaluate( expression = ls_pair-value
                                                 element    = ls_pair-name ) ) INTO TABLE lt_value.
    ENDLOOP.
    result = run( decision = decision
                  t_value  = lt_value
                  feel     = lo_feel ).

  ENDMETHOD.

  METHOD evaluate_values.

    result = run( decision = decision
                  t_value  = t_value
                  feel     = NEW zabaputil_cl_util_dmn_feel( ) ).

  ENDMETHOD.

  METHOD run.

    DATA lt_entry TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.

    " each input under the name of the input data it matches
    LOOP AT t_value INTO DATA(ls_value).
      DATA(lv_name) = ls_value-name.
      DATA(lv_normal) = zabaputil_cl_util_dmn_data=>normalize( lv_name ).
      LOOP AT ms_model-t_input_data INTO DATA(ls_input).
        IF zabaputil_cl_util_dmn_data=>normalize( ls_input-name ) = lv_normal.
          lv_name = ls_input-name.
          EXIT.
        ENDIF.
      ENDLOOP.
      INSERT VALUE #( name  = lv_name
                      value = ls_value-value ) INTO TABLE lt_entry.
    ENDLOOP.

    IF line_exists( ms_model-t_skipped[ table_line = `import` ] ).
      feel->add_message( code = zabaputil_cl_util_dmn_feel=>cs_code-unsupported
                         text = |the model imports other models - imports are not supported yet| ).
    ENDIF.

    DATA(lo_graph) = NEW zabaputil_cl_util_dmn_graph( model = ms_model
                                                      input = zabaputil_cl_util_dmn_value=>context( lt_entry )
                                                      feel  = feel ).
    result-value      = lo_graph->evaluate( decision ).
    result-t_decision = lo_graph->t_result.
    result-t_message  = feel->t_message.

  ENDMETHOD.

ENDCLASS.
