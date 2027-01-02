"! <p class="shorttext synchronized">dmn - the types of the model</p>
"! A DMN model as ABAP data: the definitions with their input data,
"! decisions, item definitions and the expressions of the decisions. The
"! parser (zabaputil_cl_util_dmn_parse) fills it, the evaluator reads it.
"! Expressions are kept as their text: FEEL is parsed when it is evaluated.
CLASS zabaputil_cl_util_dmn_model DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! The kinds of expression a decision can have, by the name of their
    "! element. A decision with an element of another name keeps that name
    "! as its kind; the evaluator reports it as not supported.
    CONSTANTS:
      BEGIN OF cs_kind,
        none           TYPE string VALUE ``,
        decision_table TYPE string VALUE `decisionTable`,
        literal        TYPE string VALUE `literalExpression`,
      END OF cs_kind.

    "! The hit policies of a decision table, as the attribute hitPolicy
    "! writes them (UNIQUE when the attribute is missing)
    CONSTANTS:
      BEGIN OF cs_hit_policy,
        unique       TYPE string VALUE `UNIQUE`,
        any          TYPE string VALUE `ANY`,
        first        TYPE string VALUE `FIRST`,
        priority     TYPE string VALUE `PRIORITY`,
        collect      TYPE string VALUE `COLLECT`,
        rule_order   TYPE string VALUE `RULE ORDER`,
        output_order TYPE string VALUE `OUTPUT ORDER`,
      END OF cs_hit_policy.

    "! The aggregations of the hit policy COLLECT (none when empty)
    CONSTANTS:
      BEGIN OF cs_aggregation,
        none  TYPE string VALUE ``,
        sum   TYPE string VALUE `SUM`,
        min   TYPE string VALUE `MIN`,
        max   TYPE string VALUE `MAX`,
        count TYPE string VALUE `COUNT`,
      END OF cs_aggregation.

    "! The versions of DMN the parser reads
    CONSTANTS:
      BEGIN OF cs_version,
        v13 TYPE string VALUE `1.3`,
        v14 TYPE string VALUE `1.4`,
        v15 TYPE string VALUE `1.5`,
      END OF cs_version.

    "! Ids of other elements, as an href names them (without the #)
    TYPES ty_t_id TYPE STANDARD TABLE OF string WITH DEFAULT KEY.

    "! An input data: a value the caller hands in
    TYPES:
      BEGIN OF ty_s_input_data,
        "! the id of the element
        id       TYPE string,
        "! the name - the name of the variable, under which a decision sees it
        name     TYPE string,
        "! the typeRef of its variable, e.g. number or tCustomer
        type_ref TYPE string,
      END OF ty_s_input_data.
    TYPES ty_t_input_data TYPE STANDARD TABLE OF ty_s_input_data WITH DEFAULT KEY.

    "! An input column of a decision table
    TYPES:
      BEGIN OF ty_s_input,
        id           TYPE string,
        "! the label; the text of the expression where there is none
        label        TYPE string,
        "! the text of the input expression, in FEEL
        expression   TYPE string,
        "! the typeRef of the input expression
        type_ref     TYPE string,
        "! the text of the input values: unary tests, empty when there are none
        input_values TYPE string,
      END OF ty_s_input.
    TYPES ty_t_input TYPE STANDARD TABLE OF ty_s_input WITH DEFAULT KEY.

    "! An output column of a decision table
    TYPES:
      BEGIN OF ty_s_output,
        id             TYPE string,
        "! the name - the name of the component when there are several outputs
        name           TYPE string,
        label          TYPE string,
        type_ref       TYPE string,
        "! the text of the output values: unary tests, the order PRIORITY and
        "! OUTPUT ORDER go by; empty when there are none
        output_values  TYPE string,
        "! the text of the default output entry, empty when there is none
        default_output TYPE string,
      END OF ty_s_output.
    TYPES ty_t_output TYPE STANDARD TABLE OF ty_s_output WITH DEFAULT KEY.

    "! A rule of a decision table: one text per input and per output column
    TYPES:
      BEGIN OF ty_s_rule,
        id             TYPE string,
        "! the input entries, unary tests, one per input column in its order
        t_input_entry  TYPE string_table,
        "! the output entries, expressions, one per output column in its order
        t_output_entry TYPE string_table,
        "! the annotation entries, one per annotation column
        t_annotation   TYPE string_table,
      END OF ty_s_rule.
    TYPES ty_t_rule TYPE STANDARD TABLE OF ty_s_rule WITH DEFAULT KEY.

    "! A decision table
    TYPES:
      BEGIN OF ty_s_decision_table,
        id           TYPE string,
        "! a value of cs_hit_policy
        hit_policy   TYPE string,
        "! a value of cs_aggregation, for the hit policy COLLECT
        aggregation  TYPE string,
        output_label TYPE string,
        t_input      TYPE ty_t_input,
        t_output     TYPE ty_t_output,
        "! the names of the annotation columns, in their order
        t_annotation TYPE string_table,
        t_rule       TYPE ty_t_rule,
      END OF ty_s_decision_table.

    "! A decision with its expression
    TYPES:
      BEGIN OF ty_s_decision,
        id                  TYPE string,
        "! the name - the name of its variable, under which another decision sees it
        name                TYPE string,
        "! the typeRef of its variable
        type_ref            TYPE string,
        "! the ids of the decisions it requires (requiredDecision)
        t_required_decision TYPE ty_t_id,
        "! the ids of the input data it requires (requiredInput)
        t_required_input    TYPE ty_t_id,
        "! the ids of the business knowledge models it requires (requiredKnowledge)
        t_required_knowledge TYPE ty_t_id,
        "! the kind of its expression: a value of cs_kind, or the name of an
        "! element the engine does not know
        kind                TYPE string,
        "! the text of a literal expression
        text                TYPE string,
        "! the decision table, when kind is cs_kind-decision_table
        decision_table      TYPE ty_s_decision_table,
      END OF ty_s_decision.
    TYPES ty_t_decision TYPE STANDARD TABLE OF ty_s_decision WITH DEFAULT KEY.

    "! An item definition, or a component of one. A component names the
    "! item definition (or component) it belongs to in parent, a path of
    "! names separated by a dot; an item definition of the model has none.
    TYPES:
      BEGIN OF ty_s_item_definition,
        id             TYPE string,
        name           TYPE string,
        "! the path of the item definition this one is a component of
        parent         TYPE string,
        "! the typeRef - a FEEL type or another item definition; empty for a
        "! structure, which has components instead
        type_ref       TYPE string,
        "! the text of the allowed values, unary tests; empty when any value is allowed
        allowed_values TYPE string,
        "! abap_true for isCollection="true"
        is_collection  TYPE abap_bool,
      END OF ty_s_item_definition.
    TYPES ty_t_item_definition TYPE STANDARD TABLE OF ty_s_item_definition WITH DEFAULT KEY.

    "! A message of the evaluation: what could not be evaluated, and why
    TYPES:
      BEGIN OF ty_s_message,
        "! E for an error, W for a warning
        severity TYPE string,
        "! the code, e.g. UNSUPPORTED or PARSE_ERROR
        code     TYPE string,
        "! the element it is about: the name of a decision, the id of a rule
        element  TYPE string,
        text     TYPE string,
      END OF ty_s_message.
    TYPES ty_t_message TYPE STANDARD TABLE OF ty_s_message WITH DEFAULT KEY.

    "! The definitions: the whole model
    TYPES:
      BEGIN OF ty_s_definitions,
        id                TYPE string,
        name              TYPE string,
        namespace         TYPE string,
        "! a value of cs_version
        version           TYPE string,
        t_input_data      TYPE ty_t_input_data,
        t_decision        TYPE ty_t_decision,
        t_item_definition TYPE ty_t_item_definition,
        "! the names of the elements the model holds and the engine reads past
        "! without evaluating them (businessKnowledgeModel, decisionService, ...)
        t_skipped         TYPE string_table,
      END OF ty_s_definitions.

ENDCLASS.


CLASS zabaputil_cl_util_dmn_model IMPLEMENTATION.
ENDCLASS.
