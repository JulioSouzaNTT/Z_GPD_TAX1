FUNCTION ZDAM_CALCULA_LANCTO_V0.
*"--------------------------------------------------------------------
*"*"Interface local:
*"  IMPORTING
*"     REFERENCE(I_DAMID) TYPE  /FHG/TDAM-DAMID OPTIONAL
*"     REFERENCE(IW_DAM) TYPE  /FHG/TDAM OPTIONAL
*"     REFERENCE(IT_DAM_ITEM) TYPE  /FHG/TDAM_ITEM_TAB OPTIONAL
*"     REFERENCE(I_LCTID) TYPE  /FHG/LCTID OPTIONAL
*"  EXPORTING
*"     VALUE(EW_DAM) TYPE  /FHG/TDAM
*"     VALUE(EW_DADOS) TYPE  /FHG/E_PGTO_DADOS_DINAMICOS
*"     VALUE(EW_PARAMETRO) TYPE  /FHG/C021
*"  EXCEPTIONS
*"      DAM_INEXISTENTE
*"      DAM_CANCELADA
*"      LANCAMENTO_EXISTE
*"      ERRO_PARAMETRIZACAO
*"      IMPOSTO_NEGATIVO
*"--------------------------------------------------------------------
  DATA:  lw_dam      TYPE /fhg/tdam,
         lt_dam_item TYPE TABLE OF /fhg/tdam_item WITH HEADER LINE,
         lw_dados    TYPE /fhg/e_pgto_dados_dinamicos,
         l_lctid     TYPE /fhg/lctid.

  DATA lw_c059 TYPE /fhg/c059.

  "Recupera informações ----------------------------------------------
  "Dados da DAM
  IF iw_dam IS SUPPLIED.
    lw_dam = iw_dam.
  ELSE.
    SELECT SINGLE *
      FROM /fhg/tdam
      INTO lw_dam
     WHERE damid = i_damid.

    IF NOT sy-subrc IS INITIAL.
      MESSAGE e013 WITH i_damid RAISING dam_inexistente.
    ENDIF.
  ENDIF.

  IF NOT lw_dam-cancel IS INITIAL.
    MESSAGE e028 WITH lw_dam-damid RAISING dam_cancelada.
  ENDIF.

***  IF NOT lw_dam-pgtid IS INITIAL.
***    MESSAGE e031 WITH lw_dam-damid
***                      lw_dam-pgtid
***              RAISING lancamento_existe.
***  ENDIF.

  "Dados da DAM_ITEM
  IF it_dam_item IS SUPPLIED.
    lt_dam_item[] = it_dam_item[].
  ELSE.
    SELECT *
      FROM /fhg/tdam_item
      INTO TABLE lt_dam_item
     WHERE damid = i_damid.
*    IF NOT sy-subrc IS INITIAL.
*      MESSAGE e013 WITH i_damid RAISING dam_inexistente.
*    ENDIF.
  ENDIF.

* Busca  origem da primeira linha caso para identificar caso seja retido.
  READ TABLE lt_dam_item INDEX 1.
  IF sy-subrc EQ 0.
    IF lt_dam_item-oritp = 'ISSR'.
      lw_dam-tprec = 'E'.
    ENDIF.
  ENDIF.

  IF i_lctid IS INITIAL.
    PERFORM f_c021_cache USING lw_dam-bukrs
                               lw_dam-branch
                               lw_dam-txjcd
                               lw_dam-tprec.

    IF gt_c021_cache[] IS INITIAL OR gt_c021_cache-lctid IS INITIAL.
      MESSAGE e017 WITH lw_dam-txjcd RAISING erro_parametrizacao.
    ELSE.
      l_lctid = gt_c021_cache-lctid.
    ENDIF.
  ELSE.
    l_lctid = i_lctid.
  ENDIF.

  "Preenche Dados dinamicos
  "lw_dados-KUNNR. "Nº cliente 1
  "lw_dados-MATNR. "Nº do material
  "lw_dados-KTOPL. "Plano de contas
  "lw_dados-SAKNR. "Nº conta do Razão

  IF NOT lw_dam-txjcd IS INITIAL AND lw_dados-lifnr IS INITIAL.
    " Fornecedor dinâmico com base no domicílio fiscal
*    SELECT SINGLE partyp lifnr FROM /fhg/c059
*      INTO  (lw_dados-partyp, lw_dados-parid)
*      WHERE txjcd = lw_dam-txjcd.

    CALL FUNCTION '/FHG/DAM_DET_VENCTO'
      EXPORTING
        i_txjcd        = lw_dam-txjcd
        i_tprec        = lw_dam-tprec
        i_bukrs        = lw_dam-bukrs
        i_branch       = lw_dam-branch
      IMPORTING
        ew_c059        = lw_c059
      EXCEPTIONS
        nao_encontrado = 1
        OTHERS         = 2. "#EC FB_RC
                                                          "#EC CI_SUBRC

    " Ajusta LIFNR para compatibilidade
    CASE lw_dados-partyp.
      WHEN 'V' OR space.
        lw_dados-lifnr = lw_c059-lifnr.
      WHEN 'B'.
        lw_dados-bupla = lw_c059-lifnr.
      WHEN 'C'.
        lw_dados-kunnr = lw_c059-lifnr.
    ENDCASE.

  ENDIF.


  CLEAR lw_dados-princ.

  LOOP AT lt_dam_item.

    lw_dados-princ = lw_dados-princ +
                     lt_dam_item-vlrorig -
                     lt_dam_item-deducao. "Compensação - Valor Principal

    lw_dados-multa = lw_dados-multa +
                     lt_dam_item-multa. "Compensação - Valor Multa

    lw_dados-juros = lw_dados-juros +
                     lt_dam_item-cormon +
                     lt_dam_item-juros. "Compensação - Valor Juros ou Encargos

    lw_dados-taxas = lw_dados-taxas +
                     lt_dam_item-tax_emol.

  ENDLOOP.

  " Se não tem itens e tem valor no cabeçalho, usa esse mesmo
  IF lw_dados-princ IS INITIAL AND
    lw_dam-vlr_total IS NOT INITIAL.
    lw_dados-princ = lw_dam-vlr_total.
  ENDIF.

  lw_dados-princ = lw_dados-princ - lw_dam-vlr_ja_pago - lw_dam-incentivo.

  IF lw_dados-princ < 0.
    MESSAGE text-009 TYPE 'I' RAISING imposto_negativo.
  ENDIF.

  lw_dados-duedt = lw_dam-vencimento. "Data de vencimento
  lw_dados-bldat = lw_dam-budat.      "Data no documento
  lw_dados-budat = lw_dam-budat.      "Data de lançamento no documento
  "lw_dados-MONAT.                    "Mês do exercício
  "lw_dados-BLART.                    "Tipo de documento
  lw_dados-bukrs = lw_dam-bukrs.      "Empresa
  lw_dados-waers = lw_dam-waers.      "Código da moeda
  "lw_dados-BELNR.                    "Nº documento de um documento contábil
  lw_dados-xblnr = lw_dam-damid.      "Nº documento de referência
  "lw_dados-BKTXT.                    "Texto de cabeçalho de documento
  "lw_dados-AUGTX.                    "Texto de compensação
  "lw_dados-OPERA.                    "Operação de Lançamento de Documento
  "lw_dados-AKOBT.                    "Total dos lançamentos de diferença
  "lw_dados-RSTGR.                    "Motivo diferença em pagamentos

  lw_dados-zuonr = 'ISS'.
  lw_dados-bupla = lw_dam-branch.

  CONCATENATE text-007
              lw_dam-damid
         INTO lw_dados-bktxt
         SEPARATED BY space.

  MOVE: lw_dam         TO  ew_dam,
        lw_dados       TO  ew_dados,
        gt_c021_cache  TO  ew_parametro.

ENDFUNCTION.
