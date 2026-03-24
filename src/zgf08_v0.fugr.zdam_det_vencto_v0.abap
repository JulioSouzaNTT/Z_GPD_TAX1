FUNCTION ZDAM_DET_VENCTO_V0.
*"--------------------------------------------------------------------
*"*"Interface local:
*"  IMPORTING
*"     REFERENCE(I_TXJCD) TYPE  /FHG/TXJCD
*"     REFERENCE(I_TPREC) TYPE  /FHG/DAM_TPREC OPTIONAL
*"     REFERENCE(I_BUKRS) TYPE  /FHG/BUKRS OPTIONAL
*"     REFERENCE(I_BRANCH) TYPE  /FHG/J_1BBRANC_ OPTIONAL
*"  EXPORTING
*"     REFERENCE(EW_C059) TYPE  /FHG/C059
*"  EXCEPTIONS
*"      NAO_ENCONTRADO
*"--------------------------------------------------------------------

  DATA lt_c059_cache   TYPE TABLE OF /fhg/c059.
  DATA lt_range_tprec  TYPE /fhg/guias_tprec_range_tab.
  DATA lt_range_bukrs  TYPE /fhg/guias_bukrs_range_tab.
  DATA lt_range_branch TYPE /fhg/guias_branch_range_tab.
  DATA lw_range_tprec  TYPE /fhg/e_guias_tprec_range .
  DATA lw_range_bukrs  TYPE /fhg/e_guias_bukrs_range .
  DATA lw_range_branch TYPE /fhg/e_guias_branch_range.

  FIELD-SYMBOLS <lfsw_c059> TYPE /fhg/c059.

  lw_range_bukrs-sign   = 'I'              .
  lw_range_bukrs-option = 'EQ'             .
  lw_range_bukrs-low    = space            .
  APPEND lw_range_bukrs TO lt_range_bukrs  .
  lw_range_bukrs-low    = i_bukrs          .
  APPEND lw_range_bukrs TO lt_range_bukrs  .

  lw_range_branch-sign   = 'I'             .
  lw_range_branch-option = 'EQ'            .
  lw_range_branch-low    = space           .
  APPEND lw_range_branch TO lt_range_branch.
  lw_range_branch-low    = i_branch        .
  APPEND lw_range_branch TO lt_range_branch.

  lw_range_tprec-sign    = 'I'             .
  lw_range_tprec-option  = 'EQ'            .
  lw_range_tprec-low     = space           .
  APPEND lw_range_tprec  TO lt_range_tprec .
  IF i_tprec IS NOT INITIAL                .
    lw_range_tprec-low   = i_tprec        .
    APPEND lw_range_tprec TO lt_range_tprec.
  ENDIF.

  SELECT *
    FROM /fhg/c059
    INTO TABLE lt_c059_cache
    WHERE txjcd  = i_txjcd
      AND tprec  IN lt_range_tprec
      AND bukrs  IN lt_range_bukrs
      AND branch IN lt_range_branch.

  SORT lt_c059_cache BY tprec bukrs branch DESCENDING.

  LOOP AT lt_c059_cache ASSIGNING <lfsw_c059>
    WHERE txjcd = i_txjcd
    AND   tprec  IN lt_range_tprec
    AND   bukrs  IN lt_range_bukrs
    AND   branch IN lt_range_branch.

    EXIT.
  ENDLOOP.
  IF sy-subrc = 0.
    ew_c059 = <lfsw_c059>.
  ELSE.
    RAISE nao_encontrado.
  ENDIF.


ENDFUNCTION.
