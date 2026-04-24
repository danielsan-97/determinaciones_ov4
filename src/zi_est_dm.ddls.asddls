@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface Estudiante'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_EST_DM
  as select from zdm_est
  association to parent ZI_PROFE_DM as _esttopro on $projection.id_profe_est = _esttopro.id_profe
{
  key id_profe_est,
  key id_estudiantes,
      nota,
      edad,
      estado,
      @Semantics.user.createdBy: true
      created_by,
      @Semantics.systemDateTime.createdAt: true
      created_at,
      @Semantics.user.lastChangedBy: true
      last_changed_by,
      @Semantics.systemDateTime.lastChangedAt: true
      last_change_at,
      _esttopro // Make association public
}
