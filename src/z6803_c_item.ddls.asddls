@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Item Ent'
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity Z6803_C_ITEM as projection on z6803_I_ITEM
{
    key ItemGuid,
    MainGuid,
    Bezeichnung,
    Grund,
    Am,
    Erlaubt,
    /* Associations */
    _main: redirected to parent Z6803_C_MAIN_ROOT
}
