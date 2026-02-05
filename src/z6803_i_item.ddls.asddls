@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Items'
@Metadata.ignorePropagatedAnnotations: true
define view entity z6803_I_ITEM
  as select from z6803_item
  association to parent z6803_I_MAIN_ROOT as _main on $projection.MainGuid = _main.Guid
{
  key item_guid   as ItemGuid,
      guid        as MainGuid,
      bezeichnung as Bezeichnung,
      grund       as Grund,
      am          as Am,
      erlaubt     as Erlaubt,
      _main // Make association public
}
