CLASS ltcl_dmn DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS product FOR TESTING.

ENDCLASS.


CLASS ltcl_dmn IMPLEMENTATION.

  METHOD product.

    cl_abap_unit_assert=>assert_equals( exp = `abap-dmn`
                                        act = zabaputil_cl_util_dmn=>product ).

  ENDMETHOD.

ENDCLASS.
