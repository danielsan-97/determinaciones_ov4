@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption Estudiante'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_EST_DM as projection on ZI_EST_DM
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
    /* Associations */
    _esttopro: redirected to parent ZC_PROFE_DM
}
