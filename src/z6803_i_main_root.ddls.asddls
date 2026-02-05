@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root Ent'
@Metadata.ignorePropagatedAnnotations: true
define root view entity z6803_I_MAIN_ROOT
  as select from z6803_main
  composition [0..*] of z6803_I_ITEM as _Items
{
  key guid           as Guid,
      name           as Name,
      info           as Info,
      am             as Am,
      erlaubt        as Erlaubt,
      dummy          as Dummy,
      loc_changed_at as changed_at,
      _Items // Make association public
}
