@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption Profe'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_PROFE_DM
  provider contract transactional_query as projection on ZI_PROFE_DM
{
    key id_profe,
    cant_est,
    edad_profe,
    bono,
    pension,
    @Semantics.user.createdBy: true
      created_by,
      @Semantics.systemDateTime.createdAt: true
      created_at,
      @Semantics.user.lastChangedBy: true
      last_changed_by,
      @Semantics.systemDateTime.lastChangedAt: true
      last_change_at,
    /* Associations */
    _protoest: redirected to composition child ZC_EST_DM
}
