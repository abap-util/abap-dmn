"! <p class="shorttext synchronized">dmn - a FEEL value</p>
"! A value of FEEL, the expression language of DMN: null, a number, a
"! string, a boolean, a date, a list or a context. A value does not change
"! once it is created. Numbers are decfloat34 - the 34 digits of decimal128
"! that FEEL asks for. More kinds (time, date and time, duration, range,
"! function) follow with full FEEL.
CLASS zabaputil_cl_util_dmn_value DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    "! The kinds of value
    CONSTANTS:
      BEGIN OF cs_kind,
        null    TYPE string VALUE `null`,
        number  TYPE string VALUE `number`,
        string  TYPE string VALUE `string`,
        boolean TYPE string VALUE `boolean`,
        date    TYPE string VALUE `date`,
        list    TYPE string VALUE `list`,
        context TYPE string VALUE `context`,
      END OF cs_kind.

    "! What compare( ) answers when two values have no order
    CONSTANTS cv_incomparable TYPE i VALUE 2.

    TYPES ty_t_value TYPE STANDARD TABLE OF REF TO zabaputil_cl_util_dmn_value WITH DEFAULT KEY.

    "! An entry of a context: a name and its value
    TYPES:
      BEGIN OF ty_s_entry,
        name  TYPE string,
        value TYPE REF TO zabaputil_cl_util_dmn_value,
      END OF ty_s_entry.
    TYPES ty_t_entry TYPE STANDARD TABLE OF ty_s_entry WITH DEFAULT KEY.

    "! a value of cs_kind
    DATA kind TYPE string READ-ONLY.
    "! the number, for the kind number
    DATA value_number TYPE decfloat34 READ-ONLY.
    "! the text, for the kind string
    DATA value_string TYPE string READ-ONLY.
    "! the boolean, for the kind boolean
    DATA value_boolean TYPE abap_bool READ-ONLY.
    "! the date, for the kind date
    DATA value_date TYPE d READ-ONLY.
    "! the items, for the kind list
    DATA t_item TYPE ty_t_value READ-ONLY.
    "! the entries in their order, for the kind context
    DATA t_entry TYPE ty_t_entry READ-ONLY.

    "! null
    "! @parameter result | the value null
    CLASS-METHODS null
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    "! A number
    "! @parameter val    | the number
    "! @parameter result | the value
    CLASS-METHODS number
      IMPORTING
        val           TYPE decfloat34
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    "! A string
    "! @parameter val    | the text
    "! @parameter result | the value
    CLASS-METHODS string
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    "! A boolean
    "! @parameter val    | abap_true or abap_false
    "! @parameter result | the value
    CLASS-METHODS boolean
      IMPORTING
        val           TYPE abap_bool
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    "! A date
    "! @parameter val    | the date
    "! @parameter result | the value
    CLASS-METHODS date
      IMPORTING
        val           TYPE d
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    "! A list; an item that is not bound is taken as null
    "! @parameter t_item | the items
    "! @parameter result | the value
    CLASS-METHODS list
      IMPORTING
        t_item        TYPE ty_t_value OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    "! A context; a value that is not bound is taken as null. A name that
    "! occurs twice keeps its last value at the place of its first.
    "! @parameter t_entry | the entries
    "! @parameter result  | the value
    CLASS-METHODS context
      IMPORTING
        t_entry       TYPE ty_t_entry OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    "! The text of a number as FEEL writes it: no exponent, no trailing
    "! zeros, a dot before the decimals
    "! @parameter val    | the number
    "! @parameter result | the text, e.g. 0.1 or -1500
    CLASS-METHODS format_number
      IMPORTING
        val           TYPE decfloat34
      RETURNING
        VALUE(result) TYPE string.

    "! The value of its canonical text, as to_string( ) writes it - the way
    "! back. A name of a context may be in double quotes. A text that is
    "! no such value gives null.
    "! @parameter text   | the text, e.g. {Status: "Approved", Rate: [1, 2.5]}
    "! @parameter result | the value
    CLASS-METHODS from_string
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    "! Whether the value is null
    "! @parameter result | abap_true for null
    METHODS is_null
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! The value of an entry of a context - null when the value is no
    "! context or has no entry of that name
    "! @parameter name   | the name of the entry
    "! @parameter result | its value
    METHODS get
      IMPORTING
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    "! Whether a context has an entry of that name
    "! @parameter name   | the name of the entry
    "! @parameter result | abap_true when it has
    METHODS has
      IMPORTING
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! FEEL equality: null equals null only; values of different kinds are
    "! not comparable (null); lists and contexts are equal when all their
    "! items and entries are
    "! @parameter other  | the other value
    "! @parameter result | a boolean, or null
    METHODS equals
      IMPORTING
        other         TYPE REF TO zabaputil_cl_util_dmn_value
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    "! The order of two values of the same kind - numbers, strings, dates
    "! @parameter other  | the other value
    "! @parameter result | -1, 0 or 1; cv_incomparable when there is no order
    METHODS compare
      IMPORTING
        other         TYPE REF TO zabaputil_cl_util_dmn_value
      RETURNING
        VALUE(result) TYPE i.

    "! The value as a canonical text: null, numbers as format_number( ),
    "! strings in double quotes, true / false, date("2024-01-31"), lists in
    "! brackets, contexts in braces - {name: value, other: value}; a name
    "! that is empty or holds one of : , { } [ ] " is written in double quotes
    "! @parameter result | the text
    METHODS to_string
      RETURNING
        VALUE(result) TYPE string.

    "! The value written into ABAP data, as zabaputil_cl_util_dmn_data=>to_abap( )
    "! @parameter data | the ABAP data
    METHODS to_abap
      CHANGING
        data TYPE any.

  PRIVATE SECTION.

    CLASS-DATA go_null TYPE REF TO zabaputil_cl_util_dmn_value.

    "! the text from_string( ) reads, and the position it has come to
    CLASS-DATA gv_text TYPE string.
    CLASS-DATA gv_pos TYPE i.

    CLASS-METHODS read
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_dmn_value.

    CLASS-METHODS read_string
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS skip.

    CLASS-METHODS quote
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS zabaputil_cl_util_dmn_value IMPLEMENTATION.

  METHOD null.

    IF go_null IS NOT BOUND.
      CREATE OBJECT go_null.
      go_null->kind = cs_kind-null.
    ENDIF.
    result = go_null.

  ENDMETHOD.

  METHOD number.

    CREATE OBJECT result.
    result->kind         = cs_kind-number.
    result->value_number = val.

  ENDMETHOD.

  METHOD string.

    CREATE OBJECT result.
    result->kind         = cs_kind-string.
    result->value_string = val.

  ENDMETHOD.

  METHOD boolean.
    DATA temp1 TYPE xsdboolean.

    CREATE OBJECT result.
    result->kind          = cs_kind-boolean.
    temp1 = boolc( val IS NOT INITIAL ).
    result->value_boolean = temp1.

  ENDMETHOD.

  METHOD date.

    CREATE OBJECT result.
    result->kind       = cs_kind-date.
    result->value_date = val.

  ENDMETHOD.

  METHOD list.
    DATA lo_item LIKE LINE OF t_item.
      DATA temp30 TYPE REF TO zabaputil_cl_util_dmn_value.

    CREATE OBJECT result.
    result->kind = cs_kind-list.
    LOOP AT t_item INTO lo_item.
      IF lo_item IS BOUND.
        temp30 = lo_item.
      ELSE.
        temp30 = null( ).
      ENDIF.
      INSERT temp30 INTO TABLE result->t_item.
    ENDLOOP.

  ENDMETHOD.

  METHOD context.
    DATA ls_entry LIKE LINE OF t_entry.
      DATA lv_index TYPE i.
      DATA temp3 LIKE sy-subrc.
      DATA temp4 LIKE sy-subrc.
      DATA temp5 LIKE sy-tabix.
        FIELD-SYMBOLS <temp31> LIKE LINE OF result->t_entry.
        DATA temp32 LIKE sy-tabix.

    CREATE OBJECT result.
    result->kind = cs_kind-context.
    LOOP AT t_entry INTO ls_entry.
      IF ls_entry-value IS NOT BOUND.
        ls_entry-value = null( ).
      ENDIF.
      temp4 = sy-subrc.
      temp5 = sy-tabix.
      READ TABLE result->t_entry WITH KEY name = ls_entry-name TRANSPORTING NO FIELDS.
      IF sy-subrc = 0.
        temp3 = sy-tabix.
      ELSE.
        temp3 = 0.
      ENDIF.
      sy-subrc = temp4.
      sy-tabix = temp5.
      lv_index = temp3.
      IF lv_index > 0.
        temp32 = sy-tabix.
        READ TABLE result->t_entry INDEX lv_index ASSIGNING <temp31>.
        sy-tabix = temp32.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        <temp31>-value = ls_entry-value.
      ELSE.
        INSERT ls_entry INTO TABLE result->t_entry.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD format_number.

    " whatever form the runtime writes - 1.50, 1.5E+3, -2E-7 - it is
    " brought into one: digits, a dot only before decimals
    DATA lv_text TYPE string.
    DATA lv_sign TYPE string.
    DATA lv_exponent TYPE i.
      DATA temp33 TYPE i.
    DATA lv_integer LIKE lv_text.
    DATA lv_decimals TYPE string.
    DATA lv_digits TYPE string.
    DATA lv_point TYPE i.
    lv_text = to_upper( condense( val = |{ val }|
                                        del = ` ` ) ).
    lv_sign = ``.
    IF strlen( lv_text ) > 0 AND lv_text(1) = `-`.
      lv_sign = `-`.
      lv_text = substring( val = lv_text
                           off = 1 ).
    ENDIF.

    lv_exponent = 0.
    IF contains( val = lv_text
                 sub = `E` ).
      temp33 = substring_after( val = lv_text
sub = `E` ).
      lv_exponent = temp33.
      lv_text = substring_before( val = lv_text
                                  sub = `E` ).
    ENDIF.

    lv_integer = lv_text.
    lv_decimals = ``.
    IF contains( val = lv_text
                 sub = `.` ).
      lv_integer  = substring_before( val = lv_text
                                      sub = `.` ).
      lv_decimals = substring_after( val = lv_text
                                     sub = `.` ).
    ENDIF.

    " the exponent moves the dot
    lv_digits = lv_integer && lv_decimals.
    lv_point = strlen( lv_integer ) + lv_exponent.
    IF lv_point <= 0.
      lv_digits = repeat( val = `0`
                          occ = 1 - lv_point ) && lv_digits.
      lv_point = 1.
    ELSEIF lv_point > strlen( lv_digits ).
      lv_digits = lv_digits && repeat( val = `0`
                                       occ = lv_point - strlen( lv_digits ) ).
    ENDIF.
    lv_integer  = substring( val = lv_digits
                             len = lv_point ).
    lv_decimals = substring( val = lv_digits
                             off = lv_point ).

    " no leading zeros, no trailing zeros
    lv_integer = shift_left( val = lv_integer
                             sub = `0` ).
    IF lv_integer IS INITIAL.
      lv_integer = `0`.
    ENDIF.
    lv_decimals = shift_right( val = lv_decimals
                               sub = `0` ).

    result = lv_integer.
    IF lv_decimals IS NOT INITIAL.
      result = |{ result }.{ lv_decimals }|.
    ENDIF.
    IF result <> `0`.
      result = lv_sign && result.
    ENDIF.

  ENDMETHOD.

  METHOD from_string.

    gv_text = text.
    gv_pos = 0.
    TRY.
        result = read( ).
        skip( ).
        IF gv_pos < strlen( gv_text ).
          result = null( ).
        ENDIF.
      CATCH zabaputil_cx_util_dmn_error cx_sy_conversion_error cx_sy_range_out_of_bounds.
        result = null( ).
    ENDTRY.

  ENDMETHOD.

  METHOD skip.

    WHILE gv_pos < strlen( gv_text ) AND gv_text+gv_pos(1) CA | \t\n\r|.
      gv_pos = gv_pos + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD read_string.
      DATA lv_char TYPE string.

    " gv_pos stands on the opening quote
    gv_pos = gv_pos + 1.
    WHILE gv_pos < strlen( gv_text ).
      lv_char = gv_text+gv_pos(1).
      gv_pos = gv_pos + 1.
      IF lv_char = `"`.
        RETURN.
      ELSEIF lv_char = `\` AND gv_pos < strlen( gv_text ).
        lv_char = gv_text+gv_pos(1).
        gv_pos = gv_pos + 1.
      ENDIF.
      result = result && lv_char.
    ENDWHILE.
    RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error.

  ENDMETHOD.

  METHOD read.

    DATA lt_item  TYPE ty_t_value.
    DATA lt_entry TYPE ty_t_entry.
    DATA lv_rest TYPE string.
    DATA lv_char TYPE string.
          DATA lv_name TYPE string.
          DATA temp34 TYPE zabaputil_cl_util_dmn_value=>ty_s_entry.
      DATA lv_date TYPE d.
      DATA lv_number TYPE string.
      DATA temp35 TYPE decfloat34.

    skip( ).
    IF gv_pos >= strlen( gv_text ).
      RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error.
    ENDIF.
    lv_rest = substring( val = gv_text
                               off = gv_pos ).
    lv_char = gv_text+gv_pos(1).

    IF lv_char = `"`.
      result = string( read_string( ) ).

    ELSEIF lv_char = `[`.
      gv_pos = gv_pos + 1.
      skip( ).
      IF gv_pos < strlen( gv_text ) AND gv_text+gv_pos(1) = `]`.
        gv_pos = gv_pos + 1.
      ELSE.
        DO.
          INSERT read( ) INTO TABLE lt_item.
          skip( ).
          IF gv_pos >= strlen( gv_text ).
            RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error.
          ENDIF.
          lv_char = gv_text+gv_pos(1).
          gv_pos = gv_pos + 1.
          IF lv_char = `]`.
            EXIT.
          ELSEIF lv_char <> `,`.
            RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error.
          ENDIF.
        ENDDO.
      ENDIF.
      result = list( lt_item ).

    ELSEIF lv_char = `{`.
      gv_pos = gv_pos + 1.
      skip( ).
      IF gv_pos < strlen( gv_text ) AND gv_text+gv_pos(1) = `}`.
        gv_pos = gv_pos + 1.
      ELSE.
        DO.
          skip( ).
          lv_name = ``.
          IF gv_pos < strlen( gv_text ) AND gv_text+gv_pos(1) = `"`.
            lv_name = read_string( ).
            skip( ).
            IF gv_pos >= strlen( gv_text ) OR gv_text+gv_pos(1) <> `:`.
              RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error.
            ENDIF.
          ELSE.
            WHILE gv_pos < strlen( gv_text ) AND gv_text+gv_pos(1) <> `:`.
              lv_name = lv_name && gv_text+gv_pos(1).
              gv_pos = gv_pos + 1.
            ENDWHILE.
            IF gv_pos >= strlen( gv_text ).
              RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error.
            ENDIF.
            " the blanks in front of the colon go, those inside the name stay
            lv_name = shift_right( val = lv_name
                                   sub = ` ` ).
          ENDIF.
          gv_pos = gv_pos + 1.
          CLEAR temp34.
          temp34-name = lv_name.
          temp34-value = read( ).
          INSERT temp34 INTO TABLE lt_entry.
          skip( ).
          IF gv_pos >= strlen( gv_text ).
            RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error.
          ENDIF.
          lv_char = gv_text+gv_pos(1).
          gv_pos = gv_pos + 1.
          IF lv_char = `}`.
            EXIT.
          ELSEIF lv_char <> `,`.
            RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error.
          ENDIF.
        ENDDO.
      ENDIF.
      result = context( lt_entry ).

    ELSEIF strlen( lv_rest ) >= 4 AND lv_rest(4) = `null`.
      gv_pos = gv_pos + 4.
      result = null( ).
    ELSEIF strlen( lv_rest ) >= 4 AND lv_rest(4) = `true`.
      gv_pos = gv_pos + 4.
      result = boolean( abap_true ).
    ELSEIF strlen( lv_rest ) >= 5 AND lv_rest(5) = `false`.
      gv_pos = gv_pos + 5.
      result = boolean( abap_false ).
    ELSEIF strlen( lv_rest ) >= 18 AND lv_rest(6) = `date("` AND lv_rest+16(2) = `")`.
      lv_date = lv_rest+6(4) && lv_rest+11(2) && lv_rest+14(2).
      IF lv_date CN `0123456789`.
        RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error.
      ENDIF.
      gv_pos = gv_pos + 18.
      result = date( lv_date ).
    ELSE.
      " a number: up to the next character that cannot be part of one
      lv_number = ``.
      WHILE gv_pos < strlen( gv_text ) AND gv_text+gv_pos(1) CA `0123456789.-+eE`.
        lv_number = lv_number && gv_text+gv_pos(1).
        gv_pos = gv_pos + 1.
      ENDWHILE.
      IF lv_number IS INITIAL.
        RAISE EXCEPTION TYPE zabaputil_cx_util_dmn_error.
      ENDIF.
      temp35 = lv_number.
      result = number( temp35 ).
    ENDIF.

  ENDMETHOD.

  METHOD is_null.

    DATA temp2 TYPE xsdboolean.
    temp2 = boolc( kind = cs_kind-null ).
    result = temp2.

  ENDMETHOD.

  METHOD get.

    DATA lv_index TYPE i.
    DATA temp6 LIKE sy-subrc.
    DATA temp7 LIKE sy-subrc.
    DATA temp8 LIKE sy-tabix.
      FIELD-SYMBOLS <temp36> LIKE LINE OF t_entry.
      DATA temp37 LIKE sy-tabix.
    temp7 = sy-subrc.
    temp8 = sy-tabix.
    READ TABLE t_entry WITH KEY name = name TRANSPORTING NO FIELDS.
    IF sy-subrc = 0.
      temp6 = sy-tabix.
    ELSE.
      temp6 = 0.
    ENDIF.
    sy-subrc = temp7.
    sy-tabix = temp8.
    lv_index = temp6.
    IF lv_index > 0.
      temp37 = sy-tabix.
      READ TABLE t_entry INDEX lv_index ASSIGNING <temp36>.
      sy-tabix = temp37.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      result = <temp36>-value.
    ELSE.
      result = null( ).
    ENDIF.

  ENDMETHOD.

  METHOD has.

    DATA temp38 LIKE sy-subrc.
    DATA temp3 TYPE xsdboolean.
    READ TABLE t_entry WITH KEY name = name TRANSPORTING NO FIELDS.
    temp38 = sy-subrc.
    temp3 = boolc( temp38 = 0 ).
    result = temp3.

  ENDMETHOD.

  METHOD equals.

    DATA lv_same TYPE abap_bool.
    DATA temp39 TYPE REF TO zabaputil_cl_util_dmn_value.
    DATA lo_other LIKE temp39.
      DATA temp4 TYPE xsdboolean.
        DATA temp5 TYPE xsdboolean.
        DATA lo_item LIKE LINE OF t_item.
          DATA lo_equal TYPE REF TO zabaputil_cl_util_dmn_value.
          FIELD-SYMBOLS <temp9> LIKE LINE OF lo_other->t_item.
          DATA temp10 LIKE sy-tabix.
        DATA ls_entry LIKE LINE OF t_entry.
        DATA temp6 TYPE xsdboolean.
    IF other IS BOUND.
      temp39 = other.
    ELSE.
      temp39 = null( ).
    ENDIF.
    lo_other = temp39.

    IF kind = cs_kind-null OR lo_other->kind = cs_kind-null.
      temp4 = boolc( kind = lo_other->kind ).
      lv_same = temp4.
      result = boolean( lv_same ).
      RETURN.
    ENDIF.
    IF kind <> lo_other->kind.
      result = null( ).
      RETURN.
    ENDIF.

    CASE kind.
      WHEN cs_kind-boolean.
        temp5 = boolc( value_boolean = lo_other->value_boolean ).
        lv_same = temp5.
        result = boolean( lv_same ).
      WHEN cs_kind-list.
        IF lines( t_item ) <> lines( lo_other->t_item ).
          result = boolean( abap_false ).
          RETURN.
        ENDIF.
        LOOP AT t_item INTO lo_item.
          temp10 = sy-tabix.
          READ TABLE lo_other->t_item INDEX sy-tabix ASSIGNING <temp9>.
          sy-tabix = temp10.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lo_equal = lo_item->equals( <temp9> ).
          IF lo_equal->kind <> cs_kind-boolean OR lo_equal->value_boolean = abap_false.
            result = lo_equal.
            RETURN.
          ENDIF.
        ENDLOOP.
        result = boolean( abap_true ).
      WHEN cs_kind-context.
        IF lines( t_entry ) <> lines( lo_other->t_entry ).
          result = boolean( abap_false ).
          RETURN.
        ENDIF.
        LOOP AT t_entry INTO ls_entry.
          IF lo_other->has( ls_entry-name ) = abap_false.
            result = boolean( abap_false ).
            RETURN.
          ENDIF.
          lo_equal = ls_entry-value->equals( lo_other->get( ls_entry-name ) ).
          IF lo_equal->kind <> cs_kind-boolean OR lo_equal->value_boolean = abap_false.
            result = lo_equal.
            RETURN.
          ENDIF.
        ENDLOOP.
        result = boolean( abap_true ).
      WHEN OTHERS.
        temp6 = boolc( compare( lo_other ) = 0 ).
        lv_same = temp6.
        result = boolean( lv_same ).
    ENDCASE.

  ENDMETHOD.

  METHOD compare.
        DATA temp40 TYPE i.
        DATA temp41 TYPE i.
        DATA temp42 TYPE i.

    result = cv_incomparable.
    IF other IS NOT BOUND OR kind <> other->kind.
      RETURN.
    ENDIF.

    CASE kind.
      WHEN cs_kind-number.
        IF value_number < other->value_number.
          temp40 = -1.
        ELSEIF value_number > other->value_number.
          temp40 = 1.
        ELSE.
          temp40 = 0.
        ENDIF.
        result = temp40.
      WHEN cs_kind-string.
        IF value_string < other->value_string.
          temp41 = -1.
        ELSEIF value_string > other->value_string.
          temp41 = 1.
        ELSE.
          temp41 = 0.
        ENDIF.
        result = temp41.
      WHEN cs_kind-date.
        IF value_date < other->value_date.
          temp42 = -1.
        ELSEIF value_date > other->value_date.
          temp42 = 1.
        ELSE.
          temp42 = 0.
        ENDIF.
        result = temp42.
    ENDCASE.

  ENDMETHOD.

  METHOD to_string.

    DATA lt_part TYPE string_table.
        DATA temp43 TYPE string.
        DATA lo_item LIKE LINE OF t_item.
        DATA ls_entry LIKE LINE OF t_entry.
          DATA temp44 TYPE string.
          DATA lv_name LIKE temp44.
          DATA temp45 LIKE LINE OF lt_part.

    CASE kind.
      WHEN cs_kind-null.
        result = `null`.
      WHEN cs_kind-number.
        result = format_number( value_number ).
      WHEN cs_kind-string.
        result = quote( value_string ).
      WHEN cs_kind-boolean.
        IF value_boolean = abap_true.
          temp43 = `true`.
        ELSE.
          temp43 = `false`.
        ENDIF.
        result = temp43.
      WHEN cs_kind-date.
        result = |date("{ value_date(4) }-{ value_date+4(2) }-{ value_date+6(2) }")|.
      WHEN cs_kind-list.
        LOOP AT t_item INTO lo_item.
          INSERT lo_item->to_string( ) INTO TABLE lt_part.
        ENDLOOP.
        result = |[{ concat_lines_of( table = lt_part
                                      sep   = `, ` ) }]|.
      WHEN cs_kind-context.
        LOOP AT t_entry INTO ls_entry.
          IF ls_entry-name CA `:,{}[]"` OR ls_entry-name IS INITIAL.
            temp44 = quote( ls_entry-name ).
          ELSE.
            temp44 = ls_entry-name.
          ENDIF.
          lv_name = temp44.
          temp45 = |{ lv_name }: { ls_entry-value->to_string( ) }|.
          INSERT temp45 INTO TABLE lt_part.
        ENDLOOP.
        result = |\{{ concat_lines_of( table = lt_part
                                       sep   = `, ` ) }\}|.
    ENDCASE.

  ENDMETHOD.

  METHOD to_abap.

    zabaputil_cl_util_dmn_data=>to_abap( EXPORTING value = me
                                         CHANGING  data  = data ).

  ENDMETHOD.

  METHOD quote.

    result = `"` && replace( val  = replace( val  = val
                                             sub  = `\`
                                             with = `\\`
                                             occ  = 0 )
                             sub  = `"`
                             with = `\"`
                             occ  = 0 ) && `"`.

  ENDMETHOD.

ENDCLASS.
