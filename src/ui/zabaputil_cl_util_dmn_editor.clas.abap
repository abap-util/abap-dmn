"! <p class="shorttext synchronized">dmn - editor for decision tables</p>
"! An abap2UI5 app that changes the decision tables of a DMN file: load a
"! file (or its XML as text), choose a decision table, change the cells of
"! its rules, add, remove and move rules, set the hit policy, evaluate the
"! decision with inputs typed in, download the file. It reads and writes
"! nothing in the system - the file comes from the browser and goes back
"! to it. What the model does not hold (the diagram, descriptions,
"! business knowledge models) is not in the file it writes; the app says
"! so for the file that is loaded.
CLASS zabaputil_cl_util_dmn_editor DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES z2ui5_if_app.

    "! A cell of a rule
    TYPES:
      BEGIN OF ty_s_cell,
        text TYPE string,
      END OF ty_s_cell.
    TYPES ty_t_cell TYPE STANDARD TABLE OF ty_s_cell WITH DEFAULT KEY.

    "! A rule of the decision table shown: one cell per column
    TYPES:
      BEGIN OF ty_s_row,
        "! the position of the rule, from 1
        rule         TYPE i,
        id           TYPE string,
        t_input      TYPE ty_t_cell,
        t_output     TYPE ty_t_cell,
        t_annotation TYPE ty_t_cell,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    "! A decision table to choose
    TYPES:
      BEGIN OF ty_s_option,
        key  TYPE string,
        text TYPE string,
      END OF ty_s_option.
    TYPES ty_t_option TYPE STANDARD TABLE OF ty_s_option WITH DEFAULT KEY.

    "! An input data and the FEEL literal the decision is tried with
    TYPES:
      BEGIN OF ty_s_test,
        name     TYPE string,
        type_ref TYPE string,
        value    TYPE string,
      END OF ty_s_test.
    TYPES ty_t_test TYPE STANDARD TABLE OF ty_s_test WITH DEFAULT KEY.

    "! A decision evaluated and the text of its value
    TYPES:
      BEGIN OF ty_s_result,
        name  TYPE string,
        value TYPE string,
      END OF ty_s_result.
    TYPES ty_t_result TYPE STANDARD TABLE OF ty_s_result WITH DEFAULT KEY.

    " bound data
    DATA t_decision   TYPE ty_t_option.
    DATA decision_key TYPE string.
    DATA hit_policy   TYPE string.
    DATA aggregation  TYPE string.
    DATA t_row        TYPE ty_t_row.
    DATA t_test       TYPE ty_t_test.
    DATA result       TYPE string.
    DATA t_result     TYPE ty_t_result.
    DATA t_message    TYPE zabaputil_cl_util_dmn_model=>ty_t_message.
    DATA note         TYPE string.
    DATA note_visible TYPE abap_bool.
    DATA upload       TYPE string.
    DATA upload_name  TYPE string.
    DATA source       TYPE string.

  PROTECTED SECTION.

    CONSTANTS:
      BEGIN OF cs_event,
        example      TYPE string VALUE `EXAMPLE`,
        upload       TYPE string VALUE `UPLOAD`,
        download     TYPE string VALUE `DOWNLOAD`,
        source       TYPE string VALUE `SOURCE`,
        source_apply TYPE string VALUE `SOURCE_APPLY`,
        decision     TYPE string VALUE `DECISION`,
        rule_add     TYPE string VALUE `RULE_ADD`,
        rule_delete  TYPE string VALUE `RULE_DELETE`,
        rule_up      TYPE string VALUE `RULE_UP`,
        rule_down    TYPE string VALUE `RULE_DOWN`,
        evaluate     TYPE string VALUE `EVALUATE`,
      END OF cs_event.

    "! a file larger than this is not read (the length of its data URL)
    CONSTANTS cv_upload_max TYPE i VALUE 7000000.

    DATA client       TYPE REF TO z2ui5_if_client.
    DATA ms_model     TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    DATA mv_file_name TYPE string.
    "! the index of the decision whose table is shown, 0 for none
    DATA mv_decision  TYPE i.

    METHODS view_display.

    METHODS view_rules
      IMPORTING
        parent TYPE REF TO z2ui5_cl_ui5_view_builder.

    METHODS view_test
      IMPORTING
        parent TYPE REF TO z2ui5_cl_ui5_view_builder.

    METHODS source_display.

    METHODS on_event.

    METHODS model_set
      IMPORTING
        xml TYPE string.

    METHODS table_show.

    METHODS table_keep.

    METHODS rule_move
      IMPORTING
        rule   TYPE i
        offset TYPE i.

    METHODS evaluate.

    METHODS download.

    METHODS cells
      IMPORTING
        t_text        TYPE string_table
        columns       TYPE i
      RETURNING
        VALUE(result) TYPE ty_t_cell.

    METHODS texts
      IMPORTING
        t_cell        TYPE ty_t_cell
      RETURNING
        VALUE(result) TYPE string_table.

    METHODS example
      RETURNING
        VALUE(result) TYPE string.

    METHODS model_init.

  PRIVATE SECTION.

ENDCLASS.


CLASS zabaputil_cl_util_dmn_editor IMPLEMENTATION.

  METHOD z2ui5_if_app~main.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.
      model_init( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA bar TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA body TYPE REF TO z2ui5_cl_ui5_view_builder.
    view = z2ui5_cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `xmlns:core`   v = `sap.ui.core`
            )->a( n = `xmlns:z2ui5`  v = `z2ui5.cc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    page = view->ele( `Page`
        )->a( n = `title`          v = `DMN Decision Table Editor`
        )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
        )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).

    bar = page->ele( `subHeader`
        )->ele( `OverflowToolbar` ).
    bar->tag( `Button`
        )->a( n = `text`  v = `Example`
        )->a( n = `icon`  v = `sap-icon://education`
        )->a( n = `press` v = client->_event( cs_event-example ) ).
    bar->tag( n = `FileUploader` ns = `z2ui5`
        )->a( n = `value`             v = client->_bind( upload )
        )->a( n = `path`              v = client->_bind( upload_name )
        )->a( n = `buttonText`        v = `Open file`
        )->a( n = `buttonOnly`        v = `true`
        )->a( n = `fileType`          v = `dmn,xml`
        )->a( n = `checkDirectUpload` v = `true`
        )->a( n = `upload`            v = client->_event( cs_event-upload ) ).
    bar->tag( `Button`
        )->a( n = `text`  v = `XML`
        )->a( n = `icon`  v = `sap-icon://source-code`
        )->a( n = `press` v = client->_event( cs_event-source ) ).
    bar->tag( `ToolbarSpacer` ).
    bar->tag( `Button`
        )->a( n = `text`  v = `Download`
        )->a( n = `icon`  v = `sap-icon://download`
        )->a( n = `type`  v = `Emphasized`
        )->a( n = `press` v = client->_event( cs_event-download ) ).

    body = page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin` ).

    body->tag( `MessageStrip`
        )->a( n = `text`     v = client->_bind( note )
        )->a( n = `visible`  v = client->_bind( note_visible )
        )->a( n = `type`     v = `Warning`
        )->a( n = `showIcon` v = `true`
        )->a( n = `class`    v = `sapUiSmallMarginBottom` ).

    view_rules( body ).
    view_test( body ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

  METHOD view_rules.

    DATA lv_index LIKE mv_decision.
    DATA ls_table TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    FIELD-SYMBOLS <temp21> LIKE LINE OF ms_model-t_decision.
    DATA temp22 LIKE sy-tabix.
    DATA table TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA bar TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA policy TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA collect TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA columns TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA cells TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA ls_input LIKE LINE OF ls_table-t_input.
      DATA lv_column TYPE i.
    DATA ls_output LIKE LINE OF ls_table-t_output.
      DATA temp46 TYPE string.
        FIELD-SYMBOLS <temp23> LIKE LINE OF ms_model-t_decision.
        DATA temp24 LIKE sy-tabix.
      DATA lv_output LIKE temp46.
    DATA lv_annotation LIKE LINE OF ls_table-t_annotation.
    DATA actions TYPE REF TO z2ui5_cl_ui5_view_builder.
    lv_index = mv_decision.
    IF lv_index = 0.
      parent->tag( `MessageStrip`
          )->a( n = `text`     v = `This model has no decision table.`
          )->a( n = `type`     v = `Information`
          )->a( n = `showIcon` v = `true` ).
      RETURN.
    ENDIF.
    temp22 = sy-tabix.
    READ TABLE ms_model-t_decision INDEX lv_index ASSIGNING <temp21>.
    sy-tabix = temp22.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_table = <temp21>-decision_table.

    table = parent->ele( `Table`
        )->a( n = `items`      v = |\{path: '{ client->_bind_path( t_row ) }', templateShareable: false\}|
        )->a( n = `noDataText` v = `No rules`
        )->a( n = `fixedLayout` v = `false` ).

    bar = table->ele( `headerToolbar`
        )->ele( `OverflowToolbar` ).
    bar->tag( `Label`
        )->a( n = `text`     v = `Decision`
        )->a( n = `labelFor` v = `decision` ).
    bar->ele( `Select`
        )->a( n = `id`          v = `decision`
        )->a( n = `items`       v = client->_bind( t_decision )
        )->a( n = `selectedKey` v = client->_bind( decision_key )
        )->a( n = `change`      v = client->_event( cs_event-decision )
        )->tag( n = `Item` ns = `core`
            )->a( n = `key`  v = `{KEY}`
            )->a( n = `text` v = `{TEXT}` ).
    bar->tag( `Label`
        )->a( n = `text`     v = `Hit policy`
        )->a( n = `labelFor` v = `hitPolicy` ).
    policy = bar->ele( `Select`
        )->a( n = `id`          v = `hitPolicy`
        )->a( n = `selectedKey` v = client->_bind( hit_policy ) ).
    policy->tag( n = `Item` ns = `core`
        )->a( n = `key`  v = `UNIQUE`
        )->a( n = `text` v = `Unique` ).
    policy->tag( n = `Item` ns = `core`
        )->a( n = `key`  v = `ANY`
        )->a( n = `text` v = `Any` ).
    policy->tag( n = `Item` ns = `core`
        )->a( n = `key`  v = `FIRST`
        )->a( n = `text` v = `First` ).
    policy->tag( n = `Item` ns = `core`
        )->a( n = `key`  v = `PRIORITY`
        )->a( n = `text` v = `Priority` ).
    policy->tag( n = `Item` ns = `core`
        )->a( n = `key`  v = `COLLECT`
        )->a( n = `text` v = `Collect` ).
    policy->tag( n = `Item` ns = `core`
        )->a( n = `key`  v = `RULE ORDER`
        )->a( n = `text` v = `Rule order` ).
    policy->tag( n = `Item` ns = `core`
        )->a( n = `key`  v = `OUTPUT ORDER`
        )->a( n = `text` v = `Output order` ).
    bar->tag( `Label`
        )->a( n = `text`     v = `Aggregation`
        )->a( n = `labelFor` v = `aggregation` ).
    collect = bar->ele( `Select`
        )->a( n = `id`          v = `aggregation`
        )->a( n = `selectedKey` v = client->_bind( aggregation ) ).
    collect->tag( n = `Item` ns = `core`
        )->a( n = `key`  v = ``
        )->a( n = `text` v = `(none)` ).
    collect->tag( n = `Item` ns = `core`
        )->a( n = `key`  v = `SUM`
        )->a( n = `text` v = `Sum` ).
    collect->tag( n = `Item` ns = `core`
        )->a( n = `key`  v = `MIN`
        )->a( n = `text` v = `Min` ).
    collect->tag( n = `Item` ns = `core`
        )->a( n = `key`  v = `MAX`
        )->a( n = `text` v = `Max` ).
    collect->tag( n = `Item` ns = `core`
        )->a( n = `key`  v = `COUNT`
        )->a( n = `text` v = `Count` ).
    bar->tag( `ToolbarSpacer` ).
    bar->tag( `Button`
        )->a( n = `text`  v = `Add rule`
        )->a( n = `icon`  v = `sap-icon://add`
        )->a( n = `press` v = client->_event( cs_event-rule_add ) ).

    columns = table->ele( `columns` ).
    cells = table->ele( `items`
        )->ele( `ColumnListItem`
            )->ele( `cells` ).

    columns->ele( `Column`
        )->a( n = `width` v = `3rem`
        )->tag( `Text`
            )->a( n = `text` v = `#` ).
    cells->tag( `Text`
        )->a( n = `text` v = `{RULE}` ).

    LOOP AT ls_table-t_input INTO ls_input.
      lv_column = sy-tabix - 1.
      columns->ele( `Column`
          )->tag( `Label`
              )->a( n = `text`   t = |When { ls_input-label }|
              )->a( n = `design` v = `Bold` ).
      cells->tag( `Input`
          )->a( n = `value` v = |\{T_INPUT/{ lv_column }/TEXT\}| ).
    ENDLOOP.

    LOOP AT ls_table-t_output INTO ls_output.
      lv_column = sy-tabix - 1.
      IF ls_output-label IS NOT INITIAL.
        temp46 = ls_output-label.
      ELSEIF ls_output-name IS NOT INITIAL.
        temp46 = ls_output-name.
      ELSE.
        temp24 = sy-tabix.
        READ TABLE ms_model-t_decision INDEX lv_index ASSIGNING <temp23>.
        sy-tabix = temp24.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        temp46 = <temp23>-name.
      ENDIF.
      lv_output = temp46.
      columns->ele( `Column`
          )->tag( `Label`
              )->a( n = `text`   t = |Then { lv_output }|
              )->a( n = `design` v = `Bold` ).
      cells->tag( `Input`
          )->a( n = `value` v = |\{T_OUTPUT/{ lv_column }/TEXT\}| ).
    ENDLOOP.

    LOOP AT ls_table-t_annotation INTO lv_annotation.
      lv_column = sy-tabix - 1.
      columns->ele( `Column`
          )->tag( `Label`
              )->a( n = `text` t = lv_annotation ).
      cells->tag( `Input`
          )->a( n = `value` v = |\{T_ANNOTATION/{ lv_column }/TEXT\}| ).
    ENDLOOP.

    columns->ele( `Column`
        )->a( n = `width`  v = `9rem`
        )->a( n = `hAlign` v = `End`
        )->tag( `Text`
            )->a( n = `text` v = `Rule` ).
    actions = cells->ele( `HBox`
        )->a( n = `justifyContent` v = `End` ).
    actions->tag( `Button`
        )->a( n = `icon`    v = `sap-icon://navigation-up-arrow`
        )->a( n = `type`    v = `Transparent`
        )->a( n = `tooltip` v = `Move the rule up`
        )->a( n = `press`   v = client->_event( val = cs_event-rule_up
                                              arg = `${RULE}` ) ).
    actions->tag( `Button`
        )->a( n = `icon`    v = `sap-icon://navigation-down-arrow`
        )->a( n = `type`    v = `Transparent`
        )->a( n = `tooltip` v = `Move the rule down`
        )->a( n = `press`   v = client->_event( val = cs_event-rule_down
                                              arg = `${RULE}` ) ).
    actions->tag( `Button`
        )->a( n = `icon`    v = `sap-icon://delete`
        )->a( n = `type`    v = `Transparent`
        )->a( n = `tooltip` v = `Delete the rule`
        )->a( n = `press`   v = client->_event( val = cs_event-rule_delete
                                              arg = `${RULE}` ) ).

  ENDMETHOD.

  METHOD view_test.

    DATA panel TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA inputs TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA bar TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA columns TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA cells TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA results TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA messages TYPE REF TO z2ui5_cl_ui5_view_builder.
    panel = parent->ele( `Panel`
        )->a( n = `headerText` v = `Try it`
        )->a( n = `class`      v = `sapUiSmallMarginTop` ).

    inputs = panel->ele( `Table`
        )->a( n = `items`      v = client->_bind( t_test )
        )->a( n = `noDataText` v = `The model has no input data` ).
    bar = inputs->ele( `headerToolbar`
        )->ele( `OverflowToolbar` ).
    bar->tag( `Title`
        )->a( n = `text`  v = `Inputs`
        )->a( n = `level` v = `H3` ).
    bar->tag( `ToolbarSpacer` ).
    bar->tag( `Button`
        )->a( n = `text`  v = `Evaluate`
        )->a( n = `icon`  v = `sap-icon://play`
        )->a( n = `press` v = client->_event( cs_event-evaluate ) ).
    columns = inputs->ele( `columns` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` v = `Input data` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` v = `Type` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` v = `Value (a FEEL literal: "Business", 1500, true)` ).
    cells = inputs->ele( `items`
        )->ele( `ColumnListItem`
            )->ele( `cells` ).
    cells->tag( `Text`
        )->a( n = `text` v = `{NAME}` ).
    cells->tag( `Text`
        )->a( n = `text` v = `{TYPE_REF}` ).
    cells->tag( `Input`
        )->a( n = `value`   v = `{VALUE}`
        )->a( n = `tooltip` v = `Value of {NAME}` ).

    results = panel->ele( `Table`
        )->a( n = `items`      v = client->_bind( t_result )
        )->a( n = `noDataText` v = `Not evaluated yet`
        )->a( n = `class`      v = `sapUiSmallMarginTop` ).
    bar = results->ele( `headerToolbar`
        )->ele( `OverflowToolbar` ).
    bar->tag( `Title`
        )->a( n = `text`  v = `Result`
        )->a( n = `level` v = `H3` ).
    bar->tag( `ObjectStatus`
        )->a( n = `text`  v = client->_bind( result )
        )->a( n = `state` v = `Information` ).
    columns = results->ele( `columns` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` v = `Decision` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` v = `Value` ).
    cells = results->ele( `items`
        )->ele( `ColumnListItem`
            )->ele( `cells` ).
    cells->tag( `Text`
        )->a( n = `text` v = `{NAME}` ).
    cells->tag( `Text`
        )->a( n = `text` v = `{VALUE}` ).

    messages = panel->ele( `Table`
        )->a( n = `items`      v = client->_bind( t_message )
        )->a( n = `noDataText` v = `No messages`
        )->a( n = `class`      v = `sapUiSmallMarginTop` ).
    bar = messages->ele( `headerToolbar`
        )->ele( `OverflowToolbar` ).
    bar->tag( `Title`
        )->a( n = `text`  v = `Messages`
        )->a( n = `level` v = `H3` ).
    columns = messages->ele( `columns` ).
    columns->ele( `Column`
        )->a( n = `width` v = `10rem`
        )->tag( `Text`
            )->a( n = `text` v = `Code` ).
    columns->ele( `Column`
        )->a( n = `width` v = `12rem`
        )->tag( `Text`
            )->a( n = `text` v = `Element` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text` v = `Text` ).
    cells = messages->ele( `items`
        )->ele( `ColumnListItem`
            )->ele( `cells` ).
    cells->tag( `Text`
        )->a( n = `text` v = `{CODE}` ).
    cells->tag( `Text`
        )->a( n = `text` v = `{ELEMENT}` ).
    cells->tag( `Text`
        )->a( n = `text` v = `{TEXT}` ).

  ENDMETHOD.

  METHOD source_display.

    DATA popup TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA dialog TYPE REF TO z2ui5_cl_ui5_view_builder.
    popup = z2ui5_cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core` ).

    dialog = popup->ele( `Dialog`
        )->a( n = `title`        v = `The model as XML`
        )->a( n = `contentWidth` v = `60rem` ).
    dialog->tag( `TextArea`
        )->a( n = `value`   v = client->_bind( source )
        )->a( n = `width`   v = `100%`
        )->a( n = `rows`    v = `24`
        )->a( n = `tooltip` v = `The DMN XML of the model` ).
    dialog->ele( `beginButton`
        )->tag( `Button`
            )->a( n = `text`  v = `Load this XML`
            )->a( n = `type`  v = `Emphasized`
            )->a( n = `press` v = client->_event( cs_event-source_apply ) ).
    dialog->ele( `endButton`
        )->tag( `Button`
            )->a( n = `text`  v = `Close`
            )->a( n = `press` v = client->follow_up_action( z2ui5_if_client=>cs_event-popup_close ) ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD on_event.
            DATA lv_xml TYPE string.
            DATA lv_index LIKE mv_decision.
            FIELD-SYMBOLS <ls_table> TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
            FIELD-SYMBOLS <temp25> LIKE LINE OF ms_model-t_decision.
            DATA temp26 LIKE sy-tabix.
            DATA temp47 TYPE zabaputil_cl_util_dmn_model=>ty_s_rule.
            DATA ls_rule LIKE temp47.
            DATA lv_number TYPE i.
              DATA temp27 LIKE sy-subrc.
              DATA temp28 LIKE sy-subrc.
              DATA temp29 LIKE sy-tabix.
            DATA temp48 TYPE i.
            DATA lv_rule LIKE temp48.
            FIELD-SYMBOLS <temp49> LIKE LINE OF ms_model-t_decision.
            DATA temp50 LIKE sy-tabix.
            DATA temp51 TYPE i.
            DATA temp52 TYPE i.
        DATA lx_error TYPE REF TO zabaputil_cx_util_dmn_error.

    TRY.
        CASE client->get_event( ).

          WHEN cs_event-example.
            mv_file_name = `discount.dmn`.
            model_set( example( ) ).
            " another model: other columns
            view_display( ).

          WHEN cs_event-upload.
            IF strlen( upload ) > cv_upload_max.
              CLEAR upload.
              client->message_box_display( text = `The file is too large - choose one of at most 5 MB.`
                                           type = `error` ).
              RETURN.
            ENDIF.
            lv_xml = zabaputil_cl_util_dmn_context=>conv_get_string_by_xstring(
                               zabaputil_cl_util_dmn_context=>conv_get_xstring_by_data_uri( upload ) ).
            CLEAR upload.
            model_set( lv_xml ).
            IF upload_name IS NOT INITIAL.
              mv_file_name = upload_name.
            ENDIF.
            " another model: other columns
            view_display( ).

          WHEN cs_event-download.
            table_keep( ).
            download( ).

          WHEN cs_event-source.
            table_keep( ).
            source = zabaputil_cl_util_dmn_write=>write( ms_model ).
            source_display( ).

          WHEN cs_event-source_apply.
            model_set( source ).
            " another model: other columns; the dialog goes with the view
            view_display( ).

          WHEN cs_event-decision.
            " the key is the new one already: the rules on the screen are
            " those of the decision shown so far
            table_keep( ).
            table_show( ).
            " another decision table: other columns
            view_display( ).

          WHEN cs_event-rule_add.
            table_keep( ).
            lv_index = mv_decision.
            IF lv_index = 0.
              RETURN.
            ENDIF.
            temp26 = sy-tabix.
            READ TABLE ms_model-t_decision INDEX lv_index ASSIGNING <temp25>.
            sy-tabix = temp26.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            ASSIGN <temp25>-decision_table TO <ls_table>.
            " a rule that matches everything, its outputs still to fill
            CLEAR temp47.
            ls_rule = temp47.
            lv_number = lines( <ls_table>-t_rule ) + 1.
            ls_rule-id = |rule_{ lv_number }|.
            DO.
              temp28 = sy-subrc.
              temp29 = sy-tabix.
              READ TABLE <ls_table>-t_rule WITH KEY id = ls_rule-id TRANSPORTING NO FIELDS.
              temp27 = sy-subrc.
              sy-subrc = temp28.
              sy-tabix = temp29.
              IF temp27 = 0.
              ELSE.
                EXIT.
              ENDIF.
              lv_number = lv_number + 1.
              ls_rule-id = |rule_{ lv_number }|.
            ENDDO.
            DO lines( <ls_table>-t_input ) TIMES.
              INSERT `-` INTO TABLE ls_rule-t_input_entry.
            ENDDO.
            DO lines( <ls_table>-t_output ) TIMES.
              INSERT `` INTO TABLE ls_rule-t_output_entry.
            ENDDO.
            DO lines( <ls_table>-t_annotation ) TIMES.
              INSERT `` INTO TABLE ls_rule-t_annotation.
            ENDDO.
            INSERT ls_rule INTO TABLE <ls_table>-t_rule.
            table_show( ).

          WHEN cs_event-rule_delete.
            table_keep( ).
            lv_index = mv_decision.
            temp48 = client->get_event_arg( ).
            lv_rule = temp48.
            IF lv_index = 0 OR lv_rule < 1.
              RETURN.
            ENDIF.
            temp50 = sy-tabix.
            READ TABLE ms_model-t_decision INDEX lv_index ASSIGNING <temp49>.
            sy-tabix = temp50.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            DELETE <temp49>-decision_table-t_rule INDEX lv_rule.
            table_show( ).

          WHEN cs_event-rule_up.
            temp51 = client->get_event_arg( ).
            rule_move( rule   = temp51
                       offset = -1 ).

          WHEN cs_event-rule_down.
            temp52 = client->get_event_arg( ).
            rule_move( rule   = temp52
                       offset = 1 ).

          WHEN cs_event-evaluate.
            table_keep( ).
            evaluate( ).

        ENDCASE.

      CATCH zabaputil_cx_util_dmn_error INTO lx_error.
        CLEAR upload.
        client->message_box_display( text = lx_error->get_text( )
                                     type = `error` ).
    ENDTRY.

  ENDMETHOD.

  METHOD model_set.

    DATA lt_lost TYPE string_table.

    " raises for a text that is no DMN model: the model shown stays
    DATA ls_model TYPE zabaputil_cl_util_dmn_model=>ty_s_definitions.
    DATA ls_decision LIKE LINE OF ms_model-t_decision.
      DATA temp53 TYPE zabaputil_cl_util_dmn_editor=>ty_s_option.
      FIELD-SYMBOLS <temp54> LIKE LINE OF t_decision.
      DATA temp55 LIKE sy-tabix.
    DATA ls_input_data LIKE LINE OF ms_model-t_input_data.
      DATA temp56 TYPE zabaputil_cl_util_dmn_editor=>ty_s_test.
    DATA lv_skipped LIKE LINE OF ms_model-t_skipped.
      DATA temp57 LIKE sy-subrc.
      DATA temp58 LIKE LINE OF lt_lost.
    DATA temp1 TYPE xsdboolean.
    DATA temp59 TYPE string.
    ls_model = zabaputil_cl_util_dmn_parse=>parse( xml ).
    ms_model = ls_model.

    CLEAR: t_decision, decision_key, t_test, result, t_result, t_message.
    LOOP AT ms_model-t_decision INTO ls_decision
         WHERE kind = zabaputil_cl_util_dmn_model=>cs_kind-decision_table.
      CLEAR temp53.
      temp53-key = |{ sy-tabix }|.
      temp53-text = ls_decision-name.
      INSERT temp53 INTO TABLE t_decision.
    ENDLOOP.
    IF t_decision IS NOT INITIAL.
      temp55 = sy-tabix.
      READ TABLE t_decision INDEX 1 ASSIGNING <temp54>.
      sy-tabix = temp55.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      decision_key = <temp54>-key.
    ENDIF.
    LOOP AT ms_model-t_input_data INTO ls_input_data.
      CLEAR temp56.
      temp56-name = ls_input_data-name.
      temp56-type_ref = ls_input_data-type_ref.
      INSERT temp56 INTO TABLE t_test.
    ENDLOOP.

    " what the file holds and the model does not: lost on download
    IF xml CS `DMNDI`.
      INSERT `the diagram` INTO TABLE lt_lost.
    ENDIF.
    IF xml CS `description>`.
      INSERT `descriptions` INTO TABLE lt_lost.
    ENDIF.
    IF xml CS `extensionElements`.
      INSERT `extension elements` INTO TABLE lt_lost.
    ENDIF.
    LOOP AT ms_model-t_skipped INTO lv_skipped.
      READ TABLE lt_lost WITH KEY table_line = lv_skipped TRANSPORTING NO FIELDS.
      temp57 = sy-subrc.
      IF NOT temp57 = 0.
        INSERT lv_skipped INTO TABLE lt_lost.
      ENDIF.
    ENDLOOP.
    LOOP AT ms_model-t_decision INTO ls_decision
         WHERE kind <> zabaputil_cl_util_dmn_model=>cs_kind-decision_table
           AND kind <> zabaputil_cl_util_dmn_model=>cs_kind-literal
           AND kind <> zabaputil_cl_util_dmn_model=>cs_kind-none.
      temp58 = |the { ls_decision-kind } of { ls_decision-name }|.
      INSERT temp58 INTO TABLE lt_lost.
    ENDLOOP.
    temp1 = boolc( lt_lost IS NOT INITIAL ).
    note_visible = temp1.
    IF lt_lost IS NOT INITIAL.
      temp59 = |This file holds what the editor does not keep - a download is without: | &&
concat_lines_of( table = lt_lost
sep = `, ` ) && `.`.
    ELSE.
      CLEAR temp59.
    ENDIF.
    note = temp59.

    table_show( ).

  ENDMETHOD.

  METHOD table_show.
    DATA ls_table TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    FIELD-SYMBOLS <temp30> LIKE LINE OF ms_model-t_decision.
    DATA temp31 LIKE sy-tabix.
    DATA ls_rule LIKE LINE OF ls_table-t_rule.
      DATA temp60 TYPE zabaputil_cl_util_dmn_editor=>ty_s_row.

    " the decision chosen becomes the one shown; a result is that of other rules
    CLEAR: t_row, hit_policy, aggregation, mv_decision, result, t_result, t_message.
    IF decision_key IS INITIAL OR decision_key CN `0123456789`.
      RETURN.
    ENDIF.
    mv_decision = decision_key.
    IF mv_decision > lines( ms_model-t_decision ).
      mv_decision = 0.
      RETURN.
    ENDIF.
    temp31 = sy-tabix.
    READ TABLE ms_model-t_decision INDEX mv_decision ASSIGNING <temp30>.
    sy-tabix = temp31.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_table = <temp30>-decision_table.

    hit_policy  = ls_table-hit_policy.
    aggregation = ls_table-aggregation.
    LOOP AT ls_table-t_rule INTO ls_rule.
      CLEAR temp60.
      temp60-rule = sy-tabix.
      temp60-id = ls_rule-id.
      temp60-t_input = cells( t_text = ls_rule-t_input_entry columns = lines( ls_table-t_input ) ).
      temp60-t_output = cells( t_text = ls_rule-t_output_entry columns = lines( ls_table-t_output ) ).
      temp60-t_annotation = cells( t_text = ls_rule-t_annotation columns = lines( ls_table-t_annotation ) ).
      INSERT temp60 INTO TABLE t_row.
    ENDLOOP.

  ENDMETHOD.

  METHOD table_keep.

    " what the user changed on the screen, into the model
    DATA lv_index LIKE mv_decision.
    FIELD-SYMBOLS <ls_table> TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    FIELD-SYMBOLS <temp32> LIKE LINE OF ms_model-t_decision.
    DATA temp33 LIKE sy-tabix.
    DATA temp61 TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table-aggregation.
    DATA ls_row LIKE LINE OF t_row.
      DATA temp62 TYPE zabaputil_cl_util_dmn_model=>ty_s_rule.
    lv_index = mv_decision.
    IF lv_index = 0.
      RETURN.
    ENDIF.
    temp33 = sy-tabix.
    READ TABLE ms_model-t_decision INDEX lv_index ASSIGNING <temp32>.
    sy-tabix = temp33.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ASSIGN <temp32>-decision_table TO <ls_table>.

    <ls_table>-hit_policy  = hit_policy.
    IF hit_policy = zabaputil_cl_util_dmn_model=>cs_hit_policy-collect.
      temp61 = aggregation.
    ELSE.
      CLEAR temp61.
    ENDIF.
    <ls_table>-aggregation = temp61.
    CLEAR <ls_table>-t_rule.
    LOOP AT t_row INTO ls_row.
      CLEAR temp62.
      temp62-id = ls_row-id.
      temp62-t_input_entry = texts( ls_row-t_input ).
      temp62-t_output_entry = texts( ls_row-t_output ).
      temp62-t_annotation = texts( ls_row-t_annotation ).
      INSERT temp62 INTO TABLE <ls_table>-t_rule.
    ENDLOOP.

  ENDMETHOD.

  METHOD rule_move.
    DATA lv_index LIKE mv_decision.
    FIELD-SYMBOLS <ls_table> TYPE zabaputil_cl_util_dmn_model=>ty_s_decision_table.
    FIELD-SYMBOLS <temp34> LIKE LINE OF ms_model-t_decision.
    DATA temp35 LIKE sy-tabix.
    DATA lv_target TYPE i.
    DATA ls_rule TYPE zabaputil_cl_util_dmn_model=>ty_s_rule.
    FIELD-SYMBOLS <temp36> LIKE LINE OF <ls_table>-t_rule.
    DATA temp37 LIKE sy-tabix.

    table_keep( ).
    lv_index = mv_decision.
    IF lv_index = 0.
      RETURN.
    ENDIF.
    temp35 = sy-tabix.
    READ TABLE ms_model-t_decision INDEX lv_index ASSIGNING <temp34>.
    sy-tabix = temp35.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ASSIGN <temp34>-decision_table TO <ls_table>.

    lv_target = rule + offset.
    IF rule < 1 OR rule > lines( <ls_table>-t_rule )
       OR lv_target < 1 OR lv_target > lines( <ls_table>-t_rule ).
      RETURN.
    ENDIF.
    temp37 = sy-tabix.
    READ TABLE <ls_table>-t_rule INDEX rule ASSIGNING <temp36>.
    sy-tabix = temp37.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_rule = <temp36>.
    DELETE <ls_table>-t_rule INDEX rule.
    INSERT ls_rule INTO <ls_table>-t_rule INDEX lv_target.
    table_show( ).

  ENDMETHOD.

  METHOD evaluate.

    DATA lt_pair TYPE zabaputil_cl_util_dmn=>ty_t_pair.
    DATA lv_index LIKE mv_decision.
    DATA lo_dmn TYPE REF TO zabaputil_cl_util_dmn.
    DATA ls_test LIKE LINE OF t_test.
      DATA temp63 TYPE zabaputil_cl_util_dmn=>ty_s_pair.
    DATA ls_decision TYPE zabaputil_cl_util_dmn_model=>ty_s_decision.
    FIELD-SYMBOLS <temp38> LIKE LINE OF ms_model-t_decision.
    DATA temp39 LIKE sy-tabix.
    DATA temp64 TYPE string.
    DATA ls_result TYPE zabaputil_cl_util_dmn=>ty_s_result.
    DATA temp65 TYPE string.
    DATA ls_value LIKE LINE OF ls_result-t_decision.
      DATA temp66 TYPE zabaputil_cl_util_dmn_editor=>ty_s_result.
      DATA temp40 TYPE zabaputil_cl_util_dmn_editor=>ty_s_result-value.

    CLEAR: result, t_result, t_message.
    lv_index = mv_decision.
    IF lv_index = 0.
      RETURN.
    ENDIF.

    " the model as it would be downloaded: what is evaluated is what is saved
    lo_dmn = zabaputil_cl_util_dmn=>load( zabaputil_cl_util_dmn_write=>write( ms_model ) ).
    LOOP AT t_test INTO ls_test WHERE value IS NOT INITIAL.
      CLEAR temp63.
      temp63-name = ls_test-name.
      temp63-value = ls_test-value.
      INSERT temp63 INTO TABLE lt_pair.
    ENDLOOP.
    temp39 = sy-tabix.
    READ TABLE ms_model-t_decision INDEX lv_index ASSIGNING <temp38>.
    sy-tabix = temp39.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_decision = <temp38>.
    IF ls_decision-id IS NOT INITIAL.
      temp64 = ls_decision-id.
    ELSE.
      temp64 = ls_decision-name.
    ENDIF.
    ls_result = lo_dmn->evaluate_pairs(
                          decision = temp64
                          t_pair   = lt_pair ).

    IF ls_result-value IS BOUND.
      temp65 = ls_result-value->to_string( ).
    ELSE.
      temp65 = `null`.
    ENDIF.
    result = temp65.
    LOOP AT ls_result-t_decision INTO ls_value.
      CLEAR temp66.
      temp66-name = ls_value-name.
      IF ls_value-value IS BOUND.
        temp40 = ls_value-value->to_string( ).
      ELSE.
        temp40 = `null`.
      ENDIF.
      temp66-value = temp40.
      INSERT temp66 INTO TABLE t_result.
    ENDLOOP.
    t_message = ls_result-t_message.

  ENDMETHOD.

  METHOD download.

    DATA lv_base64 TYPE string.
    DATA temp67 TYPE string_table.
    DATA temp41 LIKE LINE OF temp67.
    lv_base64 = zabaputil_cl_util_dmn_context=>conv_encode_x_base64(
                          zabaputil_cl_util_dmn_context=>conv_get_xstring_by_string(
                              zabaputil_cl_util_dmn_write=>write( ms_model ) ) ).

    CLEAR temp67.
    temp41 = |data:application/xml;base64,{ lv_base64 }|.
    INSERT temp41 INTO TABLE temp67.
    INSERT mv_file_name INTO TABLE temp67.
    client->follow_up_action( val   = z2ui5_if_client=>cs_event-download_b64_file
                              t_arg = temp67 ).

  ENDMETHOD.

  METHOD cells.

    " one cell per column: a rule with fewer entries gets empty ones
    DATA lv_text LIKE LINE OF t_text.
      DATA temp69 TYPE zabaputil_cl_util_dmn_editor=>ty_s_cell.
      DATA temp70 TYPE zabaputil_cl_util_dmn_editor=>ty_s_cell.
    LOOP AT t_text INTO lv_text.
      IF sy-tabix > columns.
        EXIT.
      ENDIF.
      CLEAR temp69.
      temp69-text = lv_text.
      INSERT temp69 INTO TABLE result.
    ENDLOOP.
    WHILE lines( result ) < columns.
      CLEAR temp70.
      INSERT temp70 INTO TABLE result.
    ENDWHILE.

  ENDMETHOD.

  METHOD texts.

    DATA ls_cell LIKE LINE OF t_cell.
    LOOP AT t_cell INTO ls_cell.
      INSERT ls_cell-text INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD example.

    result =
      |<?xml version="1.0" encoding="UTF-8"?>\n| &&
      |<definitions xmlns="https://www.omg.org/spec/DMN/20230324/MODEL/" id="d_discount" name="Discount"| &&
      | namespace="https://example.com/dmn/discount">\n| &&
      |  <inputData id="i_customer" name="Customer"><variable name="Customer" typeRef="string"/></inputData>\n| &&
      |  <inputData id="i_amount" name="Order Amount"><variable name="Order Amount" typeRef="number"/></inputData>\n| &&
      |  <decision id="d_disc" name="Discount">\n| &&
      |    <variable name="Discount" typeRef="number"/>\n| &&
      |    <informationRequirement><requiredInput href="#i_customer"/></informationRequirement>\n| &&
      |    <informationRequirement><requiredInput href="#i_amount"/></informationRequirement>\n| &&
      |    <decisionTable id="dt_disc" hitPolicy="UNIQUE">\n| &&
      |      <input id="in1" label="Customer"><inputExpression typeRef="string"><text>Customer</text>| &&
      |</inputExpression></input>\n| &&
      |      <input id="in2" label="Order Amount"><inputExpression typeRef="number"><text>Order Amount</text>| &&
      |</inputExpression></input>\n| &&
      |      <output id="out1" name="Discount" typeRef="number"/>\n| &&
      |      <annotation name="Why"/>\n| &&
      |      <rule id="r1"><inputEntry><text>"Business"</text></inputEntry><inputEntry><text>&gt;= 1000</text>| &&
      |</inputEntry><outputEntry><text>0.10</text></outputEntry><annotationEntry><text>large orders</text>| &&
      |</annotationEntry></rule>\n| &&
      |      <rule id="r2"><inputEntry><text>"Business"</text></inputEntry><inputEntry><text>&lt; 1000</text>| &&
      |</inputEntry><outputEntry><text>0.05</text></outputEntry><annotationEntry><text></text>| &&
      |</annotationEntry></rule>\n| &&
      |      <rule id="r3"><inputEntry><text>"Private"</text></inputEntry><inputEntry><text>-</text>| &&
      |</inputEntry><outputEntry><text>0</text></outputEntry><annotationEntry><text>no discount</text>| &&
      |</annotationEntry></rule>\n| &&
      |    </decisionTable>\n| &&
      |  </decision>\n| &&
      |  <decision id="d_price" name="Net Factor">\n| &&
      |    <variable name="Net Factor" typeRef="number"/>\n| &&
      |    <informationRequirement><requiredDecision href="#d_disc"/></informationRequirement>\n| &&
      |    <literalExpression><text>1 - Discount</text></literalExpression>\n| &&
      |  </decision>\n| &&
      |</definitions>\n|.

  ENDMETHOD.

  METHOD model_init.
    DATA temp71 TYPE zabaputil_cl_util_dmn_editor=>ty_t_test.
    DATA temp72 LIKE LINE OF temp71.

    mv_file_name = `discount.dmn`.
    model_set( example( ) ).
    CLEAR temp71.
    temp72-name = `Customer`.
    temp72-type_ref = `string`.
    temp72-value = `"Business"`.
    INSERT temp72 INTO TABLE temp71.
    temp72-name = `Order Amount`.
    temp72-type_ref = `number`.
    temp72-value = `1500`.
    INSERT temp72 INTO TABLE temp71.
    t_test = temp71.

  ENDMETHOD.

ENDCLASS.
