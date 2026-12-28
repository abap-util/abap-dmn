"! <p class="shorttext synchronized">dmn - read a DMN file</p>
"! The DMN XML into the model (zabaputil_cl_util_dmn_model). The XML is
"! read node by node through the context class; elements the model has no
"! place for - the diagram, extension elements, text annotations - are
"! read past.
CLASS zabaputil_cl_util_dmn_parse DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    "! The namespaces of the DMN versions, the root element is in one of them
    CONSTANTS:
      BEGIN OF cs_namespace,
        v13 TYPE string VALUE `https://www.omg.org/spec/DMN/20191111/MODEL/`,
        v14 TYPE string VALUE `https://www.omg.org/spec/DMN/20211108/MODEL/`,
        v15 TYPE string VALUE `https://www.omg.org/spec/DMN/20230324/MODEL/`,
      END OF cs_namespace.

    "! The model of a DMN file. Raises zabaputil_cx_util_dmn_error when the
    "! XML is not well-formed, when its root is not definitions, or when it
    "! declares none of the namespaces of DMN 1.3, 1.4 and 1.5.
    "! @parameter xml    | the DMN file as text
    "! @parameter result | the model
    CLASS-METHODS parse
      IMPORTING
        xml           TYPE string
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.

    "! The version of DMN a file declares: a value of
    "! zabaputil_cl_util_dmn_model=>cs_version, empty for none. The namespace
    "! of the newest version declared in the text decides.
    "! @parameter xml    | the DMN file as text
    "! @parameter result | the version, e.g. 1.5
    CLASS-METHODS version
      IMPORTING
        xml           TYPE string
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_node,
        kind        TYPE string,
        name        TYPE string,
        value       TYPE string,
        t_attribute TYPE zabaputil_cl_util_dmn_context=>ty_t_xml_attribute,
        "! the index of the node that closes an element; for a value its own
        close       TYPE i,
      END OF ty_s_node.
    TYPES ty_t_node TYPE STANDARD TABLE OF ty_s_node WITH EMPTY KEY.
    TYPES ty_t_index TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    DATA mt_node TYPE ty_t_node.

    METHODS read
      IMPORTING
        xml TYPE string.

    METHODS children
      IMPORTING
        index         TYPE i
      RETURNING
        VALUE(result) TYPE ty_t_index.

    METHODS attribute
      IMPORTING
        index         TYPE i
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS href
      IMPORTING
        index         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    METHODS content
      IMPORTING
        index         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    METHODS child_text
      IMPORTING
        index         TYPE i
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS child
      IMPORTING
        index         TYPE i
        name          TYPE string
      RETURNING
        VALUE(result) TYPE i.

    METHODS definitions
      IMPORTING
        index         TYPE i
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.

    METHODS input_data
      IMPORTING
        index         TYPE i
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_dmn_model=>ty_s_input_data.

    METHODS decision
      IMPORTING
        index         TYPE i
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_dmn_model=>ty_s_decision.

    METHODS decision_table
      IMPORTING
        index         TYPE i
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.

    METHODS item_definition
      IMPORTING
        index  TYPE i
        parent TYPE string
      CHANGING
        t_item TYPE zabaputil_cl_util_dmn_model=>ty_t_item_definition.

ENDCLASS.


CLASS zabaputil_cl_util_dmn_parse IMPLEMENTATION.

  METHOD parse.

    DATA(lo_parse) = NEW zabaputil_cl_util_dmn_parse( ).
    lo_parse->read( xml ).

    " the root: the first element
    DATA(lv_root) = line_index( lo_parse->mt_node[ kind = zabaputil_cl_util_dmn_context=>cs_xml_node-open ] ).
    IF lv_root = 0 OR lo_parse->mt_node[ lv_root ]-name <> `definitions`.
      RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
        EXPORTING
          val = `DMN_NO_MODEL - the root element of the file is not definitions`.
    ENDIF.

    DATA(lv_version) = version( xml ).
    IF lv_version IS INITIAL.
      RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
        EXPORTING
          val = `DMN_VERSION - the file declares none of the namespaces of DMN 1.3, 1.4 and 1.5`.
    ENDIF.

    result = lo_parse->definitions( lv_root ).
    result-version = lv_version.

  ENDMETHOD.

  METHOD version.

    IF contains( val = xml
                 sub = cs_namespace-v15 ).
      result = zabaputil_cl_util_dmn_model=>cs_version-v15.
    ELSEIF contains( val = xml
                     sub = cs_namespace-v14 ).
      result = zabaputil_cl_util_dmn_model=>cs_version-v14.
    ELSEIF contains( val = xml
                     sub = cs_namespace-v13 ).
      result = zabaputil_cl_util_dmn_model=>cs_version-v13.
    ENDIF.

  ENDMETHOD.

  METHOD read.

    DATA ls_node  TYPE ty_s_node.
    DATA lt_open  TYPE ty_t_index.

    DATA(lo_reader) = zabaputil_cl_util_dmn_context=>xml_reader_create(
                          zabaputil_cl_util_dmn_context=>conv_get_xstring_by_string( xml ) ).
    DO.
      CLEAR ls_node.
      zabaputil_cl_util_dmn_context=>xml_reader_next( EXPORTING reader      = lo_reader
                                                      IMPORTING kind        = ls_node-kind
                                                                name        = ls_node-name
                                                                value       = ls_node-value
                                                                t_attribute = ls_node-t_attribute ).
      CASE ls_node-kind.
        WHEN zabaputil_cl_util_dmn_context=>cs_xml_node-end.
          EXIT.
        WHEN zabaputil_cl_util_dmn_context=>cs_xml_node-open.
          INSERT ls_node INTO TABLE mt_node.
          INSERT lines( mt_node ) INTO TABLE lt_open.
        WHEN zabaputil_cl_util_dmn_context=>cs_xml_node-close.
          INSERT ls_node INTO TABLE mt_node.
          DATA(lv_open) = lt_open[ lines( lt_open ) ].
          DELETE lt_open INDEX lines( lt_open ).
          mt_node[ lv_open ]-close = lines( mt_node ).
          mt_node[ lines( mt_node ) ]-close = lines( mt_node ).
        WHEN OTHERS.
          ls_node-close = lines( mt_node ) + 1.
          INSERT ls_node INTO TABLE mt_node.
      ENDCASE.
    ENDDO.

  ENDMETHOD.

  METHOD children.

    DATA(lv_index) = index + 1.
    DATA(lv_close) = mt_node[ index ]-close.
    WHILE lv_index < lv_close.
      IF mt_node[ lv_index ]-kind = zabaputil_cl_util_dmn_context=>cs_xml_node-open.
        INSERT lv_index INTO TABLE result.
      ENDIF.
      lv_index = mt_node[ lv_index ]-close + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD attribute.

    LOOP AT mt_node[ index ]-t_attribute INTO DATA(ls_attribute).
      " an attribute may come with its prefix
      DATA(lv_name) = ls_attribute-name.
      IF contains( val = lv_name
                   sub = `:` ).
        lv_name = substring_after( val = lv_name
                                   sub = `:` ).
      ENDIF.
      IF lv_name = name.
        result = ls_attribute-value.
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD href.

    " href="#id", or namespace#id for an element of an imported model
    result = attribute( index = index
                        name  = `href` ).
    IF contains( val = result
                 sub = `#` ).
      result = substring_after( val = result
                                sub = `#` ).
    ENDIF.

  ENDMETHOD.

  METHOD content.

    " the text of an element: its values, the child elements left out
    DATA(lv_index) = index + 1.
    DATA(lv_close) = mt_node[ index ]-close.
    WHILE lv_index < lv_close.
      DATA(ls_node) = mt_node[ lv_index ].
      IF ls_node-kind = zabaputil_cl_util_dmn_context=>cs_xml_node-value.
        result = result && ls_node-value.
      ENDIF.
      lv_index = ls_node-close + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD child.

    LOOP AT children( index ) INTO DATA(lv_child).
      IF mt_node[ lv_child ]-name = name.
        result = lv_child.
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD child_text.

    " the content of the child <text> of the child name
    DATA(lv_child) = child( index = index
                            name  = name ).
    IF lv_child = 0.
      RETURN.
    ENDIF.
    DATA(lv_text) = child( index = lv_child
                           name  = `text` ).
    IF lv_text = 0.
      RETURN.
    ENDIF.
    result = content( lv_text ).

  ENDMETHOD.

  METHOD definitions.

    result-id        = attribute( index = index
                                  name  = `id` ).
    result-name      = attribute( index = index
                                  name  = `name` ).
    result-namespace = attribute( index = index
                                  name  = `namespace` ).

    LOOP AT children( index ) INTO DATA(lv_child).
      DATA(lv_name) = mt_node[ lv_child ]-name.
      CASE lv_name.
        WHEN `inputData`.
          INSERT input_data( lv_child ) INTO TABLE result-t_input_data.
        WHEN `decision`.
          INSERT decision( lv_child ) INTO TABLE result-t_decision.
        WHEN `itemDefinition`.
          item_definition( EXPORTING index  = lv_child
                                     parent = ``
                           CHANGING  t_item = result-t_item_definition ).
        WHEN `businessKnowledgeModel` OR `decisionService` OR `import`.
          INSERT lv_name INTO TABLE result-t_skipped.
        WHEN OTHERS.
          " the diagram, annotations, knowledge sources, extensions: no part of the evaluation
      ENDCASE.
    ENDLOOP.

  ENDMETHOD.

  METHOD input_data.

    result-id       = attribute( index = index
                                 name  = `id` ).
    result-name     = attribute( index = index
                                 name  = `name` ).
    DATA(lv_variable) = child( index = index
                               name  = `variable` ).
    IF lv_variable <> 0.
      result-type_ref = attribute( index = lv_variable
                                   name  = `typeRef` ).
    ENDIF.

  ENDMETHOD.

  METHOD decision.

    result-id   = attribute( index = index
                             name  = `id` ).
    result-name = attribute( index = index
                             name  = `name` ).

    LOOP AT children( index ) INTO DATA(lv_child).
      DATA(lv_name) = mt_node[ lv_child ]-name.
      CASE lv_name.
        WHEN `variable`.
          result-type_ref = attribute( index = lv_child
                                       name  = `typeRef` ).
        WHEN `informationRequirement`.
          LOOP AT children( lv_child ) INTO DATA(lv_requirement).
            CASE mt_node[ lv_requirement ]-name.
              WHEN `requiredDecision`.
                INSERT href( lv_requirement ) INTO TABLE result-t_required_decision.
              WHEN `requiredInput`.
                INSERT href( lv_requirement ) INTO TABLE result-t_required_input.
            ENDCASE.
          ENDLOOP.
        WHEN `knowledgeRequirement`.
          LOOP AT children( lv_child ) INTO lv_requirement.
            IF mt_node[ lv_requirement ]-name = `requiredKnowledge`.
              INSERT href( lv_requirement ) INTO TABLE result-t_required_knowledge.
            ENDIF.
          ENDLOOP.
        WHEN `description` OR `extensionElements` OR `question` OR `allowedAnswers`
          OR `authorityRequirement` OR `supportedObjective` OR `impactedPerformanceIndicator`
          OR `decisionMaker` OR `decisionOwner` OR `usingProcess` OR `usingTask`.
          " documentation, no part of the evaluation
        WHEN zabaputil_cl_util_dmn_model=>cs_kind-literal.
          result-kind = lv_name.
          result-text = child_text( index = index
                                    name  = lv_name ).
        WHEN zabaputil_cl_util_dmn_model=>cs_kind-decision_table.
          result-kind           = lv_name.
          result-decision_table = decision_table( lv_child ).
        WHEN OTHERS.
          " an expression the engine does not know: kept by its name
          result-kind = lv_name.
      ENDCASE.
    ENDLOOP.

  ENDMETHOD.

  METHOD decision_table.

    DATA ls_input  TYPE zabaputil_cl_util_dmn_model=>ty_s_input.
    DATA ls_output TYPE zabaputil_cl_util_dmn_model=>ty_s_output.
    DATA ls_rule   TYPE zabaputil_cl_util_dmn_model=>ty_s_rule.

    result-id           = attribute( index = index
                                     name  = `id` ).
    result-hit_policy   = attribute( index = index
                                     name  = `hitPolicy` ).
    result-aggregation  = attribute( index = index
                                     name  = `aggregation` ).
    result-output_label = attribute( index = index
                                     name  = `outputLabel` ).
    IF result-hit_policy IS INITIAL.
      result-hit_policy = zabaputil_cl_util_dmn_model=>cs_hit_policy-unique.
    ENDIF.

    LOOP AT children( index ) INTO DATA(lv_child).
      CASE mt_node[ lv_child ]-name.
        WHEN `input`.
          CLEAR ls_input.
          ls_input-id           = attribute( index = lv_child
                                             name  = `id` ).
          ls_input-label        = attribute( index = lv_child
                                             name  = `label` ).
          ls_input-expression   = child_text( index = lv_child
                                              name  = `inputExpression` ).
          ls_input-input_values = child_text( index = lv_child
                                              name  = `inputValues` ).
          DATA(lv_expression) = child( index = lv_child
                                       name  = `inputExpression` ).
          IF lv_expression <> 0.
            ls_input-type_ref = attribute( index = lv_expression
                                           name  = `typeRef` ).
          ENDIF.
          IF ls_input-label IS INITIAL.
            ls_input-label = ls_input-expression.
          ENDIF.
          INSERT ls_input INTO TABLE result-t_input.
        WHEN `output`.
          CLEAR ls_output.
          ls_output-id             = attribute( index = lv_child
                                                name  = `id` ).
          ls_output-name           = attribute( index = lv_child
                                                name  = `name` ).
          ls_output-label          = attribute( index = lv_child
                                                name  = `label` ).
          ls_output-type_ref       = attribute( index = lv_child
                                                name  = `typeRef` ).
          ls_output-output_values  = child_text( index = lv_child
                                                 name  = `outputValues` ).
          ls_output-default_output = child_text( index = lv_child
                                                 name  = `defaultOutputEntry` ).
          INSERT ls_output INTO TABLE result-t_output.
        WHEN `annotation`.
          INSERT attribute( index = lv_child
                            name  = `name` ) INTO TABLE result-t_annotation.
        WHEN `rule`.
          CLEAR ls_rule.
          ls_rule-id = attribute( index = lv_child
                                  name  = `id` ).
          LOOP AT children( lv_child ) INTO DATA(lv_entry).
            DATA(lv_text) = child( index = lv_entry
                                   name  = `text` ).
            DATA(lv_content) = COND string( WHEN lv_text <> 0 THEN content( lv_text ) ).
            CASE mt_node[ lv_entry ]-name.
              WHEN `inputEntry`.
                INSERT lv_content INTO TABLE ls_rule-t_input_entry.
              WHEN `outputEntry`.
                INSERT lv_content INTO TABLE ls_rule-t_output_entry.
              WHEN `annotationEntry`.
                INSERT lv_content INTO TABLE ls_rule-t_annotation.
            ENDCASE.
          ENDLOOP.
          INSERT ls_rule INTO TABLE result-t_rule.
      ENDCASE.
    ENDLOOP.

  ENDMETHOD.

  METHOD item_definition.

    DATA ls_item TYPE zabaputil_cl_util_dmn_model=>ty_s_item_definition.

    ls_item-id             = attribute( index = index
                                        name  = `id` ).
    ls_item-name           = attribute( index = index
                                        name  = `name` ).
    ls_item-parent         = parent.
    ls_item-is_collection  = xsdbool( attribute( index = index
                                                 name  = `isCollection` ) = `true` ).
    ls_item-allowed_values = child_text( index = index
                                         name  = `allowedValues` ).
    DATA(lv_type_ref) = child( index = index
                               name  = `typeRef` ).
    IF lv_type_ref <> 0.
      ls_item-type_ref = condense( content( lv_type_ref ) ).
    ENDIF.
    INSERT ls_item INTO TABLE t_item.

    DATA(lv_path) = COND string( WHEN parent IS INITIAL THEN ls_item-name
                                 ELSE |{ parent }.{ ls_item-name }| ).
    LOOP AT children( index ) INTO DATA(lv_child).
      IF mt_node[ lv_child ]-name = `itemComponent`.
        item_definition( EXPORTING index  = lv_child
                                   parent = lv_path
                         CHANGING  t_item = t_item ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
