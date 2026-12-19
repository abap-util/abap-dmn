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
    TYPES ty_t_node TYPE STANDARD TABLE OF ty_s_node WITH DEFAULT KEY.
    TYPES ty_t_index TYPE STANDARD TABLE OF i WITH DEFAULT KEY.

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

    DATA lo_parse TYPE REF TO zabaputil_cl_util_dmn_parse.
    DATA lv_root TYPE i.
    DATA temp25 LIKE sy-subrc.
    DATA temp27 LIKE sy-subrc.
    DATA temp28 LIKE sy-tabix.
    FIELD-SYMBOLS <temp25> LIKE LINE OF lo_parse->mt_node.
    DATA temp26 LIKE sy-tabix.
    DATA lv_version TYPE string.
    CREATE OBJECT lo_parse TYPE zabaputil_cl_util_dmn_parse.
    lo_parse->read( xml ).

    " the root: the first element
    temp27 = sy-subrc.
    temp28 = sy-tabix.
    READ TABLE lo_parse->mt_node WITH KEY kind = zabaputil_cl_util_dmn_context=>cs_xml_node-open TRANSPORTING NO FIELDS.
    IF sy-subrc = 0.
      temp25 = sy-tabix.
    ELSE.
      temp25 = 0.
    ENDIF.
    sy-subrc = temp27.
    sy-tabix = temp28.
    lv_root = temp25.
    IF NOT ( lv_root = 0 ).
      temp26 = sy-tabix.
      READ TABLE lo_parse->mt_node INDEX lv_root ASSIGNING <temp25>.
      sy-tabix = temp26.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
    ENDIF.
    IF lv_root = 0 OR <temp25>-name <> `definitions`.
      RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error
        EXPORTING
          val = `DMN_NO_MODEL - the root element of the file is not definitions`.
    ENDIF.

    lv_version = version( xml ).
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

    DATA lo_reader TYPE REF TO object.
          DATA lv_open LIKE LINE OF lt_open.
          FIELD-SYMBOLS <temp30> LIKE LINE OF lt_open.
          DATA temp31 LIKE sy-tabix.
          FIELD-SYMBOLS <temp27> LIKE LINE OF mt_node.
          DATA temp28 LIKE sy-tabix.
          FIELD-SYMBOLS <temp29> LIKE LINE OF mt_node.
          DATA temp30 LIKE sy-tabix.
    lo_reader = zabaputil_cl_util_dmn_context=>xml_reader_create(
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
          temp31 = sy-tabix.
          READ TABLE lt_open INDEX lines( lt_open ) ASSIGNING <temp30>.
          sy-tabix = temp31.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_open = <temp30>.
          DELETE lt_open INDEX lines( lt_open ).
          temp28 = sy-tabix.
          READ TABLE mt_node INDEX lv_open ASSIGNING <temp27>.
          sy-tabix = temp28.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp27>-close = lines( mt_node ).
          temp30 = sy-tabix.
          READ TABLE mt_node INDEX lines( mt_node ) ASSIGNING <temp29>.
          sy-tabix = temp30.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp29>-close = lines( mt_node ).
        WHEN OTHERS.
          ls_node-close = lines( mt_node ) + 1.
          INSERT ls_node INTO TABLE mt_node.
      ENDCASE.
    ENDDO.

  ENDMETHOD.

  METHOD children.

    DATA lv_index TYPE i.
    DATA lv_close TYPE zabaputil_cl_util_dmn_parse=>ty_s_node-close.
    FIELD-SYMBOLS <temp32> LIKE LINE OF mt_node.
    DATA temp33 LIKE sy-tabix.
      FIELD-SYMBOLS <temp31> LIKE LINE OF mt_node.
      DATA temp32 LIKE sy-tabix.
      FIELD-SYMBOLS <temp33> LIKE LINE OF mt_node.
      DATA temp34 LIKE sy-tabix.
    lv_index = index + 1.
    temp33 = sy-tabix.
    READ TABLE mt_node INDEX index ASSIGNING <temp32>.
    sy-tabix = temp33.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_close = <temp32>-close.
    WHILE lv_index < lv_close.
      temp32 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp31>.
      sy-tabix = temp32.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF <temp31>-kind = zabaputil_cl_util_dmn_context=>cs_xml_node-open.
        INSERT lv_index INTO TABLE result.
      ENDIF.
      temp34 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp33>.
      sy-tabix = temp34.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_index = <temp33>-close + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD attribute.

    FIELD-SYMBOLS <temp34> LIKE LINE OF mt_node.
    DATA temp35 LIKE sy-tabix.
    DATA ls_attribute LIKE LINE OF <temp34>-t_attribute.
    FIELD-SYMBOLS <temp36> LIKE LINE OF mt_node.
    DATA temp37 LIKE sy-tabix.
      DATA lv_name LIKE ls_attribute-name.
    temp35 = sy-tabix.
    READ TABLE mt_node INDEX index ASSIGNING <temp34>.
    sy-tabix = temp35.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp37 = sy-tabix.
    READ TABLE mt_node INDEX index ASSIGNING <temp36>.
    sy-tabix = temp37.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    LOOP AT <temp36>-t_attribute INTO ls_attribute.
      " an attribute may come with its prefix
      lv_name = ls_attribute-name.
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
    DATA lv_index TYPE i.
    DATA lv_close TYPE zabaputil_cl_util_dmn_parse=>ty_s_node-close.
    FIELD-SYMBOLS <temp38> LIKE LINE OF mt_node.
    DATA temp39 LIKE sy-tabix.
      DATA ls_node LIKE LINE OF mt_node.
      FIELD-SYMBOLS <temp40> LIKE LINE OF mt_node.
      DATA temp41 LIKE sy-tabix.
    lv_index = index + 1.
    temp39 = sy-tabix.
    READ TABLE mt_node INDEX index ASSIGNING <temp38>.
    sy-tabix = temp39.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_close = <temp38>-close.
    WHILE lv_index < lv_close.
      temp41 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp40>.
      sy-tabix = temp41.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      ls_node = <temp40>.
      IF ls_node-kind = zabaputil_cl_util_dmn_context=>cs_xml_node-value.
        result = result && ls_node-value.
      ENDIF.
      lv_index = ls_node-close + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD child.

    DATA temp35 TYPE zabaputil_cl_util_dmn_parse=>ty_t_index.
    DATA lv_child LIKE LINE OF temp35.
      FIELD-SYMBOLS <temp36> LIKE LINE OF mt_node.
      DATA temp37 LIKE sy-tabix.
    temp35 = children( index ).
    LOOP AT temp35 INTO lv_child.
      temp37 = sy-tabix.
      READ TABLE mt_node INDEX lv_child ASSIGNING <temp36>.
      sy-tabix = temp37.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF <temp36>-name = name.
        result = lv_child.
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD child_text.

    " the content of the child <text> of the child name
    DATA lv_child TYPE i.
    DATA lv_text TYPE i.
    lv_child = child( index = index
                            name  = name ).
    IF lv_child = 0.
      RETURN.
    ENDIF.
    lv_text = child( index = lv_child
                           name  = `text` ).
    IF lv_text = 0.
      RETURN.
    ENDIF.
    result = content( lv_text ).

  ENDMETHOD.

  METHOD definitions.
    DATA temp38 TYPE zabaputil_cl_util_dmn_parse=>ty_t_index.
    DATA lv_child LIKE LINE OF temp38.
      DATA lv_name TYPE zabaputil_cl_util_dmn_parse=>ty_s_node-name.
      FIELD-SYMBOLS <temp42> LIKE LINE OF mt_node.
      DATA temp43 LIKE sy-tabix.

    result-id        = attribute( index = index
                                  name  = `id` ).
    result-name      = attribute( index = index
                                  name  = `name` ).
    result-namespace = attribute( index = index
                                  name  = `namespace` ).

    temp38 = children( index ).
    LOOP AT temp38 INTO lv_child.
      temp43 = sy-tabix.
      READ TABLE mt_node INDEX lv_child ASSIGNING <temp42>.
      sy-tabix = temp43.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_name = <temp42>-name.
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
    DATA lv_variable TYPE i.

    result-id       = attribute( index = index
                                 name  = `id` ).
    result-name     = attribute( index = index
                                 name  = `name` ).
    lv_variable = child( index = index
                               name  = `variable` ).
    IF lv_variable <> 0.
      result-type_ref = attribute( index = lv_variable
                                   name  = `typeRef` ).
    ENDIF.

  ENDMETHOD.

  METHOD decision.
    DATA temp39 TYPE zabaputil_cl_util_dmn_parse=>ty_t_index.
    DATA lv_child LIKE LINE OF temp39.
      DATA lv_name TYPE zabaputil_cl_util_dmn_parse=>ty_s_node-name.
      FIELD-SYMBOLS <temp45> LIKE LINE OF mt_node.
      DATA temp46 LIKE sy-tabix.
          DATA temp40 TYPE zabaputil_cl_util_dmn_parse=>ty_t_index.
          DATA lv_requirement LIKE LINE OF temp40.
            FIELD-SYMBOLS <temp41> LIKE LINE OF mt_node.
            DATA temp42 LIKE sy-tabix.
          DATA temp43 TYPE zabaputil_cl_util_dmn_parse=>ty_t_index.
            FIELD-SYMBOLS <temp44> LIKE LINE OF mt_node.
            DATA temp45 LIKE sy-tabix.

    result-id   = attribute( index = index
                             name  = `id` ).
    result-name = attribute( index = index
                             name  = `name` ).

    temp39 = children( index ).
    LOOP AT temp39 INTO lv_child.
      temp46 = sy-tabix.
      READ TABLE mt_node INDEX lv_child ASSIGNING <temp45>.
      sy-tabix = temp46.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_name = <temp45>-name.
      CASE lv_name.
        WHEN `variable`.
          result-type_ref = attribute( index = lv_child
                                       name  = `typeRef` ).
        WHEN `informationRequirement`.
          temp40 = children( lv_child ).
          LOOP AT temp40 INTO lv_requirement.
            temp42 = sy-tabix.
            READ TABLE mt_node INDEX lv_requirement ASSIGNING <temp41>.
            sy-tabix = temp42.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            CASE <temp41>-name.
              WHEN `requiredDecision`.
                INSERT href( lv_requirement ) INTO TABLE result-t_required_decision.
              WHEN `requiredInput`.
                INSERT href( lv_requirement ) INTO TABLE result-t_required_input.
            ENDCASE.
          ENDLOOP.
        WHEN `knowledgeRequirement`.
          temp43 = children( lv_child ).
          LOOP AT temp43 INTO lv_requirement.
            temp45 = sy-tabix.
            READ TABLE mt_node INDEX lv_requirement ASSIGNING <temp44>.
            sy-tabix = temp45.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            IF <temp44>-name = `requiredKnowledge`.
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
    DATA temp46 TYPE zabaputil_cl_util_dmn_parse=>ty_t_index.
    DATA lv_child LIKE LINE OF temp46.
      FIELD-SYMBOLS <temp47> LIKE LINE OF mt_node.
      DATA temp48 LIKE sy-tabix.
          DATA lv_expression TYPE i.
          DATA temp49 TYPE zabaputil_cl_util_dmn_parse=>ty_t_index.
          DATA lv_entry LIKE LINE OF temp49.
            DATA lv_text TYPE i.
            DATA temp50 TYPE string.
            DATA lv_content LIKE temp50.
            FIELD-SYMBOLS <temp51> LIKE LINE OF mt_node.
            DATA temp52 LIKE sy-tabix.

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

    temp46 = children( index ).
    LOOP AT temp46 INTO lv_child.
      temp48 = sy-tabix.
      READ TABLE mt_node INDEX lv_child ASSIGNING <temp47>.
      sy-tabix = temp48.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      CASE <temp47>-name.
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
          lv_expression = child( index = lv_child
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
        WHEN `rule`.
          CLEAR ls_rule.
          ls_rule-id = attribute( index = lv_child
                                  name  = `id` ).
          temp49 = children( lv_child ).
          LOOP AT temp49 INTO lv_entry.
            lv_text = child( index = lv_entry
                                   name  = `text` ).
            IF lv_text <> 0.
              temp50 = content( lv_text ).
            ELSE.
              CLEAR temp50.
            ENDIF.
            lv_content = temp50.
            temp52 = sy-tabix.
            READ TABLE mt_node INDEX lv_entry ASSIGNING <temp51>.
            sy-tabix = temp52.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            CASE <temp51>-name.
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
    DATA temp1 TYPE xsdboolean.
    DATA lv_type_ref TYPE i.
    DATA temp53 TYPE string.
    DATA lv_path LIKE temp53.
    DATA temp54 TYPE zabaputil_cl_util_dmn_parse=>ty_t_index.
    DATA lv_child LIKE LINE OF temp54.
      FIELD-SYMBOLS <temp55> LIKE LINE OF mt_node.
      DATA temp56 LIKE sy-tabix.

    ls_item-id             = attribute( index = index
                                        name  = `id` ).
    ls_item-name           = attribute( index = index
                                        name  = `name` ).
    ls_item-parent         = parent.
    temp1 = boolc( attribute( index = index
name = `isCollection` ) = `true` ).
    ls_item-is_collection  = temp1.
    ls_item-allowed_values = child_text( index = index
                                         name  = `allowedValues` ).
    lv_type_ref = child( index = index
                               name  = `typeRef` ).
    IF lv_type_ref <> 0.
      ls_item-type_ref = condense( content( lv_type_ref ) ).
    ENDIF.
    INSERT ls_item INTO TABLE t_item.

    IF parent IS INITIAL.
      temp53 = ls_item-name.
    ELSE.
      temp53 = |{ parent }.{ ls_item-name }|.
    ENDIF.
    lv_path = temp53.
    temp54 = children( index ).
    LOOP AT temp54 INTO lv_child.
      temp56 = sy-tabix.
      READ TABLE mt_node INDEX lv_child ASSIGNING <temp55>.
      sy-tabix = temp56.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF <temp55>-name = `itemComponent`.
        item_definition( EXPORTING index  = lv_child
                                   parent = lv_path
                         CHANGING  t_item = t_item ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
