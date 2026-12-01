*&---------------------------------------------------------------------*
*& Report ZMM_PROCUREMENT_OO_ALV
*&---------------------------------------------------------------------*
*& Project: SAP Procurement Intelligence & Vendor Performance Analytics
*& Purpose: Object-Oriented ALV Reporting using CL_SALV_TABLE
*&---------------------------------------------------------------------*
REPORT zmm_procurement_oo_alv. "version 2.0

TABLES: ekko.

SELECT-OPTIONS: s_ebeln FOR ekko-ebeln,
                s_bukrs FOR ekko-bukrs,
                s_lifnr FOR ekko-lifnr.

*----------------------------------------------------------------------*
* CLASS lcl_procurement_report DEFINITION
*----------------------------------------------------------------------*
CLASS lcl_procurement_report DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_purchase_order,
             ebeln TYPE ekko-ebeln, "Purchasing Document Number
             bukrs TYPE ekko-bukrs, "Company Code
             lifnr TYPE ekko-lifnr, "Supplier Account Number
             ebelp TYPE ekpo-ebelp, "Item Number
             matnr TYPE ekpo-matnr, "Material Number
             werks TYPE ekpo-werks, "Plant
             menge TYPE ekpo-menge, "Purchase Order Quantity
             netpr TYPE ekpo-netpr, "Net Price
             netwr TYPE ekpo-netwr, "Net Order Value
           END OF ty_purchase_order.

    METHODS:
      get_data,
      display_alv.

  PRIVATE SECTION.
    DATA: mt_report TYPE STANDARD TABLE OF ty_purchase_order.

    METHODS:
      customize_columns IMPORTING io_salv TYPE REF TO cl_salv_table,
      set_column_text   IMPORTING io_columns TYPE REF TO cl_salv_columns_table
                                  iv_fname   TYPE lvc_fname
                                  iv_text    TYPE scrtext_m.
ENDCLASS.

*----------------------------------------------------------------------*
* CLASS lcl_procurement_report IMPLEMENTATION
*----------------------------------------------------------------------*
CLASS lcl_procurement_report IMPLEMENTATION.

  METHOD get_data.
    SELECT a~ebeln, a~bukrs, a~lifnr,
           b~ebelp, b~matnr, b~werks, b~menge, b~netpr, b~netwr
      FROM ekko AS a
      INNER JOIN ekpo AS b
        ON a~ebeln = b~ebeln
      INTO TABLE @mt_report
      WHERE a~ebeln IN @s_ebeln
        AND a~bukrs IN @s_bukrs
        AND a~lifnr IN @s_lifnr.

    IF sy-subrc <> 0 OR mt_report IS INITIAL.
      MESSAGE 'No purchasing items found for the given selection.' TYPE 'S' DISPLAY LIKE 'E'.
      LEAVE LIST-PROCESSING.
    ENDIF.
  ENDMETHOD.

  METHOD display_alv.
    DATA: lo_salv      TYPE REF TO cl_salv_table,
          lo_functions TYPE REF TO cl_salv_functions_list,
          lo_display   TYPE REF TO cl_salv_display_settings,
          lv_count     TYPE i,
          lv_title     TYPE lvc_title.

    TRY.
        " 1. Instantiate SALV object using Factory Method
        cl_salv_table=>factory(
          IMPORTING
            r_salv_table = lo_salv
          CHANGING
            t_table      = mt_report ).

        " 2. Enable all standard ALV toolbar icons (Sort, Filter, Export, Sum)
        lo_functions = lo_salv->get_functions( ).
        lo_functions->set_all( abap_true ).

        " 3. Set Zebra striping and dynamic report title with record count
        lv_count = lines( mt_report ).
        lv_title = |Procurement Intelligence Report ({ lv_count } Items)|.

        lo_display = lo_salv->get_display_settings( ).
        lo_display->set_striped_pattern( abap_true ).
        lo_display->set_list_header( lv_title ).

        " 4. Customize column headings and auto-optimize widths
        customize_columns( lo_salv ).

        " 5. Render the ALV Grid
        lo_salv->display( ).

      CATCH cx_salv_msg INTO DATA(lx_salv_msg).
        MESSAGE lx_salv_msg->get_text( ) TYPE 'E'.
    ENDTRY.
  ENDMETHOD.

  METHOD customize_columns.
    DATA(lo_columns) = io_salv->get_columns( ).
    lo_columns->set_optimize( abap_true ). " Replaces manual OUTPUTLEN

    set_column_text( io_columns = lo_columns iv_fname = 'EBELN' iv_text = 'PO Number' ).
    set_column_text( io_columns = lo_columns iv_fname = 'BUKRS' iv_text = 'Company Code' ).
    set_column_text( io_columns = lo_columns iv_fname = 'LIFNR' iv_text = 'Supplier' ).
    set_column_text( io_columns = lo_columns iv_fname = 'EBELP' iv_text = 'Item Number' ).
    set_column_text( io_columns = lo_columns iv_fname = 'MATNR' iv_text = 'Material Number' ).
    set_column_text( io_columns = lo_columns iv_fname = 'WERKS' iv_text = 'Plant' ).
    set_column_text( io_columns = lo_columns iv_fname = 'MENGE' iv_text = 'PO Quantity' ).
    set_column_text( io_columns = lo_columns iv_fname = 'NETPR' iv_text = 'Net Price' ).
    set_column_text( io_columns = lo_columns iv_fname = 'NETWR' iv_text = 'Net Order Value' ).
  ENDMETHOD.

  METHOD set_column_text.
    TRY.
        DATA(lo_column) = io_columns->get_column( iv_fname ).
        lo_column->set_short_text( CONV #( iv_text ) ).
        lo_column->set_medium_text( iv_text ).
        lo_column->set_long_text( CONV #( iv_text ) ).
      CATCH cx_salv_not_found.
        " Column not found - safe ignore
    ENDTRY.
  ENDMETHOD.

ENDCLASS.

*----------------------------------------------------------------------*
* Main Execution Block
*----------------------------------------------------------------------*
START-OF-SELECTION.
  DATA(lo_app) = NEW lcl_procurement_report( ).
  lo_app->get_data( ).
  lo_app->display_alv( ).