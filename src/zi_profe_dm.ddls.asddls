@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface Profesor'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_PROFE_DM
  as select from zdm_profe
  composition [1..*] of ZI_EST_DM as _protoest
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
      _protoest // Make association public
}
