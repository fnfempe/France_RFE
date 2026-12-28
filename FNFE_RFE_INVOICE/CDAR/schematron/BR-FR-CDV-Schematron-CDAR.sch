<?xml version="1.0" encoding="UTF-8"?>

<!--

    Schematron Licensed under European Union Public Licence (EUPL) V1.2
    
    version BETA.1.5.0
    Réalisé par Quentin Houard et Cyrille Sautereau et Maintenu par Cyrille Sautereau pour le compte du FNFE-MPE.

-->
<!-- Schematron BR-FR-CDV-Schematron-CDAR_V1.5.0_BETA (version OPT : 30 patterns regroupés en 3, mêmes asserts)
        UNIQUEMENT POUR TESTS ET VALIDATION (NE PAS UTILISER EN PRODUCTION) -->

<schema xmlns="http://purl.oclc.org/dsdl/schematron" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:custom="http://www.example.org/custom" xmlns:rsm="urn:un:unece:uncefact:data:standard:CrossDomainAcknowledgementAndResponse:100" xmlns:ram="urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100" xmlns:qdt="urn:un:unece:uncefact:data:standard:QualifiedDataType:100" xmlns:udt="urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100" queryBinding="xslt2" xsl:exclude-result-prefixes="xs custom rsm ram qdt udt">

  <ns prefix="xs" uri="http://www.w3.org/2001/XMLSchema"/>
  <ns prefix="custom" uri="http://www.example.org/custom"/>
  <ns prefix="rsm" uri="urn:un:unece:uncefact:data:standard:CrossDomainAcknowledgementAndResponse:100"/>
  <ns prefix="ram" uri="urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100"/>
  <ns prefix="qdt" uri="urn:un:unece:uncefact:data:standard:QualifiedDataType:100"/>
  <ns prefix="udt" uri="urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100"/>


  <!-- V1.5 : ajout de Variables globales +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ -->

  <!-- MDT-2 : cadre de traitement (BusinessProcess) -->
  <let name="contextParameterMDT2" value="normalize-space((/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocumentContext/ram:BusinessProcessSpecifiedDocumentContextParameter/ram:ID)[1])"/>
  <let name="businessProcessCodes" value="('REGULATED', 'NON_REGULATED', 'B2C', 'B2CINT', 'B2BINT', 'OUTOFSCOPE')"/>
  <let name="maxPPFBusinessProcessLength" value="3"/>


  <!-- MDT-3 : profil du CDV -->
  <let name="contextParameterMDT3" value="normalize-space(/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocumentContext/ram:GuidelineSpecifiedDocumentContextParameter/ram:ID)"/>
  <!-- CDV déclaré à destination du PPF (MDT-3 = einvoicingF2) -->
  <let name="isSentToPPF" value="$contextParameterMDT3 = 'urn.cpro.gouv.fr:1p0:CDV:einvoicingF2'"/>
  <!-- CDV déclaré pour les échanges entre PA / SC, hors PPF (MDT-3 = invoice) -->
  <let name="isNotSentToPPF" value="$contextParameterMDT3 = 'urn.cpro.gouv.fr:1p0:CDV:invoice'"/>
  <!-- Destinataire unique = PPF : rôle DFH (MDT-59), matricule 0000 en schéma 0238 (MDT-57 / MDT-56) -->
  <let name="isRecipientPPF" value="count(/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocument/ram:RecipientTradeParty) = 1     and exists(/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocument/ram:RecipientTradeParty     [normalize-space(ram:RoleCode) = 'DFH']     [ram:GlobalID[normalize-space(@schemeID) = '0238'][normalize-space(.) = '0000']])"/>


  <let name="documentTypeCodes" value="('380', '389', '393', '501', '386', '500', '384', '471', '472', '473', '261', '262', '381', '396', '502', '503')"/>

  <let name="roleCodesEM" value="('BY', 'SE', 'DL', 'AB', 'SR', 'PE', 'PR', 'II', 'IV', 'WK')"/>
  <let name="roleCodesDEST" value="('BY', 'SE', 'DL', 'AB', 'SR', 'PE', 'PR', 'II', 'IV', 'WK', 'DFH')"/>

  <!-- MDT-77 : un seul AcknowledgementDocument (CDV MONO, MDT-74 = false) -->
  <let name="ackTypeCode" value="normalize-space((/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:TypeCode)[1])"/>
  <!-- Facture B2G : MDT-19 = 9999 avec MDT-18 = 0238 -->
  <let name="isB2G" value="exists(/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocument/ram:SenderTradeParty/ram:GlobalID[normalize-space(@schemeID) = '0238'][normalize-space(.) = '9999'])"/>

  <!-- BR-FR-CDV-CL-05 : statuts UNTDID 1373 (MDT-88) selon la phase (MDT-77) -->
  <let name="cdarTransmissionStatusCodes" value="('10', '51', '43', '8', '48')"/>
  <let name="cdarTreatmentStatusCodes" value="('45', '39', '37', '50', '49', '47', '46', '1', '5')"/>

  <!-- BR-FR-CDV-CL-06 : liste des codes de statut de facture (MDT-105 et MDT-115) -->
  <let name="cdvStatusCode" value="('200', '201', '202', '203', '204', '205', '206', '207', '208', '209', '210', '211', '212', '213', '214',     '220', '221', '224', '225', '226', '227', '228',     '250', '251',     '300', '301', '400', '401', '500', '501', '601')"/>

  <!-- BR-FR-CDV-15 : statuts pour lesquels un motif (MDT-113) est obligatoire -->
  <let name="reasonRequiredStatusCodes" value="('206', '207', '208', '210', '213', '501')"/>

  <!-- BR-FR-CDV-CL-09 : liste fermée des motifs de statut (MDT-113) -->
  <let name="statusReasonCodes" value="('RETRAIT_MAN_SERV', 'ST_CT_NON_DECLAR', 'SUPPR_COMP_AVOIR', 'TRANSF_PMNT_REGIE', 'CONTACT_ACHTR',     'NON_TRANSMISE', 'JUSTIF_ABS', 'ROUTAGE_ERR', 'AUTRE', 'COORD_BANC_ERR',     'TX_TVA_ERR', 'MONTANTTOTAL_ERR', 'CALCUL_ERR', 'NON_CONFORME', 'DOUBLON',     'DEST_INC', 'DEST_ERR', 'TRANSAC_INC', 'EMMET_INC', 'CONTRAT_TERM',     'DOUBLE_FACT', 'CMD_ERR', 'ADR_ERR', 'SIRET_ERR', 'CODE_ROUTAGE_ERR',     'REF_CT_ABSENT', 'REF_ERR', 'PU_ERR', 'REM_ERR', 'QTE_ERR',     'ART_ERR', 'MODPAI_ERR', 'QUALITE_ERR', 'LIVR_INCOMP',     'REJ_SEMAN', 'REJ_UNI', 'REJ_COH', 'REJ_ADR', 'REJ_CONT_B2G', 'REJ_REF_PJ', 'REJ_ASS_PJ',     'IRR_VIDE_F', 'IRR_TYPE_F', 'IRR_SYNTAX', 'IRR_TAILLE_PJ', 'IRR_NOM_PJ',     'IRR_VID_PJ', 'IRR_EXT_DOC', 'IRR_TAILLE_F', 'IRR_ANTIVIRUS', 'IRR_NOM_F')"/>

  <!-- BR-FR-CDV-CL-09 : motifs autorisés par statut (Tableau des motifs de STATUTS) -->
  <let name="reasonStatus200Depose" value="('NON_TRANSMISE')"/>
  <let name="reasonStatus206AppPartiel" value="('AUTRE', 'CMD_ERR', 'SIRET_ERR', 'CODE_ROUTAGE_ERR', 'REF_CT_ABSENT', 'REF_ERR', 'PU_ERR', 'REM_ERR', 'QTE_ERR', 'ART_ERR', 'MODPAI_ERR', 'QUALITE_ERR', 'LIVR_INCOMP')"/>
  <let name="reasonStatus207Litige" value="('AUTRE', 'COORD_BANC_ERR', 'TX_TVA_ERR', 'MONTANTTOTAL_ERR', 'CALCUL_ERR', 'NON_CONFORME', 'DOUBLON', 'DEST_ERR', 'TRANSAC_INC', 'EMMET_INC', 'CONTRAT_TERM', 'DOUBLE_FACT', 'CMD_ERR', 'ADR_ERR', 'SIRET_ERR', 'CODE_ROUTAGE_ERR', 'REF_CT_ABSENT', 'REF_ERR', 'PU_ERR', 'REM_ERR', 'QTE_ERR', 'ART_ERR', 'MODPAI_ERR', 'QUALITE_ERR', 'LIVR_INCOMP')"/>
  <let name="reasonStatus208Suspendue" value="('JUSTIF_ABS', 'COORD_BANC_ERR', 'CMD_ERR', 'SIRET_ERR', 'CODE_ROUTAGE_ERR', 'REF_CT_ABSENT', 'REF_ERR')"/>
  <let name="reasonStatus210Refus" value="('TX_TVA_ERR', 'MONTANTTOTAL_ERR', 'CALCUL_ERR', 'NON_CONFORME', 'DOUBLON', 'DEST_ERR', 'TRANSAC_INC', 'EMMET_INC', 'CONTRAT_TERM', 'DOUBLE_FACT', 'CMD_ERR', 'ADR_ERR', 'REF_CT_ABSENT')"/>
  <let name="reasonStatus210RefusB2G" value="('RETRAIT_MAN_SERV', 'ST_CT_NON_DECLAR', 'SUPPR_COMP_AVOIR', 'TRANSF_PMNT_REGIE', 'CONTACT_ACHTR', 'AUTRE', 'COORD_BANC_ERR', 'TX_TVA_ERR', 'MONTANTTOTAL_ERR', 'CALCUL_ERR', 'NON_CONFORME', 'DOUBLON', 'DEST_ERR', 'TRANSAC_INC', 'EMMET_INC', 'CONTRAT_TERM', 'DOUBLE_FACT', 'CMD_ERR', 'ADR_ERR', 'REF_CT_ABSENT', 'LIVR_INCOMP')"/>
  <let name="reasonStatus213Rejet" value="('MONTANTTOTAL_ERR', 'CALCUL_ERR', 'DOUBLON', 'DEST_INC', 'ADR_ERR', 'REJ_SEMAN', 'REJ_UNI', 'REJ_COH', 'REJ_ADR', 'REJ_CONT_B2G', 'REJ_REF_PJ', 'REJ_ASS_PJ')"/>
  <let name="reasonStatus221ErrRoutage" value="('ROUTAGE_ERR')"/>
  <let name="reasonStatus501Irrecevable" value="('IRR_VIDE_F', 'IRR_TYPE_F', 'IRR_SYNTAX', 'IRR_TAILLE_PJ', 'IRR_NOM_PJ', 'IRR_VID_PJ', 'IRR_EXT_DOC', 'IRR_TAILLE_F', 'IRR_ANTIVIRUS', 'IRR_NOM_F')"/>

  <!-- BR-FR-CDV-CL-09 : couples "statut#motif" autorisés ; 210 selon B2G ou non -->
  <let name="reasonsByStatus" value="(     for $r in $reasonStatus200Depose return concat('200#', $r),     for $r in $reasonStatus206AppPartiel return concat('206#', $r),     for $r in $reasonStatus207Litige return concat('207#', $r),     for $r in $reasonStatus208Suspendue return concat('208#', $r),     for $r in (if ($isB2G) then $reasonStatus210RefusB2G else $reasonStatus210Refus) return concat('210#', $r),     for $r in $reasonStatus213Rejet return concat('213#', $r),     for $r in $reasonStatus221ErrRoutage return concat('221#', $r),     for $r in $reasonStatus501Irrecevable return concat('501#', $r))"/>

  <!-- Codes action de facture (MDT-121) - feuille « Codes Action » de la description du CDV -->
  <let name="requestedActionCodes" value="('NOA', 'PIN', 'NIN', 'CNF', 'CNP', 'CNA', 'OTH')"/>
  <!-- Codes motif de donnée à reporter (MDT-207, groupe MDG-43) -->
  <let name="MDT207Codes" value="('MEN', 'MPA', 'RAP', 'ESC', 'RAB', 'REM', 'MAP', 'MAPTTC', 'MNA', 'MNATTC', 'CBB', 'DIV', 'DVA', 'MAJ')"/>

  <let name="vatRates" value="(0, 0.9, 1.05, 1.75, 2.1, 5.5, 7, 8.5, 9.2, 9.6, 10, 13, 19.6, 20, 20.6)"/>
  <let name="vatRatePattern" value="'^(0|[1-9][0-9]*)(\.[0-9]{1,2})?$'"/>

  <!-- Longueurs maximales de l'identifiant de l'objet du CDV (MDT-87) -->
  <let name="maxObjectIDLength" value="100"/>  <!-- statut 501 Irrecevable : l'objet n'est pas forcément une facture -->
  <let name="maxInvIDLength" value="35"/>      <!-- numéro de facture -->
  <!-- Caractères autorisés dans un numéro de facture : aligné sur BR-FR-01_02 pour les factures -->
  <let name="invoiceIDPattern" value="'^[A-Za-z0-9+_/\-]+$'"/>


  <!-- ISO 4217 alpha-3 : codes devises autorisés (base BR-CL-04 de l'EN 16931, STN à la place de STD) -->
  <let name="currencyCodes" value="('AED','AFN','ALL','AMD','AOA','ARS','AUD','AWG','AZN','BAM','BBD','BDT','BHD','BIF','BMD','BND','BOB','BOV','BRL','BSD',     'BTN','BWP','BYN','BZD','CAD','CDF','CHE','CHF','CHW','CLF','CLP','CNY','CNH','COP','COU','CRC','CUP','CVE','CZK','DJF',     'DKK','DOP','DZD','EGP','ERN','ETB','EUR','FJD','FKP','GBP','GEL','GHS','GIP','GMD','GNF','GTQ','GYD','HKD','HNL','HTG',     'HUF','IDR','ILS','INR','IQD','IRR','ISK','JMD','JOD','JPY','KES','KGS','KHR','KMF','KPW','KRW','KWD','KYD','KZT','LAK',     'LBP','LKR','LRD','LSL','LYD','MAD','MDL','MGA','MKD','MMK','MNT','MOP','MRU','MUR','MVR','MWK','MXN','MXV','MYR','MZN',     'NAD','NGN','NIO','NOK','NPR','NZD','OMR','PAB','PEN','PGK','PHP','PKR','PLN','PYG','QAR','RON','RSD','RUB','RWF','SAR',     'SBD','SCR','SDG','SEK','SGD','SHP','SLE','SOS','SRD','SSP','STN','SVC','SYP','SZL','THB','TJS','TMT','TND','TOP','TRY',     'TTD','TWD','TZS','UAH','UGX','USD','USN','UYI','UYU','UYW','UZS','VED','VES','VND','VUV','WST','XAF','XAG','XAU','XBA',     'XBB','XBC','XBD','XCD','XCG','XDR','XOF','XPD','XPF','XPT','XSU','XTS','XUA','XXX','YER','ZAR','ZMW','ZWG')"/>






  <!-- FIN DES VARIABLES GLOBALES ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ -->

  <!-- Fonctions utilisées dans les règles -->

  <!-- BR-FR-03 : Année entre 2000 et 2099 et format date valide -->
  <!-- V1.5 : date valide au format AAAAMMJJ (102), année 2000-2099 ; espaces de début/fin tolérés -->
  <xsl:function name="custom:is-valid-date-format" as="xs:boolean">
    <xsl:param name="date" as="xs:string?"/>
    <xsl:variable name="d" select="normalize-space($date)"/>
    <xsl:sequence select="matches($d, '^20[0-9]{6}$')       and concat(substring($d, 1, 4), '-', substring($d, 5, 2), '-', substring($d, 7, 2)) castable as xs:date"/>
  </xsl:function>

  <!-- V1.5 : horodatage au format 204 (AAAAMMJJhhmmss), date et heure réelles.
       L'expression régulière exclut l'heure 24, que xs:dateTime accepte ; le castable rejette les dates inexistantes (31 février, 29 février non bissextile). -->
  <xsl:function name="custom:is-valid-datetime-format" as="xs:boolean">
    <xsl:param name="dateTime" as="xs:string?"/>
    <xsl:variable name="s" select="normalize-space($dateTime)"/>
    <xsl:sequence select="matches($s, '^20[0-9]{2}(0[1-9]|1[0-2])(0[1-9]|[12][0-9]|3[01])([01][0-9]|2[0-3])[0-5][0-9][0-5][0-9]$')       and concat(substring($s, 1, 4), '-', substring($s, 5, 2), '-', substring($s, 7, 2), 'T',       substring($s, 9, 2), ':', substring($s, 11, 2), ':', substring($s, 13, 2)) castable as xs:dateTime"/>
  </xsl:function>

  <!-- BR-FR-DEC-01 : montants sur 19 positions, max 2 décimales - V1.5 Expression régulière corrigée (\d remplacé par [0-9]) -->
  <xsl:function name="custom:is-valid-decimal-19-2" as="xs:boolean">
    <xsl:param name="amount" as="xs:string?"/>
    <xsl:sequence select="matches($amount, '^-?[0-9]{1,19}(\.[0-9]{1,2})?$') and string-length(translate($amount, '.', '')) le 19"/>
  </xsl:function>

  <!-- BR-FR-DEC-02 : quantités sur 19 positions, max 4 décimales - V1.5 Expression régulière corrigée (\d remplacé par [0-9]) -->
  <xsl:function name="custom:is-valid-decimal-19-4" as="xs:boolean">
    <xsl:param name="quantity" as="xs:string?"/>
    <xsl:sequence select="matches($quantity, '^[-]?[0-9]{1,19}(\.[0-9]{1,4})?$') and string-length(replace($quantity, '\.', '')) le 19"/>
  </xsl:function>

  <!-- BR-FR-DEC-03 : prix unitaires positifs, 19 positions, max 6 décimales - V1.5 Expression régulière corrigée (\d remplacé par [0-9]) -->
  <xsl:function name="custom:is-valid-decimal-19-6-positive" as="xs:boolean">
    <xsl:param name="amount" as="xs:string?"/>
    <xsl:sequence select="matches($amount, '^[0-9]{1,19}(\.[0-9]{1,6})?$') and string-length(replace($amount, '\.', '')) le 19"/>
  </xsl:function>

  <!-- BR-FR-DEC-03 : prix unitaires 19 positions, max 6 décimales positif ou négatif - V1.5 Expression régulière corrigée (\d remplacé par [0-9]) -->
  <xsl:function name="custom:is-valid-decimal-19-6" as="xs:boolean">
    <xsl:param name="amount" as="xs:string?"/>
    <xsl:sequence select="matches($amount, '^[-]?[0-9]{1,19}(\.[0-9]{1,6})?$') and string-length(replace($amount, '\.', '')) le 19"/>
  </xsl:function>

  <!-- BR-FR-DEC-04 : taux de TVA positifs ou nuls, 4 positions, max 2 décimales - V1.5 Expression régulière corrigée (\d remplacé par [0-9]) -->
  <xsl:function name="custom:is-valid-percent-4-2-positive" as="xs:boolean">
    <xsl:param name="percent" as="xs:string?"/>
    <xsl:sequence select="matches($percent, '^[0-9]{1,4}(\.[0-9]{1,2})?$') and string-length(replace($percent, '\.', '')) le 4"/>
  </xsl:function>




  <!-- Règles de validation CDV -->
  <!-- V1.5 OPT : les 30 patterns sont regroupés en 3 patterns, un par niveau du document (en-tête, document de réponse, détails de statut).
       Chaque pattern est un parcours complet du document : 3 parcours au lieu de 30.
       Dans un pattern, une seule rule s'exécute par nœud : toutes les règles portant sur un même nœud sont réunies dans une seule rule.
       Quand une règle d'origine avait une condition dans son contexte (ex. [$isSentToPPF]), cette condition est reportée dans chacun
       de ses asserts sous la forme not(CONDITION) or (TEST) : résultat identique.
       Variables locales renommées pour éviter les homonymes dans une même rule : $status (BR-FR-CDV-15) devient $status15,
       $status (BR-FR-CDV-CL-05) devient $statusMDT88.
       Identifiants, gravités et messages des asserts inchangés. BR-FR-CDV-14 reste supprimée (remplacée par BR-FR-CDV-20). -->

  <!--
       CORRESPONDANCE DES RÈGLES (ordre de la version à 30 patterns → position dans la version OPT)
       Les rules sont numérotées dans l'ordre où elles apparaissent dans chaque pattern OPT.
       BR-FR-CDV-ENTETE  : rule 1 = racine, rule 2 = ExchangedDocument, rule 3 = RecipientTradeParty (rôle ni WK ni DFH), rule 4 = RecipientTradeParty/RoleCode
       BR-FR-CDV-REPONSE : rule 1 = AcknowledgementDocument, rule 2 = ReferenceReferencedDocument, rules 3 à 6 = codes de la facture référencée
       BR-FR-CDV-STATUTS : rule 1 = SpecifiedDocumentStatus, rules 2-3 = codes du détail de statut, rule 4 = SpecifiedDocumentCharacteristic, rules 5-6 = code et montant du MDG-43

   1. BR-FR-04
        asserts : BR-FR-04_MDT-91
        → BR-FR-CDV-REPONSE, rule 3 : …/ReferenceReferencedDocument/TypeCode
          (rule conservée telle quelle)
   2. BR-FR-DEC-01
        asserts : BR-FR-DEC-01_MDT-215
        → BR-FR-CDV-STATUTS, rule 6 : …/ReferenceReferencedDocument/SpecifiedDocumentStatus/SpecifiedDocumentCharacteristic/ValueAmount
          (rule conservée telle quelle)
   3. BR-FR-CDV-01-02
        asserts : BR-FR-CDV-01_MDG-3, BR-FR-CDV-02_MDT-3, BR-FR-CDV-02_MDT-59
        → BR-FR-CDV-ENTETE, rule 1 : / (racine)
   4. BR-FR-CDV-03
        asserts : BR-FR-CDV-03_MDT-4
        → BR-FR-CDV-ENTETE, rule 2 : /ExchangedDocument
   5. BR-FR-CDV-04
        asserts : BR-FR-CDV-04_MDG-4, BR-FR-CDV-04_MDG-4_format
        → BR-FR-CDV-ENTETE, rule 2 : /ExchangedDocument
   6. BR-FR-CDV-05-06
        asserts : BR-FR-CDV-05_MDG-9, BR-FR-CDV-06_MDT-21
        → BR-FR-CDV-ENTETE, rule 2 : /ExchangedDocument
   7. BR-FR-CDV-07
        asserts : BR-FR-CDV-07_MDT-38_yes, BR-FR-CDV-07_MDT-38_no
        → BR-FR-CDV-ENTETE, rule 2 : /ExchangedDocument
          (condition reportée dans les asserts : $ackTypeCode = ('23', '305'))
   8. BR-FR-CDV-08
        asserts : BR-FR-CDV-08_MDT-73
        → BR-FR-CDV-ENTETE, rule 3 : /ExchangedDocument/RecipientTradeParty[not(normalize-space((RoleCode)[1]) = ('WK', 'DFH'))]
          (rule conservée telle quelle)
   9. BR-FR-CDV-09-18
        asserts : BR-FR-CDV-09_MDT-77, BR-FR-CDV-18_MDT-78
        → BR-FR-CDV-REPONSE, rule 1 : /AcknowledgementDocument
          (rule conservée telle quelle)
  10. BR-FR-CDV-10
        asserts : BR-FR-CDV-10_MDT-87, BR-FR-CDV-10_MDT-87_length, BR-FR-CDV-10_MDT-87_characters
        → BR-FR-CDV-REPONSE, rule 2 : …/ReferenceReferencedDocument
  11. BR-FR-CDV-11
        asserts : BR-FR-CDV-11_MDG-35, BR-FR-CDV-11_MDT-100_format
        → BR-FR-CDV-REPONSE, rule 2 : …/ReferenceReferencedDocument
  12. BR-FR-CDV-12
        asserts : BR-FR-CDV-12_MDT-105
        → BR-FR-CDV-REPONSE, rule 2 : …/ReferenceReferencedDocument
  13. BR-FR-CDV-13
        asserts : BR-FR-CDV-13_MDT-129, BR-FR-CDV-13_MDT-129-2
        → BR-FR-CDV-REPONSE, rule 2 : …/ReferenceReferencedDocument
  14. BR-FR-CDV-15 (rule 1)
        asserts : BR-FR-CDV-15_MDT-113
        → BR-FR-CDV-REPONSE, rule 2 : …/ReferenceReferencedDocument
          (variable renommée : $status → $status15)
  15. BR-FR-CDV-15 (rule 2)
        asserts : BR-FR-CDV-15_MDT-115
        → BR-FR-CDV-STATUTS, rule 1 : …/ReferenceReferencedDocument/SpecifiedDocumentStatus
          (condition reportée dans les asserts : normalize-space(ram:ProcessConditionCode) != '')
          (variable renommée : $status → $status15)
  16. BR-FR-CDV-16 (rule 1)
        asserts : BR-FR-CDV-16_MDT-124-2, BR-FR-CDV-16_MDT-124-2_format
        → BR-FR-CDV-STATUTS, rule 1 : …/ReferenceReferencedDocument/SpecifiedDocumentStatus
  17. BR-FR-CDV-16 (rule 2)
        asserts : BR-FR-CDV-16_MDT-124-2_unique
        → BR-FR-CDV-REPONSE, rule 2 : …/ReferenceReferencedDocument
          (condition reportée dans les asserts : count(ram:SpecifiedDocumentStatus) gt 1)
  18. BR-FR-CDV-17
        asserts : BR-FR-CDV-17_MDT-91
        → BR-FR-CDV-REPONSE, rule 2 : …/ReferenceReferencedDocument
          (condition reportée dans les asserts : $isSentToPPF)
  19. BR-FR-CDV-19 (rule 1)
        asserts : BR-FR-CDV-19_MDG-43_MDT-207
        → BR-FR-CDV-REPONSE, rule 2 : …/ReferenceReferencedDocument
          (condition reportée dans les asserts : normalize-space(ram:ProcessConditionCode) = '212')
  20. BR-FR-CDV-19 (rule 2)
        asserts : BR-FR-CDV-19_MDG-43_MDT-207_MDT-115
        → BR-FR-CDV-STATUTS, rule 1 : …/ReferenceReferencedDocument/SpecifiedDocumentStatus
          (condition reportée dans les asserts : normalize-space(ram:ProcessConditionCode) = '212')
  21. BR-FR-CDV-20
        asserts : BR-FR-CDV-20_MDG-43_MDT-215, BR-FR-CDV-20_MDG-43_MDT-216, BR-FR-CDV-20_MDG-43_MDT-219, BR-FR-CDV-20_MDG-43_MDT-224
        → BR-FR-CDV-STATUTS, rule 4 : …/ReferenceReferencedDocument/SpecifiedDocumentStatus/SpecifiedDocumentCharacteristic
          (condition reportée dans les asserts : normalize-space(ram:TypeCode) = 'MEN')
  22. BR-FR-CDV-21
        asserts : BR-FR-CDV-21_MDT-74, BR-FR-CDV-21_MDG-25, BR-FR-CDV-21_MDG-28
        → BR-FR-CDV-ENTETE, rule 1 : / (racine)
  23. BR-FR-CDV-CL-01
        asserts : BR-FR-CDV-CL-01_MDT-2
        → BR-FR-CDV-ENTETE, rule 1 : / (racine)
  24. BR-FR-CDV-CL-02
        asserts : BR-FR-CDV-CL-02_MDT-21_305, BR-FR-CDV-CL-02_MDT-21_23
        → BR-FR-CDV-ENTETE, rule 2 : /ExchangedDocument
          (condition reportée dans les asserts : $ackTypeCode = ('305', '23'))
  25. BR-FR-CDV-CL-03
        asserts : BR-FR-CDV-CL-03_MDT-40_305, BR-FR-CDV-CL-03_MDT-40_23
        → BR-FR-CDV-ENTETE, rule 2 : /ExchangedDocument
          (condition reportée dans les asserts : $ackTypeCode = ('305', '23'))
  26. BR-FR-CDV-CL-04
        asserts : BR-FR-CDV-CL-04_MDT-59
        → BR-FR-CDV-ENTETE, rule 4 : /ExchangedDocument/RecipientTradeParty/RoleCode
          (rule conservée telle quelle)
  27. BR-FR-CDV-CL-05
        asserts : BR-FR-CDV-CL-05_MDT-88_305, BR-FR-CDV-CL-05_MDT-88_23
        → BR-FR-CDV-REPONSE, rule 2 : …/ReferenceReferencedDocument
          (condition reportée dans les asserts : normalize-space(../ram:TypeCode) = ('305', '23'))
          (variable renommée : $status → $statusMDT88)
  28. BR-FR-CDV-CL-06 (rule 1)
        asserts : BR-FR-CDV-CL-06_MDT-105
        → BR-FR-CDV-REPONSE, rule 4 : …/ReferenceReferencedDocument/ProcessConditionCode
          (rule conservée telle quelle)
  29. BR-FR-CDV-CL-06 (rule 2)
        asserts : BR-FR-CDV-CL-06_MDT-115
        → BR-FR-CDV-STATUTS, rule 2 : …/ReferenceReferencedDocument/SpecifiedDocumentStatus/ProcessConditionCode
          (rule conservée telle quelle)
  30. BR-FR-CDV-CL-07
        asserts : BR-FR-CDV-CL-07_MDT-132
        → BR-FR-CDV-REPONSE, rule 5 : …/ReferenceReferencedDocument/IssuerTradeParty/RoleCode
          (rule conservée telle quelle)
  31. BR-FR-CDV-CL-08
        asserts : BR-FR-CDV-CL-08_MDT-158
        → BR-FR-CDV-REPONSE, rule 6 : …/ReferenceReferencedDocument/RecipientTradeParty/RoleCode
          (rule conservée telle quelle)
  32. BR-FR-CDV-CL-09 (rule 1)
        asserts : BR-FR-CDV-CL-09_MDT-113, BR-FR-CDV-CL-09_MDT-105
        → BR-FR-CDV-REPONSE, rule 2 : …/ReferenceReferencedDocument
  33. BR-FR-CDV-CL-09 (rule 2)
        asserts : BR-FR-CDV-CL-09_MDT-115
        → BR-FR-CDV-STATUTS, rule 1 : …/ReferenceReferencedDocument/SpecifiedDocumentStatus
          (condition reportée dans les asserts : normalize-space(ram:ProcessConditionCode) != '')
  34. BR-FR-CDV-CL-10
        asserts : BR-FR-CDV-CL-10_MDT-121
        → BR-FR-CDV-STATUTS, rule 3 : …/ReferenceReferencedDocument/SpecifiedDocumentStatus/RequestedActionCode
          (rule conservée telle quelle)
  35. BR-FR-CDV-CL-11 (rule 1)
        asserts : BR-FR-CDV-CL-11_MDT-207
        → BR-FR-CDV-STATUTS, rule 5 : …/ReferenceReferencedDocument/SpecifiedDocumentStatus/SpecifiedDocumentCharacteristic/TypeCode
          (rule conservée telle quelle)
  36. BR-FR-CDV-CL-11 (rule 2)
        asserts : BR-FR-CDV-CL-11_MDG-43_MDT-207
        → BR-FR-CDV-STATUTS, rule 4 : …/ReferenceReferencedDocument/SpecifiedDocumentStatus/SpecifiedDocumentCharacteristic
  -->

  <!-- V1.5 OPT : pattern regroupé - Contrôles de l'en-tête du CDV : racine, document échangé, destinataires -->
  <!-- PATTERN BR-FR-CDV-ENTETE ===================================================================================================== -->
  
  <pattern id="BR-FR-CDV-ENTETE">
    <title>Contrôles de l'en-tête du CDV : racine, document échangé, destinataires</title>
    <rule context="/rsm:CrossDomainAcknowledgementAndResponse">
      <!-- ===== BR-FR-CDV-01 / BR-FR-CDV-02 — Profil du CDV (MDT-3) : présence, valeurs autorisées et cohérence avec le destinataire PPF ===== -->
      <!-- V1.5 : fusion de BR-FR-CDV-01 et BR-FR-CDV-02 (même contexte racine, plus de double erreur si MDT-3 est absent) ;
       variables globales ($contextParameterMDT3, $isSentToPPF, $isNotSentToPPF, $isRecipientPPF) ;
       CYS3 urn.cpro.gouv.fr:1p0:CDV:invoice maintenu pour les échanges entre PA ; matricule PPF 0000 -->
      <!-- BR-FR-CDV-01 : MDT-3 présent et non vide -->
      <assert test="$contextParameterMDT3 != ''" flag="fatal" id="BR-FR-CDV-01_MDG-3">
        [BR-FR-CDV-01_MDG-3] : Le profil du CDV (MDG-3 / MDT-3) est obligatoire. État actuel : <value-of select="if (empty(rsm:ExchangedDocumentContext/ram:GuidelineSpecifiedDocumentContextParameter/ram:ID)) then 'absent' else 'présent mais vide'"/>.
      </assert>
      <!-- BR-FR-CDV-02 : valeur autorisée (contrôlée seulement si MDT-3 est renseigné) -->
      <assert test="$contextParameterMDT3 = '' or $isSentToPPF or $isNotSentToPPF" flag="fatal" id="BR-FR-CDV-02_MDT-3">
        [BR-FR-CDV-02_MDT-3] : Le profil du CDV (MDT-3) doit être "urn.cpro.gouv.fr:1p0:CDV:invoice" ou "urn.cpro.gouv.fr:1p0:CDV:einvoicingF2". Valeur actuelle : "<value-of select="$contextParameterMDT3"/>".
      </assert>
      <!-- BR-FR-CDV-02 : einvoicingF2 réservé au PPF destinataire unique -->
      <assert test="not($isSentToPPF) or $isRecipientPPF" flag="fatal" id="BR-FR-CDV-02_MDT-59">
        [BR-FR-CDV-02_MDT-59] : Le profil "urn.cpro.gouv.fr:1p0:CDV:einvoicingF2" (MDT-3) n'est autorisé que si le seul destinataire (MDT-59) est le PPF (rôle DFH, matricule 0000 en schéma 0238). Nombre de destinataires : <value-of select="count(rsm:ExchangedDocument/ram:RecipientTradeParty)"/>, rôle(s) : "<value-of select="string-join(rsm:ExchangedDocument/ram:RecipientTradeParty/ram:RoleCode/normalize-space(.), ', ')"/>".
      </assert>
      
      <!-- ===== BR-FR-CDV-21 — CDV MONO : indicateur MDT-74 à false, un seul document de réponse (MDG-25) et une seule facture référencée (MDG-28) ===== -->
      <!-- V1.5 nouvelle règle : CDV MONO (MDT-74 = false) - un seul document de réponse et une seule facture référencée ;
       garantit l'hypothèse utilisée par $ackTypeCode (CDV-07, CL-02, CL-03) - Règle implicite dans la spécification, à ajouter en V1.6 -->
      <let name="ackDocs" value="rsm:AcknowledgementDocument"/>
      <let name="multipleIndicator" value="normalize-space(($ackDocs/ram:MultipleReferencesIndicator/udt:Indicator)[1])"/>
      <let name="references" value="$ackDocs/ram:ReferenceReferencedDocument"/>
      <!-- MDT-74 : indicateur MONO -->
      <assert test="$multipleIndicator = ('false', '0')" flag="fatal" id="BR-FR-CDV-21_MDT-74">
        [BR-FR-CDV-21_MDT-74] : L'indicateur CDV MONO / MULTI (MDT-74) est obligatoire et doit valoir "false" (CDV relatif à un unique document). Valeur actuelle : "<value-of select="if ($multipleIndicator = '') then 'absent' else $multipleIndicator"/>".
      </assert>
      
      <!-- Un seul document de réponse -->
      <assert test="count($ackDocs) = 1" flag="fatal" id="BR-FR-CDV-21_MDG-25">
        [BR-FR-CDV-21_MDG-25] : Un CDV MONO ne doit contenir qu'un seul document de réponse (rsm:AcknowledgementDocument). Nombre trouvé : <value-of select="count($ackDocs)"/>.
      </assert>
      <!-- Une seule facture référencée -->
      <assert test="count($references) = 1" flag="fatal" id="BR-FR-CDV-21_MDG-28">
        [BR-FR-CDV-21_MDG-28] : Un CDV MONO ne doit référencer qu'une seule facture (ram:ReferenceReferencedDocument). Nombre trouvé : <value-of select="count($references)"/>, facture(s) : <value-of select="string-join($references/normalize-space((ram:IssuerAssignedID)[1]), ', ')"/>.
      </assert>
      
      <!-- ===== BR-FR-CDV-CL-01 — Liste fermée de valeurs pour MDT-2, sauf CDV destiné au PPF ===== -->
      <!-- CYS3 : test différent pour CDV PPF ; matricule PPF 0000 - V1.4.0 fix XPath -
       V1.5 : variables globales ($contextParameterMDT2, $businessProcessCodes, $isRecipientPPF, $maxPPFBusinessProcessLength) ;
       contexte racine (absence de ExchangedDocumentContext détectée) ; destinataires comptés (et non leurs GlobalID) ; valeurs normalisées -->
      <assert test="if ($isRecipientPPF)         then string-length($contextParameterMDT2) le $maxPPFBusinessProcessLength         else $contextParameterMDT2 = $businessProcessCodes" flag="fatal" id="BR-FR-CDV-CL-01_MDT-2">
        [BR-FR-CDV-CL-01_MDT-2] : <value-of select="if ($isRecipientPPF)           then concat('Pour un CDV destiné au PPF (destinataire unique DFH, matricule 0000), MDT-2 doit comporter au plus ', $maxPPFBusinessProcessLength, ' caractères.')           else concat('MDT-2 doit être l''une des valeurs suivantes : ', string-join($businessProcessCodes, ', '), '.')"/> Valeur actuelle : "<value-of select="$contextParameterMDT2"/>".
      </assert>
    </rule>

    <rule context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocument">
      <!-- ===== BR-FR-CDV-03 — Identifiant du CDV (MDT-4) obligatoire ===== -->
      <!-- V1.5 : valeur non vide exigée (une balise vide était acceptée), message harmonisé, contexte ancré -->
      <assert test="normalize-space((ram:ID)[1]) != ''" flag="fatal" id="BR-FR-CDV-03_MDT-4">
        [BR-FR-CDV-03_MDT-4] : L'identifiant du CDV (MDT-4) est obligatoire. État actuel : <value-of select="if (empty(ram:ID)) then 'absent' else 'présent mais vide'"/>.
      </assert>
      
      <!-- ===== BR-FR-CDV-04 — Date et heure d'émission du CDV (MDG-4) obligatoires et valides au format AAAAMMJJhhmmss ===== -->
      <!-- V1.5 - correction : le test était dans le contexte, donc inopérant ; message harmonisé, contexte ancré ;
       ajout du contrôle de format 204 (AAAAMMJJhhmmss), date et heure réelles via custom:is-valid-datetime-format -->
      <let name="issueDateTime" value="normalize-space((ram:IssueDateTime/udt:DateTimeString)[1])"/>
      <let name="issueDateTimeFormat" value="normalize-space((ram:IssueDateTime/udt:DateTimeString/@format)[1])"/>
      <!-- Présence -->
      <assert test="$issueDateTime != ''" flag="fatal" id="BR-FR-CDV-04_MDG-4">
        [BR-FR-CDV-04_MDG-4] : La date et l'heure d'émission du CDV (MDG-4) sont obligatoires. État actuel : <value-of select="if (empty(ram:IssueDateTime/udt:DateTimeString)) then 'absente' else 'présente mais vide'"/>.
      </assert>
      
      <!-- Format 204 et date-heure réelle (contrôlé seulement si la valeur est renseignée) -->
      <assert test="$issueDateTime = '' or ($issueDateTimeFormat = '204' and custom:is-valid-datetime-format($issueDateTime))" flag="fatal" id="BR-FR-CDV-04_MDG-4_format">
        [BR-FR-CDV-04_MDG-4_format] : La date et l'heure d'émission du CDV (MDG-4) doivent être valides au format 204 (AAAAMMJJhhmmss). Valeur actuelle : "<value-of select="$issueDateTime"/>", format : "<value-of select="$issueDateTimeFormat"/>".
      </assert>
      
      <!-- ===== BR-FR-CDV-05 / BR-FR-CDV-06 — Émetteur du CDV (MDG-9) et son rôle (MDT-21) obligatoires ===== -->
      <!-- V1.5 : fusion de BR-FR-CDV-05 et BR-FR-CDV-06 (même contexte, plus de double erreur si l'émetteur est absent), messages harmonisés, contexte ancré -->
      <!-- BR-FR-CDV-05 : bloc émetteur présent -->
      <assert test="exists(ram:SenderTradeParty)" flag="fatal" id="BR-FR-CDV-05_MDG-9">
        [BR-FR-CDV-05_MDG-9] : Le bloc émetteur du CDV (MDG-9) est obligatoire.
      </assert>
      <!-- BR-FR-CDV-06 : rôle de l'émetteur renseigné (contrôlé seulement si le bloc est présent) -->
      <assert test="empty(ram:SenderTradeParty) or normalize-space((ram:SenderTradeParty/ram:RoleCode)[1]) != ''" flag="fatal" id="BR-FR-CDV-06_MDT-21">
        [BR-FR-CDV-06_MDT-21] : Le rôle de l'émetteur du CDV (MDT-21) est obligatoire. État actuel : <value-of select="if (empty(ram:SenderTradeParty/ram:RoleCode)) then 'absent' else 'présent mais vide'"/>.
      </assert>
      
      <!-- ===== BR-FR-CDV-07 — Identifiant du créateur du statut (MDT-38) : obligatoire en 23 et en 305 transmis au PPF, interdit en 305 hors PPF - condition du contexte d'origine : $ackTypeCode = ('23', '305') ===== -->
      <!-- VCYS Correction ram:TypeCode - V1.5 : une seule rule (la seconde, de même contexte, était masquée), test 305 corrigé (count(...) ge 0 toujours vrai),
     contexte sur ExchangedDocument, variables globales $ackTypeCode et $isSentToPPF ; MDT-38 obligatoire en 23 et en 305 PPF, interdit en 305 hors PPF -->
      <let name="issuerID" value="normalize-space((ram:IssuerTradeParty/ram:GlobalID[normalize-space(.) != ''])[1])"/>
      <!-- MDT-38 obligatoire : statut de traitement (23), ou statut de transmission (305) transmis au PPF -->
      <assert test="not($ackTypeCode = ('23', '305')) or (not($ackTypeCode = '23' or $isSentToPPF) or $issuerID != '')" flag="fatal" id="BR-FR-CDV-07_MDT-38_yes">
        [BR-FR-CDV-07_MDT-38_yes] : L'identifiant du créateur du statut (MDT-38) doit être renseigné <value-of select="if ($ackTypeCode = '23') then 'pour un statut de traitement (MDT-77 = 23)' else 'pour un statut de transmission (MDT-77 = 305) transmis au PPF (MDT-3 = urn.cpro.gouv.fr:1p0:CDV:einvoicingF2)'"/>.
      </assert>
      
      <!-- MDT-38 interdit : statut de transmission (305) hors PPF - aucun GlobalID, même vide -->
      <assert test="not($ackTypeCode = ('23', '305')) or ($ackTypeCode != '305' or $isSentToPPF or empty(ram:IssuerTradeParty/ram:GlobalID))" flag="fatal" id="BR-FR-CDV-07_MDT-38_no">
        [BR-FR-CDV-07_MDT-38_no] : Pour un statut de transmission (MDT-77 = 305) qui n'est pas transmis au PPF, l'identifiant du créateur du statut (MDT-38) ne doit pas être transmis. Identifiant(s) trouvé(s) (<value-of select="count(ram:IssuerTradeParty/ram:GlobalID)"/>) : "<value-of select="string-join(ram:IssuerTradeParty/ram:GlobalID/normalize-space(.), ', ')"/>".
      </assert>
      
      <!-- ===== BR-FR-CDV-CL-02 — Cohérence entre le type de CDV (MDT-77) et le rôle de l'émetteur (MDT-21) - condition du contexte d'origine : $ackTypeCode = ('305', '23') ===== -->
      <!-- CYS3 - V1.5 : variables globales ($ackTypeCode, $roleCodesEM), condition dans le contexte, rôle normalisé, contexte ancré -->
      <let name="senderRole" value="normalize-space((ram:SenderTradeParty/ram:RoleCode)[1])"/>
      <assert test="not($ackTypeCode = ('305', '23')) or ($ackTypeCode != '305' or $senderRole = 'WK')" flag="fatal" id="BR-FR-CDV-CL-02_MDT-21_305">
        [BR-FR-CDV-CL-02_MDT-21_305] : Lorsque le type de CDV (MDT-77) est "305" (statut de transmission), le rôle de l'émetteur (MDT-21) doit être "WK". Valeur actuelle : "<value-of select="$senderRole"/>".
      </assert>
      <assert test="not($ackTypeCode = ('305', '23')) or ($ackTypeCode != '23' or $senderRole = $roleCodesEM)" flag="fatal" id="BR-FR-CDV-CL-02_MDT-21_23">
        [BR-FR-CDV-CL-02_MDT-21_23] : Lorsque le type de CDV (MDT-77) est "23" (statut de traitement), le rôle de l'émetteur (MDT-21) doit être l'un des suivants : <value-of select="string-join($roleCodesEM, ', ')"/>. Valeur actuelle : "<value-of select="$senderRole"/>".
      </assert>
      
      <!-- ===== BR-FR-CDV-CL-03 — Cohérence entre le type de CDV (MDT-77) et le rôle du créateur (Issuer) du statut (MDT-40) - condition du contexte d'origine : $ackTypeCode = ('305', '23') ===== -->
      <!-- CYS3 - V1.5 : variables globales ($ackTypeCode, $roleCodesEM sans WK), condition dans le contexte, rôle normalisé, contexte ancré -->
      <let name="issuerRole" value="normalize-space((ram:IssuerTradeParty/ram:RoleCode)[1])"/>
      <let name="issuerRoleCodes23" value="$roleCodesEM[. != 'WK']"/>
      <assert test="not($ackTypeCode = ('305', '23')) or ($ackTypeCode != '305' or $issuerRole = 'WK')" flag="fatal" id="BR-FR-CDV-CL-03_MDT-40_305">
        [BR-FR-CDV-CL-03_MDT-40_305] : Lorsque le type de CDV (MDT-77) est "305" (statut de transmission), le rôle du créateur (Issuer) du statut (MDT-40) doit être "WK". Valeur actuelle : "<value-of select="$issuerRole"/>".
      </assert>
      <assert test="not($ackTypeCode = ('305', '23')) or ($ackTypeCode != '23' or $issuerRole = $issuerRoleCodes23)" flag="fatal" id="BR-FR-CDV-CL-03_MDT-40_23">
        [BR-FR-CDV-CL-03_MDT-40_23] : Lorsque le type de CDV (MDT-77) est "23" (statut de traitement), le rôle du créateur (Issuer) du statut (MDT-40) doit être l'un des suivants : <value-of select="string-join($issuerRoleCodes23, ', ')"/>. Valeur actuelle : "<value-of select="$issuerRole"/>".
      </assert>
    </rule>

    <!-- ===== BR-FR-CDV-08 — Adresse électronique du destinataire (MDT-73) obligatoire si son rôle (MDT-59) n'est ni WK ni DFH ===== -->
    <!-- V1.5 : condition dans le contexte (rôle autre que WK ou DFH), rôle normalisé, adresse vide refusée, message harmonisé, contexte ancré, destinataire identifié -->
    <rule context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocument/ram:RecipientTradeParty[not(normalize-space((ram:RoleCode)[1]) = ('WK', 'DFH'))]">
      <assert test="normalize-space((ram:URIUniversalCommunication/ram:URIID)[1]) != ''" flag="fatal" id="BR-FR-CDV-08_MDT-73">
        [BR-FR-CDV-08_MDT-73] : Lorsque le rôle du destinataire (MDT-59) n'est ni "WK" ni "DFH", son adresse électronique (MDT-73) est obligatoire. Destinataire n° <value-of select="count(preceding-sibling::ram:RecipientTradeParty) + 1"/>, rôle : "<value-of select="normalize-space((ram:RoleCode)[1])"/>", adresse : <value-of select="if (empty(ram:URIUniversalCommunication/ram:URIID)) then 'absente' else 'présente mais vide'"/>.
      </assert>
    </rule>

    <!-- ===== BR-FR-CDV-CL-04 — Liste fermée de valeurs pour le rôle du destinataire (MDT-59) ===== -->
    <!-- V1.5 : variable globale $roleCodesDEST, rôle facultatif (MDT-59 en 0..1 : contrôlé seulement s'il est présent), valeur normalisée, contexte ancré, destinataire identifié dans le message -->
    <rule context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocument/ram:RecipientTradeParty/ram:RoleCode">
      <let name="recipientRole" value="normalize-space(.)"/>
      <assert test="$recipientRole = $roleCodesDEST" flag="fatal" id="BR-FR-CDV-CL-04_MDT-59">
        [BR-FR-CDV-CL-04_MDT-59] : Le rôle du destinataire (MDT-59), s'il est présent, doit être l'un des suivants : <value-of select="string-join($roleCodesDEST, ', ')"/>. Destinataire n° <value-of select="count(../preceding-sibling::ram:RecipientTradeParty) + 1"/> (identifiant : "<value-of select="normalize-space((../ram:GlobalID)[1])"/>"), valeur actuelle : "<value-of select="$recipientRole"/>".
      </assert>
    </rule>
  </pattern>

  <!-- V1.5 OPT : pattern regroupé - Contrôles du document de réponse et de la facture référencée -->
  <!-- PATTERN BR-FR-CDV-REPONSE ===================================================================================================== -->
  
  <pattern id="BR-FR-CDV-REPONSE">
    <title>Contrôles du document de réponse et de la facture référencée</title>
    <!-- ===== BR-FR-CDV-09 / BR-FR-CDV-18 — Document de réponse : type de CDV (MDT-77) et horodatage de création du statut (MDT-78) ===== -->
    <!-- V1.5 : fusion de BR-FR-CDV-09 (type MDT-77) et BR-FR-CDV-18 (horodatage MDT-78) : même contexte, un seul parcours, contexte ancré -->
    <rule context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument">
      <let name="ackType" value="normalize-space((ram:TypeCode)[1])"/>
      <let name="timestamp" value="normalize-space((ram:IssueDateTime/udt:DateTimeString)[1])"/>
      <let name="timestampFormat" value="normalize-space((ram:IssueDateTime/udt:DateTimeString/@format)[1])"/>
      <!-- BR-FR-CDV-09 : type de CDV -->
      <assert test="$ackType = ('23', '305')" flag="fatal" id="BR-FR-CDV-09_MDT-77">
        [BR-FR-CDV-09_MDT-77] : Le type de CDV (MDT-77) est obligatoire et doit être "23" (statut de traitement) ou "305" (statut de transmission). Valeur actuelle : "<value-of select="if ($ackType = '') then 'absent' else $ackType"/>".
      </assert>
      <!-- BR-FR-CDV-18 : horodatage de création du statut, format 204 -->
      <assert test="$timestampFormat = '204' and custom:is-valid-datetime-format($timestamp)" flag="fatal" id="BR-FR-CDV-18_MDT-78">
        [BR-FR-CDV-18_MDT-78] : L'horodatage de création du statut (MDT-78) est obligatoire et doit être une date et heure valides (heure CET) au format 204 (AAAAMMJJhhmmss). Valeur actuelle : "<value-of select="$timestamp"/>", format : "<value-of select="$timestampFormat"/>".
      </assert>
    </rule>

    <rule context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument">
      
      <!-- ===== BR-FR-CDV-10 — Identifiant de l'objet référencé (MDT-87 : facture ou autre en cas d'irrecevabilité) : présence, longueur et caractères ===== -->
      <!-- V1.5 - correction : contexte sur la référence (le test était dans le contexte, donc inopérant) ;
       longueur max selon le statut (501 : $maxObjectIDLength, sinon $maxInvIDLength) ;
       caractères autorisés en warning (facture internationale possible), hors statut 501 -->
      <let name="invoiceID" value="normalize-space((ram:IssuerAssignedID)[1])"/>
      <let name="is501" value="normalize-space(ram:ProcessConditionCode) = '501'"/>
      <let name="maxLength" value="if ($is501) then $maxObjectIDLength else $maxInvIDLength"/>
      <assert test="$invoiceID != ''" flag="fatal" id="BR-FR-CDV-10_MDT-87">
        [BR-FR-CDV-10_MDT-87] : L'identifiant de la facture référencée (MDT-87) est obligatoire.
      </assert>
      
      <assert test="string-length($invoiceID) le $maxLength" flag="fatal" id="BR-FR-CDV-10_MDT-87_length">
        [BR-FR-CDV-10_MDT-87_length] : L'identifiant de la facture référencée (MDT-87) ne doit pas dépasser <value-of select="$maxLength"/> caractères<value-of select="if ($is501) then ' pour un statut 501 (Irrecevable)' else ''"/>. Longueur actuelle : <value-of select="string-length($invoiceID)"/>, valeur : "<value-of select="$invoiceID"/>".
      </assert>
      
      <assert test="$is501 or $invoiceID = '' or matches($invoiceID, $invoiceIDPattern)" flag="warning" id="BR-FR-CDV-10_MDT-87_characters">
        [BR-FR-CDV-10_MDT-87_characters] : L'identifiant de la facture référencée (MDT-87) contient des caractères non autorisés pour un numéro de facture (lettres, chiffres, + _ / -). Valeur actuelle : "<value-of select="$invoiceID"/>".
      </assert>
      
      <!-- ===== BR-FR-CDV-11 — Date de la facture référencée (MDG-35 / MDT-100) obligatoire sauf statut 501, et valide au format AAAAMMJJ ===== -->
      <!-- V1.5 : statut lu sur la référence courante, valeurs non vides exigées, contexte ancré ;
       ajout du contrôle de format 102 (AAAAMMJJ), date réelle via custom:is-valid-date-format (cohérent avec CDV-20) -->
      <let name="invoiceDate" value="normalize-space((ram:FormattedIssueDateTime/qdt:DateTimeString)[1])"/>
      <let name="invoiceDateFormat" value="normalize-space((ram:FormattedIssueDateTime/qdt:DateTimeString/@format)[1])"/>
      
      <!-- Présence, sauf statut 501 (Irrecevable) -->
      <assert test="normalize-space(ram:ProcessConditionCode) = '501' or $invoiceDate != ''" flag="fatal" id="BR-FR-CDV-11_MDG-35">
        [BR-FR-CDV-11_MDG-35] : La date de la facture référencée (MDG-35 / MDT-100) est obligatoire, sauf si le statut (MDT-105) est 501 (Irrecevable). Facture "<value-of select="normalize-space((ram:IssuerAssignedID)[1])"/>" (MDT-87), statut actuel : "<value-of select="normalize-space(ram:ProcessConditionCode)"/>".
      </assert>
      
      <!-- Format 102 (AAAAMMJJ) ou 204 (AAAAMMJJhhmmss), date réelle et année 2000-2099 (contrôlé seulement si la date est renseignée, y compris en 501) -->
      <!-- V1.5 : format 204 accepté en plus du format 102 pour MDT-100 (MDT-100-1 = 102 ou 204) -->
      <assert test="$invoiceDate = ''
        or ($invoiceDateFormat = '102' and custom:is-valid-date-format($invoiceDate))
        or ($invoiceDateFormat = '204' and custom:is-valid-datetime-format($invoiceDate))" flag="fatal" id="BR-FR-CDV-11_MDT-100_format">
        [BR-FR-CDV-11_MDT-100_format] : La date de la facture référencée (MDT-100) doit être une date valide au format 102 (AAAAMMJJ) ou une date et heure valides au format 204 (AAAAMMJJhhmmss), avec une année comprise entre 2000 et 2099, le format étant indiqué en MDT-100-1. Facture "<value-of select="normalize-space((ram:IssuerAssignedID)[1])"/>" (MDT-87), valeur actuelle : "<value-of select="$invoiceDate"/>", format (MDT-100-1) : "<value-of select="$invoiceDateFormat"/>".
      </assert>     
      
      <!-- ===== BR-FR-CDV-12 — Code statut de la facture (MDT-105) obligatoire ===== -->
      <!-- V1.5 : valeur non vide exigée (un élément vide était accepté), contexte ancré, facture identifiée dans le message ;
       MDT-105 toujours obligatoire : son motif (MDT-113) est porté par un détail de statut sans MDT-115 (cf. CDV-15, CL-09, CDV-19) -->
      <assert test="normalize-space((ram:ProcessConditionCode)[1]) != ''" flag="fatal" id="BR-FR-CDV-12_MDT-105">
        [BR-FR-CDV-12_MDT-105] : Le code statut de la facture (MDT-105) est obligatoire. Facture "<value-of select="normalize-space((ram:IssuerAssignedID)[1])"/>" (MDT-87), état actuel : <value-of select="if (empty(ram:ProcessConditionCode)) then 'absent' else 'présent mais vide'"/>.
      </assert>
      
      <!-- ===== BR-FR-CDV-13 — Identifiant du vendeur de la facture référencée (MDT-129) obligatoire, sauf statut 501 ===== -->
      <!-- V1.4.0 : correction Xpath pour MDT-105 - fix04 : ajout d'une règle WARNING pour vérifier qu'il existe un GlobalID de type SIREN (schemeID = 0002)
    - V1.5 : contexte sur la référence (bloc vendeur absent détecté), valeurs non vides, test 501 en ligne, pas de double erreur fatal + warning, contexte ancré -->
      <let name="sellerIDs" value="ram:IssuerTradeParty/ram:GlobalID[normalize-space(.) != '']"/>
      <assert test="normalize-space(ram:ProcessConditionCode) = '501' or exists($sellerIDs)" flag="fatal" id="BR-FR-CDV-13_MDT-129">
        [BR-FR-CDV-13_MDT-129] : L'identifiant du vendeur de la facture référencée (MDT-129) est obligatoire, sauf si le statut (MDT-105) est 501 (Irrecevable). Au moins une valeur doit correspondre à l'identifiant légal du vendeur de la facture (BT-30). Facture "<value-of select="normalize-space((ram:IssuerAssignedID)[1])"/>" (MDT-87), statut actuel : "<value-of select="normalize-space(ram:ProcessConditionCode)"/>".
      </assert>
      
      <assert test="normalize-space(ram:ProcessConditionCode) = '501' or empty($sellerIDs) or exists($sellerIDs[normalize-space(@schemeID) = '0002'])" flag="warning" id="BR-FR-CDV-13_MDT-129-2">
        [BR-FR-CDV-13_MDT-129-2] : Aucun identifiant du vendeur (MDT-129) n'a le schéma 0002 (SIREN). C'est une erreur, sauf si le vendeur n'est pas assujetti à la TVA. Facture "<value-of select="normalize-space((ram:IssuerAssignedID)[1])"/>" (MDT-87), schéma(s) présent(s) : <value-of select="string-join($sellerIDs/normalize-space(@schemeID), ', ')"/>.
      </assert>
      
      <!-- ===== BR-FR-CDV-15 — Motif de statut (MDT-113) obligatoire pour les statuts 206, 207, 208, 210, 213 et 501 ===== -->
      <!-- V1.5 : même logique que CL-09 : motif du statut courant (MDT-105) dans un bloc sans MDT-115 ;
       bloc d'historique avec son propre statut possible (MDT-115) : son motif est dans le même bloc ; variable globale $reasonRequiredStatusCodes -->
      <let name="status15" value="normalize-space(ram:ProcessConditionCode)"/>
      <let name="currentReasonCodes" value="ram:SpecifiedDocumentStatus[normalize-space(ram:ProcessConditionCode) = '']/ram:ReasonCode[normalize-space(.) != '']"/>
      <assert test="not($status15 = $reasonRequiredStatusCodes) or exists($currentReasonCodes)" flag="fatal" id="BR-FR-CDV-15_MDT-113">
        [BR-FR-CDV-15_MDT-113] : Le statut <value-of select="$status15"/> (MDT-105) exige un motif (MDT-113) dans un détail de statut (MDG-37) sans code statut propre. Statuts concernés : <value-of select="string-join($reasonRequiredStatusCodes, ', ')"/>.
      </assert>
      
      <!-- ===== BR-FR-CDV-16 — Numéro incrémental du détail de statut (MDT-124-2) : obligatoire, entier positif de 3 chiffres au plus et unique par facture - condition du contexte d'origine : count(ram:SpecifiedDocumentStatus) gt 1 ===== -->
      <let name="sequences" value="ram:SpecifiedDocumentStatus/ram:SequenceNumeric/normalize-space(.)[. != '']"/>
      <assert test="not(count(ram:SpecifiedDocumentStatus) gt 1) or (count($sequences) = count(distinct-values($sequences)))" flag="warning" id="BR-FR-CDV-16_MDT-124-2_unique">
        [BR-FR-CDV-16_MDT-124-2_unique] : Les numéros incrémentaux des détails de statut (MDT-124-2) d'une même facture devraient être distincts. Facture "<value-of select="normalize-space((ram:IssuerAssignedID)[1])"/>" (MDT-87), numéro(s) en double : <value-of select="string-join(distinct-values($sequences[index-of($sequences, .)[2]]), ', ')"/>.
      </assert>
      
      <!-- ===== BR-FR-CDV-17 — Code type de la facture (MDT-91) obligatoire pour les CDV transmis au PPF, sauf statut 501 - condition du contexte d'origine : $isSentToPPF ===== -->
      <!-- V1.5 : contexte filtré par la variable globale $isSentToPPF (MDT-3 = einvoicingF2, via $contextParameterMDT3), valeurs normalisées -->
      <assert test="not($isSentToPPF) or (normalize-space(ram:ProcessConditionCode) = '501' or normalize-space(ram:TypeCode) != '')" flag="fatal" id="BR-FR-CDV-17_MDT-91">
        [BR-FR-CDV-17_MDT-91] : Le code type de la facture objet du CDV (MDT-91) est obligatoire pour un CDV transmis au PPF, sauf si le statut (MDT-105) est 501 (Irrecevable). Statut actuel : "<value-of select="normalize-space(ram:ProcessConditionCode)"/>".
      </assert>
      
      <!-- ===== BR-FR-CDV-19 — Présence d'un bloc de données à reporter MEN en cas de statut 212 (Encaissée) - condition du contexte d'origine : normalize-space(ram:ProcessConditionCode) = '212' ===== -->
      <!-- V1.5 nouvelle règle : statut 212 (Encaissée) → bloc de données à reporter MEN obligatoire.
       Rule 1 : statut en MDT-105, le MEN doit être dans un bloc statut sans MDT-115 (absent ou vide).
       Rule 2 : statut porté par un bloc statut (MDT-115), le MEN doit être dans ce bloc. -->
      <assert test="not(normalize-space(ram:ProcessConditionCode) = '212') or (exists(ram:SpecifiedDocumentStatus[normalize-space(ram:ProcessConditionCode) = '']/ram:SpecifiedDocumentCharacteristic[normalize-space(ram:TypeCode) = 'MEN']))" flag="fatal" id="BR-FR-CDV-19_MDG-43_MDT-207">
        [BR-FR-CDV-19_MDG-43_MDT-207] : Si le statut (MDT-105) est 212 (Encaissée), il doit exister, dans un bloc statut sans statut propre (MDT-115 absent ou vide), un groupe de données à reporter (MDG-43) dont le code motif de donnée (MDT-207) est "MEN". Code(s) MDT-207 présent(s) dans ces blocs : "<value-of select="string-join(ram:SpecifiedDocumentStatus[normalize-space(ram:ProcessConditionCode) = '']/ram:SpecifiedDocumentCharacteristic/ram:TypeCode/normalize-space(.), ', ')"/>".
      </assert>
      
      <!-- ===== BR-FR-CDV-CL-05 — Statut du document référencé (MDT-88) selon le type de CDV (MDT-77) - condition du contexte d'origine : normalize-space(../ram:TypeCode) = ('305', '23') ===== -->
      <!-- V1.4.0 Ajout de 5 (phase traitement) - CYS3 ../ram:TypeCode + valeur absente -
       V1.5 : variables globales ($cdarTransmissionStatusCodes, $cdarTreatmentStatusCodes), filtre 305 / 23 dans le contexte,
       type lu sur le document de réponse parent, valeurs normalisées, contexte ancré -->
      <let name="ackType" value="normalize-space(../ram:TypeCode)"/>
      <let name="statusMDT88" value="normalize-space((ram:StatusCode)[1])"/>
      
      <!-- Phase Transmission : MDT-77 = 305 -->
      <assert test="not(normalize-space(../ram:TypeCode) = ('305', '23')) or ($ackType != '305' or empty(ram:StatusCode) or $statusMDT88 = $cdarTransmissionStatusCodes)" flag="fatal" id="BR-FR-CDV-CL-05_MDT-88_305">
        [BR-FR-CDV-CL-05_MDT-88_305] : Lorsque le type de CDV (MDT-77) est "305" (phase Transmission), le statut (MDT-88), s'il est présent, doit être l'un des codes suivants : <value-of select="string-join($cdarTransmissionStatusCodes, ', ')"/>. Valeur actuelle : "<value-of select="$statusMDT88"/>".
      </assert>
      
      <!-- Phase Traitement : MDT-77 = 23 -->
      <assert test="not(normalize-space(../ram:TypeCode) = ('305', '23')) or ($ackType != '23' or empty(ram:StatusCode) or $statusMDT88 = $cdarTreatmentStatusCodes)" flag="fatal" id="BR-FR-CDV-CL-05_MDT-88_23">
        [BR-FR-CDV-CL-05_MDT-88_23] : Lorsque le type de CDV (MDT-77) est "23" (phase Traitement), le statut (MDT-88), s'il est présent, doit être l'un des codes suivants : <value-of select="string-join($cdarTreatmentStatusCodes, ', ')"/>. Valeur actuelle : "<value-of select="$statusMDT88"/>".
      </assert>
      
      <!-- ===== BR-FR-CDV-CL-09 — Codes motifs de statut (MDT-113) : liste fermée et motifs autorisés par statut ===== -->
      <!-- V1.5 : motif MDT-113 contrôlé selon le statut de son bloc (MDT-115) s'il est renseigné, sinon selon le statut principal (MDT-105) ;
       liste des motifs autorisés recalculée pour chaque statut ($authorizedStatusReasonCodes, issue de $reasonsByStatus) ;
       statut sans liste de motifs : pas de contrôle par statut (codes bilatéraux, cf. CL-06) ; motif inconnu signalé une seule fois -->
      <let name="status" value="normalize-space((ram:ProcessConditionCode)[1])"/>
      <let name="authorizedStatusReasonCodes" value="for $p in $reasonsByStatus[starts-with(., concat($status, '#'))] return substring-after($p, '#')"/>
      <!-- Tous les motifs (y compris blocs d'historique avec MDT-115) : contrôle de la liste générale uniquement -->
      <let name="allReasonCodes" value="ram:SpecifiedDocumentStatus/ram:ReasonCode/normalize-space(.)[. != '']"/>
      <let name="unknownStatusReasonCodes" value="$allReasonCodes[not(. = $statusReasonCodes)]"/>
      <!-- Motifs connus des blocs sans statut propre (MDT-115 absent ou vide) -->
      <let name="knownStatusReasonCodes" value="ram:SpecifiedDocumentStatus[normalize-space(ram:ProcessConditionCode) = '']/ram:ReasonCode/normalize-space(.)[. = $statusReasonCodes]"/>
      <let name="reasonOutOfStatus" value="$knownStatusReasonCodes[not(. = $authorizedStatusReasonCodes)]"/>
      <!-- Liste générale des motifs -->
      <assert test="empty($unknownStatusReasonCodes)" flag="fatal" id="BR-FR-CDV-CL-09_MDT-113">
        [BR-FR-CDV-CL-09_MDT-113] : Code(s) motif de statut (MDT-113) non autorisé(s) : <value-of select="string-join($unknownStatusReasonCodes, ', ')"/>. Valeurs acceptées : <value-of select="string-join($statusReasonCodes, ', ')"/>.
      </assert>
      <!-- Motifs autorisés pour le statut MDT-105 -->
      <assert test="empty($authorizedStatusReasonCodes) or empty($reasonOutOfStatus)" flag="fatal" id="BR-FR-CDV-CL-09_MDT-105">
        [BR-FR-CDV-CL-09_MDT-105] : Motif(s) MDT-113 non autorisé(s) pour le statut <value-of select="$status"/> (MDT-105) : <value-of select="string-join($reasonOutOfStatus, ', ')"/>. Motifs autorisés : <value-of select="string-join($authorizedStatusReasonCodes, ', ')"/>.
      </assert>
    </rule>

    <!-- ===== BR-FR-04 — Validation des codes de type de document ===== -->
    <!-- V1.5 : variable globale $documentTypeCodes (liste affichée dans le message), valeur normalisée, contexte ancré -->
    <rule context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:TypeCode">
      <assert test="normalize-space(.) = $documentTypeCodes" flag="fatal" id="BR-FR-04_MDT-91">
        [BR-FR-04_MDT-91] : Le code type de la facture référencée (MDT-91) "<value-of select="normalize-space(.)"/>" n'est pas autorisé. Valeurs acceptées : <value-of select="string-join($documentTypeCodes, ', ')"/>. Les autres codes de la norme UNTDID 1001 ne doivent pas être utilisés.
      </assert>
    </rule>

    <!-- ===== BR-FR-CDV-CL-06 — Liste des codes de statut de facture (MDT-105, MDT-115) ===== -->
    <!-- V1.5 : variable globale $cdvStatusCode (fonction supprimée), valeurs normalisées, liste complète dans les messages ;
       liste laissée en warning pour permettre d'autres codes par accord bilatéral sans nouvelle publication -->
    <rule context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:ProcessConditionCode">
      <let name="code" value="normalize-space(.)"/>
      <assert test="$code = $cdvStatusCode" flag="warning" id="BR-FR-CDV-CL-06_MDT-105">
        [BR-FR-CDV-CL-06_MDT-105] : Le code de statut de facture (MDT-105) "<value-of select="$code"/>" ne fait pas partie de la liste des codes autorisés : <value-of select="string-join($cdvStatusCode, ', ')"/>.
      </assert>
    </rule>

    <!-- ===== BR-FR-CDV-CL-07 — Rôle du vendeur de la facture référencée (MDT-132) : "SE" ===== -->
    <!-- V1.5 : valeur normalisée, message harmonisé, contexte ancré, facture identifiée dans le message -->
    <rule context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:IssuerTradeParty/ram:RoleCode">
      <let name="sellerRole" value="normalize-space(.)"/>
      <assert test="$sellerRole = 'SE'" flag="fatal" id="BR-FR-CDV-CL-07_MDT-132">
        [BR-FR-CDV-CL-07_MDT-132] : Le rôle du vendeur de la facture référencée (MDT-132), s'il est présent, doit être "SE" (vendeur). Facture "<value-of select="normalize-space((../../ram:IssuerAssignedID)[1])"/>" (MDT-87), valeur actuelle : "<value-of select="$sellerRole"/>".
      </assert>
    </rule>

    <!-- ===== BR-FR-CDV-CL-08 — Liste fermée de valeurs pour le rôle du destinataire du document référencé (MDT-158) ===== -->
    <!-- V1.5 : variable globale $roleCodesDEST, rôle facultatif (contrôlé seulement s'il est présent), valeur normalisée, contexte ancré, facture et destinataire identifiés dans le message -->
    <rule context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:RecipientTradeParty/ram:RoleCode">
      <let name="recipientRole" value="normalize-space(.)"/>
      <assert test="$recipientRole = $roleCodesDEST" flag="fatal" id="BR-FR-CDV-CL-08_MDT-158">
        [BR-FR-CDV-CL-08_MDT-158] : Le rôle du destinataire du document référencé (MDT-158), s'il est présent, doit être l'un des suivants : <value-of select="string-join($roleCodesDEST, ', ')"/>. Facture "<value-of select="normalize-space((../../ram:IssuerAssignedID)[1])"/>" (MDT-87), destinataire n° <value-of select="count(../preceding-sibling::ram:RecipientTradeParty) + 1"/>, valeur actuelle : "<value-of select="$recipientRole"/>".
      </assert>
    </rule>
  </pattern>

  <!-- V1.5 OPT : pattern regroupé - Contrôles des détails de statut (MDG-37) et des données à reporter (MDG-43) -->
  <!-- BR-FR-CDV-STATUTS ===================================================================================================== -->
  
  <pattern id="BR-FR-CDV-STATUTS">
    <title>Contrôles des détails de statut (MDG-37) et des données à reporter (MDG-43)</title>
    <rule context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus">
      <!-- ===== BR-FR-CDV-15 — Motif de statut (MDT-113) obligatoire pour les statuts 206, 207, 208, 210, 213 et 501 - condition du contexte d'origine : normalize-space(ram:ProcessConditionCode) != '' ===== -->
      <let name="status15" value="normalize-space(ram:ProcessConditionCode)"/>
      <assert test="not(normalize-space(ram:ProcessConditionCode) != '') or (not($status15 = $reasonRequiredStatusCodes) or normalize-space(ram:ReasonCode) != '')" flag="fatal" id="BR-FR-CDV-15_MDT-115">
        [BR-FR-CDV-15_MDT-115] : Le détail de statut <value-of select="$status15"/> (MDT-115) doit comporter un motif (MDT-113). Statuts concernés : <value-of select="string-join($reasonRequiredStatusCodes, ', ')"/>.
      </assert>
      <!-- ===== BR-FR-CDV-16 — Numéro incrémental du détail de statut (MDT-124-2) : obligatoire, entier positif de 3 chiffres au plus et unique par facture ===== -->
      <!-- V1.4.0 ajout de exists() - V1.5 : valeur non vide exigée, message harmonisé, contexte ancré, facture et bloc identifiés ;
       ajout : entier positif de 3 chiffres au plus (type DECIMAL longueur 3, numéro incrémental) en warning ;
       unicité du numéro par facture en warning (comparaison du nombre de valeurs et du nombre de valeurs distinctes, doublons recherchés seulement pour le message) -->
      <let name="sequence" value="normalize-space((ram:SequenceNumeric)[1])"/>
      <!-- Présence -->
      <assert test="$sequence != ''" flag="fatal" id="BR-FR-CDV-16_MDT-124-2">
        [BR-FR-CDV-16_MDT-124-2] : Chaque détail de statut (MDG-37) doit contenir un numéro incrémental (MDT-124-2). Facture "<value-of select="normalize-space((../ram:IssuerAssignedID)[1])"/>" (MDT-87), détail de statut n° <value-of select="count(preceding-sibling::ram:SpecifiedDocumentStatus) + 1"/>, état actuel : <value-of select="if (empty(ram:SequenceNumeric)) then 'absent' else 'présent mais vide'"/>.
      </assert>
      <!-- Format : entier de 1 à 999 (contrôlé seulement si la valeur est renseignée) -->
      <assert test="$sequence = '' or matches($sequence, '^[1-9][0-9]{0,2}$')" flag="warning" id="BR-FR-CDV-16_MDT-124-2_format">
        [BR-FR-CDV-16_MDT-124-2_format] : Le numéro incrémental du détail de statut (MDT-124-2) doit être un entier positif de 3 chiffres au plus (1 à 999), sans décimale ni zéro initial. Facture "<value-of select="normalize-space((../ram:IssuerAssignedID)[1])"/>" (MDT-87), détail de statut n° <value-of select="count(preceding-sibling::ram:SpecifiedDocumentStatus) + 1"/>, valeur actuelle : "<value-of select="$sequence"/>".
      </assert>
      <!-- ===== BR-FR-CDV-19 — Présence d'un bloc de données à reporter MEN en cas de statut 212 (Encaissée) - condition du contexte d'origine : normalize-space(ram:ProcessConditionCode) = '212' ===== -->
      <assert test="not(normalize-space(ram:ProcessConditionCode) = '212') or (exists(ram:SpecifiedDocumentCharacteristic[normalize-space(ram:TypeCode) = 'MEN']))" flag="fatal" id="BR-FR-CDV-19_MDG-43_MDT-207_MDT-115">
        [BR-FR-CDV-19_MDG-43_MDT-207_MDT-115] : Si le statut d'un bloc statut (MDT-115) est 212 (Encaissée), ce bloc doit contenir un groupe de données à reporter (MDG-43) dont le code motif de donnée (MDT-207) est "MEN". Code(s) MDT-207 présent(s) dans le bloc : "<value-of select="string-join(ram:SpecifiedDocumentCharacteristic/ram:TypeCode/normalize-space(.), ', ')"/>".
      </assert>
      <!-- ===== BR-FR-CDV-CL-09 — Codes motifs de statut (MDT-113) : liste fermée et motifs autorisés par statut - condition du contexte d'origine : normalize-space(ram:ProcessConditionCode) != '' ===== -->
      <let name="status" value="normalize-space((ram:ProcessConditionCode)[1])"/>
      <let name="authorizedStatusReasonCodes" value="for $p in $reasonsByStatus[starts-with(., concat($status, '#'))] return substring-after($p, '#')"/>
      <!-- Motif connu du bloc (un motif inconnu est déjà signalé par BR-FR-CDV-CL-09_MDT-113) -->
      <let name="knownStatusReasonCodes" value="ram:ReasonCode/normalize-space(.)[. = $statusReasonCodes]"/>
      <let name="reasonOutOfStatus" value="$knownStatusReasonCodes[not(. = $authorizedStatusReasonCodes)]"/>
      <!-- Motifs autorisés pour le statut MDT-115 -->
      <assert test="not(normalize-space(ram:ProcessConditionCode) != '') or (empty($authorizedStatusReasonCodes) or empty($reasonOutOfStatus))" flag="fatal" id="BR-FR-CDV-CL-09_MDT-115">
        [BR-FR-CDV-CL-09_MDT-115] : Motif(s) MDT-113 non autorisé(s) pour le statut <value-of select="$status"/> (MDT-115) de ce détail de statut : <value-of select="string-join($reasonOutOfStatus, ', ')"/>. Motifs autorisés : <value-of select="string-join($authorizedStatusReasonCodes, ', ')"/>.
      </assert>
    </rule>

    <!-- ===== BR-FR-CDV-CL-06 — Liste des codes de statut de facture (MDT-105, MDT-115) ===== -->
    <rule context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:ProcessConditionCode">
      <let name="code" value="normalize-space(.)"/>
      <assert test="$code = $cdvStatusCode" flag="warning" id="BR-FR-CDV-CL-06_MDT-115">
        [BR-FR-CDV-CL-06_MDT-115] : Le code de statut du détail de statut (MDT-115) "<value-of select="$code"/>" ne fait pas partie de la liste des codes autorisés : <value-of select="string-join($cdvStatusCode, ', ')"/>.
      </assert>
    </rule>

    <!-- ===== BR-FR-CDV-CL-10 — Liste fermée de codes action de facture (MDT-121) ===== -->
    <!-- V1.5 : variable globale $requestedActionCodes (fonction custom:is-valid-invoice-action-code supprimée), valeur normalisée, contexte ancré, facture identifiée dans le message -->
    <rule context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:RequestedActionCode">
      <let name="actionCode" value="normalize-space(.)"/>
      <assert test="$actionCode = $requestedActionCodes" flag="fatal" id="BR-FR-CDV-CL-10_MDT-121">
        [BR-FR-CDV-CL-10_MDT-121] : Le code action de facture (MDT-121) doit être l'un des suivants : <value-of select="string-join($requestedActionCodes, ', ')"/>. Facture "<value-of select="normalize-space((../../ram:IssuerAssignedID)[1])"/>" (MDT-87), valeur actuelle : "<value-of select="$actionCode"/>".
      </assert>
    </rule>

    <rule context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic">
      <!-- ===== BR-FR-CDV-20 — Données obligatoires du groupe MDG-43 de code MEN (statut 212 Encaissée) - condition du contexte d'origine : normalize-space(ram:TypeCode) = 'MEN' ===== -->
      <!-- V1.5 nouvelle règle : contenu obligatoire de tout groupe MDG-43 de code MEN (statut 212 Encaissée), qu'il soit dans un bloc statut avec ou sans MDT-115.
       Un assert par donnée ; devise contrôlée seulement si le montant est renseigné (pas de double erreur) ;
       devise via $currencyCodes (ISO 4217), date via custom:is-valid-date-format, taux via $vatRatePattern et $vatRates -->
      <let name="amount" value="normalize-space((ram:ValueAmount)[1])"/>
      <let name="currency" value="normalize-space((ram:ValueAmount/@currencyID)[1])"/>
      <let name="date" value="normalize-space((ram:ValueDateTime/udt:DateTimeString)[1])"/>
      <let name="dateFormat" value="normalize-space((ram:ValueDateTime/udt:DateTimeString/@format)[1])"/>
      <let name="rate" value="normalize-space((ram:ValuePercent)[1])"/>
      <!-- MDT-215 : montant encaissé TTC -->
      <assert test="not(normalize-space(ram:TypeCode) = 'MEN') or ($amount != '')" flag="fatal" id="BR-FR-CDV-20_MDG-43_MDT-215">
        [BR-FR-CDV-20_MDG-43_MDT-215] : Le groupe de données à reporter MEN (MDG-43) doit contenir le montant encaissé TTC (MDT-215). Facture "<value-of select="normalize-space((../../ram:IssuerAssignedID)[1])"/>" (MDT-87), état actuel : <value-of select="if (empty(ram:ValueAmount)) then 'absent' else 'présent mais vide'"/>.
      </assert>
      <!-- MDT-216 : devise du montant (contrôlée seulement si le montant est renseigné) -->
      <assert test="not(normalize-space(ram:TypeCode) = 'MEN') or ($amount = '' or $currency = $currencyCodes)" flag="fatal" id="BR-FR-CDV-20_MDG-43_MDT-216">
        [BR-FR-CDV-20_MDG-43_MDT-216] : Le montant encaissé du groupe MEN (MDG-43) doit avoir une devise (MDT-216) présente et conforme à la norme ISO 4217 alpha-3 (ex. : EUR). Facture "<value-of select="normalize-space((../../ram:IssuerAssignedID)[1])"/>" (MDT-87), valeur actuelle : "<value-of select="$currency"/>".
      </assert>
      <!-- MDT-219 : date d'encaissement au format 102 -->
      <assert test="not(normalize-space(ram:TypeCode) = 'MEN') or ($dateFormat = '102' and custom:is-valid-date-format($date))" flag="fatal" id="BR-FR-CDV-20_MDG-43_MDT-219">
        [BR-FR-CDV-20_MDG-43_MDT-219] : Le groupe de données à reporter MEN (MDG-43) doit contenir une date d'encaissement (MDT-219) valide au format 102 (AAAAMMJJ). Facture "<value-of select="normalize-space((../../ram:IssuerAssignedID)[1])"/>" (MDT-87), valeur actuelle : "<value-of select="$date"/>", format : "<value-of select="$dateFormat"/>".
      </assert>
      <!-- MDT-224 : taux de TVA autorisé -->
      <assert test="not(normalize-space(ram:TypeCode) = 'MEN') or (matches($rate, $vatRatePattern) and (if ($rate castable as xs:decimal) then xs:decimal($rate) = $vatRates else false()))" flag="fatal" id="BR-FR-CDV-20_MDG-43_MDT-224">
        [BR-FR-CDV-20_MDG-43_MDT-224] : Le groupe de données à reporter MEN (MDG-43) doit contenir un taux de TVA (MDT-224) valide, parmi : <value-of select="string-join(for $v in $vatRates return string($v), ', ')"/>. Facture "<value-of select="normalize-space((../../ram:IssuerAssignedID)[1])"/>" (MDT-87), valeur actuelle : "<value-of select="$rate"/>".
      </assert>
      <!-- ===== BR-FR-CDV-CL-11 — Liste fermée de codes motif de donnée à reporter (MDT-207) et présence du code dans chaque groupe MDG-43 ===== -->
      <assert test="exists(ram:TypeCode)" flag="warning" id="BR-FR-CDV-CL-11_MDG-43_MDT-207">
        [BR-FR-CDV-CL-11_MDG-43_MDT-207] : Un groupe de données à reporter (MDG-43) devrait contenir un code motif de donnée (MDT-207), sans quoi la donnée reportée ne peut pas être interprétée. Facture "<value-of select="normalize-space((../../ram:IssuerAssignedID)[1])"/>" (MDT-87), groupe n° <value-of select="count(preceding-sibling::ram:SpecifiedDocumentCharacteristic) + 1"/> du bloc statut.
      </assert>
    </rule>

    <!-- ===== BR-FR-CDV-CL-11 — Liste fermée de codes motif de donnée à reporter (MDT-207) et présence du code dans chaque groupe MDG-43 ===== -->
    <!-- V1.5 : variable globale $MDT207Codes, valeur normalisée, contexte ancré, facture identifiée dans le message ;
       ajout d'un warning pour un groupe MDG-43 sans code MDT-207 -->
    <rule context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic/ram:TypeCode">
      <let name="characteristicCode" value="normalize-space(.)"/>
      <assert test="$characteristicCode = $MDT207Codes" flag="fatal" id="BR-FR-CDV-CL-11_MDT-207">
        [BR-FR-CDV-CL-11_MDT-207] : Le code motif de donnée à reporter (MDT-207) doit être l'un des suivants : <value-of select="string-join($MDT207Codes, ', ')"/>. Facture "<value-of select="normalize-space((../../../ram:IssuerAssignedID)[1])"/>" (MDT-87), valeur actuelle : "<value-of select="$characteristicCode"/>".
      </assert>
    </rule>

    <!-- ===== BR-FR-DEC-01 — Format des montants (19 caractères maximum, 2 décimales, séparateur « . ») ===== -->
    <!-- V1.5 : contexte absolu corrigé, message harmonisé (aligné sur Flux 2), facture identifiée dans le message -->
    <rule context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic/ram:ValueAmount">
      <let name="amount" value="normalize-space(.)"/>
      <assert test="custom:is-valid-decimal-19-2($amount)" flag="fatal" id="BR-FR-DEC-01_MDT-215">
        [BR-FR-DEC-01_MDT-215] : Le montant (MDT-215) « <value-of select="$amount"/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu. Facture "<value-of select="normalize-space((../../../ram:IssuerAssignedID)[1])"/>" (MDT-87), code motif de donnée : "<value-of select="normalize-space((../ram:TypeCode)[1])"/>" (MDT-207).
      </assert>
    </rule>
  </pattern>

</schema>