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
    TYPES ty_t_result TYPE STANDARD TABLE OF ty_s_result WITH DEFAULT KEY.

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
    DATA temp15 TYPE REF TO zabaputil_cl_util_dmn_value.
    DATA temp16 TYPE REF TO zabaputil_cl_util_dmn_feel.

    ms_model = model.
    IF input IS BOUND.
      temp15 = input.
    ELSE.
      temp15 = zabaputil_cl_util_dmn_value=>context( ).
    ENDIF.
    mo_input = temp15.
    IF feel IS BOUND.
      temp16 = feel.
    ELSE.
      CREATE OBJECT temp16 TYPE zabaputil_cl_util_dmn_feel.
    ENDIF.
    mo_feel  = temp16.

  ENDMETHOD.

  METHOD feel.

    result = mo_feel.

  ENDMETHOD.

  METHOD evaluate.

    DATA lv_index TYPE i.
    DATA temp5 LIKE sy-subrc.
    DATA temp6 LIKE sy-subrc.
    DATA temp7 LIKE sy-tabix.
      DATA temp17 LIKE sy-subrc.
      DATA temp18 TYPE string.
    temp6 = sy-subrc.
    temp7 = sy-tabix.
    READ TABLE ms_model-t_decision WITH KEY name = decision TRANSPORTING NO FIELDS.
    IF sy-subrc = 0.
      temp5 = sy-tabix.
    ELSE.
      temp5 = 0.
    ENDIF.
    sy-subrc = temp6.
    sy-tabix = temp7.
    lv_index = temp5.
    IF lv_index = 0.
      READ TABLE ms_model-t_decision WITH KEY id = decision TRANSPORTING NO FIELDS.
      IF sy-subrc = 0.
        temp17 = sy-tabix.
      ELSE.
        temp17 = 0.
      ENDIF.
      lv_index = temp17.
    ENDIF.
    IF lv_index = 0.
      temp18 = decision.
      mo_feel->add_message( code    = cs_code-unknown_decision
                            element = temp18
                            text    = |the model has no decision { decision }| ).
      result = zabaputil_cl_util_dmn_value=>null( ).
      RETURN.
    ENDIF.
    result = decision( lv_index ).

  ENDMETHOD.

  METHOD decision.

    DATA lt_entry TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.

    DATA ls_decision TYPE zabaputil_cl_util_dmn_model=>ty_s_decision.
    FIELD-SYMBOLS <temp8> LIKE LINE OF ms_model-t_decision.
    DATA temp9 LIKE sy-tabix.
    DATA lv_done TYPE i.
    DATA temp10 LIKE sy-subrc.
    DATA temp11 LIKE sy-subrc.
    DATA temp12 LIKE sy-tabix.
      FIELD-SYMBOLS <temp19> LIKE LINE OF t_result.
      DATA temp20 LIKE sy-tabix.
    DATA temp21 LIKE sy-subrc.
    DATA lv_id LIKE LINE OF ls_decision-t_required_input.
      DATA lv_input TYPE i.
      DATA temp13 LIKE sy-subrc.
      DATA lv_name TYPE zabaputil_cl_util_dmn_model=>ty_s_input_data-name.
      FIELD-SYMBOLS <temp14> LIKE LINE OF ms_model-t_input_data.
      DATA temp15 LIKE sy-tabix.
      DATA temp22 TYPE zabaputil_cl_util_dmn_value=>ty_s_entry.
      DATA lv_required TYPE i.
      DATA temp16 LIKE sy-subrc.
      DATA temp23 TYPE zabaputil_cl_util_dmn_value=>ty_s_entry.
      FIELD-SYMBOLS <temp17> LIKE LINE OF ms_model-t_decision.
      DATA temp18 LIKE sy-tabix.
    DATA lo_scope TYPE REF TO zabaputil_cl_util_dmn_value.
    DATA temp24 TYPE zabaputil_cl_util_dmn_graph=>ty_s_result.
    temp9 = sy-tabix.
    READ TABLE ms_model-t_decision INDEX index ASSIGNING <temp8>.
    sy-tabix = temp9.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_decision = <temp8>.

    " evaluated before: the same value
    temp11 = sy-subrc.
    temp12 = sy-tabix.
    READ TABLE t_result WITH KEY name = ls_decision-name TRANSPORTING NO FIELDS.
    IF sy-subrc = 0.
      temp10 = sy-tabix.
    ELSE.
      temp10 = 0.
    ENDIF.
    sy-subrc = temp11.
    sy-tabix = temp12.
    lv_done = temp10.
    IF lv_done > 0.
      temp20 = sy-tabix.
      READ TABLE t_result INDEX lv_done ASSIGNING <temp19>.
      sy-tabix = temp20.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      result = <temp19>-value.
      RETURN.
    ENDIF.

    READ TABLE mt_stack WITH KEY table_line = ls_decision-id TRANSPORTING NO FIELDS.
    temp21 = sy-subrc.
    IF temp21 = 0.
      mo_feel->add_message( code    = cs_code-cycle
                            element = ls_decision-name
                            text    = |the decision { ls_decision-name } requires itself| ).
      result = zabaputil_cl_util_dmn_value=>null( ).
      RETURN.
    ENDIF.
    INSERT ls_decision-id INTO TABLE mt_stack.

    " the scope: the input data and the decisions it requires
    LOOP AT ls_decision-t_required_input INTO lv_id.
      READ TABLE ms_model-t_input_data WITH KEY id = lv_id TRANSPORTING NO FIELDS.
      IF sy-subrc = 0.
        temp13 = sy-tabix.
      ELSE.
        temp13 = 0.
      ENDIF.
      lv_input = temp13.
      IF lv_input = 0.
        mo_feel->add_message( code    = cs_code-missing
                              element = ls_decision-name
                              text    = |the model has no input data of the id { lv_id }| ).
        CONTINUE.
      ENDIF.
      temp15 = sy-tabix.
      READ TABLE ms_model-t_input_data INDEX lv_input ASSIGNING <temp14>.
      sy-tabix = temp15.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_name = <temp14>-name.
      CLEAR temp22.
      temp22-name = lv_name.
      temp22-value = mo_input->get( lv_name ).
      INSERT temp22 INTO TABLE lt_entry.
    ENDLOOP.
    LOOP AT ls_decision-t_required_decision INTO lv_id.
      READ TABLE ms_model-t_decision WITH KEY id = lv_id TRANSPORTING NO FIELDS.
      IF sy-subrc = 0.
        temp16 = sy-tabix.
      ELSE.
        temp16 = 0.
      ENDIF.
      lv_required = temp16.
      IF lv_required = 0.
        mo_feel->add_message( code    = cs_code-missing
                              element = ls_decision-name
                              text    = |the model has no decision of the id { lv_id }| ).
        CONTINUE.
      ENDIF.
      CLEAR temp23.
      temp18 = sy-tabix.
      READ TABLE ms_model-t_decision INDEX lv_required ASSIGNING <temp17>.
      sy-tabix = temp18.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      temp23-name = <temp17>-name.
      temp23-value = decision( lv_required ).
      INSERT temp23 INTO TABLE lt_entry.
    ENDLOOP.
    lo_scope = zabaputil_cl_util_dmn_value=>context( lt_entry ).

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
    CLEAR temp24.
    temp24-name = ls_decision-name.
    temp24-value = result.
    INSERT temp24 INTO TABLE t_result.

  ENDMETHOD.

ENDCLASS.
