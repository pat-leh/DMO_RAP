CLASS zcl_6803_demo_api DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CLASS-DATA headerdata TYPE TABLE OF  z6803_main.
    CLASS-DATA itemdata TYPE TABLE OF  z6803_item.
    CLASS-METHODS add_header IMPORTING header TYPE z6803_main.
    CLASS-METHODS add_item IMPORTING item TYPE z6803_item.
    CLASS-METHODS save.
    CLASS-METHODS get_header IMPORTING guid TYPE sysuuid_x16 RETURNING VALUE(header) TYPE z6803_main.
    CLASS-METHODS get_items IMPORTING mainguid TYPE sysuuid_x16 RETURNING VALUE(items) LIKE itemdata.
  PROTECTED SECTION.

  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_6803_demo_api IMPLEMENTATION.
  METHOD add_header.
    INSERT header INTO TABLE headerdata.
  ENDMETHOD.

  METHOD add_item.
    INSERT item INTO TABLE itemdata.
  ENDMETHOD.

  METHOD get_header.
    SELECT SINGLE FROM z6803_main FIELDS * WHERE guid = @guid INTO @header.
  ENDMETHOD.

  METHOD get_items.
    SELECT FROM z6803_item FIELDS * WHERE guid = @mainguid INTO TABLE @items.

  ENDMETHOD.

  METHOD save.
    MODIFY z6803_main FROM TABLE @headerdata.
    MODIFY z6803_item FROM TABLE @itemdata.

  ENDMETHOD.

ENDCLASS.
