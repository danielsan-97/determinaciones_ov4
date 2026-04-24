CLASS lhc_zi_est_dm DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS apro FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zi_est_dm~apro.

    METHODS contar_apro FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zi_est_dm~contar_apro.

ENDCLASS.

CLASS lhc_zi_est_dm IMPLEMENTATION.

  METHOD apro.

    READ ENTITIES OF zi_profe_dm IN LOCAL MODE
        ENTITY zi_est_dm
        FIELDS ( nota ) WITH CORRESPONDING #( keys )
        RESULT DATA(lt_readed).

    MODIFY ENTITIES OF zi_profe_dm IN LOCAL MODE
        ENTITY zi_est_dm
        UPDATE FIELDS ( estado )
        WITH VALUE #( FOR ls_read IN lt_readed (
                            %tky = ls_read-%tky
                            estado = COND #( WHEN ls_read-nota >= 3 THEN 'A'
                                             ELSE 'R' )
                            ) ). "REPORTED DATA(ls_result). "El result data es opcional, se puede con o sin
  ENDMETHOD.

  METHOD contar_apro.

    READ ENTITIES OF zi_profe_dm IN LOCAL MODE
      ENTITY zi_est_dm
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_hijastra).  "Obtenemos lo que se modifico en la entidad hija

    READ ENTITIES OF zi_profe_dm IN LOCAL MODE
      ENTITY zi_profe_dm
      FROM VALUE #( FOR ls_padre IN keys (
                        id_profe = ls_padre-id_profe_est
                        %is_draft = ls_padre-%is_draft ) ) "Este draft se guarda para utilizar mas abajo
      RESULT DATA(lt_padrastro). "Se guardan la clave de la entidad padre y el draft que viene de keys

*    READ ENTITIES OF zi_profe_dm IN LOCAL MODE
*          ENTITY zi_profe_dm BY \_protoest
*          FIELDS ( estado )
*          WITH VALUE #(  (
**                            %tky = CORRESPONDING #( lt_hijastra[ 1 ]-%tky )
*                            %tky =  lt_hijastra[ 1 ]-%tky
*                            ) ) RESULT DATA(lt_reader_hija). "Aqui listado total de hijas actualizado pero genera un warning

READ ENTITIES OF zi_profe_dm IN LOCAL MODE
  ENTITY zi_profe_dm BY \_protoest
    FIELDS ( estado )
    WITH value  #( for pd in lt_padrastro (
                            %tky = pd-%tky ) )
    RESULT DATA(lt_reader_hija). " Leemos hijos usando las llaves del padre encontradas


*    DATA contador TYPE i.
*    contador = 0.
*
*    LOOP AT lt_reader_hija INTO DATA(ls_estudiante).
*      IF ls_estudiante-estado = 'A'.
*        contador = contador + 1.
*      ENDIF.
*    ENDLOOP.

    DATA(contador) = REDUCE i( INIT x = 0 FOR h IN lt_reader_hija
                                     WHERE ( estado = 'A' ) NEXT x = x + 1 ). "REDUCE es Básicamente es un "Loop y un IF


    DATA lt_conversion TYPE TABLE  FOR UPDATE zi_profe_dm\\zi_profe_dm.

    LOOP AT lt_hijastra INTO DATA(ls_mapa). "Mapeamos la llave de la hija a una tabla padre para usarla en el modify
      APPEND VALUE #(
        id_profe = ls_mapa-id_profe_est
        %is_draft = ls_mapa-%is_draft ) TO lt_conversion.
    ENDLOOP.

    MODIFY ENTITIES OF zi_profe_dm IN LOCAL MODE
        ENTITY zi_profe_dm
        UPDATE FIELDS ( cant_est )
*        WITH VALUE #( FOR ls_actual IN lt_hijastra ( "Con esta linea funcionapero da el warning abajo por eso se utilza con el mapeo
        WITH VALUE #( FOR ls_actual IN lt_conversion (
                             %tky = ls_actual-%tky
*                            %tky = lt_hijastra[ 1 ]-%tky //Con esta linea funciona pero nos indica un warning
                            cant_est = contador
                            %control-cant_est = if_abap_behv=>mk-on
                             ) ) REPORTED DATA(lt_rported_upd)
                                 FAILED DATA(lt_fail_upd).

  ENDMETHOD.

ENDCLASS.

CLASS lhc_ZI_PROFE_DM DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_profe_dm RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zi_profe_dm RESULT result.

    METHODS bonosi FOR DETERMINE ON SAVE
      IMPORTING keys FOR zi_profe_dm~bonosi.

    METHODS pensionsi FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zi_profe_dm~pensionsi.

ENDCLASS.

CLASS lhc_ZI_PROFE_DM IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.



  METHOD bonosi. "Determinar bono en el guardado respecto a la edad

*Para hacer una modificacion con una condicion se lee los datos y despues se modifican
    READ ENTITIES OF zi_profe_dm IN LOCAL MODE
    ENTITY zi_profe_dm
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_readed).

    MODIFY ENTITIES OF zi_profe_dm  IN LOCAL MODE
    ENTITY zi_profe_dm
    UPDATE FIELDS ( bono )
    WITH VALUE #( FOR  ls_read IN lt_readed (
                       %key = ls_read-%key
                       bono = COND #( WHEN ls_read-edad_profe > 60 THEN 'SI'
                                      ELSE 'NO' )
                                      ) ) REPORTED DATA(ls_result).

*Si necesitas hacer una modificacion sin condicion durante el guardado puedes hacer unicamente el modify
*    MODIFY ENTITIES OF zi_profe_dm  IN LOCAL MODE
*    ENTITY zi_profe_dm
*    UPDATE FIELDS ( bono )
*    WITH VALUE #( FOR  ls_key IN keys (
*                       %key = ls_key-%key
*                       bono = 'NO' ) ) REPORTED   DATA(ls_results).
  ENDMETHOD.

  METHOD pensionsi. "Este es para hacer determonacion durante una modificacion



    READ ENTITIES OF zi_profe_dm IN LOCAL MODE
    ENTITY zi_profe_dm
    FIELDS ( id_profe cant_est ) WITH CORRESPONDING #( keys )
*    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_readed).

*Hay dos formas de hacerlo, la primera es metiendo los datos en una estructura y despues al eml
    DATA ls_actualizar TYPE TABLE  FOR UPDATE zi_profe_dm\\zi_profe_dm.

    LOOP AT lt_readed INTO DATA(ls_entidad).
      APPEND VALUE #( %tky = ls_entidad-%tky
                      pension = COND #( WHEN ls_entidad-cant_est > 2 THEN 'SI'
                                      ELSE 'NO' ) ) TO ls_actualizar.
    ENDLOOP.

    MODIFY ENTITIES OF zi_profe_dm IN LOCAL MODE
        ENTITY zi_profe_dm
        UPDATE FIELDS ( pension )
        WITH ls_actualizar.

*Esta es la otra forma, en ambas se utiliza en tky
*    MODIFY ENTITIES OF zi_profe_dm IN LOCAL MODE
*    ENTITY zi_profe_dm
*    UPDATE FIELDS ( pension )
*    WITH VALUE #( FOR ls_read IN lt_readed (
*                        %tky = ls_read-%tky
*                        pension = COND #( WHEN ls_read-cant_est > 2 THEN 'SI'
*                                      ELSE 'NO' )
*                        ) ). "REPORTED DATA(ls_result). "El result data es opcional, se puede hacer de dos formas

  ENDMETHOD.

ENDCLASS.
