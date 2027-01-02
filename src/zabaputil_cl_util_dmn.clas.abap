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
    TYPES ty_t_pair TYPE STANDARD TABLE OF ty_s_pair WITH DEFAULT KEY.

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

    CREATE OBJECT result.
    result->ms_model = zabaputil_cl_util_dmn_parse=>parse( xml ).

  ENDMETHOD.

  METHOD model.

    result = ms_model.

  ENDMETHOD.

  METHOD names.

    " the components of the types first: an input data of the same name in
    " another case (Customer, Order.customer) would take their place - and
    " run( ) gives the inputs the names of the input data anyway
    DATA ls_item LIKE LINE OF ms_model-t_item_definition.
    DATA ls_input LIKE LINE OF ms_model-t_input_data.
    LOOP AT ms_model-t_item_definition INTO ls_item WHERE parent IS NOT INITIAL.
      INSERT ls_item-name INTO TABLE result.
    ENDLOOP.
    LOOP AT ms_model-t_input_data INTO ls_input.
      INSERT ls_input-name INTO TABLE result.
    ENDLOOP.
    LOOP AT ms_model-t_item_definition INTO ls_item WHERE parent IS INITIAL.
      INSERT ls_item-name INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD evaluate.

    DATA lt_value TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.
      DATA lo_input TYPE REF TO zabaputil_cl_util_dmn_value.
    DATA temp13 TYPE REF TO zabaputil_cl_util_dmn_feel.

    IF input IS SUPPLIED.
      lo_input = zabaputil_cl_util_dmn_data=>from_abap( data   = input
                                                              t_name = names( ) ).
      lt_value = lo_input->t_entry.
    ENDIF.
    CREATE OBJECT temp13 TYPE zabaputil_cl_util_dmn_feel.
    result = run( decision = decision
                  t_value  = lt_value
                  feel     = temp13 ).

  ENDMETHOD.

  METHOD evaluate_pairs.

    DATA lt_value TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.

    DATA lo_feel TYPE REF TO zabaputil_cl_util_dmn_feel.
    DATA ls_pair LIKE LINE OF t_pair.
      DATA temp14 TYPE zabaputil_cl_util_dmn_value=>ty_s_entry.
    CREATE OBJECT lo_feel TYPE zabaputil_cl_util_dmn_feel.
    LOOP AT t_pair INTO ls_pair.
      CLEAR temp14.
      temp14-name = ls_pair-name.
      temp14-value = lo_feel->evaluate( expression = ls_pair-value element = ls_pair-name ).
      INSERT temp14 INTO TABLE lt_value.
    ENDLOOP.
    result = run( decision = decision
                  t_value  = lt_value
                  feel     = lo_feel ).

  ENDMETHOD.

  METHOD evaluate_values.

    DATA temp15 TYPE REF TO zabaputil_cl_util_dmn_feel.
    CREATE OBJECT temp15 TYPE zabaputil_cl_util_dmn_feel.
    result = run( decision = decision
                  t_value  = t_value
                  feel     = temp15 ).

  ENDMETHOD.

  METHOD run.

    DATA lt_entry TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.

    " each input under the name of the input data it matches
    DATA ls_value LIKE LINE OF t_value.
      DATA lv_name LIKE ls_value-name.
      DATA lv_normal TYPE string.
      DATA ls_input LIKE LINE OF ms_model-t_input_data.
      DATA temp16 TYPE zabaputil_cl_util_dmn_value=>ty_s_entry.
    DATA temp17 LIKE sy-subrc.
    DATA lo_graph TYPE REF TO zabaputil_cl_util_dmn_graph.
    LOOP AT t_value INTO ls_value.
      lv_name = ls_value-name.
      lv_normal = zabaputil_cl_util_dmn_data=>normalize( lv_name ).
      LOOP AT ms_model-t_input_data INTO ls_input.
        IF zabaputil_cl_util_dmn_data=>normalize( ls_input-name ) = lv_normal.
          lv_name = ls_input-name.
          EXIT.
        ENDIF.
      ENDLOOP.
      CLEAR temp16.
      temp16-name = lv_name.
      temp16-value = ls_value-value.
      INSERT temp16 INTO TABLE lt_entry.
    ENDLOOP.

    READ TABLE ms_model-t_skipped WITH KEY table_line = `import` TRANSPORTING NO FIELDS.
    temp17 = sy-subrc.
    IF temp17 = 0.
      feel->add_message( code = zabaputil_cl_util_dmn_feel=>cs_code-unsupported
                         text = |the model imports other models - imports are not supported yet| ).
    ENDIF.

    CREATE OBJECT lo_graph TYPE zabaputil_cl_util_dmn_graph EXPORTING model = ms_model input = zabaputil_cl_util_dmn_value=>context( lt_entry ) feel = feel.
    result-value      = lo_graph->evaluate( decision ).
    result-t_decision = lo_graph->t_result.
    result-t_message  = feel->t_message.

  ENDMETHOD.

ENDCLASS.
