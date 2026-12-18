"! <p class="shorttext synchronized">dmn - the decision requirements graph</p>
"! The decisions of a model evaluated in the order their requirements
"! give: a decision after the decisions it requires, each once, with the
"! input data and the required decisions in scope under their names. A
"! cycle, a requirement of an id the model does not have and a decision
"! whose expression the engine does not know give null and a message.
CLASS zabaputil_cl_util_dmn_graph DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! The codes of the messages, beside those of zabaputil_cl_util_dmn_feel
    CONSTANTS:
      BEGIN OF cs_code,
        cycle            TYPE string VALUE `CYCLE`,
        missing          TYPE string VALUE `MISSING_REQUIREMENT`,
        unknown_decision TYPE string VALUE `UNKNOWN_DECISION`,
        no_expression    TYPE string VALUE `NO_EXPRESSION`,
      END OF cs_code.

    "! A decision and its value
    TYPES:
      BEGIN OF ty_s_result,
        name  TYPE string,
        value TYPE REF TO zabaputil_cl_util_dmn_value,
      END OF ty_s_result.
    TYPES ty_t_result TYPE STANDARD TABLE OF ty_s_result WITH EMPTY KEY.

    "! the decisions evaluated so far, in the order they were finished
    DATA t_result TYPE ty_t_result READ-ONLY.

    "! @parameter model | the model
    "! @parameter input | a context: the values of the input data, by their names
    "! @parameter feel  | the evaluator; it collects the messages
    METHODS constructor
      IMPORTING
        model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions
        input TYPE REF TO zabaputil_cl_util_dmn_value OPTIONAL
        feel  TYPE REF TO zabaputil_cl_util_dmn_feel OPTIONAL.

    "! The value of a decision - null and a message when it cannot be
    "! evaluated
    "! @parameter decision | the name or the id of the decision
    "! @parameter result   | its value
    METHODS evaluate
      IMPORTING
        decision      TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    "! The evaluator, with the messages of every evaluation so far
    "! @parameter result | the evaluator
    METHODS feel
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_feel.

  PRIVATE SECTION.

    DATA ms_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    DATA mo_input TYPE REF TO zabaputil_cl_util_dmn_value.
    DATA mo_feel  TYPE REF TO zabaputil_cl_util_dmn_feel.
    "! the ids of the decisions being evaluated, to find a cycle
    DATA mt_stack TYPE string_table.

    METHODS decision
      IMPORTING
        index         TYPE i
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

ENDCLASS.


CLASS zabaputil_cl_util_dmn_graph IMPLEMENTATION.

  METHOD constructor.

    ms_model = model.
    mo_input = COND #( WHEN input IS BOUND THEN input
                       ELSE zabaputil_cl_util_dmn_value=>context( ) ).
    mo_feel  = COND #( WHEN feel IS BOUND THEN feel
                       ELSE NEW zabaputil_cl_util_dmn_feel( ) ).

  ENDMETHOD.

  METHOD feel.

    result = mo_feel.

  ENDMETHOD.

  METHOD evaluate.

    DATA(lv_index) = line_index( ms_model-t_decision[ name = decision ] ).
    IF lv_index = 0.
      lv_index = line_index( ms_model-t_decision[ id = decision ] ).
    ENDIF.
    IF lv_index = 0.
      mo_feel->add_message( code    = cs_code-unknown_decision
                            element = CONV #( decision )
                            text    = |the model has no decision { decision }| ).
      result = zabaputil_cl_util_dmn_value=>null( ).
      RETURN.
    ENDIF.
    result = decision( lv_index ).

  ENDMETHOD.

  METHOD decision.

    DATA lt_entry TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.

    DATA(ls_decision) = ms_model-t_decision[ index ].

    " evaluated before: the same value
    DATA(lv_done) = line_index( t_result[ name = ls_decision-name ] ).
    IF lv_done > 0.
      result = t_result[ lv_done ]-value.
      RETURN.
    ENDIF.

    IF line_exists( mt_stack[ table_line = ls_decision-id ] ).
      mo_feel->add_message( code    = cs_code-cycle
                            element = ls_decision-name
                            text    = |the decision { ls_decision-name } requires itself| ).
      result = zabaputil_cl_util_dmn_value=>null( ).
      RETURN.
    ENDIF.
    INSERT ls_decision-id INTO TABLE mt_stack.

    " the scope: the input data and the decisions it requires
    LOOP AT ls_decision-t_required_input INTO DATA(lv_id).
      DATA(lv_input) = line_index( ms_model-t_input_data[ id = lv_id ] ).
      IF lv_input = 0.
        mo_feel->add_message( code    = cs_code-missing
                              element = ls_decision-name
                              text    = |the model has no input data of the id { lv_id }| ).
        CONTINUE.
      ENDIF.
      DATA(lv_name) = ms_model-t_input_data[ lv_input ]-name.
      INSERT VALUE #( name  = lv_name
                      value = mo_input->get( lv_name ) ) INTO TABLE lt_entry.
    ENDLOOP.
    LOOP AT ls_decision-t_required_decision INTO lv_id.
      DATA(lv_required) = line_index( ms_model-t_decision[ id = lv_id ] ).
      IF lv_required = 0.
        mo_feel->add_message( code    = cs_code-missing
                              element = ls_decision-name
                              text    = |the model has no decision of the id { lv_id }| ).
        CONTINUE.
      ENDIF.
      INSERT VALUE #( name  = ms_model-t_decision[ lv_required ]-name
                      value = decision( lv_required ) ) INTO TABLE lt_entry.
    ENDLOOP.
    DATA(lo_scope) = zabaputil_cl_util_dmn_value=>context( lt_entry ).

    IF ls_decision-t_required_knowledge IS NOT INITIAL.
      mo_feel->add_message( code    = zabaputil_cl_util_dmn_feel=>cs_code-unsupported
                            element = ls_decision-name
                            text    = |business knowledge models are not supported yet| ).
      result = zabaputil_cl_util_dmn_value=>null( ).
    ELSE.
      CASE ls_decision-kind.
        WHEN zabaputil_cl_util_dmn_model=>cs_kind-decision_table.
          result = zabaputil_cl_util_dmn_table=>evaluate( table   = ls_decision-decision_table
                                                          scope   = lo_scope
                                                          feel    = mo_feel
                                                          element = ls_decision-name ).
        WHEN zabaputil_cl_util_dmn_model=>cs_kind-literal.
          result = mo_feel->evaluate( expression = ls_decision-text
                                      scope      = lo_scope
                                      element    = ls_decision-name ).
        WHEN zabaputil_cl_util_dmn_model=>cs_kind-none.
          mo_feel->add_message( code    = cs_code-no_expression
                                element = ls_decision-name
                                text    = |the decision { ls_decision-name } has no expression| ).
          result = zabaputil_cl_util_dmn_value=>null( ).
        WHEN OTHERS.
          mo_feel->add_message( code    = zabaputil_cl_util_dmn_feel=>cs_code-unsupported
                                element = ls_decision-name
                                text    = |the expression { ls_decision-kind } is not supported yet| ).
          result = zabaputil_cl_util_dmn_value=>null( ).
      ENDCASE.
    ENDIF.

    DELETE mt_stack WHERE table_line = ls_decision-id.
    INSERT VALUE #( name  = ls_decision-name
                    value = result ) INTO TABLE t_result.

  ENDMETHOD.

ENDCLASS.
