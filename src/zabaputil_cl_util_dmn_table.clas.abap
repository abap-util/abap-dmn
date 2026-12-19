"! <p class="shorttext synchronized">dmn - decision tables</p>
"! A decision table evaluated: the input expressions, every rule tested
"! against them, the hit policy applied to the rules that match. One
"! output column gives its value, several give a context with an entry
"! per column. No rule that matches gives the default outputs, or null.
CLASS zabaputil_cl_util_dmn_table DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! The codes of the messages, beside those of zabaputil_cl_util_dmn_feel
    CONSTANTS:
      BEGIN OF cs_code,
        hit_policy  TYPE string VALUE `HIT_POLICY`,
        aggregation TYPE string VALUE `AGGREGATION`,
      END OF cs_code.

    "! The result of a decision table.
    "! @parameter table   | the decision table
    "! @parameter scope   | a context: the names its expressions see
    "! @parameter feel    | the evaluator; its messages take those of the table
    "! @parameter element | the decision, for the messages
    "! @parameter result  | the value - null when the table cannot decide
    CLASS-METHODS evaluate
      IMPORTING
        table         TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table
        scope         TYPE REF TO zabaputil_cl_util_dmn_value
        feel          TYPE REF TO zabaputil_cl_util_dmn_feel
        element       TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    "! The parts of a list of unary tests or expressions: the text split
    "! at every comma that is not inside a string or brackets
    "! @parameter text   | the text, e.g. "High", "Low"
    "! @parameter result | the parts, each without the blanks around it
    CLASS-METHODS split
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE string_table.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_hit,
        "! the number of the rule
        rule     TYPE i,
        "! the output: a value, or a context for several columns
        value    TYPE REF TO zabaputil_cl_util_dmn_value,
        "! one value per output column
        t_output TYPE zabaputil_cl_util_dmn_value=>ty_t_value,
        "! the priority per output column: the position of its value in
        "! the output values, lower is higher
        t_rank   TYPE STANDARD TABLE OF i WITH DEFAULT KEY,
      END OF ty_s_hit.
    TYPES ty_t_hit TYPE STANDARD TABLE OF ty_s_hit WITH DEFAULT KEY.

    CLASS-METHODS output
      IMPORTING
        table         TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table
        t_value       TYPE zabaputil_cl_util_dmn_value=>ty_t_value
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    CLASS-METHODS rank
      IMPORTING
        value         TYPE REF TO zabaputil_cl_util_dmn_value
        t_allowed     TYPE zabaputil_cl_util_dmn_value=>ty_t_value
      RETURNING
        VALUE(result) TYPE i.

    CLASS-METHODS before
      IMPORTING
        hit           TYPE ty_s_hit
        other         TYPE ty_s_hit
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS sort_by_priority
      CHANGING
        t_hit TYPE ty_t_hit.

    CLASS-METHODS aggregate
      IMPORTING
        aggregation   TYPE string
        t_hit         TYPE ty_t_hit
        feel          TYPE REF TO zabaputil_cl_util_dmn_feel
        element       TYPE string
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

ENDCLASS.


CLASS zabaputil_cl_util_dmn_table IMPLEMENTATION.

  METHOD evaluate.

    DATA lt_input   TYPE zabaputil_cl_util_dmn_value=>ty_t_value.
    DATA lt_hit     TYPE ty_t_hit.
    DATA ls_hit     TYPE ty_s_hit.
    DATA lt_allowed TYPE STANDARD TABLE OF zabaputil_cl_util_dmn_value=>ty_t_value WITH DEFAULT KEY.
    DATA lt_default TYPE zabaputil_cl_util_dmn_value=>ty_t_value.
    DATA lt_items   TYPE zabaputil_cl_util_dmn_value=>ty_t_value.

    " the inputs, once
    DATA ls_input LIKE LINE OF table-t_input.
    DATA ls_output LIKE LINE OF table-t_output.
      DATA temp21 TYPE zabaputil_cl_util_dmn_value=>ty_t_value.
      DATA lt_values LIKE temp21.
      DATA temp22 TYPE string_table.
      DATA lv_part LIKE LINE OF temp22.
    DATA ls_rule LIKE LINE OF table-t_rule.
      DATA lv_rule LIKE sy-tabix.
      DATA lv_match LIKE abap_true.
      DATA lv_entry LIKE LINE OF ls_rule-t_input_entry.
        DATA lv_column LIKE sy-tabix.
        DATA temp23 TYPE REF TO zabaputil_cl_util_dmn_value.
          FIELD-SYMBOLS <temp22> LIKE LINE OF lt_input.
          DATA temp25 LIKE sy-tabix.
        DATA lo_input LIKE temp23.
        DATA lo_test TYPE REF TO zabaputil_cl_util_dmn_value.
        DATA lo_value TYPE REF TO zabaputil_cl_util_dmn_value.
        DATA temp24 TYPE zabaputil_cl_util_dmn_value=>ty_t_value.
          FIELD-SYMBOLS <temp26> LIKE LINE OF lt_allowed.
          DATA temp27 LIKE sy-tabix.
      DATA lv_has_default LIKE abap_false.
          FIELD-SYMBOLS <temp25> LIKE LINE OF lt_hit.
          DATA temp26 LIKE sy-tabix.
        DATA lo_first TYPE REF TO zabaputil_cl_util_dmn_value.
        FIELD-SYMBOLS <temp28> LIKE LINE OF lt_hit.
        DATA temp29 LIKE sy-tabix.
          DATA lo_equal TYPE REF TO zabaputil_cl_util_dmn_value.
        FIELD-SYMBOLS <temp27> LIKE LINE OF lt_hit.
        DATA temp28 LIKE sy-tabix.
        FIELD-SYMBOLS <temp29> LIKE LINE OF lt_hit.
        DATA temp30 LIKE sy-tabix.
    LOOP AT table-t_input INTO ls_input.
      INSERT feel->evaluate( expression = ls_input-expression
                             scope      = scope
                             element    = element ) INTO TABLE lt_input.
    ENDLOOP.

    " the output values of each column, for the priority
    LOOP AT table-t_output INTO ls_output.
      CLEAR temp21.
      lt_values = temp21.
      temp22 = split( ls_output-output_values ).
      LOOP AT temp22 INTO lv_part.
        INSERT feel->evaluate( expression = lv_part
                               scope      = scope
                               element    = element ) INTO TABLE lt_values.
      ENDLOOP.
      INSERT lt_values INTO TABLE lt_allowed.
    ENDLOOP.

    " the rules that match
    LOOP AT table-t_rule INTO ls_rule.
      lv_rule = sy-tabix.
      lv_match = abap_true.
      LOOP AT ls_rule-t_input_entry INTO lv_entry.
        lv_column = sy-tabix.
        IF lv_column <= lines( lt_input ).
          temp25 = sy-tabix.
          READ TABLE lt_input INDEX lv_column ASSIGNING <temp22>.
          sy-tabix = temp25.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp23 = <temp22>.
        ELSE.
          temp23 = zabaputil_cl_util_dmn_value=>null( ).
        ENDIF.
        lo_input = temp23.
        lo_test = feel->test( tests   = lv_entry
                                    input   = lo_input
                                    scope   = scope
                                    element = |{ element } { ls_rule-id }| ).
        IF lo_test->kind <> zabaputil_cl_util_dmn_value=>cs_kind-boolean OR lo_test->value_boolean = abap_false.
          lv_match = abap_false.
          EXIT.
        ENDIF.
      ENDLOOP.
      IF lv_match = abap_false.
        CONTINUE.
      ENDIF.

      CLEAR ls_hit.
      ls_hit-rule = lv_rule.
      LOOP AT ls_rule-t_output_entry INTO lv_entry.
        lv_column = sy-tabix.
        lo_value = feel->evaluate( expression = lv_entry
                                         scope      = scope
                                         element    = |{ element } { ls_rule-id }| ).
        INSERT lo_value INTO TABLE ls_hit-t_output.
        IF lv_column <= lines( lt_allowed ).
          temp27 = sy-tabix.
          READ TABLE lt_allowed INDEX lv_column ASSIGNING <temp26>.
          sy-tabix = temp27.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp24 = <temp26>.
        ELSE.
          CLEAR temp24.
        ENDIF.
        INSERT rank( value     = lo_value
                     t_allowed = temp24 )
               INTO TABLE ls_hit-t_rank.
      ENDLOOP.
      ls_hit-value = output( table   = table
                             t_value = ls_hit-t_output ).
      INSERT ls_hit INTO TABLE lt_hit.
    ENDLOOP.

    " no rule matches: the default outputs, or null
    IF lt_hit IS INITIAL.
      lv_has_default = abap_false.
      LOOP AT table-t_output INTO ls_output.
        IF ls_output-default_output IS NOT INITIAL.
          lv_has_default = abap_true.
          INSERT feel->evaluate( expression = ls_output-default_output
                                 scope      = scope
                                 element    = element ) INTO TABLE lt_default.
        ELSE.
          INSERT zabaputil_cl_util_dmn_value=>null( ) INTO TABLE lt_default.
        ENDIF.
      ENDLOOP.
      IF lv_has_default = abap_true.
        result = output( table   = table
                         t_value = lt_default ).
      ELSEIF table-hit_policy = zabaputil_cl_util_dmn_model=>cs_hit_policy-collect
          AND table-aggregation = zabaputil_cl_util_dmn_model=>cs_aggregation-count.
        result = zabaputil_cl_util_dmn_value=>number( 0 ).
      ELSE.
        result = zabaputil_cl_util_dmn_value=>null( ).
      ENDIF.
      RETURN.
    ENDIF.

    CASE table-hit_policy.

      WHEN zabaputil_cl_util_dmn_model=>cs_hit_policy-unique.
        IF lines( lt_hit ) > 1.
          feel->add_message( code    = cs_code-hit_policy
                             element = element
                             text    = |UNIQUE, but { lines( lt_hit ) } rules match| ).
          result = zabaputil_cl_util_dmn_value=>null( ).
        ELSE.
          temp26 = sy-tabix.
          READ TABLE lt_hit INDEX 1 ASSIGNING <temp25>.
          sy-tabix = temp26.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          result = <temp25>-value.
        ENDIF.

      WHEN zabaputil_cl_util_dmn_model=>cs_hit_policy-any.
        temp29 = sy-tabix.
        READ TABLE lt_hit INDEX 1 ASSIGNING <temp28>.
        sy-tabix = temp29.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lo_first = <temp28>-value.
        LOOP AT lt_hit INTO ls_hit FROM 2.
          lo_equal = ls_hit-value->equals( lo_first ).
          IF lo_equal->kind <> zabaputil_cl_util_dmn_value=>cs_kind-boolean OR lo_equal->value_boolean = abap_false.
            feel->add_message( code    = cs_code-hit_policy
                               element = element
                               text    = |ANY, but the rules that match give different outputs| ).
            result = zabaputil_cl_util_dmn_value=>null( ).
            RETURN.
          ENDIF.
        ENDLOOP.
        result = lo_first.

      WHEN zabaputil_cl_util_dmn_model=>cs_hit_policy-first.
        temp28 = sy-tabix.
        READ TABLE lt_hit INDEX 1 ASSIGNING <temp27>.
        sy-tabix = temp28.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        result = <temp27>-value.

      WHEN zabaputil_cl_util_dmn_model=>cs_hit_policy-priority.
        sort_by_priority( CHANGING t_hit = lt_hit ).
        temp30 = sy-tabix.
        READ TABLE lt_hit INDEX 1 ASSIGNING <temp29>.
        sy-tabix = temp30.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        result = <temp29>-value.

      WHEN zabaputil_cl_util_dmn_model=>cs_hit_policy-rule_order.
        LOOP AT lt_hit INTO ls_hit.
          INSERT ls_hit-value INTO TABLE lt_items.
        ENDLOOP.
        result = zabaputil_cl_util_dmn_value=>list( lt_items ).

      WHEN zabaputil_cl_util_dmn_model=>cs_hit_policy-output_order.
        sort_by_priority( CHANGING t_hit = lt_hit ).
        LOOP AT lt_hit INTO ls_hit.
          INSERT ls_hit-value INTO TABLE lt_items.
        ENDLOOP.
        result = zabaputil_cl_util_dmn_value=>list( lt_items ).

      WHEN zabaputil_cl_util_dmn_model=>cs_hit_policy-collect.
        IF table-aggregation IS INITIAL.
          LOOP AT lt_hit INTO ls_hit.
            INSERT ls_hit-value INTO TABLE lt_items.
          ENDLOOP.
          result = zabaputil_cl_util_dmn_value=>list( lt_items ).
        ELSEIF lines( table-t_output ) > 1.
          feel->add_message( code    = cs_code-aggregation
                             element = element
                             text    = |{ table-aggregation } needs a table of one output column| ).
          result = zabaputil_cl_util_dmn_value=>null( ).
        ELSE.
          result = aggregate( aggregation = table-aggregation
                              t_hit       = lt_hit
                              feel        = feel
                              element     = element ).
        ENDIF.

      WHEN OTHERS.
        feel->add_message( code    = zabaputil_cl_util_dmn_feel=>cs_code-unsupported
                           element = element
                           text    = |the hit policy { table-hit_policy } is not known| ).
        result = zabaputil_cl_util_dmn_value=>null( ).

    ENDCASE.

  ENDMETHOD.

  METHOD output.

    DATA lt_entry TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.
      DATA temp31 TYPE REF TO zabaputil_cl_util_dmn_value.
        FIELD-SYMBOLS <temp30> LIKE LINE OF t_value.
        DATA temp33 LIKE sy-tabix.
    DATA ls_output LIKE LINE OF table-t_output.
      DATA lv_column LIKE sy-tabix.
      DATA temp32 TYPE zabaputil_cl_util_dmn_value=>ty_s_entry.
      DATA temp34 TYPE zabaputil_cl_util_dmn_value=>ty_s_entry-name.
      DATA temp35 TYPE REF TO zabaputil_cl_util_dmn_value.
        FIELD-SYMBOLS <temp47> LIKE LINE OF t_value.
        DATA temp48 LIKE sy-tabix.

    IF lines( table-t_output ) <= 1.
      IF t_value IS NOT INITIAL.
        temp33 = sy-tabix.
        READ TABLE t_value INDEX 1 ASSIGNING <temp30>.
        sy-tabix = temp33.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        temp31 = <temp30>.
      ELSE.
        temp31 = zabaputil_cl_util_dmn_value=>null( ).
      ENDIF.
      result = temp31.
      RETURN.
    ENDIF.

    LOOP AT table-t_output INTO ls_output.
      lv_column = sy-tabix.
      CLEAR temp32.
      IF ls_output-name IS NOT INITIAL.
        temp34 = ls_output-name.
      ELSE.
        temp34 = ls_output-label.
      ENDIF.
      temp32-name = temp34.
      IF lv_column <= lines( t_value ).
        temp48 = sy-tabix.
        READ TABLE t_value INDEX lv_column ASSIGNING <temp47>.
        sy-tabix = temp48.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        temp35 = <temp47>.
      ELSE.
        CLEAR temp35.
      ENDIF.
      temp32-value = temp35.
      INSERT temp32
             INTO TABLE lt_entry.
    ENDLOOP.
    result = zabaputil_cl_util_dmn_value=>context( lt_entry ).

  ENDMETHOD.

  METHOD rank.

    DATA lo_allowed LIKE LINE OF t_allowed.
      DATA lo_equal TYPE REF TO zabaputil_cl_util_dmn_value.
    LOOP AT t_allowed INTO lo_allowed.
      lo_equal = value->equals( lo_allowed ).
      IF lo_equal->kind = zabaputil_cl_util_dmn_value=>cs_kind-boolean AND lo_equal->value_boolean = abap_true.
        result = sy-tabix.
        RETURN.
      ENDIF.
    ENDLOOP.
    " a value the output values do not list comes last
    result = lines( t_allowed ) + 1.

  ENDMETHOD.

  METHOD before.

    " the first column that differs decides; equal priorities keep the
    " order of the rules
    DATA lv_rank LIKE LINE OF hit-t_rank.
      DATA lv_column LIKE sy-tabix.
      DATA lv_other TYPE i.
      FIELD-SYMBOLS <temp36> LIKE LINE OF other-t_rank.
      DATA temp37 LIKE sy-tabix.
    LOOP AT hit-t_rank INTO lv_rank.
      lv_column = sy-tabix.
      IF lv_column > lines( other-t_rank ).
        EXIT.
      ENDIF.
      temp37 = sy-tabix.
      READ TABLE other-t_rank INDEX lv_column ASSIGNING <temp36>.
      sy-tabix = temp37.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_other = <temp36>.
      IF lv_rank < lv_other.
        result = abap_true.
        RETURN.
      ELSEIF lv_rank > lv_other.
        RETURN.
      ENDIF.
    ENDLOOP.
    IF hit-rule < other-rule.
      result = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD sort_by_priority.

    " insertion sort - stable, and a table of rules is short
    DATA lt_sorted TYPE ty_t_hit.

    DATA ls_hit LIKE LINE OF t_hit.
      DATA lv_at TYPE i.
      DATA ls_sorted LIKE LINE OF lt_sorted.
    LOOP AT t_hit INTO ls_hit.
      lv_at = lines( lt_sorted ) + 1.
      LOOP AT lt_sorted INTO ls_sorted.
        IF before( hit   = ls_hit
                   other = ls_sorted ) = abap_true.
          lv_at = sy-tabix.
          EXIT.
        ENDIF.
      ENDLOOP.
      INSERT ls_hit INTO lt_sorted INDEX lv_at.
    ENDLOOP.
    t_hit = lt_sorted.

  ENDMETHOD.

  METHOD aggregate.

    DATA lv_sum TYPE decfloat34.
      DATA temp33 TYPE decfloat34.
    DATA lo_best TYPE REF TO zabaputil_cl_util_dmn_value.
    DATA ls_hit LIKE LINE OF t_hit.
      DATA lo_value LIKE ls_hit-value.
          DATA lv_order TYPE i.
    DATA temp34 TYPE REF TO zabaputil_cl_util_dmn_value.

    IF aggregation = zabaputil_cl_util_dmn_model=>cs_aggregation-count.
      temp33 = lines( t_hit ).
      result = zabaputil_cl_util_dmn_value=>number( temp33 ).
      RETURN.
    ENDIF.

    LOOP AT t_hit INTO ls_hit.
      lo_value = ls_hit-value.
      IF lo_value->kind <> zabaputil_cl_util_dmn_value=>cs_kind-number
          AND ( aggregation = zabaputil_cl_util_dmn_model=>cs_aggregation-sum
                OR lo_value->kind = zabaputil_cl_util_dmn_value=>cs_kind-null ).
        feel->add_message( code    = cs_code-aggregation
                           element = element
                           text    = |{ aggregation } over a { lo_value->kind }| ).
        result = zabaputil_cl_util_dmn_value=>null( ).
        RETURN.
      ENDIF.
      CASE aggregation.
        WHEN zabaputil_cl_util_dmn_model=>cs_aggregation-sum.
          lv_sum = lv_sum + lo_value->value_number.
        WHEN zabaputil_cl_util_dmn_model=>cs_aggregation-min OR zabaputil_cl_util_dmn_model=>cs_aggregation-max.
          IF lo_best IS NOT BOUND.
            lo_best = lo_value.
            CONTINUE.
          ENDIF.
          lv_order = lo_value->compare( lo_best ).
          IF lv_order = zabaputil_cl_util_dmn_value=>cv_incomparable.
            feel->add_message( code    = cs_code-aggregation
                               element = element
                               text    = |{ aggregation } over values without an order| ).
            result = zabaputil_cl_util_dmn_value=>null( ).
            RETURN.
          ENDIF.
          IF ( aggregation = zabaputil_cl_util_dmn_model=>cs_aggregation-min AND lv_order < 0 )
              OR ( aggregation = zabaputil_cl_util_dmn_model=>cs_aggregation-max AND lv_order > 0 ).
            lo_best = lo_value.
          ENDIF.
        WHEN OTHERS.
          feel->add_message( code    = zabaputil_cl_util_dmn_feel=>cs_code-unsupported
                             element = element
                             text    = |the aggregation { aggregation } is not known| ).
          result = zabaputil_cl_util_dmn_value=>null( ).
          RETURN.
      ENDCASE.
    ENDLOOP.

    IF aggregation = zabaputil_cl_util_dmn_model=>cs_aggregation-sum.
      temp34 = zabaputil_cl_util_dmn_value=>number( lv_sum ).
    ELSE.
      temp34 = lo_best.
    ENDIF.
    result = temp34.

  ENDMETHOD.

  METHOD split.

    DATA lv_length TYPE i.
    DATA lv_depth TYPE i.
    DATA lv_quote LIKE abap_false.
    DATA lv_start TYPE i.
    DATA lv_pos TYPE i.
      DATA temp35 TYPE string.
      DATA lv_char LIKE temp35.
        DATA lv_part TYPE string.
    lv_length = strlen( text ).
    lv_depth = 0.
    lv_quote = abap_false.
    lv_start = 0.
    lv_pos = 0.

    WHILE lv_pos <= lv_length.
      IF lv_pos < lv_length.
        temp35 = substring( val = text
off = lv_pos
len = 1 ).
      ELSE.
        CLEAR temp35.
      ENDIF.
      lv_char = temp35.
      IF lv_pos = lv_length OR ( lv_char = `,` AND lv_depth = 0 AND lv_quote = abap_false ).
        " the blanks around the part go, those inside it (in a string) stay
        lv_part = substring( val = text
                                   off = lv_start
                                   len = lv_pos - lv_start ).
        lv_part = shift_left( val = shift_right( val = lv_part
                                                 sub = ` ` )
                              sub = ` ` ).
        IF lv_part IS NOT INITIAL.
          INSERT lv_part INTO TABLE result.
        ENDIF.
        lv_start = lv_pos + 1.
      ELSEIF lv_quote = abap_true.
        IF lv_char = `\`.
          lv_pos = lv_pos + 1.
        ELSEIF lv_char = `"`.
          lv_quote = abap_false.
        ENDIF.
      ELSEIF lv_char = `"`.
        lv_quote = abap_true.
      ELSEIF lv_char CA `([{`.
        lv_depth = lv_depth + 1.
      ELSEIF lv_char CA `)]}`.
        lv_depth = lv_depth - 1.
      ENDIF.
      lv_pos = lv_pos + 1.
    ENDWHILE.

  ENDMETHOD.

ENDCLASS.
