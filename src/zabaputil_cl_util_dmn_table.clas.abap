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
        t_rank   TYPE STANDARD TABLE OF i WITH EMPTY KEY,
      END OF ty_s_hit.
    TYPES ty_t_hit TYPE STANDARD TABLE OF ty_s_hit WITH EMPTY KEY.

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
    DATA lt_allowed TYPE STANDARD TABLE OF zabaputil_cl_util_dmn_value=>ty_t_value WITH EMPTY KEY.
    DATA lt_default TYPE zabaputil_cl_util_dmn_value=>ty_t_value.
    DATA lt_items   TYPE zabaputil_cl_util_dmn_value=>ty_t_value.

    " the inputs, once
    LOOP AT table-t_input INTO DATA(ls_input).
      INSERT feel->evaluate( expression = ls_input-expression
                             scope      = scope
                             element    = element ) INTO TABLE lt_input.
    ENDLOOP.

    " the output values of each column, for the priority
    LOOP AT table-t_output INTO DATA(ls_output).
      DATA(lt_values) = VALUE zabaputil_cl_util_dmn_value=>ty_t_value( ).
      LOOP AT split( ls_output-output_values ) INTO DATA(lv_part).
        INSERT feel->evaluate( expression = lv_part
                               scope      = scope
                               element    = element ) INTO TABLE lt_values.
      ENDLOOP.
      INSERT lt_values INTO TABLE lt_allowed.
    ENDLOOP.

    " the rules that match
    LOOP AT table-t_rule INTO DATA(ls_rule).
      DATA(lv_rule) = sy-tabix.
      DATA(lv_match) = abap_true.
      LOOP AT ls_rule-t_input_entry INTO DATA(lv_entry).
        DATA(lv_column) = sy-tabix.
        DATA(lo_input) = COND #( WHEN lv_column <= lines( lt_input ) THEN lt_input[ lv_column ]
                                 ELSE zabaputil_cl_util_dmn_value=>null( ) ).
        DATA(lo_test) = feel->test( tests   = lv_entry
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
        DATA(lo_value) = feel->evaluate( expression = lv_entry
                                         scope      = scope
                                         element    = |{ element } { ls_rule-id }| ).
        INSERT lo_value INTO TABLE ls_hit-t_output.
        INSERT rank( value     = lo_value
                     t_allowed = COND #( WHEN lv_column <= lines( lt_allowed ) THEN lt_allowed[ lv_column ] ) )
               INTO TABLE ls_hit-t_rank.
      ENDLOOP.
      ls_hit-value = output( table   = table
                             t_value = ls_hit-t_output ).
      INSERT ls_hit INTO TABLE lt_hit.
    ENDLOOP.

    " no rule matches: the default outputs, or null
    IF lt_hit IS INITIAL.
      DATA(lv_has_default) = abap_false.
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
          result = lt_hit[ 1 ]-value.
        ENDIF.

      WHEN zabaputil_cl_util_dmn_model=>cs_hit_policy-any.
        DATA(lo_first) = lt_hit[ 1 ]-value.
        LOOP AT lt_hit INTO ls_hit FROM 2.
          DATA(lo_equal) = ls_hit-value->equals( lo_first ).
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
        result = lt_hit[ 1 ]-value.

      WHEN zabaputil_cl_util_dmn_model=>cs_hit_policy-priority.
        sort_by_priority( CHANGING t_hit = lt_hit ).
        result = lt_hit[ 1 ]-value.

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

    IF lines( table-t_output ) <= 1.
      result = COND #( WHEN t_value IS NOT INITIAL THEN t_value[ 1 ]
                       ELSE zabaputil_cl_util_dmn_value=>null( ) ).
      RETURN.
    ENDIF.

    LOOP AT table-t_output INTO DATA(ls_output).
      DATA(lv_column) = sy-tabix.
      INSERT VALUE #( name  = COND #( WHEN ls_output-name IS NOT INITIAL THEN ls_output-name
                                      ELSE ls_output-label )
                      value = COND #( WHEN lv_column <= lines( t_value ) THEN t_value[ lv_column ] ) )
             INTO TABLE lt_entry.
    ENDLOOP.
    result = zabaputil_cl_util_dmn_value=>context( lt_entry ).

  ENDMETHOD.

  METHOD rank.

    LOOP AT t_allowed INTO DATA(lo_allowed).
      DATA(lo_equal) = value->equals( lo_allowed ).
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
    LOOP AT hit-t_rank INTO DATA(lv_rank).
      DATA(lv_column) = sy-tabix.
      IF lv_column > lines( other-t_rank ).
        EXIT.
      ENDIF.
      DATA(lv_other) = other-t_rank[ lv_column ].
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

    LOOP AT t_hit INTO DATA(ls_hit).
      DATA(lv_at) = lines( lt_sorted ) + 1.
      LOOP AT lt_sorted INTO DATA(ls_sorted).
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

    IF aggregation = zabaputil_cl_util_dmn_model=>cs_aggregation-count.
      result = zabaputil_cl_util_dmn_value=>number( CONV decfloat34( lines( t_hit ) ) ).
      RETURN.
    ENDIF.

    DATA lo_best TYPE REF TO zabaputil_cl_util_dmn_value.
    LOOP AT t_hit INTO DATA(ls_hit).
      DATA(lo_value) = ls_hit-value.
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
          DATA(lv_order) = lo_value->compare( lo_best ).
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

    result = COND #( WHEN aggregation = zabaputil_cl_util_dmn_model=>cs_aggregation-sum
                     THEN zabaputil_cl_util_dmn_value=>number( lv_sum )
                     ELSE lo_best ).

  ENDMETHOD.

  METHOD split.

    DATA(lv_length) = strlen( text ).
    DATA(lv_depth) = 0.
    DATA(lv_quote) = abap_false.
    DATA(lv_start) = 0.
    DATA(lv_pos) = 0.

    WHILE lv_pos <= lv_length.
      DATA(lv_char) = COND string( WHEN lv_pos < lv_length THEN substring( val = text
                                                                           off = lv_pos
                                                                           len = 1 ) ).
      IF lv_pos = lv_length OR ( lv_char = `,` AND lv_depth = 0 AND lv_quote = abap_false ).
        " the blanks around the part go, those inside it (in a string) stay
        DATA(lv_part) = substring( val = text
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
