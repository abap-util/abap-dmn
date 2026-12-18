"! <p class="shorttext synchronized">dmn - ABAP data and FEEL values</p>
"! ABAP data into a FEEL value and back. A number type becomes a number,
"! a character type a string, a boolean (abap_bool and its kin) a boolean,
"! a date a date, a structure a context, a table a list - and the other
"! way round. What type a data object has is asked of the context class.
"!
"! ABAP names are upper case and hold no blanks, FEEL names may: a
"! component matches a name of the model when both are the same apart
"! from case, blanks, underscores and hyphens (ORDER_AMOUNT is Order
"! Amount). A component no name matches is named in lower case.
CLASS zabaputil_cl_util_dmn_data DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! ABAP data as a FEEL value. A reference is followed; an object
    "! reference, a time and bytes have no FEEL value here yet and give
    "! null. An initial date is null.
    "! @parameter data   | the ABAP data
    "! @parameter t_name | the names of the model a component may match
    "! @parameter result | the value
    CLASS-METHODS from_abap
      IMPORTING
        data          TYPE any
        t_name        TYPE string_table OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    "! A FEEL value written into ABAP data. Null clears it; a value that
    "! does not fit (a string into a number) clears it as well. A context
    "! fills the components of a structure whose names match its entries,
    "! a list the lines of a table.
    "! @parameter value | the value
    "! @parameter data  | the ABAP data
    CLASS-METHODS to_abap
      IMPORTING
        value TYPE REF TO zabaputil_cl_util_dmn_value
      CHANGING
        data  TYPE any.

    "! A name as it is compared: upper case, without blanks, underscores
    "! and hyphens
    "! @parameter name   | the name
    "! @parameter result | the name compared, e.g. ORDERAMOUNT
    CLASS-METHODS normalize
      IMPORTING
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.

    CLASS-METHODS name_of
      IMPORTING
        component     TYPE string
        t_name        TYPE string_table
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS zabaputil_cl_util_dmn_data IMPLEMENTATION.

  METHOD normalize.

    result = to_upper( name ).
    result = replace( val  = result
                      sub  = ` `
                      with = ``
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `_`
                      with = ``
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `-`
                      with = ``
                      occ  = 0 ).

  ENDMETHOD.

  METHOD name_of.

    DATA(lv_component) = normalize( component ).
    LOOP AT t_name INTO DATA(lv_name).
      IF normalize( lv_name ) = lv_component.
        result = lv_name.
        RETURN.
      ENDIF.
    ENDLOOP.
    result = to_lower( component ).

  ENDMETHOD.

  METHOD from_abap.

    DATA lt_item  TYPE zabaputil_cl_util_dmn_value=>ty_t_value.
    DATA lt_entry TYPE zabaputil_cl_util_dmn_value=>ty_t_entry.

    FIELD-SYMBOLS <table>     TYPE ANY TABLE.
    FIELD-SYMBOLS <component> TYPE any.

    DATA(lv_kind) = zabaputil_cl_util_dmn_context=>rtti_get_type_kind( data ).

    CASE lv_kind.

      WHEN `u` OR `v`.
        " a structure: a context
        LOOP AT zabaputil_cl_util_dmn_context=>rtti_get_t_attri_by_any( data ) INTO DATA(ls_component).
          ASSIGN COMPONENT ls_component-name OF STRUCTURE data TO <component>.
          IF sy-subrc <> 0.
            CONTINUE.
          ENDIF.
          INSERT VALUE #( name  = name_of( component = ls_component-name
                                           t_name    = t_name )
                          value = from_abap( data   = <component>
                                             t_name = t_name ) ) INTO TABLE lt_entry.
        ENDLOOP.
        result = zabaputil_cl_util_dmn_value=>context( lt_entry ).

      WHEN `h`.
        " a table: a list
        ASSIGN data TO <table>.
        LOOP AT <table> ASSIGNING FIELD-SYMBOL(<line>).
          INSERT from_abap( data   = <line>
                            t_name = t_name ) INTO TABLE lt_item.
        ENDLOOP.
        result = zabaputil_cl_util_dmn_value=>list( lt_item ).

      WHEN `l`.
        " a data reference: what it points to
        FIELD-SYMBOLS <reference> TYPE REF TO data.
        ASSIGN data TO <reference>.
        IF <reference> IS BOUND.
          ASSIGN <reference>->* TO FIELD-SYMBOL(<target>).
          result = from_abap( data   = <target>
                              t_name = t_name ).
        ELSE.
          result = zabaputil_cl_util_dmn_value=>null( ).
        ENDIF.

      WHEN `D`.
        IF data IS INITIAL.
          result = zabaputil_cl_util_dmn_value=>null( ).
        ELSE.
          result = zabaputil_cl_util_dmn_value=>date( data ).
        ENDIF.

      WHEN `I` OR `P` OR `F` OR `a` OR `e` OR `8` OR `b` OR `s`.
        result = zabaputil_cl_util_dmn_value=>number( CONV decfloat34( data ) ).

      WHEN `C` OR `g` OR `N`.
        IF zabaputil_cl_util_dmn_context=>rtti_check_boolean( data ) = abap_true.
          " data is generic: no xsdbool( ) over it, the downport cannot type that
          IF data IS INITIAL.
            result = zabaputil_cl_util_dmn_value=>boolean( abap_false ).
          ELSE.
            result = zabaputil_cl_util_dmn_value=>boolean( abap_true ).
          ENDIF.
        ELSE.
          result = zabaputil_cl_util_dmn_value=>string( CONV string( data ) ).
        ENDIF.

      WHEN OTHERS.
        result = zabaputil_cl_util_dmn_value=>null( ).

    ENDCASE.

  ENDMETHOD.

  METHOD to_abap.

    FIELD-SYMBOLS <table>     TYPE ANY TABLE.
    FIELD-SYMBOLS <component> TYPE any.
    FIELD-SYMBOLS <line>      TYPE any.

    CLEAR data.
    IF value IS NOT BOUND OR value->is_null( ) = abap_true.
      RETURN.
    ENDIF.

    DATA(lv_kind) = zabaputil_cl_util_dmn_context=>rtti_get_type_kind( data ).

    TRY.
        CASE value->kind.

          WHEN zabaputil_cl_util_dmn_value=>cs_kind-context.
            IF lv_kind <> `u` AND lv_kind <> `v`.
              RETURN.
            ENDIF.
            LOOP AT zabaputil_cl_util_dmn_context=>rtti_get_t_attri_by_any( data ) INTO DATA(ls_component).
              ASSIGN COMPONENT ls_component-name OF STRUCTURE data TO <component>.
              IF sy-subrc <> 0.
                CONTINUE.
              ENDIF.
              DATA(lv_component) = normalize( ls_component-name ).
              LOOP AT value->t_entry INTO DATA(ls_entry).
                IF normalize( ls_entry-name ) = lv_component.
                  to_abap( EXPORTING value = ls_entry-value
                           CHANGING  data  = <component> ).
                  EXIT.
                ENDIF.
              ENDLOOP.
            ENDLOOP.

          WHEN zabaputil_cl_util_dmn_value=>cs_kind-list.
            IF lv_kind <> `h`.
              RETURN.
            ENDIF.
            ASSIGN data TO <table>.
            LOOP AT value->t_item INTO DATA(lo_item).
              INSERT INITIAL LINE INTO TABLE <table> ASSIGNING <line>.
              to_abap( EXPORTING value = lo_item
                       CHANGING  data  = <line> ).
            ENDLOOP.

          WHEN zabaputil_cl_util_dmn_value=>cs_kind-number.
            IF lv_kind = `C` OR lv_kind = `g`.
              data = zabaputil_cl_util_dmn_value=>format_number( value->value_number ).
            ELSE.
              data = value->value_number.
            ENDIF.

          WHEN zabaputil_cl_util_dmn_value=>cs_kind-string.
            data = value->value_string.

          WHEN zabaputil_cl_util_dmn_value=>cs_kind-boolean.
            IF zabaputil_cl_util_dmn_context=>rtti_check_boolean( data ) = abap_true.
              data = value->value_boolean.
            ELSE.
              data = COND string( WHEN value->value_boolean = abap_true THEN `true` ELSE `false` ).
            ENDIF.

          WHEN zabaputil_cl_util_dmn_value=>cs_kind-date.
            IF lv_kind = `D`.
              data = value->value_date.
            ELSE.
              DATA(lv_date) = value->value_date.
              data = |{ lv_date(4) }-{ lv_date+4(2) }-{ lv_date+6(2) }|.
            ENDIF.

        ENDCASE.
      CATCH cx_sy_conversion_error cx_sy_arithmetic_error.
        CLEAR data.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
