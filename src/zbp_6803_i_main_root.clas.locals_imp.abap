CLASS lhc_Header DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.


    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE Header
      CHANGING  failed   TYPE data
                mapped   TYPE data
                reported TYPE data.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE Header
      CHANGING  failed   TYPE data
                mapped   TYPE data
                reported TYPE data.

    METHODS delete FOR MODIFY
      IMPORTING keys     FOR DELETE Header
      CHANGING  failed   TYPE data
                mapped   TYPE data
                reported TYPE data.

    METHODS read FOR READ
      IMPORTING keys     FOR READ Header RESULT result
      CHANGING  failed   TYPE data
                reported TYPE data.

    METHODS lock FOR LOCK
      IMPORTING keys     FOR LOCK Header
      CHANGING  failed   TYPE data
                reported TYPE data.

    METHODS rba_Items FOR READ
      IMPORTING keys_rba FOR READ Header\_Items FULL result_requested RESULT result LINK association_links.

    METHODS cba_Items FOR MODIFY
      IMPORTING entities_cba FOR CREATE Header\_Items.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Header RESULT result.

ENDCLASS.

CLASS lhc_Header IMPLEMENTATION.

  METHOD create.
    DATA header_data TYPE z6803_main.
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<cds_header>).
      header_data = CORRESPONDING #( <cds_header> MAPPING FROM ENTITY ).
      header_data-guid = cl_system_uuid=>create_uuid_x16_static( ).
      "** Use Model API here:<
*      INSERT z6803_main FROM @header_data.
      zcl_6803_demo_api=>add_header( header_data ).
      IF sy-subrc = 0.
        INSERT VALUE #(  %cid = <cds_header>-%cid guid = <cds_header>-Guid )  INTO TABLE mapped-header.
      ELSE.
        INSERT VALUE #(  %cid = <cds_header>-%cid guid =  <cds_header>-Guid )  INTO TABLE failed-header.
        INSERT VALUE #(  %cid = <cds_header>-%cid guid =  <cds_header>-Guid
                         %msg = new_message_with_text( text = 'Error beim Create!' ) )  INTO TABLE reported-header.

      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD update.
    DATA header_data TYPE z6803_main.
    DATA header_datax TYPE z6803_main_headx.
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<fields_to_update>).
      header_data = CORRESPONDING #( <fields_to_update> MAPPING FROM ENTITY ).
      header_datax = CORRESPONDING #(  <fields_to_update> MAPPING FROM ENTITY USING CONTROL ).

*      MODIFY z6803_main FROM @header_data.
      IF sy-subrc = 0.
        INSERT VALUE #(  %cid = <fields_to_update>-%cid_ref guid = <fields_to_update>-Guid )  INTO TABLE mapped-header.
      ELSE.
        INSERT VALUE #(  %cid = <fields_to_update>-%cid_ref guid = <fields_to_update>-Guid )  INTO TABLE failed-header.
        INSERT VALUE #(  %cid = <fields_to_update>-%cid_ref guid = <fields_to_update>-Guid
                         %msg = new_message_with_text( text = 'Error beim Update!' ) )  INTO TABLE reported-header.

      ENDIF.

    ENDLOOP..


  ENDMETHOD.

  METHOD delete.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<key_to_delete>).
      DELETE FROM z6803_main WHERE guid = @<key_to_delete>-guid.
      IF sy-subrc = 0.
        INSERT VALUE #(  %cid = <key_to_delete>-%cid_ref guid = <key_to_delete>-Guid )  INTO TABLE mapped-header.
      ELSE.
        INSERT VALUE #(  %cid =  <key_to_delete>-%cid_ref guid =  <key_to_delete>-Guid )  INTO TABLE failed-header.
        INSERT VALUE #(  %cid =  <key_to_delete>-%cid_ref guid =  <key_to_delete>-Guid
                         %msg = new_message_with_text( text = 'Error beim Löschen' ) )  INTO TABLE reported-header.
      ENDIF.
    ENDLOOP..
  ENDMETHOD.

  METHOD read.

    "** Use API here oder LOOP for error per entry!
*    SELECT * FROM z6803_main FOR ALL ENTRIES IN @keys WHERE guid = @keys-guid INTO TABLE @DATA(header_data).
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<key_to_read>).
      DATA(header_data) = zcl_6803_demo_api=>get_header( <key_to_read>-guid  ).
*      IF header_data IS INITIAL.
*        INSERT VALUE #(  %cid = <key_to_read>-%cid_ref guid = <key_to_read>-Guid )  INTO TABLE failed-header.
*      ENDIF.
      INSERT CORRESPONDING #( header_data MAPPING TO ENTITY ) INTO TABLE result.
    ENDLOOP.
*    DATA(header_data) = zcl_6803_demo_api=>get_header( keys-guid  ).

  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD rba_Items.
    LOOP AT keys_rba ASSIGNING FIELD-SYMBOL(<rba>).
      "** Use API here
*      SELECT FROM z6803_item FIELDS * WHERE guid = @<rba>-guid INTO TABLE @DATA(exist_items).
      DATA(exist_items) = zcl_6803_demo_api=>get_items( <rba>-guid  ).
      LOOP AT exist_items ASSIGNING FIELD-SYMBOL(<item>).
        INSERT VALUE #( source-%key = <rba>-%key
                        target-%key = CORRESPONDING #( <item> ) ) INTO TABLE association_links.
      ENDLOOP.
*      INSERT  CORRESPONDING #( exist_items MAPPING TO ENTITY ) INTO TABLE result.
*      result = CORRESPONDING #( exist_items MAPPING TO ENTITY ).
*
    ENDLOOP.


  ENDMETHOD.

  METHOD cba_Items.

    LOOP AT entities_cba ASSIGNING FIELD-SYMBOL(<cba>).
*      SELECT FROM z6803_item FIELDS * WHERE guid = <cba>-guid INTO TABLE @DATA(exist_items).
      LOOP AT <cba>-%target ASSIGNING FIELD-SYMBOL(<item>).
        "**^
        DATA item_data TYPE z6803_item.
        item_data = CORRESPONDING #( <item> MAPPING FROM ENTITY ).
        item_data-item_guid = cl_system_uuid=>create_uuid_x16_static( ).
        zcl_6803_demo_api=>add_item( item_Data ).
        IF sy-subrc = 0.
          INSERT VALUE #(  %cid = <item>-%cid itemguid = <item>-ItemGuid )  INTO TABLE mapped-item.
        ELSE.
          INSERT VALUE #(  %cid =   <item>-%cid itemguid = <item>-ItemGuid )  INTO TABLE failed-item.
          INSERT VALUE #(  %cid =   <item>-%cid itemguid = <item>-ItemGuid
                           %msg = new_message_with_text( text = 'Error beim Item erstellen' ) )  INTO TABLE reported-item.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_global_authorizations.
    "** Mandatory !!!!
    result-%create = if_abap_behv=>auth-allowed.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_Item DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE Item
      CHANGING  failed   TYPE data
                mapped   TYPE data
                reported TYPE data.

    METHODS delete FOR MODIFY
      IMPORTING keys     FOR DELETE Item
      CHANGING  failed   TYPE data
                mapped   TYPE data
                reported TYPE data.

    METHODS read FOR READ
      IMPORTING keys     FOR READ Item RESULT result
      CHANGING  failed   TYPE data
                reported TYPE data.

    METHODS rba_Main FOR READ
      IMPORTING keys_rba FOR READ Item\_Main FULL result_requested RESULT result LINK association_links.

ENDCLASS.

CLASS lhc_Item IMPLEMENTATION.

  METHOD update.
  ENDMETHOD.

  METHOD delete.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD rba_Main.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_Z6803_I_MAIN_ROOT DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS adjust_numbers REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_Z6803_I_MAIN_ROOT IMPLEMENTATION.

  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD adjust_numbers.


  ENDMETHOD.

  METHOD save.
    "** Use API here -> SAVE to DB !
    zcl_6803_demo_api=>save(  ).
  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
