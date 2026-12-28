<?xml version="1.0" encoding="UTF-8"?>

<!--

    Schematron Licensed under European Union Public Licence (EUPL) V1.2

    version BETA.1.5.0
    Réalisé par Quentin Houard et Cyrille Sautereau et Maintenu par Cyrille Sautereau pour le compte du FNFE-MPE.

-->
<!-- Schematron BR-FR-Flux2-Schematron-CII_V1.5.0_BETA
      UNIQUEMENT POUR TESTS ET VALIDATION (NE PAS UTILISER EN PRODUCTION) -->

<schema xmlns="http://purl.oclc.org/dsdl/schematron"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:custom="http://www.example.org/custom"
  xmlns:rsm="urn:un:unece:uncefact:data:standard:CrossIndustryInvoice:100"
  xmlns:ram="urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100"
  xmlns:qdt="urn:un:unece:uncefact:data:standard:QualifiedDataType:100"
  xmlns:udt="urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100"
  queryBinding="xslt2"
  xsl:exclude-result-prefixes="xs custom rsm ram qdt udt">

  <ns prefix="xs" uri="http://www.w3.org/2001/XMLSchema"/>
  <ns prefix="custom" uri="http://www.example.org/custom"/>
  <ns prefix="rsm" uri="urn:un:unece:uncefact:data:standard:CrossIndustryInvoice:100"/>
  <ns prefix="ram" uri="urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100"/>
  <ns prefix="qdt" uri="urn:un:unece:uncefact:data:standard:QualifiedDataType:100"/>
  <ns prefix="udt" uri="urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100"/>


  <!-- V1.5 : ajout de Variables globales +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ -->
  <!-- $cadreDeFacturation : utilisée par BR-FR-08, BR-FR-CO-07, BR-FR-CO-08, BR-FR-CO-09, BR-FR-MV-01, BR-FR-MV-02 ; et par les variables $isSpecialContract, $isSpecialContractMV, $isSpecialContractBD -->
  <let name="cadreDeFacturation" value="normalize-space((/rsm:CrossIndustryInvoice/rsm:ExchangedDocumentContext/ram:BusinessProcessSpecifiedDocumentContextParameter/ram:ID)[1])"/>

  <!-- $typeCode : utilisée par BR-FR-21, BR-FR-22, BR-FR-CO-03, BR-FR-CO-04, BR-FR-CO-05, BR-FR-CO-07, BR-FR-CO-08, BR-FR-CO-18, BR-FR-MV-13, BR-FR-BD-13, BR-FR-MV-14, BR-FR-BD-14 ; et par les variables $isCreditNote, $needsPriorRef, $isSelfBilled, $isMVCorrection, $isBDCorrection, $isCorrective -->
  <let name="typeCode" value="normalize-space((/rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:TypeCode)[1])"/>
  <!-- $documentTypeCodes : utilisée par BR-FR-04 -->
  <let name="documentTypeCodes" value="('261', '262', '380', '381', '384', '386', '389', '393', '396', '471', '472', '473', '500', '501', '502', '503')"/>
  <!-- $creditNoteTypeCodes : utilisée par BR-FR-CO-18 ; et par les variables $isCreditNote -->
  <let name="creditNoteTypeCodes" value="('261', '262', '381', '396', '502', '503')"/>
  <!-- $isCreditNote : utilisée par BR-FR-CO-18 -->
  <let name="isCreditNote" value="$typeCode = $creditNoteTypeCodes"/>
  <!-- $priorRefCreditNoteTypeCodes : utilisée par BR-FR-CO-05 ; et par les variables $needsPriorRef -->
  <let name="priorRefCreditNoteTypeCodes" value="('261', '381', '396', '502', '503')"/>
  <!-- $needsPriorRef : utilisée par BR-FR-CO-05 -->
  <let name="needsPriorRef" value="$typeCode = $priorRefCreditNoteTypeCodes"/>
  <!-- $selfBilledTypeCodes : utilisée par BR-FR-21, BR-FR-22, BR-FR-MV-13, BR-FR-BD-13 ; et par les variables $isSelfBilled -->
  <let name="selfBilledTypeCodes" value="('389', '261', '501', '500', '502', '471', '473')"/>
  <!-- $isSelfBilled : utilisée par BR-FR-21, BR-FR-22, BR-FR-MV-13, BR-FR-BD-13 -->
  <let name="isSelfBilled" value="$typeCode = $selfBilledTypeCodes"/>
  <!-- $mvCorrectionTypeCodes : utilisée par les variables $isMVCorrection -->
  <let name="mvCorrectionTypeCodes" value="('384', '472', '381', '396', '503')"/>
  <!-- $isMVCorrection : utilisée par BR-FR-MV-14, BR-FR-BD-14 -->
  <let name="isMVCorrection" value="$isSpecialContractMV and $typeCode = $mvCorrectionTypeCodes"/>
  <!-- $bdCorrectionTypeCodes : utilisée par les variables $isBDCorrection -->
  <let name="bdCorrectionTypeCodes" value="('261', '471', '473', '502')"/>
  <!-- $isBDCorrection : utilisée par BR-FR-MV-14, BR-FR-BD-14 -->
  <let name="isBDCorrection" value="$isSpecialContractBD and $typeCode = $bdCorrectionTypeCodes"/>
  <!-- $correctiveTypeCodes : utilisée par BR-FR-CO-04 ; et par les variables $isCorrective -->
  <let name="correctiveTypeCodes" value="('384', '471', '472', '473')"/>
  <!-- $isCorrective : utilisée par BR-FR-CO-04 -->
  <let name="isCorrective" value="$typeCode = $correctiveTypeCodes"/>

  <!-- $cadreDeFacturationCodes : utilisée par BR-FR-08 ; et par les variables $avvAllowedCodes -->
  <let name="cadreDeFacturationCodes" value="('B1', 'S1', 'M1', 'B2', 'S2', 'M2', 'S3', 'B4', 'S4', 'M4', 'S5', 'S6', 'B7', 'S7', 'B8', 'S8', 'M8', 'B9', 'S9', 'M9')"/>
  <!-- $specialContractCodes : utilisée par les variables $avvAllowedCodes, $isSpecialContract -->
  <let name="specialContractCodes" value="('S8', 'B8', 'M8', 'S9', 'B9', 'M9')"/>
  <!-- $avvAllowedCodes : utilisée par BR-FR-MV-03 -->
  <let name="avvAllowedCodes" value="$cadreDeFacturationCodes[not(. = $specialContractCodes)]"/>
  <!-- $isSpecialContract : utilisée par BR-FR-MV-01, BR-FR-BD-02, BR-FR-MV-03, BR-FR-MV-05, BR-FR-MV-06, BR-FR-MV-07, BR-FR-MV-08, BR-FR-MV-09, BR-FR-MV-10, BR-FR-MV-11, BR-FR-MV-12, BR-FR-MV-13, BR-FR-BD-13 -->
  <let name="isSpecialContract" value="$cadreDeFacturation = $specialContractCodes"/>
  <!-- $isSpecialContractMV : utilisée par BR-FR-MV-02, BR-FR-MV-13 ; et par les variables $isMVCorrection -->
  <let name="isSpecialContractMV" value="$cadreDeFacturation = ('S8', 'B8', 'M8')"/>
  <!-- $isSpecialContractBD : utilisée par BR-FR-DEC-03, BR-FR-BD-02, BR-FR-BD-13 ; et par les variables $isBDCorrection -->
  <let name="isSpecialContractBD" value="$cadreDeFacturation = ('S9', 'B9', 'M9')"/>

  <!-- $prePaymentTypeCodes : utilisée par BR-FR-CO-07, BR-FR-CO-08 -->
  <let name="prePaymentTypeCodes" value="('386', '500', '503')"/>
  <!-- $paidCdfCodes : utilisée par BR-FR-CO-07, BR-FR-CO-09 -->
  <let name="paidCdfCodes" value="('B2', 'S2', 'M2')"/>
  <!-- $finalInvCdfCodes : utilisée par BR-FR-CO-08 -->
  <let name="finalInvCdfCodes" value="('B4', 'S4', 'M4')"/>

  <!-- BR-FR-02 : identifiant composé uniquement de A-Z, a-z, 0-9, + - _ / (aucun espace ni caractère de contrôle).
       À appliquer sur la valeur brute (sans normalize-space) pour détecter les tabulations et retours à la ligne en début ou fin -->
  <!-- $idPattern : utilisée par BR-FR-02 -->
  <let name="idPattern" value="'^[A-Za-z0-9+\-_/]+$'"/>

  <!-- $maxInvIDLength : utilisée par BR-FR-01 -->
  <let name="maxInvIDLength" value="35"/>            <!-- BR-FR-01 : identifiants de facture -->
  <!-- $maxEndpointLength : utilisée par BR-FR-25 -->
  <let name="maxEndpointLength" value="125"/>        <!-- BR-FR-25 : adresses électroniques -->
  <!-- $maxCodeRoutageLength : utilisée par BR-FR-26 -->
  <let name="maxCodeRoutageLength" value="100"/>     <!-- BR-FR-26 : codes de routage (schéma 0224) -->

  <!-- $invCurrency : utilisée par BR-FR-BT-6, BR-FR-CO-12, BR-FR-DEC-01, BR-FR-MV-03, BR-FR-MV-09, BR-FR-MV-10 ; et par les variables $minorCurrencyUnit -->
  <let name="invCurrency" value="normalize-space((/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceCurrencyCode)[1])"/>
  <!-- $accCurrency : utilisée par BR-FR-BT-6, BR-FR-CO-12, BR-FR-DEC-01, BR-FR-MV-03 -->
  <let name="accCurrency" value="normalize-space((/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:TaxCurrencyCode)[1])"/>
  <!-- $sellerID : utilisée par BR-FR-22, BR-FR-BD-02, BR-FR-MV-11 -->
  <let name="sellerID" value="normalize-space((/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTradeParty/ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'],
    /rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTradeParty/ram:SpecifiedLegalOrganization/ram:ID)[1])"/>
  <!-- $buyerID : utilisée par BR-FR-11, BR-FR-21, BR-FR-BD-02 -->
  <let name="buyerID" value="normalize-space((/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerTradeParty/ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'],
    /rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerTradeParty/ram:SpecifiedLegalOrganization/ram:ID)[1])"/>
  <!-- $invoiceID : utilisée par BR-FR-MV-11 -->
  <let name="invoiceID" value="normalize-space((/rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:ID)[1])"/>
  <!-- $issueDate : utilisée par BR-FR-CO-07 -->
  <let name="issueDate" value="normalize-space((/rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:IssueDateTime/udt:DateTimeString)[1])"/>
  <!-- $dueDates : utilisée par BR-FR-CO-07, BR-FR-CO-09 -->
  <let name="dueDates" value="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradePaymentTerms/ram:DueDateDateTime/udt:DateTimeString[normalize-space(.) != '']"/>

  <!-- $minorCurrencyUnit : utilisée par BR-FR-MV-05, BR-FR-MV-09, BR-FR-MV-10 -->
  <let name="minorCurrencyUnit" value="if ($invCurrency = ('BIF', 'CLP', 'DJF', 'GNF', 'ISK', 'JPY', 'KMF', 'KRW', 'PYG', 'RWF', 'UGX', 'UYI', 'VND', 'VUV', 'XAF', 'XOF', 'XPF'))
    then xs:decimal(1) else xs:decimal(0.01)"/>
  <!-- $vatRates : utilisée par BR-FR-16 -->
  <let name="vatRates" value="(0, 0.9, 1.05, 1.75, 2.1, 5.5, 7, 8.5, 9.2, 9.6, 10, 13, 19.6, 20, 20.6)"/>
  <!-- $vatRatePattern : utilisée par BR-FR-16 -->
  <let name="vatRatePattern" value="'^(0|[1-9][0-9]*)(\.[0-9]{1,2})?$'"/>

  <!-- $vatCategoryCodes : utilisée par BR-FR-15 -->
  <let name="vatCategoryCodes" value="('S', 'E', 'AE', 'K', 'G', 'O', 'Z')"/>

  <!-- Assujetti unique (CO-13 / 14 / 15) -->
  <!-- Première valeur non vide d'une note de code sujet TXD (BT-22), pour les messages -->
  <!-- $txdValue : utilisée par BR-FR-CO-14 -->
  <let name="txdValue" value="normalize-space((/rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:IncludedNote[normalize-space(ram:SubjectCode) = 'TXD']/ram:Content[normalize-space(.) != ''])[1])"/>
  <!-- Une note TXD vaut MEMBRE_ASSUJETTI_UNIQUE -->
  <!-- $isAUMember : utilisée par BR-FR-CO-13, BR-FR-CO-14, BR-FR-CO-15 -->
  <let name="isAUMember" value="exists(/rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:IncludedNote[normalize-space(ram:SubjectCode) = 'TXD']/ram:Content[normalize-space(.) = 'MEMBRE_ASSUJETTI_UNIQUE'])"/>
  <!-- Le vendeur porte un identifiant de schéma 0231 (BT-29-1) -->
  <!-- $hasAUID : utilisée par BR-FR-CO-13, BR-FR-CO-14, BR-FR-CO-15 -->
  <let name="hasAUID" value="exists(/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTradeParty/ram:GlobalID[normalize-space(@schemeID) = '0231'])"/>

  <!-- $attachmentCodes : utilisée par BR-FR-17 -->
  <let name="attachmentCodes" value="('RIB', 'LISIBLE', 'FEUILLE_DE_STYLE', 'PJA', 'BORDEREAU_SUIVI',
    'DOCUMENT_ANNEXE', 'BON_LIVRAISON', 'BON_COMMANDE', 'BORDEREAU_SUIVI_VALIDATION',
    'ETAT_ACOMPTE', 'FACTURE_PAIEMENT_DIRECT', 'RECAPITULATIF_COTRAITANCE')"/>

  <!-- $barTreatmentCodes : utilisée par BR-FR-20, BR-FR-31 -->
  <let name="barTreatmentCodes" value="('B2B', 'B2BINT', 'B2C', 'B2CINT', 'OUTOFSCOPE', 'ARCHIVEONLY')"/>

  <!-- Si impossibilité d'utiliser un paramètre "bar", il faut activer les variables ci-dessous et supprimer le bloc BAR
  <let name="barNoteValue" value="normalize-space((/rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:IncludedNote[normalize-space(ram:SubjectCode) = 'BAR']/ram:Content[normalize-space(.) != ''])[1])"/>
  <let name="barTreatment" value="if ($barNoteValue != '') then $barNoteValue else 'NOT_SPECIFIED'"/>
  <let name="barSource" value="if ($barNoteValue != '') then 'NOTE' else 'NONE'"/>
  -->

  <!-- V1.5 : Bloc BAR avec paramètre externe -->
  <xsl:param name="bar" select="()"/>

  <!-- $barNoteValue : utilisée par BR-FR-20 ; et par les variables $barTreatment, $barSource -->
  <let name="barNoteValue" value="normalize-space((/rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:IncludedNote[normalize-space(ram:SubjectCode) = 'BAR']/ram:Content[normalize-space(.) != ''])[1])"/>
  <!-- $barParamValue : utilisée par BR-FR-20 ; et par les variables $barTreatment, $barSource -->
  <let name="barParamValue" value="normalize-space($bar)"/>
  <!-- $barTreatment : utilisée par BR-FR-11, BR-FR-16, BR-FR-21, BR-FR-22 -->
  <let name="barTreatment" value="if ($barNoteValue != '') then $barNoteValue
    else if ($barParamValue != '') then $barParamValue
    else 'NOT_SPECIFIED'"/>

  <!-- $barSource : utilisée par BR-FR-11, BR-FR-20 -->
  <let name="barSource" value="if ($barNoteValue != '') then 'NOTE'
    else if ($barParamValue != '') then 'PARAMETER'
    else 'NONE'"/>

  <!-- Fin du Bloc BAR avec paramètre externe -->


  <!-- FIN DES VARIABLES GLOBALES ++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ -->


  <!-- V1.5 : Ajouts de clé (Key) pour optimisation +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ -->
  
  <!-- lineByID : ligne retrouvée par son identifiant (BT-126) ; utilisée par BR-FR-MV-06, BR-FR-MV-07 (ligne parente) -->
  <xsl:key name="lineByID" match="ram:IncludedSupplyChainTradeLineItem" use="normalize-space(ram:AssociatedDocumentLineDocument/ram:LineID)"/>
  
  <!-- MODIF V1.5-OPT : ajout de la clé childLinesByParent : lignes filles retrouvées par l'identifiant de leur ligne parente (EXT-FR-FE-162) ;
       utilisée par BR-FR-MV-05 et BR-FR-MV-10 (évite de reparcourir toutes les lignes pour chaque ligne GROUP) -->
  <xsl:key name="childLinesByParent" match="ram:IncludedSupplyChainTradeLineItem" use="normalize-space(ram:AssociatedDocumentLineDocument/ram:ParentLineID)"/>

  <!-- FIN DES CLÉS +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ -->


  <!-- Fonctions utilisées dans les règles -->

  <!-- V1.5 : date valide au format AAAAMMJJ (102), année 2000-2099 ; espaces de début/fin tolérés -->
  <xsl:function name="custom:is-valid-date-format" as="xs:boolean">
    <xsl:param name="date" as="xs:string?"/>
    <xsl:variable name="d" select="normalize-space($date)"/>
    <xsl:sequence select="matches($d, '^20[0-9]{6}$')
      and concat(substring($d, 1, 4), '-', substring($d, 5, 2), '-', substring($d, 7, 2)) castable as xs:date"/>
  </xsl:function>

  <!-- BR-FR-09 : Vérification cohérence SIRET/SIREN -->
  <xsl:function name="custom:check-siret-siren-coherence" as="xs:boolean">
    <xsl:param name="siret" as="xs:string?"/>
    <xsl:param name="siren" as="xs:string?"/>
    <xsl:sequence select="matches($siret, '^[0-9]{14}$') and substring($siret, 1, 9) = $siren"/>
  </xsl:function>

  <!-- BR-FR-23 et BR-FR-24 - V1.3.1 correction : suppression du "/" et ajout du "." V1.5 suppression du "+" -->
  <xsl:function name="custom:is-valid-schemeid-format" as="xs:boolean">
    <xsl:param name="value" as="xs:string?"/>
    <!-- Autorise lettres, chiffres, - _ . sans espaces --> <!-- CYS4 il faut supprimer le + - V1.5 suppression du + -->
    <xsl:sequence select="matches($value, '^[A-Za-z0-9\-_.]+$')"/>
  </xsl:function>

  <!-- BR-FR-DEC-01 : montants sur 19 positions, max 2 décimales - V1.5 Expression régulière corrigée (\d remplacé par [0-9]) -->
  <xsl:function name="custom:is-valid-decimal-19-2" as="xs:boolean">
    <xsl:param name="amount" as="xs:string?"/>
    <xsl:sequence select="matches($amount, '^-?[0-9]{1,19}(\.[0-9]{1,2})?$') and string-length(translate($amount, '.', '')) le 19"/>
  </xsl:function>
  
  <!-- BR-FR-DEC-02 : quantités sur 19 positions, max 4 décimales - V1.5 Expression régulière corrigée (\d remplacé par [0-9]), longueur par translate (aligné sur l'UBL) -->
  <xsl:function name="custom:is-valid-decimal-19-4" as="xs:boolean">
    <xsl:param name="quantity" as="xs:string?"/>
    <xsl:sequence select="matches($quantity, '^-?[0-9]{1,19}(\.[0-9]{1,4})?$') and string-length(translate($quantity, '.', '')) le 19"/>
  </xsl:function>
  
  <!-- BR-FR-DEC-03 : prix unitaires positifs, 19 positions, max 6 décimales - V1.5 Expression régulière corrigée (\d remplacé par [0-9]), longueur par translate (aligné sur l'UBL) -->
  <xsl:function name="custom:is-valid-decimal-19-6-positive" as="xs:boolean">
    <xsl:param name="amount" as="xs:string?"/>
    <xsl:sequence select="matches($amount, '^[0-9]{1,19}(\.[0-9]{1,6})?$') and string-length(translate($amount, '.', '')) le 19"/>
  </xsl:function>
  
  <!-- BR-FR-DEC-03 : prix unitaires 19 positions, max 6 décimales positif ou négatif - V1.5 Expression régulière corrigée (\d remplacé par [0-9]), longueur par translate (aligné sur l'UBL) -->
  <xsl:function name="custom:is-valid-decimal-19-6" as="xs:boolean">
    <xsl:param name="amount" as="xs:string?"/>
    <xsl:sequence select="matches($amount, '^-?[0-9]{1,19}(\.[0-9]{1,6})?$') and string-length(translate($amount, '.', '')) le 19"/>
  </xsl:function>
  
  <!-- BR-FR-DEC-04 : taux de TVA positifs ou nuls, 4 positions, max 2 décimales - V1.5 Expression régulière corrigée (\d remplacé par [0-9]), longueur par translate (aligné sur l'UBL) -->
  <xsl:function name="custom:is-valid-percent-4-2-positive" as="xs:boolean">
    <xsl:param name="percent" as="xs:string?"/>
    <xsl:sequence select="matches($percent, '^[0-9]{1,4}(\.[0-9]{1,2})?$') and string-length(translate($percent, '.', '')) le 4"/>
  </xsl:function>  

  <!-- INDEX DES RÈGLES +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
       Pour chaque règle, dans l'ordre des numéros : pattern et nœud(s) de contexte, puis identifiants des asserts.
       Les numéros absents n'existent pas dans ce Schematron (règles non reprises ou contrôlées ailleurs).

       Règles BR-FR
         BR-FR-01      : BR-FR-FORMATS (ExchangedDocument/ID, InvoiceReferencedDocument/IssuerAssignedID)
                         asserts : BR-FR-01_BT-1, BR-FR-01_BT-25, BR-FR-01_EXT-FR-FE-136
         BR-FR-02      : BR-FR-FORMATS (ExchangedDocument/ID, InvoiceReferencedDocument/IssuerAssignedID)
                         asserts : BR-FR-02_BT-1, BR-FR-02_BT-25, BR-FR-02_EXT-FR-FE-136
         BR-FR-03      : BR-FR-FORMATS (IssueDateTime/DateTimeString, TaxPointDate/DateString,
                         DueDateDateTime/DateTimeString, FormattedIssueDateTime/DateTimeString,
                         OccurrenceDateTime/DateTimeString, StartDateTime/DateTimeString, EndDateTime/DateTimeString)
                         asserts : BR-FR-03_BT-2, BR-FR-03_BT-7, BR-FR-03_BT-9, BR-FR-03_BT-26, BR-FR-03_BT-72,
                                   BR-FR-03_BT-73, BR-FR-03_BT-74, BR-FR-03_EXT-FR-FE-138, BR-FR-03_EXT-FR-FE-158,
                                   BR-FR-03_BT-134, BR-FR-03_BT-135
         BR-FR-04      : BR-FR-FORMATS (ExchangedDocument/TypeCode, InvoiceReferencedDocument/TypeCode)
                         asserts : BR-FR-04_BT-3, BR-FR-04_EXT-FR-FE-02, BR-FR-04_EXT-FR-FE-137
         BR-FR-05      : BR-FR-DOCUMENT (ExchangedDocument)
                         asserts : BR-FR-05_BT-22_PMT, BR-FR-05_BT-22_PMD, BR-FR-05_BT-22_AAB
         BR-FR-06      : BR-FR-DOCUMENT (ExchangedDocument)
                         asserts : BR-FR-06_BT-21_PMT, BR-FR-06_BT-21_PMD, BR-FR-06_BT-21_AAB, BR-FR-06_BT-21_TXD
         BR-FR-08      : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-08_BT-23
         BR-FR-09      : BR-FR-PARTIES (ApplicableHeaderTradeAgreement/SellerTradeParty,
                         ApplicableHeaderTradeAgreement/BuyerTradeParty,
                         ApplicableHeaderTradeSettlement/PayeeTradeParty,
                         ApplicableHeaderTradeAgreement/BuyerAgentTradeParty,
                         ApplicableHeaderTradeSettlement/PayerTradeParty,
                         ApplicableHeaderTradeAgreement/SalesAgentTradeParty,
                         ApplicableHeaderTradeSettlement/InvoiceeTradeParty,
                         ApplicableHeaderTradeSettlement/InvoicerTradeParty,
                         ApplicableHeaderTradeDelivery/ShipToTradeParty, SpecifiedLineTradeDelivery/ShipToTradeParty)
                         asserts : BR-FR-09_BT-29, BR-FR-09_BT-46, BR-FR-09_BT-60, BR-FR-09_EXT-FR-FE-06,
                                   BR-FR-09_EXT-FR-FE-46, BR-FR-09_EXT-FR-FE-69, BR-FR-09_EXT-FR-FE-92,
                                   BR-FR-09_EXT-FR-FE-115, BR-FR-09_BT-71, BR-FR-09_EXT-FR-FE-146
         BR-FR-10      : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-10_BT-30
         BR-FR-11      : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-11_BT-47
         BR-FR-12      : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-12_BT-49
         BR-FR-13      : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-13_BT-34
         BR-FR-15      : BR-FR-TVA (SpecifiedTradeAllowanceCharge/CategoryTradeTax,
                         ApplicableHeaderTradeSettlement/ApplicableTradeTax,
                         SpecifiedLineTradeSettlement/ApplicableTradeTax)
                         asserts : BR-FR-15_BT-95_BT-102, BR-FR-15_BT-118, BR-FR-15_BT-151
         BR-FR-16      : BR-FR-TVA (SpecifiedTradeAllowanceCharge/CategoryTradeTax,
                         ApplicableHeaderTradeSettlement/ApplicableTradeTax,
                         SpecifiedLineTradeSettlement/ApplicableTradeTax)
                         asserts : BR-FR-16_BT-96_BT-103, BR-FR-16_BT-119, BR-FR-16_BT-152
         BR-FR-17      : BR-FR-FORMATS (AdditionalReferencedDocument/Name)
                         asserts : BR-FR-17_BT-123
         BR-FR-18      : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-18_BT-123
         BR-FR-20      : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-20_BT-21, BR-FR-20_BAR-MISMATCH
         BR-FR-21      : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-21_BT-49
         BR-FR-22      : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-22_BT-34
         BR-FR-23      : BR-FR-PARTIES (URIUniversalCommunication/URIID)
                         asserts : BR-FR-23_BT-34, BR-FR-23_BT-49, BR-FR-23_EXT-FR-FE-12, BR-FR-23_EXT-FR-FE-29,
                                   BR-FR-23_EXT-FR-FE-52, BR-FR-23_EXT-FR-FE-75, BR-FR-23_EXT-FR-FE-98,
                                   BR-FR-23_EXT-FR-FE-121
         BR-FR-24      : BR-FR-PARTIES (SellerTradeParty/GlobalID, BuyerTradeParty/GlobalID)
                         asserts : BR-FR-24_BT-29, BR-FR-24_BT-46
         BR-FR-25      : BR-FR-PARTIES (URIUniversalCommunication/URIID)
                         asserts : BR-FR-25_BT-34, BR-FR-25_BT-49, BR-FR-25_EXT-FR-FE-12, BR-FR-25_EXT-FR-FE-29,
                                   BR-FR-25_EXT-FR-FE-52, BR-FR-25_EXT-FR-FE-75, BR-FR-25_EXT-FR-FE-98,
                                   BR-FR-25_EXT-FR-FE-121
         BR-FR-26      : BR-FR-PARTIES (SellerTradeParty/GlobalID, BuyerTradeParty/GlobalID)
                         asserts : BR-FR-26_BT-29, BR-FR-26_BT-46
         BR-FR-27      : BR-FR-LIGNES (SpecifiedTradeProduct/ApplicableProductCharacteristic,
                         ApplicableProductCharacteristic/Description, ApplicableProductCharacteristic/TypeCode)
                         asserts : BR-FR-27_BG-32, BR-FR-27_BT-160, BR-FR-27_EXT-FR-FE-159
         BR-FR-28      : BR-FR-LIGNES (SpecifiedTradeProduct/ApplicableProductCharacteristic)
                         asserts : BR-FR-28_BG-32
         BR-FR-29      : BR-FR-DOCUMENT (SupplyChainTradeTransaction/ApplicableHeaderTradeAgreement)
                         asserts : BR-FR-29_BT-18, BR-FR-29_AFL, BR-FR-29_AVV
         BR-FR-30      : BR-FR-LIGNES (SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem)
                         asserts : BR-FR-30_BT-128, BR-FR-30_AFL, BR-FR-30_AVV
         BR-FR-31      : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-31_BT-21, BR-FR-31_BT-22
         BR-FR-32      : BR-FR-PARTIES (SpecifiedLegalOrganization/ID, GlobalID)
                         asserts : BR-FR-32_LEGALID, BR-FR-32_GLOBALID
         BR-FR-BT-6    : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-BT-6_BT-5

       Règles de cohérence BR-FR-CO
         BR-FR-CO-03   : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-CO-03_BT-3
         BR-FR-CO-04   : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-CO-04_BT-25, BR-FR-CO-04_BT-26
         BR-FR-CO-05   : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-CO-05_BT-3
         BR-FR-CO-07   : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-CO-07_BT-9
         BR-FR-CO-08   : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-CO-08_BT-23
         BR-FR-CO-09   : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-CO-09_BT-23-1, BR-FR-CO-09_BT-23-2, BR-FR-CO-09_BT-23-3
         BR-FR-CO-10   : BR-FR-PARTIES (ApplicableHeaderTradeAgreement/SellerTradeParty,
                         ApplicableHeaderTradeAgreement/BuyerTradeParty,
                         ApplicableHeaderTradeSettlement/PayeeTradeParty,
                         ApplicableHeaderTradeAgreement/BuyerAgentTradeParty,
                         ApplicableHeaderTradeSettlement/PayerTradeParty,
                         ApplicableHeaderTradeAgreement/SalesAgentTradeParty,
                         ApplicableHeaderTradeSettlement/InvoiceeTradeParty,
                         ApplicableHeaderTradeSettlement/InvoicerTradeParty,
                         ApplicableHeaderTradeDelivery/ShipToTradeParty, SpecifiedLineTradeDelivery/ShipToTradeParty)
                         asserts : BR-FR-CO-10_BT-29-1, BR-FR-CO-10_BT-29-2, BR-FR-CO-10_BT-46-1, BR-FR-CO-10_BT-46-2,
                                   BR-FR-CO-10_BT-60-1, BR-FR-CO-10_BT-60-2, BR-FR-CO-10_EXT-FR-FE-06-1,
                                   BR-FR-CO-10_EXT-FR-FE-06-2, BR-FR-CO-10_EXT-FR-FE-46-1, BR-FR-CO-10_EXT-FR-FE-46-2,
                                   BR-FR-CO-10_EXT-FR-FE-69-1, BR-FR-CO-10_EXT-FR-FE-69-2, BR-FR-CO-10_EXT-FR-FE-92-1,
                                   BR-FR-CO-10_EXT-FR-FE-92-2, BR-FR-CO-10_EXT-FR-FE-115-1, BR-FR-CO-10_EXT-FR-FE-115-2,
                                   BR-FR-CO-10_BT-71-1, BR-FR-CO-10_BT-71-2, BR-FR-CO-10_EXT-FR-FE-146-1,
                                   BR-FR-CO-10_EXT-FR-FE-146-2
         BR-FR-CO-12   : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-CO-12_BT-5
         BR-FR-CO-13   : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-CO-13_BT-29-1
         BR-FR-CO-14   : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-CO-14_BT-29-1
         BR-FR-CO-15   : BR-FR-DOCUMENT (racine)
                         asserts : BR-FR-CO-15_BT-29-1
         BR-FR-CO-18   : BR-FR-TVA (CategoryTradeTax/ExemptionReasonCode)
                         asserts : BR-FR-CO-18-BT

       Règles de format BR-FR-DEC
         BR-FR-DEC-01  : BR-FR-FORMATS (SpecifiedTradeAllowanceCharge/ActualAmount,
                         SpecifiedTradeAllowanceCharge/BasisAmount,
                         SpecifiedTradeSettlementHeaderMonetarySummation/LineTotalAmount,
                         SpecifiedTradeSettlementHeaderMonetarySummation/AllowanceTotalAmount,
                         SpecifiedTradeSettlementHeaderMonetarySummation/ChargeTotalAmount,
                         SpecifiedTradeSettlementHeaderMonetarySummation/TaxBasisTotalAmount,
                         SpecifiedTradeSettlementHeaderMonetarySummation/TaxTotalAmount,
                         SpecifiedTradeSettlementHeaderMonetarySummation/GrandTotalAmount,
                         SpecifiedTradeSettlementHeaderMonetarySummation/TotalPrepaidAmount,
                         SpecifiedTradeSettlementHeaderMonetarySummation/RoundingAmount,
                         SpecifiedTradeSettlementHeaderMonetarySummation/DuePayableAmount,
                         ApplicableTradeTax/BasisAmount, ApplicableTradeTax/CalculatedAmount,
                         SpecifiedTradeSettlementLineMonetarySummation/LineTotalAmount, SpecifiedTradeSettlementLineMonetarySummation/TaxTotalAmount)
                         asserts : BR-FR-DEC-01_BT-92_BT-99, BR-FR-DEC-01_BT-93_BT-100, BR-FR-DEC-01_BT-106,
                                   BR-FR-DEC-01_BT-107, BR-FR-DEC-01_BT-108, BR-FR-DEC-01_BT-109,
                                   BR-FR-DEC-01_BT-110_BT-111, BR-FR-DEC-01_BT-112, BR-FR-DEC-01_BT-113,
                                   BR-FR-DEC-01_BT-114, BR-FR-DEC-01_BT-115, BR-FR-DEC-01_BT-116, BR-FR-DEC-01_BT-117,
                                   BR-FR-DEC-01_BT-131, BR-FR-DEC-01_EXT-FR-FE-181_182,
                                   BR-FR-DEC-01_BT-136_BT-141, BR-FR-DEC-01_BT-137_BT-142
         BR-FR-DEC-02  : BR-FR-FORMATS (SpecifiedLineTradeDelivery/BilledQuantity,
                         NetPriceProductTradePrice/BasisQuantity)
                         asserts : BR-FR-DEC-02_BT-129, BR-FR-DEC-02_BT-149
         BR-FR-DEC-03  : BR-FR-FORMATS (NetPriceProductTradePrice/ChargeAmount,
                         AppliedTradeAllowanceCharge/ActualAmount, GrossPriceProductTradePrice/ChargeAmount)
                         asserts : BR-FR-DEC-03_BT-146, BR-FR-DEC-03_BT-147, BR-FR-DEC-03_BT-148
         BR-FR-DEC-04  : BR-FR-TVA (CategoryTradeTax/RateApplicablePercent, ApplicableTradeTax/RateApplicablePercent)
                         asserts : BR-FR-DEC-04_BT-96_BT-103, BR-FR-DEC-04_BT-119, BR-FR-DEC-04_BT-152

       Règles multi-vendeur et bidirectionnelles BR-FR-MV / BR-FR-BD
         BR-FR-MV-01   : BR-FR-LIGNES (SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem)
                         asserts : BR-FR-MV-01_EXT-FR-FE-163
         BR-FR-MV-02   : BR-FR-DOCUMENT (SupplyChainTradeTransaction)
                         asserts : BR-FR-MV-02_EXT-FR-FE-163
         BR-FR-BD-02   : BR-FR-DOCUMENT (SupplyChainTradeTransaction)
                         asserts : BR-FR-BD-02_EXT-FR-FE-163, BR-FR-BD-02_GROUP-ROLES
         BR-FR-MV-03   : BR-FR-LIGNES (SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem)
                         asserts : BR-FR-MV-03_EXT-FR-FE-164, BR-FR-MV-03_EXT-FR-FE-167, BR-FR-MV-03_EXT-FR-FE-177,
                                   BR-FR-MV-03_EXT-FR-FE-181, BR-FR-MV-03_EXT-FR-FE-182, BR-FR-MV-03_BT-128_AFL,
                                   BR-FR-MV-03_BT-128_AVV
         BR-FR-MV-05   : BR-FR-LIGNES (SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem)
                         asserts : BR-FR-MV-05_BT-131, BR-FR-MV-05_EXT-FR-FE-BG-12
         BR-FR-MV-06   : BR-FR-LIGNES (SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem)
                         asserts : BR-FR-MV-06_EXT-FR-FE-167, BR-FR-MV-06_EXT-FR-FE-167-PARENT
         BR-FR-MV-07   : BR-FR-LIGNES (SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem)
                         asserts : BR-FR-MV-07_BT-128, BR-FR-MV-07_BT-128-PARENT
         BR-FR-MV-08   : BR-FR-LIGNES (SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem)
                         asserts : BR-FR-MV-08_EXT-FR-FE-178, BR-FR-MV-08_BT-128
         BR-FR-MV-09   : BR-FR-LIGNES (SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem)
                         asserts : BR-FR-MV-09_EXT-FR-FE-181
         BR-FR-MV-10   : BR-FR-LIGNES (SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem)
                         asserts : BR-FR-MV-10_EXT-FR-FE-184-FORMAT, BR-FR-MV-10_EXT-FR-FE-184
         BR-FR-MV-11   : BR-FR-DOCUMENT (SupplyChainTradeTransaction)
                         asserts : BR-FR-MV-11_BT-128
         BR-FR-MV-12   : BR-FR-DOCUMENT (SupplyChainTradeTransaction)
                         asserts : BR-FR-MV-12_BT-128
         BR-FR-MV-13   : BR-FR-FORMATS (ExchangedDocument/TypeCode)
                         asserts : BR-FR-MV-13_BT-3
         BR-FR-BD-13   : BR-FR-FORMATS (ExchangedDocument/TypeCode)
                         asserts : BR-FR-BD-13_BT-3
         BR-FR-MV-14   : BR-FR-LIGNES (SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem)
                         asserts : BR-FR-MV-14_EXT-FR-FE-136, BR-FR-MV-14_EXT-FR-FE-138
         BR-FR-BD-14   : BR-FR-LIGNES (SupplyChainTradeTransaction/IncludedSupplyChainTradeLineItem)
                         asserts : BR-FR-BD-14_EXT-FR-FE-136, BR-FR-BD-14_EXT-FR-FE-138
  FIN DE L'INDEX +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++ -->


  <!-- Règles de validation CII -->

  <!-- MODIF V1.5-OPT : regroupement de 23 anciens patterns (une rule par nœud : racine, ExchangedDocument, SupplyChainTradeTransaction, ApplicableHeaderTradeAgreement).
       Les filtres de contexte d'origine sont passés dans les tests (not(condition) or ...) : une seule rule peut s'exécuter par nœud dans un pattern.
       Avant d'ajouter une rule dans ce pattern, vérifier qu'aucune rule ne vise déjà le même nœud ; sinon, ajouter les asserts à la rule existante. -->
  <pattern id="BR-FR-DOCUMENT">
    <title>BR-FR — Règles de niveau document (racine, document, transaction, accord commercial)</title>

    <!-- Racine : BR-FR-BT-6, 08, 10, 11, 12, 13, 18, 20 / 31, 21 / 22, CO-03, CO-04, CO-05, CO-07, CO-08, CO-09, CO-12, CO-13 / 14 / 15 -->
    <rule context="rsm:CrossIndustryInvoice">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- MODIF V1.5-OPT : variables communes à BR-FR-12, BR-FR-13 et BR-FR-21 / 22 (mêmes expressions, définies une seule fois) -->
      <let name="buyerEndpoint" value="(rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerTradeParty/ram:URIUniversalCommunication/ram:URIID)[1]"/>
      <let name="sellerEndpoint" value="(rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTradeParty/ram:URIUniversalCommunication/ram:URIID)[1]"/>

      <!-- Variables de BR-FR-10 -->
      <let name="sirenNode" value="(rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTradeParty/ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1]"/>
      <let name="siren" value="normalize-space($sirenNode)"/>

      <!-- Variables de BR-FR-18 -->
      <let name="lisibleCount" value="count(rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:AdditionalReferencedDocument[ram:Name[normalize-space(.) = 'LISIBLE']])"/>

      <!-- Variables de BR-FR-20-31 -->
      <!-- Valeurs non vides de toutes les notes de code sujet BAR (BT-21 = BAR, valeur en BT-22) -->
      <let name="barValues" value="rsm:ExchangedDocument/ram:IncludedNote[normalize-space(ram:SubjectCode) = 'BAR']/ram:Content[normalize-space(.) != '']/normalize-space(.)"/>
      <let name="distinctBarValues" value="distinct-values($barValues)"/>
      <let name="invalidBarValues" value="$distinctBarValues[not(. = $barTreatmentCodes)]"/>

      <!-- Variables de BR-FR-CO-03 -->
      <let name="contractRef" value="normalize-space((rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:ContractReferencedDocument/ram:IssuerAssignedID)[1])"/>
      <let name="periodStart" value="normalize-space((rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:BillingSpecifiedPeriod/ram:StartDateTime/udt:DateTimeString)[1])"/>
      <let name="periodEnd" value="normalize-space((rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:BillingSpecifiedPeriod/ram:EndDateTime/udt:DateTimeString)[1])"/>

      <!-- Variables de BR-FR-CO-04 -->
      <let name="references" value="rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceReferencedDocument"/>

      <!-- Variables de BR-FR-CO-05 -->
      <!-- Référence antérieure complète au niveau en-tête -->
      <let name="hasHeaderRef" value="exists(rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceReferencedDocument
        [normalize-space(ram:IssuerAssignedID) != ''][normalize-space(ram:FormattedIssueDateTime/qdt:DateTimeString) != ''])"/>
      <!-- Lignes DETAIL ou sans sous-type (absent ou vide) -->
      <let name="detailLines" value="if ($needsPriorRef) then rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem
        [normalize-space(ram:AssociatedDocumentLineDocument/ram:LineStatusReasonCode) = ('', 'DETAIL')] else ()"/>
      <!-- Parmi elles, celles sans référence antérieure complète -->
      <let name="linesWithoutRef" value="$detailLines[not(ram:SpecifiedLineTradeSettlement/ram:InvoiceReferencedDocument
        [normalize-space(ram:IssuerAssignedID) != ''][normalize-space(ram:FormattedIssueDateTime/qdt:DateTimeString) != ''])]"/>

      <!-- Variables de BR-FR-CO-07 -->
      <let name="earlyDueDates" value="$dueDates[normalize-space(.) lt $issueDate]"/>

      <!-- Variables de BR-FR-CO-09 -->
      <let name="settlement" value="rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement"/>
      <let name="summation" value="($settlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation)[1]"/>
      <let name="paidNode" value="($summation/ram:TotalPrepaidAmount)[1]"/>
      <let name="totalNode" value="($summation/ram:GrandTotalAmount)[1]"/>
      <let name="roundingNode" value="($summation/ram:RoundingAmount)[1]"/>
      <let name="payableNode" value="($summation/ram:DuePayableAmount)[1]"/>
      <let name="paid" value="$paidNode[. castable as xs:decimal]/xs:decimal(.)"/>
      <let name="total" value="$totalNode[. castable as xs:decimal]/xs:decimal(.)"/>
      <!-- BT-114 absent = 0 ; présent mais invalide = vide (l'assert échoue) -->
      <let name="rounding" value="if (empty($roundingNode)) then xs:decimal(0) else $roundingNode[. castable as xs:decimal]/xs:decimal(.)"/>
      <let name="payable" value="$payableNode[. castable as xs:decimal]/xs:decimal(.)"/>

      <!-- Variables de BR-FR-CO-12 -->
      <let name="taxAmountEUR" value="rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:TaxTotalAmount[normalize-space(@currencyID) = 'EUR'][normalize-space(.) != '']"/>

      <!-- Variables de BR-FR-CO-13-14-15 -->
      <let name="taxRep" value="rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTaxRepresentativeTradeParty"/>
      <let name="taxRepVATNodes" value="$taxRep/ram:SpecifiedTaxRegistration/ram:ID[normalize-space(@schemeID) = 'VA']"/>
      <let name="taxRepVAT" value="normalize-space(($taxRepVATNodes[normalize-space(.) != ''])[1])"/>

      <!-- ===== BR-FR-BT-6 — La devise de comptabilisation (BT-6), si elle est présente, doit être différente de la devise de facture (BT-5) (ancien pattern BR-FR-BT-6) =====
           Historique : Règles de validation CII -->
      <assert test="$accCurrency = '' or $accCurrency != $invCurrency" flag="warning" id="BR-FR-BT-6_BT-5">
        [BR-FR-BT-6_BT-5] : La devise de comptabilisation de la TVA (BT-6) ne doit être renseignée que si elle est différente de la devise de facture (BT-5). Valeurs actuelles : BT-5 = "<value-of select="$invCurrency"/>", BT-6 = "<value-of select="$accCurrency"/>".
      </assert>

      <!-- ===== BR-FR-08 — Cadre de facturation (BT-23) obligatoire et autorisé (ancien pattern BR-FR-08) =====
           Historique : V1.4 Ajout de l'obligation de présence - V1.5 : variables globales ($cadreDeFacturation = premier BusinessProcessSpecifiedDocumentContextParameter/ram:ID normalisé, $cadreDeFacturationCodes), contexte racine (absence du bloc ExchangedDocumentContext détectée), message harmonisé (aligné sur l'UBL) -->
      <assert test="$cadreDeFacturation = $cadreDeFacturationCodes" flag="fatal" id="BR-FR-08_BT-23">
        [BR-FR-08_BT-23] : Le cadre de facturation (BT-23) est absent ou n'est pas autorisé. Valeurs acceptées : <value-of select="string-join($cadreDeFacturationCodes, ', ')"/>. Valeur actuelle : "<value-of select="if ($cadreDeFacturation = '') then 'absent' else $cadreDeFacturation"/>".
      </assert>

      <!-- ===== BR-FR-10 — SIREN du vendeur (BT-30, schéma 0002) obligatoire, non vide et composé de 9 chiffres (ancien pattern BR-FR-10) =====
           Historique : V1.5 : premier SIREN 0002 normalisé (plus d'erreur de type si plusieurs ID), schemeID normalisé, état précisé dans le message, message harmonisé -->
      <assert test="matches($siren, '^[0-9]{9}$')" flag="fatal" id="BR-FR-10_BT-30">
        [BR-FR-10_BT-30] : Le SIREN du vendeur (BT-30, schéma 0002) est obligatoire et doit être composé exactement de 9 chiffres. État actuel : <value-of select="if (empty($sirenNode)) then 'identifiant de schéma 0002 absent'
          else if ($siren = '') then 'identifiant de schéma 0002 présent mais vide'
          else concat('valeur invalide &quot;', $siren, '&quot;')"/>.
      </assert>

      <!-- ===== BR-FR-11 — SIREN obligatoire et valide si traitement BAR/B2B (BT-47) (ancien pattern BR-FR-11) =====
           Historique : V1.5 : variables globales ($barTreatment, $barSource, $buyerID), source du traitement BAR dans le message (aligné sur l'UBL)
           MODIF V1.5-OPT : contexte [$barTreatment = 'B2B'] déplacé dans le test -->
      <assert test="not($barTreatment = 'B2B')
        or (matches($buyerID, '^[0-9]{9}$'))" flag="fatal" id="BR-FR-11_BT-47">
        [BR-FR-11_BT-47] : Si le traitement est BAR/B2B (source : <value-of select="if ($barSource = 'NOTE') then 'note BAR' else if ($barSource = 'PARAMETER') then 'paramètre de validation' else 'aucune'"/>), le SIREN de l'acheteur (BT-47, schéma 0002) est obligatoire et doit être composé exactement de 9 chiffres. Valeur actuelle : "<value-of select="$buyerID"/>".
      </assert>

      <!-- ===== BR-FR-12 — Adresse électronique de l'acheteur (BT-49) obligatoire (ancien pattern BR-FR-12) =====
           Historique : V1.5 : premier URIID normalisé (plus d'erreur de type si l'élément est répété), valeur vide refusée, message harmonisé (aligné sur l'UBL)
           MODIF V1.5-OPT : variable $endpoint remplacée par la variable commune $buyerEndpoint (même expression) -->
      <assert test="normalize-space($buyerEndpoint) != ''" flag="fatal" id="BR-FR-12_BT-49">
        [BR-FR-12_BT-49] : L'adresse électronique de l'acheteur (BT-49) est obligatoire. État actuel : <value-of select="if (empty($buyerEndpoint)) then 'absente' else 'présente mais vide'"/>.
      </assert>

      <!-- ===== BR-FR-13 — Adresse électronique du vendeur (BT-34) obligatoire (ancien pattern BR-FR-13) =====
           Historique : V1.5 : premier URIID normalisé (plus d'erreur de type si l'élément est répété), valeur vide refusée, message harmonisé (aligné sur l'UBL)
           MODIF V1.5-OPT : variable $endpoint remplacée par la variable commune $sellerEndpoint (même expression) -->
      <assert test="normalize-space($sellerEndpoint) != ''" flag="fatal" id="BR-FR-13_BT-34">
        [BR-FR-13_BT-34] : L'adresse électronique du vendeur (BT-34) est obligatoire. État actuel : <value-of select="if (empty($sellerEndpoint)) then 'absente' else 'présente mais vide'"/>.
      </assert>

      <!-- ===== BR-FR-18 — Un seul document additionnel avec la description "LISIBLE" (BT-123) (ancien pattern BR-FR-18) =====
           Historique : V1.5 : description normalisée, message harmonisé (aligné sur l'UBL) -->
      <assert test="$lisibleCount le 1" flag="fatal" id="BR-FR-18_BT-123">
        [BR-FR-18_BT-123] : La facture ne doit contenir qu'un seul document additionnel dont la description (BT-123) est "LISIBLE" (<value-of select="$lisibleCount"/> trouvés). Supprimez les doublons ou corrigez les descriptions.
      </assert>

      <!-- ===== BR-FR-20 / BR-FR-31 — Traitement BAR : valeurs des notes, valeur du paramètre et cohérence entre les deux (ancien pattern BR-FR-20-31) =====
           Historique : V1.5 : fusion de BR-FR-20 et BR-FR-31 (même contexte, un seul parcours) ; notes BAR contrôlées par BR-FR-31, paramètre par BR-FR-20, divergence note / paramètre en warning -->
      <!-- BR-FR-31 : toutes les notes BAR portent la même valeur -->
      <assert test="count($distinctBarValues) le 1" flag="fatal" id="BR-FR-31_BT-21">
        [BR-FR-31_BT-21] : Les notes de code sujet « BAR » (BT-21) doivent toutes porter la même valeur de traitement (BT-22). Valeurs différentes trouvées : <value-of select="string-join($distinctBarValues, ', ')"/>.
      </assert>

      <!-- BR-FR-31 : chaque valeur de note BAR est dans la liste -->
      <assert test="empty($invalidBarValues)" flag="fatal" id="BR-FR-31_BT-22">
        [BR-FR-31_BT-22] : La valeur d'une note de code sujet « BAR » (BT-22) doit être l'une des suivantes : <value-of select="string-join($barTreatmentCodes, ', ')"/>. Valeur(s) non autorisée(s) : <value-of select="string-join($invalidBarValues, ', ')"/>.
      </assert>

      <!-- BR-FR-20 : le paramètre, s'il est fourni, est dans la liste (même si une note BAR est présente) -->
      <assert test="$barParamValue = '' or $barParamValue = $barTreatmentCodes" flag="fatal" id="BR-FR-20_BT-21">
        [BR-FR-20_BT-21] : Le paramètre de traitement fourni à la validation (bar) doit être l'une des valeurs suivantes : <value-of select="string-join($barTreatmentCodes, ', ')"/>. Valeur reçue : "<value-of select="$barParamValue"/>".
      </assert>

      <!-- BR-FR-20 : note et paramètre valides mais différents (la note est prioritaire) -->
      <assert test="not($barSource = 'NOTE'
        and $barParamValue = $barTreatmentCodes
        and count($distinctBarValues) = 1
        and $barNoteValue = $barTreatmentCodes)
        or $barParamValue = $barNoteValue"
        flag="warning" id="BR-FR-20_BAR-MISMATCH">
        [BR-FR-20_BAR-MISMATCH] : Le traitement indiqué par la note BAR de la facture (BT-22 : « <value-of select="$barNoteValue"/> ») diffère du paramètre de validation (« <value-of select="$barParamValue"/> »). La valeur de la note est retenue pour les contrôles (BR-FR-11, BR-FR-16, BR-FR-21/22).
      </assert>

      <!-- ===== BR-FR-21 / BR-FR-22 — Adresse électronique (BT-49 ou BT-34) commençant par le SIREN en cas de traitement BAR/B2B (ancien pattern BR-FR-21-22) =====
           Historique : V1.5 : Utilisation de la variable barTreatment et fusion de BR-FR-21 et BR-FR-22 (même contexte, variables globales)
           MODIF V1.5-OPT : contexte [$barTreatment = 'B2B'] déplacé dans les tests ; $buyerEndpoint et $sellerEndpoint définies en tête de rule -->
      <!-- BR-FR-21 : hors autofacture → BT-49 de l'acheteur -->
      <assert test="not($barTreatment = 'B2B')
        or ($isSelfBilled
        or ($buyerID != ''
        and starts-with(normalize-space($buyerEndpoint), $buyerID)
        and normalize-space($buyerEndpoint/@schemeID) = '0225'))"
        flag="fatal" id="BR-FR-21_BT-49">
        [BR-FR-21_BT-49] : Si le traitement est BAR/B2B et que le type de document (BT-3 : <value-of select="$typeCode"/>) n'est pas un type autofacturé (<value-of select="string-join($selfBilledTypeCodes, ', ')"/>), l'adresse électronique de l'acheteur (BT-49) doit commencer par son SIREN (BT-47) et son schéma (BT-49-1) doit être "0225". Valeurs actuelles : BT-49 = "<value-of select="normalize-space($buyerEndpoint)"/>", BT-49-1 = "<value-of select="normalize-space($buyerEndpoint/@schemeID)"/>", SIREN = "<value-of select="$buyerID"/>".
      </assert>

      <!-- BR-FR-22 : autofacture → BT-34 du vendeur -->
      <assert test="not($barTreatment = 'B2B')
        or (not($isSelfBilled)
        or ($sellerID != ''
        and starts-with(normalize-space($sellerEndpoint), $sellerID)
        and normalize-space($sellerEndpoint/@schemeID) = '0225'))"
        flag="fatal" id="BR-FR-22_BT-34">
        [BR-FR-22_BT-34] : Si le traitement est BAR/B2B et que le type de document (BT-3 : <value-of select="$typeCode"/>) est un type autofacturé (<value-of select="string-join($selfBilledTypeCodes, ', ')"/>), l'adresse électronique du vendeur (BT-34) doit commencer par son SIREN (BT-30) et son schéma (BT-34-1) doit être "0225". Valeurs actuelles : BT-34 = "<value-of select="normalize-space($sellerEndpoint)"/>", BT-34-1 = "<value-of select="normalize-space($sellerEndpoint/@schemeID)"/>", SIREN = "<value-of select="$sellerID"/>".
      </assert>

      <!-- ===== BR-FR-CO-03 — Présence obligatoire du contrat et de la période de facturation si type de facture = 262 (Avoir Remise Globale) (ancien pattern BR-FR-CO-03) =====
           Historique : V1.5 : condition dans le contexte ($typeCode), valeurs normalisées et premières occurrences (plus d'erreur de type), message harmonisé
           MODIF V1.5-OPT : contexte [$typeCode = '262'] déplacé dans le test -->
      <assert test="not($typeCode = '262')
        or ($contractRef != '' and $periodStart != '' and $periodEnd != '')" flag="fatal" id="BR-FR-CO-03_BT-3">
        [BR-FR-CO-03_BT-3] : Pour un avoir remise globale (BT-3 = 262), le numéro de contrat (BT-12) et la période de facturation (BT-73, BT-74) sont obligatoires. Valeurs actuelles : BT-12 = "<value-of select="$contractRef"/>", période = "<value-of select="$periodStart"/>" à "<value-of select="$periodEnd"/>".
      </assert>

      <!-- ===== BR-FR-CO-04 — Une seule référence à une facture antérieure, avec numéro et date, obligatoire pour les factures rectificatives (BT-3) (ancien pattern BR-FR-CO-04) =====
           Historique : V1.5 : Utilisation des variables globales et meilleur filtre du context
           MODIF V1.5-OPT : contexte [$isCorrective] déplacé dans les tests -->
      <!-- Une seule référence -->
      <assert test="not($isCorrective)
        or (count($references) = 1)" flag="fatal" id="BR-FR-CO-04_BT-25">
        [BR-FR-CO-04_BT-25] : Si le type de facture (BT-3 : <value-of select="$typeCode"/>) est une facture rectificative (<value-of select="string-join($correctiveTypeCodes, ', ')"/>), une et une seule référence à une facture antérieure (BG-3) doit être présente. Nombre trouvé : <value-of select="count($references)"/>.
      </assert>

      <!-- Cette référence a un numéro et une date -->
      <assert test="not($isCorrective)
        or (count($references) != 1
        or (normalize-space($references/ram:IssuerAssignedID) != ''
        and normalize-space($references/ram:FormattedIssueDateTime/qdt:DateTimeString) != ''))"
        flag="fatal" id="BR-FR-CO-04_BT-26">
        [BR-FR-CO-04_BT-26] : Pour une facture rectificative (BT-3 : <value-of select="$typeCode"/>), la référence à la facture antérieure doit comprendre son numéro (BT-25) et sa date (BT-26). Valeurs actuelles : BT-25 = "<value-of select="normalize-space($references/ram:IssuerAssignedID)"/>", BT-26 = "<value-of select="normalize-space($references/ram:FormattedIssueDateTime/qdt:DateTimeString)"/>".
      </assert>

      <!-- ===== BR-FR-CO-05 — Référence obligatoire à une facture antérieure pour les avoirs (BT-3) (ancien pattern BR-FR-CO-05) =====
           Historique : V1.4.0 - Corrected to exclude GROUP and INFORMATION lines - V1.5 : variables globales, condition dans le contexte, valeurs non vides exigées, sous-type normalisé (balise vide = DETAIL), lignes sans référence listées
           MODIF V1.5-OPT : contexte [$needsPriorRef] déplacé dans le test ; $detailLines calculée seulement pour un avoir (évite le parcours des lignes sinon) -->
      <assert test="not($needsPriorRef)
        or ($hasHeaderRef or empty($linesWithoutRef))" flag="fatal" id="BR-FR-CO-05_BT-3">
        [BR-FR-CO-05_BT-3] : Si le type de facture (BT-3 : <value-of select="$typeCode"/>) est un avoir (<value-of select="string-join($priorRefCreditNoteTypeCodes, ', ')"/>), alors soit une référence à une facture antérieure (BT-25) avec sa date (BT-26) doit être présente au niveau en-tête, soit chaque ligne DETAIL (BG-25) doit contenir une référence à une facture antérieure (EXT-FR-FE-136) avec sa date (EXT-FR-FE-138). Aucune référence en en-tête ; ligne(s) sans référence antérieure complète : <value-of select="string-join($linesWithoutRef/ram:AssociatedDocumentLineDocument/normalize-space(ram:LineID), ', ')"/>.
      </assert>

      <!-- ===== BR-FR-CO-07 — La date d'échéance (BT-9) doit être postérieure ou égale à la date de facture (BT-2), sauf acompte ou facture déjà payée (ancien pattern BR-FR-CO-07) =====
           Historique : fix04 : plusieurs PaymentTerms (EXTENDED) - V1.5 : variables globales ($issueDate, $dueDates), conditions dans le contexte, dates antérieures listées
           MODIF V1.5-OPT : contexte [not($typeCode = $prePaymentTypeCodes or $cadreDeFacturation = $paidCdfCodes)] déplacé dans le test -->
      <assert test="not(not($typeCode = $prePaymentTypeCodes or $cadreDeFacturation = $paidCdfCodes))
        or (empty($earlyDueDates))" flag="fatal" id="BR-FR-CO-07_BT-9">
        [BR-FR-CO-07_BT-9] : La date d'échéance (BT-9) doit être postérieure ou égale à la date de facture (BT-2 : <value-of select="$issueDate"/>), sauf si le type de document (BT-3) est un acompte (<value-of select="string-join($prePaymentTypeCodes, ', ')"/>) ou si le cadre de facturation (BT-23) est <value-of select="string-join($paidCdfCodes, ', ')"/>. Date(s) d'échéance antérieure(s) : <value-of select="string-join($earlyDueDates/normalize-space(.), ', ')"/>. Type : "<value-of select="$typeCode"/>", cadre : "<value-of select="$cadreDeFacturation"/>".
      </assert>

      <!-- ===== BR-FR-CO-08 — Incompatibilité entre cadre de facturation définitive après acompte (BT-23) et type acompte (BT-3) (ancien pattern BR-FR-CO-08) =====
           Historique : V1.5 : variables globales, condition dans le contexte
           MODIF V1.5-OPT : contexte [$cadreDeFacturation = $finalInvCdfCodes] déplacé dans le test -->
      <assert test="not($cadreDeFacturation = $finalInvCdfCodes)
        or (not($typeCode = $prePaymentTypeCodes))" flag="fatal" id="BR-FR-CO-08_BT-23">
        [BR-FR-CO-08_BT-23] : Si le cadre de facturation (BT-23) est <value-of select="string-join($finalInvCdfCodes, ', ')"/> (facture définitive après acompte), le type de document (BT-3) ne peut pas être une facture ou un avoir d'acompte (<value-of select="string-join($prePaymentTypeCodes, ', ')"/>). Valeurs actuelles : BT-23 = "<value-of select="$cadreDeFacturation"/>", BT-3 = "<value-of select="$typeCode"/>".
      </assert>

      <!-- ===== BR-FR-CO-09 — Montants et date d'échéance d'une facture déjà payée (BT-23 = B2, S2 ou M2) (ancien pattern BR-FR-CO-09) =====
           Historique : CYS3 / fix04 - V1.5 : variables globales, condition dans le contexte, montants castable, arrondi (BT-114)
           MODIF V1.5-OPT : contexte [$cadreDeFacturation = $paidCdfCodes] déplacé dans les tests -->
      <!-- BT-112 = BT-113 - BT-114 -->
      <assert test="not($cadreDeFacturation = $paidCdfCodes)
        or (exists($paid) and exists($total) and exists($rounding) and $total = $paid - $rounding)" flag="fatal" id="BR-FR-CO-09_BT-23-1">
        [BR-FR-CO-09_BT-23-1] : Si le cadre de facturation (BT-23 : <value-of select="$cadreDeFacturation"/>) est <value-of select="string-join($paidCdfCodes, ', ')"/> (facture déjà payée), le montant total TTC (BT-112) doit être égal au montant déjà payé (BT-113) diminué du montant d'arrondi (BT-114). Valeurs actuelles : BT-112 = "<value-of select="if (empty($totalNode)) then 'absent' else normalize-space($totalNode)"/>", BT-113 = "<value-of select="if (empty($paidNode)) then 'absent' else normalize-space($paidNode)"/>", BT-114 = "<value-of select="if (empty($roundingNode)) then '0 (absent)' else normalize-space($roundingNode)"/>"<value-of select="if (exists($paid) and exists($rounding)) then concat(', BT-113 - BT-114 = ', string($paid - $rounding)) else ''"/>.
      </assert>

      <!-- BT-115 = 0 -->
      <assert test="not($cadreDeFacturation = $paidCdfCodes)
        or (exists($payable) and $payable = 0)" flag="fatal" id="BR-FR-CO-09_BT-23-2">
        [BR-FR-CO-09_BT-23-2] : Si le cadre de facturation (BT-23 : <value-of select="$cadreDeFacturation"/>) est <value-of select="string-join($paidCdfCodes, ', ')"/>, le montant net à payer (BT-115) doit être égal à 0. Valeur actuelle : "<value-of select="if (empty($payableNode)) then 'absent' else normalize-space($payableNode)"/>".
      </assert>

      <!-- BT-9 présente -->
      <assert test="not($cadreDeFacturation = $paidCdfCodes)
        or (exists($dueDates))" flag="fatal" id="BR-FR-CO-09_BT-23-3">
        [BR-FR-CO-09_BT-23-3] : Si le cadre de facturation (BT-23 : <value-of select="$cadreDeFacturation"/>) est <value-of select="string-join($paidCdfCodes, ', ')"/>, la date d'échéance (BT-9) doit être renseignée et correspondre à la date de paiement.
      </assert>

      <!-- ===== BR-FR-CO-12 — Contrôle des devises et du montant de TVA en comptabilité si la facture n'est pas en EUR (ancien pattern BR-FR-CO-12) =====
           Historique : V1.5 : variables globales ($invCurrency, $accCurrency), condition dans le contexte, montant EUR non vide exigé (plus d'erreur de type), message harmonisé
           MODIF V1.5-OPT : contexte [not($invCurrency = ('', 'EUR'))] déplacé dans le test -->
      <assert test="not(not($invCurrency = ('', 'EUR')))
        or ($accCurrency = 'EUR' and exists($taxAmountEUR))" flag="fatal" id="BR-FR-CO-12_BT-5">
        [BR-FR-CO-12_BT-5] : Si la devise de facture (BT-5) est différente de EUR, la devise de comptabilisation (BT-6) doit être EUR et le montant de TVA en devise de comptabilisation (BT-111, currencyID EUR) doit être renseigné. Valeurs actuelles : BT-5 = "<value-of select="$invCurrency"/>", BT-6 = "<value-of select="$accCurrency"/>", BT-111 = "<value-of select="string-join($taxAmountEUR/normalize-space(.), ', ')"/>".
      </assert>

      <!-- ===== BR-FR-CO-13 / 14 / 15 — Assujetti unique : identifiant 0231, note TXD et représentant fiscal (ancien pattern BR-FR-CO-13-14-15) =====
           Historique : V1.5 : fusion de CO-13, CO-14 et CO-15 (même périmètre : assujetti unique), variables globales ; CO-15 : numéro de TVA du représentant fiscal (schéma VA) ; messages harmonisés (alignés sur l'UBL)
           MODIF V1.5-OPT : contexte [$hasAUID or $isAUMember] déplacé dans les tests -->
      <assert test="not($hasAUID or $isAUMember)
        or ($hasAUID)" flag="fatal" id="BR-FR-CO-13_BT-29-1">
        [BR-FR-CO-13_BT-29-1] : La note de code sujet TXD (BT-21) vaut "MEMBRE_ASSUJETTI_UNIQUE" : l'identifiant de l'assujetti unique doit être présent en BT-29 avec le schéma 0231 (BT-29-1).
      </assert>

      <assert test="not($hasAUID or $isAUMember)
        or ($isAUMember)" flag="fatal" id="BR-FR-CO-14_BT-29-1">
        [BR-FR-CO-14_BT-29-1] : Le vendeur a un identifiant avec le schéma 0231 (BT-29-1, membre d'un assujetti unique) : une note de code sujet TXD (BT-21) avec le texte "MEMBRE_ASSUJETTI_UNIQUE" (BT-22) doit être présente. Note TXD actuelle : <value-of select="if ($txdValue = '') then 'absente' else concat('&quot;', $txdValue, '&quot;')"/>.
      </assert>

      <assert test="not($hasAUID or $isAUMember)
        or ($taxRepVAT != '')" flag="fatal" id="BR-FR-CO-15_BT-29-1">
        [BR-FR-CO-15_BT-29-1] : Le vendeur est membre d'un assujetti unique : le représentant fiscal (BG-11) doit être présent avec le numéro de TVA de l'assujetti unique (BT-63). Situation actuelle : <value-of select="if (empty($taxRep)) then 'représentant fiscal (BG-11) absent' else if (empty($taxRepVATNodes)) then 'numéro de TVA (BT-63) absent' else 'numéro de TVA (BT-63) vide'"/>.
      </assert>
    </rule>

    <!-- ExchangedDocument : BR-FR-05, BR-FR-06 -->
    <rule context="rsm:CrossIndustryInvoice/rsm:ExchangedDocument">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-05 -->
      <let name="notes" value="ram:IncludedNote"/>

      <!-- ===== BR-FR-05 — Présence obligatoire des mentions légales dans les notes (BG-1) (ancien pattern BR-FR-05) ===== -->
      <assert test="exists($notes[normalize-space(ram:SubjectCode) = 'PMT'])" flag="fatal" id="BR-FR-05_BT-22_PMT">
        [BR-FR-05_BT-22_PMT] : La mention relative aux frais de recouvrement (code PMT) est absente. Elle est obligatoire dans les notes (BG-1).
      </assert>

      <assert test="exists($notes[normalize-space(ram:SubjectCode) = 'PMD'])" flag="fatal" id="BR-FR-05_BT-22_PMD">
        [BR-FR-05_BT-22_PMD] : La mention relative aux pénalités de retard (code PMD) est absente. Elle est obligatoire dans les notes (BG-1).
      </assert>

      <assert test="exists($notes[normalize-space(ram:SubjectCode) = 'AAB'])" flag="fatal" id="BR-FR-05_BT-22_AAB">
        [BR-FR-05_BT-22_AAB] : La mention relative à l’escompte ou à son absence (code AAB) est absente. Elle est obligatoire dans les notes (BG-1).
      </assert>

      <!-- ===== BR-FR-06 — Unicité des codes sujets dans les notes (BG-1) (ancien pattern BR-FR-06) =====
           MODIF V1.5-OPT : variable $notes reprise de BR-FR-05 (même expression) -->
      <!-- PMT -->
      <assert test="count($notes[normalize-space(ram:SubjectCode) = 'PMT']) le 1" flag="fatal" id="BR-FR-06_BT-21_PMT">
        [BR-FR-06_BT-21_PMT] : Le code sujet PMT (indemnité forfaitaire pour frais de recouvrement) ne doit apparaître qu'une seule fois dans les notes (BG-1).
      </assert>

      <!-- PMD -->
      <assert test="count($notes[normalize-space(ram:SubjectCode) = 'PMD']) le 1" flag="fatal" id="BR-FR-06_BT-21_PMD">
        [BR-FR-06_BT-21_PMD] : Le code sujet PMD (pénalités de retard) ne doit apparaître qu'une seule fois dans les notes (BG-1).
      </assert>

      <!-- AAB -->
      <assert test="count($notes[normalize-space(ram:SubjectCode) = 'AAB']) le 1" flag="fatal" id="BR-FR-06_BT-21_AAB">
        [BR-FR-06_BT-21_AAB] : Le code sujet AAB (mention d’escompte ou d’absence d’escompte) ne doit apparaître qu'une seule fois dans les notes (BG-1).
      </assert>

      <!-- TXD -->
      <assert test="count($notes[normalize-space(ram:SubjectCode) = 'TXD']) le 1" flag="fatal" id="BR-FR-06_BT-21_TXD">
        [BR-FR-06_BT-21_TXD] : Le code sujet TXD (mention de taxe) ne doit apparaître qu'une seule fois dans les notes (BG-1).
      </assert>
    </rule>

    <!-- SupplyChainTradeTransaction : BR-FR-MV-02, BR-FR-BD-02, BR-FR-MV-11 / 12 -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- MODIF V1.5-OPT : lignes GROUP sans parent, communes à BR-FR-BD-02 et BR-FR-MV-11 / 12, calculées seulement en S8, B8, M8, S9, B9, M9 -->
      <let name="topGroups" value="if ($isSpecialContract) then ram:IncludedSupplyChainTradeLineItem[normalize-space(ram:AssociatedDocumentLineDocument/ram:LineStatusReasonCode) = 'GROUP'
        and normalize-space(ram:AssociatedDocumentLineDocument/ram:ParentLineID) = ''] else ()"/>

      <!-- Variables de BR-FR-BD-02 -->
      <!-- Identifiant légal du vendeur de ligne (EXT-FR-FE-167) : un par ligne, valeurs vides exclues -->
      <let name="lineSellerIDs" value="(for $l in $topGroups return normalize-space(($l/ram:SpecifiedLineTradeAgreement/ram:ItemSellerTradeParty/ram:SpecifiedLegalOrganization/ram:ID)[1]))[. != '']"/>

      <!-- Variables de BR-FR-MV-11-12 -->
      <!-- Numéro AFL de chacune (premier AFL/130 non vide par ligne) -->
      <let name="topGroupAFL" value="for $l in $topGroups return normalize-space(($l/ram:SpecifiedLineTradeSettlement/ram:AdditionalReferencedDocument[normalize-space(ram:ReferenceTypeCode) = 'AFL' and normalize-space(ram:TypeCode) = '130']/ram:IssuerAssignedID[normalize-space(.) != ''])[1])"/>
      <!-- Numéros AFL en double -->
      <let name="duplicateAFL" value="for $v in distinct-values($topGroupAFL[. != '']) return $v[count(index-of($topGroupAFL, $v)) gt 1]"/>
      <!-- Lignes GROUP sans parent du vendeur principal -->
      <let name="sellerGroups" value="$topGroups[normalize-space((ram:SpecifiedLineTradeAgreement/ram:ItemSellerTradeParty/ram:SpecifiedLegalOrganization/ram:ID)[1]) = $sellerID]"/>

      <!-- ===== BR-FR-MV-02 — Vérification de la présence d'une ligne GROUP sans parent lorsque le cadre de facturation est S8, B8 ou M8 (ancien pattern BR-FR-MV-02) =====
           Historique : V1.5 : variables globales, condition dans le contexte, message harmonisé (aligné sur l'UBL)
           MODIF V1.5-OPT : contexte [$isSpecialContractMV] déplacé dans le test -->
      <assert test="not($isSpecialContractMV)
        or (exists(ram:IncludedSupplyChainTradeLineItem[normalize-space(ram:AssociatedDocumentLineDocument/ram:LineStatusReasonCode) = 'GROUP'
        and normalize-space(ram:AssociatedDocumentLineDocument/ram:ParentLineID) = '']))"
        flag="fatal"
        id="BR-FR-MV-02_EXT-FR-FE-163">
        [BR-FR-MV-02_EXT-FR-FE-163] : Lorsque le cadre de facturation (BT-23) est S8, B8 ou M8 (ici : <value-of select="$cadreDeFacturation"/>), la facture doit contenir au moins une ligne (BG-25) avec le sous-type de ligne (EXT-FR-FE-163) égal à "GROUP" et sans identifiant de ligne parent (EXT-FR-FE-162).
      </assert>

      <!-- ===== BR-FR-BD-02 — Lignes GROUP sans parent du vendeur et de l'acheteur lorsque le cadre de facturation est S9, B9 ou M9 (ancien pattern BR-FR-BD-02) =====
           Historique : V1.5 : variables globales ; un identifiant légal par ligne GROUP ; suppression des asserts BT-31 / BT-47 (doublons de GROUP-ROLES) ; aligné sur l'UBL
           MODIF V1.5-OPT : contexte [$isSpecialContractBD] déplacé dans les tests ; $topGroups définie en tête de rule -->
      <!-- Exactement deux lignes GROUP sans parent -->
      <assert test="not($isSpecialContractBD)
        or (count($topGroups) = 2)" flag="fatal" id="BR-FR-BD-02_EXT-FR-FE-163">
        [BR-FR-BD-02_EXT-FR-FE-163] : Lorsque le cadre de facturation (BT-23) est S9, B9 ou M9, la facture doit contenir exactement deux lignes (BG-25) de sous-type "GROUP" (EXT-FR-FE-163) sans identifiant de ligne parent (EXT-FR-FE-162). Nombre trouvé : <value-of select="count($topGroups)"/>.
      </assert>

      <!-- L'une porte l'identifiant du vendeur, l'autre celui de l'acheteur -->
      <assert test="not($isSpecialContractBD)
        or (count($topGroups) != 2
        or ($sellerID != '' and $buyerID != '' and $sellerID != $buyerID
        and count($lineSellerIDs) = 2
        and $sellerID = $lineSellerIDs
        and $buyerID = $lineSellerIDs))"
        flag="fatal" id="BR-FR-BD-02_GROUP-ROLES">
        [BR-FR-BD-02_GROUP-ROLES] : Lorsque le cadre de facturation (BT-23) est S9, B9 ou M9, les identifiants légaux des vendeurs de ligne (EXT-FR-FE-167) des deux lignes GROUP sans parent doivent être celui du VENDEUR (BT-30 : "<value-of select="$sellerID"/>") et celui de l'ACHETEUR (BT-47 : "<value-of select="$buyerID"/>"). Valeurs trouvées : <value-of select="string-join($lineSellerIDs, ', ')"/>.
      </assert>

      <!-- ===== BR-FR-MV-11 / 12 — Numéro de facture AFL des lignes GROUP sans parent : présence du BT-1 pour le vendeur principal et unicité (ancien pattern BR-FR-MV-11-12) =====
           Historique : V1.5 : Correction pour utiliser des variables globales + optimisation fusion de MV-11 et MV-12 (même périmètre : lignes GROUP sans parent)
           MODIF V1.5-OPT : contexte [$isSpecialContract] déplacé dans les tests ; $topGroups définie en tête de rule -->
      <!-- MV-11 : une ligne GROUP du vendeur principal porte l'AFL = BT-1 -->
      <assert test="not($isSpecialContract)
        or ($sellerID = '' or empty($sellerGroups)
        or exists($sellerGroups/ram:SpecifiedLineTradeSettlement/ram:AdditionalReferencedDocument[normalize-space(ram:ReferenceTypeCode) = 'AFL' and normalize-space(ram:TypeCode) = '130' and normalize-space(ram:IssuerAssignedID) = $invoiceID]))"
        flag="fatal" id="BR-FR-MV-11_BT-128">
        [BR-FR-MV-11_BT-128] : Lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9 et que le vendeur principal (BT-30 : "<value-of select="$sellerID"/>") dispose d'un groupe de lignes, au moins une de ses lignes GROUP sans parent (lignes <value-of select="string-join($sellerGroups/ram:AssociatedDocumentLineDocument/ram:LineID, ', ')"/>) doit avoir un numéro de facture à la ligne (BT-128, AFL) égal au numéro de facture (BT-1 : "<value-of select="$invoiceID"/>").
      </assert>

      <!-- MV-12 : unicité des AFL des lignes GROUP sans parent -->
      <assert test="not($isSpecialContract)
        or (empty($duplicateAFL))" flag="fatal" id="BR-FR-MV-12_BT-128">
        [BR-FR-MV-12_BT-128] : Lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9, les numéros de facture à la ligne (BT-128, AFL) des lignes GROUP sans parent doivent être uniques. Numéro(s) en double : <value-of select="string-join($duplicateAFL, ', ')"/>.
      </assert>
    </rule>

    <!-- ApplicableHeaderTradeAgreement : BR-FR-29 -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-29 -->
      <let name="objects" value="ram:AdditionalReferencedDocument[normalize-space(ram:TypeCode) = '130']"/>
      <let name="afl" value="$objects[normalize-space(ram:ReferenceTypeCode) = 'AFL']"/>
      <let name="avv" value="$objects[normalize-space(ram:ReferenceTypeCode) = 'AVV']"/>

      <!-- ===== BR-FR-29 — Identifiants d'objets facturés (BT-18) : AFL et AVV au plus une fois chacun, et non vides (ancien pattern BR-FR-29) =====
           Historique : V1.5 : objets facturés (TypeCode 130), schémas normalisés, contrôles de valeur absente ou vide intégrés, valeurs listées, messages harmonisés (alignés sur l'UBL) -->
      <!-- Au plus un AFL et un AVV -->
      <assert test="count($afl) le 1 and count($avv) le 1" flag="fatal" id="BR-FR-29_BT-18">
        [BR-FR-29_BT-18] : Parmi les identifiants d'objets facturés (BT-18), les schémas d'identification (BT-18-1) "AFL" et "AVV" ne doivent être présents qu'une seule fois chacun. Actuellement : AFL = <value-of select="count($afl)"/> occurrence(s) (<value-of select="string-join($afl/normalize-space(ram:IssuerAssignedID), ', ')"/>), AVV = <value-of select="count($avv)"/> occurrence(s) (<value-of select="string-join($avv/normalize-space(ram:IssuerAssignedID), ', ')"/>).
      </assert>

      <!-- AFL non vide (balise absente ou vide) -->
      <assert test="empty($afl[normalize-space(ram:IssuerAssignedID) = ''])" flag="fatal" id="BR-FR-29_AFL">
        [BR-FR-29_AFL] : L'identifiant d'objet facturé (BT-18) de schéma "AFL" ne doit pas être vide.
      </assert>

      <!-- AVV non vide (balise absente ou vide) -->
      <assert test="empty($avv[normalize-space(ram:IssuerAssignedID) = ''])" flag="fatal" id="BR-FR-29_AVV">
        [BR-FR-29_AVV] : L'identifiant d'objet facturé (BT-18) de schéma "AVV" ne doit pas être vide.
      </assert>
    </rule>
  </pattern>


  <!-- MODIF V1.5-OPT : regroupement de 8 anciens patterns. Les 7 patterns portant sur la ligne (BG-25) deviennent une seule rule,
       les filtres de contexte d'origine passent dans les tests ; les variables coûteuses ne sont calculées que si la règle s'applique.
       BR-FR-27 / 28 (attributs d'article) : rules reprises sans changement (nœuds différents). -->
  <pattern id="BR-FR-LIGNES">
    <title>BR-FR — Règles de niveau ligne (BG-25) et attributs d'article (BG-32)</title>

    <!-- Ligne (BG-25) : BR-FR-30, MV-01, MV-03, MV-05, MV-06 / 07 / 08, MV-09 / 10, MV-14 / BD-14 -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- MODIF V1.5-OPT : variables communes (n° de ligne et ligne GROUP sans parent), définies une seule fois -->
      <let name="lineID" value="normalize-space(ram:AssociatedDocumentLineDocument/ram:LineID)"/>
      <let name="grouplineID" value="$lineID"/>
      <let name="isTopGroup" value="normalize-space(ram:AssociatedDocumentLineDocument/ram:LineStatusReasonCode) = 'GROUP'
        and normalize-space(ram:AssociatedDocumentLineDocument/ram:ParentLineID) = ''"/>
      <let name="isSpecialTopGroup" value="$isSpecialContract and $isTopGroup"/>

      <!-- Variables de BR-FR-30 -->
      <let name="objects" value="ram:SpecifiedLineTradeSettlement/ram:AdditionalReferencedDocument[normalize-space(ram:TypeCode) = '130']"/>
      <let name="afl" value="$objects[normalize-space(ram:ReferenceTypeCode) = 'AFL']"/>
      <let name="avv" value="$objects[normalize-space(ram:ReferenceTypeCode) = 'AVV']"/>

      <!-- Variables de BR-FR-MV-03 -->
      <let name="lineSeller" value="ram:SpecifiedLineTradeAgreement/ram:ItemSellerTradeParty"/>
      <let name="taxTotals" value="ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeSettlementLineMonetarySummation/ram:TaxTotalAmount"/>
      <let name="docRefs130" value="ram:SpecifiedLineTradeSettlement/ram:AdditionalReferencedDocument[normalize-space(ram:TypeCode) = '130']"/>

      <!-- Variables de BR-FR-MV-05 -->
      <let name="groupAmountNode" value="(ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeSettlementLineMonetarySummation/ram:LineTotalAmount)[1]"/>
      <let name="groupAmount" value="$groupAmountNode[. castable as xs:decimal]/xs:decimal(.)"/>
      <!-- MODIF V1.5-OPT : lignes filles par la clé childLinesByParent au lieu d'un parcours de toutes les lignes -->
      <let name="sublines" value="if ($isSpecialTopGroup) then key('childLinesByParent', $grouplineID)
        [normalize-space(ram:AssociatedDocumentLineDocument/ram:LineStatusReasonCode) = ('DETAIL', 'GROUP')] else ()"/>
      <let name="subAmounts" value="$sublines/ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeSettlementLineMonetarySummation/ram:LineTotalAmount[. castable as xs:decimal]/xs:decimal(.)"/>
      <let name="sumsubline" value="sum($subAmounts)"/>
      <let name="numberline" value="count($sublines)"/>
      <let name="tolerance" value="$minorCurrencyUnit * max((1, $numberline))"/>
        <let name="gap" value="if (empty($groupAmount)) then () else round(abs($groupAmount - $sumsubline) div $minorCurrencyUnit) * $minorCurrencyUnit"/>

      <!-- Variables de BR-FR-MV-06-07-08 -->
      <!-- Variables communes -->
      <let name="parentlineID" value="normalize-space(ram:AssociatedDocumentLineDocument/ram:ParentLineID)"/>
      <let name="parentLine" value="if (not($isSpecialContract) or $parentlineID = '') then () else key('lineByID', $parentlineID)[1]"/>
      <let name="isDetail" value="normalize-space(ram:AssociatedDocumentLineDocument/ram:LineStatusReasonCode) = 'DETAIL'"/>
      <!-- Variables MV-06 : identifiant légal du vendeur de ligne -->
      <let name="lineSellerLegalID" value="normalize-space((ram:SpecifiedLineTradeAgreement/ram:ItemSellerTradeParty/ram:SpecifiedLegalOrganization/ram:ID)[1])"/>
      <let name="parentLineSellerLegalID" value="normalize-space(($parentLine/ram:SpecifiedLineTradeAgreement/ram:ItemSellerTradeParty/ram:SpecifiedLegalOrganization/ram:ID)[1])"/>
      <!-- Variables MV-07 et MV-08 : numéro de facture AFL -->
      <let name="numfact" value="normalize-space((ram:SpecifiedLineTradeSettlement/ram:AdditionalReferencedDocument[normalize-space(ram:ReferenceTypeCode) = 'AFL' and normalize-space(ram:TypeCode) = '130']/ram:IssuerAssignedID[normalize-space(.) != ''])[1])"/>
      <let name="numfactparent" value="normalize-space(($parentLine/ram:SpecifiedLineTradeSettlement/ram:AdditionalReferencedDocument[normalize-space(ram:ReferenceTypeCode) = 'AFL' and normalize-space(ram:TypeCode) = '130']/ram:IssuerAssignedID[normalize-space(.) != ''])[1])"/>
      <!-- Variable MV-08 : motif d'exonération de TVA de la ligne -->
      <let name="exemptionReason" value="normalize-space((ram:SpecifiedLineTradeSettlement/ram:ApplicableTradeTax/ram:ExemptionReason)[1])"/>

      <!-- Variables de BR-FR-MV-09-10 -->
      <!-- Variables communes -->
      <let name="summation" value="(ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeSettlementLineMonetarySummation)[1]"/>
      <let name="lineVAT" value="($summation/ram:TaxTotalAmount[normalize-space(@currencyID) = $invCurrency][. castable as xs:decimal])[1]/xs:decimal(.)"/>
      <!-- Variables MV-09 : ventilations TVA liées à la sous-facture -->
      <let name="vatBreakdowns" value="if (not($isSpecialTopGroup) or $numfact = '') then () else ../ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax[normalize-space(ram:TypeCode) = 'VAT'
        and starts-with(normalize-space(ram:ExemptionReason), concat('#', $numfact, '#'))]"/>
      <let name="sumvat" value="sum($vatBreakdowns/ram:CalculatedAmount[. castable as xs:decimal]/xs:decimal(.))"/>
      <let name="toleranceVAT" value="$minorCurrencyUnit * max((1, count($vatBreakdowns)))"/>
      <let name="gapVAT" value="if (empty($lineVAT)) then () else round(abs($lineVAT - $sumvat) div $minorCurrencyUnit) * $minorCurrencyUnit"/>
      <!-- Variables MV-10 : TTC = HT + TVA -->
      <let name="grandTotalNode" value="($summation/ram:GrandTotalAmount)[1]"/>
      <let name="grandTotal" value="$grandTotalNode[. castable as xs:decimal]/xs:decimal(.)"/>
      <let name="lineHT" value="($summation/ram:LineTotalAmount[. castable as xs:decimal])[1]/xs:decimal(.)"/>
      <!-- MODIF V1.5-OPT : même ensemble que $sublines de BR-FR-MV-05 (lignes filles DETAIL ou GROUP, clé childLinesByParent) -->
      <let name="nbligne" value="count($sublines)"/>
      <let name="toleranceTTC" value="$minorCurrencyUnit * max((1, $nbligne))"/>
      <let name="gapTTC" value="if (empty($grandTotal) or empty($lineHT) or empty($lineVAT)) then ()
        else round(abs($grandTotal - $lineHT - $lineVAT) div $minorCurrencyUnit) * $minorCurrencyUnit"/>

      <!-- Variables de BR-FR-MV-BD-14 -->
      <!-- Références à une facture antérieure : numéro renseigné -->
      <let name="refsWithID" value="ram:SpecifiedLineTradeSettlement/ram:InvoiceReferencedDocument[normalize-space(ram:IssuerAssignedID) != '']"/>
      <let name="refsWithoutDate" value="$refsWithID[normalize-space(ram:FormattedIssueDateTime/qdt:DateTimeString) = '']"/>
      <let name="hasID" value="exists($refsWithID)"/>

      <!-- ===== BR-FR-30 — Identifiants d'objets facturés à la ligne (BT-128) : AFL et AVV au plus une fois chacun par ligne, et non vides (ancien pattern BR-FR-30) =====
           Historique : V1.5 : correction XPath (ram:SpecifiedLineTradeSettlement/), objets facturés (TypeCode 130), schémas normalisés, contrôles de valeur absente ou vide intégrés, valeurs listées, n° de ligne, messages harmonisés (alignés sur l'UBL)
           MODIF V1.5-OPT : $lineID définie en tête de rule -->
      <!-- Au plus un AFL et un AVV par ligne -->
      <assert test="count($afl) le 1 and count($avv) le 1" flag="fatal" id="BR-FR-30_BT-128">
        [BR-FR-30_BT-128] : Ligne <value-of select="$lineID"/> : parmi les identifiants d'objets facturés à la ligne (BT-128), les schémas d'identification (BT-128-1) "AFL" et "AVV" ne doivent être présents qu'une seule fois chacun. Actuellement : AFL = <value-of select="count($afl)"/> occurrence(s) (<value-of select="string-join($afl/normalize-space(ram:IssuerAssignedID), ', ')"/>), AVV = <value-of select="count($avv)"/> occurrence(s) (<value-of select="string-join($avv/normalize-space(ram:IssuerAssignedID), ', ')"/>).
      </assert>

      <!-- AFL non vide (balise absente ou vide) -->
      <assert test="empty($afl[normalize-space(ram:IssuerAssignedID) = ''])" flag="fatal" id="BR-FR-30_AFL">
        [BR-FR-30_AFL] : Ligne <value-of select="$lineID"/> : l'identifiant d'objet facturé à la ligne (BT-128) de schéma "AFL" ne doit pas être vide.
      </assert>

      <!-- AVV non vide (balise absente ou vide) -->
      <assert test="empty($avv[normalize-space(ram:IssuerAssignedID) = ''])" flag="fatal" id="BR-FR-30_AVV">
        [BR-FR-30_AVV] : Ligne <value-of select="$lineID"/> : l'identifiant d'objet facturé à la ligne (BT-128) de schéma "AVV" ne doit pas être vide.
      </assert>

      <!-- ===== BR-FR-MV-01 — Sous-type de ligne (EXT-FR-FE-163) obligatoire lorsque le cadre de facturation est S8, B8, M8, S9, B9 ou M9 (ancien pattern BR-FR-MV-01) =====
           Historique : V1.5 : variables globales, condition dans le contexte, message harmonisé (aligné sur l'UBL)
           MODIF V1.5-OPT : contexte [$isSpecialContract] déplacé dans le test -->
      <assert test="not($isSpecialContract)
        or (normalize-space((ram:AssociatedDocumentLineDocument/ram:LineStatusReasonCode)[1]) != '')" flag="fatal" id="BR-FR-MV-01_EXT-FR-FE-163">
        [BR-FR-MV-01_EXT-FR-FE-163] : Lorsque le cadre de facturation (BT-23 : <value-of select="$cadreDeFacturation"/>) est S8, B8, M8, S9, B9 ou M9, chaque ligne (BG-25) doit contenir un sous-type de ligne (EXT-FR-FE-163). Ligne <value-of select="normalize-space((ram:AssociatedDocumentLineDocument/ram:LineID)[1])"/> : sous-type absent ou vide.
      </assert>

      <!-- ===== BR-FR-MV-03 — Vérification des données obligatoires pour les lignes GROUP sans parent lorsque le cadre de facturation est S8, B8, M8, S9, B9 ou M9 (ancien pattern BR-FR-MV-03) =====
           Historique : V1.5 : Correction pour utiliser des variables globales + optimisation
           MODIF V1.5-OPT : contexte [$isSpecialContract and ligne GROUP sans parent] déplacé dans les tests ($isSpecialTopGroup) -->
      <!-- EXT-FR-FE-164 : Nom du vendeur -->
      <assert test="not($isSpecialTopGroup)
        or (exists($lineSeller/ram:Name[normalize-space(.) != '']))" flag="fatal" id="BR-FR-MV-03_EXT-FR-FE-164">
        [BR-FR-MV-03_EXT-FR-FE-164] : Ligne <value-of select="$lineID"/> : lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9 et que la ligne est de type GROUP sans parent, le nom du vendeur de ligne (EXT-FR-FE-164) doit être renseigné.
      </assert>

      <!-- EXT-FR-FE-167 : ID légal du vendeur -->
      <assert test="not($isSpecialTopGroup)
        or (exists($lineSeller/ram:SpecifiedLegalOrganization/ram:ID[normalize-space(.) != '']))" flag="fatal" id="BR-FR-MV-03_EXT-FR-FE-167">
        [BR-FR-MV-03_EXT-FR-FE-167] : Ligne <value-of select="$lineID"/> : lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9 et que la ligne est de type GROUP sans parent, l'identifiant légal du vendeur de ligne (EXT-FR-FE-167) doit être renseigné.
      </assert>

      <!-- EXT-FR-FE-177 : Code pays du vendeur -->
      <assert test="not($isSpecialTopGroup)
        or (exists($lineSeller/ram:PostalTradeAddress/ram:CountryID[normalize-space(.) != '']))" flag="fatal" id="BR-FR-MV-03_EXT-FR-FE-177">
        [BR-FR-MV-03_EXT-FR-FE-177] : Ligne <value-of select="$lineID"/> : lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9 et que la ligne est de type GROUP sans parent, le code pays du vendeur de ligne (EXT-FR-FE-177) doit être renseigné.
      </assert>

      <!-- EXT-FR-FE-181 : Montant total de TVA en devise de facture -->
      <assert test="not($isSpecialTopGroup)
        or (exists($taxTotals[normalize-space(@currencyID) = $invCurrency][normalize-space(.) != '']))" flag="fatal" id="BR-FR-MV-03_EXT-FR-FE-181">
        [BR-FR-MV-03_EXT-FR-FE-181] : Ligne <value-of select="$lineID"/> : pour une ligne GROUP sans parent, le montant total de TVA (EXT-FR-FE-181) doit être renseigné en devise de facture (BT-5 : <value-of select="$invCurrency"/>).
      </assert>

      <!-- EXT-FR-FE-182 : Montant total de TVA en devise de comptabilisation, si BT-6 est renseigné et différent de BT-5 -->
      <assert test="not($isSpecialTopGroup)
        or ($accCurrency = '' or $accCurrency = $invCurrency
        or exists($taxTotals[normalize-space(@currencyID) = $accCurrency][normalize-space(.) != '']))" flag="fatal" id="BR-FR-MV-03_EXT-FR-FE-182">
        [BR-FR-MV-03_EXT-FR-FE-182] : Ligne <value-of select="$lineID"/> : pour une ligne GROUP sans parent, le montant total de TVA (EXT-FR-FE-182) doit être renseigné en devise de comptabilisation (BT-6 : <value-of select="$accCurrency"/>) lorsqu'elle est différente de la devise de facture (BT-5 : <value-of select="$invCurrency"/>).
      </assert>

      <!-- BT-128 : numéro de sous-facture AFL -->
      <assert test="not($isSpecialTopGroup)
        or (exists($docRefs130[normalize-space(ram:ReferenceTypeCode) = 'AFL']/ram:IssuerAssignedID[normalize-space(.) != '']))" flag="fatal" id="BR-FR-MV-03_BT-128_AFL">
        [BR-FR-MV-03_BT-128_AFL] : Ligne <value-of select="$lineID"/> : pour une ligne GROUP sans parent, une valeur d'objet facturé (BT-128, TypeCode 130) avec identifiant de schéma (BT-128-1) = AFL doit être présente (numéro de sous-facture).
      </assert>

      <!-- BT-128 : valeur AVV = un cadre de facturation hors familles 8 et 9 -->
      <assert test="not($isSpecialTopGroup)
        or (exists($docRefs130[normalize-space(ram:ReferenceTypeCode) = 'AVV']/ram:IssuerAssignedID[normalize-space(.) = $avvAllowedCodes]))" flag="fatal" id="BR-FR-MV-03_BT-128_AVV">
        [BR-FR-MV-03_BT-128_AVV] : Ligne <value-of select="$lineID"/> : pour une ligne GROUP sans parent, une valeur d'objet facturé (BT-128, TypeCode 130) avec identifiant de schéma (BT-128-1) = AVV doit être présente et contenir un cadre de facturation parmi : <value-of select="string-join($avvAllowedCodes, ', ')"/>. Valeur(s) AVV trouvée(s) : <value-of select="if (exists($docRefs130[normalize-space(ram:ReferenceTypeCode) = 'AVV'])) then string-join($docRefs130[normalize-space(ram:ReferenceTypeCode) = 'AVV']/normalize-space(ram:IssuerAssignedID), ', ') else 'aucune'"/>.
      </assert>

      <!-- ===== BR-FR-MV-05 — Présence du total HT (BT-131) des lignes GROUP sans parent et cohérence avec leurs lignes enfants lorsque le cadre de facturation est S8, B8, M8, S9, B9 ou M9 (ancien pattern BR-FR-MV-05) =====
           Historique : V1.5 : Correction pour utiliser des variables globales + optimisation
           MODIF V1.5-OPT : contexte déplacé dans les tests ($isSpecialTopGroup) ; $sublines calculée seulement pour une ligne GROUP sans parent en S8 à M9 (évite un parcours des lignes par ligne) -->
      <!-- BT-131 obligatoire et numérique sur la ligne GROUP sans parent -->
      <assert test="not($isSpecialTopGroup)
        or (exists($groupAmount))" flag="fatal" id="BR-FR-MV-05_BT-131">
        [BR-FR-MV-05_BT-131] : Ligne GROUP <value-of select="$grouplineID"/> : lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9, le total HT (BT-131) de la ligne GROUP sans parent doit être renseigné avec un montant valide. Valeur actuelle : "<value-of select="$groupAmountNode"/>".
      </assert>

      <!-- Cohérence avec la somme des lignes enfants directes -->
        <assert test="not($isSpecialTopGroup)
        or (empty($groupAmount) or $gap le $tolerance)" flag="fatal" id="BR-FR-MV-05_EXT-FR-FE-BG-12">
          [BR-FR-MV-05_EXT-FR-FE-BG-12] : Ligne GROUP <value-of select="$grouplineID"/> : total HT (BT-131) = <value-of select="$groupAmount"/>, somme des <value-of select="$numberline"/> ligne(s) enfant(s) DETAIL ou GROUP = <value-of select="$sumsubline"/>, écart arrondi = <value-of select="$gap"/>, tolérance = <value-of select="$tolerance"/>.
          Lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9, le total HT (BT-131) de la ligne GROUP doit être égal à la somme des totaux HT de ses lignes enfants DETAIL ou GROUP, avec une tolérance d'une unité monétaire minimale par ligne enfant (au moins une).
        </assert>

      <!-- ===== BR-FR-MV-06 / 07 / 08 — Cohérence de l'identifiant légal du vendeur et du numéro de facture AFL entre une ligne et sa ligne parent, et motif d'exonération de TVA préfixé par le numéro de sous-facture (ancien pattern BR-FR-MV-06-07-08) =====
           Historique : V1.5 : Correction pour utiliser des variables globales + optimisation - fusion de MV-06, MV-07 et MV-08 (même contexte, variables communes)
           MODIF V1.5-OPT : contexte [$isSpecialContract] déplacé dans les tests ; recherche de la ligne parent seulement en S8 à M9 -->
      <!-- MV-06 : présence de l'identifiant légal -->
      <assert test="not($isSpecialContract)
        or ($lineSellerLegalID != '')" flag="fatal" id="BR-FR-MV-06_EXT-FR-FE-167">
        [BR-FR-MV-06_EXT-FR-FE-167] : Ligne <value-of select="$lineID"/> : lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9, chaque ligne (BG-25) doit contenir un identifiant légal du vendeur de ligne (EXT-FR-FE-167).
      </assert>

      <!-- MV-06 : cohérence avec la ligne parent -->
      <assert test="not($isSpecialContract)
        or ($lineSellerLegalID = '' or empty($parentLine) or $lineSellerLegalID = $parentLineSellerLegalID)" flag="fatal" id="BR-FR-MV-06_EXT-FR-FE-167-PARENT">
        [BR-FR-MV-06_EXT-FR-FE-167-PARENT] : Ligne <value-of select="$lineID"/> : l'identifiant légal du vendeur de ligne ("<value-of select="$lineSellerLegalID"/>") doit être identique à celui de sa ligne parent <value-of select="$parentlineID"/> ("<value-of select="$parentLineSellerLegalID"/>").
      </assert>

      <!-- MV-07 : présence du numéro de facture AFL -->
      <assert test="not($isSpecialContract)
        or ($numfact != '')" flag="fatal" id="BR-FR-MV-07_BT-128">
        [BR-FR-MV-07_BT-128] : Ligne <value-of select="$lineID"/> : lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9, chaque ligne (BG-25) doit contenir un numéro de facture codifié AFL (BT-128 avec ReferenceTypeCode AFL et TypeCode 130).
      </assert>

      <!-- MV-07 : cohérence avec la ligne parent -->
      <assert test="not($isSpecialContract)
        or ($numfact = '' or empty($parentLine) or $numfact = $numfactparent)" flag="fatal" id="BR-FR-MV-07_BT-128-PARENT">
        [BR-FR-MV-07_BT-128-PARENT] : Ligne <value-of select="$lineID"/> : le numéro de facture AFL ("<value-of select="$numfact"/>") doit être identique à celui de sa ligne parent <value-of select="$parentlineID"/> ("<value-of select="$numfactparent"/>").
      </assert>

      <!-- MV-08 : présence du motif d'exonération sur les lignes DETAIL -->
      <assert test="not($isSpecialContract)
        or (not($isDetail) or $exemptionReason != '')" flag="fatal" id="BR-FR-MV-08_EXT-FR-FE-178">
        [BR-FR-MV-08_EXT-FR-FE-178] : Ligne <value-of select="$lineID"/> : lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9, chaque ligne DETAIL doit contenir un motif d'exonération de TVA en texte commençant par le numéro de sous-facture entre # (#numéro#).
      </assert>

      <!-- MV-08 : le motif commence par #numéro de sous-facture# -->
      <assert test="not($isSpecialContract)
        or (not($isDetail) or $exemptionReason = '' or $numfact = '' or starts-with($exemptionReason, concat('#', $numfact, '#')))" flag="fatal" id="BR-FR-MV-08_BT-128">
        [BR-FR-MV-08_BT-128] : Ligne <value-of select="$lineID"/> : le motif d'exonération de TVA ("<value-of select="$exemptionReason"/>") doit commencer par le numéro de sous-facture de la ligne entre # ("#<value-of select="$numfact"/>#").
      </assert>

      <!-- ===== BR-FR-MV-09 / BR-FR-MV-10 — Cohérence de la TVA d'une ligne GROUP sans parent avec les ventilations TVA liées, et du montant TTC avec HT + TVA (ancien pattern BR-FR-MV-09-10) =====
           Historique : V1.5 : fusion de MV-09 et MV-10 (même contexte, TVA de ligne commune), variables globales, montants castable, aligné sur l'UBL
           MODIF V1.5-OPT : contexte déplacé dans les tests ($isSpecialTopGroup) ; $numfact reprise de BR-FR-MV-06-07-08 (même expression) ; $vatBreakdowns et $nbligne calculées seulement si nécessaire -->
      <!-- MV-09 : TVA de la ligne = somme des ventilations TVA liées -->
      <assert test="not($isSpecialTopGroup)
        or ($numfact = '' or empty($lineVAT) or $gapVAT le $toleranceVAT)" flag="fatal" id="BR-FR-MV-09_EXT-FR-FE-181">
        [BR-FR-MV-09_EXT-FR-FE-181] : Ligne GROUP <value-of select="$grouplineID"/> (sous-facture <value-of select="$numfact"/>) : total TVA de la ligne = <value-of select="$lineVAT"/>, somme des <value-of select="count($vatBreakdowns)"/> ventilation(s) TVA liée(s) = <value-of select="$sumvat"/>, écart arrondi = <value-of select="$gapVAT"/>, tolérance = <value-of select="$toleranceVAT"/>.
        Lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9, le montant total de TVA de la ligne GROUP (EXT-FR-FE-181) doit être égal à la somme des montants de TVA (BT-117) des ventilations dont le motif d'exonération (BT-120) commence par le numéro de sous-facture de la ligne (BT-128, AFL) entre #, avec une tolérance d'une unité monétaire minimale par ventilation (au moins une).
      </assert>

      <!-- MV-10 : TTC, s'il est présent, doit être un montant valide -->
      <assert test="not($isSpecialTopGroup)
        or (empty($grandTotalNode) or exists($grandTotal))" flag="fatal" id="BR-FR-MV-10_EXT-FR-FE-184-FORMAT">
        [BR-FR-MV-10_EXT-FR-FE-184-FORMAT] : Ligne GROUP <value-of select="$grouplineID"/> : le montant total avec TVA (EXT-FR-FE-184) est présent mais n'est pas un montant valide. Valeur actuelle : "<value-of select="$grandTotalNode"/>".
      </assert>

      <!-- MV-10 : TTC = HT + TVA -->
      <assert test="not($isSpecialTopGroup)
        or (empty($gapTTC) or $gapTTC le $toleranceTTC)" flag="fatal" id="BR-FR-MV-10_EXT-FR-FE-184">
        [BR-FR-MV-10_EXT-FR-FE-184] : Ligne GROUP <value-of select="$grouplineID"/> : TTC (EXT-FR-FE-184) = <value-of select="$grandTotal"/>, HT (BT-131) = <value-of select="$lineHT"/>, TVA (EXT-FR-FE-181) = <value-of select="$lineVAT"/>, écart arrondi = <value-of select="$gapTTC"/>, tolérance = <value-of select="$toleranceTTC"/> (<value-of select="$nbligne"/> sous-ligne(s) DETAIL ou GROUP).
        Lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9, si le montant total avec TVA d'une ligne GROUP sans parent est présent, il doit être égal à la somme de son montant HT et de son montant de TVA en devise de facture, avec une tolérance d'une unité monétaire minimale par sous-ligne (au moins une).
      </assert>

      <!-- ===== BR-FR-MV-14 / BR-FR-BD-14 — Facture antérieure sur les lignes GROUP sans parent d'une facture rectificative ou d'un avoir multi-vendeur ou bidirectionnel (ancien pattern BR-FR-MV-BD-14) =====
           Historique : V1.5 : fusion de MV-14 et BD-14 ; date exigée sur chaque référence antérieure
           MODIF V1.5-OPT : contexte [($isMVCorrection or $isBDCorrection) and ligne GROUP sans parent] déplacé dans les tests -->
      <!-- MV-14 : S8, B8, M8 -->
      <assert test="not(($isMVCorrection or $isBDCorrection) and $isTopGroup)
        or (not($isMVCorrection) or $hasID)" flag="fatal" id="BR-FR-MV-14_EXT-FR-FE-136">
        [BR-FR-MV-14_EXT-FR-FE-136] : Ligne <value-of select="$lineID"/> : lorsque le cadre de facturation (BT-23) est S8, B8 ou M8, pour une facture rectificative ou un avoir (BT-3 : <value-of select="$typeCode"/>), chaque ligne GROUP sans parent doit comprendre l'identifiant de la facture antérieure (EXT-FR-FE-136).
      </assert>
      <assert test="not(($isMVCorrection or $isBDCorrection) and $isTopGroup)
        or (not($isMVCorrection) or not($hasID) or empty($refsWithoutDate))" flag="fatal" id="BR-FR-MV-14_EXT-FR-FE-138">
        [BR-FR-MV-14_EXT-FR-FE-138] : Ligne <value-of select="$lineID"/> : lorsque le cadre de facturation (BT-23) est S8, B8 ou M8, pour une facture rectificative ou un avoir (BT-3 : <value-of select="$typeCode"/>), chaque référence à une facture antérieure d'une ligne GROUP sans parent doit comprendre sa date (EXT-FR-FE-138). Facture(s) antérieure(s) sans date : <value-of select="string-join($refsWithoutDate/normalize-space(ram:IssuerAssignedID), ', ')"/>.
      </assert>

      <!-- BD-14 : S9, B9, M9 -->
      <assert test="not(($isMVCorrection or $isBDCorrection) and $isTopGroup)
        or (not($isBDCorrection) or $hasID)" flag="fatal" id="BR-FR-BD-14_EXT-FR-FE-136">
        [BR-FR-BD-14_EXT-FR-FE-136] : Ligne <value-of select="$lineID"/> : lorsque le cadre de facturation (BT-23) est S9, B9 ou M9, pour une facture rectificative ou un avoir (BT-3 : <value-of select="$typeCode"/>), chaque ligne GROUP sans parent doit comprendre l'identifiant de la facture antérieure (EXT-FR-FE-136).
      </assert>
      <assert test="not(($isMVCorrection or $isBDCorrection) and $isTopGroup)
        or (not($isBDCorrection) or not($hasID) or empty($refsWithoutDate))" flag="fatal" id="BR-FR-BD-14_EXT-FR-FE-138">
        [BR-FR-BD-14_EXT-FR-FE-138] : Ligne <value-of select="$lineID"/> : lorsque le cadre de facturation (BT-23) est S9, B9 ou M9, pour une facture rectificative ou un avoir (BT-3 : <value-of select="$typeCode"/>), chaque référence à une facture antérieure d'une ligne GROUP sans parent doit comprendre sa date (EXT-FR-FE-138). Facture(s) antérieure(s) sans date : <value-of select="string-join($refsWithoutDate/normalize-space(ram:IssuerAssignedID), ', ')"/>.
      </assert>
    </rule>

    <!-- BG-32 : attribut d'article -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedTradeProduct/ram:ApplicableProductCharacteristic">

      <let name="lineID" value="normalize-space(../../ram:AssociatedDocumentLineDocument/ram:LineID)"/>
      <let name="hasValue" value="exists(ram:Value)"/>
      <let name="hasMeasure" value="exists(ram:ValueMeasure)"/>
      <let name="hasUnit" value="exists(ram:ValueMeasure[normalize-space(@unitCode) != ''])"/>

      <!-- BR-FR-27 : nom (BT-160) ou code (EXT-FR-FE-159) présent -->
      <assert test="exists(ram:Description) or exists(ram:TypeCode)" flag="fatal" id="BR-FR-27_BG-32">
        [BR-FR-27_BG-32] : Ligne <value-of select="$lineID"/> : un attribut d'article (BG-32) doit contenir un nom (BT-160 : ram:Description) ou un code (EXT-FR-FE-159 : ram:TypeCode). Aucun des deux n'est présent.
      </assert>

      <!-- BR-FR-28 : une valeur texte ou une valeur avec unité de mesure, mais pas les deux -->
      <assert test="($hasValue and not($hasMeasure)) or (not($hasValue) and $hasUnit)" flag="fatal" id="BR-FR-28_BG-32">
        [BR-FR-28_BG-32] : Ligne <value-of select="$lineID"/> : un attribut d'article (BG-32) doit avoir soit une valeur (ram:Value), soit une valeur avec unité de mesure (ram:ValueMeasure et son unitCode), mais pas les deux. Situation actuelle : <value-of select="if ($hasValue and $hasMeasure) then 'les deux sont présentes' else if (not($hasValue) and not($hasMeasure)) then 'aucune valeur' else 'valeur avec unité de mesure sans unitCode'"/>. Valeur : "<value-of select="normalize-space((ram:Value)[1])"/>", valeur avec unité : "<value-of select="normalize-space((ram:ValueMeasure)[1])"/>", unité : "<value-of select="normalize-space((ram:ValueMeasure/@unitCode)[1])"/>".
      </assert>
    </rule>

    <!-- BT-160 : nom de l'attribut non vide -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedTradeProduct/ram:ApplicableProductCharacteristic/ram:Description">

      <assert test="normalize-space(.) != ''" flag="fatal" id="BR-FR-27_BT-160">
        [BR-FR-27_BT-160] : Ligne <value-of select="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/> : le nom de l'attribut d'article (BT-160) ne doit pas être vide. Renseignez un nom ou utilisez un code (EXT-FR-FE-159) à la place.
      </assert>
    </rule>

    <!-- EXT-FR-FE-159 : code de l'attribut non vide -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedTradeProduct/ram:ApplicableProductCharacteristic/ram:TypeCode">

      <assert test="normalize-space(.) != ''" flag="fatal" id="BR-FR-27_EXT-FR-FE-159">
        [BR-FR-27_EXT-FR-FE-159] : Ligne <value-of select="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/> : le code de l'attribut d'article (EXT-FR-FE-159) ne doit pas être vide. Renseignez un code ou utilisez un nom (BT-160) à la place.
      </assert>
    </rule>
  </pattern>


  <!-- MODIF V1.5-OPT : regroupement de BR-FR-09, BR-FR-CO-10, BR-FR-23, BR-FR-25, BR-FR-24-26 et BR-FR-32.
       BR-FR-09 et BR-FR-CO-10 portent sur les mêmes 10 parties : une rule par partie avec les deux séries d'asserts.
       BR-FR-23 et BR-FR-25 portent sur le même URIID quand le schéma est 0225 : une rule par adresse, filtre 0225 passé dans le test BR-FR-23.
       BR-FR-24-26 (GlobalID 0224) et BR-FR-32 (GlobalID 0002 / 0231, ID légal 0002) : contextes disjoints, rules reprises sans changement. -->
  <pattern id="BR-FR-PARTIES">
    <title>BR-FR — Parties : SIRET / SIREN, schémas des identifiants globaux, adresses électroniques, codes de routage, SIREN</title>

    <!-- BT-29 : vendeur (SIREN obligatoire par BR-FR-10, pas de repli) - CYS2 : premier SIRET uniquement -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTradeParty">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-09 -->
      <let name="siretNode" value="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <let name="siret" value="normalize-space($siretNode)"/>
      <let name="siren" value="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>

      <!-- Variables de BR-FR-CO-10 -->
      <let name="schemes" value="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <let name="duplicates" value="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>

      <!-- ===== BR-FR-09 — Cohérence entre SIRET (identifiant global de schéma 0009) et SIREN (identifiant légal de schéma 0002) (ancien pattern BR-FR-09) =====
           Historique : V1.5 : premier SIRET / SIREN normalisés (plus d'erreur de type si plusieurs GlobalID 0009 ou ID 0002), schemeID normalisé, n° de ligne pour EXT-FR-FE-146, messages harmonisés (alignés sur l'UBL) -->
      <assert test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)" flag="fatal" id="BR-FR-09_BT-29">
        [BR-FR-09_BT-29] : Le SIRET du vendeur (BT-29, schéma 0009) doit comporter 14 chiffres et commencer par son SIREN (BT-30). SIRET : "<value-of select="$siret"/>", SIREN : "<value-of select="$siren"/>".
      </assert>

      <!-- ===== BR-FR-CO-10 — Présence et unicité du schéma des identifiants globaux (BT-29 et équivalents) (ancien pattern BR-FR-CO-10) =====
           Historique : CYS2 Revue du code pour l'unicité des schemeID - V1.5 : schemeID vide refusé, schemeID normalisés, schémas en double listés (exists(index-of(...)[2])), messages harmonisés (aligné sur l'UBL) -->
      <assert test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])" flag="fatal" id="BR-FR-CO-10_BT-29-1">
        [BR-FR-CO-10_BT-29-1] : Chaque identifiant global du vendeur (BT-29) doit avoir un schéma (BT-29-1) renseigné.
      </assert>
      <assert test="empty($duplicates)" flag="fatal" id="BR-FR-CO-10_BT-29-2">
        [BR-FR-CO-10_BT-29-2] : Chaque schéma (BT-29-1) ne peut apparaître qu'une seule fois parmi les identifiants globaux du vendeur (BT-29). Schéma(s) en double : <value-of select="string-join($duplicates, ', ')"/>.
      </assert>
    </rule>

    <!-- BT-46 : acheteur (pas de repli) -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerTradeParty">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-09 -->
      <let name="siretNode" value="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <let name="siret" value="normalize-space($siretNode)"/>
      <let name="siren" value="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>

      <!-- Variables de BR-FR-CO-10 -->
      <let name="schemes" value="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <let name="duplicates" value="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>

      <!-- ===== BR-FR-09 — Cohérence entre SIRET (identifiant global de schéma 0009) et SIREN (identifiant légal de schéma 0002) (ancien pattern BR-FR-09) =====
           Historique : V1.5 : premier SIRET / SIREN normalisés (plus d'erreur de type si plusieurs GlobalID 0009 ou ID 0002), schemeID normalisé, n° de ligne pour EXT-FR-FE-146, messages harmonisés (alignés sur l'UBL) -->
      <assert test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)" flag="fatal" id="BR-FR-09_BT-46">
        [BR-FR-09_BT-46] : Le SIRET de l'acheteur (BT-46, schéma 0009) doit comporter 14 chiffres et commencer par son SIREN (BT-47). SIRET : "<value-of select="$siret"/>", SIREN : "<value-of select="$siren"/>".
      </assert>

      <!-- ===== BR-FR-CO-10 — Présence et unicité du schéma des identifiants globaux (BT-29 et équivalents) (ancien pattern BR-FR-CO-10) =====
           Historique : CYS2 Revue du code pour l'unicité des schemeID - V1.5 : schemeID vide refusé, schemeID normalisés, schémas en double listés (exists(index-of(...)[2])), messages harmonisés (aligné sur l'UBL) -->
      <assert test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])" flag="fatal" id="BR-FR-CO-10_BT-46-1">
        [BR-FR-CO-10_BT-46-1] : Chaque identifiant global de l'acheteur (BT-46) doit avoir un schéma (BT-46-1) renseigné.
      </assert>
      <assert test="empty($duplicates)" flag="fatal" id="BR-FR-CO-10_BT-46-2">
        [BR-FR-CO-10_BT-46-2] : Chaque schéma (BT-46-1) ne peut apparaître qu'une seule fois parmi les identifiants globaux de l'acheteur (BT-46). Schéma(s) en double : <value-of select="string-join($duplicates, ', ')"/>.
      </assert>
    </rule>

    <!-- BT-60 : bénéficiaire (SIREN facultatif : repli sur les 9 premiers chiffres du SIRET) -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:PayeeTradeParty">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-09 -->
      <let name="siretNode" value="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <let name="siret" value="normalize-space($siretNode)"/>
      <let name="partySiren" value="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>
      <let name="siren" value="if ($partySiren != '') then $partySiren else substring($siret, 1, 9)"/>

      <!-- Variables de BR-FR-CO-10 -->
      <let name="schemes" value="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <let name="duplicates" value="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>

      <!-- ===== BR-FR-09 — Cohérence entre SIRET (identifiant global de schéma 0009) et SIREN (identifiant légal de schéma 0002) (ancien pattern BR-FR-09) =====
           Historique : V1.5 : premier SIRET / SIREN normalisés (plus d'erreur de type si plusieurs GlobalID 0009 ou ID 0002), schemeID normalisé, n° de ligne pour EXT-FR-FE-146, messages harmonisés (alignés sur l'UBL) -->
      <assert test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)" flag="fatal" id="BR-FR-09_BT-60">
        [BR-FR-09_BT-60] : Le SIRET du bénéficiaire (BT-60, schéma 0009) doit comporter 14 chiffres<value-of select="if ($partySiren != '') then ' et commencer par son SIREN (BT-61)' else ''"/>. SIRET : "<value-of select="$siret"/>", SIREN : "<value-of select="if ($partySiren != '') then $partySiren else 'absent'"/>".
      </assert>

      <!-- ===== BR-FR-CO-10 — Présence et unicité du schéma des identifiants globaux (BT-29 et équivalents) (ancien pattern BR-FR-CO-10) =====
           Historique : CYS2 Revue du code pour l'unicité des schemeID - V1.5 : schemeID vide refusé, schemeID normalisés, schémas en double listés (exists(index-of(...)[2])), messages harmonisés (aligné sur l'UBL) -->
      <assert test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])" flag="fatal" id="BR-FR-CO-10_BT-60-1">
        [BR-FR-CO-10_BT-60-1] : Chaque identifiant global du bénéficiaire (BT-60) doit avoir un schéma (BT-60-1) renseigné.
      </assert>
      <assert test="empty($duplicates)" flag="fatal" id="BR-FR-CO-10_BT-60-2">
        [BR-FR-CO-10_BT-60-2] : Chaque schéma (BT-60-1) ne peut apparaître qu'une seule fois parmi les identifiants globaux du bénéficiaire (BT-60). Schéma(s) en double : <value-of select="string-join($duplicates, ', ')"/>.
      </assert>
    </rule>

    <!-- EXT-FR-FE-06 : agent de l'acheteur -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerAgentTradeParty">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-09 -->
      <let name="siretNode" value="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <let name="siret" value="normalize-space($siretNode)"/>
      <let name="partySiren" value="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>
      <let name="siren" value="if ($partySiren != '') then $partySiren else substring($siret, 1, 9)"/>

      <!-- Variables de BR-FR-CO-10 -->
      <let name="schemes" value="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <let name="duplicates" value="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>

      <!-- ===== BR-FR-09 — Cohérence entre SIRET (identifiant global de schéma 0009) et SIREN (identifiant légal de schéma 0002) (ancien pattern BR-FR-09) =====
           Historique : V1.5 : premier SIRET / SIREN normalisés (plus d'erreur de type si plusieurs GlobalID 0009 ou ID 0002), schemeID normalisé, n° de ligne pour EXT-FR-FE-146, messages harmonisés (alignés sur l'UBL) -->
      <assert test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)" flag="fatal" id="BR-FR-09_EXT-FR-FE-06">
        [BR-FR-09_EXT-FR-FE-06] : Le SIRET de l'agent de l'acheteur (EXT-FR-FE-06, schéma 0009) doit comporter 14 chiffres<value-of select="if ($partySiren != '') then ' et commencer par son SIREN' else ''"/>. SIRET : "<value-of select="$siret"/>", SIREN : "<value-of select="if ($partySiren != '') then $partySiren else 'absent'"/>".
      </assert>

      <!-- ===== BR-FR-CO-10 — Présence et unicité du schéma des identifiants globaux (BT-29 et équivalents) (ancien pattern BR-FR-CO-10) =====
           Historique : CYS2 Revue du code pour l'unicité des schemeID - V1.5 : schemeID vide refusé, schemeID normalisés, schémas en double listés (exists(index-of(...)[2])), messages harmonisés (aligné sur l'UBL) -->
      <assert test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])" flag="fatal" id="BR-FR-CO-10_EXT-FR-FE-06-1">
        [BR-FR-CO-10_EXT-FR-FE-06-1] : Chaque identifiant global de l'agent de l'acheteur (EXT-FR-FE-06) doit avoir un schéma (EXT-FR-FE-07) renseigné.
      </assert>
      <assert test="empty($duplicates)" flag="fatal" id="BR-FR-CO-10_EXT-FR-FE-06-2">
        [BR-FR-CO-10_EXT-FR-FE-06-2] : Chaque schéma (EXT-FR-FE-07) ne peut apparaître qu'une seule fois parmi les identifiants globaux de l'agent de l'acheteur (EXT-FR-FE-06). Schéma(s) en double : <value-of select="string-join($duplicates, ', ')"/>.
      </assert>
    </rule>

    <!-- EXT-FR-FE-46 : payeur -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:PayerTradeParty">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-09 -->
      <let name="siretNode" value="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <let name="siret" value="normalize-space($siretNode)"/>
      <let name="partySiren" value="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>
      <let name="siren" value="if ($partySiren != '') then $partySiren else substring($siret, 1, 9)"/>

      <!-- Variables de BR-FR-CO-10 -->
      <let name="schemes" value="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <let name="duplicates" value="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>

      <!-- ===== BR-FR-09 — Cohérence entre SIRET (identifiant global de schéma 0009) et SIREN (identifiant légal de schéma 0002) (ancien pattern BR-FR-09) =====
           Historique : V1.5 : premier SIRET / SIREN normalisés (plus d'erreur de type si plusieurs GlobalID 0009 ou ID 0002), schemeID normalisé, n° de ligne pour EXT-FR-FE-146, messages harmonisés (alignés sur l'UBL) -->
      <assert test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)" flag="fatal" id="BR-FR-09_EXT-FR-FE-46">
        [BR-FR-09_EXT-FR-FE-46] : Le SIRET du payeur (EXT-FR-FE-46, schéma 0009) doit comporter 14 chiffres<value-of select="if ($partySiren != '') then ' et commencer par son SIREN' else ''"/>. SIRET : "<value-of select="$siret"/>", SIREN : "<value-of select="if ($partySiren != '') then $partySiren else 'absent'"/>".
      </assert>

      <!-- ===== BR-FR-CO-10 — Présence et unicité du schéma des identifiants globaux (BT-29 et équivalents) (ancien pattern BR-FR-CO-10) =====
           Historique : CYS2 Revue du code pour l'unicité des schemeID - V1.5 : schemeID vide refusé, schemeID normalisés, schémas en double listés (exists(index-of(...)[2])), messages harmonisés (aligné sur l'UBL) -->
      <assert test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])" flag="fatal" id="BR-FR-CO-10_EXT-FR-FE-46-1">
        [BR-FR-CO-10_EXT-FR-FE-46-1] : Chaque identifiant global du payeur (EXT-FR-FE-46) doit avoir un schéma (EXT-FR-FE-47) renseigné.
      </assert>
      <assert test="empty($duplicates)" flag="fatal" id="BR-FR-CO-10_EXT-FR-FE-46-2">
        [BR-FR-CO-10_EXT-FR-FE-46-2] : Chaque schéma (EXT-FR-FE-47) ne peut apparaître qu'une seule fois parmi les identifiants globaux du payeur (EXT-FR-FE-46). Schéma(s) en double : <value-of select="string-join($duplicates, ', ')"/>.
      </assert>
    </rule>

    <!-- EXT-FR-FE-69 : agent du vendeur -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SalesAgentTradeParty">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-09 -->
      <let name="siretNode" value="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <let name="siret" value="normalize-space($siretNode)"/>
      <let name="partySiren" value="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>
      <let name="siren" value="if ($partySiren != '') then $partySiren else substring($siret, 1, 9)"/>

      <!-- Variables de BR-FR-CO-10 -->
      <let name="schemes" value="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <let name="duplicates" value="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>

      <!-- ===== BR-FR-09 — Cohérence entre SIRET (identifiant global de schéma 0009) et SIREN (identifiant légal de schéma 0002) (ancien pattern BR-FR-09) =====
           Historique : V1.5 : premier SIRET / SIREN normalisés (plus d'erreur de type si plusieurs GlobalID 0009 ou ID 0002), schemeID normalisé, n° de ligne pour EXT-FR-FE-146, messages harmonisés (alignés sur l'UBL) -->
      <assert test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)" flag="fatal" id="BR-FR-09_EXT-FR-FE-69">
        [BR-FR-09_EXT-FR-FE-69] : Le SIRET de l'agent du vendeur (EXT-FR-FE-69, schéma 0009) doit comporter 14 chiffres<value-of select="if ($partySiren != '') then ' et commencer par son SIREN' else ''"/>. SIRET : "<value-of select="$siret"/>", SIREN : "<value-of select="if ($partySiren != '') then $partySiren else 'absent'"/>".
      </assert>

      <!-- ===== BR-FR-CO-10 — Présence et unicité du schéma des identifiants globaux (BT-29 et équivalents) (ancien pattern BR-FR-CO-10) =====
           Historique : CYS2 Revue du code pour l'unicité des schemeID - V1.5 : schemeID vide refusé, schemeID normalisés, schémas en double listés (exists(index-of(...)[2])), messages harmonisés (aligné sur l'UBL) -->
      <assert test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])" flag="fatal" id="BR-FR-CO-10_EXT-FR-FE-69-1">
        [BR-FR-CO-10_EXT-FR-FE-69-1] : Chaque identifiant global de l'agent du vendeur (EXT-FR-FE-69) doit avoir un schéma (EXT-FR-FE-70) renseigné.
      </assert>
      <assert test="empty($duplicates)" flag="fatal" id="BR-FR-CO-10_EXT-FR-FE-69-2">
        [BR-FR-CO-10_EXT-FR-FE-69-2] : Chaque schéma (EXT-FR-FE-70) ne peut apparaître qu'une seule fois parmi les identifiants globaux de l'agent du vendeur (EXT-FR-FE-69). Schéma(s) en double : <value-of select="string-join($duplicates, ', ')"/>.
      </assert>
    </rule>

    <!-- EXT-FR-FE-92 : facturé à -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceeTradeParty">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-09 -->
      <let name="siretNode" value="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <let name="siret" value="normalize-space($siretNode)"/>
      <let name="partySiren" value="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>
      <let name="siren" value="if ($partySiren != '') then $partySiren else substring($siret, 1, 9)"/>

      <!-- Variables de BR-FR-CO-10 -->
      <let name="schemes" value="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <let name="duplicates" value="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>

      <!-- ===== BR-FR-09 — Cohérence entre SIRET (identifiant global de schéma 0009) et SIREN (identifiant légal de schéma 0002) (ancien pattern BR-FR-09) =====
           Historique : V1.5 : premier SIRET / SIREN normalisés (plus d'erreur de type si plusieurs GlobalID 0009 ou ID 0002), schemeID normalisé, n° de ligne pour EXT-FR-FE-146, messages harmonisés (alignés sur l'UBL) -->
      <assert test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)" flag="fatal" id="BR-FR-09_EXT-FR-FE-92">
        [BR-FR-09_EXT-FR-FE-92] : Le SIRET du facturé à (EXT-FR-FE-92, schéma 0009) doit comporter 14 chiffres<value-of select="if ($partySiren != '') then ' et commencer par son SIREN' else ''"/>. SIRET : "<value-of select="$siret"/>", SIREN : "<value-of select="if ($partySiren != '') then $partySiren else 'absent'"/>".
      </assert>

      <!-- ===== BR-FR-CO-10 — Présence et unicité du schéma des identifiants globaux (BT-29 et équivalents) (ancien pattern BR-FR-CO-10) =====
           Historique : CYS2 Revue du code pour l'unicité des schemeID - V1.5 : schemeID vide refusé, schemeID normalisés, schémas en double listés (exists(index-of(...)[2])), messages harmonisés (aligné sur l'UBL) -->
      <assert test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])" flag="fatal" id="BR-FR-CO-10_EXT-FR-FE-92-1">
        [BR-FR-CO-10_EXT-FR-FE-92-1] : Chaque identifiant global du facturé à (EXT-FR-FE-92) doit avoir un schéma (EXT-FR-FE-92-1) renseigné.
      </assert>
      <assert test="empty($duplicates)" flag="fatal" id="BR-FR-CO-10_EXT-FR-FE-92-2">
        [BR-FR-CO-10_EXT-FR-FE-92-2] : Chaque schéma (EXT-FR-FE-92-1) ne peut apparaître qu'une seule fois parmi les identifiants globaux du facturé à (EXT-FR-FE-92). Schéma(s) en double : <value-of select="string-join($duplicates, ', ')"/>.
      </assert>
    </rule>

    <!-- EXT-FR-FE-115 : facturant -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoicerTradeParty">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-09 -->
      <let name="siretNode" value="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <let name="siret" value="normalize-space($siretNode)"/>
      <let name="partySiren" value="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>
      <let name="siren" value="if ($partySiren != '') then $partySiren else substring($siret, 1, 9)"/>

      <!-- Variables de BR-FR-CO-10 -->
      <let name="schemes" value="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <let name="duplicates" value="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>

      <!-- ===== BR-FR-09 — Cohérence entre SIRET (identifiant global de schéma 0009) et SIREN (identifiant légal de schéma 0002) (ancien pattern BR-FR-09) =====
           Historique : V1.5 : premier SIRET / SIREN normalisés (plus d'erreur de type si plusieurs GlobalID 0009 ou ID 0002), schemeID normalisé, n° de ligne pour EXT-FR-FE-146, messages harmonisés (alignés sur l'UBL) -->
      <assert test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)" flag="fatal" id="BR-FR-09_EXT-FR-FE-115">
        [BR-FR-09_EXT-FR-FE-115] : Le SIRET du facturant (EXT-FR-FE-115, schéma 0009) doit comporter 14 chiffres<value-of select="if ($partySiren != '') then ' et commencer par son SIREN' else ''"/>. SIRET : "<value-of select="$siret"/>", SIREN : "<value-of select="if ($partySiren != '') then $partySiren else 'absent'"/>".
      </assert>

      <!-- ===== BR-FR-CO-10 — Présence et unicité du schéma des identifiants globaux (BT-29 et équivalents) (ancien pattern BR-FR-CO-10) =====
           Historique : CYS2 Revue du code pour l'unicité des schemeID - V1.5 : schemeID vide refusé, schemeID normalisés, schémas en double listés (exists(index-of(...)[2])), messages harmonisés (aligné sur l'UBL) -->
      <assert test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])" flag="fatal" id="BR-FR-CO-10_EXT-FR-FE-115-1">
        [BR-FR-CO-10_EXT-FR-FE-115-1] : Chaque identifiant global du facturant (EXT-FR-FE-115) doit avoir un schéma (EXT-FR-FE-116) renseigné.
      </assert>
      <assert test="empty($duplicates)" flag="fatal" id="BR-FR-CO-10_EXT-FR-FE-115-2">
        [BR-FR-CO-10_EXT-FR-FE-115-2] : Chaque schéma (EXT-FR-FE-116) ne peut apparaître qu'une seule fois parmi les identifiants globaux du facturant (EXT-FR-FE-115). Schéma(s) en double : <value-of select="string-join($duplicates, ', ')"/>.
      </assert>
    </rule>

    <!-- BT-71 : livré à (en-tête) -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeDelivery/ram:ShipToTradeParty">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-09 -->
      <let name="siretNode" value="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <let name="siret" value="normalize-space($siretNode)"/>
      <let name="partySiren" value="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>
      <let name="siren" value="if ($partySiren != '') then $partySiren else substring($siret, 1, 9)"/>

      <!-- Variables de BR-FR-CO-10 -->
      <let name="schemes" value="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <let name="duplicates" value="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>

      <!-- ===== BR-FR-09 — Cohérence entre SIRET (identifiant global de schéma 0009) et SIREN (identifiant légal de schéma 0002) (ancien pattern BR-FR-09) =====
           Historique : V1.5 : premier SIRET / SIREN normalisés (plus d'erreur de type si plusieurs GlobalID 0009 ou ID 0002), schemeID normalisé, n° de ligne pour EXT-FR-FE-146, messages harmonisés (alignés sur l'UBL) -->
      <assert test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)" flag="fatal" id="BR-FR-09_BT-71">
        [BR-FR-09_BT-71] : L'identifiant du lieu de livraison (BT-71, schéma 0009) doit être un SIRET de 14 chiffres<value-of select="if ($partySiren != '') then ' commençant par le SIREN du livré à' else ''"/>. SIRET : "<value-of select="$siret"/>", SIREN : "<value-of select="if ($partySiren != '') then $partySiren else 'absent'"/>".
      </assert>

      <!-- ===== BR-FR-CO-10 — Présence et unicité du schéma des identifiants globaux (BT-29 et équivalents) (ancien pattern BR-FR-CO-10) =====
           Historique : CYS2 Revue du code pour l'unicité des schemeID - V1.5 : schemeID vide refusé, schemeID normalisés, schémas en double listés (exists(index-of(...)[2])), messages harmonisés (aligné sur l'UBL) -->
      <assert test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])" flag="fatal" id="BR-FR-CO-10_BT-71-1">
        [BR-FR-CO-10_BT-71-1] : Chaque identifiant global du livré à (BT-71) doit avoir un schéma (BT-71-1) renseigné.
      </assert>
      <assert test="empty($duplicates)" flag="fatal" id="BR-FR-CO-10_BT-71-2">
        [BR-FR-CO-10_BT-71-2] : Chaque schéma (BT-71-1) ne peut apparaître qu'une seule fois parmi les identifiants globaux du livré à (BT-71). Schéma(s) en double : <value-of select="string-join($duplicates, ', ')"/>.
      </assert>
    </rule>

    <!-- EXT-FR-FE-146 : livré à de la ligne -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeDelivery/ram:ShipToTradeParty">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-09 -->
      <let name="siretNode" value="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <let name="siret" value="normalize-space($siretNode)"/>
      <let name="partySiren" value="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>
      <let name="siren" value="if ($partySiren != '') then $partySiren else substring($siret, 1, 9)"/>

      <!-- Variables de BR-FR-CO-10 -->
      <let name="lineID" value="normalize-space(../../ram:AssociatedDocumentLineDocument/ram:LineID)"/>
      <let name="schemes" value="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <let name="duplicates" value="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>

      <!-- ===== BR-FR-09 — Cohérence entre SIRET (identifiant global de schéma 0009) et SIREN (identifiant légal de schéma 0002) (ancien pattern BR-FR-09) =====
           Historique : V1.5 : premier SIRET / SIREN normalisés (plus d'erreur de type si plusieurs GlobalID 0009 ou ID 0002), schemeID normalisé, n° de ligne pour EXT-FR-FE-146, messages harmonisés (alignés sur l'UBL) -->
      <assert test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)" flag="fatal" id="BR-FR-09_EXT-FR-FE-146">
        [BR-FR-09_EXT-FR-FE-146] : Ligne <value-of select="normalize-space(../../ram:AssociatedDocumentLineDocument/ram:LineID)"/> : l'identifiant du lieu de livraison de la ligne (EXT-FR-FE-146, schéma 0009) doit être un SIRET de 14 chiffres<value-of select="if ($partySiren != '') then ' commençant par le SIREN du livré à de la ligne' else ''"/>. SIRET : "<value-of select="$siret"/>", SIREN : "<value-of select="if ($partySiren != '') then $partySiren else 'absent'"/>".
      </assert>

      <!-- ===== BR-FR-CO-10 — Présence et unicité du schéma des identifiants globaux (BT-29 et équivalents) (ancien pattern BR-FR-CO-10) =====
           Historique : CYS2 Revue du code pour l'unicité des schemeID - V1.5 : schemeID vide refusé, schemeID normalisés, schémas en double listés (exists(index-of(...)[2])), messages harmonisés (aligné sur l'UBL) -->
      <assert test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])" flag="fatal" id="BR-FR-CO-10_EXT-FR-FE-146-1">
        [BR-FR-CO-10_EXT-FR-FE-146-1] : Ligne <value-of select="$lineID"/> : chaque identifiant global du livré à de la ligne (EXT-FR-FE-146) doit avoir un schéma (EXT-FR-FE-148) renseigné.
      </assert>
      <assert test="empty($duplicates)" flag="fatal" id="BR-FR-CO-10_EXT-FR-FE-146-2">
        [BR-FR-CO-10_EXT-FR-FE-146-2] : Ligne <value-of select="$lineID"/> : chaque schéma (EXT-FR-FE-148) ne peut apparaître qu'une seule fois parmi les identifiants globaux du livré à de la ligne (EXT-FR-FE-146). Schéma(s) en double : <value-of select="string-join($duplicates, ', ')"/>.
      </assert>
    </rule>

    <!-- BT-34 : vendeur -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTradeParty/ram:URIUniversalCommunication/ram:URIID">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-25 -->
      <let name="value" value="normalize-space(.)"/>

      <!-- ===== BR-FR-23 — Format des adresses électroniques de schéma 0225 (caractères alphanumériques, « - », « _ » et « . » uniquement) (ancien pattern BR-FR-23) =====
           Historique : V1.5 : schemeID normalisé dans les contextes, partie nommée dans les messages, messages harmonisés (alignés sur l'UBL)
           MODIF V1.5-OPT : contexte [normalize-space(@schemeID) = '0225'] déplacé dans le test (même nœud URIID que BR-FR-25) -->
      <assert test="not(normalize-space(@schemeID) = '0225')
        or (custom:is-valid-schemeid-format(.))" flag="fatal" id="BR-FR-23_BT-34">
        [BR-FR-23_BT-34] : L'adresse électronique du vendeur (BT-34, schéma 0225) "<value-of select="."/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </assert>

      <!-- ===== BR-FR-25 — Longueur maximale des adresses électroniques (ancien pattern BR-FR-25) =====
           Historique : V1.5 : longueur maximale en variable globale ($maxEndpointLength), longueur mesurée sur la valeur normalisée, longueur et schéma affichés, partie nommée, messages harmonisés (alignés sur l'UBL) -->
      <assert test="string-length($value) le $maxEndpointLength" flag="fatal" id="BR-FR-25_BT-34">
        [BR-FR-25_BT-34] : L'adresse électronique du vendeur (BT-34, schéma <value-of select="normalize-space(@schemeID)"/>) ne doit pas dépasser <value-of select="$maxEndpointLength"/> caractères. Longueur actuelle : <value-of select="string-length($value)"/>. Valeur : "<value-of select="$value"/>".
      </assert>
    </rule>

    <!-- BT-49 : acheteur -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerTradeParty/ram:URIUniversalCommunication/ram:URIID">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-25 -->
      <let name="value" value="normalize-space(.)"/>

      <!-- ===== BR-FR-23 — Format des adresses électroniques de schéma 0225 (caractères alphanumériques, « - », « _ » et « . » uniquement) (ancien pattern BR-FR-23) =====
           Historique : V1.5 : schemeID normalisé dans les contextes, partie nommée dans les messages, messages harmonisés (alignés sur l'UBL)
           MODIF V1.5-OPT : contexte [normalize-space(@schemeID) = '0225'] déplacé dans le test (même nœud URIID que BR-FR-25) -->
      <assert test="not(normalize-space(@schemeID) = '0225')
        or (custom:is-valid-schemeid-format(.))" flag="fatal" id="BR-FR-23_BT-49">
        [BR-FR-23_BT-49] : L'adresse électronique de l'acheteur (BT-49, schéma 0225) "<value-of select="."/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </assert>

      <!-- ===== BR-FR-25 — Longueur maximale des adresses électroniques (ancien pattern BR-FR-25) =====
           Historique : V1.5 : longueur maximale en variable globale ($maxEndpointLength), longueur mesurée sur la valeur normalisée, longueur et schéma affichés, partie nommée, messages harmonisés (alignés sur l'UBL) -->
      <assert test="string-length($value) le $maxEndpointLength" flag="fatal" id="BR-FR-25_BT-49">
        [BR-FR-25_BT-49] : L'adresse électronique de l'acheteur (BT-49, schéma <value-of select="normalize-space(@schemeID)"/>) ne doit pas dépasser <value-of select="$maxEndpointLength"/> caractères. Longueur actuelle : <value-of select="string-length($value)"/>. Valeur : "<value-of select="$value"/>".
      </assert>
    </rule>

    <!-- EXT-FR-FE-12 : agent de l'acheteur -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerAgentTradeParty/ram:URIUniversalCommunication/ram:URIID">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-25 -->
      <let name="value" value="normalize-space(.)"/>

      <!-- ===== BR-FR-23 — Format des adresses électroniques de schéma 0225 (caractères alphanumériques, « - », « _ » et « . » uniquement) (ancien pattern BR-FR-23) =====
           Historique : V1.5 : schemeID normalisé dans les contextes, partie nommée dans les messages, messages harmonisés (alignés sur l'UBL)
           MODIF V1.5-OPT : contexte [normalize-space(@schemeID) = '0225'] déplacé dans le test (même nœud URIID que BR-FR-25) -->
      <assert test="not(normalize-space(@schemeID) = '0225')
        or (custom:is-valid-schemeid-format(.))" flag="fatal" id="BR-FR-23_EXT-FR-FE-12">
        [BR-FR-23_EXT-FR-FE-12] : L'adresse électronique de l'agent de l'acheteur (EXT-FR-FE-12, schéma 0225) "<value-of select="."/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </assert>

      <!-- ===== BR-FR-25 — Longueur maximale des adresses électroniques (ancien pattern BR-FR-25) =====
           Historique : V1.5 : longueur maximale en variable globale ($maxEndpointLength), longueur mesurée sur la valeur normalisée, longueur et schéma affichés, partie nommée, messages harmonisés (alignés sur l'UBL) -->
      <assert test="string-length($value) le $maxEndpointLength" flag="fatal" id="BR-FR-25_EXT-FR-FE-12">
        [BR-FR-25_EXT-FR-FE-12] : L'adresse électronique de l'agent de l'acheteur (EXT-FR-FE-12, schéma <value-of select="normalize-space(@schemeID)"/>) ne doit pas dépasser <value-of select="$maxEndpointLength"/> caractères. Longueur actuelle : <value-of select="string-length($value)"/>. Valeur : "<value-of select="$value"/>".
      </assert>
    </rule>

    <!-- EXT-FR-FE-29 : bénéficiaire -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:PayeeTradeParty/ram:URIUniversalCommunication/ram:URIID">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-25 -->
      <let name="value" value="normalize-space(.)"/>

      <!-- ===== BR-FR-23 — Format des adresses électroniques de schéma 0225 (caractères alphanumériques, « - », « _ » et « . » uniquement) (ancien pattern BR-FR-23) =====
           Historique : V1.5 : schemeID normalisé dans les contextes, partie nommée dans les messages, messages harmonisés (alignés sur l'UBL)
           MODIF V1.5-OPT : contexte [normalize-space(@schemeID) = '0225'] déplacé dans le test (même nœud URIID que BR-FR-25) -->
      <assert test="not(normalize-space(@schemeID) = '0225')
        or (custom:is-valid-schemeid-format(.))" flag="fatal" id="BR-FR-23_EXT-FR-FE-29">
        [BR-FR-23_EXT-FR-FE-29] : L'adresse électronique du bénéficiaire (EXT-FR-FE-29, schéma 0225) "<value-of select="."/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </assert>

      <!-- ===== BR-FR-25 — Longueur maximale des adresses électroniques (ancien pattern BR-FR-25) =====
           Historique : V1.5 : longueur maximale en variable globale ($maxEndpointLength), longueur mesurée sur la valeur normalisée, longueur et schéma affichés, partie nommée, messages harmonisés (alignés sur l'UBL) -->
      <assert test="string-length($value) le $maxEndpointLength" flag="fatal" id="BR-FR-25_EXT-FR-FE-29">
        [BR-FR-25_EXT-FR-FE-29] : L'adresse électronique du bénéficiaire (EXT-FR-FE-29, schéma <value-of select="normalize-space(@schemeID)"/>) ne doit pas dépasser <value-of select="$maxEndpointLength"/> caractères. Longueur actuelle : <value-of select="string-length($value)"/>. Valeur : "<value-of select="$value"/>".
      </assert>
    </rule>

    <!-- EXT-FR-FE-52 : payeur -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:PayerTradeParty/ram:URIUniversalCommunication/ram:URIID">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-25 -->
      <let name="value" value="normalize-space(.)"/>

      <!-- ===== BR-FR-23 — Format des adresses électroniques de schéma 0225 (caractères alphanumériques, « - », « _ » et « . » uniquement) (ancien pattern BR-FR-23) =====
           Historique : V1.5 : schemeID normalisé dans les contextes, partie nommée dans les messages, messages harmonisés (alignés sur l'UBL)
           MODIF V1.5-OPT : contexte [normalize-space(@schemeID) = '0225'] déplacé dans le test (même nœud URIID que BR-FR-25) -->
      <assert test="not(normalize-space(@schemeID) = '0225')
        or (custom:is-valid-schemeid-format(.))" flag="fatal" id="BR-FR-23_EXT-FR-FE-52">
        [BR-FR-23_EXT-FR-FE-52] : L'adresse électronique du payeur (EXT-FR-FE-52, schéma 0225) "<value-of select="."/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </assert>

      <!-- ===== BR-FR-25 — Longueur maximale des adresses électroniques (ancien pattern BR-FR-25) =====
           Historique : V1.5 : longueur maximale en variable globale ($maxEndpointLength), longueur mesurée sur la valeur normalisée, longueur et schéma affichés, partie nommée, messages harmonisés (alignés sur l'UBL) -->
      <assert test="string-length($value) le $maxEndpointLength" flag="fatal" id="BR-FR-25_EXT-FR-FE-52">
        [BR-FR-25_EXT-FR-FE-52] : L'adresse électronique du payeur (EXT-FR-FE-52, schéma <value-of select="normalize-space(@schemeID)"/>) ne doit pas dépasser <value-of select="$maxEndpointLength"/> caractères. Longueur actuelle : <value-of select="string-length($value)"/>. Valeur : "<value-of select="$value"/>".
      </assert>
    </rule>

    <!-- EXT-FR-FE-75 : agent du vendeur -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SalesAgentTradeParty/ram:URIUniversalCommunication/ram:URIID">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-25 -->
      <let name="value" value="normalize-space(.)"/>

      <!-- ===== BR-FR-23 — Format des adresses électroniques de schéma 0225 (caractères alphanumériques, « - », « _ » et « . » uniquement) (ancien pattern BR-FR-23) =====
           Historique : V1.5 : schemeID normalisé dans les contextes, partie nommée dans les messages, messages harmonisés (alignés sur l'UBL)
           MODIF V1.5-OPT : contexte [normalize-space(@schemeID) = '0225'] déplacé dans le test (même nœud URIID que BR-FR-25) -->
      <assert test="not(normalize-space(@schemeID) = '0225')
        or (custom:is-valid-schemeid-format(.))" flag="fatal" id="BR-FR-23_EXT-FR-FE-75">
        [BR-FR-23_EXT-FR-FE-75] : L'adresse électronique de l'agent du vendeur (EXT-FR-FE-75, schéma 0225) "<value-of select="."/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </assert>

      <!-- ===== BR-FR-25 — Longueur maximale des adresses électroniques (ancien pattern BR-FR-25) =====
           Historique : V1.5 : longueur maximale en variable globale ($maxEndpointLength), longueur mesurée sur la valeur normalisée, longueur et schéma affichés, partie nommée, messages harmonisés (alignés sur l'UBL) -->
      <assert test="string-length($value) le $maxEndpointLength" flag="fatal" id="BR-FR-25_EXT-FR-FE-75">
        [BR-FR-25_EXT-FR-FE-75] : L'adresse électronique de l'agent du vendeur (EXT-FR-FE-75, schéma <value-of select="normalize-space(@schemeID)"/>) ne doit pas dépasser <value-of select="$maxEndpointLength"/> caractères. Longueur actuelle : <value-of select="string-length($value)"/>. Valeur : "<value-of select="$value"/>".
      </assert>
    </rule>

    <!-- EXT-FR-FE-98 : facturé à -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceeTradeParty/ram:URIUniversalCommunication/ram:URIID">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-25 -->
      <let name="value" value="normalize-space(.)"/>

      <!-- ===== BR-FR-23 — Format des adresses électroniques de schéma 0225 (caractères alphanumériques, « - », « _ » et « . » uniquement) (ancien pattern BR-FR-23) =====
           Historique : V1.5 : schemeID normalisé dans les contextes, partie nommée dans les messages, messages harmonisés (alignés sur l'UBL)
           MODIF V1.5-OPT : contexte [normalize-space(@schemeID) = '0225'] déplacé dans le test (même nœud URIID que BR-FR-25) -->
      <assert test="not(normalize-space(@schemeID) = '0225')
        or (custom:is-valid-schemeid-format(.))" flag="fatal" id="BR-FR-23_EXT-FR-FE-98">
        [BR-FR-23_EXT-FR-FE-98] : L'adresse électronique du facturé à (EXT-FR-FE-98, schéma 0225) "<value-of select="."/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </assert>

      <!-- ===== BR-FR-25 — Longueur maximale des adresses électroniques (ancien pattern BR-FR-25) =====
           Historique : V1.5 : longueur maximale en variable globale ($maxEndpointLength), longueur mesurée sur la valeur normalisée, longueur et schéma affichés, partie nommée, messages harmonisés (alignés sur l'UBL) -->
      <assert test="string-length($value) le $maxEndpointLength" flag="fatal" id="BR-FR-25_EXT-FR-FE-98">
        [BR-FR-25_EXT-FR-FE-98] : L'adresse électronique du facturé à (EXT-FR-FE-98, schéma <value-of select="normalize-space(@schemeID)"/>) ne doit pas dépasser <value-of select="$maxEndpointLength"/> caractères. Longueur actuelle : <value-of select="string-length($value)"/>. Valeur : "<value-of select="$value"/>".
      </assert>
    </rule>

    <!-- EXT-FR-FE-121 : facturant -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoicerTradeParty/ram:URIUniversalCommunication/ram:URIID">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-25 -->
      <let name="value" value="normalize-space(.)"/>

      <!-- ===== BR-FR-23 — Format des adresses électroniques de schéma 0225 (caractères alphanumériques, « - », « _ » et « . » uniquement) (ancien pattern BR-FR-23) =====
           Historique : V1.5 : schemeID normalisé dans les contextes, partie nommée dans les messages, messages harmonisés (alignés sur l'UBL)
           MODIF V1.5-OPT : contexte [normalize-space(@schemeID) = '0225'] déplacé dans le test (même nœud URIID que BR-FR-25) -->
      <assert test="not(normalize-space(@schemeID) = '0225')
        or (custom:is-valid-schemeid-format(.))" flag="fatal" id="BR-FR-23_EXT-FR-FE-121">
        [BR-FR-23_EXT-FR-FE-121] : L'adresse électronique du facturant (EXT-FR-FE-121, schéma 0225) "<value-of select="."/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </assert>

      <!-- ===== BR-FR-25 — Longueur maximale des adresses électroniques (ancien pattern BR-FR-25) =====
           Historique : V1.5 : longueur maximale en variable globale ($maxEndpointLength), longueur mesurée sur la valeur normalisée, longueur et schéma affichés, partie nommée, messages harmonisés (alignés sur l'UBL) -->
      <assert test="string-length($value) le $maxEndpointLength" flag="fatal" id="BR-FR-25_EXT-FR-FE-121">
        [BR-FR-25_EXT-FR-FE-121] : L'adresse électronique du facturant (EXT-FR-FE-121, schéma <value-of select="normalize-space(@schemeID)"/>) ne doit pas dépasser <value-of select="$maxEndpointLength"/> caractères. Longueur actuelle : <value-of select="string-length($value)"/>. Valeur : "<value-of select="$value"/>".
      </assert>
    </rule>

    <!-- BT-29 : vendeur -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTradeParty/ram:GlobalID[normalize-space(@schemeID) = '0224']">

      <let name="value" value="normalize-space(.)"/>

      <!-- BR-FR-24 : format (valeur brute, espaces refusés) -->
      <assert test="custom:is-valid-schemeid-format(.)" flag="fatal" id="BR-FR-24_BT-29">
        [BR-FR-24_BT-29] : L'identifiant privé (code de routage) du vendeur (BT-29, schéma 0224) "<value-of select="."/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </assert>

      <!-- BR-FR-26 : longueur maximale -->
      <assert test="string-length($value) le $maxCodeRoutageLength" flag="fatal" id="BR-FR-26_BT-29">
        [BR-FR-26_BT-29] : L'identifiant privé (code de routage) du vendeur (BT-29, schéma 0224) ne doit pas dépasser <value-of select="$maxCodeRoutageLength"/> caractères. Longueur actuelle : <value-of select="string-length($value)"/>. Valeur : "<value-of select="$value"/>".
      </assert>
    </rule>

    <!-- BT-46 : acheteur -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerTradeParty/ram:GlobalID[normalize-space(@schemeID) = '0224']">

      <let name="value" value="normalize-space(.)"/>

      <!-- BR-FR-24 : format (valeur brute, espaces refusés) -->
      <assert test="custom:is-valid-schemeid-format(.)" flag="fatal" id="BR-FR-24_BT-46">
        [BR-FR-24_BT-46] : L'identifiant privé (code de routage) de l'acheteur (BT-46, schéma 0224) "<value-of select="."/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </assert>

      <!-- BR-FR-26 : longueur maximale -->
      <assert test="string-length($value) le $maxCodeRoutageLength" flag="fatal" id="BR-FR-26_BT-46">
        [BR-FR-26_BT-46] : L'identifiant privé (code de routage) de l'acheteur (BT-46, schéma 0224) ne doit pas dépasser <value-of select="$maxCodeRoutageLength"/> caractères. Longueur actuelle : <value-of select="string-length($value)"/>. Valeur : "<value-of select="$value"/>".
      </assert>
    </rule>

    <!-- Identifiant légal d'une partie (BT-30, BT-47, BT-61…) -->
    <rule context="ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002']">

      <assert test="matches(normalize-space(.), '^[0-9]{9}$')" flag="fatal" id="BR-FR-32_LEGALID">
        [BR-FR-32_LEGALID] : Un identifiant légal de schéma 0002 (SIREN) doit comporter exactement 9 chiffres. Valeur actuelle : "<value-of select="."/>", emplacement : <value-of select="string-join((ancestor-or-self::*)[position() ge 3]/name(), '/')"/>.
      </assert>
    </rule>

    <!-- Identifiant global d'une partie (BT-29, BT-46, BT-60…) : SIREN (0002) ou SIREN d'assujetti unique (0231) -->
    <rule context="ram:GlobalID[normalize-space(@schemeID) = ('0002', '0231')]">

      <assert test="matches(normalize-space(.), '^[0-9]{9}$')" flag="fatal" id="BR-FR-32_GLOBALID">
        [BR-FR-32_GLOBALID] : Un identifiant global de schéma <value-of select="normalize-space(@schemeID)"/> (<value-of select="if (normalize-space(@schemeID) = '0231') then 'SIREN de l''assujetti unique' else 'SIREN'"/>) doit comporter exactement 9 chiffres. Valeur actuelle : "<value-of select="."/>", emplacement : <value-of select="string-join((ancestor-or-self::*)[position() ge 3]/name(), '/')"/>.
      </assert>
    </rule>
  </pattern>


  <!-- MODIF V1.5-OPT : regroupement de BR-FR-15, BR-FR-16, BR-FR-DEC-04 et BR-FR-CO-18.
       BR-FR-15 et BR-FR-16 portent sur les mêmes 3 nœuds : une rule par nœud, filtre B2CINT de BR-FR-16 passé dans les tests.
       BR-FR-DEC-04 (RateApplicablePercent) et BR-FR-CO-18 (ExemptionReasonCode) : nœuds enfants, rules reprises sans changement. -->
  <pattern id="BR-FR-TVA">
    <title>BR-FR — TVA : catégories, taux autorisés, format des taux, VATEX-FR-CNWVAT</title>

    <!-- BT-95 (remise) et BT-102 (charge) de niveau document -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeAllowanceCharge/ram:CategoryTradeTax">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-15 -->
      <let name="code" value="normalize-space((ram:CategoryCode)[1])"/>
      <let name="bt15" value="if (normalize-space(../ram:ChargeIndicator/udt:Indicator) = ('true', '1')) then 'BT-102 (charge)' else 'BT-95 (remise)'"/>

      <!-- Variables de BR-FR-16 -->
      <let name="rate" value="normalize-space((ram:RateApplicablePercent)[1])"/>
      <let name="bt16" value="if (normalize-space(../ram:ChargeIndicator/udt:Indicator) = ('true', '1')) then 'de la charge de niveau document (BT-103)' else 'de la remise de niveau document (BT-96)'"/>

      <!-- ===== BR-FR-15 — Codes de catégorie de TVA autorisés (BT-95, BT-102, BT-118, BT-151) (ancien pattern BR-FR-15) =====
           Historique : V1.5 : variable globale $vatCategoryCodes (fonction supprimée), un seul assert par BT (L et M étaient déjà refusés par le premier assert : double erreur), identifiants BT-118 / BT-151 corrigés, BT-95 / BT-102 distingués par ChargeIndicator, codes normalisés, n° de ligne, messages harmonisés (alignés sur l'UBL) CYS4 : code absent ou vide toléré sur les lignes GROUP ou INFORMATION (BT-151)
           MODIF V1.5-OPT : variable $bt renommée $bt15 (BR-FR-16 a aussi une variable $bt) -->
      <assert test="$code = $vatCategoryCodes" flag="fatal" id="BR-FR-15_BT-95_BT-102">
        [BR-FR-15_BT-95_BT-102] : Le code de catégorie de TVA de la <value-of select="$bt15"/> de niveau document est invalide ou absent : "<value-of select="if ($code = '') then 'absent' else $code"/>". Valeurs autorisées : <value-of select="string-join($vatCategoryCodes, ', ')"/>. Les codes L (îles Canaries) et M (Ceuta et Melilla) ne sont pas applicables en France.
      </assert>

      <!-- ===== BR-FR-16 — Vérification des taux de TVA autorisés (BT-96, BT-103, BT-119, BT-152), hors traitement B2CINT (ancien pattern BR-FR-16) =====
           Historique : V1.5 Ajout du test BAR <> B2CINT et Optimization du contrôle avec variable globale
           MODIF V1.5-OPT : contexte [$barTreatment != 'B2CINT'] déplacé dans le test (même nœud que BR-FR-15) ; variable $bt renommée $bt16 -->
      <assert test="not($barTreatment != 'B2CINT')
        or (empty(ram:RateApplicablePercent) or exists($rate[matches(., $vatRatePattern)][xs:decimal(.) = $vatRates]))" flag="fatal" id="BR-FR-16_BT-96_BT-103">
        [BR-FR-16_BT-96_BT-103] : Le taux de TVA <value-of select="$bt16"/> doit être exprimé en pourcentage, sans symbole « % » ni espace, avec au plus deux décimales, et faire partie des valeurs autorisées (<value-of select="string-join(for $r in $vatRates return string($r), ', ')"/>). Taux fourni : "<value-of select="if ($rate = '') then 'absent' else $rate"/>".
      </assert>
    </rule>

    <!-- BT-118 : ventilation de TVA -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-15 -->
      <let name="code" value="normalize-space((ram:CategoryCode)[1])"/>

      <!-- Variables de BR-FR-16 -->
      <let name="vatRate" value="normalize-space((ram:RateApplicablePercent)[1])"/>

      <!-- ===== BR-FR-15 — Codes de catégorie de TVA autorisés (BT-95, BT-102, BT-118, BT-151) (ancien pattern BR-FR-15) =====
           Historique : V1.5 : variable globale $vatCategoryCodes (fonction supprimée), un seul assert par BT (L et M étaient déjà refusés par le premier assert : double erreur), identifiants BT-118 / BT-151 corrigés, BT-95 / BT-102 distingués par ChargeIndicator, codes normalisés, n° de ligne, messages harmonisés (alignés sur l'UBL) CYS4 : code absent ou vide toléré sur les lignes GROUP ou INFORMATION (BT-151) -->
      <assert test="$code = $vatCategoryCodes" flag="fatal" id="BR-FR-15_BT-118">
        [BR-FR-15_BT-118] : Le code de catégorie de TVA de la ventilation de TVA (BT-118) est invalide ou absent : "<value-of select="if ($code = '') then 'absent' else $code"/>". Valeurs autorisées : <value-of select="string-join($vatCategoryCodes, ', ')"/>. Les codes L (îles Canaries) et M (Ceuta et Melilla) ne sont pas applicables en France.
      </assert>

      <!-- ===== BR-FR-16 — Vérification des taux de TVA autorisés (BT-96, BT-103, BT-119, BT-152), hors traitement B2CINT (ancien pattern BR-FR-16) =====
           Historique : V1.5 Ajout du test BAR <> B2CINT et Optimization du contrôle avec variable globale
           MODIF V1.5-OPT : contexte [$barTreatment != 'B2CINT'] déplacé dans le test (même nœud que BR-FR-15) -->
      <assert test="not($barTreatment != 'B2CINT')
        or (empty(ram:RateApplicablePercent) or exists($vatRate[matches(., $vatRatePattern)][xs:decimal(.) = $vatRates]))" flag="fatal" id="BR-FR-16_BT-119">
        [BR-FR-16_BT-119] : Le taux de TVA (BT-119) doit être exprimé en pourcentage, sans symbole « % » ni espace, avec au plus deux décimales, et faire partie des valeurs autorisées (<value-of select="string-join(for $r in $vatRates return string($r), ', ')"/>). Taux fourni : "<value-of select="$vatRate"/>".
      </assert>
    </rule>

    <!-- BT-151 : TVA de la ligne (code absent ou vide toléré sur les lignes GROUP ou INFORMATION) -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:ApplicableTradeTax">

      <!-- MODIF V1.5-OPT : toutes les variables (let) en tête de rule, comme l'exige la norme ISO Schematron (let* avant les assert) -->
      <!-- Variables de BR-FR-15 -->
      <let name="lineID" value="normalize-space((../../ram:AssociatedDocumentLineDocument/ram:LineID)[1])"/>
      <let name="subType" value="normalize-space(../../ram:AssociatedDocumentLineDocument/ram:LineStatusReasonCode)"/>
      <let name="code" value="normalize-space((ram:CategoryCode)[1])"/>

      <!-- Variables de BR-FR-16 -->
      <let name="vatRate" value="normalize-space((ram:RateApplicablePercent)[1])"/>

      <!-- ===== BR-FR-15 — Codes de catégorie de TVA autorisés (BT-95, BT-102, BT-118, BT-151) (ancien pattern BR-FR-15) =====
           Historique : V1.5 : variable globale $vatCategoryCodes (fonction supprimée), un seul assert par BT (L et M étaient déjà refusés par le premier assert : double erreur), identifiants BT-118 / BT-151 corrigés, BT-95 / BT-102 distingués par ChargeIndicator, codes normalisés, n° de ligne, messages harmonisés (alignés sur l'UBL) CYS4 : code absent ou vide toléré sur les lignes GROUP ou INFORMATION (BT-151)
           MODIF V1.5-OPT : variable $lineID reprise de BR-FR-16 (version avec [1]) -->
      <assert test="$code = $vatCategoryCodes
        or ($code = '' and $subType = ('GROUP', 'INFORMATION'))" flag="fatal" id="BR-FR-15_BT-151">
        [BR-FR-15_BT-151] : Ligne <value-of select="$lineID"/> : le code de catégorie de TVA de la ligne (BT-151) est invalide ou absent : "<value-of select="if ($code = '') then 'absent' else $code"/>". Valeurs autorisées : <value-of select="string-join($vatCategoryCodes, ', ')"/>. Les codes L (îles Canaries) et M (Ceuta et Melilla) ne sont pas applicables en France. Le code ne peut être omis que sur une ligne GROUP ou INFORMATION.
      </assert>

      <!-- ===== BR-FR-16 — Vérification des taux de TVA autorisés (BT-96, BT-103, BT-119, BT-152), hors traitement B2CINT (ancien pattern BR-FR-16) =====
           Historique : V1.5 Ajout du test BAR <> B2CINT et Optimization du contrôle avec variable globale
           MODIF V1.5-OPT : contexte [$barTreatment != 'B2CINT'] déplacé dans le test (même nœud que BR-FR-15) -->
      <assert test="not($barTreatment != 'B2CINT')
        or (empty(ram:RateApplicablePercent) or exists($vatRate[matches(., $vatRatePattern)][xs:decimal(.) = $vatRates]))" flag="fatal" id="BR-FR-16_BT-152">
        [BR-FR-16_BT-152] : Ligne <value-of select="$lineID"/> : le taux de TVA (BT-152) doit être exprimé en pourcentage, sans symbole « % » ni espace, avec au plus deux décimales, et faire partie des valeurs autorisées (<value-of select="string-join(for $r in $vatRates return string($r), ', ')"/>). Taux fourni : "<value-of select="$vatRate"/>".
      </assert>
    </rule>

    <!-- BT-96 (remise) et BT-103 (charge) de niveau document -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeAllowanceCharge/ram:CategoryTradeTax/ram:RateApplicablePercent">

      <let name="rate" value="normalize-space(.)"/>
      <let name="bt" value="if (normalize-space(../../ram:ChargeIndicator/udt:Indicator) = ('true', '1')) then 'de la charge de niveau document (BT-103)' else 'de la remise de niveau document (BT-96)'"/>
      <assert test="custom:is-valid-percent-4-2-positive($rate)" flag="fatal" id="BR-FR-DEC-04_BT-96_BT-103">
        [BR-FR-DEC-04_BT-96_BT-103] : Le taux de TVA <value-of select="$bt"/> « <value-of select="$rate"/> » est invalide. Il doit être positif ou nul (sans signe « - »), comporter au plus 2 décimales (séparateur « . ») et au maximum 4 chiffres, séparateur exclu.
      </assert>
    </rule>

    <!-- BT-119 : ventilation de TVA -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax/ram:RateApplicablePercent">

      <let name="rate" value="normalize-space(.)"/>
      <assert test="custom:is-valid-percent-4-2-positive($rate)" flag="fatal" id="BR-FR-DEC-04_BT-119">
        [BR-FR-DEC-04_BT-119] : Le taux de TVA de la ventilation de TVA (BT-119) « <value-of select="$rate"/> » est invalide. Il doit être positif ou nul (sans signe « - »), comporter au plus 2 décimales (séparateur « . ») et au maximum 4 chiffres, séparateur exclu.
      </assert>
    </rule>

    <!-- BT-152 : TVA de la ligne -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:ApplicableTradeTax/ram:RateApplicablePercent">

      <let name="rate" value="normalize-space(.)"/>
      <assert test="custom:is-valid-percent-4-2-positive($rate)" flag="fatal" id="BR-FR-DEC-04_BT-152">
        [BR-FR-DEC-04_BT-152] : Ligne <value-of select="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/> : le taux de TVA de la ligne (BT-152) « <value-of select="$rate"/> » est invalide. Il doit être positif ou nul (sans signe « - »), comporter au plus 2 décimales (séparateur « . ») et au maximum 4 chiffres, séparateur exclu.
      </assert>
    </rule>

    <rule context="ram:CategoryTradeTax/ram:ExemptionReasonCode[not($isCreditNote)] | ram:ApplicableTradeTax/ram:ExemptionReasonCode[not($isCreditNote)]">

      <assert test="upper-case(normalize-space(.)) != 'VATEX-FR-CNWVAT'" flag="fatal" id="BR-FR-CO-18-BT">
        [BR-FR-CO-18-BT] : Valeur VATEX-FR-CNWVAT trouvée en : <value-of select="string-join((ancestor-or-self::*)[position() ge 3]/name(), '/')"/>.
        Si le code type (BT-3 : <value-of select="$typeCode"/>) est différent de <value-of select="string-join($creditNoteTypeCodes, ', ')"/> (la facture n'est pas un avoir), alors le code VATEX-FR-CNWVAT ne peut pas être utilisé comme motif d'exonération de TVA en ventilation de TVA, en ligne, ou en remise ou charge de niveau document (BT-121, EXT-FR-FE-179, EXT-FR-FE-188, EXT-FR-FE-190).
      </assert>
    </rule>
  </pattern>


  <!-- MODIF V1.5-OPT : regroupement de BR-FR-01 / 02, BR-FR-03, BR-FR-04, BR-FR-MV-BD-13, BR-FR-17, BR-FR-DEC-01, BR-FR-DEC-02 et BR-FR-DEC-03.
       Rules reprises sans changement, sauf BT-3 : BR-FR-04 et BR-FR-MV-BD-13 portent sur le même nœud, filtre de BR-FR-MV-BD-13 passé dans les tests. -->
  <pattern id="BR-FR-FORMATS">
    <title>BR-FR — Formats et listes : identifiants de facture, dates, types de document, pièces jointes, montants, quantités, prix</title>

    <!-- BT-1 : numéro de facture -->
    <rule context="rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:ID">

      <let name="value" value="normalize-space(.)"/>
      <assert test="string-length($value) le $maxInvIDLength" flag="fatal" id="BR-FR-01_BT-1">
        [BR-FR-01_BT-1] : Le numéro de facture (BT-1) ne doit pas dépasser <value-of select="$maxInvIDLength"/> caractères. Longueur actuelle : <value-of select="string-length($value)"/>. Valeur : "<value-of select="$value"/>".
      </assert>
      <assert test="matches(., $idPattern)" flag="fatal" id="BR-FR-02_BT-1">
        [BR-FR-02_BT-1] : Le numéro de facture (BT-1) "<value-of select="."/>" contient des caractères non autorisés : seuls les caractères alphanumériques et les symboles « + », « - », « _ » et « / » sont acceptés, sans espace.
      </assert>
    </rule>

    <!-- BT-25 : numéro de la facture antérieure (en-tête) -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceReferencedDocument/ram:IssuerAssignedID">

      <let name="value" value="normalize-space(.)"/>
      <assert test="string-length($value) le $maxInvIDLength" flag="fatal" id="BR-FR-01_BT-25">
        [BR-FR-01_BT-25] : Le numéro de la facture antérieure (BT-25) ne doit pas dépasser <value-of select="$maxInvIDLength"/> caractères. Longueur actuelle : <value-of select="string-length($value)"/>. Valeur : "<value-of select="$value"/>".
      </assert>
      <assert test="matches(., $idPattern)" flag="fatal" id="BR-FR-02_BT-25">
        [BR-FR-02_BT-25] : Le numéro de la facture antérieure (BT-25) "<value-of select="."/>" contient des caractères non autorisés : seuls les caractères alphanumériques et les symboles « + », « - », « _ » et « / » sont acceptés, sans espace.
      </assert>
    </rule>

    <!-- EXT-FR-FE-136 : numéro de la facture antérieure (ligne) -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:InvoiceReferencedDocument/ram:IssuerAssignedID">

      <let name="value" value="normalize-space(.)"/>
      <let name="lineID" value="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/>
      <assert test="string-length($value) le $maxInvIDLength" flag="fatal" id="BR-FR-01_EXT-FR-FE-136">
        [BR-FR-01_EXT-FR-FE-136] : Ligne <value-of select="$lineID"/> : le numéro de la facture antérieure référencée en ligne (EXT-FR-FE-136) ne doit pas dépasser <value-of select="$maxInvIDLength"/> caractères. Longueur actuelle : <value-of select="string-length($value)"/>. Valeur : "<value-of select="$value"/>".
      </assert>
      <assert test="matches(., $idPattern)" flag="fatal" id="BR-FR-02_EXT-FR-FE-136">
        [BR-FR-02_EXT-FR-FE-136] : Ligne <value-of select="$lineID"/> : le numéro de la facture antérieure référencée en ligne (EXT-FR-FE-136) "<value-of select="."/>" contient des caractères non autorisés : seuls les caractères alphanumériques et les symboles « + », « - », « _ » et « / » sont acceptés, sans espace.
      </assert>
    </rule>

    <!-- BT-2 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:IssueDateTime/udt:DateTimeString">

      <assert test="custom:is-valid-date-format(.)" flag="fatal" id="BR-FR-03_BT-2">
        [BR-FR-03_BT-2] : La date d'émission (BT-2) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<value-of select="normalize-space(.)"/>".
      </assert>
    </rule>

    <!-- BT-7 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax/ram:TaxPointDate/udt:DateString">

      <assert test="custom:is-valid-date-format(.)" flag="fatal" id="BR-FR-03_BT-7">
        [BR-FR-03_BT-7] : La date du fait générateur de la TVA (BT-7) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<value-of select="normalize-space(.)"/>".
      </assert>
    </rule>

    <!-- BT-9 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradePaymentTerms/ram:DueDateDateTime/udt:DateTimeString">

      <assert test="custom:is-valid-date-format(.)" flag="fatal" id="BR-FR-03_BT-9">
        [BR-FR-03_BT-9] : La date d'échéance (BT-9) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<value-of select="normalize-space(.)"/>".
      </assert>
    </rule>

    <!-- BT-26 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceReferencedDocument/ram:FormattedIssueDateTime/qdt:DateTimeString">

      <assert test="custom:is-valid-date-format(.)" flag="fatal" id="BR-FR-03_BT-26">
        [BR-FR-03_BT-26] : La date d'émission de la facture antérieure (BT-26) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<value-of select="normalize-space(.)"/>".
      </assert>
    </rule>

    <!-- BT-72 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeDelivery/ram:ActualDeliverySupplyChainEvent/ram:OccurrenceDateTime/udt:DateTimeString">

      <assert test="custom:is-valid-date-format(.)" flag="fatal" id="BR-FR-03_BT-72">
        [BR-FR-03_BT-72] : La date de livraison effective (BT-72) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<value-of select="normalize-space(.)"/>".
      </assert>
    </rule>

    <!-- BT-73 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:BillingSpecifiedPeriod/ram:StartDateTime/udt:DateTimeString">

      <assert test="custom:is-valid-date-format(.)" flag="fatal" id="BR-FR-03_BT-73">
        [BR-FR-03_BT-73] : La date de début de période de facturation (BT-73) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<value-of select="normalize-space(.)"/>".
      </assert>
    </rule>

    <!-- BT-74 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:BillingSpecifiedPeriod/ram:EndDateTime/udt:DateTimeString">

      <assert test="custom:is-valid-date-format(.)" flag="fatal" id="BR-FR-03_BT-74">
        [BR-FR-03_BT-74] : La date de fin de période de facturation (BT-74) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<value-of select="normalize-space(.)"/>".
      </assert>
    </rule>

    <!-- EXT-FR-FE-138 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:InvoiceReferencedDocument/ram:FormattedIssueDateTime/qdt:DateTimeString">

      <let name="lineID" value="normalize-space((../../../../ram:AssociatedDocumentLineDocument/ram:LineID)[1])"/>
      <assert test="custom:is-valid-date-format(.)" flag="fatal" id="BR-FR-03_EXT-FR-FE-138">
        [BR-FR-03_EXT-FR-FE-138] : Ligne <value-of select="$lineID"/> : la date d'émission de la facture antérieure référencée en ligne (EXT-FR-FE-138) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<value-of select="normalize-space(.)"/>".
      </assert>
    </rule>

    <!-- EXT-FR-FE-158 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeDelivery/ram:ActualDeliverySupplyChainEvent/ram:OccurrenceDateTime/udt:DateTimeString">

      <let name="lineID" value="normalize-space((../../../../ram:AssociatedDocumentLineDocument/ram:LineID)[1])"/>
      <assert test="custom:is-valid-date-format(.)" flag="fatal" id="BR-FR-03_EXT-FR-FE-158">
        [BR-FR-03_EXT-FR-FE-158] : Ligne <value-of select="$lineID"/> : la date de livraison effective en ligne (EXT-FR-FE-158) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<value-of select="normalize-space(.)"/>".
      </assert>
    </rule>

    <!-- BT-134 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:BillingSpecifiedPeriod/ram:StartDateTime/udt:DateTimeString">

      <let name="lineID" value="normalize-space((../../../../ram:AssociatedDocumentLineDocument/ram:LineID)[1])"/>
      <assert test="custom:is-valid-date-format(.)" flag="fatal" id="BR-FR-03_BT-134">
        [BR-FR-03_BT-134] : Ligne <value-of select="$lineID"/> : la date de début de période de facturation de la ligne (BT-134) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<value-of select="normalize-space(.)"/>".
      </assert>
    </rule>

    <!-- BT-135 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:BillingSpecifiedPeriod/ram:EndDateTime/udt:DateTimeString">

      <let name="lineID" value="normalize-space((../../../../ram:AssociatedDocumentLineDocument/ram:LineID)[1])"/>
      <assert test="custom:is-valid-date-format(.)" flag="fatal" id="BR-FR-03_BT-135">
        [BR-FR-03_BT-135] : Ligne <value-of select="$lineID"/> : la date de fin de période de facturation de la ligne (BT-135) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<value-of select="normalize-space(.)"/>".
      </assert>
    </rule>

    <!-- BT-3 : type de la facture ou de l'avoir -->
    <rule context="rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:TypeCode">

      <!-- ===== BR-FR-04 — Code type de document autorisé (BT-3, EXT-FR-FE-02, EXT-FR-FE-137) (ancien pattern BR-FR-04) =====
           Historique : V1.5 : variable globale $documentTypeCodes (liste unique, affichée dans les messages), n° de ligne, messages harmonisés (alignés sur l'UBL) -->
      <assert test="normalize-space(.) = $documentTypeCodes" flag="fatal" id="BR-FR-04_BT-3">
        [BR-FR-04_BT-3] : Le code type de document (BT-3) "<value-of select="normalize-space(.)"/>" n'est pas autorisé. Valeurs acceptées : <value-of select="string-join($documentTypeCodes, ', ')"/>. Les autres codes de la norme UNTDID 1001 ne doivent pas être utilisés.
      </assert>

      <!-- ===== BR-FR-MV-13 / BR-FR-BD-13 — Type de facture (BT-3) auto-facturé interdit en S8, B8, M8 et obligatoire en S9, B9, M9 (ancien pattern BR-FR-MV-BD-13) =====
           MODIF V1.5-OPT : contexte [$isSpecialContract] déplacé dans les tests (même nœud BT-3 que BR-FR-04) -->
      <!-- MV-13 : S8, B8, M8 → type auto-facturé interdit -->
      <assert test="not($isSpecialContract)
        or (not($isSpecialContractMV) or ($typeCode != '' and not($isSelfBilled)))" flag="fatal" id="BR-FR-MV-13_BT-3">
        [BR-FR-MV-13_BT-3] : Lorsque le cadre de facturation (BT-23) est S8, B8 ou M8, le code type de facture (BT-3) ne doit pas être un type auto-facturé (<value-of select="string-join($selfBilledTypeCodes, ', ')"/>). Valeur actuelle : "<value-of select="$typeCode"/>".
      </assert>

      <!-- BD-13 : S9, B9, M9 → type auto-facturé obligatoire -->
      <assert test="not($isSpecialContract)
        or (not($isSpecialContractBD) or $isSelfBilled)" flag="fatal" id="BR-FR-BD-13_BT-3">
        [BR-FR-BD-13_BT-3] : Lorsque le cadre de facturation (BT-23) est S9, B9 ou M9, le code type de facture (BT-3) doit être un type auto-facturé (<value-of select="string-join($selfBilledTypeCodes, ', ')"/>). Valeur actuelle : "<value-of select="$typeCode"/>".
      </assert>
    </rule>

    <!-- EXT-FR-FE-02 : type de la facture antérieure (en-tête) -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceReferencedDocument/ram:TypeCode">

      <assert test="normalize-space(.) = $documentTypeCodes" flag="fatal" id="BR-FR-04_EXT-FR-FE-02">
        [BR-FR-04_EXT-FR-FE-02] : Le code type de la facture antérieure (EXT-FR-FE-02) "<value-of select="normalize-space(.)"/>" n'est pas autorisé. Valeurs acceptées : <value-of select="string-join($documentTypeCodes, ', ')"/>.
      </assert>
    </rule>

    <!-- EXT-FR-FE-137 : type de la facture antérieure (ligne) -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:InvoiceReferencedDocument/ram:TypeCode">

      <assert test="normalize-space(.) = $documentTypeCodes" flag="fatal" id="BR-FR-04_EXT-FR-FE-137">
        [BR-FR-04_EXT-FR-FE-137] : Ligne <value-of select="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/> : le code type de la facture antérieure référencée en ligne (EXT-FR-FE-137) "<value-of select="normalize-space(.)"/>" n'est pas autorisé. Valeurs acceptées : <value-of select="string-join($documentTypeCodes, ', ')"/>.
      </assert>
    </rule>

    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:AdditionalReferencedDocument[normalize-space(ram:TypeCode) = '916']/ram:Name">

      <assert test="normalize-space(.) = $attachmentCodes" flag="fatal" id="BR-FR-17_BT-123">
        [BR-FR-17_BT-123] : Le code de qualification de la pièce jointe (BT-123) "<value-of select="normalize-space(.)"/>" est invalide. Valeurs acceptées : <value-of select="string-join($attachmentCodes, ', ')"/>.
      </assert>
    </rule>

    <!-- BT-92 (remise) et BT-99 (charge) de niveau document -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeAllowanceCharge/ram:ActualAmount">

      <let name="amount" value="normalize-space(.)"/>
      <let name="bt" value="if (normalize-space(../ram:ChargeIndicator/udt:Indicator) = ('true', '1')) then 'de la charge de niveau document (BT-99)' else 'de la remise de niveau document (BT-92)'"/>
      <assert test="custom:is-valid-decimal-19-2($amount)" flag="fatal" id="BR-FR-DEC-01_BT-92_BT-99">
        [BR-FR-DEC-01_BT-92_BT-99] : Le montant <value-of select="$bt"/> « <value-of select="$amount"/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </assert>
    </rule>

    <!-- BT-93 (remise) et BT-100 (charge) de niveau document -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeAllowanceCharge/ram:BasisAmount">

      <let name="amount" value="normalize-space(.)"/>
      <let name="bt" value="if (normalize-space(../ram:ChargeIndicator/udt:Indicator) = ('true', '1')) then 'de la charge de niveau document (BT-100)' else 'de la remise de niveau document (BT-93)'"/>
      <assert test="custom:is-valid-decimal-19-2($amount)" flag="fatal" id="BR-FR-DEC-01_BT-93_BT-100">
        [BR-FR-DEC-01_BT-93_BT-100] : Le montant de base <value-of select="$bt"/> « <value-of select="$amount"/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </assert>
    </rule>

    <!-- BT-106 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:LineTotalAmount">

      <let name="amount" value="normalize-space(.)"/>
      <assert test="custom:is-valid-decimal-19-2($amount)" flag="fatal" id="BR-FR-DEC-01_BT-106">
        [BR-FR-DEC-01_BT-106] : La somme des montants nets des lignes (BT-106) « <value-of select="$amount"/> » est invalide. Elle doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </assert>
    </rule>

    <!-- BT-107 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:AllowanceTotalAmount">

      <let name="amount" value="normalize-space(.)"/>
      <assert test="custom:is-valid-decimal-19-2($amount)" flag="fatal" id="BR-FR-DEC-01_BT-107">
        [BR-FR-DEC-01_BT-107] : La somme des remises de niveau document (BT-107) « <value-of select="$amount"/> » est invalide. Elle doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </assert>
    </rule>

    <!-- BT-108 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:ChargeTotalAmount">

      <let name="amount" value="normalize-space(.)"/>
      <assert test="custom:is-valid-decimal-19-2($amount)" flag="fatal" id="BR-FR-DEC-01_BT-108">
        [BR-FR-DEC-01_BT-108] : La somme des charges de niveau document (BT-108) « <value-of select="$amount"/> » est invalide. Elle doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </assert>
    </rule>

    <!-- BT-109 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:TaxBasisTotalAmount">

      <let name="amount" value="normalize-space(.)"/>
      <assert test="custom:is-valid-decimal-19-2($amount)" flag="fatal" id="BR-FR-DEC-01_BT-109">
        [BR-FR-DEC-01_BT-109] : Le montant total HT (BT-109) « <value-of select="$amount"/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </assert>
    </rule>

    <!-- BT-110 (devise de facture) et BT-111 (devise de comptabilisation) : même élément, donc une seule rule -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:TaxTotalAmount">

      <let name="amount" value="normalize-space(.)"/>
      <let name="bt" value="if ($accCurrency != '' and $accCurrency != $invCurrency and normalize-space(@currencyID) = $accCurrency) then 'BT-111, devise de comptabilisation' else 'BT-110, devise de facture'"/>
      <assert test="custom:is-valid-decimal-19-2($amount)" flag="fatal" id="BR-FR-DEC-01_BT-110_BT-111">
        [BR-FR-DEC-01_BT-110_BT-111] : Le montant total de TVA (<value-of select="$bt"/>) « <value-of select="$amount"/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </assert>
    </rule>

    <!-- BT-112 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:GrandTotalAmount">

      <let name="amount" value="normalize-space(.)"/>
      <assert test="custom:is-valid-decimal-19-2($amount)" flag="fatal" id="BR-FR-DEC-01_BT-112">
        [BR-FR-DEC-01_BT-112] : Le montant total TTC (BT-112) « <value-of select="$amount"/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </assert>
    </rule>

    <!-- BT-113 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:TotalPrepaidAmount">

      <let name="amount" value="normalize-space(.)"/>
      <assert test="custom:is-valid-decimal-19-2($amount)" flag="fatal" id="BR-FR-DEC-01_BT-113">
        [BR-FR-DEC-01_BT-113] : Le montant déjà payé (BT-113) « <value-of select="$amount"/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </assert>
    </rule>

    <!-- BT-114 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:RoundingAmount">

      <let name="amount" value="normalize-space(.)"/>
      <assert test="custom:is-valid-decimal-19-2($amount)" flag="fatal" id="BR-FR-DEC-01_BT-114">
        [BR-FR-DEC-01_BT-114] : Le montant d'arrondi (BT-114) « <value-of select="$amount"/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </assert>
    </rule>

    <!-- BT-115 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:DuePayableAmount">

      <let name="amount" value="normalize-space(.)"/>
      <assert test="custom:is-valid-decimal-19-2($amount)" flag="fatal" id="BR-FR-DEC-01_BT-115">
        [BR-FR-DEC-01_BT-115] : Le montant net à payer (BT-115) « <value-of select="$amount"/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </assert>
    </rule>

    <!-- BT-116 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax/ram:BasisAmount">

      <let name="amount" value="normalize-space(.)"/>
      <assert test="custom:is-valid-decimal-19-2($amount)" flag="fatal" id="BR-FR-DEC-01_BT-116">
        [BR-FR-DEC-01_BT-116] : La base d'imposition de la ventilation de TVA (BT-116) « <value-of select="$amount"/> » est invalide. Elle doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </assert>
    </rule>

    <!-- BT-117 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax/ram:CalculatedAmount">

      <let name="amount" value="normalize-space(.)"/>
      <assert test="custom:is-valid-decimal-19-2($amount)" flag="fatal" id="BR-FR-DEC-01_BT-117">
        [BR-FR-DEC-01_BT-117] : Le montant de TVA de la ventilation (BT-117) « <value-of select="$amount"/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </assert>
    </rule>

    <!-- BT-131 -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeSettlementLineMonetarySummation/ram:LineTotalAmount">

      <let name="amount" value="normalize-space(.)"/>
      <assert test="custom:is-valid-decimal-19-2($amount)" flag="fatal" id="BR-FR-DEC-01_BT-131">
        [BR-FR-DEC-01_BT-131] : Ligne <value-of select="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/> : le montant net de la ligne (BT-131) « <value-of select="$amount"/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </assert>
    </rule>

    <!-- MODIF V1.5 : ajout EXT-FR-FE-181 (devise de facture) et EXT-FR-FE-182 (devise de comptabilisation) : montant total de TVA de la ligne -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeSettlementLineMonetarySummation/ram:TaxTotalAmount">

      <let name="amount" value="normalize-space(.)"/>
      <let name="ext" value="if ($accCurrency != '' and $accCurrency != $invCurrency and normalize-space(@currencyID) = $accCurrency) then 'EXT-FR-FE-182, devise de comptabilisation' else 'EXT-FR-FE-181, devise de facture'"/>
      <assert test="custom:is-valid-decimal-19-2($amount)" flag="fatal" id="BR-FR-DEC-01_EXT-FR-FE-181_182">
        [BR-FR-DEC-01_EXT-FR-FE-181_182] : Ligne <value-of select="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/> : le montant total de TVA de la ligne (<value-of select="$ext"/>) « <value-of select="$amount"/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </assert>
    </rule>

    <!-- BT-136 (remise) et BT-141 (charge) de ligne -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeAllowanceCharge/ram:ActualAmount">

      <let name="amount" value="normalize-space(.)"/>
      <let name="bt" value="if (normalize-space(../ram:ChargeIndicator/udt:Indicator) = ('true', '1')) then 'de la charge de ligne (BT-141)' else 'de la remise de ligne (BT-136)'"/>
      <assert test="custom:is-valid-decimal-19-2($amount)" flag="fatal" id="BR-FR-DEC-01_BT-136_BT-141">
        [BR-FR-DEC-01_BT-136_BT-141] : Ligne <value-of select="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/> : le montant <value-of select="$bt"/> « <value-of select="$amount"/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </assert>
    </rule>

    <!-- BT-137 (remise) et BT-142 (charge) de ligne -->
    <rule context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeAllowanceCharge/ram:BasisAmount">

      <let name="amount" value="normalize-space(.)"/>
      <let name="bt" value="if (normalize-space(../ram:ChargeIndicator/udt:Indicator) = ('true', '1')) then 'de la charge de ligne (BT-142)' else 'de la remise de ligne (BT-137)'"/>
      <assert test="custom:is-valid-decimal-19-2($amount)" flag="fatal" id="BR-FR-DEC-01_BT-137_BT-142">
        [BR-FR-DEC-01_BT-137_BT-142] : Ligne <value-of select="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/> : le montant de base <value-of select="$bt"/> « <value-of select="$amount"/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </assert>
    </rule>

    <!-- BT-129 : quantité facturée -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeDelivery/ram:BilledQuantity">

      <let name="quantity" value="normalize-space(.)"/>
      <assert test="custom:is-valid-decimal-19-4($quantity)" flag="fatal" id="BR-FR-DEC-02_BT-129">
        [BR-FR-DEC-02_BT-129] : Ligne <value-of select="normalize-space(../../ram:AssociatedDocumentLineDocument/ram:LineID)"/> : la quantité facturée (BT-129) « <value-of select="$quantity"/> » est invalide. Elle doit comporter au plus 4 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </assert>
    </rule>

    <!-- BT-149 : quantité de base du prix -->
    <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeAgreement/ram:NetPriceProductTradePrice/ram:BasisQuantity">

      <let name="quantity" value="normalize-space(.)"/>
      <assert test="custom:is-valid-decimal-19-4($quantity)" flag="fatal" id="BR-FR-DEC-02_BT-149">
        [BR-FR-DEC-02_BT-149] : Ligne <value-of select="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/> : la quantité de base du prix (BT-149) « <value-of select="$quantity"/> » est invalide. Elle doit comporter au plus 4 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </assert>
    </rule>
    
    <!-- ===== BR-FR-DEC-03 — Format des prix unitaires (max 19 caractères, 6 décimales, séparateur « . »), positifs sauf en S9, B9, M9 (ancien pattern BR-FR-DEC-03) =====
         Historique : V1.4 : les PU peuvent être négatifs en bidirectionnel - V1.5 : variables globales, n° de ligne dans les messages -->
    
     <!-- BT-146 : ChargeAmount → NetPriceProductTradePrice → SpecifiedLineTradeAgreement → ligne (3 niveaux) -->
      <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeAgreement/ram:NetPriceProductTradePrice/ram:ChargeAmount">
        <let name="amount" value="normalize-space(.)"/>
        <let name="lineID" value="normalize-space((../../../ram:AssociatedDocumentLineDocument/ram:LineID)[1])"/>
        <assert test="if ($isSpecialContractBD) then custom:is-valid-decimal-19-6($amount) else custom:is-valid-decimal-19-6-positive($amount)" flag="fatal" id="BR-FR-DEC-03_BT-146">
          [BR-FR-DEC-03_BT-146] : Ligne <value-of select="$lineID"/> : le prix net (BT-146) « <value-of select="$amount"/> » est invalide. Il doit comporter au plus 6 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu. <value-of select="if ($isSpecialContractBD) then 'Un montant négatif est autorisé (cadre de facturation S9, B9 ou M9).' else 'Il doit être positif (sans signe « - »).'"/>
        </assert>
      </rule>
      
      <!-- BT-147 : ActualAmount → AppliedTradeAllowanceCharge → GrossPriceProductTradePrice → SpecifiedLineTradeAgreement → ligne (4 niveaux) -->
      <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeAgreement/ram:GrossPriceProductTradePrice/ram:AppliedTradeAllowanceCharge/ram:ActualAmount">
        <let name="amount" value="normalize-space(.)"/>
        <let name="lineID" value="normalize-space((../../../../ram:AssociatedDocumentLineDocument/ram:LineID)[1])"/>
        <assert test="if ($isSpecialContractBD) then custom:is-valid-decimal-19-6($amount) else custom:is-valid-decimal-19-6-positive($amount)" flag="fatal" id="BR-FR-DEC-03_BT-147">
          [BR-FR-DEC-03_BT-147] : Ligne <value-of select="$lineID"/> : la remise sur prix (BT-147) « <value-of select="$amount"/> » est invalide. Elle doit comporter au plus 6 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu. <value-of select="if ($isSpecialContractBD) then 'Un montant négatif est autorisé (cadre de facturation S9, B9 ou M9).' else 'Elle doit être positive (sans signe « - »).'"/>
        </assert>
      </rule>
      
      <!-- BT-148 : ChargeAmount → GrossPriceProductTradePrice → SpecifiedLineTradeAgreement → ligne (3 niveaux) -->
      <rule context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeAgreement/ram:GrossPriceProductTradePrice/ram:ChargeAmount">
        <let name="amount" value="normalize-space(.)"/>
        <let name="lineID" value="normalize-space((../../../ram:AssociatedDocumentLineDocument/ram:LineID)[1])"/>
        <assert test="if ($isSpecialContractBD) then custom:is-valid-decimal-19-6($amount) else custom:is-valid-decimal-19-6-positive($amount)" flag="fatal" id="BR-FR-DEC-03_BT-148">
          [BR-FR-DEC-03_BT-148] : Ligne <value-of select="$lineID"/> : le prix brut (BT-148) « <value-of select="$amount"/> » est invalide. Il doit comporter au plus 6 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu. <value-of select="if ($isSpecialContractBD) then 'Un montant négatif est autorisé (cadre de facturation S9, B9 ou M9).' else 'Il doit être positif (sans signe « - »).'"/>
        </assert>
      </rule>
    
  </pattern>


</schema>
