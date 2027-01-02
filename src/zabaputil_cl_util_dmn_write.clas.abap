"! <p class="shorttext synchronized">dmn - write a DMN file</p>
"! The model (zabaputil_cl_util_dmn_model) into DMN XML - the way back of
"! zabaputil_cl_util_dmn_parse. Only what the model holds is written: the
"! diagram, descriptions, extension elements, business knowledge models,
"! decision services and imports of the file a model was read from are
"! not in it and so not in the XML. A decision whose expression the engine
"! does not know keeps the element of that name, empty.
CLASS zabaputil_cl_util_dmn_write DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    "! The DMN XML of a model, in the namespace of its version (DMN 1.5
    "! when the model names none). Reading the result with
    "! zabaputil_cl_util_dmn_parse=>parse( ) gives the model again, its
    "! t_skipped aside. Never raises.
    "! @parameter definitions | the model
    "! @parameter result      | the DMN file as text
    CLASS-METHODS write
      IMPORTING
        definitions   TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.

    DATA mv_xml  TYPE string.
    DATA mt_item TYPE zabaputil_cl_util_dmn_model=>ty_t_item_definition.

    METHODS line
      IMPORTING
        level TYPE i
        text  TYPE string.

    METHODS attribute
      IMPORTING
        name          TYPE string
        value         TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS xml_text
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The text of an attribute: a line break or a tab as a reference, a
    "! reader turns one written as such into a blank
    METHODS attribute_text
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS text_element
      IMPORTING
        level      TYPE i
        name       TYPE string
        value      TYPE string
        attributes TYPE string OPTIONAL.

    METHODS item_definitions
      IMPORTING
        level  TYPE i
        parent TYPE string.

    METHODS input_data
      IMPORTING
        input_data TYPE zabaputil_cl_util_dmn_model=>ty_s_input_data.

    METHODS decision
      IMPORTING
        decision TYPE zabaputil_cl_util_dmn_model=>ty_s_decision.

    METHODS decision_table
      IMPORTING
        table TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.

ENDCLASS.


CLASS zabaputil_cl_util_dmn_write IMPLEMENTATION.

  METHOD write.

    DATA lo_write TYPE REF TO zabaputil_cl_util_dmn_write.
    DATA temp19 TYPE string.
    DATA lv_namespace LIKE temp19.
    DATA ls_input_data LIKE LINE OF definitions-t_input_data.
    DATA ls_decision LIKE LINE OF definitions-t_decision.
    CREATE OBJECT lo_write TYPE zabaputil_cl_util_dmn_write.
    lo_write->mt_item = definitions-t_item_definition.

    CASE definitions-version.
      WHEN zabaputil_cl_util_dmn_model=>cs_version-v13.
        temp19 = zabaputil_cl_util_dmn_parse=>cs_namespace-v13.
      WHEN zabaputil_cl_util_dmn_model=>cs_version-v14.
        temp19 = zabaputil_cl_util_dmn_parse=>cs_namespace-v14.
      WHEN OTHERS.
        temp19 = zabaputil_cl_util_dmn_parse=>cs_namespace-v15.
    ENDCASE.
    lv_namespace = temp19.

    lo_write->line( level = 0
                    text  = `<?xml version="1.0" encoding="UTF-8"?>` ).
    lo_write->line( level = 0
                    text  = |<definitions xmlns="{ lv_namespace }"| &&
                            lo_write->attribute( name  = `id`
                                                 value = definitions-id ) &&
                            lo_write->attribute( name  = `name`
                                                 value = definitions-name ) &&
                            lo_write->attribute( name  = `namespace`
                                                 value = definitions-namespace ) &&
                            `>` ).

    lo_write->item_definitions( level  = 1
                                parent = `` ).
    LOOP AT definitions-t_input_data INTO ls_input_data.
      lo_write->input_data( ls_input_data ).
    ENDLOOP.
    LOOP AT definitions-t_decision INTO ls_decision.
      lo_write->decision( ls_decision ).
    ENDLOOP.

    lo_write->line( level = 0
                    text  = `</definitions>` ).
    result = lo_write->mv_xml.

  ENDMETHOD.

  METHOD line.

    mv_xml = mv_xml && repeat( val = ` `
                               occ = level * 2 ) && text && |\n|.

  ENDMETHOD.

  METHOD attribute.

    " name="value" with a blank in front; nothing for an empty value
    IF value IS INITIAL.
      RETURN.
    ENDIF.
    result = | { name }="{ attribute_text( value ) }"|.

  ENDMETHOD.

  METHOD attribute_text.

    result = replace( val  = xml_text( val )
                      sub  = `"`
                      with = `&quot;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = |\n|
                      with = `&#10;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = |\t|
                      with = `&#9;`
                      occ  = 0 ).

  ENDMETHOD.

  METHOD xml_text.

    " & first: the other replacements write one
    result = replace( val  = val
                      sub  = `&`
                      with = `&amp;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `<`
                      with = `&lt;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `>`
                      with = `&gt;`
                      occ  = 0 ).
    " a reader turns a carriage return written as such into a line feed
    result = replace( val  = result
                      sub  = |\r|
                      with = `&#13;`
                      occ  = 0 ).

  ENDMETHOD.

  METHOD text_element.

    " <name attributes><text>value</text></name>
    line( level = level
          text  = |<{ name }{ attributes }><text>{ xml_text( value ) }</text></{ name }>| ).

  ENDMETHOD.

  METHOD item_definitions.

    " the item definitions of the model for an empty parent, else the
    " components of the item definition (or component) with that path
    DATA temp20 TYPE string.
    DATA lv_element LIKE temp20.
    DATA ls_item LIKE LINE OF mt_item.
      DATA temp21 TYPE string.
      DATA temp22 TYPE string.
    IF parent IS INITIAL.
      temp20 = `itemDefinition`.
    ELSE.
      temp20 = `itemComponent`.
    ENDIF.
    lv_element = temp20.

    LOOP AT mt_item INTO ls_item WHERE parent = parent.
      IF ls_item-is_collection = abap_true.
        temp21 = `true`.
      ELSE.
        CLEAR temp21.
      ENDIF.
      line( level = level
            text  = |<{ lv_element }| &&
                    attribute( name  = `id`
                               value = ls_item-id ) &&
                    attribute( name  = `name`
                               value = ls_item-name ) &&
                    attribute( name  = `isCollection`
                               value = temp21 ) &&
                    `>` ).
      IF ls_item-type_ref IS NOT INITIAL.
        line( level = level + 1
              text  = |<typeRef>{ xml_text( ls_item-type_ref ) }</typeRef>| ).
      ENDIF.
      IF ls_item-allowed_values IS NOT INITIAL.
        text_element( level = level + 1
                      name  = `allowedValues`
                      value = ls_item-allowed_values ).
      ENDIF.
      IF parent IS INITIAL.
        temp22 = ls_item-name.
      ELSE.
        temp22 = |{ parent }.{ ls_item-name }|.
      ENDIF.
      item_definitions( level  = level + 1
                        parent = temp22 ).
      line( level = level
            text  = |</{ lv_element }>| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD input_data.

    line( level = 1
          text  = `<inputData` &&
                  attribute( name  = `id`
                             value = input_data-id ) &&
                  attribute( name  = `name`
                             value = input_data-name ) &&
                  `>` ).
    line( level = 2
          text  = `<variable` &&
                  attribute( name  = `name`
                             value = input_data-name ) &&
                  attribute( name  = `typeRef`
                             value = input_data-type_ref ) &&
                  `/>` ).
    line( level = 1
          text  = `</inputData>` ).

  ENDMETHOD.

  METHOD decision.
    DATA lv_id LIKE LINE OF decision-t_required_decision.

    line( level = 1
          text  = `<decision` &&
                  attribute( name  = `id`
                             value = decision-id ) &&
                  attribute( name  = `name`
                             value = decision-name ) &&
                  `>` ).
    line( level = 2
          text  = `<variable` &&
                  attribute( name  = `name`
                             value = decision-name ) &&
                  attribute( name  = `typeRef`
                             value = decision-type_ref ) &&
                  `/>` ).

    LOOP AT decision-t_required_decision INTO lv_id.
      line( level = 2
            text  = |<informationRequirement><requiredDecision| &&
                    attribute( name  = `href`
                               value = |#{ lv_id }| ) &&
                    |/></informationRequirement>| ).
    ENDLOOP.
    LOOP AT decision-t_required_input INTO lv_id.
      line( level = 2
            text  = |<informationRequirement><requiredInput| &&
                    attribute( name  = `href`
                               value = |#{ lv_id }| ) &&
                    |/></informationRequirement>| ).
    ENDLOOP.
    LOOP AT decision-t_required_knowledge INTO lv_id.
      line( level = 2
            text  = |<knowledgeRequirement><requiredKnowledge| &&
                    attribute( name  = `href`
                               value = |#{ lv_id }| ) &&
                    |/></knowledgeRequirement>| ).
    ENDLOOP.

    CASE decision-kind.
      WHEN zabaputil_cl_util_dmn_model=>cs_kind-none.
        " a decision without an expression
      WHEN zabaputil_cl_util_dmn_model=>cs_kind-literal.
        text_element( level = 2
                      name  = decision-kind
                      value = decision-text ).
      WHEN zabaputil_cl_util_dmn_model=>cs_kind-decision_table.
        decision_table( decision-decision_table ).
      WHEN OTHERS.
        " an expression the model holds by its name only
        line( level = 2
              text  = |<{ decision-kind }/>| ).
    ENDCASE.

    line( level = 1
          text  = `</decision>` ).

  ENDMETHOD.

  METHOD decision_table.
    DATA ls_input LIKE LINE OF table-t_input.
      DATA temp23 TYPE string.
    DATA ls_output LIKE LINE OF table-t_output.
      DATA lv_output TYPE string.
    DATA lv_annotation LIKE LINE OF table-t_annotation.
    DATA ls_rule LIKE LINE OF table-t_rule.
      DATA lv_entry LIKE LINE OF ls_rule-t_input_entry.

    line( level = 2
          text  = `<decisionTable` &&
                  attribute( name  = `id`
                             value = table-id ) &&
                  attribute( name  = `hitPolicy`
                             value = table-hit_policy ) &&
                  attribute( name  = `aggregation`
                             value = table-aggregation ) &&
                  attribute( name  = `outputLabel`
                             value = table-output_label ) &&
                  `>` ).

    LOOP AT table-t_input INTO ls_input.
      " the parser fills a missing label with the expression: not written back
      IF ls_input-label <> ls_input-expression.
        temp23 = ls_input-label.
      ELSE.
        CLEAR temp23.
      ENDIF.
      line( level = 3
            text  = `<input` &&
                    attribute( name  = `id`
                               value = ls_input-id ) &&
                    attribute( name  = `label`
                               value = temp23 ) &&
                    `>` ).
      text_element( level      = 4
                    name       = `inputExpression`
                    value      = ls_input-expression
                    attributes = attribute( name  = `typeRef`
                                            value = ls_input-type_ref ) ).
      IF ls_input-input_values IS NOT INITIAL.
        text_element( level = 4
                      name  = `inputValues`
                      value = ls_input-input_values ).
      ENDIF.
      line( level = 3
            text  = `</input>` ).
    ENDLOOP.

    LOOP AT table-t_output INTO ls_output.
      lv_output = `<output` &&
                        attribute( name  = `id`
                                   value = ls_output-id ) &&
                        attribute( name  = `name`
                                   value = ls_output-name ) &&
                        attribute( name  = `label`
                                   value = ls_output-label ) &&
                        attribute( name  = `typeRef`
                                   value = ls_output-type_ref ).
      IF ls_output-output_values IS INITIAL AND ls_output-default_output IS INITIAL.
        line( level = 3
              text  = lv_output && `/>` ).
        CONTINUE.
      ENDIF.
      line( level = 3
            text  = lv_output && `>` ).
      IF ls_output-output_values IS NOT INITIAL.
        text_element( level = 4
                      name  = `outputValues`
                      value = ls_output-output_values ).
      ENDIF.
      IF ls_output-default_output IS NOT INITIAL.
        text_element( level = 4
                      name  = `defaultOutputEntry`
                      value = ls_output-default_output ).
      ENDIF.
      line( level = 3
            text  = `</output>` ).
    ENDLOOP.

    LOOP AT table-t_annotation INTO lv_annotation.
      " the name is written even when empty: the column has to be there
      line( level = 3
            text  = |<annotation name="{ attribute_text( lv_annotation ) }"/>| ).
    ENDLOOP.

    LOOP AT table-t_rule INTO ls_rule.
      line( level = 3
            text  = `<rule` &&
                    attribute( name  = `id`
                               value = ls_rule-id ) &&
                    `>` ).
      LOOP AT ls_rule-t_input_entry INTO lv_entry.
        text_element( level = 4
                      name  = `inputEntry`
                      value = lv_entry ).
      ENDLOOP.
      LOOP AT ls_rule-t_output_entry INTO lv_entry.
        text_element( level = 4
                      name  = `outputEntry`
                      value = lv_entry ).
      ENDLOOP.
      LOOP AT ls_rule-t_annotation INTO lv_entry.
        text_element( level = 4
                      name  = `annotationEntry`
                      value = lv_entry ).
      ENDLOOP.
      line( level = 3
            text  = `</rule>` ).
    ENDLOOP.

    line( level = 2
          text  = `</decisionTable>` ).

  ENDMETHOD.

ENDCLASS.
