FUNCTION ZDAM_CANCELA_V0.
*"--------------------------------------------------------------------
*"*"Interface local:
*"  IMPORTING
*"     REFERENCE(I_DAMID) TYPE  /FHG/TDAM-DAMID
*"     REFERENCE(I_CANDAT) TYPE  /FHG/TDAM-CANDAT DEFAULT SY-DATUM
*"     REFERENCE(I_COMMIT) TYPE  FLAG DEFAULT 'X'
*"  EXCEPTIONS
*"      DAM_INEXISTENTE
*"      ERRO_CANCELAMENTO
*"      DAM_CANCELADA
*"--------------------------------------------------------------------
  DATA lw_dam TYPE /fhg/tdam.

  SELECT SINGLE *
    FROM /fhg/tdam
    INTO lw_dam
   WHERE damid = i_damid.

  IF sy-subrc <> 0.
    MESSAGE e013 WITH i_damid
      RAISING dam_inexistente.
  ENDIF.

  IF lw_dam-cancel = 'X'.
    MESSAGE e014 WITH i_damid
      RAISING dam_cancelada.
  ENDIF.

  lw_dam-cancel = 'X'.
  lw_dam-candat = i_candat.

  CALL FUNCTION '/FHG/DAM_MODIFICA'
    EXPORTING
      i_dam            = lw_dam
      i_check_data     = ''
      i_commit         = ''
      i_calc_imp       = ''
    EXCEPTIONS
      periodo_invalido = 1
      OTHERS           = 2.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
            RAISING erro_cancelamento.
  ENDIF.

  IF i_commit = 'X'.
    COMMIT WORK AND WAIT.
  ENDIF.

ENDFUNCTION.
