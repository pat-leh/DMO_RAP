@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Main Consuption'
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity Z6803_C_MAIN_ROOT
  provider contract transactional_query
  as projection on z6803_I_MAIN_ROOT
{
      @Search.defaultSearchElement: true
  key Guid,
      @Search.defaultSearchElement: true
      Name,
      Info,
      Am,
      Erlaubt,
      Dummy,
      changed_at,
      /* Associations */
      _Items : redirected to composition child Z6803_C_ITEM
}
