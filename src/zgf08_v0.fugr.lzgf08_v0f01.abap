*----------------------------------------------------------------------*
***INCLUDE LZGF08_V0F01.
*----------------------------------------------------------------------*


************************************************************************
*                            GUEPARDO                                  *
* ® FACHIN & HAUAGGE CONSULTORIA EMPRESARIAL LTDA                      *
* Todos os direitos reservados                                         *
* Software registrado no INPI número BR 51 2013 001325-9 em 11/11/2014 *
* O software somente poderá ser utilizado de acordo com o Contrato de  *
* Licença. A reprodução ou redistribuição do Software em desconformi-  *
* dade com o Contrato de Licença é expressamente proibida por lei e    *
* poderá sujeitar os infratores a graves sanções civis e criminais.    *
* Os infratores serão processados em todas as instâncias possíveis.    *
*                                                                      *
* DESCRIÇÃO: Include /FHG/LGF08F01                                     *
*            Controle e Adm. de DARF                                   *
************************************************************************
*&---------------------------------------------------------------------*
*&      Form  F_VALIDA_PERIODO_DARF
*&---------------------------------------------------------------------*
FORM f_valida_periodo_darf  TABLES   ft_darf_conc STRUCTURE /fhg/tdarf
                            USING    fw_darf TYPE /fhg/tdarf
                                     f_check_so_origem
                                     f_periodo_exato.

  RANGES lr_origid FOR /fhg/tdarf-origid.
  RANGES lr_origit FOR /fhg/tdarf-origit.

  DATA l_begda_aux TYPE sy-datum.

  "Cria ranges para restringir somente mesma origem
  IF NOT f_check_so_origem IS INITIAL.

    CLEAR lr_origid.
    lr_origid-sign = 'I'.
    lr_origid-option = 'EQ'.
    lr_origid-low = fw_darf-origid.
    APPEND lr_origid.

    CLEAR lr_origit.
    lr_origit-sign = 'I'.
    lr_origit-option = 'EQ'.
    lr_origit-low = fw_darf-origit.
    APPEND lr_origit.

  ENDIF.

  IF f_periodo_exato IS INITIAL.

    "Para os casos 1 e 2 limitar o periodo de conferencia
    "a dois anos por questoes de otimizacao.
    CALL FUNCTION '/FHG/ADD_MONTH_TO_DATE'
      EXPORTING
        months  = '-24'
        olddate = fw_darf-begda
      IMPORTING
        newdate = l_begda_aux.

*   Validacoes de periodo.

*   Caso 1:
*      Inicio antes do período
*      Final dentro do período
*      ----------|*****************|----------
*      ------|********|-----------------------
*   Caso 2:
*      Inicio antes do período
*      Final apos o período
*      ----------|*****************|----------
*      ------|************************|-------

    SELECT *
      FROM /fhg/tdarf
      INTO TABLE ft_darf_conc
     WHERE origtp = fw_darf-origtp
       AND origid IN lr_origid
       AND origit IN lr_origit
       AND begda BETWEEN l_begda_aux AND fw_darf-begda
       AND endda GT fw_darf-begda
       AND cancel EQ space
       AND bukrs  = fw_darf-bukrs
       AND branch = fw_darf-branch.                     "#EC CI_NOFIRST

*   Caso 3:
*      Inicio dentro do período
*      Final dentro do período
*      ----------|*****************|----------
*      -------------|********|----------------
*   Caso 4:
*      Inicio dentro do período
*      Final fora do período
*      ----------|*****************|----------
*      -------------|*****************|-------

    IF ft_darf_conc[] IS INITIAL.

      SELECT *
        FROM /fhg/tdarf
        INTO TABLE ft_darf_conc
       WHERE origtp = fw_darf-origtp
         AND origid IN lr_origid
         AND origit IN lr_origit
         AND begda BETWEEN fw_darf-begda AND fw_darf-endda
         AND cancel EQ space
         AND bukrs  = fw_darf-bukrs
         AND branch = fw_darf-branch.                   "#EC CI_NOFIRST

    ENDIF.

  ELSE.

    SELECT *
      FROM /fhg/tdarf
      INTO TABLE ft_darf_conc
     WHERE origtp = fw_darf-origtp
       AND origid IN lr_origid
       AND origit IN lr_origit
       AND begda  EQ fw_darf-begda
       AND endda  EQ fw_darf-endda
       AND cancel EQ space
       AND bukrs  = fw_darf-bukrs
       AND branch = fw_darf-branch.                     ""#EC CI_SUBRC

  ENDIF.

  IF NOT ( fw_darf-darfid(1) CA '$' OR fw_darf-darfid IS INITIAL ).

    DELETE ft_darf_conc[] WHERE darfid = fw_darf-darfid.

  ENDIF.

ENDFORM.                    " F_VALIDA_PERIODO

*&---------------------------------------------------------------------*
*&      Form  F_VALIDA_PERIODO_DAM
*&---------------------------------------------------------------------*
FORM f_valida_periodo_dam TABLES   ft_dam_conc STRUCTURE /fhg/tdam
                          USING    fw_dam TYPE /fhg/tdam
                                   f_check_so_origem
                                   f_periodo_exato.

  RANGES lr_origid FOR /fhg/tdam-oriid.
  RANGES lr_origit FOR /fhg/tdam-oriit.

  DATA l_begda_aux TYPE sy-datum.

  "Cria ranges para restringir somente mesma origem
  IF NOT f_check_so_origem IS INITIAL.

    CLEAR lr_origid.
    lr_origid-sign = 'I'.
    lr_origid-option = 'EQ'.
    lr_origid-low = fw_dam-oriid.
    APPEND lr_origid.

    CLEAR lr_origit.
    lr_origit-sign = 'I'.
    lr_origit-option = 'EQ'.
    lr_origit-low = fw_dam-oriit.
    APPEND lr_origit.

  ENDIF.

  IF f_periodo_exato IS INITIAL.

    "Para os casos 1 e 2 limitar o periodo de conferencia
    "a dois anos por questoes de otimizacao.
    CALL FUNCTION '/FHG/ADD_MONTH_TO_DATE'
      EXPORTING
        months  = '-24'
        olddate = fw_dam-begda
      IMPORTING
        newdate = l_begda_aux.

*   Validacoes de periodo.

*   Caso 1:
*      Inicio antes do período
*      Final dentro do período
*      ----------|*****************|----------
*      ------|********|-----------------------
*   Caso 2:
*      Inicio antes do período
*      Final apos o período
*      ----------|*****************|----------
*      ------|************************|-------

    SELECT *
      FROM /fhg/tdam
      INTO TABLE ft_dam_conc
     WHERE txjcd = fw_dam-txjcd
       AND oriid IN lr_origid
       AND oriit IN lr_origit
       AND begda BETWEEN l_begda_aux AND fw_dam-begda
       AND endda GT fw_dam-begda
       AND cancel NE 'X'
       AND bukrs  = fw_dam-bukrs
       AND branch = fw_dam-branch.                      "#EC CI_NOFIELD

*   Caso 3:
*      Inicio dentro do período
*      Final dentro do período
*      ----------|*****************|----------
*      -------------|********|----------------
*   Caso 4:
*      Inicio dentro do período
*      Final fora do período
*      ----------|*****************|----------
*      -------------|*****************|-------

    IF ft_dam_conc[] IS INITIAL.

      SELECT *
        FROM /fhg/tdam
        INTO TABLE ft_dam_conc
       WHERE txjcd = fw_dam-txjcd
         AND oriid IN lr_origid
         AND oriit IN lr_origit
         AND begda BETWEEN fw_dam-begda AND fw_dam-endda
         AND cancel NE 'X'
         AND bukrs  = fw_dam-bukrs
         AND branch = fw_dam-branch.                    "#EC CI_NOFIELD

    ENDIF.

  ELSE.

    SELECT *
     FROM /fhg/tdam
     INTO TABLE ft_dam_conc
    WHERE txjcd = fw_dam-txjcd
      AND oriid IN lr_origid
      AND oriit IN lr_origit
      AND begda EQ fw_dam-begda
      AND endda EQ fw_dam-endda
      AND cancel NE 'X'
      AND bukrs  = fw_dam-bukrs
      AND branch = fw_dam-branch.                       "#EC CI_NOFIELD

  ENDIF.

  IF NOT ( fw_dam-damid(1) CA '$' OR fw_dam-damid IS INITIAL ).

    DELETE ft_dam_conc[] WHERE damid = fw_dam-damid.

  ENDIF.

ENDFORM.                    " F_VALIDA_PERIODO

*&---------------------------------------------------------------------*
*&      Form  F_POPUP_PERIODO_DARF
*&---------------------------------------------------------------------*
FORM f_popup_periodo_darf  USING fw_darf_periodo TYPE /fhg/tdarf
                        CHANGING f_modifica.

  DATA: l_dtini(20),
        l_dtfim(20),
        l_message(200),
        l_answer.

  CLEAR f_modifica.

  WRITE:
    fw_darf_periodo-begda TO l_dtini,
    fw_darf_periodo-endda TO l_dtfim.

  CALL FUNCTION 'FORMAT_MESSAGE'
    EXPORTING
      id        = '/FHG/DARF'
      lang      = sy-langu
      no        = '001'
      v1        = fw_darf_periodo-darfid
      v2        = l_dtini
      v3        = l_dtfim
      v4        = space
    IMPORTING
      msg       = l_message
    EXCEPTIONS
      not_found = 1
      OTHERS    = 2.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  CONCATENATE l_message
              text-002
         INTO l_message
    SEPARATED BY space.

  CALL FUNCTION 'POPUP_TO_CONFIRM'
    EXPORTING
      titlebar              = text-000
      text_question         = l_message
      icon_button_1         = 'ICON_OKAY'
      icon_button_2         = 'ICON_CANCEL'
      display_cancel_button = ' '
    IMPORTING
      answer                = l_answer
    EXCEPTIONS
      text_not_found        = 1
      OTHERS                = 2.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  IF l_answer = '1'.
    f_modifica = 'X'.
  ENDIF.

ENDFORM.                    " F_POPUP_PERIODO_DARF

*&---------------------------------------------------------------------*
*&      Form  F_POPUP_PERIODO_DAM
*&---------------------------------------------------------------------*
FORM f_popup_periodo_dam USING fw_dam_periodo TYPE /fhg/tdam
                      CHANGING f_modifica.

  DATA: l_dtini(20),
        l_dtfim(20),
        l_message(200),
        l_answer.

  CLEAR f_modifica.

  WRITE:
    fw_dam_periodo-begda TO l_dtini,
    fw_dam_periodo-endda TO l_dtfim.

  CALL FUNCTION 'FORMAT_MESSAGE'
    EXPORTING
      id        = '/FHG/DARF'
      lang      = sy-langu
      no        = '012'
      v1        = fw_dam_periodo-damid
      v2        = l_dtini
      v3        = l_dtfim
      v4        = space
    IMPORTING
      msg       = l_message
    EXCEPTIONS
      not_found = 1
      OTHERS    = 2.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  CONCATENATE l_message
              text-002
         INTO l_message
    SEPARATED BY space.

  CALL FUNCTION 'POPUP_TO_CONFIRM'
    EXPORTING
      titlebar              = text-000
      text_question         = l_message
      icon_button_1         = 'ICON_OKAY'
      icon_button_2         = 'ICON_CANCEL'
      display_cancel_button = ' '
    IMPORTING
      answer                = l_answer
    EXCEPTIONS
      text_not_found        = 1
      OTHERS                = 2.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  IF l_answer = '1'.
    f_modifica = 'X'.
  ENDIF.

ENDFORM.                    " F_POPUP_PERIODO_DAM

*&---------------------------------------------------------------------*
*&      Form  F_CHECK_PER_DARF_INICIA
*&---------------------------------------------------------------------*
FORM f_check_per_darf_inicia .

  REFRESH:
    gt_darf_periodo_header,
    gt_darf_periodo_item.

ENDFORM.                    " F_CHECK_PER_DARF_INICIA

*&---------------------------------------------------------------------*
*&      Form  F_CHECK_PER_DAM_INICIA
*&---------------------------------------------------------------------*
FORM f_check_per_dam_inicia .

  REFRESH:
    gt_dam_periodo_header,
    gt_dam_periodo_item.

ENDFORM.                    " F_CHECK_PER_DAM_INICIA

*&---------------------------------------------------------------------*
*&      Form  F_CHECK_PER_DARF_INSERE
*&---------------------------------------------------------------------*
FORM f_check_per_darf_insere TABLES ft_darf_periodo STRUCTURE /fhg/tdarf
                              USING fw_darf TYPE /fhg/tdarf.

  DATA lw_darf TYPE /fhg/tdarf.

  CLEAR gt_darf_periodo_header.

  MOVE-CORRESPONDING fw_darf TO gt_darf_periodo_header.

  gt_darf_periodo_header-selec = 'X'.

  APPEND gt_darf_periodo_header.

  LOOP AT ft_darf_periodo INTO lw_darf.

    CLEAR gt_darf_periodo_item.
    MOVE-CORRESPONDING lw_darf TO gt_darf_periodo_item.
    gt_darf_periodo_item-darfid_pai = fw_darf-darfid.
    APPEND gt_darf_periodo_item.

  ENDLOOP.

ENDFORM.                    " F_CHECK_PER_DARF_

*&---------------------------------------------------------------------*
*&      Form  F_CHECK_PER_DAM_INSERE
*&---------------------------------------------------------------------*
FORM f_check_per_dam_insere TABLES ft_dam_periodo STRUCTURE /fhg/tdam
                             USING fw_dam TYPE /fhg/tdam.

  DATA lw_dam TYPE /fhg/tdam.

  CLEAR gt_dam_periodo_header.

  MOVE-CORRESPONDING fw_dam TO gt_dam_periodo_header.
  gt_dam_periodo_header-selec = 'X'.
  APPEND gt_dam_periodo_header.

  LOOP AT ft_dam_periodo INTO lw_dam.

    CLEAR gt_dam_periodo_item.
    MOVE-CORRESPONDING lw_dam TO gt_dam_periodo_item.
    gt_dam_periodo_item-damid_pai = fw_dam-damid.
    APPEND gt_dam_periodo_item.

  ENDLOOP.

ENDFORM.                    " F_CHECK_PER_DAM_

*&---------------------------------------------------------------------*
*&      Form  F_CHECK_PER_DARF_INTERAGE
*&---------------------------------------------------------------------*
FORM f_check_per_darf_interage.

  DATA: lw_layout  TYPE slis_layout_alv,
        lw_keyinfo TYPE slis_keyinfo_alv,
        lt_events  TYPE slis_t_event,
        lw_event   TYPE slis_alv_event.

  PERFORM f_check_per_darf_fieldcat.

  lw_layout-box_fieldname = 'SELEC'.
  lw_layout-box_tabname = 'GT_DARF_PERIODO_HEADER'.

  lw_keyinfo-header01 = 'DARFID'.
  lw_keyinfo-item01   = 'DARFID_PAI'.

  CALL FUNCTION 'REUSE_ALV_EVENTS_GET'
  "EXPORTING
  "I_LIST_TYPE         = 0
    IMPORTING
      et_events       = lt_events
    EXCEPTIONS
      list_type_wrong = 1
      OTHERS          = 2.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  READ TABLE lt_events WITH KEY name =  slis_ev_top_of_page
                           INTO lw_event.

  IF sy-subrc = 0.
    MOVE 'TOP_OF_PAGE_PERIODO' TO lw_event-form.
    MOVE slis_ev_top_of_page TO lw_event-name.
    APPEND lw_event TO lt_events.
  ENDIF.

  PERFORM f_check_per_top_of_page.

  CALL FUNCTION 'REUSE_ALV_HIERSEQ_LIST_DISPLAY'
    EXPORTING
      "I_INTERFACE_CHECK              = ' '
      i_callback_program       = '/FHG/SAPLGF08'
      i_callback_pf_status_set = 'STATUS_SET_PERIODO'
      i_callback_user_command  = 'USER_COMMAND_PERIODO'
      is_layout                = lw_layout
      it_fieldcat              = gt_fieldcat
      "IT_EXCLUDING                   =
      "IT_SPECIAL_GROUPS              =
      "IT_SORT                        =
      "IT_FILTER                      =
      "IS_SEL_HIDE                    =
      i_screen_start_column    = 3
      i_screen_start_line      = 3
      i_screen_end_column      = 120
      i_screen_end_line        = 20
      "I_DEFAULT                      = 'X'
      "I_SAVE                         = ' '
      "IS_VARIANT                     =
      it_events                = lt_events
      "IT_EVENT_EXIT                  =
      i_tabname_header         = 'GT_DARF_PERIODO_HEADER'
      i_tabname_item           = 'GT_DARF_PERIODO_ITEM'
      "I_STRUCTURE_NAME_HEADER        =
      "I_STRUCTURE_NAME_ITEM          =
      is_keyinfo               = lw_keyinfo
      "IS_PRINT                       =
      "IS_REPREP_ID                   =
      "I_BYPASSING_BUFFER             =
      "I_BUFFER_ACTIVE                =
      "IR_SALV_HIERSEQ_ADAPTER        =
      "IT_EXCEPT_QINFO                =
      "I_SUPPRESS_EMPTY_DATA          = ABAP_FALSE
      "IMPORTING
      "E_EXIT_CAUSED_BY_CALLER        =
      "ES_EXIT_CAUSED_BY_USER         =
    TABLES
      t_outtab_header          = gt_darf_periodo_header
      t_outtab_item            = gt_darf_periodo_item
    EXCEPTIONS
      program_error            = 1
      OTHERS                   = 2.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.                    " F_CHECK_PER_DARF_INTERAGE

*&---------------------------------------------------------------------*
*&      Form  F_CHECK_PER_DAM_INTERAGE
*&---------------------------------------------------------------------*
FORM f_check_per_dam_interage.

  DATA: lw_layout  TYPE slis_layout_alv,
        lw_keyinfo TYPE slis_keyinfo_alv,
        lt_events  TYPE slis_t_event,
        lw_event   TYPE slis_alv_event.

  PERFORM f_check_per_dam_fieldcat.

  lw_layout-box_fieldname = 'SELEC'.
  lw_layout-box_tabname = 'GT_DAM_PERIODO_HEADER'.

  lw_keyinfo-header01 = 'DAMID'.
  lw_keyinfo-item01   = 'DAMID_PAI'.

  CALL FUNCTION 'REUSE_ALV_EVENTS_GET'
  "EXPORTING
  "I_LIST_TYPE           = 0
    IMPORTING
      et_events       = lt_events
    EXCEPTIONS
      list_type_wrong = 1
      OTHERS          = 2.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  READ TABLE lt_events WITH KEY name =  slis_ev_top_of_page
                       INTO lw_event.
  IF sy-subrc = 0.
    MOVE 'TOP_OF_PAGE_PERIODO' TO lw_event-form.
    MOVE slis_ev_top_of_page TO lw_event-name.
    APPEND lw_event TO lt_events.
  ENDIF.

  PERFORM f_check_per_top_of_page.

  CALL FUNCTION 'REUSE_ALV_HIERSEQ_LIST_DISPLAY'
    EXPORTING
      "I_INTERFACE_CHECK              = ' '
      i_callback_program       = '/FHG/SAPLGF08'
      i_callback_pf_status_set = 'STATUS_SET_PERIODO'
      i_callback_user_command  = 'USER_COMMAND_PERIODO'
      is_layout                = lw_layout
      it_fieldcat              = gt_fieldcat
      "IT_EXCLUDING                   =
      "IT_SPECIAL_GROUPS              =
      "IT_SORT                        =
      "IT_FILTER                      =
      "IS_SEL_HIDE                    =
      i_screen_start_column    = 3
      i_screen_start_line      = 3
      i_screen_end_column      = 120
      i_screen_end_line        = 20
      "I_DEFAULT                      = 'X'
      "I_SAVE                         = ' '
      "IS_VARIANT                     =
      it_events                = lt_events
      "IT_EVENT_EXIT                  =
      i_tabname_header         = 'GT_DAM_PERIODO_HEADER'
      i_tabname_item           = 'GT_DAM_PERIODO_ITEM'
      "I_STRUCTURE_NAME_HEADER        =
      "I_STRUCTURE_NAME_ITEM          =
      is_keyinfo               = lw_keyinfo
      "IS_PRINT                       =
      "IS_REPREP_ID                   =
      "I_BYPASSING_BUFFER             =
      "I_BUFFER_ACTIVE                =
      "IR_SALV_HIERSEQ_ADAPTER        =
      "IT_EXCEPT_QINFO                =
      "I_SUPPRESS_EMPTY_DATA          = ABAP_FALSE
      "IMPORTING
      "E_EXIT_CAUSED_BY_CALLER        =
      "ES_EXIT_CAUSED_BY_USER         =
    TABLES
      t_outtab_header          = gt_dam_periodo_header
      t_outtab_item            = gt_dam_periodo_item
    EXCEPTIONS
      program_error            = 1
      OTHERS                   = 2.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.                    " F_CHECK_PER_DAM_INTERAGE

*&---------------------------------------------------------------------*
*&      Form  F_CHECK_PER_DARF_FIELDCAT
*&---------------------------------------------------------------------*
FORM f_check_per_darf_fieldcat.

  DATA l_prog TYPE sy-cprog.

  l_prog = sy-cprog.

  REFRESH gt_fieldcat.

  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      i_program_name         = l_prog
      i_internal_tabname     = 'GT_DARF_PERIODO_HEADER'
      i_structure_name       = '/FHG/TDARF'
    CHANGING
      ct_fieldcat            = gt_fieldcat
    EXCEPTIONS
      inconsistent_interface = 1
      program_error          = 2
      OTHERS                 = 3.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      i_program_name         = l_prog
      i_internal_tabname     = 'GT_DARF_PERIODO_ITEM'
      i_structure_name       = '/FHG/TDARF'
    CHANGING
      ct_fieldcat            = gt_fieldcat
    EXCEPTIONS
      inconsistent_interface = 1
      program_error          = 2
      OTHERS                 = 3.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.                    " F_CHECK_PER_DARF_FIELDCAT

*&---------------------------------------------------------------------*
*&      Form  F_CHECK_PER_DAM_FIELDCAT
*&---------------------------------------------------------------------*
FORM f_check_per_dam_fieldcat.

  DATA l_prog TYPE sy-cprog.

  l_prog = sy-cprog.

  REFRESH gt_fieldcat.

  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      i_program_name         = l_prog
      i_internal_tabname     = 'GT_DAM_PERIODO_HEADER'
      i_structure_name       = '/FHG/TDAM'
    CHANGING
      ct_fieldcat            = gt_fieldcat
    EXCEPTIONS
      inconsistent_interface = 1
      program_error          = 2
      OTHERS                 = 3.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      i_program_name         = l_prog
      i_internal_tabname     = 'GT_DAM_PERIODO_ITEM'
      i_structure_name       = '/FHG/TDAM'
    CHANGING
      ct_fieldcat            = gt_fieldcat
    EXCEPTIONS
      inconsistent_interface = 1
      program_error          = 2
      OTHERS                 = 3.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.                    " F_CHECK_PER_DAM_FIELDCAT

*&---------------------------------------------------------------------*
*&      Form  STATUS_SET_PERIODO
*&---------------------------------------------------------------------*
FORM status_set_periodo USING ft_extab TYPE slis_t_extab.   "#EC CALLED

  SET PF-STATUS 'STANDARD_PERIODO' EXCLUDING ft_extab.

ENDFORM.                    "STATUS_SET

*&---------------------------------------------------------------------*
*&      Form  USER_COMMAND_PERIODO
*&---------------------------------------------------------------------*
FORM user_command_periodo USING f_ucomm     TYPE sy-ucomm
                                fw_selfield TYPE slis_selfield. "#EC CALLED

  CASE f_ucomm.
    WHEN 'CONFIRMAR'.
      LEAVE TO SCREEN 0.
  ENDCASE.

ENDFORM.                    "USER_COMMAND_PERIODO
*&---------------------------------------------------------------------*
*&      Form  F_DARFID_FAKE
*&---------------------------------------------------------------------*
FORM f_darfid_fake TABLES ft_darf STRUCTURE /fhg/tdarf.

  FIELD-SYMBOLS <lfsw_darf> TYPE /fhg/tdarf.

  DATA l_darfid(9) TYPE n.

  LOOP AT ft_darf ASSIGNING <lfsw_darf>.

    IF <lfsw_darf>-darfid IS INITIAL.

      ADD 1 TO l_darfid.

      CONCATENATE '$' l_darfid INTO <lfsw_darf>-darfid.

    ENDIF.

  ENDLOOP.

ENDFORM.                    " F_DARFID_FAKE

*&---------------------------------------------------------------------*
*&      Form  F_DAMID_FAKE
*&---------------------------------------------------------------------*
FORM f_damid_fake TABLES ft_dam STRUCTURE /fhg/tdam.

  FIELD-SYMBOLS <lfsw_dam> TYPE /fhg/tdam.

  DATA l_damid(9) TYPE n.

  LOOP AT ft_dam ASSIGNING <lfsw_dam>.

    IF <lfsw_dam>-damid IS INITIAL.
      ADD 1 TO l_damid.
      CONCATENATE '$' l_damid INTO <lfsw_dam>-damid.
    ENDIF.

  ENDLOOP.

ENDFORM.                    " F_DAMID_FAKE

*&---------------------------------------------------------------------*
*&      Form  TOP_OF_PAGE_PERIODO
*&---------------------------------------------------------------------*
FORM top_of_page_periodo.                                   "#EC CALLED

  CALL FUNCTION 'REUSE_ALV_COMMENTARY_WRITE'
    EXPORTING
      it_list_commentary = gt_list_top_of_page.

ENDFORM.                    "TOP_OF_PAGE_PERIODO

*&---------------------------------------------------------------------*
*&      Form  F_CHECK_PER_TOP_OF_PAGE
*&---------------------------------------------------------------------*
FORM f_check_per_top_of_page.

  DATA lw_listheader TYPE slis_listheader.

  REFRESH gt_list_top_of_page.

  CLEAR lw_listheader.
  lw_listheader-typ  = 'H'.
  lw_listheader-info = text-001.
  APPEND lw_listheader TO gt_list_top_of_page.

  CLEAR lw_listheader.
  lw_listheader-typ  = 'A'.
  lw_listheader-info = text-003.
  APPEND lw_listheader TO gt_list_top_of_page.

  CLEAR lw_listheader.
  lw_listheader-typ  = 'A'.
  lw_listheader-info = text-004.
  APPEND lw_listheader TO gt_list_top_of_page.

ENDFORM.                    " F_CHECK_PER_TOP_OF_PAGE

*&---------------------------------------------------------------------*
*&      Form  F_CODIGO_RECEITA_DARF
*&---------------------------------------------------------------------*
FORM f_codigo_receita_darf  CHANGING fw_darf TYPE /fhg/tdarf.

  PERFORM f_darf_orig_cache USING fw_darf-origtp.

  IF gt_darf_orig-receita IS INITIAL.
    fw_darf-receita = gt_darf_orig-origtp(4).
  ELSE.
    fw_darf-receita = gt_darf_orig-receita.
  ENDIF.

ENDFORM.                    " F_CODIGO_RECEITA_DARF

*&---------------------------------------------------------------------*
*&      Form  F_DARF_ORIG_CACHE
*&---------------------------------------------------------------------*
FORM f_darf_orig_cache USING f_origtp TYPE /fhg/tdarf_orig-origtp.

  CLEAR gt_darf_orig.

  READ TABLE gt_darf_orig WITH KEY origtp = f_origtp
                          BINARY SEARCH.

  IF sy-subrc NE 0.

    SELECT SINGLE *
      FROM /fhg/tdarf_orig
      INTO gt_darf_orig
     WHERE origtp = f_origtp.

    IF sy-subrc IS INITIAL.
      APPEND gt_darf_orig.
      SORT gt_darf_orig BY origtp.
    ENDIF.

  ENDIF.

ENDFORM.                    " F_DARF_ORIG_CACHE

**&---------------------------------------------------------------------*
**&      Form  F_DAM_TXJCD_CACHE
**&---------------------------------------------------------------------*
*FORM f_dam_txjcd_cache  USING f_txjcd TYPE /fhg/c059-txjcd.
*
*  CLEAR gt_ctxjcd.
*
*  READ TABLE gt_ctxjcd WITH KEY txjcd = f_txjcd
*                       BINARY SEARCH.
*  IF sy-subrc NE 0.
*
*    SELECT SINGLE *
*      FROM /fhg/c059
*      INTO gt_ctxjcd
*     WHERE txjcd = f_txjcd.
*
*    IF sy-subrc IS INITIAL.
*      APPEND gt_ctxjcd.
*      SORT gt_ctxjcd BY txjcd.
*    ENDIF.
*
*  ENDIF.
*
*ENDFORM.                    " F_DAM_TXJCD_CACHE

*&---------------------------------------------------------------------*
*&      Form  f_valida_periodo_gps
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->ft_gps_conc         text
*      -->fw_gps              text
*      -->f_check_so_origem  text
*----------------------------------------------------------------------*
FORM f_valida_periodo_gps  TABLES ft_gps_conc STRUCTURE /fhg/tgps
                            USING fw_gps TYPE /fhg/tgps
                                  f_check_so_origem
                                  f_periodo_exato.

  RANGES: lr_oriid FOR /fhg/tgps-oriid,
          lr_oriit FOR /fhg/tgps-oriit,
          lr_forn  FOR /fhg/tgps-fornecedor.

  DATA l_begda_aux TYPE sy-datum.

  "Cria ranges para restringir somente mesma origem
  IF NOT f_check_so_origem IS INITIAL.

    CLEAR lr_oriid.
    lr_oriid-sign = 'I'.
    lr_oriid-option = 'EQ'.
    lr_oriid-low = fw_gps-oriid.
    APPEND lr_oriid.

    CLEAR lr_oriit.
    lr_oriit-sign = 'I'.
    lr_oriit-option = 'EQ'.
    lr_oriit-low = fw_gps-oriit.
    APPEND lr_oriit.

    CLEAR lr_forn.
    lr_forn-sign = 'I'.
    lr_forn-option = 'EQ'.
    lr_forn-low = fw_gps-fornecedor.
    APPEND lr_forn.

  ENDIF.

  IF f_periodo_exato IS INITIAL.

    "Para os casos 1 e 2 limitar o periodo de conferencia
    "a dois anos por questoes de otimizacao.
    CALL FUNCTION '/FHG/ADD_MONTH_TO_DATE'
      EXPORTING
        months  = '-24'
        olddate = fw_gps-begda
      IMPORTING
        newdate = l_begda_aux.

*  Validacoes de periodo.

*  Caso 1:
*     Inicio antes do período
*     Final dentro do período
*     ----------|*****************|----------
*     ------|********|-----------------------
*  Caso 2:
*     Inicio antes do período
*     Final apos o período
*     ----------|*****************|----------
*     ------|************************|-------

    SELECT *
      FROM /fhg/tgps
      INTO TABLE ft_gps_conc
     WHERE oritp = fw_gps-oritp
       AND oriid IN lr_oriid
       AND oriit IN lr_oriit
       AND begda BETWEEN l_begda_aux AND fw_gps-begda
       AND endda GT fw_gps-begda
       AND cancel EQ ' '
       AND bukrs  = fw_gps-bukrs
       AND branch = fw_gps-branch
       AND fornecedor IN lr_forn.                       "#EC CI_NOFIELD

*  Caso 3:
*     Inicio dentro do período
*     Final dentro do período
*     ----------|*****************|----------
*     -------------|********|----------------
*  Caso 4:
*     Inicio dentro do período
*     Final fora do período
*     ----------|*****************|----------
*     -------------|*****************|-------

    IF ft_gps_conc[] IS INITIAL.

      SELECT *
        FROM /fhg/tgps
        INTO TABLE ft_gps_conc
       WHERE oritp = fw_gps-oritp
         AND oriid IN lr_oriid
         AND oriit IN lr_oriit
         AND begda BETWEEN fw_gps-begda AND fw_gps-endda
         AND cancel EQ ' '
         AND fornecedor IN lr_forn
         AND bukrs  = fw_gps-bukrs
         AND branch = fw_gps-branch.                    "#EC CI_NOFIELD

    ENDIF.

  ELSE.

    SELECT *
     FROM /fhg/tgps
     INTO TABLE ft_gps_conc
    WHERE oritp = fw_gps-oritp
      AND oriid IN lr_oriid
      AND oriit IN lr_oriit
      AND begda EQ fw_gps-begda
      AND endda EQ fw_gps-endda
      AND cancel EQ ' '
      AND fornecedor IN lr_forn
      AND bukrs  = fw_gps-bukrs
      AND branch = fw_gps-branch.                       "#EC CI_NOFIELD

  ENDIF.

  IF NOT ( fw_gps-gpsid(1) CA '$' OR fw_gps-gpsid IS INITIAL ).

    DELETE ft_gps_conc[] WHERE gpsid = fw_gps-gpsid.

  ENDIF.

ENDFORM.                    " F_VALIDA_PERIODO_GPS

*&---------------------------------------------------------------------*
*&      Form  F_POPUP_PERIODO_GPS
*&---------------------------------------------------------------------*
FORM f_popup_periodo_gps   USING fw_gps_periodo TYPE /fhg/tgps
                        CHANGING f_modifica.

  DATA: l_dtini(20),
        l_dtfim(20),
        l_message(200),
        l_answer.

  CLEAR f_modifica.

  WRITE:
    fw_gps_periodo-begda TO l_dtini,
    fw_gps_periodo-endda TO l_dtfim.

  CALL FUNCTION 'FORMAT_MESSAGE'
    EXPORTING
      id        = '/FHG/DARF'
      lang      = sy-langu
      no        = '008'
      v1        = fw_gps_periodo-gpsid
      v2        = l_dtini
      v3        = l_dtfim
      v4        = space
    IMPORTING
      msg       = l_message
    EXCEPTIONS
      not_found = 1
      OTHERS    = 2.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  CONCATENATE l_message
              text-002
         INTO l_message
    SEPARATED BY space.

  CALL FUNCTION 'POPUP_TO_CONFIRM'
    EXPORTING
      titlebar              = text-000
      text_question         = l_message
      icon_button_1         = 'ICON_OKAY'
      icon_button_2         = 'ICON_CANCEL'
      display_cancel_button = ' '
    IMPORTING
      answer                = l_answer
    EXCEPTIONS
      text_not_found        = 1
      OTHERS                = 2.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  IF l_answer = '1'.
    f_modifica = 'X'.
  ENDIF.

ENDFORM.                    " F_POPUP_PERIODO_GPS

*&---------------------------------------------------------------------*
*&      Form  F_GPSID_FAKE
*&---------------------------------------------------------------------*
FORM f_gpsid_fake TABLES ft_gps STRUCTURE /fhg/tgps.

  FIELD-SYMBOLS <lfsw_gps> TYPE /fhg/tgps.

  DATA l_gpsid(9) TYPE n.

  LOOP AT ft_gps ASSIGNING <lfsw_gps>.

    IF <lfsw_gps>-gpsid IS INITIAL.

      ADD 1 TO l_gpsid.

      CONCATENATE '$' l_gpsid INTO <lfsw_gps>-gpsid.

    ENDIF.

  ENDLOOP.

ENDFORM.                    " F_GPSID_FAKE

*&---------------------------------------------------------------------*
*&      Form  F_CHECK_PER_GPS_INICIA
*&---------------------------------------------------------------------*
FORM f_check_per_gps_inicia.

  REFRESH:
    gt_gps_periodo_header,
    gt_gps_periodo_item.

ENDFORM.                    " F_CHECK_PER_GPS_INICIA

*&---------------------------------------------------------------------*
*&      Form  F_CHECK_PER_GPS_INSERE
*&---------------------------------------------------------------------*
FORM f_check_per_gps_insere TABLES ft_gps_periodo STRUCTURE /fhg/tgps
                             USING fw_gps TYPE /fhg/tgps.

  DATA lw_gps TYPE /fhg/tgps.

  CLEAR gt_gps_periodo_header.

  MOVE-CORRESPONDING fw_gps TO gt_gps_periodo_header.

  gt_gps_periodo_header-selec = 'X'.

  APPEND gt_gps_periodo_header.

  LOOP AT ft_gps_periodo INTO lw_gps.

    CLEAR gt_gps_periodo_item.
    MOVE-CORRESPONDING lw_gps TO gt_gps_periodo_item.
    gt_gps_periodo_item-gpsid_pai = fw_gps-gpsid.
    APPEND gt_gps_periodo_item.

  ENDLOOP.

ENDFORM.                    " F_CHECK_PER_INSERE

*&---------------------------------------------------------------------*
*&      Form  F_CHECK_PER_GPS_INTERAGE
*&---------------------------------------------------------------------*
FORM f_check_per_gps_interage .

  DATA: lw_layout  TYPE slis_layout_alv,
        lw_keyinfo TYPE slis_keyinfo_alv,
        lt_events  TYPE slis_t_event,
        lw_event   TYPE slis_alv_event.

  PERFORM f_check_per_gps_fieldcat.

  lw_layout-box_fieldname = 'SELEC'.
  lw_layout-box_tabname = 'GT_GPS_PERIODO_HEADER'.

  lw_keyinfo-header01 = 'GPSID'.
  lw_keyinfo-item01   = 'GPSID_PAI'.

  CALL FUNCTION 'REUSE_ALV_EVENTS_GET'
  "EXPORTING
  "I_LIST_TYPE           = 0
    IMPORTING
      et_events       = lt_events
    EXCEPTIONS
      list_type_wrong = 1
      OTHERS          = 2.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  READ TABLE lt_events WITH KEY name =  slis_ev_top_of_page
                       INTO lw_event
                       BINARY SEARCH.

  IF sy-subrc = 0.
    MOVE 'TOP_OF_PAGE_PERIODO' TO lw_event-form.
    MOVE slis_ev_top_of_page TO lw_event-name.
    APPEND lw_event TO lt_events.
  ENDIF.

  PERFORM f_check_per_top_of_page.

  CALL FUNCTION 'REUSE_ALV_HIERSEQ_LIST_DISPLAY'
    EXPORTING
      "I_INTERFACE_CHECK              = ' '
      i_callback_program       = '/FHG/SAPLGF08'
      i_callback_pf_status_set = 'STATUS_SET_PERIODO'
      i_callback_user_command  = 'USER_COMMAND_PERIODO'
      is_layout                = lw_layout
      it_fieldcat              = gt_fieldcat
      "IT_EXCLUDING                   =
      "IT_SPECIAL_GROUPS              =
      "IT_SORT                        =
      "IT_FILTER                      =
      "IS_SEL_HIDE                    =
      i_screen_start_column    = 3
      i_screen_start_line      = 3
      i_screen_end_column      = 120
      i_screen_end_line        = 20
      "I_DEFAULT                      = 'X'
      "I_SAVE                         = ' '
      "IS_VARIANT                     =
      it_events                = lt_events
      "IT_EVENT_EXIT                  =
      i_tabname_header         = 'GT_GPS_PERIODO_HEADER'
      i_tabname_item           = 'GT_GPS_PERIODO_ITEM'
      "I_STRUCTURE_NAME_HEADER        =
      "I_STRUCTURE_NAME_ITEM          =
      is_keyinfo               = lw_keyinfo
      "IS_PRINT                       =
      "IS_REPREP_ID                   =
      "I_BYPASSING_BUFFER             =
      "I_BUFFER_ACTIVE                =
      "IR_SALV_HIERSEQ_ADAPTER        =
      "IT_EXCEPT_QINFO                =
      "I_SUPPRESS_EMPTY_DATA          = ABAP_FALSE
      "IMPORTING
      "E_EXIT_CAUSED_BY_CALLER        =
      "ES_EXIT_CAUSED_BY_USER         =
    TABLES
      t_outtab_header          = gt_gps_periodo_header
      t_outtab_item            = gt_gps_periodo_item
    EXCEPTIONS
      program_error            = 1
      OTHERS                   = 2.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.                    " F_CHECK_PER_GPS_INTERAGE

*&---------------------------------------------------------------------*
*&      Form  F_CHECK_PER_GPS_FIELDCAT
*&---------------------------------------------------------------------*
FORM f_check_per_gps_fieldcat.

  DATA l_prog TYPE sy-cprog.

  l_prog = sy-cprog.

  REFRESH gt_fieldcat.

  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      i_program_name         = l_prog
      i_internal_tabname     = 'GT_GPS_PERIODO_HEADER'
      i_structure_name       = '/FHG/TGPS'
    CHANGING
      ct_fieldcat            = gt_fieldcat
    EXCEPTIONS
      inconsistent_interface = 1
      program_error          = 2
      OTHERS                 = 3.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      i_program_name         = l_prog
      i_internal_tabname     = 'GT_GPS_PERIODO_ITEM'
      i_structure_name       = '/FHG/TGPS'
    CHANGING
      ct_fieldcat            = gt_fieldcat
    EXCEPTIONS
      inconsistent_interface = 1
      program_error          = 2
      OTHERS                 = 3.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.                    " F_CHECK_PER_GPS_FIELDCAT

*&---------------------------------------------------------------------*
*&      Form  F_IMPRIMIR_DARF
*&---------------------------------------------------------------------*
FORM f_imprimir_darf  USING fw_darf TYPE /fhg/tdarf.

  DATA lt_darf TYPE TABLE OF /fhg/tdarf.

  APPEND fw_darf TO lt_darf.

  CALL FUNCTION '/FHG/DARF_IMPRIME_INTERNO'
    TABLES
      it_darf             = lt_darf
    EXCEPTIONS
      darf_inexistente    = 1
      erro_smartform      = 2
      impressao_cancelada = 3
      OTHERS              = 4.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE 'I' NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.                    " F_IMPRIMIR_DARF

*&---------------------------------------------------------------------*
*&      Form  F_IMPRIMIR_DAM
*&---------------------------------------------------------------------*
FORM f_imprimir_dam TABLES ft_dam_item STRUCTURE /fhg/tdam_item
                     USING fw_dam      TYPE /fhg/tdam.

  DATA: lt_dam      TYPE TABLE OF /fhg/tdam,
        lt_dam_item TYPE TABLE OF /fhg/tdam_item.

  APPEND fw_dam TO lt_dam.
  APPEND LINES OF ft_dam_item TO lt_dam_item.

  CALL FUNCTION '/FHG/DAM_IMPRIME_INTERNO'
    TABLES
      it_dam              = lt_dam
      it_dam_item         = lt_dam_item
    EXCEPTIONS
      dam_inexistente     = 1
      erro_smartform      = 2
      impressao_cancelada = 3
      OTHERS              = 4.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE 'I' NUMBER sy-msgno
       WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.                    " F_IMPRIMIR_DAM

*&---------------------------------------------------------------------*
*&      Form  F_SALVAR_DARF
*&---------------------------------------------------------------------*
FORM f_salvar_darf USING fw_darf TYPE /fhg/tdarf
                         f_fecha_tela.

  DATA lt_darf_aux TYPE TABLE OF /fhg/tdarf WITH HEADER LINE.

  DATA: l_data_str1(15),
        l_data_str2(15),
        l_tpvnc         TYPE /fhg/tpvnc,
        l_zfbdt         TYPE datum.

*  IF NOT g_check_data_9000 IS INITIAL.
*
*    PERFORM f_valida_periodo_darf
*     TABLES lt_darf_aux
*      USING fw_darf
*            g_check_origem_9000
*            g_periodo_exato_9000.
*
*    IF NOT lt_darf_aux[] IS INITIAL.
*
*      READ TABLE lt_darf_aux INDEX 1.
*
*      CHECK sy-subrc = 0.
*
*      WRITE lt_darf_aux-begda TO l_data_str1.
*      WRITE lt_darf_aux-endda TO l_data_str2.
*
*      MESSAGE w001
*        WITH lt_darf_aux-darfid
*             l_data_str1
*             l_data_str2.
*
*    ENDIF.
*
*  ENDIF.

  PERFORM f_seleciona_t_darf USING fw_darf-darfid
                                   gv_check_darf_9000.

  IF gv_check_darf_9000 IS INITIAL.

    CALL FUNCTION '/FHG/DARF_INSERE'
      EXPORTING
        i_darf            = fw_darf
        i_check_data      = space
        i_check_so_origem = space
        i_commit          = ''
      IMPORTING
        e_darfid          = fw_darf-darfid
      EXCEPTIONS
        periodo_invalido  = 1
        erro_insercao     = 2
        erro_impressao    = 3
        OTHERS            = 4.

  ELSE.

    CALL FUNCTION '/FHG/DARF_MODIFICA'
      EXPORTING
        i_darf                 = fw_darf
        i_check_data           = space
        i_check_so_origem      = space
        i_commit               = ''
      EXCEPTIONS
        periodo_invalido       = 1
        erro_impressao         = 2
        erro_modificacao       = 3
        lancto_contabil_criado = 4
        OTHERS                 = 5.

  ENDIF.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE 'I' NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ELSE.

    IF g_commit_9000 = 'X'.
      COMMIT WORK AND WAIT.

      IF NOT g_check_data_9000 IS INITIAL.

        PERFORM f_valida_periodo_darf
         TABLES lt_darf_aux
          USING fw_darf
                g_check_origem_9000
                g_periodo_exato_9000.

        IF NOT lt_darf_aux[] IS INITIAL.

          READ TABLE lt_darf_aux INDEX 1.

          CHECK sy-subrc = 0.

          WRITE lt_darf_aux-begda TO l_data_str1.
          WRITE lt_darf_aux-endda TO l_data_str2.

          MESSAGE w001
            WITH lt_darf_aux-darfid
                 l_data_str1
                 l_data_str2.

        ENDIF.

      ENDIF.

    ENDIF.

    IF NOT f_fecha_tela IS INITIAL.
      SET SCREEN 0.
    ENDIF.

  ENDIF.

ENDFORM.                    " F_SALVAR_DARF

*&---------------------------------------------------------------------*
*&      Form  F_SALVAR_DAM
*&---------------------------------------------------------------------*
FORM f_salvar_dam TABLES ft_dam_item STRUCTURE /fhg/tdam_item
                   USING fw_dam      TYPE /fhg/tdam
                         f_fecha_tela.

  DATA: lt_dam_aux        TYPE TABLE OF /fhg/tdam WITH HEADER LINE,
        lt_dam_item_aux   TYPE TABLE OF /fhg/tdam_item WITH HEADER LINE,
        lw_output_options	TYPE ssfcompop.

  DATA: l_data_str1(15),
        l_data_str2(15).

  FIELD-SYMBOLS <fs_dam_item> LIKE LINE OF  ft_dam_item.

*  IF NOT g_check_data_7000 IS INITIAL.
*
*    PERFORM f_valida_periodo_dam
*     TABLES lt_dam_aux
*      USING fw_dam
*            g_check_origem_7000
*            g_periodo_exato_7000.
*
*    IF NOT lt_dam_aux[] IS INITIAL.
*
*      READ TABLE lt_dam_aux INDEX 1.
*
*      CHECK sy-subrc = 0.
*
*      WRITE lt_dam_aux-begda TO l_data_str1.
*      WRITE lt_dam_aux-endda TO l_data_str2.
*
*      MESSAGE w012
*        WITH lt_dam_aux-damid
*             l_data_str1
*             l_data_str2.
*
*    ENDIF.
*
*  ENDIF.

  PERFORM f_seleciona_t_dam USING fw_dam-damid
                                  gv_check_dam_7000.


  IF gv_check_dam_7000 IS INITIAL.

    IF ft_dam_item[] IS INITIAL.
      MESSAGE w019.
    ENDIF.

    LOOP AT ft_dam_item[] ASSIGNING <fs_dam_item>.
      IF <fs_dam_item>-damit IS INITIAL.
        <fs_dam_item>-damit = sy-tabix.
      ENDIF.
    ENDLOOP.

    CALL FUNCTION '/FHG/DAM_INSERE'
      EXPORTING
        i_dam             = fw_dam
        i_check_data      = space
        i_check_so_origem = space
        i_commit          = g_commit_7000
        output_options    = lw_output_options
      IMPORTING
        e_damid           = fw_dam-damid
      TABLES
        it_dam_item       = ft_dam_item
      EXCEPTIONS
        periodo_invalido  = 1
        erro_insercao     = 2
        erro_impressao    = 3
        OTHERS            = 4.

  ELSEIF gv_lnanc_7000 EQ 1 .

    CALL FUNCTION '/FHG/DAM_MODIFICA'
      EXPORTING
        i_dam             = fw_dam
        i_check_data      = space
        i_check_so_origem = space
        i_commit          = g_commit_7000
      TABLES
        it_dam_item       = ft_dam_item
      EXCEPTIONS
        periodo_invalido  = 1
        erro_impressao    = 2
        erro_modificacao  = 3
        OTHERS            = 4.

  ENDIF.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE 'I' NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ELSE.

    IF NOT g_check_data_7000 IS INITIAL.

      PERFORM f_valida_periodo_dam
       TABLES lt_dam_aux
        USING fw_dam
              g_check_origem_7000
              g_periodo_exato_7000.

      IF NOT lt_dam_aux[] IS INITIAL.

        READ TABLE lt_dam_aux INDEX 1.

        CHECK sy-subrc = 0.

        WRITE lt_dam_aux-begda TO l_data_str1.
        WRITE lt_dam_aux-endda TO l_data_str2.

        MESSAGE w012
          WITH lt_dam_aux-damid
               l_data_str1
               l_data_str2.

      ENDIF.

    ENDIF.

    IF NOT f_fecha_tela IS INITIAL.
      SET SCREEN 0.
    ELSE.
      MESSAGE s063.
    ENDIF.

  ENDIF.

***  IF fw_dam-damid IS INITIAL.
***
***    IF ft_dam_item[] IS INITIAL.
***      MESSAGE w019.
***    ENDIF.
***
***    CALL FUNCTION '/FHG/DAM_INSERE'
***      EXPORTING
***        i_dam             = fw_dam
***        i_check_data      = space
***        i_check_so_origem = space
***        i_commit          = g_commit_7000
***        output_options    = lw_output_options
***      IMPORTING
***        e_damid           = fw_dam-damid
***      TABLES
***        it_dam_item       = ft_dam_item
***      EXCEPTIONS
***        periodo_invalido  = 1
***        erro_insercao     = 2
***        erro_impressao    = 3
***        OTHERS            = 4.
***
***  ELSE.
***
***    CALL FUNCTION '/FHG/DAM_MODIFICA'
***      EXPORTING
***        i_dam             = fw_dam
***        i_check_data      = space
***        i_check_so_origem = space
***        i_commit          = g_commit_7000
***      TABLES
***        it_dam_item       = ft_dam_item
***      EXCEPTIONS
***        periodo_invalido  = 1
***        erro_impressao    = 2
***        erro_modificacao  = 3
***        OTHERS            = 4.
***
***  ENDIF.
***
***  IF sy-subrc <> 0.
***    MESSAGE ID sy-msgid TYPE 'I' NUMBER sy-msgno
***            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
***  ELSE.
***
***    IF NOT f_fecha_tela IS INITIAL.
***      SET SCREEN 0.
***    ENDIF.
***
***  ENDIF.

ENDFORM.                    " F_SALVAR_DAM

*&---------------------------------------------------------------------*
*&      Form  F_STATUS_9000
*&---------------------------------------------------------------------*
FORM f_status_9000.

  REFRESH gt_ucomm.

  IF NOT g_display_9000 IS INITIAL.
    APPEND 'SAVE' TO gt_ucomm.
  ENDIF.

  IF /fhg/tdarf-setid IS INITIAL.
    APPEND 'DOCTOS' TO gt_ucomm.
  ENDIF.

ENDFORM.                    " F_STATUS_9000

*&---------------------------------------------------------------------*
*&      Form  F_STATUS_8000
*&---------------------------------------------------------------------*
FORM f_status_8000 .

  REFRESH gt_ucomm.

  IF NOT g_display_8000 IS INITIAL.
    APPEND 'SAVE' TO gt_ucomm.
  ENDIF.

  IF /fhg/tgps-setid IS INITIAL.
    APPEND 'DOCTOS' TO gt_ucomm.
  ENDIF.

ENDFORM.                    " F_STATUS_8000

*&---------------------------------------------------------------------*
*&      Form  F_STATUS_7000
*&---------------------------------------------------------------------*
FORM f_status_7000 .

  REFRESH gt_ucomm.

  IF NOT g_display_7000 IS INITIAL.
    APPEND 'SAVE' TO gt_ucomm.
  ENDIF.

  IF /fhg/tdam-setid IS INITIAL.
    APPEND 'DOCTOS' TO gt_ucomm.
  ENDIF.

ENDFORM.                    " F_STATUS_7000

*&---------------------------------------------------------------------*
*&      Form  F_STATUS_5000
*&---------------------------------------------------------------------*
FORM f_status_5000 .

  REFRESH gt_ucomm.

  IF NOT g_display_5000 IS INITIAL.
    APPEND 'SAVE' TO gt_ucomm.
  ENDIF.

  IF /fhg/tgnre-setid IS INITIAL.
    APPEND 'DOCTOS' TO gt_ucomm.
  ENDIF.

ENDFORM.                    " F_STATUS_5000

*&---------------------------------------------------------------------*
*&      Form  F_STATUS_6000
*&---------------------------------------------------------------------*
FORM f_status_6000 .

  REFRESH gt_ucomm.

  IF NOT g_display_6000 IS INITIAL.
    APPEND 'SAVE' TO gt_ucomm.
  ENDIF.

  IF /fhg/tgnre-setid IS INITIAL.
    APPEND 'DOCTOS' TO gt_ucomm.
  ENDIF.

ENDFORM.                    " F_STATUS_7000

*&---------------------------------------------------------------------*
*&      Form  F_EXIT_COMMAND
*&---------------------------------------------------------------------*
FORM f_exit_command CHANGING f_cancelou.

  DATA l_ucomm TYPE sy-ucomm.

  l_ucomm = sy-ucomm.

  CLEAR sy-ucomm.

  CASE l_ucomm.
    WHEN 'BACK'.
      f_cancelou = 'X'.
      SET SCREEN 0.
    WHEN 'EXIT' OR 'CANCEL'.
      f_cancelou = 'X'.
      LEAVE TO SCREEN 0.
  ENDCASE.

ENDFORM.                    " F_EXIT_COMMAND

*&---------------------------------------------------------------------*
*&      Form  F_IMPRIMIR_GPS
*&---------------------------------------------------------------------*
FORM f_imprimir_gps  USING fw_gps TYPE /fhg/tgps.

  DATA lt_gps TYPE TABLE OF /fhg/tgps.

  APPEND fw_gps TO lt_gps.

  CALL FUNCTION '/FHG/GPS_IMPRIME_INTERNO'
    TABLES
      it_gps              = lt_gps
    EXCEPTIONS
      gps_inexistente     = 1
      erro_smartform      = 2
      impressao_cancelada = 3
      OTHERS              = 4.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE 'I' NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.                    " F_IMPRIMIR_GPS

*&---------------------------------------------------------------------*
*&      Form  F_SALVAR_GPS
*&---------------------------------------------------------------------*
FORM f_salvar_gps USING fw_gps TYPE /fhg/tgps
                        f_fecha_tela.

  DATA: lt_gps_aux TYPE TABLE OF /fhg/tgps WITH HEADER LINE.

  DATA: l_data_str1(15),
        l_data_str2(15).

*  IF NOT g_check_data_8000 IS INITIAL.
*
*    PERFORM f_valida_periodo_gps
*     TABLES lt_gps_aux
*      USING fw_gps
*            g_check_origem_8000
*            g_periodo_exato_8000.
*
*    IF NOT lt_gps_aux[] IS INITIAL.
*
*      READ TABLE lt_gps_aux INDEX 1.
*
*      CHECK sy-subrc = 0.
*
*      WRITE lt_gps_aux-begda TO l_data_str1.
*      WRITE lt_gps_aux-endda TO l_data_str2.
*
*      MESSAGE w008
*        WITH lt_gps_aux-gpsid
*             l_data_str1
*             l_data_str2.
*
*    ENDIF.
*
*  ENDIF.

  PERFORM f_seleciona_t_gps USING fw_gps-gpsid
                                  gv_check_gps_8000.

  IF gv_check_gps_8000 IS INITIAL.

    CALL FUNCTION '/FHG/GPS_INSERE'
      EXPORTING
        i_gps             = fw_gps
        i_check_data      = space
        i_check_so_origem = space
        i_commit          = ''
      IMPORTING
        e_gpsid           = fw_gps-gpsid
      EXCEPTIONS
        periodo_invalido  = 1
        erro_insercao     = 2
        erro_impressao    = 3
        OTHERS            = 4.

  ELSE.

    CALL FUNCTION '/FHG/GPS_MODIFICA'
      EXPORTING
        i_gps             = fw_gps
        i_check_data      = space
        i_check_so_origem = space
        i_commit          = ''
      EXCEPTIONS
        periodo_invalido  = 1
        erro_impressao    = 2
        erro_modificacao  = 3
        OTHERS            = 4.

  ENDIF.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE 'I' NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ELSE.

    IF g_commit_8000 = 'X'.
      COMMIT WORK AND WAIT.

      IF NOT g_check_data_8000 IS INITIAL.

        PERFORM f_valida_periodo_gps
         TABLES lt_gps_aux
          USING fw_gps
                g_check_origem_8000
                g_periodo_exato_8000.

        IF NOT lt_gps_aux[] IS INITIAL.

          READ TABLE lt_gps_aux INDEX 1.

          CHECK sy-subrc = 0.

          WRITE lt_gps_aux-begda TO l_data_str1.
          WRITE lt_gps_aux-endda TO l_data_str2.

          MESSAGE w008
            WITH lt_gps_aux-gpsid
                 l_data_str1
                 l_data_str2.

        ENDIF.

      ENDIF.

    ENDIF.

    IF NOT f_fecha_tela IS INITIAL.
      SET SCREEN 0.
    ENDIF.

  ENDIF.

ENDFORM.                    " F_SALVAR_GPS

*&---------------------------------------------------------------------*
*&      Form  F_CODIGO_PAGAMENTO_GPS
*&---------------------------------------------------------------------*
FORM f_codigo_pagamento_gps CHANGING fw_gps TYPE /fhg/tgps.

  PERFORM f_gps_orig_cache USING fw_gps-oritp.

  IF gt_gps_orig-pagto IS INITIAL.
    fw_gps-cod_pagto = gt_gps_orig-oritp(4).
  ELSE.
    fw_gps-cod_pagto = gt_gps_orig-pagto.
  ENDIF.

ENDFORM.                    " F_CODIGO_PAGAMENTO_GPS

*&---------------------------------------------------------------------*
*&      Form  F_GPS_ORIG_CACHE
*&---------------------------------------------------------------------*
FORM f_gps_orig_cache USING f_oritp TYPE /fhg/tgps_orig-oritp.

  CLEAR gt_gps_orig.

  READ TABLE gt_gps_orig WITH KEY oritp = f_oritp
                         BINARY SEARCH.

  IF sy-subrc NE 0.

    SELECT SINGLE *
      FROM /fhg/tgps_orig
      INTO gt_gps_orig
     WHERE oritp = f_oritp.

    IF sy-subrc IS INITIAL.
      APPEND gt_gps_orig.
      SORT gt_gps_orig BY oritp.
    ENDIF.

  ENDIF.

ENDFORM.                    " F_GPS_ORIG_CACHE

*&---------------------------------------------------------------------*
*&      Form  F_EXCLUI_ITEM_DAM
*&---------------------------------------------------------------------*
FORM f_exclui_item_dam.

  DATA l_line TYPE i.

  GET CURSOR LINE l_line.

  IF sy-subrc <> 0.
    EXIT.
  ENDIF.

  l_line = l_line + grd_item_dam-top_line - 1.

  DESCRIBE TABLE gt_item_7000.

  IF sy-tfill >= l_line.
    DELETE gt_item_7000 INDEX l_line.
  ENDIF.

ENDFORM.                    " F_EXCLUI_ITEM_DAM

*&---------------------------------------------------------------------*
*&      Form  F_INSERE_ITEM_DAM
*&---------------------------------------------------------------------*
FORM f_insere_item_dam .

  CLEAR gt_item_7000.

  "Valores default.
  APPEND gt_item_7000.

ENDFORM.                    " F_INSERE_ITEM_DAM

*&---------------------------------------------------------------------*
*&      Form  BLOQUEIA_DARF
*&---------------------------------------------------------------------*

FORM bloqueia_darf USING f_darfid TYPE /fhg/darf_id .

  DATA lt_enq TYPE STANDARD TABLE OF seqg3.
  FIELD-SYMBOLS <lfsw_enqueue>  TYPE seqg3.

  CALL FUNCTION 'ENQUEUE_/FHG/E_DARF'
    EXPORTING
      darfid         = f_darfid
    EXCEPTIONS
      foreign_lock   = 1
      system_failure = 2
      OTHERS         = 3.

  IF  sy-subrc <> 0.

    CALL FUNCTION 'ENQUEUE_READ'
      EXPORTING
        gclient               = sy-mandt
        gname                 = '/FHG/TDARF'
        guname                = '*'
      TABLES
        enq                   = lt_enq
      EXCEPTIONS
        communication_failure = 1
        system_failure        = 2
        OTHERS                = 3.

    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE 'W' NUMBER sy-msgno
      WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ELSE.
      READ TABLE lt_enq ASSIGNING <lfsw_enqueue> INDEX 1.
      IF sy-subrc = 0.
        MESSAGE e086 WITH f_darfid <lfsw_enqueue>-guname.
      ENDIF.
    ENDIF.

  ENDIF.

ENDFORM.                    " BLOQUEIA_DARF

*&---------------------------------------------------------------------*
*&      Form  DESBLOQUEIA_DARF
*&---------------------------------------------------------------------*
FORM desbloqueia_darf USING f_darfid TYPE /fhg/darf_id .

  CALL FUNCTION 'DEQUEUE_/FHG/E_DARF'
    EXPORTING
      darfid = f_darfid.

ENDFORM.                    " DESBLOQUEIA_DARF

*&---------------------------------------------------------------------*
*&      Form  F_BLOQUEIA_DAM
*&---------------------------------------------------------------------*
FORM f_bloqueia_dam USING f_dam_damid.

  DATA lt_enq TYPE STANDARD TABLE OF seqg3.
  FIELD-SYMBOLS <lfsw_enqueue>  TYPE seqg3.

  CALL FUNCTION 'ENQUEUE_/FHG/E_DAM'
    EXPORTING
      damid          = f_dam_damid
    EXCEPTIONS
      foreign_lock   = 1
      system_failure = 2
      OTHERS         = 3.

  IF  sy-subrc <> 0.

    CALL FUNCTION 'ENQUEUE_READ'
      EXPORTING
        gclient               = sy-mandt
        gname                 = '/FHG/TDAM'
        guname                = '*'
      TABLES
        enq                   = lt_enq
      EXCEPTIONS
        communication_failure = 1
        system_failure        = 2
        OTHERS                = 3.

    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE 'W' NUMBER sy-msgno
      WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ELSE.
      READ TABLE lt_enq ASSIGNING <lfsw_enqueue> INDEX 1.
      IF sy-subrc = 0.
        MESSAGE e086 WITH f_dam_damid <lfsw_enqueue>-guname.
      ENDIF.
    ENDIF.

  ENDIF.

ENDFORM.                    " F_BLOQUEIA_DAM

*&---------------------------------------------------------------------*
*&      Form  F_DESBLOQUEIA_DAM
*&---------------------------------------------------------------------*
FORM f_desbloqueia_dam USING f_dam_damid.

  CALL FUNCTION 'DEQUEUE_/FHG/E_DAM'
    EXPORTING
      damid = f_dam_damid.

ENDFORM.                    " F_DESBLOQUEIA_DAM

*&---------------------------------------------------------------------*
*&      Form  BLOQUEIA_GPS
*&---------------------------------------------------------------------*
*      -->P_/FHG/TGPS_GPSID  text
*----------------------------------------------------------------------*
FORM bloqueia_gps  USING f_gpsid.

  DATA lt_enq TYPE STANDARD TABLE OF seqg3.
  FIELD-SYMBOLS <lfsw_enqueue>  TYPE seqg3.

  CALL FUNCTION 'ENQUEUE_/FHG/E_GPS'
    EXPORTING
      gpsid          = f_gpsid
    EXCEPTIONS
      foreign_lock   = 1
      system_failure = 2
      OTHERS         = 3.

  IF  sy-subrc <> 0.

    CALL FUNCTION 'ENQUEUE_READ'
      EXPORTING
        gclient               = sy-mandt
        gname                 = '/FHG/TGPS'
        guname                = '*'
      TABLES
        enq                   = lt_enq
      EXCEPTIONS
        communication_failure = 1
        system_failure        = 2
        OTHERS                = 3.

    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE 'W' NUMBER sy-msgno
      WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ELSE.
      READ TABLE lt_enq ASSIGNING <lfsw_enqueue> INDEX 1.
      IF sy-subrc = 0.
        MESSAGE e086 WITH f_gpsid <lfsw_enqueue>-guname.
      ENDIF.
    ENDIF.

  ENDIF.

ENDFORM.                    " BLOQUEIA_GPS

*&---------------------------------------------------------------------*
*&      Form  DESBLOQUEIA_GPS
*&---------------------------------------------------------------------*
FORM desbloqueia_gps  USING f_gpsid.

  CALL FUNCTION 'DEQUEUE_/FHG/E_GPS'
    EXPORTING
      gpsid = f_gpsid.

ENDFORM.                    " DESBLOQUEIA_GPS

*&---------------------------------------------------------------------*
*&      Form  bloqueia_GNRE
*&---------------------------------------------------------------------*
FORM bloqueia_gnre USING f_gnreid TYPE /fhg/tgnre-gnreid .

  CALL FUNCTION 'ENQUEUE_/FHG/E_GNRE'
    EXPORTING
      gnreid         = f_gnreid
    EXCEPTIONS
      foreign_lock   = 1
      system_failure = 2
      OTHERS         = 3. "#EC FB_RC

ENDFORM.                    " BLOQUEIA_GNRE

*&---------------------------------------------------------------------*
*&      Form  DESBLOQUEIA_GNRE
*&---------------------------------------------------------------------*
FORM desbloqueia_gnre USING f_gnreid TYPE /fhg/tgnre-gnreid .

  CALL FUNCTION 'DEQUEUE_/FHG/E_GNRE'
    EXPORTING
      gnreid = f_gnreid.

ENDFORM.                    "desbloqueia_GNRE

*&---------------------------------------------------------------------*
*&      Form  F_PGTO_DARF
*&---------------------------------------------------------------------*
FORM f_pgto_darf .

  DATA: lw_dados    TYPE  /fhg/e_pgto_dados_dinamicos.

  IF /fhg/tdarf-pgtid IS INITIAL.

    CALL FUNCTION '/FHG/DARF_CALCULA_LANCTO'
      EXPORTING
        iw_darf             = /fhg/tdarf
      IMPORTING
        ew_dados            = lw_dados
      EXCEPTIONS
        darf_inexistente    = 1
        darf_cancelada      = 2
        lancamento_existe   = 3
        erro_parametrizacao = 4
        OTHERS              = 5.

    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

    CALL FUNCTION '/FHG/INTCONT_GERA_ATUALIZA'
      EXPORTING
        i_lctid              = gt_c019_cache-lctid
        iw_dados             = lw_dados
        i_commit             = 'X'
        i_preview            = 'X'
      CHANGING
        c_pgtid              = /fhg/tdarf-pgtid
      EXCEPTIONS
        erro                 = 1
        lancamento_cancelado = 2
        OTHERS               = 3.
    IF sy-subrc <> 0.
*      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
*          WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.


    CALL FUNCTION '/FHG/DARF_MODIFICA'
      EXPORTING
        i_darf                 = /fhg/tdarf
        i_check_data           = ' '
        i_check_so_origem      = ' '
        i_commit               = 'X'
        i_check_pgto           = ' '
      EXCEPTIONS
        periodo_invalido       = 1
        erro_impressao         = 2
        erro_modificacao       = 3
        lancto_contabil_criado = 4
        OTHERS                 = 5.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
          WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

  ELSE.

    CALL FUNCTION '/FHG/INTCONT_EDITA'
      EXPORTING
        i_pgtid   = /fhg/tdarf-pgtid
        i_display = g_display_9000
        i_commit  = 'X'
      EXCEPTIONS
        erro      = 1
        OTHERS    = 2.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
          WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

  ENDIF.

ENDFORM.                    " F_PGTO_DARF

*&---------------------------------------------------------------------*
*&      Form  f_pgto_GPS
*&---------------------------------------------------------------------*
FORM f_pgto_gps .

  DATA: lw_pgto     TYPE /fhg/tpgto,
        lw_pgto_cab TYPE /fhg/tpgto_cab,
        lw_gps      TYPE /fhg/tgps,
        lw_dados    TYPE /fhg/e_pgto_dados_dinamicos,
        lt_pgto_cta TYPE TABLE OF /fhg/tpgto_cta,
        lt_pgto_par TYPE TABLE OF /fhg/tpgto_par.

  IF /fhg/tgps-pgtid IS INITIAL. " Gera novo ID de lançamento

    CALL FUNCTION '/FHG/GPS_CALCULA_LANCTO'
      EXPORTING
        i_gpsid             = /fhg/tgps-gpsid
        iw_gps              = /fhg/tgps
      IMPORTING
        ew_dados            = lw_dados
      EXCEPTIONS
        gps_inexistente     = 1
        gps_cancelada       = 2
        lancamento_existe   = 3
        erro_parametrizacao = 4
        OTHERS              = 5.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.


    CALL FUNCTION '/FHG/INTCONT_GERA_ATUALIZA'
      EXPORTING
        i_lctid              = gt_c020_cache-lctid
        iw_dados             = lw_dados
        i_commit             = 'X'
        i_preview            = 'X'
      CHANGING
        c_pgtid              = /fhg/tgps-pgtid
      EXCEPTIONS
        erro                 = 1
        lancamento_cancelado = 2
        OTHERS               = 3.
    IF sy-subrc <> 0.
*      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
*          WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

    CALL FUNCTION '/FHG/GPS_MODIFICA'
      EXPORTING
        i_gps             = /fhg/tgps
        i_check_data      = ' '
        i_check_so_origem = ' '
        i_commit          = 'X'
        i_check_pgto      = ' '
      EXCEPTIONS
        periodo_invalido  = 1
        erro_impressao    = 2
        erro_modificacao  = 3
        pagamento_lancado = 4
        OTHERS            = 5.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
          WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

  ELSE. "ID já criado

    CALL FUNCTION '/FHG/INTCONT_EDITA'
      EXPORTING
        i_pgtid   = /fhg/tgps-pgtid
        i_display = g_display_8000
        i_commit  = 'X'
      EXCEPTIONS
        erro      = 1
        OTHERS    = 2.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
          WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

  ENDIF.

ENDFORM.                    "f_pgto_GPS

*&---------------------------------------------------------------------*
*&      Form  f_valida_periodo_gnre
*&---------------------------------------------------------------------*
FORM f_valida_periodo_gnre TABLES ft_gnre_conc STRUCTURE /fhg/tgnre
                           USING  fw_gnre TYPE /fhg/tgnre
                                  f_check_so_origem
                                  f_periodo_exato.

  RANGES lr_origtp FOR /fhg/tgnre-origtp.
  "RANGES lr_origid FOR /fhg/tgnre-oriid.
  "RANGES lr_origit FOR /fhg/tgnre-oriit.

  DATA l_begda_aux TYPE sy-datum.

  "Cria ranges para restringir somente mesma origem
  IF NOT f_check_so_origem IS INITIAL.

*    clear lr_origid.
*    lr_origid-sign = 'i'.
*    lr_origid-option = 'eq'.
*    lr_origid-low = fw_gnre-oriid.
*    append lr_origid.
*
*    clear lr_origit.
*    lr_origit-sign = 'i'.
*    lr_origit-option = 'eq'.
*    lr_origit-low = fw_gnre-oriit.
*    append lr_origit.

    CLEAR lr_origtp.
    lr_origtp-sign = 'I'.
    lr_origtp-option = 'EQ'.
    lr_origtp-low = fw_gnre-origtp.
    APPEND lr_origtp.

  ENDIF.

  IF f_periodo_exato IS INITIAL.

    "Para os casos 1 e 2 limitar o periodo de conferencia
    "a dois anos por questoes de otimizacao.
    CALL FUNCTION '/FHG/ADD_MONTH_TO_DATE'
      EXPORTING
        months  = '-24'
        olddate = fw_gnre-begda
      IMPORTING
        newdate = l_begda_aux.

*    Validacoes de periodo.

*    Caso 1:
*       Inicio antes do período
*       Final dentro do período
*       ----------|*****************|----------
*       ------|********|-----------------------
*    Caso 2:
*       Inicio antes do período
*       Final apos o período
*       ----------|*****************|----------
*       ------|************************|-------

    SELECT *
      FROM /fhg/tgnre
      INTO TABLE ft_gnre_conc
     WHERE regio = fw_gnre-regio
      AND origtp IN lr_origtp
     "AND oriid IN lr_origid
     "AND oriit IN lr_origit
      AND begda BETWEEN l_begda_aux AND fw_gnre-begda
      AND endda GT fw_gnre-begda
      AND cancel EQ ' '
      AND bukrs  = fw_gnre-bukrs
      AND branch = fw_gnre-branch.                      "#EC CI_NOFIELD

*    Caso 3:
*       Inicio dentro do período
*       Final dentro do período
*       ----------|*****************|----------
*       -------------|********|----------------
*    Caso 4:
*       Inicio dentro do período
*       Final fora do período
*       ----------|*****************|----------
*       -------------|*****************|-------

    IF ft_gnre_conc[] IS INITIAL.

      SELECT *
        FROM /fhg/tgnre
        INTO TABLE ft_gnre_conc
       WHERE regio = fw_gnre-regio
         AND origtp IN lr_origtp
        "AND oriid IN lr_origid
        "AND oriit IN lr_origit
         AND begda BETWEEN fw_gnre-begda AND fw_gnre-endda
         AND cancel EQ ' '
         AND bukrs  = fw_gnre-bukrs
         AND branch = fw_gnre-branch.                   "#EC CI_NOFIELD

    ENDIF.

  ELSE.

ENHANCEMENT-SECTION /fhg/validacao_existe_linha SPOTS /fhg/spot_gera_lcto_dados .

    SELECT *
     FROM /fhg/tgnre
     INTO TABLE ft_gnre_conc
    WHERE regio  = fw_gnre-regio
      AND origtp IN lr_origtp
     "AND oriid IN lr_origid
     "AND oriit IN lr_origit
      AND begda EQ fw_gnre-begda
      AND endda EQ fw_gnre-endda
      AND cancel EQ ' '
      AND bukrs  = fw_gnre-bukrs
      AND branch = fw_gnre-branch.                      "#EC CI_NOFIELD

  END-ENHANCEMENT-SECTION.

  ENDIF.

  IF NOT ( fw_gnre-gnreid(1) CA '$' OR fw_gnre-gnreid IS INITIAL ).

    DELETE ft_gnre_conc[] WHERE gnreid = fw_gnre-gnreid.

  ENDIF.

ENDFORM.                    " f_valida_periodo_gnre

*&---------------------------------------------------------------------*
*&      Form  F_PGTO_DAM
*&---------------------------------------------------------------------*
FORM f_pgto_dam.

  DATA: lw_pgto     TYPE /fhg/tpgto,
        lw_pgto_cab TYPE /fhg/tpgto_cab,
        lw_dam      TYPE /fhg/tdam,
        lw_dados    TYPE /fhg/e_pgto_dados_dinamicos,
        lt_pgto_cta TYPE TABLE OF /fhg/tpgto_cta,
        lt_pgto_par TYPE TABLE OF /fhg/tpgto_par,
        lt_dan_item TYPE STANDARD TABLE OF /fhg/tdam_item WITH HEADER LINE.


  IF /fhg/tdam-pgtid IS INITIAL.

    PERFORM f_dam_calc_valor_tot TABLES gt_item_7000
                                 USING 'X'
                                 CHANGING /fhg/tdam.


    CALL FUNCTION '/FHG/DAM_CALCULA_LANCTO'
      EXPORTING
        i_damid             = /fhg/tdam-damid
        iw_dam              = /fhg/tdam
**      it_dam_item         = gt_item_7000[]
      IMPORTING
        ew_dados            = lw_dados
      EXCEPTIONS
        dam_inexistente     = 1
        dam_cancelada       = 2
        lancamento_existe   = 3
        erro_parametrizacao = 4
        imposto_negativo    = 5
        OTHERS              = 6.

    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

    CALL FUNCTION '/FHG/INTCONT_GERA_ATUALIZA'
      EXPORTING
        i_lctid              = gt_c021_cache-lctid
        iw_dados             = lw_dados
        i_commit             = 'X'
        i_preview            = 'X'
      CHANGING
        c_pgtid              = /fhg/tdam-pgtid
      EXCEPTIONS
        erro                 = 1
        lancamento_cancelado = 2
        OTHERS               = 3.

    IF sy-subrc <> 0.
*      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
*              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

*    CALL FUNCTION '/FHG/DAM_MODIFICA'
*      EXPORTING
*        i_dam             = /fhg/tdam
*        i_check_data      = ' '
*        i_check_so_origem = ' '
*        i_commit          = 'X'
*        i_check_pgto      = ' '
*      EXCEPTIONS
*        periodo_invalido  = 1
*        erro_impressao    = 2
*        erro_modificacao  = 3
*        pagamento_lancado = 4
*        guia_impressa     = 5
*        OTHERS            = 6.
*
*    IF sy-subrc <> 0.
*      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
*          WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
*    ENDIF.

    CALL FUNCTION '/FHG/DAM_MODIFICA_CAB'
      EXPORTING
        i_dam    = /fhg/tdam
        i_commit = 'X'.

  ELSE.

    CALL FUNCTION '/FHG/INTCONT_EDITA'
      EXPORTING
        i_pgtid   = /fhg/tdam-pgtid
        i_display = g_display_7000
        i_commit  = 'X'
      EXCEPTIONS
        erro      = 1
        OTHERS    = 2.

    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
          WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

  ENDIF.

ENDFORM.                    " F_PGTO_DARF

*&---------------------------------------------------------------------*
*&      Form  F_DAM_CALC_VALOR_TOT
*&---------------------------------------------------------------------*
FORM f_dam_calc_valor_tot TABLES   ft_dam_item STRUCTURE /fhg/tdam_item
                          USING    f_calc_imp TYPE flag
                          CHANGING fw_dam TYPE /fhg/tdam.

  DATA lw_c059 TYPE /fhg/c059.

  CHECK NOT f_calc_imp IS INITIAL.

  CLEAR: fw_dam-vlr_total,
         fw_dam-vlr_multa,
         fw_dam-vlr_juros.

  "Função utilizada para buscar o valor da taxa default da tabela C059
  CALL FUNCTION '/FHG/DAM_DET_VENCTO'
    EXPORTING
      i_txjcd        = fw_dam-txjcd
      i_bukrs        = fw_dam-bukrs
      i_branch       = fw_dam-branch
    IMPORTING
      ew_c059        = lw_c059
    EXCEPTIONS
      nao_encontrado = 1
      OTHERS         = 2.
  IF sy-subrc <> 0.
  ENDIF.

  IF fw_dam-damid(1) CA '$' OR fw_dam-damid IS INITIAL.

    IF fw_dam-emissao IS INITIAL.
      fw_dam-emissao = sy-datum.
    ENDIF.

    IF fw_dam-receber_ate IS INITIAL.
      fw_dam-receber_ate = fw_dam-vencimento.
    ENDIF.

    CLEAR fw_dam-vlr_total.

    LOOP AT ft_dam_item.

      CLEAR: ft_dam_item-vlrorig, ft_dam_item-valor.

      ft_dam_item-vlrorig = ft_dam_item-receita * ( ft_dam_item-aliquota / 100 ).

      ft_dam_item-valor   = ft_dam_item-vlrorig - ft_dam_item-deducao
                          + ft_dam_item-juros + ft_dam_item-cormon + ft_dam_item-multa.

      ADD ft_dam_item-valor TO fw_dam-vlr_total.

      ADD ft_dam_item-multa    TO fw_dam-vlr_multa.
      ADD ft_dam_item-juros    TO fw_dam-vlr_juros.

      IF  ft_dam_item-tax_emol IS INITIAL.
        ADD lw_c059-taxa_default TO fw_dam-tax_emol.
        MOVE lw_c059-taxa_default TO ft_dam_item-tax_emol.
      ELSE.
        ADD ft_dam_item-tax_emol TO fw_dam-tax_emol.
      ENDIF.

      MODIFY ft_dam_item.

    ENDLOOP.

    fw_dam-vlr_total = fw_dam-vlr_total - ( fw_dam-vlr_ja_pago + fw_dam-incentivo ).

  ELSE.
    IF ft_dam_item[] IS NOT INITIAL.

      CLEAR fw_dam-vlr_total.

      LOOP AT ft_dam_item.

        CLEAR: ft_dam_item-vlrorig, ft_dam_item-valor.

        ft_dam_item-vlrorig = ft_dam_item-receita * ( ft_dam_item-aliquota / 100 ).

        IF ft_dam_item-aliquota IS INITIAL.
          ft_dam_item-valor = ft_dam_item-receita.
        ELSE.
          ft_dam_item-valor = ft_dam_item-vlrorig - ft_dam_item-deducao
                            + ft_dam_item-juros + ft_dam_item-cormon + ft_dam_item-multa.
        ENDIF.

        ADD ft_dam_item-valor TO fw_dam-vlr_total.

        ADD ft_dam_item-multa    TO fw_dam-vlr_multa.
        ADD ft_dam_item-juros    TO fw_dam-vlr_juros.

        IF  ft_dam_item-tax_emol IS INITIAL.
          ADD lw_c059-taxa_default  TO fw_dam-tax_emol.
          MOVE lw_c059-taxa_default TO ft_dam_item-tax_emol.
        ELSE.
          ADD ft_dam_item-tax_emol TO fw_dam-tax_emol.
        ENDIF.

        MODIFY ft_dam_item.

      ENDLOOP.

      fw_dam-vlr_total = fw_dam-vlr_total - ( fw_dam-vlr_ja_pago + fw_dam-incentivo ).

    ENDIF.
  ENDIF.

ENDFORM.                    " F_DAM_CALC_VALOR_TOT

*&---------------------------------------------------------------------*
*&      Form  GRID_CONTROL_7000
*&---------------------------------------------------------------------*
FORM grid_control_7000 .

  LOOP AT SCREEN.

    CASE screen-group1.
      WHEN 'ATR'.
        IF g_display_7000 IS INITIAL.
          screen-input = '1'.
        ELSE.
          screen-input = '0'.
        ENDIF.
    ENDCASE.

    CASE screen-group2.
      WHEN 'SPD'.
        IF gv_so_exibe = 'X'.
          screen-input = '0'.
        ENDIF.
    ENDCASE.

    CASE screen-group3.
      WHEN 'ORI'.
        IF v_adm_dam = ' '.
          screen-input = '0'.
        ENDIF.
    ENDCASE.

    CASE screen-group4.
      WHEN 'CTA'.
        screen-input = gv_lnanc_7000.
    ENDCASE.

    MODIFY SCREEN.

  ENDLOOP.

ENDFORM.                    " GRID_CONTROL_7000

*&---------------------------------------------------------------------*
*&      Form  F_POPUP_PERIODO_GNRE
*&---------------------------------------------------------------------*
FORM f_popup_periodo_gnre  USING    fw_gnre_periodo  TYPE /fhg/tgnre
                           CHANGING f_modifica.

  DATA: l_dtini(20),
        l_dtfim(20),
        l_message(200),
        l_answer.

  CLEAR f_modifica.

  WRITE:
    fw_gnre_periodo-begda TO l_dtini,
    fw_gnre_periodo-endda TO l_dtfim.

  CALL FUNCTION 'FORMAT_MESSAGE'
    EXPORTING
      id        = '/FHG/DARF'
      lang      = sy-langu
      no        = '020'
      v1        = fw_gnre_periodo-gnreid
      v2        = l_dtini
      v3        = l_dtfim
      v4        = space
    IMPORTING
      msg       = l_message
    EXCEPTIONS
      not_found = 1
      OTHERS    = 2.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  CONCATENATE l_message
              text-002
         INTO l_message
    SEPARATED BY space.

  CALL FUNCTION 'POPUP_TO_CONFIRM'
    EXPORTING
      titlebar              = text-000
      text_question         = l_message
      icon_button_1         = 'ICON_OKAY'
      icon_button_2         = 'ICON_CANCEL'
      display_cancel_button = ' '
    IMPORTING
      answer                = l_answer
    EXCEPTIONS
      text_not_found        = 1
      OTHERS                = 2.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  IF l_answer = '1'.
    f_modifica = 'X'.
  ENDIF.

ENDFORM.                    " F_POPUP_PERIODO_GNRE

*&---------------------------------------------------------------------*
*&      Form  F_CHECK_PER_GNRE_INICIA
*&---------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_check_per_gnre_inicia .

  REFRESH:
    gt_gnre_periodo_header,
    gt_gnre_periodo_item.

ENDFORM.                    " F_CHECK_PER_GNRE_INICIA

*&---------------------------------------------------------------------*
*&      Form  F_CHECK_PER_GNRE_INSERE
*&---------------------------------------------------------------------*
FORM f_check_per_gnre_insere TABLES ft_gnre_periodo STRUCTURE /fhg/tgnre
                             USING  fw_gnre TYPE /fhg/tgnre.

  DATA lw_gnre TYPE /fhg/tgnre.

  CLEAR gt_gnre_periodo_header.

  MOVE-CORRESPONDING fw_gnre TO gt_gnre_periodo_header.
  gt_gnre_periodo_header-selec = 'X'.
  APPEND gt_gnre_periodo_header.

  LOOP AT ft_gnre_periodo INTO lw_gnre.

    CLEAR gt_gnre_periodo_item.
    MOVE-CORRESPONDING lw_gnre TO gt_gnre_periodo_item.
    gt_gnre_periodo_item-gnreid_pai = fw_gnre-gnreid.
    APPEND gt_gnre_periodo_item.

  ENDLOOP.

ENDFORM.                    "f_check_per_gnre_insere

*&---------------------------------------------------------------------*
*&      Form  f_check_per_gnre_fieldcat
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM f_check_per_gnre_fieldcat .

  DATA l_prog TYPE sy-cprog.

  l_prog = sy-cprog.

  REFRESH gt_fieldcat.

  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      i_program_name         = l_prog
      i_internal_tabname     = 'GT_GNRE_PERIODO_HEADER'
      i_structure_name       = '/FHG/TGNRE'
    CHANGING
      ct_fieldcat            = gt_fieldcat
    EXCEPTIONS
      inconsistent_interface = 1
      program_error          = 2
      OTHERS                 = 3.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      i_program_name         = l_prog
      i_internal_tabname     = 'GT_GNRE_PERIODO_ITEM'
      i_structure_name       = '/FHG/TGNRE'
    CHANGING
      ct_fieldcat            = gt_fieldcat
    EXCEPTIONS
      inconsistent_interface = 1
      program_error          = 2
      OTHERS                 = 3.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.                    " F_CHECK_PER_gnre_FIELDCAT

*&---------------------------------------------------------------------*
*&      Form  f_gnreid_fake
*&---------------------------------------------------------------------*
*      -->ft_gnre     text
*----------------------------------------------------------------------*
FORM f_gnreid_fake  TABLES ft_gnre STRUCTURE /fhg/tgnre.

  FIELD-SYMBOLS <lfsw_gnre> TYPE /fhg/tgnre.

  DATA l_gnreid(9) TYPE n.

  LOOP AT ft_gnre ASSIGNING <lfsw_gnre>.

    IF <lfsw_gnre>-gnreid IS INITIAL.

      ADD 1 TO l_gnreid.
      CONCATENATE '$' l_gnreid INTO <lfsw_gnre>-gnreid.

    ENDIF.

  ENDLOOP.

ENDFORM.                    "f_gnreid_fake

*&---------------------------------------------------------------------*
*&      Form  F_CHECK_PER_GNRE_INTERAGE
*&---------------------------------------------------------------------*
FORM f_check_per_gnre_interage .

  DATA: lw_layout  TYPE slis_layout_alv,
        lw_keyinfo TYPE slis_keyinfo_alv,
        lt_events  TYPE slis_t_event,
        lw_event   TYPE slis_alv_event.

  PERFORM f_check_per_gnre_fieldcat.

  lw_layout-box_fieldname = 'SELEC'.
  lw_layout-box_tabname = 'GT_GNRE_PERIODO_HEADER'.

  lw_keyinfo-header01 = 'GNREID'.
  lw_keyinfo-item01   = 'GNREID_PAI'.

  CALL FUNCTION 'REUSE_ALV_EVENTS_GET'
  "EXPORTING
  "I_LIST_TYPE           = 0
    IMPORTING
      et_events       = lt_events
    EXCEPTIONS
      list_type_wrong = 1
      OTHERS          = 2.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  READ TABLE lt_events WITH KEY name = slis_ev_top_of_page
                           INTO lw_event
                           BINARY SEARCH.

  IF sy-subrc = 0.
    MOVE 'TOP_OF_PAGE_PERIODO' TO lw_event-form.
    MOVE slis_ev_top_of_page TO lw_event-name.
    APPEND lw_event TO lt_events.
  ENDIF.

  PERFORM f_check_per_top_of_page.

  CALL FUNCTION 'REUSE_ALV_HIERSEQ_LIST_DISPLAY'
    EXPORTING
      "I_INTERFACE_CHECK              = ' '
      i_callback_program       = '/FHG/SAPLGF08'
      i_callback_pf_status_set = 'STATUS_SET_PERIODO'
      i_callback_user_command  = 'USER_COMMAND_PERIODO'
      is_layout                = lw_layout
      it_fieldcat              = gt_fieldcat
      "IT_EXCLUDING                   =
      "IT_SPECIAL_GROUPS              =
      "IT_SORT                        =
      "IT_FILTER                      =
      "IS_SEL_HIDE                    =
      i_screen_start_column    = 3
      i_screen_start_line      = 3
      i_screen_end_column      = 120
      i_screen_end_line        = 20
      "I_DEFAULT                      = 'X'
      "I_SAVE                         = ' '
      "IS_VARIANT                     =
      it_events                = lt_events
      "IT_EVENT_EXIT                  =
      i_tabname_header         = 'GT_GNRE_PERIODO_HEADER'
      i_tabname_item           = 'GT_GNRE_PERIODO_ITEM'
      "I_STRUCTURE_NAME_HEADER        =
      "I_STRUCTURE_NAME_ITEM          =
      is_keyinfo               = lw_keyinfo
      "IS_PRINT                       =
      "IS_REPREP_ID                   =
      "I_BYPASSING_BUFFER             =
      "I_BUFFER_ACTIVE                =
      "IR_SALV_HIERSEQ_ADAPTER        =
      "IT_EXCEPT_QINFO                =
      "I_SUPPRESS_EMPTY_DATA          = ABAP_FALSE
      "IMPORTING
      "E_EXIT_CAUSED_BY_CALLER        =
      "ES_EXIT_CAUSED_BY_USER         =
    TABLES
      t_outtab_header          = gt_gnre_periodo_header
      t_outtab_item            = gt_gnre_periodo_item
    EXCEPTIONS
      program_error            = 1
      OTHERS                   = 2.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.                    "f_check_per_GNRE_interage

*&---------------------------------------------------------------------*
*&      Form  F_IMPRIMIR_GNRE
*&---------------------------------------------------------------------*
FORM f_imprimir_gnre  USING fw_gnre TYPE /fhg/tgnre.

  DATA lt_gnre TYPE TABLE OF /fhg/tgnre.

  APPEND fw_gnre TO lt_gnre.

  CALL FUNCTION '/FHG/GNRE_IMPRIME_INTERNO'
    TABLES
      it_gnre             = lt_gnre
    EXCEPTIONS
      gnre_inexistente    = 1
      erro_smartform      = 2
      impressao_cancelada = 3
      OTHERS              = 4.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE 'I' NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.                     " F_IMPRIMIR_GNRE

*&---------------------------------------------------------------------*
*&      Form  f_pgto_GNRE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM f_pgto_gnre .

  DATA: lw_pgto     TYPE /fhg/tpgto,
        lw_pgto_cab TYPE /fhg/tpgto_cab,
        lw_gnre     TYPE /fhg/tgnre,
        lw_dados    TYPE /fhg/e_pgto_dados_dinamicos,
        l_flag_id,
        lt_pgto_cta TYPE TABLE OF /fhg/tpgto_cta,
        lt_pgto_par TYPE TABLE OF /fhg/tpgto_par,
        l_lctid TYPE /fhg/lctid.                        "1000217669

  IF /fhg/tgnre-pgtid IS INITIAL.

* Se já existe um ID de lançamento
    IF NOT /fhg/tgnre-pgtid IS INITIAL.
      l_flag_id = 'X'.
    ENDIF.

    CALL FUNCTION '/FHG/GNRE_CALCULA_LANCTO'
      EXPORTING
        i_gnreid            = /fhg/tgnre-gnreid
        iw_gnre             = /fhg/tgnre
      IMPORTING
        ew_dados            = lw_dados
        e_lctid             = l_lctid                   "1000217669
      EXCEPTIONS
        gnre_inexistente    = 1
        gnre_cancelada      = 2
        lancamento_existe   = 3
        erro_parametrizacao = 4
        OTHERS              = 5.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

    CALL FUNCTION '/FHG/INTCONT_GERA_ATUALIZA'
      EXPORTING
        i_lctid              = l_lctid                   "1000217669
        iw_dados             = lw_dados
        i_commit             = 'X'
        i_preview            = 'X'
      CHANGING
        c_pgtid              = /fhg/tgnre-pgtid
      EXCEPTIONS
        erro                 = 1
        lancamento_cancelado = 2
        OTHERS               = 3.

    IF sy-subrc <> 0.
*    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
*            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

    CALL FUNCTION '/FHG/GNRE_MODIFICA'
      EXPORTING
        i_gnre            = /fhg/tgnre
        i_check_data      = ' '
        i_check_so_origem = ' '
        i_commit          = 'X'
        i_check_pgto      = ' '
      EXCEPTIONS
        periodo_invalido  = 1
        erro_impressao    = 2
        erro_modificacao  = 3
        pagamento_lancado = 4
        OTHERS            = 5.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
          WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

  ELSE.

    CALL FUNCTION '/FHG/INTCONT_EDITA'
      EXPORTING
        i_pgtid   = /fhg/tgnre-pgtid
        i_display = g_display_5000
        i_commit  = 'X'
      EXCEPTIONS
        erro      = 1
        OTHERS    = 2.

    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
          WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

  ENDIF.

ENDFORM.                    "f_pgto_GNRE

*&---------------------------------------------------------------------*
*&      Form  f_salvar_GNRE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->fw_gnre        text
*      -->f_fecha_tela  text
*----------------------------------------------------------------------*
FORM f_salvar_gnre USING fw_gnre TYPE /fhg/tgnre
                         f_fecha_tela.

  DATA: lt_gnre_aux TYPE TABLE OF /fhg/tgnre WITH HEADER LINE,
        lw_adrc     TYPE sadr,
        lw_gnre     TYPE /fhg/tgnre.

  DATA: l_data_str1(15),
        l_data_str2(15).


  fw_gnre-referencia =  fw_gnre-endda(6).
  fw_gnre-manual = 'X'.

  "Valida Preenchimento Data
  IF /fhg/tgnre-begda > /fhg/tgnre-endda.
    MESSAGE i032(/fhg/gnre).
    EXIT.
  ENDIF.

*  IF NOT g_check_data_9000 IS INITIAL.
*
*    PERFORM f_valida_periodo_gnre
*     TABLES lt_gnre_aux
*      USING fw_gnre
*            g_check_origem_9000
*            g_periodo_exato_9000.
*
*    IF NOT lt_gnre_aux[] IS INITIAL.
*
*      READ TABLE lt_gnre_aux WITH KEY origtp = fw_gnre-origtp manual = ''.
*
*      IF sy-subrc = 0.
*
*        WRITE lt_gnre_aux-begda TO l_data_str1.
*        WRITE lt_gnre_aux-endda TO l_data_str2.
*
*        MESSAGE w001
*          WITH lt_gnre_aux-gnreid
*               l_data_str1
*               l_data_str2.
*
*      ENDIF.
*    ENDIF.
*
*  ENDIF.
  " Verifica se a tabela /fhg/tgnre ja esta preenchida
  PERFORM f_seleciona_t_gnre USING fw_gnre-gnreid
                                   gv_check_gnre_5000.

  IF gv_check_gnre_5000 IS INITIAL." verifica se a tabela esta vazia e insere
    IF fw_gnre-regio IS INITIAL.

      "Chama função para preencher o campo de REGIO da GNRE
      CALL FUNCTION '/FHG/BI_FILIAL_GET_DETAIL'
        EXPORTING
          i_bukrs    = fw_gnre-bukrs
          i_branch   = fw_gnre-branch
        IMPORTING
          ew_address = lw_adrc
        EXCEPTIONS
          erro       = 1
          OTHERS     = 2.

      IF sy-subrc <> 0.
        CLEAR lw_adrc.
      ENDIF.

      fw_gnre-regio = lw_adrc-regio.

    ENDIF.

    CALL FUNCTION '/FHG/GNRE_INSERE'
      EXPORTING
        i_gnre            = fw_gnre
        i_check_data      = space
        i_check_so_origem = space
        i_commit          = g_commit_5000
      IMPORTING
        e_gnreid          = fw_gnre-gnreid
*       ew_gnre           = lw_gnre
        "TABLES
        "ET_GNRE_PERIODO          =
      EXCEPTIONS
        periodo_invalido  = 1
        erro_insercao     = 2
        erro_impressao    = 3
        OTHERS            = 4.

  ELSEIF gv_lnanc_5000 EQ 1 OR gv_lnanc_5000 EQ 0." verifica se o doc ja foi lançado e modifica.

    CALL FUNCTION '/FHG/GNRE_MODIFICA'
      EXPORTING
        i_gnre            = fw_gnre
        i_check_data      = space
        i_check_so_origem = space
        i_commit          = g_commit_5000
      EXCEPTIONS
        periodo_invalido  = 1
        erro_impressao    = 2
        erro_modificacao  = 3
        pagamento_lancado = 4
        OTHERS            = 5.

  ENDIF.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE 'I' NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ELSE.

    IF NOT g_check_data_9000 IS INITIAL.

      PERFORM f_valida_periodo_gnre
       TABLES lt_gnre_aux
        USING fw_gnre
              g_check_origem_9000
              g_periodo_exato_9000.

      IF NOT lt_gnre_aux[] IS INITIAL.

        READ TABLE lt_gnre_aux WITH KEY origtp = fw_gnre-origtp manual = ''.

        IF sy-subrc = 0.

          WRITE lt_gnre_aux-begda TO l_data_str1.
          WRITE lt_gnre_aux-endda TO l_data_str2.

          MESSAGE w001
            WITH lt_gnre_aux-gnreid
                 l_data_str1
                 l_data_str2.

        ENDIF.
      ENDIF.

    ENDIF.

    IF NOT f_fecha_tela IS INITIAL.
      SET SCREEN 0.
    ENDIF.

  ENDIF.


***  IF fw_gnre-gnreid IS NOT INITIAL.
***
***    IF fw_gnre-regio IS INITIAL.
***
***      "Chama função para preencher o campo de REGIO da GNRE
***      CALL FUNCTION 'J_1B_BRANCH_READ'
***        EXPORTING
***          branch  = fw_gnre-branch
***          company = fw_gnre-bukrs
***        IMPORTING
***          address = lw_adrc.
***
***      fw_gnre-regio = lw_adrc-regio.
***
***    ENDIF.
***
***    CALL FUNCTION '/FHG/GNRE_INSERE'
***      EXPORTING
***        i_gnre                   = fw_gnre
***        i_check_data             = space
***        i_check_so_origem        = space
***        i_commit                 = g_commit_6000
***     IMPORTING
***       e_gnreid                 = fw_gnre-gnreid
***     "TABLES
***        "ET_GNRE_PERIODO          =
***     EXCEPTIONS
***       periodo_invalido         = 1
***       erro_insercao            = 2
***       erro_impressao           = 3
***       OTHERS                   = 4.
***
***  ELSE.
***
***    CALL FUNCTION '/FHG/GNRE_MODIFICA'
***      EXPORTING
***        i_gnre            = fw_gnre
***        i_check_data      = space
***        i_check_so_origem = space
***        i_commit          = g_commit_6000
***      EXCEPTIONS
***        periodo_invalido  = 1
***        erro_impressao    = 2
***        erro_modificacao  = 3
***        pagamento_lancado = 4
***        OTHERS            = 5.
***
***  ENDIF.
***
***  IF sy-subrc <> 0.
***    MESSAGE ID sy-msgid TYPE 'I' NUMBER sy-msgno
***            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
***  ELSE.
***
***    IF NOT f_fecha_tela IS INITIAL.
***      SET SCREEN 0.
***    ENDIF.
***
***  ENDIF.

ENDFORM.                    " F_SALVAR_GNRE

*&---------------------------------------------------------------------*
*&      Form  F_C019_CACHE
*&---------------------------------------------------------------------*
FORM f_c019_cache  USING f_bukrs  TYPE /fhg/c019-bukrs
                         f_origtp TYPE /fhg/c019-origtp.

  CLEAR gt_c019_cache.

  READ TABLE gt_c019_cache WITH KEY bukrs = f_bukrs
                                    origtp = f_origtp
                           BINARY SEARCH.

  IF NOT sy-subrc IS INITIAL.

    SELECT SINGLE *
      FROM /fhg/c019
      INTO gt_c019_cache
     WHERE bukrs = f_bukrs
       AND origtp = f_origtp.

    IF sy-subrc IS INITIAL.
      APPEND gt_c019_cache.
      SORT gt_c019_cache BY bukrs origtp.
    ENDIF.

  ENDIF.

ENDFORM.                    " F_C019_CACHE

*&---------------------------------------------------------------------*
*&      Form  F_C020_CACHE
*&---------------------------------------------------------------------*
FORM f_c020_cache  USING f_bukrs  TYPE /fhg/c020-bukrs
                         f_oritp TYPE /fhg/c020-oritp.

  CLEAR gt_c020_cache.

  READ TABLE gt_c020_cache WITH KEY bukrs = f_bukrs
                                    oritp = f_oritp
                           BINARY SEARCH.

  IF NOT sy-subrc IS INITIAL.

    SELECT SINGLE *
      FROM /fhg/c020
      INTO gt_c020_cache
     WHERE bukrs = f_bukrs
       AND oritp = f_oritp.

    IF sy-subrc IS INITIAL.
      APPEND gt_c020_cache.
      SORT gt_c020_cache BY bukrs oritp.
    ENDIF.

  ENDIF.

ENDFORM.                    "f_c020_cache

*&---------------------------------------------------------------------*
*&      Form  DAM_DOCUMENT_CHANGE
*&---------------------------------------------------------------------*
FORM dam_document_change TABLES ft_dam_item STRUCTURE /fhg/tdam_item
                          USING fw_dam      TYPE /fhg/tdam.

  DATA: l_objectid    TYPE cdhdr-objectid.

  DATA: lw_n_dam      TYPE /fhg/tdam,
        lw_o_dam      TYPE /fhg/tdam,
        lw_x_dam_item TYPE TABLE OF /fhg/cdtdam_item,
        lw_y_dam_item TYPE TABLE OF /fhg/cdtdam_item,
        lw_y_item     TYPE /fhg/cdtdam_item,
        lt_item       TYPE TABLE OF /fhg/tdam_item.

  FIELD-SYMBOLS: <lfsw_item>       TYPE /fhg/tdam_item.

  CLEAR:  lw_x_dam_item[],
          lw_y_dam_item[].

  lw_n_dam = fw_dam.

  SELECT SINGLE *
    INTO lw_o_dam
    FROM /fhg/tdam
   WHERE damid = fw_dam-damid.

  APPEND LINES OF ft_dam_item TO lw_x_dam_item.

  SELECT *
    INTO CORRESPONDING FIELDS OF TABLE lt_item"lw_y_dam_item
    FROM /fhg/tdam_item
   WHERE damid = fw_dam-damid.

  LOOP AT lt_item ASSIGNING <lfsw_item>.
    MOVE-CORRESPONDING <lfsw_item> TO lw_y_item.
    APPEND lw_y_item TO lw_y_dam_item.
  ENDLOOP.

  CHECK NOT lw_o_dam IS INITIAL.
  CHECK NOT lw_y_dam_item[] IS INITIAL.

  l_objectid = fw_dam-damid.

  CALL FUNCTION '/FHG/DAM_WRITE_DOCUMENT'
    EXPORTING
      objectid          = l_objectid
      tcode             = sy-tcode
      utime             = sy-uzeit
      udate             = sy-datum
      username          = sy-uname
      n_fhg_tdam        = lw_n_dam
      o_fhg_tdam        = lw_o_dam
      upd_fhg_tdam      = 'U'
      upd_fhg_tdam_item = 'U'
    TABLES
      xfhg_tdam_item    = lw_x_dam_item
      yfhg_tdam_item    = lw_y_dam_item.

ENDFORM.                    " DAM_DOCUMENT_CHANGE

*&---------------------------------------------------------------------*
*&      Form  DARF_CHANGE_DOCUMENT
*&---------------------------------------------------------------------*
FORM darf_change_document USING fw_darf TYPE /fhg/tdarf.

  DATA: l_objectid  TYPE cdhdr-objectid.

  DATA: lw_o_darf      TYPE /fhg/tdarf.

  SELECT SINGLE *
    FROM /fhg/tdarf
    INTO lw_o_darf
    WHERE darfid = fw_darf-darfid.

  MOVE fw_darf-darfid TO l_objectid.

  CALL FUNCTION '/FHG/DARF_WRITE_DOCUMENT'
    EXPORTING
      objectid      = l_objectid
      tcode         = sy-tcode
      utime         = sy-uzeit
      udate         = sy-datum
      username      = sy-uname
      n_fhg_tdarf   = fw_darf
      o_fhg_tdarf   = lw_o_darf
      upd_fhg_tdarf = 'U'.

ENDFORM.                    " DARF_CHANGE_DOCUMENT

*&---------------------------------------------------------------------*
*&      Form  f_HISTORICO_DARF
*&---------------------------------------------------------------------*
FORM f_historico_darf USING fw_darf TYPE /fhg/tdarf.

  CALL FUNCTION '/FHG/DARF_HIST_MODIFICA'
    EXPORTING
      i_docnum = fw_darf-darfid
      i_exibe  = 'X'.

ENDFORM.                    " f_HISTORICO_DARF

*&---------------------------------------------------------------------*
*&      Form  F_HISTORICO_ITEM_DAM
*&---------------------------------------------------------------------*
FORM f_historico_item_dam USING fw_dam TYPE /fhg/tdam.

  CALL FUNCTION '/FHG/DAM_HIST_MODIFICA'
    EXPORTING
      i_damid = fw_dam-damid
      i_exibe = 'X'.

ENDFORM.                    " F_HISTORICO_ITEM_DAM

*&---------------------------------------------------------------------*
*&      Form  f_historico_gps
*&---------------------------------------------------------------------*
FORM f_historico_gps USING fw_gps TYPE /fhg/tgps.

  CALL FUNCTION '/FHG/GPS_HIST_MODIFICA'
    EXPORTING
      i_gpsid = fw_gps-gpsid
      i_exibe = 'X'.

ENDFORM.             " F_HISTORICO_GPS

*&---------------------------------------------------------------------*
*&      Form  f_historico_GNRE
*&---------------------------------------------------------------------*
FORM f_historico_gnre USING fw_gnre TYPE /fhg/tgnre.

  CALL FUNCTION '/FHG/GNRE_HIST_MODIFICA'
    EXPORTING
      i_gnreid = fw_gnre-gnreid
      i_exibe  = 'X'.

ENDFORM.             " F_HISTORICO_GNRE

*&---------------------------------------------------------------------*
*&      Form  DOMAIN_VALUE_GET
*&---------------------------------------------------------------------*
FORM domain_value_get  USING    f_domain
                                f_value
                       CHANGING f_descr.                    "#EC CALLED

  DATA: l_domname  TYPE dd07v-domname,
        l_domvalue TYPE dd07v-domvalue_l,
        l_ddtext   TYPE dd07v-ddtext.

  MOVE f_domain TO l_domname.
  MOVE f_value TO l_domvalue.

  CALL FUNCTION '/FHG/SET_GET_DOMAIN'
    EXPORTING
      i_domain = l_domname
      i_value  = l_domvalue
    IMPORTING
      e_descr  = l_ddtext.

  MOVE l_ddtext TO f_descr.

ENDFORM.                    "domain_value_get

*&---------------------------------------------------------------------*
*&      Form  f_codigo_receita_gnre
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->fw_gnre     text
*----------------------------------------------------------------------*
FORM f_codigo_receita_gnre  CHANGING fw_gnre TYPE /fhg/tgnre.

  PERFORM f_c023_cache USING fw_gnre-origtp
                             fw_gnre-regio.

  "Validação para preenchimento do codigo alternativo.
*  IF gt_c023_cache-altrec IS INITIAL .           " 1000156286
*    fw_gnre-altrec    = gt_c023_cache-origtp.    " 1000156286
*    /fhg/tgnre-altrec = gt_c023_cache-origtp.    " 1000156286
*  ELSE.                                          " 1000156286
*    fw_gnre-altrec    = gt_c023_cache-altrec.    " 1000156286
*    /fhg/tgnre-altrec = gt_c023_cache-altrec.    " 1000156286
*  ENDIF.                                         " 1000156286

  IF gt_c023_cache-altrec IS NOT INITIAL.         " 1000156286
    fw_gnre-altrec    = gt_c023_cache-altrec.     " 1000156286
    /fhg/tgnre-altrec = gt_c023_cache-altrec.     " 1000156286
  ENDIF.                                          " 1000156286

  IF fw_gnre-regio IS INITIAL.
    fw_gnre-regio = gt_c023_cache-regio.
  ENDIF.
  IF fw_gnre-codobri IS INITIAL.
    fw_gnre-codobri = gt_c023_cache-codobri.
  ENDIF.

  IF fw_gnre-indsapu IS INITIAL.
    fw_gnre-indsapu = gt_c023_cache-indsapu.
  ENDIF.

*  IF fw_gnre-taxgrp IS INITIAL.
*    fw_gnre-taxgrp = gt_c023_cache-taxgrp.
*  ENDIF.

ENDFORM.                    "f_codigo_receita_GNRE

*&---------------------------------------------------------------------*
*&      Form  F_C021_CACHE
*&---------------------------------------------------------------------*
FORM f_c021_cache USING f_bukrs  TYPE /fhg/c021-bukrs
                        f_branch TYPE /fhg/c021-branch
                        f_txjcd  TYPE /fhg/c021-txjcd
                        f_tprec  TYPE /fhg/c021-tprec.

  DATA lt_c021_cache   TYPE TABLE OF /fhg/c021.
  DATA lt_range_tprec  TYPE /fhg/guias_tprec_range_tab.
  DATA lt_range_bukrs  TYPE /fhg/guias_bukrs_range_tab.
  DATA lt_range_branch TYPE /fhg/guias_branch_range_tab.
  DATA lt_range_txjcd  TYPE /fhg/guias_txjcd_range_tab.
  DATA lw_range_tprec  TYPE /fhg/e_guias_tprec_range .
  DATA lw_range_bukrs  TYPE /fhg/e_guias_bukrs_range .
  DATA lw_range_branch TYPE /fhg/e_guias_branch_range.
  DATA lw_range_txjcd  TYPE /fhg/e_guias_txjcd_range.

  DATA: l_subrc TYPE sy-subrc.

  FIELD-SYMBOLS <lfsw_c021> TYPE /fhg/c021.

  lw_range_bukrs-sign   = 'I'              .
  lw_range_bukrs-option = 'EQ'             .
  lw_range_bukrs-low    = space            .
  APPEND lw_range_bukrs TO lt_range_bukrs  .
  lw_range_bukrs-low    = f_bukrs          .
  APPEND lw_range_bukrs TO lt_range_bukrs  .

  lw_range_branch-sign   = 'I'             .
  lw_range_branch-option = 'EQ'            .
  lw_range_branch-low    = space           .
  APPEND lw_range_branch TO lt_range_branch.
  lw_range_branch-low    = f_branch        .
  APPEND lw_range_branch TO lt_range_branch.

  lw_range_txjcd-sign   = 'I'             .
  lw_range_txjcd-option = 'EQ'            .
  lw_range_txjcd-low    = space           .
  APPEND lw_range_txjcd TO lt_range_txjcd .
  lw_range_txjcd-low    = f_txjcd         .
  APPEND lw_range_txjcd TO lt_range_txjcd .

  lw_range_tprec-sign    = 'I'             .
  lw_range_tprec-option  = 'EQ'            .
  lw_range_tprec-low     = space           .
  APPEND lw_range_tprec  TO lt_range_tprec .
  lw_range_tprec-low   = f_tprec        .
  APPEND lw_range_tprec TO lt_range_tprec.


  IF gt_c021_cache-bukrs  = f_bukrs  AND
     gt_c021_cache-branch = f_branch AND
     gt_c021_cache-txjcd  = f_txjcd  AND
     gt_c021_cache-tprec  = f_tprec  .
    EXIT.
  ENDIF.

  CLEAR gt_c021_cache.

  SORT gt_c021_cache BY bukrs ASCENDING branch DESCENDING txjcd DESCENDING tprec DESCENDING.

  l_subrc = 4.

  LOOP AT gt_c021_cache.

    CLEAR l_subrc.

    IF gt_c021_cache-bukrs  IN lt_range_bukrs   AND
       gt_c021_cache-branch IN lt_range_branch  AND
       gt_c021_cache-txjcd  IN lt_range_txjcd   AND
       gt_c021_cache-tprec  IN lt_range_tprec.

      l_subrc  = 0.
      EXIT.

    ELSE.

      l_subrc = 8.

    ENDIF.

  ENDLOOP.

  IF NOT l_subrc IS INITIAL.

    SELECT SINGLE *
      FROM /fhg/c021
      INTO gt_c021_cache
     WHERE bukrs  IN lt_range_bukrs
       AND branch IN lt_range_branch
       AND txjcd  IN lt_range_txjcd
       AND tprec  IN lt_range_tprec.

    IF sy-subrc IS INITIAL.
      INSERT gt_c021_cache INTO TABLE gt_c021_cache.
    ENDIF.

  ENDIF.

ENDFORM.                    " F_C021_CACHE

*&---------------------------------------------------------------------*
*&      Form  F_C024_CACHE
*&---------------------------------------------------------------------*
FORM f_c024_cache  USING  f_regio  TYPE /fhg/c024-regio
                          f_origtp TYPE /fhg/c024-origtp.

  CLEAR gt_c024_cache.

  IF gt_c024_cache-regio  = f_regio AND
     gt_c024_cache-origtp = f_origtp.
    EXIT.
  ENDIF.

  CLEAR gt_c024_cache.

  READ TABLE gt_c024_cache WITH KEY regio  = f_regio
                                    origtp = f_origtp
                           BINARY SEARCH.

  IF NOT sy-subrc IS INITIAL.

    SELECT SINGLE *
      FROM /fhg/c024
      INTO gt_c024_cache
     WHERE regio  = f_regio
      AND  origtp = f_origtp.

    IF sy-subrc IS INITIAL.
      APPEND gt_c024_cache.
      SORT gt_c024_cache BY regio origtp.
    ENDIF.

  ENDIF.

ENDFORM.                    " F_C024_CACHE

*&---------------------------------------------------------------------*
*&      Form  F_C023_CACHE
*&---------------------------------------------------------------------*
FORM f_c023_cache  USING  f_origtp TYPE /fhg/c023-origtp
                          f_regio TYPE /fhg/c023-regio.

  CLEAR gt_c023_cache.

  READ TABLE gt_c023_cache WITH KEY origtp = f_origtp
                                    regio = f_regio
                            BINARY SEARCH.

  IF sy-subrc NE 0.

    SELECT *
      FROM /fhg/c023
      INTO TABLE gt_c023_cache
     WHERE regio EQ f_regio.                            "#EC CI_NOFIRST

    IF sy-subrc IS INITIAL.
      "APPEND gt_c023_cache.
      SORT gt_c023_cache BY origtp regio.

      READ TABLE gt_c023_cache WITH KEY origtp = f_origtp
                                        regio = f_regio
                                        BINARY SEARCH.
      IF sy-subrc <> 0.
        CLEAR gt_c023_cache.
      ENDIF.

    ENDIF.

  ENDIF.

ENDFORM.                    " F_C023_CACHE

*&---------------------------------------------------------------------*
*&      Form  F_SET_DOCTOS_EXIBE
*&---------------------------------------------------------------------*
FORM f_set_doctos_exibe  USING f_setid TYPE /fhg/tset-setid
                               f_commit.

  CHECK NOT f_setid IS INITIAL.

  CALL FUNCTION '/FHG/SET_EDITA2'
    EXPORTING
      i_setid             = f_setid
      i_display           = 'X'
      i_commit            = f_commit
    EXCEPTIONS
      set_inexistente     = 1
      erro_parametrizacao = 2
      OTHERS              = 3.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.                    " F_SET_DOCTOS_EXIBE

*&---------------------------------------------------------------------*
*&      Form  f_inibe_campos
*&---------------------------------------------------------------------*
FORM f_inibe_campos TABLES ft_fieldcat LIKE gt_fieldcat.

  LOOP AT ft_fieldcat.

    CASE ft_fieldcat-fieldname.
      WHEN 'OBJECTID'.
        ft_fieldcat-no_out = 'X'.
        MODIFY ft_fieldcat TRANSPORTING no_out.
      WHEN 'CHANGENR'.
        ft_fieldcat-no_out = 'X'.
        MODIFY ft_fieldcat TRANSPORTING no_out.
      WHEN 'USERNAME'.
        ft_fieldcat-no_out = 'X'.
        MODIFY ft_fieldcat TRANSPORTING no_out.
      WHEN 'DEPARTMENT'.
        ft_fieldcat-no_out = 'X'.
        MODIFY ft_fieldcat TRANSPORTING no_out.
      WHEN 'TCODE'.
        ft_fieldcat-no_out = 'X'.
        MODIFY ft_fieldcat TRANSPORTING no_out.
      WHEN 'TABNAME'.
        ft_fieldcat-no_out = 'X'.
        MODIFY ft_fieldcat TRANSPORTING no_out.
      WHEN 'TABKEY'.
        ft_fieldcat-no_out = 'X'.
        MODIFY ft_fieldcat TRANSPORTING no_out.
      WHEN 'FNAME'.
        ft_fieldcat-no_out = 'X'.
        MODIFY ft_fieldcat TRANSPORTING no_out.
      WHEN 'FTEXT'.
        ft_fieldcat-no_out = 'X'.
        MODIFY ft_fieldcat TRANSPORTING no_out.
      WHEN 'SCRTEXT_S'.
        ft_fieldcat-no_out = 'X'.
        MODIFY ft_fieldcat TRANSPORTING no_out.
      WHEN 'SCRTEXT_M'.
        ft_fieldcat-no_out = 'X'.
        MODIFY ft_fieldcat TRANSPORTING no_out.
      WHEN 'CHNGIND'.
        ft_fieldcat-no_out = 'X'.
        MODIFY ft_fieldcat TRANSPORTING no_out.
      WHEN 'TEXT_CASE'.
        ft_fieldcat-no_out = 'X'.
        MODIFY ft_fieldcat TRANSPORTING no_out.
      WHEN 'KEYGUID'.
        ft_fieldcat-no_out = 'X'.
        MODIFY ft_fieldcat TRANSPORTING no_out.
      WHEN 'TABKEY254'.
        ft_fieldcat-no_out = 'X'.
        MODIFY ft_fieldcat TRANSPORTING no_out.
      WHEN 'EXT_KEYLEN'.
        ft_fieldcat-no_out = 'X'.
        MODIFY ft_fieldcat TRANSPORTING no_out.
      WHEN 'KEYGUID_STR'.
        ft_fieldcat-no_out = 'X'.
        MODIFY ft_fieldcat TRANSPORTING no_out.
      WHEN 'VALUE_OLD'.
        ft_fieldcat-no_out = 'X'.
        MODIFY ft_fieldcat TRANSPORTING no_out.
      WHEN 'VALUE_NEW'.
        ft_fieldcat-no_out = 'X'.
        MODIFY ft_fieldcat TRANSPORTING no_out.
    ENDCASE.

  ENDLOOP.

ENDFORM.                    "f_inibe_campos

*&---------------------------------------------------------------------*
*&      Form  F_SORTCAT
*&---------------------------------------------------------------------*
FORM f_sortcat TABLES ft_sort LIKE gt_sort .

  DATA lw_sort LIKE LINE OF gt_sort.

  lw_sort-spos      = 1.
  lw_sort-fieldname = 'NAME_FIRST'.
  APPEND lw_sort TO ft_sort.

  lw_sort-spos      = 2.
  lw_sort-fieldname = 'NAME_LAST'.
  APPEND lw_sort TO ft_sort.

  lw_sort-spos      = 3.
  lw_sort-fieldname = 'UDATE'.
  APPEND lw_sort TO ft_sort.

  lw_sort-spos      = 4.
  lw_sort-fieldname = 'UTIME'.
  APPEND lw_sort TO ft_sort.

ENDFORM.                    " F_SORTCAT

*&---------------------------------------------------------------------*
*&      Form  F_CHECK_FILIAL_GNRE
*&---------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_check_filial_gnre .

  DATA lw_adrc TYPE  sadr.

  IF /fhg/tgnre-branch IS INITIAL OR
     /fhg/tgnre-bukrs IS INITIAL.

    CLEAR /fhg/tgnre-regio.
  ELSE.

    "Chama função para preencher o campo de REGIO da GNRE
    CALL FUNCTION '/FHG/BI_FILIAL_GET_DETAIL'
      EXPORTING
        i_bukrs    = /fhg/tgnre-bukrs
        i_branch   = /fhg/tgnre-branch
      IMPORTING
        ew_address = lw_adrc
      EXCEPTIONS
        erro       = 1
        OTHERS     = 2.

    IF sy-subrc <> 0.
      CLEAR lw_adrc.
    ENDIF.

    /fhg/tgnre-regio = lw_adrc-regio.

  ENDIF.

ENDFORM.                    " F_CHECK_FILIAL_GNRE

*&---------------------------------------------------------------------*
*&      Form  CHECK_RETENCAO
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM check_retencao CHANGING fw_gps TYPE /fhg/tgps.

  DATA: l_vlr_princ TYPE /fhg/gps_vlr_princ.

  DATA: lw_c062 TYPE /fhg/c062,
        lw_c063 TYPE /fhg/c063.

  RANGES: lr_forn   FOR /fhg/tgps-fornecedor,
          lr_oriid  FOR /fhg/tgps-oriid,
          lr_oriit  FOR /fhg/tgps-oriit.

*  SELECT SINGLE *
  SELECT *
    FROM /fhg/c062 UP TO 1 ROWS
    INTO lw_c062
    WHERE oritp EQ fw_gps-oritp AND
          begda <= fw_gps-budat AND
          endda >= fw_gps-budat.
  ENDSELECT.

  IF sy-subrc EQ 0.

    SELECT SINGLE *
      FROM /fhg/c063
      INTO lw_c063
     WHERE oritp = lw_c062-oritp
       AND begda = lw_c062-begda
       AND oriid = fw_gps-oriid
       AND oriit = fw_gps-oriit.

    IF sy-subrc IS INITIAL.

      IF NOT lw_c062-indor IS INITIAL.

        lr_oriid-sign = 'I'.
        lr_oriid-option = 'EQ'.
        lr_oriid-low = fw_gps-oriid.
        APPEND lr_oriid.

        lr_oriit-sign = 'I'.
        lr_oriit-option = 'EQ'.
        lr_oriit-low = fw_gps-oriit.
        APPEND lr_oriit.

      ENDIF.

      IF NOT lw_c062-indfo IS INITIAL.
        lr_forn-sign = 'I'.
        lr_forn-option = 'EQ'.
        lr_forn-low = fw_gps-fornecedor.
        APPEND lr_forn.
      ENDIF.

      SELECT *
        INTO TABLE gt_gps_ret
        FROM /fhg/tgps
       WHERE agrid EQ space
         AND oriid IN lr_oriid
         AND oriit IN lr_oriit
         AND fornecedor IN lr_forn
         AND cancel = ''.

*       Somar valores agrupados com a gps atual
*       Se soma < valor minimo
*         Nao agrupa nada
*         Insere a gps atual em tgps_ret
*       Senao
*         Agrupa as guias encontradas (atraves de tgps-agrid)
*         elimina as guias agrupadas de tgps_ret

      CLEAR l_vlr_princ.
      l_vlr_princ = l_vlr_princ + fw_gps-vlr_princ.

      LOOP AT gt_gps_ret.
        l_vlr_princ = l_vlr_princ + gt_gps_ret-vlr_princ.
      ENDLOOP.

      IF l_vlr_princ > lw_c062-vlr_minimo.

        LOOP AT gt_gps_ret.

          gt_gps_ret-agrid = fw_gps-gpsid.
          gt_gps_ret-imp_guia   = 'X'.

          MODIFY gt_gps_ret INDEX sy-tabix.

          CALL FUNCTION '/FHG/GPS_UPDATE_TASK'
            IN UPDATE TASK
            EXPORTING
              i_gps      = gt_gps_ret
              i_operacao = 'I'.

        ENDLOOP.

        fw_gps-agrid = fw_gps-gpsid.
        fw_gps-imp_guia = 'X'.

      ENDIF.

    ELSE.
      fw_gps-agrid = fw_gps-gpsid.
    ENDIF.

  ELSE.
    fw_gps-agrid = fw_gps-gpsid.
    fw_gps-imp_guia = 'X'.
  ENDIF.

  CLEAR gt_gps_ret.
  CLEAR gt_gps_ret[].
  CLEAR gt_gps_aux.

ENDFORM.                    " CHECK_RETENCAO

*&---------------------------------------------------------------------*
*&      Form  CHECK_IMPRIMIR
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM check_imprimir .
  EXIT.
*  DATA l_agrid TYPE /fhg/gps_agrid.
*
*  LOOP AT gt_gps_aux.
*
*    SELECT SINGLE agrid
*      FROM /fhg/tgps
*      INTO l_agrid
*      WHERE gpsid = gt_gps_aux-gpsid.
*
*    CHECK sy-subrc EQ 0.
*
*    IF l_agrid IS NOT INITIAL AND
*       l_agrid NE gt_gps_aux-gpsid.
*
*      DELETE gt_gps_aux INDEX sy-tabix.
*
*      SELECT SINGLE *
*        FROM /fhg/tgps
*        INTO gt_gps_aux
*        WHERE gpsid = gt_gps_aux-agrid.
*
*      CHECK sy-subrc EQ 0.
*      APPEND gt_gps_aux.
*
*    ELSEIF l_agrid IS INITIAL.
*
*      DELETE gt_gps_aux INDEX sy-tabix.
*
*      MESSAGE e044 RAISING valor_minimo.
*
*    ENDIF.
*
*  ENDLOOP.
*
*  SORT gt_gps_aux BY gpsid.
*
*  DELETE ADJACENT DUPLICATES FROM gt_gps_aux COMPARING gpsid.

ENDFORM.                    " CHECK_IMPRIMIR

*&---------------------------------------------------------------------*
*&      Form  f_docto_pgto
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM f_docto_pgto USING f_pgtid.

  CALL FUNCTION '/FHG/INTCONT_GERA_DOC_FINAL'
    EXPORTING
      i_pgtid  = f_pgtid
      i_commit = 'X'
    EXCEPTIONS
      erro     = 1
      OTHERS   = 2.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
    WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.                    "f_docto_pgto

*&---------------------------------------------------------------------*
*&      Form  POPUP_GERA_DOC_DARF
*&---------------------------------------------------------------------*
FORM popup_gera_doc USING f_pgtid.                          "#EC CALLED

*  DATA l_answer.

  CHECK f_pgtid IS INITIAL.
**  CHECK f_pgtid IS NOT INITIAL.
**
**  CALL FUNCTION 'POPUP_TO_CONFIRM'
**    EXPORTING
**      text_question  = text-011
**      start_column   = 15
**      start_row      = 6
**    IMPORTING
**      answer         = l_answer
**    EXCEPTIONS
**      text_not_found = 1
**      OTHERS         = 2.
**
**  IF sy-subrc NE 0.
**    MESSAGE ID sy-msgid TYPE 'I' NUMBER sy-msgno
**    WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
**  ENDIF.

**  CASE l_answer.
**    WHEN '1'.
  PERFORM f_docto_pgto USING f_pgtid.
**  ENDCASE.

ENDFORM.                    "popup_gera_doc
*&---------------------------------------------------------------------*
*&      Form  F_CONTROL_5000
*&---------------------------------------------------------------------*
FORM f_control_5000 .

  DATA: l_statu,
        l_belnr TYPE /fhg/tpgto-belnr.

  CLEAR l_belnr.

  CALL FUNCTION '/FHG/INTCONT_CHECK_STATUS'
    EXPORTING
      i_pgtid = /fhg/tgnre-pgtid
    IMPORTING
      e_statu = l_statu
*     e_augdt = /fhg/tgnre-augdt
*     e_augbl = /fhg/tgnre-augbl
*     e_auggj = /fhg/tgnre-auggj
*     e_belnr = /fhg/tgnre-belnr
*     e_gjahr = /fhg/tgnre-gjahr
    EXCEPTIONS
      erro    = 1
      OTHERS  = 2. "#EC FB_RC

  IF l_statu EQ 'L'.
    gv_lnanc_5000 = '0'.
  ELSE.
    gv_lnanc_5000 = '1'.
  ENDIF.

ENDFORM.                    " F_CONTROL_5000
*&---------------------------------------------------------------------*
*&      Form  F_CONTROL_6000
*&---------------------------------------------------------------------*
FORM f_control_6000 .

  DATA: l_statu,
        l_belnr TYPE /fhg/tpgto-belnr.

  CLEAR l_belnr.

  CALL FUNCTION '/FHG/INTCONT_CHECK_STATUS'
    EXPORTING
      i_pgtid = /fhg/tgnre-pgtid
    IMPORTING
      e_statu = l_statu
*     e_augdt = /fhg/tgnre-augdt
*     e_augbl = /fhg/tgnre-augbl
*     e_auggj = /fhg/tgnre-auggj
*     e_belnr = /fhg/tgnre-belnr
*     e_gjahr = /fhg/tgnre-gjahr
    EXCEPTIONS
      erro    = 1
      OTHERS  = 2. "#EC FB_RC

  IF l_statu EQ 'L'.
    gv_lnanc_6000 = '0'.
  ELSE.
    gv_lnanc_6000 = '1'.
  ENDIF.

*  " importa campo belnr da tela 1000.
*  IMPORT tpgto_belnr  TO l_belnr
*       FROM MEMORY ID 'M_BELNR'.
*
*  IF l_belnr IS NOT INITIAL.
*    gv_lnanc_6000 = '0'.
*  ENDIF.

ENDFORM.                    " F_CONTROL_6000
*&---------------------------------------------------------------------*
*&      Form  F_CONTROL_8000
*&---------------------------------------------------------------------*
FORM f_control_8000 .

  DATA: l_statu.

  CALL FUNCTION '/FHG/INTCONT_CHECK_STATUS'
    EXPORTING
      i_pgtid = /fhg/tgps-pgtid
    IMPORTING
      e_statu = l_statu
*     e_augdt = /fhg/tgnre-augdt
*     e_augbl = /fhg/tgnre-augbl
*     e_auggj = /fhg/tgnre-auggj
*     e_belnr = /fhg/tgnre-belnr
*     e_gjahr = /fhg/tgnre-gjahr
    EXCEPTIONS
      erro    = 1
      OTHERS  = 2.        "#EC FB_RC
                                                          "#EC CI_SUBRC

  IF l_statu EQ 'L'.
    gv_lnanc_8000 = '0'.
  ELSE.
    gv_lnanc_8000 = '1'.
  ENDIF.

  " Se tem ID do débito, também não deixa
  " alterar campos de valor, empresa, etc
  IF /fhg/tgps-debid IS NOT INITIAL.
    gv_lnanc_8000 = '0'.
  ENDIF.

ENDFORM.                    " F_CONTROL_8000
*&---------------------------------------------------------------------*
*&      Form  F_CONTROL_9000
*&---------------------------------------------------------------------*
FORM f_control_9000 .

  DATA: l_statu TYPE /fhg/pgto_statu.

  CALL FUNCTION '/FHG/INTCONT_CHECK_STATUS'
    EXPORTING
      i_pgtid = /fhg/tdarf-pgtid
    IMPORTING
      e_statu = l_statu
*     e_augdt = /fhg/tgnre-augdt
*     e_augbl = /fhg/tgnre-augbl
*     e_auggj = /fhg/tgnre-auggj
*     e_belnr = /fhg/tgnre-belnr
*     e_gjahr = /fhg/tgnre-gjahr
    EXCEPTIONS
      erro    = 1
      OTHERS  = 2.        "#EC FB_RC
                                                          "#EC CI_SUBRC

  IF ( l_statu EQ 'L')  OR ( l_statu EQ 'C') .
    gv_lnanc_9000 = '0'.
  ELSE.
    gv_lnanc_9000 = '1'.
  ENDIF.

*  " importa campo belnr da tela 1000.
*  IMPORT tpgto_belnr  TO l_belnr
*       FROM MEMORY ID 'M_BELNR'.
*
*  IF l_belnr IS NOT INITIAL.
*    gv_lnanc_9000 = '0'.
*  ENDIF.

  " Se tem ID do débito, também não deixa
  " alterar campos de valor, empresa, etc
  IF /fhg/tdarf-debid IS NOT INITIAL.
    gv_lnanc_9000 = '0'.
  ENDIF.

ENDFORM.                    " F_CONTROL_9000
*&---------------------------------------------------------------------*
*&      Form  F_CONTROL_7000
*&---------------------------------------------------------------------*
FORM f_control_7000 .

  DATA: l_statu,
      l_belnr TYPE /fhg/tpgto-belnr.

  CLEAR l_belnr.

  CALL FUNCTION '/FHG/INTCONT_CHECK_STATUS'
    EXPORTING
      i_pgtid = /fhg/tdam-pgtid
    IMPORTING
      e_statu = l_statu
*     e_augdt = /fhg/tgnre-augdt
*     e_augbl = /fhg/tgnre-augbl
*     e_auggj = /fhg/tgnre-auggj
*     e_belnr = /fhg/tgnre-belnr
*     e_gjahr = /fhg/tgnre-gjahr
    EXCEPTIONS
      erro    = 1
      OTHERS  = 2.
  IF sy-subrc EQ 0.

    IF l_statu EQ 'L' OR l_statu EQ 'C'.
      gv_lnanc_7000 = '0'.
    ELSE.
      gv_lnanc_7000 = '1'.
    ENDIF.

  ENDIF.

*  " importa campo belnr da tela 1000.
*  IMPORT tpgto_belnr  TO l_belnr
*       FROM MEMORY ID 'M_BELNR'.
*
*  IF l_belnr IS NOT INITIAL.
*    gv_lnanc_7000 = '0'.
*  ENDIF.

ENDFORM.                    " F_CONTROL_7000
*&---------------------------------------------------------------------*
*&      Form  F_SELECIONA_T_GNRE_6000
*&---------------------------------------------------------------------*

FORM f_seleciona_t_gnre  USING f_gnreid
                               f_check_gnre_6000.


  f_check_gnre_6000 = ''.
  SELECT COUNT( * ) FROM /fhg/tgnre
  WHERE gnreid = f_gnreid.

  IF sy-subrc EQ 0.

    f_check_gnre_6000 = 'X'.

  ENDIF.

ENDFORM.                    " F_SELECIONA_T_GNRE_6000
*&---------------------------------------------------------------------*
*&      Form  F_SELECIONA_T_GPS
*&---------------------------------------------------------------------*
FORM f_seleciona_t_gps  USING    f_gps_gpsid
                                 f_check_gps_8000.

  f_check_gps_8000 = ''.
  SELECT COUNT( * ) FROM /fhg/tgps
  WHERE gpsid = f_gps_gpsid.

  IF sy-subrc EQ 0.

    f_check_gps_8000 = 'X'.

  ENDIF.

ENDFORM.                    " F_SELECIONA_T_GPS
*&---------------------------------------------------------------------*
*&      Form  F_SELECIONA_T_DAM
*&---------------------------------------------------------------------*
*       text
FORM f_seleciona_t_dam  USING    f_dam_damid
                                 f_check_dam_7000.

  f_check_dam_7000 = ''.
  SELECT COUNT( * ) FROM /fhg/tdam
  WHERE damid = f_dam_damid.

  IF sy-subrc EQ 0.

    f_check_dam_7000 = 'X'.

  ENDIF.

ENDFORM.                    " F_SELECIONA_T_DAM
*&---------------------------------------------------------------------*
*&      Form  F_SELECIONA_T_DARF
*&---------------------------------------------------------------------*
FORM f_seleciona_t_darf  USING    f_darf_darfid
                                  f_check_darf_9000.

  f_check_darf_9000 = ''.
  SELECT COUNT( * ) FROM /fhg/tdarf
  WHERE darfid = f_darf_darfid.

  IF sy-subrc EQ 0.

    f_check_darf_9000 = 'X'.

  ENDIF.

ENDFORM.                    " F_SELECIONA_T_DARF
*&---------------------------------------------------------------------*
*&      Form  F_SALVAR_DEBITO_darf
*&---------------------------------------------------------------------*
FORM f_salvar_debito_darf USING  fw_darf TYPE /fhg/tdarf.

  DATA: l_cab      TYPE /fhg/e_cab_debito,
        lw_debitos TYPE /fhg/tdebitos,
        lt_debitos TYPE TABLE OF /fhg/tdebitos.

  l_cab-bukrs        = fw_darf-bukrs.
  l_cab-branch       = fw_darf-branch.
  l_cab-periodo      = fw_darf-periodo.
  l_cab-cod_guia     = fw_darf-origtp.
  l_cab-vlr_debito   = fw_darf-vlr_princ.
  l_cab-vlr_multa    = fw_darf-vlr_multa.
  l_cab-vlr_juros    = fw_darf-vlr_juros.
  l_cab-vencimento   = fw_darf-vencimento.
  l_cab-bldat        = fw_darf-budat.
  l_cab-waers        = fw_darf-waers.
  l_cab-begda        = fw_darf-begda.
  l_cab-endda        = fw_darf-endda.
  l_cab-budat        = fw_darf-budat.
  l_cab-tipout       = 'D'.

  IF fw_darf-debid IS INITIAL.

    CALL FUNCTION '/FHG/DEBITO_INSERE'
      EXPORTING
        i_cab            = l_cab
        i_tp_exec        = 'A'
        i_commit         = ''
        i_check_data     = ''
        i_gera_guias     = ''
      IMPORTING
        e_debid          = /fhg/tdarf-debid
        e_setid          = /fhg/tdarf-setid
      EXCEPTIONS
        chamada_invalida = 1
        erro             = 2
        OTHERS           = 3.

    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

  ELSE.

    CALL FUNCTION '/FHG/DEBITO_RECUPERA'
      EXPORTING
        i_debid            = fw_darf-debid
      IMPORTING
        e_debito           = lw_debitos
      EXCEPTIONS
        debito_inexistente = 1
        OTHERS             = 2.

    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ELSE.

      MOVE-CORRESPONDING l_cab TO lw_debitos.
      APPEND lw_debitos TO lt_debitos.

      CALL FUNCTION '/FHG/INS_DEBITOS'
        IN UPDATE TASK
        TABLES
          t_debitos = lt_debitos.

      IF sy-subrc <> 0.
        MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
                WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
      ENDIF.
    ENDIF.

  ENDIF.

ENDFORM.                    " F_SALVAR_DEBITO_darf
*&---------------------------------------------------------------------*
*&      Form  F_CHECK_PERIOD_DARF
*&---------------------------------------------------------------------*
FORM f_check_period_darf .
  /fhg/tdarf-periodo = /fhg/tdarf-endda.
ENDFORM.                    " F_CHECK_PERIOD_DARF

*&---------------------------------------------------------------------*
*&      Form  F_SALVAR_DEBITO_GPS
*&---------------------------------------------------------------------*
FORM f_salvar_debito_gps USING fw_gps TYPE /fhg/tgps.       "#EC CALLED

  DATA l_cab          TYPE /fhg/e_cab_debito.

  IF fw_gps-debid IS INITIAL.

    l_cab-bukrs        = fw_gps-bukrs.
    l_cab-branch       = fw_gps-branch.
    l_cab-periodo      = fw_gps-endda.
    l_cab-cod_guia     = fw_gps-oritp.
    l_cab-vlr_debito   = fw_gps-vlr_princ.
    l_cab-vlr_multa    = fw_gps-vlr_multa.
    l_cab-vlr_juros    = fw_gps-vlr_juros.
    l_cab-vencimento   = fw_gps-vencimento.
    l_cab-bldat        = fw_gps-bldat.
    l_cab-budat        = fw_gps-budat.
    l_cab-waers        = fw_gps-waers.
    l_cab-begda        = fw_gps-begda.
    l_cab-endda        = fw_gps-endda.
    l_cab-tipout       = 'G'.

    CALL FUNCTION '/FHG/DEBITO_INSERE'
      EXPORTING
        i_cab            = l_cab
        i_tp_exec        = 'A'
        i_commit         = ''
        i_check_data     = ''
        i_gera_guias     = ''
      IMPORTING
        e_debid          = /fhg/tgps-debid
        e_setid          = /fhg/tgps-setid
      EXCEPTIONS
        chamada_invalida = 1
        erro             = 2
        OTHERS           = 3.

    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

  ENDIF.

ENDFORM.                    " F_SALVAR_DEBITO_GPS
*&---------------------------------------------------------------------*
*&      Form  F_SALVAR_DEBITO_GNRE
*&---------------------------------------------------------------------*
FORM f_salvar_debito_gnre  USING fw_gnre TYPE /fhg/tgnre.   "#EC CALLED

  DATA l_cab          TYPE /fhg/e_cab_debito.

  IF fw_gnre-debid IS INITIAL.

    l_cab-bukrs        = fw_gnre-bukrs.
    l_cab-branch       = fw_gnre-branch.
    l_cab-periodo      = fw_gnre-endda.
    l_cab-cod_guia     = fw_gnre-origtp.
    l_cab-vlr_debito   = fw_gnre-vlr_princ.
    l_cab-vlr_multa    = fw_gnre-vlr_multa.
    l_cab-vlr_juros    = fw_gnre-vlr_juros.
    l_cab-vlr_outras   = fw_gnre-vlr_tax_exp.
    l_cab-vencimento   = fw_gnre-vencimento.
    l_cab-budat        = fw_gnre-budat.
    l_cab-bldat        = fw_gnre-budat.
    l_cab-waers        = fw_gnre-waers.
    l_cab-begda        = fw_gnre-begda.
    l_cab-endda        = fw_gnre-endda.
    l_cab-tipout       = 'N'.

    CALL FUNCTION '/FHG/DEBITO_INSERE'
      EXPORTING
        i_cab            = l_cab
        i_tp_exec        = 'A'
        i_commit         = ''
        i_check_data     = ''
        i_gera_guias     = ''
      IMPORTING
        e_debid          = /fhg/tgnre-debid
        e_setid          = /fhg/tgnre-setid
      EXCEPTIONS
        chamada_invalida = 1
        erro             = 2
        OTHERS           = 3.

    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

  ENDIF.

ENDFORM.                    " F_SALVAR_DEBITO_GNRE

*&---------------------------------------------------------------------*
*&      Form  F_TRATA_TAX
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM f_trata_tax  USING f_origtp TYPE /fhg/gnre_origtp
                        f_regio  TYPE regio
                        f_bukrs  TYPE bukrs
                        f_branch TYPE /fhg/j_1bbranc_
               CHANGING f_vlr_tax_exp TYPE /fhg/gnre_vlr_tax_exp.

  PERFORM f_c617_cache USING f_bukrs f_branch f_origtp.
  IF gt_c617_cache IS INITIAL.

    PERFORM f_c024_cache USING f_regio f_origtp.

    IF NOT gt_c024_cache IS INITIAL AND
           f_vlr_tax_exp IS INITIAL.
      MOVE gt_c024_cache-taxdefault TO f_vlr_tax_exp.
    ENDIF.

  ELSE.
    IF NOT gt_c617_cache IS INITIAL AND
           f_vlr_tax_exp IS INITIAL.
      MOVE gt_c617_cache-taxdefault TO f_vlr_tax_exp.
    ENDIF.
  ENDIF.

ENDFORM.                    " F_TRATA_TAX
*&---------------------------------------------------------------------*
*&      Form  F_DAM_VALID_VAL_PAGO
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM f_dam_valid_val_pago  CHANGING f_dam TYPE /fhg/tdam.

  DATA: l_statu TYPE /fhg/e_dam_alv2-statu,
        l_augdt TYPE /fhg/e_dam_alv2-augdt,
        l_augbl TYPE /fhg/e_dam_alv2-augbl,
        l_auggj TYPE /fhg/e_dam_alv2-auggj.
  "tl_bseg TYPE TABLE OF bseg.

  "DATA l_augbl_bseg TYPE bseg-augbl.

  CHECK NOT f_dam-pgtid IS INITIAL.

  CALL FUNCTION '/FHG/INTCONT_CHECK_STATUS'
    EXPORTING
      i_pgtid = f_dam-pgtid
    IMPORTING
      e_statu = l_statu
      e_augdt = l_augdt
      e_augbl = l_augbl
      e_auggj = l_auggj
    EXCEPTIONS
      erro    = 1
      OTHERS  = 2. "#EC FB_RC
                                                          "#EC CI_SUBRC

  "CHECK NOT l_augbl IS INITIAL.
  "l_augbl_bseg = l_augbl.

** Recebe o valor pago
**  READ TABLE tl_bseg INTO lw_bseg WITH KEY augbl = l_augbl.
*  READ TABLE tl_bseg INTO lw_bseg WITH KEY augbl = l_augbl_bseg.
*  CHECK sy-subrc IS INITIAL.
*
*  f_dam-vlr_ja_pago = lw_bseg-wrbtr.

ENDFORM.                    " F_DAM_VALID_VAL_PAGO
*&---------------------------------------------------------------------*
*&      Form  VERIFICA_DARF_RESS
*&---------------------------------------------------------------------*
*       Verificar se DARF já tem Ressarcimento
*----------------------------------------------------------------------*
FORM verifica_darf_ress  USING pi_debid     TYPE /fhg/debid
                      CHANGING po_tem_ress  TYPE abap_bool.

  DATA: l_ressid TYPE /fhg/ressid.

  po_tem_ress = abap_false.

  CHECK pi_debid IS NOT INITIAL.
  CHECK g_display_9000 IS INITIAL.

*  SELECT SINGLE ressid
  SELECT ressid
    INTO l_ressid
    FROM /fhg/tdebitos_rh UP TO 1 ROWS
   WHERE debid  EQ pi_debid
     AND cancel NE abap_true.
  ENDSELECT.
  IF sy-subrc EQ 0.
    po_tem_ress = abap_true.
  ENDIF.

ENDFORM.                    " VERIFICA_DARF_RESS
*&---------------------------------------------------------------------*
*&      Form  F_DARF_BUSCA_VLR_RESSARC
*&---------------------------------------------------------------------*
*       Buscar Valor de Ressarcimento já efetuado para a DARF
*----------------------------------------------------------------------*
FORM f_darf_busca_vlr_ressarc USING pi_debid  TYPE /fhg/debid
                           CHANGING po_valor  TYPE /fhg/vlr_debito.

  DATA: lt_darf_ress TYPE TABLE OF /fhg/tdebitos_rh.
  DATA: lw_darf_ress TYPE /fhg/tdebitos_rh.

  CLEAR po_valor.

  SELECT *
    INTO TABLE lt_darf_ress
    FROM /fhg/tdebitos_rh
   WHERE debid = pi_debid.

  "identicador se DARF teve ressarcimento
  "(independente de estar ativo ou cancelado)...
  IF lt_darf_ress[] IS NOT INITIAL.
    g_tem_vlr_ress_9000 = abap_true.
  ELSE.
    g_tem_vlr_ress_9000 = abap_false.
  ENDIF.

  DELETE lt_darf_ress WHERE cancel EQ abap_true.

  LOOP AT lt_darf_ress INTO lw_darf_ress.
    po_valor = po_valor + lw_darf_ress-vlr_ress.
  ENDLOOP.

ENDFORM.                    " F_DARF_BUSCA_VLR_RESSARC
*&---------------------------------------------------------------------*
*&      Form  F_POPUP_CONFIRM
*&---------------------------------------------------------------------*
*       Mostrar popup
*----------------------------------------------------------------------*
FORM f_popup_confirm  USING VALUE(pi_titlebar) TYPE char50
                            VALUE(pi_question) TYPE char30
                   CHANGING VALUE(po_answer)   TYPE c.      "#EC CALLED

  CALL FUNCTION 'POPUP_TO_CONFIRM'
    EXPORTING
      titlebar              = pi_titlebar
      text_question         = pi_question
      text_button_1         = 'Sim'
      icon_button_1         = '@5B@'  " Icone Verde
      text_button_2         = 'Não'
      icon_button_2         = '@5C@'  " Icone Vermelho
      default_button        = '2'
      display_cancel_button = 'X'
*     START_COLUMN          = 25
*     START_ROW             = 6
    IMPORTING
      answer                = po_answer.

*  IF sy-subrc <> 0.
** MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
**         WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
*  ENDIF.

ENDFORM.                    " F_POPUP_CONFIRM
*&---------------------------------------------------------------------*
*&      Form  F_CHECK_BLQ_AJUS_MANUAL
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM f_check_blq_ajus_manual  USING fw_darf TYPE /fhg/tdarf.

  "Estruturas locais
  DATA: lw_c019 TYPE /fhg/c019.

  "Variáveis locais
  DATA: l_texto TYPE char200.

  CHECK sy-tcode = '/FHG/DARF001' OR sy-cprog = '/FHG/R_ADM_DARF'.

  SELECT SINGLE *
    FROM /fhg/c019
    INTO lw_c019
    WHERE bukrs = fw_darf-bukrs
      AND origtp = fw_darf-origtp.
  IF sy-subrc = 0.

    IF lw_c019-blq_manual IS NOT INITIAL.
      l_texto = text-012.
      REPLACE '&1' INTO l_texto WITH fw_darf-bukrs.
      REPLACE '&2' INTO l_texto WITH fw_darf-origtp.
      MESSAGE l_texto TYPE 'E'.
    ENDIF.

  ENDIF.

ENDFORM.                    " F_CHECK_BLQ_AJUS_MANUAL
*&---------------------------------------------------------------------*
*&      Form  MONTA_DATA_DOCUMENTO
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM monta_data_documento  USING    p_budat TYPE budat
                           CHANGING p_bldat TYPE bldat.

  CALL FUNCTION '/FHG/GET_LAST_DAY_OF_MONTH'
    EXPORTING
      i_datum          = p_budat
    IMPORTING
      e_last_day_month = p_bldat.

ENDFORM.                    " MONTA_DATA_DOCUMENTO

*&---------------------------------------------------------------------*
*&      Form  F_C617_CACHE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM f_c617_cache  USING    f_bukrs  TYPE bukrs
                            f_branch TYPE /fhg/j_1bbranc_
                            f_origtp TYPE /fhg/gnre_origtp.

  CLEAR gt_c617_cache.

  IF gt_c617_cache-bukrs  = f_bukrs  AND
     gt_c617_cache-branch = f_branch AND
     gt_c617_cache-origtp = f_origtp.
    EXIT.
  ENDIF.

  CLEAR gt_c617_cache.

  READ TABLE gt_c617_cache WITH KEY bukrs  = f_bukrs
                                    branch = f_branch
                                    origtp = f_origtp
                           BINARY SEARCH.

  IF NOT sy-subrc IS INITIAL.

    SELECT SINGLE *
      FROM /fhg/c617
      INTO gt_c617_cache
     WHERE bukrs  = f_bukrs
      AND  branch = f_branch
      AND  origtp = f_origtp.

    IF sy-subrc IS INITIAL.
      APPEND gt_c617_cache.
      SORT gt_c617_cache BY bukrs branch origtp.
    ENDIF.

  ENDIF.

ENDFORM.                    " F_C617_CACHE
*&---------------------------------------------------------------------*
*&      Form  F_SALVA_DEBITO_GNRE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_/FHG/TDAM  text
*----------------------------------------------------------------------*
FORM f_salva_debito_dam  USING fw_dam TYPE /fhg/tdam.

  DATA l_cab          TYPE /fhg/e_cab_debito.

  IF fw_dam-debid IS INITIAL.

    l_cab-bukrs        = fw_dam-bukrs.
    l_cab-branch       = fw_dam-branch.
    l_cab-periodo      = fw_dam-endda.
    l_cab-cod_guia     = fw_dam-oriid.
    l_cab-vlr_debito   = fw_dam-vlr_total.
    l_cab-vlr_multa    = fw_dam-vlr_multa.
    l_cab-vlr_juros    = fw_dam-vlr_juros.
    l_cab-vlr_outras   = fw_dam-vlr_outras.
    l_cab-vencimento   = fw_dam-vencimento.
    l_cab-budat        = fw_dam-budat.
    l_cab-bldat        = fw_dam-budat.
    l_cab-waers        = fw_dam-waers.
    l_cab-begda        = fw_dam-begda.
    l_cab-endda        = fw_dam-endda.
    l_cab-tipout       = 'A'.

    CALL FUNCTION '/FHG/DEBITO_INSERE'
      EXPORTING
        i_cab            = l_cab
        i_tp_exec        = 'A'
        i_commit         = ''
        i_check_data     = ''
        i_gera_guias     = ''
      IMPORTING
        e_debid          = /fhg/tdam-debid
        e_setid          = /fhg/tdam-setid
      EXCEPTIONS
        chamada_invalida = 1
        erro             = 2
        OTHERS           = 3.

    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

  ENDIF.


ENDFORM.
