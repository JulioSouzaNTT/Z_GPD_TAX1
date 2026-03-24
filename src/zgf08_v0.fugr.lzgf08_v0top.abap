FUNCTION-POOL ZGF08_V0 MESSAGE-ID /FHG/DARF.

*--------------------------------------------------------------------*
* TYPES
*--------------------------------------------------------------------*
TYPE-POOLS: slis, abap, icon.

*----------------------------------------------------------------------*
* TABELAS
*----------------------------------------------------------------------*
TABLES: /fhg/tdarf,
        /fhg/tgps,
        /fhg/tdam,
        /fhg/tdam_item,
        /fhg/tgnre.

*----------------------------------------------------------------------*
* CONTROLS
*----------------------------------------------------------------------*
CONTROLS grd_item_dam TYPE TABLEVIEW USING SCREEN 7000.

*----------------------------------------------------------------------*
* TIPOS
*----------------------------------------------------------------------*

TYPES:  BEGIN OF tp_dam_periodo_header.
        INCLUDE STRUCTURE /fhg/tdam.
TYPES: selec TYPE flag,
       END OF tp_dam_periodo_header.

TYPES:  BEGIN OF tp_dam_periodo_item.
        INCLUDE STRUCTURE /fhg/tdam.
TYPES: damid_pai TYPE /fhg/tdam-damid,
       END OF tp_dam_periodo_item.

TYPES:  BEGIN OF tp_darf_periodo_header.
        INCLUDE STRUCTURE /fhg/tdarf.
TYPES: selec TYPE flag,
       END OF tp_darf_periodo_header.

TYPES:  BEGIN OF tp_darf_periodo_item.
        INCLUDE STRUCTURE /fhg/tdarf.
TYPES: darfid_pai TYPE /fhg/tdarf-darfid,
       END OF tp_darf_periodo_item.

TYPES:  BEGIN OF tp_gps_periodo_header.
        INCLUDE STRUCTURE /fhg/tgps.
TYPES: selec TYPE flag,
       END OF tp_gps_periodo_header.

TYPES:  BEGIN OF tp_gps_periodo_item.
        INCLUDE STRUCTURE /fhg/tgps.
TYPES: gpsid_pai TYPE /fhg/tgps-gpsid,
       END OF tp_gps_periodo_item.

TYPES:  BEGIN OF tp_gnre_periodo_header.
        INCLUDE STRUCTURE /fhg/tgnre.
TYPES: selec TYPE flag,
       END OF tp_gnre_periodo_header.

TYPES:  BEGIN OF tp_gnre_periodo_item.
        INCLUDE STRUCTURE /fhg/tgnre.
TYPES: gnreid_pai TYPE /fhg/tgnre-gnreid,
       END OF tp_gnre_periodo_item.

TYPES: BEGIN OF tp_set_item_saldo,
         doctp     TYPE /fhg/set_doctp,
         docid     TYPE /fhg/set_docid,
         wrbtr     TYPE /fhg/set_wrbtr, "Utilizado
         zvlr_orig TYPE /fhg/set_wrbtr, "Vlr Original (primário)
       END OF tp_set_item_saldo.

*----------------------------------------------------------------------*
* TABELAS INTERNAS E ESTRUTURAS
*----------------------------------------------------------------------*
DATA: gt_dam_periodo_header  TYPE TABLE OF tp_dam_periodo_header
                             WITH HEADER LINE,

      gt_dam_periodo_item    TYPE TABLE OF tp_dam_periodo_item
                             WITH HEADER LINE,

      gt_darf_periodo_header TYPE TABLE OF tp_darf_periodo_header
                             WITH HEADER LINE,

      gt_darf_periodo_item   TYPE TABLE OF tp_darf_periodo_item
                             WITH HEADER LINE,

      gt_gps_periodo_header  TYPE TABLE OF tp_gps_periodo_header
                             WITH HEADER LINE,

      gt_gps_periodo_item    TYPE TABLE OF tp_gps_periodo_item
                             WITH HEADER LINE,

      gt_gnre_periodo_header TYPE TABLE OF tp_gnre_periodo_header
                             WITH HEADER LINE,

      gt_gnre_periodo_item   TYPE TABLE OF tp_gnre_periodo_item
                             WITH HEADER LINE,
      gt_fieldcat            TYPE slis_t_fieldcat_alv,
      gt_sort                TYPE TABLE OF slis_sortinfo_alv,
      gt_list_top_of_page    TYPE slis_t_listheader,

      "Tabelas cache
      gt_darf_orig           TYPE TABLE OF /fhg/tdarf_orig WITH HEADER LINE,
      gt_gps_orig            TYPE TABLE OF /fhg/tgps_orig WITH HEADER LINE,
*      gt_ctxjcd              TYPE TABLE OF /fhg/c059 WITH HEADER LINE,
      gt_c019_cache          TYPE TABLE OF /fhg/c019 WITH HEADER LINE,
      gt_c020_cache          TYPE TABLE OF /fhg/c020 WITH HEADER LINE,
*      gt_c021_cache          TYPE HASHED TABLE OF /fhg/c021
*       WITH UNIQUE KEY bukrs txjcd tprec WITH HEADER LINE,
      gt_c021_cache          TYPE HASHED TABLE OF /fhg/c021
       WITH UNIQUE KEY bukrs branch txjcd tprec WITH HEADER LINE,
      gt_c024_cache          TYPE TABLE OF /fhg/c024 WITH HEADER LINE,
      gt_c617_cache          TYPE TABLE OF /fhg/c617 WITH HEADER LINE,
      gt_c023_cache          TYPE TABLE OF /fhg/c023 WITH HEADER LINE,

      gt_gps_ret             TYPE TABLE OF /fhg/tgps WITH HEADER LINE,
      gt_gps_aux             TYPE TABLE OF /fhg/tgps WITH HEADER LINE,


      gt_item_7000           TYPE TABLE OF /fhg/tdam_item WITH HEADER LINE,

      gt_ucomm               TYPE TABLE OF sy-ucomm.

* Geração de Débito para múltiplos códigos DARF
DATA t_multi_origtp TYPE /fhg/tt_multi_origtp.

*----------------------------------------------------------------------*
* VARIÁVEIS GLOBAIS
*----------------------------------------------------------------------*
DATA: v_adm_dam            TYPE flag,

      "Dados da tela 5000
      g_ucomm_5000         TYPE sy-ucomm,
      g_display_5000,
      g_commit_5000,
      g_check_data_5000,
      g_check_origem_5000,
      g_cancelou_5000,
      gv_lnanc_5000        TYPE flag,
      gv_check_gnre_5000,

      "Dados da tela 6000
      g_ucomm_6000         TYPE sy-ucomm,
      g_display_6000,
      g_commit_6000,
      g_check_data_6000,
      g_check_origem_6000,
      g_cancelou_6000,
      gv_lnanc_6000        TYPE flag,
      gv_check_gnre_6000,

      "Dados da tela 7000
      g_ucomm_7000         TYPE sy-ucomm,
      g_display_7000,
      g_commit_7000,
      g_check_data_7000,
      g_check_origem_7000,
      g_cancelou_7000,
      g_periodo_exato_7000,
      gv_lnanc_7000        TYPE flag,
      gv_check_dam_7000,

      "Dados da tela 8000
      g_ucomm_8000         TYPE sy-ucomm,
      g_display_8000,
      g_commit_8000,
      g_check_data_8000,
      g_check_origem_8000,
      g_cancelou_8000,
      g_periodo_exato_8000,
      gv_lnanc_8000        TYPE flag,
      gv_check_gps_8000,

      "Dados da tela 9000
      g_ucomm_9000         TYPE sy-ucomm,
      g_display_9000,
      g_commit_9000,
      g_check_data_9000,
      g_check_origem_9000,
      g_cancelou_9000,
      g_periodo_exato_9000,
      gv_lnanc_9000        TYPE flag,
      gv_check_darf_9000,
      g_vlr_ress_9000      TYPE /fhg/vlr_debito,
      g_tem_vlr_ress_9000  TYPE abap_bool,

      gv_so_exibe          TYPE flag,
      ok_code              TYPE sy-ucomm,
      gv_fld_focus         TYPE char50.

" Buffer com o último ID de pagamento gerado
DATA: gw_pgto     TYPE /fhg/tpgto,
      gw_pgto_cab TYPE /fhg/tpgto_cab,
      gt_pgto_cta TYPE TABLE OF /fhg/tpgto_cta,
      gt_pgto_par TYPE TABLE OF /fhg/tpgto_par.

CONTROLS tbc_5000 TYPE TABSTRIP.

* Geração de Débito para múltiplos códigos DARF
DATA recol_multi_codigo     TYPE /fhg/flag.


CONSTANTS: BEGIN OF c_tbc_guia,
             tab1 LIKE sy-ucomm VALUE 'TBC_GUIA_FC1',
             tab2 LIKE sy-ucomm VALUE 'TBC_GUIA_FC2',
           END OF c_tbc_guia.

* CONSTANTES
* Constante Objeto SNRO - ID de Controle de Crédito
CONSTANTS c_objeto_snro_concrid TYPE inri-object    VALUE '/FHG/CCID'.
CONSTANTS c_range_snro_concrid  TYPE inri-nrrangenr VALUE '01'.
* Objeto SNRO - ID de Ressarcimento
CONSTANTS c_objeto_snro_ress    TYPE inri-object    VALUE '/FHG/RESS'.
CONSTANTS c_range_snro_ress     TYPE inri-nrrangenr VALUE '00'.
* Constante Controle de Crédito - Tipo Movimento
CONSTANTS c_mov_cred_novo       TYPE /fhg/concr_mov VALUE '1'.

CONSTANTS: BEGIN OF c_tp_exec,
             automatica TYPE c VALUE 'A',
           END OF c_tp_exec.

DATA m_objeto_snro  TYPE inri-object.
DATA m_range_snro   TYPE inri-nrrangenr.

DATA: BEGIN OF g_tbc_guia,
        subscreen   LIKE sy-dynnr,
        prog        LIKE sy-repid VALUE '/FHG/SAPLGF08',
        pressed_tab LIKE sy-ucomm VALUE c_tbc_guia-tab1,
      END OF g_tbc_guia.

*----------------------------------------------------------------------*
*** Macro NUMBER_GET_NEXT
*----------------------------------------------------------------------*
*** Descrição: Obtém próximo Número do objeto SNRO informado
***
*** Parâmetros:
***   &1(entrada): Objeto SNRO
***   &2(entrada): ID do Subintervalo
***   &3(saída): retorna próximo Nº número do objeto SNRO informado
*----------------------------------------------------------------------*
DEFINE number_get_next.

  m_objeto_snro = &1.
  m_range_snro = &2.
  clear &3.

  call function 'NUMBER_GET_NEXT'
    exporting
      nr_range_nr             = m_range_snro
      object                  = m_objeto_snro
    importing
      number                  = &3
    exceptions
      interval_not_found      = 1
      number_range_not_intern = 2
      object_not_found        = 3
      quantity_is_0           = 4
      quantity_is_not_1       = 5
      interval_overflow       = 6
      buffer_overflow         = 7
      others                  = 8.
  if sy-subrc ne 0.
    clear &3.
  endif. "FIM: IF sy-subrc NE 0...

END-OF-DEFINITION. "FIM: DEFINE NUMBER_GET_NEXT...
