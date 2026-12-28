<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<xsl:stylesheet xmlns:custom="http://www.example.org/custom"
                xmlns:iso="http://purl.oclc.org/dsdl/schematron"
                xmlns:qdt="urn:un:unece:uncefact:data:standard:QualifiedDataType:100"
                xmlns:ram="urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100"
                xmlns:rsm="urn:un:unece:uncefact:data:standard:CrossIndustryInvoice:100"
                xmlns:saxon="http://saxon.sf.net/"
                xmlns:schold="http://www.ascc.net/xml/schematron"
                xmlns:udt="urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100"
                xmlns:xhtml="http://www.w3.org/1999/xhtml"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:xsd="http://www.w3.org/2001/XMLSchema"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                version="2.0"><!--Implementers: please note that overriding process-prolog or process-root is 
    the preferred method for meta-stylesheets to use where possible. -->
   <xsl:param name="archiveDirParameter"/>
   <xsl:param name="archiveNameParameter"/>
   <xsl:param name="fileNameParameter"/>
   <xsl:param name="fileDirParameter"/>
   <xsl:variable name="document-uri">
      <xsl:value-of select="document-uri(/)"/>
   </xsl:variable>
   <!--PHASES-->

   <!--PROLOG-->
   <xsl:output xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
               method="xml"
               omit-xml-declaration="no"
               standalone="yes"
               indent="yes"/>
   <!--XSD TYPES FOR XSLT2-->

   <!--KEYS AND FUNCTIONS-->
   <xsl:key name="lineByID"
            match="ram:IncludedSupplyChainTradeLineItem"
            use="normalize-space(ram:AssociatedDocumentLineDocument/ram:LineID)"/>
   <xsl:key name="childLinesByParent"
            match="ram:IncludedSupplyChainTradeLineItem"
            use="normalize-space(ram:AssociatedDocumentLineDocument/ram:ParentLineID)"/>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron"
                 name="custom:is-valid-date-format"
                 as="xs:boolean">
      <xsl:param name="date" as="xs:string?"/>
      <xsl:variable name="d" select="normalize-space($date)"/>
      <xsl:sequence select="matches($d, '^20[0-9]{6}$')       and concat(substring($d, 1, 4), '-', substring($d, 5, 2), '-', substring($d, 7, 2)) castable as xs:date"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron"
                 name="custom:check-siret-siren-coherence"
                 as="xs:boolean">
      <xsl:param name="siret" as="xs:string?"/>
      <xsl:param name="siren" as="xs:string?"/>
      <xsl:sequence select="matches($siret, '^[0-9]{14}$') and substring($siret, 1, 9) = $siren"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron"
                 name="custom:is-valid-schemeid-format"
                 as="xs:boolean">
      <xsl:param name="value" as="xs:string?"/>
      <!-- Autorise lettres, chiffres, - _ . sans espaces -->
      <!-- CYS4 il faut supprimer le + - V1.5 suppression du + -->
      <xsl:sequence select="matches($value, '^[A-Za-z0-9\-_.]+$')"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron"
                 name="custom:is-valid-decimal-19-2"
                 as="xs:boolean">
      <xsl:param name="amount" as="xs:string?"/>
      <xsl:sequence select="matches($amount, '^-?[0-9]{1,19}(\.[0-9]{1,2})?$') and string-length(translate($amount, '.', '')) le 19"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron"
                 name="custom:is-valid-decimal-19-4"
                 as="xs:boolean">
      <xsl:param name="quantity" as="xs:string?"/>
      <xsl:sequence select="matches($quantity, '^-?[0-9]{1,19}(\.[0-9]{1,4})?$') and string-length(translate($quantity, '.', '')) le 19"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron"
                 name="custom:is-valid-decimal-19-6-positive"
                 as="xs:boolean">
      <xsl:param name="amount" as="xs:string?"/>
      <xsl:sequence select="matches($amount, '^[0-9]{1,19}(\.[0-9]{1,6})?$') and string-length(translate($amount, '.', '')) le 19"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron"
                 name="custom:is-valid-decimal-19-6"
                 as="xs:boolean">
      <xsl:param name="amount" as="xs:string?"/>
      <xsl:sequence select="matches($amount, '^-?[0-9]{1,19}(\.[0-9]{1,6})?$') and string-length(translate($amount, '.', '')) le 19"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron"
                 name="custom:is-valid-percent-4-2-positive"
                 as="xs:boolean">
      <xsl:param name="percent" as="xs:string?"/>
      <xsl:sequence select="matches($percent, '^[0-9]{1,4}(\.[0-9]{1,2})?$') and string-length(translate($percent, '.', '')) le 4"/>
   </xsl:function>
   <!--DEFAULT RULES-->

   <!--MODE: SCHEMATRON-SELECT-FULL-PATH-->
   <!--This mode can be used to generate an ugly though full XPath for locators-->
   <xsl:template match="*" mode="schematron-select-full-path">
      <xsl:apply-templates select="." mode="schematron-get-full-path"/>
   </xsl:template>
   <!--MODE: SCHEMATRON-FULL-PATH-->
   <!--This mode can be used to generate an ugly though full XPath for locators-->
   <xsl:template match="*" mode="schematron-get-full-path">
      <xsl:apply-templates select="parent::*" mode="schematron-get-full-path"/>
      <xsl:text>/</xsl:text>
      <xsl:choose>
         <xsl:when test="namespace-uri()=''">
            <xsl:value-of select="name()"/>
         </xsl:when>
         <xsl:otherwise>
            <xsl:text>*:</xsl:text>
            <xsl:value-of select="local-name()"/>
            <xsl:text>[namespace-uri()='</xsl:text>
            <xsl:value-of select="namespace-uri()"/>
            <xsl:text>']</xsl:text>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:variable name="preceding"
                    select="count(preceding-sibling::*[local-name()=local-name(current())                                   and namespace-uri() = namespace-uri(current())])"/>
      <xsl:text>[</xsl:text>
      <xsl:value-of select="1+ $preceding"/>
      <xsl:text>]</xsl:text>
   </xsl:template>
   <xsl:template match="@*" mode="schematron-get-full-path">
      <xsl:apply-templates select="parent::*" mode="schematron-get-full-path"/>
      <xsl:text>/</xsl:text>
      <xsl:choose>
         <xsl:when test="namespace-uri()=''">@<xsl:value-of select="name()"/>
         </xsl:when>
         <xsl:otherwise>
            <xsl:text>@*[local-name()='</xsl:text>
            <xsl:value-of select="local-name()"/>
            <xsl:text>' and namespace-uri()='</xsl:text>
            <xsl:value-of select="namespace-uri()"/>
            <xsl:text>']</xsl:text>
         </xsl:otherwise>
      </xsl:choose>
   </xsl:template>
   <!--MODE: SCHEMATRON-FULL-PATH-2-->
   <!--This mode can be used to generate prefixed XPath for humans-->
   <xsl:template match="node() | @*" mode="schematron-get-full-path-2">
      <xsl:for-each select="ancestor-or-self::*">
         <xsl:text>/</xsl:text>
         <xsl:value-of select="name(.)"/>
         <xsl:if test="preceding-sibling::*[name(.)=name(current())]">
            <xsl:text>[</xsl:text>
            <xsl:value-of select="count(preceding-sibling::*[name(.)=name(current())])+1"/>
            <xsl:text>]</xsl:text>
         </xsl:if>
      </xsl:for-each>
      <xsl:if test="not(self::*)">
         <xsl:text/>/@<xsl:value-of select="name(.)"/>
      </xsl:if>
   </xsl:template>
   <!--MODE: SCHEMATRON-FULL-PATH-3-->
   <!--This mode can be used to generate prefixed XPath for humans 
	(Top-level element has index)-->
   <xsl:template match="node() | @*" mode="schematron-get-full-path-3">
      <xsl:for-each select="ancestor-or-self::*">
         <xsl:text>/</xsl:text>
         <xsl:value-of select="name(.)"/>
         <xsl:if test="parent::*">
            <xsl:text>[</xsl:text>
            <xsl:value-of select="count(preceding-sibling::*[name(.)=name(current())])+1"/>
            <xsl:text>]</xsl:text>
         </xsl:if>
      </xsl:for-each>
      <xsl:if test="not(self::*)">
         <xsl:text/>/@<xsl:value-of select="name(.)"/>
      </xsl:if>
   </xsl:template>
   <!--MODE: GENERATE-ID-FROM-PATH -->
   <xsl:template match="/" mode="generate-id-from-path"/>
   <xsl:template match="text()" mode="generate-id-from-path">
      <xsl:apply-templates select="parent::*" mode="generate-id-from-path"/>
      <xsl:value-of select="concat('.text-', 1+count(preceding-sibling::text()), '-')"/>
   </xsl:template>
   <xsl:template match="comment()" mode="generate-id-from-path">
      <xsl:apply-templates select="parent::*" mode="generate-id-from-path"/>
      <xsl:value-of select="concat('.comment-', 1+count(preceding-sibling::comment()), '-')"/>
   </xsl:template>
   <xsl:template match="processing-instruction()" mode="generate-id-from-path">
      <xsl:apply-templates select="parent::*" mode="generate-id-from-path"/>
      <xsl:value-of select="concat('.processing-instruction-', 1+count(preceding-sibling::processing-instruction()), '-')"/>
   </xsl:template>
   <xsl:template match="@*" mode="generate-id-from-path">
      <xsl:apply-templates select="parent::*" mode="generate-id-from-path"/>
      <xsl:value-of select="concat('.@', name())"/>
   </xsl:template>
   <xsl:template match="*" mode="generate-id-from-path" priority="-0.5">
      <xsl:apply-templates select="parent::*" mode="generate-id-from-path"/>
      <xsl:text>.</xsl:text>
      <xsl:value-of select="concat('.',name(),'-',1+count(preceding-sibling::*[name()=name(current())]),'-')"/>
   </xsl:template>
   <!--MODE: GENERATE-ID-2 -->
   <xsl:template match="/" mode="generate-id-2">U</xsl:template>
   <xsl:template match="*" mode="generate-id-2" priority="2">
      <xsl:text>U</xsl:text>
      <xsl:number level="multiple" count="*"/>
   </xsl:template>
   <xsl:template match="node()" mode="generate-id-2">
      <xsl:text>U.</xsl:text>
      <xsl:number level="multiple" count="*"/>
      <xsl:text>n</xsl:text>
      <xsl:number count="node()"/>
   </xsl:template>
   <xsl:template match="@*" mode="generate-id-2">
      <xsl:text>U.</xsl:text>
      <xsl:number level="multiple" count="*"/>
      <xsl:text>_</xsl:text>
      <xsl:value-of select="string-length(local-name(.))"/>
      <xsl:text>_</xsl:text>
      <xsl:value-of select="translate(name(),':','.')"/>
   </xsl:template>
   <!--Strip characters-->
   <xsl:template match="text()" priority="-1"/>
   <!--SCHEMA SETUP-->
   <xsl:template match="/">
      <svrl:schematron-output xmlns:svrl="http://purl.oclc.org/dsdl/svrl" title="" schemaVersion="">
         <xsl:comment>
            <xsl:value-of select="$archiveDirParameter"/>   
		 <xsl:value-of select="$archiveNameParameter"/>  
		 <xsl:value-of select="$fileNameParameter"/>  
		 <xsl:value-of select="$fileDirParameter"/>
         </xsl:comment>
         <svrl:ns-prefix-in-attribute-values uri="http://www.w3.org/2001/XMLSchema" prefix="xs"/>
         <svrl:ns-prefix-in-attribute-values uri="http://www.example.org/custom" prefix="custom"/>
         <svrl:ns-prefix-in-attribute-values uri="urn:un:unece:uncefact:data:standard:CrossIndustryInvoice:100"
                                             prefix="rsm"/>
         <svrl:ns-prefix-in-attribute-values uri="urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100"
                                             prefix="ram"/>
         <svrl:ns-prefix-in-attribute-values uri="urn:un:unece:uncefact:data:standard:QualifiedDataType:100"
                                             prefix="qdt"/>
         <svrl:ns-prefix-in-attribute-values uri="urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100"
                                             prefix="udt"/>
         <svrl:active-pattern>
            <xsl:attribute name="document">
               <xsl:value-of select="document-uri(/)"/>
            </xsl:attribute>
            <xsl:attribute name="id">BR-FR-DOCUMENT</xsl:attribute>
            <xsl:attribute name="name">BR-FR — Règles de niveau document (racine, document, transaction, accord commercial)</xsl:attribute>
            <xsl:apply-templates/>
         </svrl:active-pattern>
         <xsl:apply-templates select="/" mode="M65"/>
         <svrl:active-pattern>
            <xsl:attribute name="document">
               <xsl:value-of select="document-uri(/)"/>
            </xsl:attribute>
            <xsl:attribute name="id">BR-FR-LIGNES</xsl:attribute>
            <xsl:attribute name="name">BR-FR — Règles de niveau ligne (BG-25) et attributs d'article (BG-32)</xsl:attribute>
            <xsl:apply-templates/>
         </svrl:active-pattern>
         <xsl:apply-templates select="/" mode="M66"/>
         <svrl:active-pattern>
            <xsl:attribute name="document">
               <xsl:value-of select="document-uri(/)"/>
            </xsl:attribute>
            <xsl:attribute name="id">BR-FR-PARTIES</xsl:attribute>
            <xsl:attribute name="name">BR-FR — Parties : SIRET / SIREN, schémas des identifiants globaux, adresses électroniques, codes de routage, SIREN</xsl:attribute>
            <xsl:apply-templates/>
         </svrl:active-pattern>
         <xsl:apply-templates select="/" mode="M67"/>
         <svrl:active-pattern>
            <xsl:attribute name="document">
               <xsl:value-of select="document-uri(/)"/>
            </xsl:attribute>
            <xsl:attribute name="id">BR-FR-TVA</xsl:attribute>
            <xsl:attribute name="name">BR-FR — TVA : catégories, taux autorisés, format des taux, VATEX-FR-CNWVAT</xsl:attribute>
            <xsl:apply-templates/>
         </svrl:active-pattern>
         <xsl:apply-templates select="/" mode="M68"/>
         <svrl:active-pattern>
            <xsl:attribute name="document">
               <xsl:value-of select="document-uri(/)"/>
            </xsl:attribute>
            <xsl:attribute name="id">BR-FR-FORMATS</xsl:attribute>
            <xsl:attribute name="name">BR-FR — Formats et listes : identifiants de facture, dates, types de document, pièces jointes, montants, quantités, prix</xsl:attribute>
            <xsl:apply-templates/>
         </svrl:active-pattern>
         <xsl:apply-templates select="/" mode="M69"/>
      </svrl:schematron-output>
   </xsl:template>
   <!--SCHEMATRON PATTERNS-->
   <xsl:param name="cadreDeFacturation"
              select="normalize-space((/rsm:CrossIndustryInvoice/rsm:ExchangedDocumentContext/ram:BusinessProcessSpecifiedDocumentContextParameter/ram:ID)[1])"/>
   <xsl:param name="typeCode"
              select="normalize-space((/rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:TypeCode)[1])"/>
   <xsl:param name="documentTypeCodes"
              select="('261', '262', '380', '381', '384', '386', '389', '393', '396', '471', '472', '473', '500', '501', '502', '503')"/>
   <xsl:param name="creditNoteTypeCodes"
              select="('261', '262', '381', '396', '502', '503')"/>
   <xsl:param name="isCreditNote" select="$typeCode = $creditNoteTypeCodes"/>
   <xsl:param name="priorRefCreditNoteTypeCodes"
              select="('261', '381', '396', '502', '503')"/>
   <xsl:param name="needsPriorRef" select="$typeCode = $priorRefCreditNoteTypeCodes"/>
   <xsl:param name="selfBilledTypeCodes"
              select="('389', '261', '501', '500', '502', '471', '473')"/>
   <xsl:param name="isSelfBilled" select="$typeCode = $selfBilledTypeCodes"/>
   <xsl:param name="mvCorrectionTypeCodes"
              select="('384', '472', '381', '396', '503')"/>
   <xsl:param name="isMVCorrection"
              select="$isSpecialContractMV and $typeCode = $mvCorrectionTypeCodes"/>
   <xsl:param name="bdCorrectionTypeCodes" select="('261', '471', '473', '502')"/>
   <xsl:param name="isBDCorrection"
              select="$isSpecialContractBD and $typeCode = $bdCorrectionTypeCodes"/>
   <xsl:param name="correctiveTypeCodes" select="('384', '471', '472', '473')"/>
   <xsl:param name="isCorrective" select="$typeCode = $correctiveTypeCodes"/>
   <xsl:param name="cadreDeFacturationCodes"
              select="('B1', 'S1', 'M1', 'B2', 'S2', 'M2', 'S3', 'B4', 'S4', 'M4', 'S5', 'S6', 'B7', 'S7', 'B8', 'S8', 'M8', 'B9', 'S9', 'M9')"/>
   <xsl:param name="specialContractCodes"
              select="('S8', 'B8', 'M8', 'S9', 'B9', 'M9')"/>
   <xsl:param name="avvAllowedCodes"
              select="$cadreDeFacturationCodes[not(. = $specialContractCodes)]"/>
   <xsl:param name="isSpecialContract"
              select="$cadreDeFacturation = $specialContractCodes"/>
   <xsl:param name="isSpecialContractMV"
              select="$cadreDeFacturation = ('S8', 'B8', 'M8')"/>
   <xsl:param name="isSpecialContractBD"
              select="$cadreDeFacturation = ('S9', 'B9', 'M9')"/>
   <xsl:param name="prePaymentTypeCodes" select="('386', '500', '503')"/>
   <xsl:param name="paidCdfCodes" select="('B2', 'S2', 'M2')"/>
   <xsl:param name="finalInvCdfCodes" select="('B4', 'S4', 'M4')"/>
   <xsl:param name="idPattern" select="'^[A-Za-z0-9+\-_/]+$'"/>
   <xsl:param name="maxInvIDLength" select="35"/>
   <xsl:param name="maxEndpointLength" select="125"/>
   <xsl:param name="maxCodeRoutageLength" select="100"/>
   <xsl:param name="invCurrency"
              select="normalize-space((/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceCurrencyCode)[1])"/>
   <xsl:param name="accCurrency"
              select="normalize-space((/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:TaxCurrencyCode)[1])"/>
   <xsl:param name="sellerID"
              select="normalize-space((/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTradeParty/ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'],     /rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTradeParty/ram:SpecifiedLegalOrganization/ram:ID)[1])"/>
   <xsl:param name="buyerID"
              select="normalize-space((/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerTradeParty/ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'],     /rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerTradeParty/ram:SpecifiedLegalOrganization/ram:ID)[1])"/>
   <xsl:param name="invoiceID"
              select="normalize-space((/rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:ID)[1])"/>
   <xsl:param name="issueDate"
              select="normalize-space((/rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:IssueDateTime/udt:DateTimeString)[1])"/>
   <xsl:param name="dueDates"
              select="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradePaymentTerms/ram:DueDateDateTime/udt:DateTimeString[normalize-space(.) != '']"/>
   <xsl:param name="minorCurrencyUnit"
              select="if ($invCurrency = ('BIF', 'CLP', 'DJF', 'GNF', 'ISK', 'JPY', 'KMF', 'KRW', 'PYG', 'RWF', 'UGX', 'UYI', 'VND', 'VUV', 'XAF', 'XOF', 'XPF'))     then xs:decimal(1) else xs:decimal(0.01)"/>
   <xsl:param name="vatRates"
              select="(0, 0.9, 1.05, 1.75, 2.1, 5.5, 7, 8.5, 9.2, 9.6, 10, 13, 19.6, 20, 20.6)"/>
   <xsl:param name="vatRatePattern" select="'^(0|[1-9][0-9]*)(\.[0-9]{1,2})?$'"/>
   <xsl:param name="vatCategoryCodes" select="('S', 'E', 'AE', 'K', 'G', 'O', 'Z')"/>
   <xsl:param name="txdValue"
              select="normalize-space((/rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:IncludedNote[normalize-space(ram:SubjectCode) = 'TXD']/ram:Content[normalize-space(.) != ''])[1])"/>
   <xsl:param name="isAUMember"
              select="exists(/rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:IncludedNote[normalize-space(ram:SubjectCode) = 'TXD']/ram:Content[normalize-space(.) = 'MEMBRE_ASSUJETTI_UNIQUE'])"/>
   <xsl:param name="hasAUID"
              select="exists(/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTradeParty/ram:GlobalID[normalize-space(@schemeID) = '0231'])"/>
   <xsl:param name="attachmentCodes"
              select="('RIB', 'LISIBLE', 'FEUILLE_DE_STYLE', 'PJA', 'BORDEREAU_SUIVI',     'DOCUMENT_ANNEXE', 'BON_LIVRAISON', 'BON_COMMANDE', 'BORDEREAU_SUIVI_VALIDATION',     'ETAT_ACOMPTE', 'FACTURE_PAIEMENT_DIRECT', 'RECAPITULATIF_COTRAITANCE')"/>
   <xsl:param name="barTreatmentCodes"
              select="('B2B', 'B2BINT', 'B2C', 'B2CINT', 'OUTOFSCOPE', 'ARCHIVEONLY')"/>
   <xsl:param xmlns="http://purl.oclc.org/dsdl/schematron" name="bar" select="()"/>
   <xsl:param name="barNoteValue"
              select="normalize-space((/rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:IncludedNote[normalize-space(ram:SubjectCode) = 'BAR']/ram:Content[normalize-space(.) != ''])[1])"/>
   <xsl:param name="barParamValue" select="normalize-space($bar)"/>
   <xsl:param name="barTreatment"
              select="if ($barNoteValue != '') then $barNoteValue     else if ($barParamValue != '') then $barParamValue     else 'NOT_SPECIFIED'"/>
   <xsl:param name="barSource"
              select="if ($barNoteValue != '') then 'NOTE'     else if ($barParamValue != '') then 'PARAMETER'     else 'NONE'"/>
   <!--PATTERN BR-FR-DOCUMENTBR-FR — Règles de niveau document (racine, document, transaction, accord commercial)-->
   <svrl:text xmlns:svrl="http://purl.oclc.org/dsdl/svrl">BR-FR — Règles de niveau document (racine, document, transaction, accord commercial)</svrl:text>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice" priority="1003" mode="M65">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice"/>
      <xsl:variable name="buyerEndpoint"
                    select="(rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerTradeParty/ram:URIUniversalCommunication/ram:URIID)[1]"/>
      <xsl:variable name="sellerEndpoint"
                    select="(rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTradeParty/ram:URIUniversalCommunication/ram:URIID)[1]"/>
      <xsl:variable name="sirenNode"
                    select="(rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTradeParty/ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1]"/>
      <xsl:variable name="siren" select="normalize-space($sirenNode)"/>
      <xsl:variable name="lisibleCount"
                    select="count(rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:AdditionalReferencedDocument[ram:Name[normalize-space(.) = 'LISIBLE']])"/>
      <xsl:variable name="barValues"
                    select="rsm:ExchangedDocument/ram:IncludedNote[normalize-space(ram:SubjectCode) = 'BAR']/ram:Content[normalize-space(.) != '']/normalize-space(.)"/>
      <xsl:variable name="distinctBarValues" select="distinct-values($barValues)"/>
      <xsl:variable name="invalidBarValues"
                    select="$distinctBarValues[not(. = $barTreatmentCodes)]"/>
      <xsl:variable name="contractRef"
                    select="normalize-space((rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:ContractReferencedDocument/ram:IssuerAssignedID)[1])"/>
      <xsl:variable name="periodStart"
                    select="normalize-space((rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:BillingSpecifiedPeriod/ram:StartDateTime/udt:DateTimeString)[1])"/>
      <xsl:variable name="periodEnd"
                    select="normalize-space((rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:BillingSpecifiedPeriod/ram:EndDateTime/udt:DateTimeString)[1])"/>
      <xsl:variable name="references"
                    select="rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceReferencedDocument"/>
      <xsl:variable name="hasHeaderRef"
                    select="exists(rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceReferencedDocument         [normalize-space(ram:IssuerAssignedID) != ''][normalize-space(ram:FormattedIssueDateTime/qdt:DateTimeString) != ''])"/>
      <xsl:variable name="detailLines"
                    select="if ($needsPriorRef) then rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem         [normalize-space(ram:AssociatedDocumentLineDocument/ram:LineStatusReasonCode) = ('', 'DETAIL')] else ()"/>
      <xsl:variable name="linesWithoutRef"
                    select="$detailLines[not(ram:SpecifiedLineTradeSettlement/ram:InvoiceReferencedDocument         [normalize-space(ram:IssuerAssignedID) != ''][normalize-space(ram:FormattedIssueDateTime/qdt:DateTimeString) != ''])]"/>
      <xsl:variable name="earlyDueDates"
                    select="$dueDates[normalize-space(.) lt $issueDate]"/>
      <xsl:variable name="settlement"
                    select="rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement"/>
      <xsl:variable name="summation"
                    select="($settlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation)[1]"/>
      <xsl:variable name="paidNode" select="($summation/ram:TotalPrepaidAmount)[1]"/>
      <xsl:variable name="totalNode" select="($summation/ram:GrandTotalAmount)[1]"/>
      <xsl:variable name="roundingNode" select="($summation/ram:RoundingAmount)[1]"/>
      <xsl:variable name="payableNode" select="($summation/ram:DuePayableAmount)[1]"/>
      <xsl:variable name="paid" select="$paidNode[. castable as xs:decimal]/xs:decimal(.)"/>
      <xsl:variable name="total"
                    select="$totalNode[. castable as xs:decimal]/xs:decimal(.)"/>
      <xsl:variable name="rounding"
                    select="if (empty($roundingNode)) then xs:decimal(0) else $roundingNode[. castable as xs:decimal]/xs:decimal(.)"/>
      <xsl:variable name="payable"
                    select="$payableNode[. castable as xs:decimal]/xs:decimal(.)"/>
      <xsl:variable name="taxAmountEUR"
                    select="rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:TaxTotalAmount[normalize-space(@currencyID) = 'EUR'][normalize-space(.) != '']"/>
      <xsl:variable name="taxRep"
                    select="rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTaxRepresentativeTradeParty"/>
      <xsl:variable name="taxRepVATNodes"
                    select="$taxRep/ram:SpecifiedTaxRegistration/ram:ID[normalize-space(@schemeID) = 'VA']"/>
      <xsl:variable name="taxRepVAT"
                    select="normalize-space(($taxRepVATNodes[normalize-space(.) != ''])[1])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$accCurrency = '' or $accCurrency != $invCurrency"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="$accCurrency = '' or $accCurrency != $invCurrency">
               <xsl:attribute name="id">BR-FR-BT-6_BT-5</xsl:attribute>
               <xsl:attribute name="flag">warning</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-BT-6_BT-5] : La devise de comptabilisation de la TVA (BT-6) ne doit être renseignée que si elle est différente de la devise de facture (BT-5). Valeurs actuelles : BT-5 = "<xsl:text/>
                  <xsl:value-of select="$invCurrency"/>
                  <xsl:text/>", BT-6 = "<xsl:text/>
                  <xsl:value-of select="$accCurrency"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$cadreDeFacturation = $cadreDeFacturationCodes"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="$cadreDeFacturation = $cadreDeFacturationCodes">
               <xsl:attribute name="id">BR-FR-08_BT-23</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-08_BT-23] : Le cadre de facturation (BT-23) est absent ou n'est pas autorisé. Valeurs acceptées : <xsl:text/>
                  <xsl:value-of select="string-join($cadreDeFacturationCodes, ', ')"/>
                  <xsl:text/>. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="if ($cadreDeFacturation = '') then 'absent' else $cadreDeFacturation"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="matches($siren, '^[0-9]{9}$')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="matches($siren, '^[0-9]{9}$')">
               <xsl:attribute name="id">BR-FR-10_BT-30</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-10_BT-30] : Le SIREN du vendeur (BT-30, schéma 0002) est obligatoire et doit être composé exactement de 9 chiffres. État actuel : <xsl:text/>
                  <xsl:value-of select="if (empty($sirenNode)) then 'identifiant de schéma 0002 absent'           else if ($siren = '') then 'identifiant de schéma 0002 présent mais vide'           else concat('valeur invalide &#34;', $siren, '&#34;')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($barTreatment = 'B2B')         or (matches($buyerID, '^[0-9]{9}$'))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($barTreatment = 'B2B') or (matches($buyerID, '^[0-9]{9}$'))">
               <xsl:attribute name="id">BR-FR-11_BT-47</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-11_BT-47] : Si le traitement est BAR/B2B (source : <xsl:text/>
                  <xsl:value-of select="if ($barSource = 'NOTE') then 'note BAR' else if ($barSource = 'PARAMETER') then 'paramètre de validation' else 'aucune'"/>
                  <xsl:text/>), le SIREN de l'acheteur (BT-47, schéma 0002) est obligatoire et doit être composé exactement de 9 chiffres. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$buyerID"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space($buyerEndpoint) != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="normalize-space($buyerEndpoint) != ''">
               <xsl:attribute name="id">BR-FR-12_BT-49</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-12_BT-49] : L'adresse électronique de l'acheteur (BT-49) est obligatoire. État actuel : <xsl:text/>
                  <xsl:value-of select="if (empty($buyerEndpoint)) then 'absente' else 'présente mais vide'"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space($sellerEndpoint) != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="normalize-space($sellerEndpoint) != ''">
               <xsl:attribute name="id">BR-FR-13_BT-34</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-13_BT-34] : L'adresse électronique du vendeur (BT-34) est obligatoire. État actuel : <xsl:text/>
                  <xsl:value-of select="if (empty($sellerEndpoint)) then 'absente' else 'présente mais vide'"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$lisibleCount le 1"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="$lisibleCount le 1">
               <xsl:attribute name="id">BR-FR-18_BT-123</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-18_BT-123] : La facture ne doit contenir qu'un seul document additionnel dont la description (BT-123) est "LISIBLE" (<xsl:text/>
                  <xsl:value-of select="$lisibleCount"/>
                  <xsl:text/> trouvés). Supprimez les doublons ou corrigez les descriptions.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="count($distinctBarValues) le 1"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="count($distinctBarValues) le 1">
               <xsl:attribute name="id">BR-FR-31_BT-21</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-31_BT-21] : Les notes de code sujet « BAR » (BT-21) doivent toutes porter la même valeur de traitement (BT-22). Valeurs différentes trouvées : <xsl:text/>
                  <xsl:value-of select="string-join($distinctBarValues, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($invalidBarValues)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="empty($invalidBarValues)">
               <xsl:attribute name="id">BR-FR-31_BT-22</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-31_BT-22] : La valeur d'une note de code sujet « BAR » (BT-22) doit être l'une des suivantes : <xsl:text/>
                  <xsl:value-of select="string-join($barTreatmentCodes, ', ')"/>
                  <xsl:text/>. Valeur(s) non autorisée(s) : <xsl:text/>
                  <xsl:value-of select="string-join($invalidBarValues, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$barParamValue = '' or $barParamValue = $barTreatmentCodes"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="$barParamValue = '' or $barParamValue = $barTreatmentCodes">
               <xsl:attribute name="id">BR-FR-20_BT-21</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-20_BT-21] : Le paramètre de traitement fourni à la validation (bar) doit être l'une des valeurs suivantes : <xsl:text/>
                  <xsl:value-of select="string-join($barTreatmentCodes, ', ')"/>
                  <xsl:text/>. Valeur reçue : "<xsl:text/>
                  <xsl:value-of select="$barParamValue"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($barSource = 'NOTE'         and $barParamValue = $barTreatmentCodes         and count($distinctBarValues) = 1         and $barNoteValue = $barTreatmentCodes)         or $barParamValue = $barNoteValue"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($barSource = 'NOTE' and $barParamValue = $barTreatmentCodes and count($distinctBarValues) = 1 and $barNoteValue = $barTreatmentCodes) or $barParamValue = $barNoteValue">
               <xsl:attribute name="id">BR-FR-20_BAR-MISMATCH</xsl:attribute>
               <xsl:attribute name="flag">warning</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-20_BAR-MISMATCH] : Le traitement indiqué par la note BAR de la facture (BT-22 : « <xsl:text/>
                  <xsl:value-of select="$barNoteValue"/>
                  <xsl:text/> ») diffère du paramètre de validation (« <xsl:text/>
                  <xsl:value-of select="$barParamValue"/>
                  <xsl:text/> »). La valeur de la note est retenue pour les contrôles (BR-FR-11, BR-FR-16, BR-FR-21/22).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($barTreatment = 'B2B')         or ($isSelfBilled         or ($buyerID != ''         and starts-with(normalize-space($buyerEndpoint), $buyerID)         and normalize-space($buyerEndpoint/@schemeID) = '0225'))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($barTreatment = 'B2B') or ($isSelfBilled or ($buyerID != '' and starts-with(normalize-space($buyerEndpoint), $buyerID) and normalize-space($buyerEndpoint/@schemeID) = '0225'))">
               <xsl:attribute name="id">BR-FR-21_BT-49</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-21_BT-49] : Si le traitement est BAR/B2B et que le type de document (BT-3 : <xsl:text/>
                  <xsl:value-of select="$typeCode"/>
                  <xsl:text/>) n'est pas un type autofacturé (<xsl:text/>
                  <xsl:value-of select="string-join($selfBilledTypeCodes, ', ')"/>
                  <xsl:text/>), l'adresse électronique de l'acheteur (BT-49) doit commencer par son SIREN (BT-47) et son schéma (BT-49-1) doit être "0225". Valeurs actuelles : BT-49 = "<xsl:text/>
                  <xsl:value-of select="normalize-space($buyerEndpoint)"/>
                  <xsl:text/>", BT-49-1 = "<xsl:text/>
                  <xsl:value-of select="normalize-space($buyerEndpoint/@schemeID)"/>
                  <xsl:text/>", SIREN = "<xsl:text/>
                  <xsl:value-of select="$buyerID"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($barTreatment = 'B2B')         or (not($isSelfBilled)         or ($sellerID != ''         and starts-with(normalize-space($sellerEndpoint), $sellerID)         and normalize-space($sellerEndpoint/@schemeID) = '0225'))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($barTreatment = 'B2B') or (not($isSelfBilled) or ($sellerID != '' and starts-with(normalize-space($sellerEndpoint), $sellerID) and normalize-space($sellerEndpoint/@schemeID) = '0225'))">
               <xsl:attribute name="id">BR-FR-22_BT-34</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-22_BT-34] : Si le traitement est BAR/B2B et que le type de document (BT-3 : <xsl:text/>
                  <xsl:value-of select="$typeCode"/>
                  <xsl:text/>) est un type autofacturé (<xsl:text/>
                  <xsl:value-of select="string-join($selfBilledTypeCodes, ', ')"/>
                  <xsl:text/>), l'adresse électronique du vendeur (BT-34) doit commencer par son SIREN (BT-30) et son schéma (BT-34-1) doit être "0225". Valeurs actuelles : BT-34 = "<xsl:text/>
                  <xsl:value-of select="normalize-space($sellerEndpoint)"/>
                  <xsl:text/>", BT-34-1 = "<xsl:text/>
                  <xsl:value-of select="normalize-space($sellerEndpoint/@schemeID)"/>
                  <xsl:text/>", SIREN = "<xsl:text/>
                  <xsl:value-of select="$sellerID"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($typeCode = '262')         or ($contractRef != '' and $periodStart != '' and $periodEnd != '')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($typeCode = '262') or ($contractRef != '' and $periodStart != '' and $periodEnd != '')">
               <xsl:attribute name="id">BR-FR-CO-03_BT-3</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-03_BT-3] : Pour un avoir remise globale (BT-3 = 262), le numéro de contrat (BT-12) et la période de facturation (BT-73, BT-74) sont obligatoires. Valeurs actuelles : BT-12 = "<xsl:text/>
                  <xsl:value-of select="$contractRef"/>
                  <xsl:text/>", période = "<xsl:text/>
                  <xsl:value-of select="$periodStart"/>
                  <xsl:text/>" à "<xsl:text/>
                  <xsl:value-of select="$periodEnd"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isCorrective)         or (count($references) = 1)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isCorrective) or (count($references) = 1)">
               <xsl:attribute name="id">BR-FR-CO-04_BT-25</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-04_BT-25] : Si le type de facture (BT-3 : <xsl:text/>
                  <xsl:value-of select="$typeCode"/>
                  <xsl:text/>) est une facture rectificative (<xsl:text/>
                  <xsl:value-of select="string-join($correctiveTypeCodes, ', ')"/>
                  <xsl:text/>), une et une seule référence à une facture antérieure (BG-3) doit être présente. Nombre trouvé : <xsl:text/>
                  <xsl:value-of select="count($references)"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isCorrective)         or (count($references) != 1         or (normalize-space($references/ram:IssuerAssignedID) != ''         and normalize-space($references/ram:FormattedIssueDateTime/qdt:DateTimeString) != ''))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isCorrective) or (count($references) != 1 or (normalize-space($references/ram:IssuerAssignedID) != '' and normalize-space($references/ram:FormattedIssueDateTime/qdt:DateTimeString) != ''))">
               <xsl:attribute name="id">BR-FR-CO-04_BT-26</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-04_BT-26] : Pour une facture rectificative (BT-3 : <xsl:text/>
                  <xsl:value-of select="$typeCode"/>
                  <xsl:text/>), la référence à la facture antérieure doit comprendre son numéro (BT-25) et sa date (BT-26). Valeurs actuelles : BT-25 = "<xsl:text/>
                  <xsl:value-of select="normalize-space($references/ram:IssuerAssignedID)"/>
                  <xsl:text/>", BT-26 = "<xsl:text/>
                  <xsl:value-of select="normalize-space($references/ram:FormattedIssueDateTime/qdt:DateTimeString)"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($needsPriorRef)         or ($hasHeaderRef or empty($linesWithoutRef))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($needsPriorRef) or ($hasHeaderRef or empty($linesWithoutRef))">
               <xsl:attribute name="id">BR-FR-CO-05_BT-3</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-05_BT-3] : Si le type de facture (BT-3 : <xsl:text/>
                  <xsl:value-of select="$typeCode"/>
                  <xsl:text/>) est un avoir (<xsl:text/>
                  <xsl:value-of select="string-join($priorRefCreditNoteTypeCodes, ', ')"/>
                  <xsl:text/>), alors soit une référence à une facture antérieure (BT-25) avec sa date (BT-26) doit être présente au niveau en-tête, soit chaque ligne DETAIL (BG-25) doit contenir une référence à une facture antérieure (EXT-FR-FE-136) avec sa date (EXT-FR-FE-138). Aucune référence en en-tête ; ligne(s) sans référence antérieure complète : <xsl:text/>
                  <xsl:value-of select="string-join($linesWithoutRef/ram:AssociatedDocumentLineDocument/normalize-space(ram:LineID), ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(not($typeCode = $prePaymentTypeCodes or $cadreDeFacturation = $paidCdfCodes))         or (empty($earlyDueDates))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(not($typeCode = $prePaymentTypeCodes or $cadreDeFacturation = $paidCdfCodes)) or (empty($earlyDueDates))">
               <xsl:attribute name="id">BR-FR-CO-07_BT-9</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-07_BT-9] : La date d'échéance (BT-9) doit être postérieure ou égale à la date de facture (BT-2 : <xsl:text/>
                  <xsl:value-of select="$issueDate"/>
                  <xsl:text/>), sauf si le type de document (BT-3) est un acompte (<xsl:text/>
                  <xsl:value-of select="string-join($prePaymentTypeCodes, ', ')"/>
                  <xsl:text/>) ou si le cadre de facturation (BT-23) est <xsl:text/>
                  <xsl:value-of select="string-join($paidCdfCodes, ', ')"/>
                  <xsl:text/>. Date(s) d'échéance antérieure(s) : <xsl:text/>
                  <xsl:value-of select="string-join($earlyDueDates/normalize-space(.), ', ')"/>
                  <xsl:text/>. Type : "<xsl:text/>
                  <xsl:value-of select="$typeCode"/>
                  <xsl:text/>", cadre : "<xsl:text/>
                  <xsl:value-of select="$cadreDeFacturation"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($cadreDeFacturation = $finalInvCdfCodes)         or (not($typeCode = $prePaymentTypeCodes))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($cadreDeFacturation = $finalInvCdfCodes) or (not($typeCode = $prePaymentTypeCodes))">
               <xsl:attribute name="id">BR-FR-CO-08_BT-23</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-08_BT-23] : Si le cadre de facturation (BT-23) est <xsl:text/>
                  <xsl:value-of select="string-join($finalInvCdfCodes, ', ')"/>
                  <xsl:text/> (facture définitive après acompte), le type de document (BT-3) ne peut pas être une facture ou un avoir d'acompte (<xsl:text/>
                  <xsl:value-of select="string-join($prePaymentTypeCodes, ', ')"/>
                  <xsl:text/>). Valeurs actuelles : BT-23 = "<xsl:text/>
                  <xsl:value-of select="$cadreDeFacturation"/>
                  <xsl:text/>", BT-3 = "<xsl:text/>
                  <xsl:value-of select="$typeCode"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($cadreDeFacturation = $paidCdfCodes)         or (exists($paid) and exists($total) and exists($rounding) and $total = $paid - $rounding)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($cadreDeFacturation = $paidCdfCodes) or (exists($paid) and exists($total) and exists($rounding) and $total = $paid - $rounding)">
               <xsl:attribute name="id">BR-FR-CO-09_BT-23-1</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-09_BT-23-1] : Si le cadre de facturation (BT-23 : <xsl:text/>
                  <xsl:value-of select="$cadreDeFacturation"/>
                  <xsl:text/>) est <xsl:text/>
                  <xsl:value-of select="string-join($paidCdfCodes, ', ')"/>
                  <xsl:text/> (facture déjà payée), le montant total TTC (BT-112) doit être égal au montant déjà payé (BT-113) diminué du montant d'arrondi (BT-114). Valeurs actuelles : BT-112 = "<xsl:text/>
                  <xsl:value-of select="if (empty($totalNode)) then 'absent' else normalize-space($totalNode)"/>
                  <xsl:text/>", BT-113 = "<xsl:text/>
                  <xsl:value-of select="if (empty($paidNode)) then 'absent' else normalize-space($paidNode)"/>
                  <xsl:text/>", BT-114 = "<xsl:text/>
                  <xsl:value-of select="if (empty($roundingNode)) then '0 (absent)' else normalize-space($roundingNode)"/>
                  <xsl:text/>"<xsl:text/>
                  <xsl:value-of select="if (exists($paid) and exists($rounding)) then concat(', BT-113 - BT-114 = ', string($paid - $rounding)) else ''"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($cadreDeFacturation = $paidCdfCodes)         or (exists($payable) and $payable = 0)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($cadreDeFacturation = $paidCdfCodes) or (exists($payable) and $payable = 0)">
               <xsl:attribute name="id">BR-FR-CO-09_BT-23-2</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-09_BT-23-2] : Si le cadre de facturation (BT-23 : <xsl:text/>
                  <xsl:value-of select="$cadreDeFacturation"/>
                  <xsl:text/>) est <xsl:text/>
                  <xsl:value-of select="string-join($paidCdfCodes, ', ')"/>
                  <xsl:text/>, le montant net à payer (BT-115) doit être égal à 0. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="if (empty($payableNode)) then 'absent' else normalize-space($payableNode)"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($cadreDeFacturation = $paidCdfCodes)         or (exists($dueDates))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($cadreDeFacturation = $paidCdfCodes) or (exists($dueDates))">
               <xsl:attribute name="id">BR-FR-CO-09_BT-23-3</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-09_BT-23-3] : Si le cadre de facturation (BT-23 : <xsl:text/>
                  <xsl:value-of select="$cadreDeFacturation"/>
                  <xsl:text/>) est <xsl:text/>
                  <xsl:value-of select="string-join($paidCdfCodes, ', ')"/>
                  <xsl:text/>, la date d'échéance (BT-9) doit être renseignée et correspondre à la date de paiement.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(not($invCurrency = ('', 'EUR')))         or ($accCurrency = 'EUR' and exists($taxAmountEUR))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(not($invCurrency = ('', 'EUR'))) or ($accCurrency = 'EUR' and exists($taxAmountEUR))">
               <xsl:attribute name="id">BR-FR-CO-12_BT-5</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-12_BT-5] : Si la devise de facture (BT-5) est différente de EUR, la devise de comptabilisation (BT-6) doit être EUR et le montant de TVA en devise de comptabilisation (BT-111, currencyID EUR) doit être renseigné. Valeurs actuelles : BT-5 = "<xsl:text/>
                  <xsl:value-of select="$invCurrency"/>
                  <xsl:text/>", BT-6 = "<xsl:text/>
                  <xsl:value-of select="$accCurrency"/>
                  <xsl:text/>", BT-111 = "<xsl:text/>
                  <xsl:value-of select="string-join($taxAmountEUR/normalize-space(.), ', ')"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($hasAUID or $isAUMember)         or ($hasAUID)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($hasAUID or $isAUMember) or ($hasAUID)">
               <xsl:attribute name="id">BR-FR-CO-13_BT-29-1</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-13_BT-29-1] : La note de code sujet TXD (BT-21) vaut "MEMBRE_ASSUJETTI_UNIQUE" : l'identifiant de l'assujetti unique doit être présent en BT-29 avec le schéma 0231 (BT-29-1).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($hasAUID or $isAUMember)         or ($isAUMember)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($hasAUID or $isAUMember) or ($isAUMember)">
               <xsl:attribute name="id">BR-FR-CO-14_BT-29-1</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-14_BT-29-1] : Le vendeur a un identifiant avec le schéma 0231 (BT-29-1, membre d'un assujetti unique) : une note de code sujet TXD (BT-21) avec le texte "MEMBRE_ASSUJETTI_UNIQUE" (BT-22) doit être présente. Note TXD actuelle : <xsl:text/>
                  <xsl:value-of select="if ($txdValue = '') then 'absente' else concat('&#34;', $txdValue, '&#34;')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($hasAUID or $isAUMember)         or ($taxRepVAT != '')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($hasAUID or $isAUMember) or ($taxRepVAT != '')">
               <xsl:attribute name="id">BR-FR-CO-15_BT-29-1</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-15_BT-29-1] : Le vendeur est membre d'un assujetti unique : le représentant fiscal (BG-11) doit être présent avec le numéro de TVA de l'assujetti unique (BT-63). Situation actuelle : <xsl:text/>
                  <xsl:value-of select="if (empty($taxRep)) then 'représentant fiscal (BG-11) absent' else if (empty($taxRepVATNodes)) then 'numéro de TVA (BT-63) absent' else 'numéro de TVA (BT-63) vide'"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M65"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:ExchangedDocument"
                 priority="1002"
                 mode="M65">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:ExchangedDocument"/>
      <xsl:variable name="notes" select="ram:IncludedNote"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="exists($notes[normalize-space(ram:SubjectCode) = 'PMT'])"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="exists($notes[normalize-space(ram:SubjectCode) = 'PMT'])">
               <xsl:attribute name="id">BR-FR-05_BT-22_PMT</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-05_BT-22_PMT] : La mention relative aux frais de recouvrement (code PMT) est absente. Elle est obligatoire dans les notes (BG-1).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="exists($notes[normalize-space(ram:SubjectCode) = 'PMD'])"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="exists($notes[normalize-space(ram:SubjectCode) = 'PMD'])">
               <xsl:attribute name="id">BR-FR-05_BT-22_PMD</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-05_BT-22_PMD] : La mention relative aux pénalités de retard (code PMD) est absente. Elle est obligatoire dans les notes (BG-1).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="exists($notes[normalize-space(ram:SubjectCode) = 'AAB'])"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="exists($notes[normalize-space(ram:SubjectCode) = 'AAB'])">
               <xsl:attribute name="id">BR-FR-05_BT-22_AAB</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-05_BT-22_AAB] : La mention relative à l’escompte ou à son absence (code AAB) est absente. Elle est obligatoire dans les notes (BG-1).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="count($notes[normalize-space(ram:SubjectCode) = 'PMT']) le 1"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="count($notes[normalize-space(ram:SubjectCode) = 'PMT']) le 1">
               <xsl:attribute name="id">BR-FR-06_BT-21_PMT</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-06_BT-21_PMT] : Le code sujet PMT (indemnité forfaitaire pour frais de recouvrement) ne doit apparaître qu'une seule fois dans les notes (BG-1).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="count($notes[normalize-space(ram:SubjectCode) = 'PMD']) le 1"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="count($notes[normalize-space(ram:SubjectCode) = 'PMD']) le 1">
               <xsl:attribute name="id">BR-FR-06_BT-21_PMD</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-06_BT-21_PMD] : Le code sujet PMD (pénalités de retard) ne doit apparaître qu'une seule fois dans les notes (BG-1).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="count($notes[normalize-space(ram:SubjectCode) = 'AAB']) le 1"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="count($notes[normalize-space(ram:SubjectCode) = 'AAB']) le 1">
               <xsl:attribute name="id">BR-FR-06_BT-21_AAB</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-06_BT-21_AAB] : Le code sujet AAB (mention d’escompte ou d’absence d’escompte) ne doit apparaître qu'une seule fois dans les notes (BG-1).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="count($notes[normalize-space(ram:SubjectCode) = 'TXD']) le 1"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="count($notes[normalize-space(ram:SubjectCode) = 'TXD']) le 1">
               <xsl:attribute name="id">BR-FR-06_BT-21_TXD</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-06_BT-21_TXD] : Le code sujet TXD (mention de taxe) ne doit apparaître qu'une seule fois dans les notes (BG-1).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M65"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction"
                 priority="1001"
                 mode="M65">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction"/>
      <xsl:variable name="topGroups"
                    select="if ($isSpecialContract) then ram:IncludedSupplyChainTradeLineItem[normalize-space(ram:AssociatedDocumentLineDocument/ram:LineStatusReasonCode) = 'GROUP'         and normalize-space(ram:AssociatedDocumentLineDocument/ram:ParentLineID) = ''] else ()"/>
      <xsl:variable name="lineSellerIDs"
                    select="(for $l in $topGroups return normalize-space(($l/ram:SpecifiedLineTradeAgreement/ram:ItemSellerTradeParty/ram:SpecifiedLegalOrganization/ram:ID)[1]))[. != '']"/>
      <xsl:variable name="topGroupAFL"
                    select="for $l in $topGroups return normalize-space(($l/ram:SpecifiedLineTradeSettlement/ram:AdditionalReferencedDocument[normalize-space(ram:ReferenceTypeCode) = 'AFL' and normalize-space(ram:TypeCode) = '130']/ram:IssuerAssignedID[normalize-space(.) != ''])[1])"/>
      <xsl:variable name="duplicateAFL"
                    select="for $v in distinct-values($topGroupAFL[. != '']) return $v[count(index-of($topGroupAFL, $v)) gt 1]"/>
      <xsl:variable name="sellerGroups"
                    select="$topGroups[normalize-space((ram:SpecifiedLineTradeAgreement/ram:ItemSellerTradeParty/ram:SpecifiedLegalOrganization/ram:ID)[1]) = $sellerID]"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialContractMV)         or (exists(ram:IncludedSupplyChainTradeLineItem[normalize-space(ram:AssociatedDocumentLineDocument/ram:LineStatusReasonCode) = 'GROUP'         and normalize-space(ram:AssociatedDocumentLineDocument/ram:ParentLineID) = '']))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialContractMV) or (exists(ram:IncludedSupplyChainTradeLineItem[normalize-space(ram:AssociatedDocumentLineDocument/ram:LineStatusReasonCode) = 'GROUP' and normalize-space(ram:AssociatedDocumentLineDocument/ram:ParentLineID) = '']))">
               <xsl:attribute name="id">BR-FR-MV-02_EXT-FR-FE-163</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-02_EXT-FR-FE-163] : Lorsque le cadre de facturation (BT-23) est S8, B8 ou M8 (ici : <xsl:text/>
                  <xsl:value-of select="$cadreDeFacturation"/>
                  <xsl:text/>), la facture doit contenir au moins une ligne (BG-25) avec le sous-type de ligne (EXT-FR-FE-163) égal à "GROUP" et sans identifiant de ligne parent (EXT-FR-FE-162).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialContractBD)         or (count($topGroups) = 2)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialContractBD) or (count($topGroups) = 2)">
               <xsl:attribute name="id">BR-FR-BD-02_EXT-FR-FE-163</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-BD-02_EXT-FR-FE-163] : Lorsque le cadre de facturation (BT-23) est S9, B9 ou M9, la facture doit contenir exactement deux lignes (BG-25) de sous-type "GROUP" (EXT-FR-FE-163) sans identifiant de ligne parent (EXT-FR-FE-162). Nombre trouvé : <xsl:text/>
                  <xsl:value-of select="count($topGroups)"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialContractBD)         or (count($topGroups) != 2         or ($sellerID != '' and $buyerID != '' and $sellerID != $buyerID         and count($lineSellerIDs) = 2         and $sellerID = $lineSellerIDs         and $buyerID = $lineSellerIDs))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialContractBD) or (count($topGroups) != 2 or ($sellerID != '' and $buyerID != '' and $sellerID != $buyerID and count($lineSellerIDs) = 2 and $sellerID = $lineSellerIDs and $buyerID = $lineSellerIDs))">
               <xsl:attribute name="id">BR-FR-BD-02_GROUP-ROLES</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-BD-02_GROUP-ROLES] : Lorsque le cadre de facturation (BT-23) est S9, B9 ou M9, les identifiants légaux des vendeurs de ligne (EXT-FR-FE-167) des deux lignes GROUP sans parent doivent être celui du VENDEUR (BT-30 : "<xsl:text/>
                  <xsl:value-of select="$sellerID"/>
                  <xsl:text/>") et celui de l'ACHETEUR (BT-47 : "<xsl:text/>
                  <xsl:value-of select="$buyerID"/>
                  <xsl:text/>"). Valeurs trouvées : <xsl:text/>
                  <xsl:value-of select="string-join($lineSellerIDs, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialContract)         or ($sellerID = '' or empty($sellerGroups)         or exists($sellerGroups/ram:SpecifiedLineTradeSettlement/ram:AdditionalReferencedDocument[normalize-space(ram:ReferenceTypeCode) = 'AFL' and normalize-space(ram:TypeCode) = '130' and normalize-space(ram:IssuerAssignedID) = $invoiceID]))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialContract) or ($sellerID = '' or empty($sellerGroups) or exists($sellerGroups/ram:SpecifiedLineTradeSettlement/ram:AdditionalReferencedDocument[normalize-space(ram:ReferenceTypeCode) = 'AFL' and normalize-space(ram:TypeCode) = '130' and normalize-space(ram:IssuerAssignedID) = $invoiceID]))">
               <xsl:attribute name="id">BR-FR-MV-11_BT-128</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-11_BT-128] : Lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9 et que le vendeur principal (BT-30 : "<xsl:text/>
                  <xsl:value-of select="$sellerID"/>
                  <xsl:text/>") dispose d'un groupe de lignes, au moins une de ses lignes GROUP sans parent (lignes <xsl:text/>
                  <xsl:value-of select="string-join($sellerGroups/ram:AssociatedDocumentLineDocument/ram:LineID, ', ')"/>
                  <xsl:text/>) doit avoir un numéro de facture à la ligne (BT-128, AFL) égal au numéro de facture (BT-1 : "<xsl:text/>
                  <xsl:value-of select="$invoiceID"/>
                  <xsl:text/>").
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialContract)         or (empty($duplicateAFL))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialContract) or (empty($duplicateAFL))">
               <xsl:attribute name="id">BR-FR-MV-12_BT-128</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-12_BT-128] : Lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9, les numéros de facture à la ligne (BT-128, AFL) des lignes GROUP sans parent doivent être uniques. Numéro(s) en double : <xsl:text/>
                  <xsl:value-of select="string-join($duplicateAFL, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M65"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement"
                 priority="1000"
                 mode="M65">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement"/>
      <xsl:variable name="objects"
                    select="ram:AdditionalReferencedDocument[normalize-space(ram:TypeCode) = '130']"/>
      <xsl:variable name="afl"
                    select="$objects[normalize-space(ram:ReferenceTypeCode) = 'AFL']"/>
      <xsl:variable name="avv"
                    select="$objects[normalize-space(ram:ReferenceTypeCode) = 'AVV']"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="count($afl) le 1 and count($avv) le 1"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="count($afl) le 1 and count($avv) le 1">
               <xsl:attribute name="id">BR-FR-29_BT-18</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-29_BT-18] : Parmi les identifiants d'objets facturés (BT-18), les schémas d'identification (BT-18-1) "AFL" et "AVV" ne doivent être présents qu'une seule fois chacun. Actuellement : AFL = <xsl:text/>
                  <xsl:value-of select="count($afl)"/>
                  <xsl:text/> occurrence(s) (<xsl:text/>
                  <xsl:value-of select="string-join($afl/normalize-space(ram:IssuerAssignedID), ', ')"/>
                  <xsl:text/>), AVV = <xsl:text/>
                  <xsl:value-of select="count($avv)"/>
                  <xsl:text/> occurrence(s) (<xsl:text/>
                  <xsl:value-of select="string-join($avv/normalize-space(ram:IssuerAssignedID), ', ')"/>
                  <xsl:text/>).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($afl[normalize-space(ram:IssuerAssignedID) = ''])"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty($afl[normalize-space(ram:IssuerAssignedID) = ''])">
               <xsl:attribute name="id">BR-FR-29_AFL</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-29_AFL] : L'identifiant d'objet facturé (BT-18) de schéma "AFL" ne doit pas être vide.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($avv[normalize-space(ram:IssuerAssignedID) = ''])"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty($avv[normalize-space(ram:IssuerAssignedID) = ''])">
               <xsl:attribute name="id">BR-FR-29_AVV</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-29_AVV] : L'identifiant d'objet facturé (BT-18) de schéma "AVV" ne doit pas être vide.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M65"/>
   </xsl:template>
   <xsl:template match="text()" priority="-1" mode="M65"/>
   <xsl:template match="@*|node()" priority="-2" mode="M65">
      <xsl:apply-templates select="*" mode="M65"/>
   </xsl:template>
   <!--PATTERN BR-FR-LIGNESBR-FR — Règles de niveau ligne (BG-25) et attributs d'article (BG-32)-->
   <svrl:text xmlns:svrl="http://purl.oclc.org/dsdl/svrl">BR-FR — Règles de niveau ligne (BG-25) et attributs d'article (BG-32)</svrl:text>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem"
                 priority="1003"
                 mode="M66">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem"/>
      <xsl:variable name="lineID"
                    select="normalize-space(ram:AssociatedDocumentLineDocument/ram:LineID)"/>
      <xsl:variable name="grouplineID" select="$lineID"/>
      <xsl:variable name="isTopGroup"
                    select="normalize-space(ram:AssociatedDocumentLineDocument/ram:LineStatusReasonCode) = 'GROUP'         and normalize-space(ram:AssociatedDocumentLineDocument/ram:ParentLineID) = ''"/>
      <xsl:variable name="isSpecialTopGroup" select="$isSpecialContract and $isTopGroup"/>
      <xsl:variable name="objects"
                    select="ram:SpecifiedLineTradeSettlement/ram:AdditionalReferencedDocument[normalize-space(ram:TypeCode) = '130']"/>
      <xsl:variable name="afl"
                    select="$objects[normalize-space(ram:ReferenceTypeCode) = 'AFL']"/>
      <xsl:variable name="avv"
                    select="$objects[normalize-space(ram:ReferenceTypeCode) = 'AVV']"/>
      <xsl:variable name="lineSeller"
                    select="ram:SpecifiedLineTradeAgreement/ram:ItemSellerTradeParty"/>
      <xsl:variable name="taxTotals"
                    select="ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeSettlementLineMonetarySummation/ram:TaxTotalAmount"/>
      <xsl:variable name="docRefs130"
                    select="ram:SpecifiedLineTradeSettlement/ram:AdditionalReferencedDocument[normalize-space(ram:TypeCode) = '130']"/>
      <xsl:variable name="groupAmountNode"
                    select="(ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeSettlementLineMonetarySummation/ram:LineTotalAmount)[1]"/>
      <xsl:variable name="groupAmount"
                    select="$groupAmountNode[. castable as xs:decimal]/xs:decimal(.)"/>
      <xsl:variable name="sublines"
                    select="if ($isSpecialTopGroup) then key('childLinesByParent', $grouplineID)         [normalize-space(ram:AssociatedDocumentLineDocument/ram:LineStatusReasonCode) = ('DETAIL', 'GROUP')] else ()"/>
      <xsl:variable name="subAmounts"
                    select="$sublines/ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeSettlementLineMonetarySummation/ram:LineTotalAmount[. castable as xs:decimal]/xs:decimal(.)"/>
      <xsl:variable name="sumsubline" select="sum($subAmounts)"/>
      <xsl:variable name="numberline" select="count($sublines)"/>
      <xsl:variable name="tolerance" select="$minorCurrencyUnit * max((1, $numberline))"/>
      <xsl:variable name="gap"
                    select="if (empty($groupAmount)) then () else round(abs($groupAmount - $sumsubline) div $minorCurrencyUnit) * $minorCurrencyUnit"/>
      <xsl:variable name="parentlineID"
                    select="normalize-space(ram:AssociatedDocumentLineDocument/ram:ParentLineID)"/>
      <xsl:variable name="parentLine"
                    select="if (not($isSpecialContract) or $parentlineID = '') then () else key('lineByID', $parentlineID)[1]"/>
      <xsl:variable name="isDetail"
                    select="normalize-space(ram:AssociatedDocumentLineDocument/ram:LineStatusReasonCode) = 'DETAIL'"/>
      <xsl:variable name="lineSellerLegalID"
                    select="normalize-space((ram:SpecifiedLineTradeAgreement/ram:ItemSellerTradeParty/ram:SpecifiedLegalOrganization/ram:ID)[1])"/>
      <xsl:variable name="parentLineSellerLegalID"
                    select="normalize-space(($parentLine/ram:SpecifiedLineTradeAgreement/ram:ItemSellerTradeParty/ram:SpecifiedLegalOrganization/ram:ID)[1])"/>
      <xsl:variable name="numfact"
                    select="normalize-space((ram:SpecifiedLineTradeSettlement/ram:AdditionalReferencedDocument[normalize-space(ram:ReferenceTypeCode) = 'AFL' and normalize-space(ram:TypeCode) = '130']/ram:IssuerAssignedID[normalize-space(.) != ''])[1])"/>
      <xsl:variable name="numfactparent"
                    select="normalize-space(($parentLine/ram:SpecifiedLineTradeSettlement/ram:AdditionalReferencedDocument[normalize-space(ram:ReferenceTypeCode) = 'AFL' and normalize-space(ram:TypeCode) = '130']/ram:IssuerAssignedID[normalize-space(.) != ''])[1])"/>
      <xsl:variable name="exemptionReason"
                    select="normalize-space((ram:SpecifiedLineTradeSettlement/ram:ApplicableTradeTax/ram:ExemptionReason)[1])"/>
      <xsl:variable name="summation"
                    select="(ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeSettlementLineMonetarySummation)[1]"/>
      <xsl:variable name="lineVAT"
                    select="($summation/ram:TaxTotalAmount[normalize-space(@currencyID) = $invCurrency][. castable as xs:decimal])[1]/xs:decimal(.)"/>
      <xsl:variable name="vatBreakdowns"
                    select="if (not($isSpecialTopGroup) or $numfact = '') then () else ../ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax[normalize-space(ram:TypeCode) = 'VAT'         and starts-with(normalize-space(ram:ExemptionReason), concat('#', $numfact, '#'))]"/>
      <xsl:variable name="sumvat"
                    select="sum($vatBreakdowns/ram:CalculatedAmount[. castable as xs:decimal]/xs:decimal(.))"/>
      <xsl:variable name="toleranceVAT"
                    select="$minorCurrencyUnit * max((1, count($vatBreakdowns)))"/>
      <xsl:variable name="gapVAT"
                    select="if (empty($lineVAT)) then () else round(abs($lineVAT - $sumvat) div $minorCurrencyUnit) * $minorCurrencyUnit"/>
      <xsl:variable name="grandTotalNode" select="($summation/ram:GrandTotalAmount)[1]"/>
      <xsl:variable name="grandTotal"
                    select="$grandTotalNode[. castable as xs:decimal]/xs:decimal(.)"/>
      <xsl:variable name="lineHT"
                    select="($summation/ram:LineTotalAmount[. castable as xs:decimal])[1]/xs:decimal(.)"/>
      <xsl:variable name="nbligne" select="count($sublines)"/>
      <xsl:variable name="toleranceTTC" select="$minorCurrencyUnit * max((1, $nbligne))"/>
      <xsl:variable name="gapTTC"
                    select="if (empty($grandTotal) or empty($lineHT) or empty($lineVAT)) then ()         else round(abs($grandTotal - $lineHT - $lineVAT) div $minorCurrencyUnit) * $minorCurrencyUnit"/>
      <xsl:variable name="refsWithID"
                    select="ram:SpecifiedLineTradeSettlement/ram:InvoiceReferencedDocument[normalize-space(ram:IssuerAssignedID) != '']"/>
      <xsl:variable name="refsWithoutDate"
                    select="$refsWithID[normalize-space(ram:FormattedIssueDateTime/qdt:DateTimeString) = '']"/>
      <xsl:variable name="hasID" select="exists($refsWithID)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="count($afl) le 1 and count($avv) le 1"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="count($afl) le 1 and count($avv) le 1">
               <xsl:attribute name="id">BR-FR-30_BT-128</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-30_BT-128] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : parmi les identifiants d'objets facturés à la ligne (BT-128), les schémas d'identification (BT-128-1) "AFL" et "AVV" ne doivent être présents qu'une seule fois chacun. Actuellement : AFL = <xsl:text/>
                  <xsl:value-of select="count($afl)"/>
                  <xsl:text/> occurrence(s) (<xsl:text/>
                  <xsl:value-of select="string-join($afl/normalize-space(ram:IssuerAssignedID), ', ')"/>
                  <xsl:text/>), AVV = <xsl:text/>
                  <xsl:value-of select="count($avv)"/>
                  <xsl:text/> occurrence(s) (<xsl:text/>
                  <xsl:value-of select="string-join($avv/normalize-space(ram:IssuerAssignedID), ', ')"/>
                  <xsl:text/>).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($afl[normalize-space(ram:IssuerAssignedID) = ''])"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty($afl[normalize-space(ram:IssuerAssignedID) = ''])">
               <xsl:attribute name="id">BR-FR-30_AFL</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-30_AFL] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : l'identifiant d'objet facturé à la ligne (BT-128) de schéma "AFL" ne doit pas être vide.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($avv[normalize-space(ram:IssuerAssignedID) = ''])"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty($avv[normalize-space(ram:IssuerAssignedID) = ''])">
               <xsl:attribute name="id">BR-FR-30_AVV</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-30_AVV] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : l'identifiant d'objet facturé à la ligne (BT-128) de schéma "AVV" ne doit pas être vide.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialContract)         or (normalize-space((ram:AssociatedDocumentLineDocument/ram:LineStatusReasonCode)[1]) != '')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialContract) or (normalize-space((ram:AssociatedDocumentLineDocument/ram:LineStatusReasonCode)[1]) != '')">
               <xsl:attribute name="id">BR-FR-MV-01_EXT-FR-FE-163</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-01_EXT-FR-FE-163] : Lorsque le cadre de facturation (BT-23 : <xsl:text/>
                  <xsl:value-of select="$cadreDeFacturation"/>
                  <xsl:text/>) est S8, B8, M8, S9, B9 ou M9, chaque ligne (BG-25) doit contenir un sous-type de ligne (EXT-FR-FE-163). Ligne <xsl:text/>
                  <xsl:value-of select="normalize-space((ram:AssociatedDocumentLineDocument/ram:LineID)[1])"/>
                  <xsl:text/> : sous-type absent ou vide.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialTopGroup)         or (exists($lineSeller/ram:Name[normalize-space(.) != '']))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialTopGroup) or (exists($lineSeller/ram:Name[normalize-space(.) != '']))">
               <xsl:attribute name="id">BR-FR-MV-03_EXT-FR-FE-164</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-03_EXT-FR-FE-164] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9 et que la ligne est de type GROUP sans parent, le nom du vendeur de ligne (EXT-FR-FE-164) doit être renseigné.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialTopGroup)         or (exists($lineSeller/ram:SpecifiedLegalOrganization/ram:ID[normalize-space(.) != '']))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialTopGroup) or (exists($lineSeller/ram:SpecifiedLegalOrganization/ram:ID[normalize-space(.) != '']))">
               <xsl:attribute name="id">BR-FR-MV-03_EXT-FR-FE-167</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-03_EXT-FR-FE-167] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9 et que la ligne est de type GROUP sans parent, l'identifiant légal du vendeur de ligne (EXT-FR-FE-167) doit être renseigné.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialTopGroup)         or (exists($lineSeller/ram:PostalTradeAddress/ram:CountryID[normalize-space(.) != '']))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialTopGroup) or (exists($lineSeller/ram:PostalTradeAddress/ram:CountryID[normalize-space(.) != '']))">
               <xsl:attribute name="id">BR-FR-MV-03_EXT-FR-FE-177</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-03_EXT-FR-FE-177] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9 et que la ligne est de type GROUP sans parent, le code pays du vendeur de ligne (EXT-FR-FE-177) doit être renseigné.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialTopGroup)         or (exists($taxTotals[normalize-space(@currencyID) = $invCurrency][normalize-space(.) != '']))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialTopGroup) or (exists($taxTotals[normalize-space(@currencyID) = $invCurrency][normalize-space(.) != '']))">
               <xsl:attribute name="id">BR-FR-MV-03_EXT-FR-FE-181</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-03_EXT-FR-FE-181] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : pour une ligne GROUP sans parent, le montant total de TVA (EXT-FR-FE-181) doit être renseigné en devise de facture (BT-5 : <xsl:text/>
                  <xsl:value-of select="$invCurrency"/>
                  <xsl:text/>).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialTopGroup)         or ($accCurrency = '' or $accCurrency = $invCurrency         or exists($taxTotals[normalize-space(@currencyID) = $accCurrency][normalize-space(.) != '']))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialTopGroup) or ($accCurrency = '' or $accCurrency = $invCurrency or exists($taxTotals[normalize-space(@currencyID) = $accCurrency][normalize-space(.) != '']))">
               <xsl:attribute name="id">BR-FR-MV-03_EXT-FR-FE-182</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-03_EXT-FR-FE-182] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : pour une ligne GROUP sans parent, le montant total de TVA (EXT-FR-FE-182) doit être renseigné en devise de comptabilisation (BT-6 : <xsl:text/>
                  <xsl:value-of select="$accCurrency"/>
                  <xsl:text/>) lorsqu'elle est différente de la devise de facture (BT-5 : <xsl:text/>
                  <xsl:value-of select="$invCurrency"/>
                  <xsl:text/>).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialTopGroup)         or (exists($docRefs130[normalize-space(ram:ReferenceTypeCode) = 'AFL']/ram:IssuerAssignedID[normalize-space(.) != '']))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialTopGroup) or (exists($docRefs130[normalize-space(ram:ReferenceTypeCode) = 'AFL']/ram:IssuerAssignedID[normalize-space(.) != '']))">
               <xsl:attribute name="id">BR-FR-MV-03_BT-128_AFL</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-03_BT-128_AFL] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : pour une ligne GROUP sans parent, une valeur d'objet facturé (BT-128, TypeCode 130) avec identifiant de schéma (BT-128-1) = AFL doit être présente (numéro de sous-facture).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialTopGroup)         or (exists($docRefs130[normalize-space(ram:ReferenceTypeCode) = 'AVV']/ram:IssuerAssignedID[normalize-space(.) = $avvAllowedCodes]))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialTopGroup) or (exists($docRefs130[normalize-space(ram:ReferenceTypeCode) = 'AVV']/ram:IssuerAssignedID[normalize-space(.) = $avvAllowedCodes]))">
               <xsl:attribute name="id">BR-FR-MV-03_BT-128_AVV</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-03_BT-128_AVV] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : pour une ligne GROUP sans parent, une valeur d'objet facturé (BT-128, TypeCode 130) avec identifiant de schéma (BT-128-1) = AVV doit être présente et contenir un cadre de facturation parmi : <xsl:text/>
                  <xsl:value-of select="string-join($avvAllowedCodes, ', ')"/>
                  <xsl:text/>. Valeur(s) AVV trouvée(s) : <xsl:text/>
                  <xsl:value-of select="if (exists($docRefs130[normalize-space(ram:ReferenceTypeCode) = 'AVV'])) then string-join($docRefs130[normalize-space(ram:ReferenceTypeCode) = 'AVV']/normalize-space(ram:IssuerAssignedID), ', ') else 'aucune'"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialTopGroup)         or (exists($groupAmount))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialTopGroup) or (exists($groupAmount))">
               <xsl:attribute name="id">BR-FR-MV-05_BT-131</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-05_BT-131] : Ligne GROUP <xsl:text/>
                  <xsl:value-of select="$grouplineID"/>
                  <xsl:text/> : lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9, le total HT (BT-131) de la ligne GROUP sans parent doit être renseigné avec un montant valide. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$groupAmountNode"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialTopGroup)         or (empty($groupAmount) or $gap le $tolerance)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialTopGroup) or (empty($groupAmount) or $gap le $tolerance)">
               <xsl:attribute name="id">BR-FR-MV-05_EXT-FR-FE-BG-12</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
          [BR-FR-MV-05_EXT-FR-FE-BG-12] : Ligne GROUP <xsl:text/>
                  <xsl:value-of select="$grouplineID"/>
                  <xsl:text/> : total HT (BT-131) = <xsl:text/>
                  <xsl:value-of select="$groupAmount"/>
                  <xsl:text/>, somme des <xsl:text/>
                  <xsl:value-of select="$numberline"/>
                  <xsl:text/> ligne(s) enfant(s) DETAIL ou GROUP = <xsl:text/>
                  <xsl:value-of select="$sumsubline"/>
                  <xsl:text/>, écart arrondi = <xsl:text/>
                  <xsl:value-of select="$gap"/>
                  <xsl:text/>, tolérance = <xsl:text/>
                  <xsl:value-of select="$tolerance"/>
                  <xsl:text/>.
          Lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9, le total HT (BT-131) de la ligne GROUP doit être égal à la somme des totaux HT de ses lignes enfants DETAIL ou GROUP, avec une tolérance d'une unité monétaire minimale par ligne enfant (au moins une).
        </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialContract)         or ($lineSellerLegalID != '')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialContract) or ($lineSellerLegalID != '')">
               <xsl:attribute name="id">BR-FR-MV-06_EXT-FR-FE-167</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-06_EXT-FR-FE-167] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9, chaque ligne (BG-25) doit contenir un identifiant légal du vendeur de ligne (EXT-FR-FE-167).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialContract)         or ($lineSellerLegalID = '' or empty($parentLine) or $lineSellerLegalID = $parentLineSellerLegalID)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialContract) or ($lineSellerLegalID = '' or empty($parentLine) or $lineSellerLegalID = $parentLineSellerLegalID)">
               <xsl:attribute name="id">BR-FR-MV-06_EXT-FR-FE-167-PARENT</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-06_EXT-FR-FE-167-PARENT] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : l'identifiant légal du vendeur de ligne ("<xsl:text/>
                  <xsl:value-of select="$lineSellerLegalID"/>
                  <xsl:text/>") doit être identique à celui de sa ligne parent <xsl:text/>
                  <xsl:value-of select="$parentlineID"/>
                  <xsl:text/> ("<xsl:text/>
                  <xsl:value-of select="$parentLineSellerLegalID"/>
                  <xsl:text/>").
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialContract)         or ($numfact != '')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialContract) or ($numfact != '')">
               <xsl:attribute name="id">BR-FR-MV-07_BT-128</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-07_BT-128] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9, chaque ligne (BG-25) doit contenir un numéro de facture codifié AFL (BT-128 avec ReferenceTypeCode AFL et TypeCode 130).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialContract)         or ($numfact = '' or empty($parentLine) or $numfact = $numfactparent)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialContract) or ($numfact = '' or empty($parentLine) or $numfact = $numfactparent)">
               <xsl:attribute name="id">BR-FR-MV-07_BT-128-PARENT</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-07_BT-128-PARENT] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : le numéro de facture AFL ("<xsl:text/>
                  <xsl:value-of select="$numfact"/>
                  <xsl:text/>") doit être identique à celui de sa ligne parent <xsl:text/>
                  <xsl:value-of select="$parentlineID"/>
                  <xsl:text/> ("<xsl:text/>
                  <xsl:value-of select="$numfactparent"/>
                  <xsl:text/>").
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialContract)         or (not($isDetail) or $exemptionReason != '')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialContract) or (not($isDetail) or $exemptionReason != '')">
               <xsl:attribute name="id">BR-FR-MV-08_EXT-FR-FE-178</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-08_EXT-FR-FE-178] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9, chaque ligne DETAIL doit contenir un motif d'exonération de TVA en texte commençant par le numéro de sous-facture entre # (#numéro#).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialContract)         or (not($isDetail) or $exemptionReason = '' or $numfact = '' or starts-with($exemptionReason, concat('#', $numfact, '#')))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialContract) or (not($isDetail) or $exemptionReason = '' or $numfact = '' or starts-with($exemptionReason, concat('#', $numfact, '#')))">
               <xsl:attribute name="id">BR-FR-MV-08_BT-128</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-08_BT-128] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : le motif d'exonération de TVA ("<xsl:text/>
                  <xsl:value-of select="$exemptionReason"/>
                  <xsl:text/>") doit commencer par le numéro de sous-facture de la ligne entre # ("#<xsl:text/>
                  <xsl:value-of select="$numfact"/>
                  <xsl:text/>#").
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialTopGroup)         or ($numfact = '' or empty($lineVAT) or $gapVAT le $toleranceVAT)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialTopGroup) or ($numfact = '' or empty($lineVAT) or $gapVAT le $toleranceVAT)">
               <xsl:attribute name="id">BR-FR-MV-09_EXT-FR-FE-181</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-09_EXT-FR-FE-181] : Ligne GROUP <xsl:text/>
                  <xsl:value-of select="$grouplineID"/>
                  <xsl:text/> (sous-facture <xsl:text/>
                  <xsl:value-of select="$numfact"/>
                  <xsl:text/>) : total TVA de la ligne = <xsl:text/>
                  <xsl:value-of select="$lineVAT"/>
                  <xsl:text/>, somme des <xsl:text/>
                  <xsl:value-of select="count($vatBreakdowns)"/>
                  <xsl:text/> ventilation(s) TVA liée(s) = <xsl:text/>
                  <xsl:value-of select="$sumvat"/>
                  <xsl:text/>, écart arrondi = <xsl:text/>
                  <xsl:value-of select="$gapVAT"/>
                  <xsl:text/>, tolérance = <xsl:text/>
                  <xsl:value-of select="$toleranceVAT"/>
                  <xsl:text/>.
        Lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9, le montant total de TVA de la ligne GROUP (EXT-FR-FE-181) doit être égal à la somme des montants de TVA (BT-117) des ventilations dont le motif d'exonération (BT-120) commence par le numéro de sous-facture de la ligne (BT-128, AFL) entre #, avec une tolérance d'une unité monétaire minimale par ventilation (au moins une).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialTopGroup)         or (empty($grandTotalNode) or exists($grandTotal))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialTopGroup) or (empty($grandTotalNode) or exists($grandTotal))">
               <xsl:attribute name="id">BR-FR-MV-10_EXT-FR-FE-184-FORMAT</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-10_EXT-FR-FE-184-FORMAT] : Ligne GROUP <xsl:text/>
                  <xsl:value-of select="$grouplineID"/>
                  <xsl:text/> : le montant total avec TVA (EXT-FR-FE-184) est présent mais n'est pas un montant valide. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$grandTotalNode"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialTopGroup)         or (empty($gapTTC) or $gapTTC le $toleranceTTC)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialTopGroup) or (empty($gapTTC) or $gapTTC le $toleranceTTC)">
               <xsl:attribute name="id">BR-FR-MV-10_EXT-FR-FE-184</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-10_EXT-FR-FE-184] : Ligne GROUP <xsl:text/>
                  <xsl:value-of select="$grouplineID"/>
                  <xsl:text/> : TTC (EXT-FR-FE-184) = <xsl:text/>
                  <xsl:value-of select="$grandTotal"/>
                  <xsl:text/>, HT (BT-131) = <xsl:text/>
                  <xsl:value-of select="$lineHT"/>
                  <xsl:text/>, TVA (EXT-FR-FE-181) = <xsl:text/>
                  <xsl:value-of select="$lineVAT"/>
                  <xsl:text/>, écart arrondi = <xsl:text/>
                  <xsl:value-of select="$gapTTC"/>
                  <xsl:text/>, tolérance = <xsl:text/>
                  <xsl:value-of select="$toleranceTTC"/>
                  <xsl:text/> (<xsl:text/>
                  <xsl:value-of select="$nbligne"/>
                  <xsl:text/> sous-ligne(s) DETAIL ou GROUP).
        Lorsque le cadre de facturation (BT-23) est S8, B8, M8, S9, B9 ou M9, si le montant total avec TVA d'une ligne GROUP sans parent est présent, il doit être égal à la somme de son montant HT et de son montant de TVA en devise de facture, avec une tolérance d'une unité monétaire minimale par sous-ligne (au moins une).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(($isMVCorrection or $isBDCorrection) and $isTopGroup)         or (not($isMVCorrection) or $hasID)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(($isMVCorrection or $isBDCorrection) and $isTopGroup) or (not($isMVCorrection) or $hasID)">
               <xsl:attribute name="id">BR-FR-MV-14_EXT-FR-FE-136</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-14_EXT-FR-FE-136] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : lorsque le cadre de facturation (BT-23) est S8, B8 ou M8, pour une facture rectificative ou un avoir (BT-3 : <xsl:text/>
                  <xsl:value-of select="$typeCode"/>
                  <xsl:text/>), chaque ligne GROUP sans parent doit comprendre l'identifiant de la facture antérieure (EXT-FR-FE-136).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(($isMVCorrection or $isBDCorrection) and $isTopGroup)         or (not($isMVCorrection) or not($hasID) or empty($refsWithoutDate))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(($isMVCorrection or $isBDCorrection) and $isTopGroup) or (not($isMVCorrection) or not($hasID) or empty($refsWithoutDate))">
               <xsl:attribute name="id">BR-FR-MV-14_EXT-FR-FE-138</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-14_EXT-FR-FE-138] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : lorsque le cadre de facturation (BT-23) est S8, B8 ou M8, pour une facture rectificative ou un avoir (BT-3 : <xsl:text/>
                  <xsl:value-of select="$typeCode"/>
                  <xsl:text/>), chaque référence à une facture antérieure d'une ligne GROUP sans parent doit comprendre sa date (EXT-FR-FE-138). Facture(s) antérieure(s) sans date : <xsl:text/>
                  <xsl:value-of select="string-join($refsWithoutDate/normalize-space(ram:IssuerAssignedID), ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(($isMVCorrection or $isBDCorrection) and $isTopGroup)         or (not($isBDCorrection) or $hasID)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(($isMVCorrection or $isBDCorrection) and $isTopGroup) or (not($isBDCorrection) or $hasID)">
               <xsl:attribute name="id">BR-FR-BD-14_EXT-FR-FE-136</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-BD-14_EXT-FR-FE-136] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : lorsque le cadre de facturation (BT-23) est S9, B9 ou M9, pour une facture rectificative ou un avoir (BT-3 : <xsl:text/>
                  <xsl:value-of select="$typeCode"/>
                  <xsl:text/>), chaque ligne GROUP sans parent doit comprendre l'identifiant de la facture antérieure (EXT-FR-FE-136).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(($isMVCorrection or $isBDCorrection) and $isTopGroup)         or (not($isBDCorrection) or not($hasID) or empty($refsWithoutDate))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(($isMVCorrection or $isBDCorrection) and $isTopGroup) or (not($isBDCorrection) or not($hasID) or empty($refsWithoutDate))">
               <xsl:attribute name="id">BR-FR-BD-14_EXT-FR-FE-138</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-BD-14_EXT-FR-FE-138] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : lorsque le cadre de facturation (BT-23) est S9, B9 ou M9, pour une facture rectificative ou un avoir (BT-3 : <xsl:text/>
                  <xsl:value-of select="$typeCode"/>
                  <xsl:text/>), chaque référence à une facture antérieure d'une ligne GROUP sans parent doit comprendre sa date (EXT-FR-FE-138). Facture(s) antérieure(s) sans date : <xsl:text/>
                  <xsl:value-of select="string-join($refsWithoutDate/normalize-space(ram:IssuerAssignedID), ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M66"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedTradeProduct/ram:ApplicableProductCharacteristic"
                 priority="1002"
                 mode="M66">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedTradeProduct/ram:ApplicableProductCharacteristic"/>
      <xsl:variable name="lineID"
                    select="normalize-space(../../ram:AssociatedDocumentLineDocument/ram:LineID)"/>
      <xsl:variable name="hasValue" select="exists(ram:Value)"/>
      <xsl:variable name="hasMeasure" select="exists(ram:ValueMeasure)"/>
      <xsl:variable name="hasUnit"
                    select="exists(ram:ValueMeasure[normalize-space(@unitCode) != ''])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="exists(ram:Description) or exists(ram:TypeCode)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="exists(ram:Description) or exists(ram:TypeCode)">
               <xsl:attribute name="id">BR-FR-27_BG-32</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-27_BG-32] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : un attribut d'article (BG-32) doit contenir un nom (BT-160 : ram:Description) ou un code (EXT-FR-FE-159 : ram:TypeCode). Aucun des deux n'est présent.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="($hasValue and not($hasMeasure)) or (not($hasValue) and $hasUnit)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="($hasValue and not($hasMeasure)) or (not($hasValue) and $hasUnit)">
               <xsl:attribute name="id">BR-FR-28_BG-32</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-28_BG-32] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : un attribut d'article (BG-32) doit avoir soit une valeur (ram:Value), soit une valeur avec unité de mesure (ram:ValueMeasure et son unitCode), mais pas les deux. Situation actuelle : <xsl:text/>
                  <xsl:value-of select="if ($hasValue and $hasMeasure) then 'les deux sont présentes' else if (not($hasValue) and not($hasMeasure)) then 'aucune valeur' else 'valeur avec unité de mesure sans unitCode'"/>
                  <xsl:text/>. Valeur : "<xsl:text/>
                  <xsl:value-of select="normalize-space((ram:Value)[1])"/>
                  <xsl:text/>", valeur avec unité : "<xsl:text/>
                  <xsl:value-of select="normalize-space((ram:ValueMeasure)[1])"/>
                  <xsl:text/>", unité : "<xsl:text/>
                  <xsl:value-of select="normalize-space((ram:ValueMeasure/@unitCode)[1])"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M66"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedTradeProduct/ram:ApplicableProductCharacteristic/ram:Description"
                 priority="1001"
                 mode="M66">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedTradeProduct/ram:ApplicableProductCharacteristic/ram:Description"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space(.) != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="normalize-space(.) != ''">
               <xsl:attribute name="id">BR-FR-27_BT-160</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-27_BT-160] : Ligne <xsl:text/>
                  <xsl:value-of select="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/>
                  <xsl:text/> : le nom de l'attribut d'article (BT-160) ne doit pas être vide. Renseignez un nom ou utilisez un code (EXT-FR-FE-159) à la place.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M66"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedTradeProduct/ram:ApplicableProductCharacteristic/ram:TypeCode"
                 priority="1000"
                 mode="M66">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedTradeProduct/ram:ApplicableProductCharacteristic/ram:TypeCode"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space(.) != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="normalize-space(.) != ''">
               <xsl:attribute name="id">BR-FR-27_EXT-FR-FE-159</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-27_EXT-FR-FE-159] : Ligne <xsl:text/>
                  <xsl:value-of select="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/>
                  <xsl:text/> : le code de l'attribut d'article (EXT-FR-FE-159) ne doit pas être vide. Renseignez un code ou utilisez un nom (BT-160) à la place.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M66"/>
   </xsl:template>
   <xsl:template match="text()" priority="-1" mode="M66"/>
   <xsl:template match="@*|node()" priority="-2" mode="M66">
      <xsl:apply-templates select="*" mode="M66"/>
   </xsl:template>
   <!--PATTERN BR-FR-PARTIESBR-FR — Parties : SIRET / SIREN, schémas des identifiants globaux, adresses électroniques, codes de routage, SIREN-->
   <svrl:text xmlns:svrl="http://purl.oclc.org/dsdl/svrl">BR-FR — Parties : SIRET / SIREN, schémas des identifiants globaux, adresses électroniques, codes de routage, SIREN</svrl:text>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTradeParty"
                 priority="1021"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTradeParty"/>
      <xsl:variable name="siretNode"
                    select="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <xsl:variable name="siret" select="normalize-space($siretNode)"/>
      <xsl:variable name="siren"
                    select="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>
      <xsl:variable name="schemes"
                    select="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <xsl:variable name="duplicates"
                    select="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)">
               <xsl:attribute name="id">BR-FR-09_BT-29</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-09_BT-29] : Le SIRET du vendeur (BT-29, schéma 0009) doit comporter 14 chiffres et commencer par son SIREN (BT-30). SIRET : "<xsl:text/>
                  <xsl:value-of select="$siret"/>
                  <xsl:text/>", SIREN : "<xsl:text/>
                  <xsl:value-of select="$siren"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])">
               <xsl:attribute name="id">BR-FR-CO-10_BT-29-1</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_BT-29-1] : Chaque identifiant global du vendeur (BT-29) doit avoir un schéma (BT-29-1) renseigné.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($duplicates)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="empty($duplicates)">
               <xsl:attribute name="id">BR-FR-CO-10_BT-29-2</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_BT-29-2] : Chaque schéma (BT-29-1) ne peut apparaître qu'une seule fois parmi les identifiants globaux du vendeur (BT-29). Schéma(s) en double : <xsl:text/>
                  <xsl:value-of select="string-join($duplicates, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerTradeParty"
                 priority="1020"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerTradeParty"/>
      <xsl:variable name="siretNode"
                    select="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <xsl:variable name="siret" select="normalize-space($siretNode)"/>
      <xsl:variable name="siren"
                    select="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>
      <xsl:variable name="schemes"
                    select="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <xsl:variable name="duplicates"
                    select="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)">
               <xsl:attribute name="id">BR-FR-09_BT-46</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-09_BT-46] : Le SIRET de l'acheteur (BT-46, schéma 0009) doit comporter 14 chiffres et commencer par son SIREN (BT-47). SIRET : "<xsl:text/>
                  <xsl:value-of select="$siret"/>
                  <xsl:text/>", SIREN : "<xsl:text/>
                  <xsl:value-of select="$siren"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])">
               <xsl:attribute name="id">BR-FR-CO-10_BT-46-1</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_BT-46-1] : Chaque identifiant global de l'acheteur (BT-46) doit avoir un schéma (BT-46-1) renseigné.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($duplicates)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="empty($duplicates)">
               <xsl:attribute name="id">BR-FR-CO-10_BT-46-2</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_BT-46-2] : Chaque schéma (BT-46-1) ne peut apparaître qu'une seule fois parmi les identifiants globaux de l'acheteur (BT-46). Schéma(s) en double : <xsl:text/>
                  <xsl:value-of select="string-join($duplicates, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:PayeeTradeParty"
                 priority="1019"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:PayeeTradeParty"/>
      <xsl:variable name="siretNode"
                    select="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <xsl:variable name="siret" select="normalize-space($siretNode)"/>
      <xsl:variable name="partySiren"
                    select="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>
      <xsl:variable name="siren"
                    select="if ($partySiren != '') then $partySiren else substring($siret, 1, 9)"/>
      <xsl:variable name="schemes"
                    select="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <xsl:variable name="duplicates"
                    select="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)">
               <xsl:attribute name="id">BR-FR-09_BT-60</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-09_BT-60] : Le SIRET du bénéficiaire (BT-60, schéma 0009) doit comporter 14 chiffres<xsl:text/>
                  <xsl:value-of select="if ($partySiren != '') then ' et commencer par son SIREN (BT-61)' else ''"/>
                  <xsl:text/>. SIRET : "<xsl:text/>
                  <xsl:value-of select="$siret"/>
                  <xsl:text/>", SIREN : "<xsl:text/>
                  <xsl:value-of select="if ($partySiren != '') then $partySiren else 'absent'"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])">
               <xsl:attribute name="id">BR-FR-CO-10_BT-60-1</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_BT-60-1] : Chaque identifiant global du bénéficiaire (BT-60) doit avoir un schéma (BT-60-1) renseigné.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($duplicates)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="empty($duplicates)">
               <xsl:attribute name="id">BR-FR-CO-10_BT-60-2</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_BT-60-2] : Chaque schéma (BT-60-1) ne peut apparaître qu'une seule fois parmi les identifiants globaux du bénéficiaire (BT-60). Schéma(s) en double : <xsl:text/>
                  <xsl:value-of select="string-join($duplicates, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerAgentTradeParty"
                 priority="1018"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerAgentTradeParty"/>
      <xsl:variable name="siretNode"
                    select="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <xsl:variable name="siret" select="normalize-space($siretNode)"/>
      <xsl:variable name="partySiren"
                    select="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>
      <xsl:variable name="siren"
                    select="if ($partySiren != '') then $partySiren else substring($siret, 1, 9)"/>
      <xsl:variable name="schemes"
                    select="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <xsl:variable name="duplicates"
                    select="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)">
               <xsl:attribute name="id">BR-FR-09_EXT-FR-FE-06</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-09_EXT-FR-FE-06] : Le SIRET de l'agent de l'acheteur (EXT-FR-FE-06, schéma 0009) doit comporter 14 chiffres<xsl:text/>
                  <xsl:value-of select="if ($partySiren != '') then ' et commencer par son SIREN' else ''"/>
                  <xsl:text/>. SIRET : "<xsl:text/>
                  <xsl:value-of select="$siret"/>
                  <xsl:text/>", SIREN : "<xsl:text/>
                  <xsl:value-of select="if ($partySiren != '') then $partySiren else 'absent'"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])">
               <xsl:attribute name="id">BR-FR-CO-10_EXT-FR-FE-06-1</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_EXT-FR-FE-06-1] : Chaque identifiant global de l'agent de l'acheteur (EXT-FR-FE-06) doit avoir un schéma (EXT-FR-FE-07) renseigné.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($duplicates)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="empty($duplicates)">
               <xsl:attribute name="id">BR-FR-CO-10_EXT-FR-FE-06-2</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_EXT-FR-FE-06-2] : Chaque schéma (EXT-FR-FE-07) ne peut apparaître qu'une seule fois parmi les identifiants globaux de l'agent de l'acheteur (EXT-FR-FE-06). Schéma(s) en double : <xsl:text/>
                  <xsl:value-of select="string-join($duplicates, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:PayerTradeParty"
                 priority="1017"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:PayerTradeParty"/>
      <xsl:variable name="siretNode"
                    select="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <xsl:variable name="siret" select="normalize-space($siretNode)"/>
      <xsl:variable name="partySiren"
                    select="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>
      <xsl:variable name="siren"
                    select="if ($partySiren != '') then $partySiren else substring($siret, 1, 9)"/>
      <xsl:variable name="schemes"
                    select="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <xsl:variable name="duplicates"
                    select="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)">
               <xsl:attribute name="id">BR-FR-09_EXT-FR-FE-46</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-09_EXT-FR-FE-46] : Le SIRET du payeur (EXT-FR-FE-46, schéma 0009) doit comporter 14 chiffres<xsl:text/>
                  <xsl:value-of select="if ($partySiren != '') then ' et commencer par son SIREN' else ''"/>
                  <xsl:text/>. SIRET : "<xsl:text/>
                  <xsl:value-of select="$siret"/>
                  <xsl:text/>", SIREN : "<xsl:text/>
                  <xsl:value-of select="if ($partySiren != '') then $partySiren else 'absent'"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])">
               <xsl:attribute name="id">BR-FR-CO-10_EXT-FR-FE-46-1</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_EXT-FR-FE-46-1] : Chaque identifiant global du payeur (EXT-FR-FE-46) doit avoir un schéma (EXT-FR-FE-47) renseigné.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($duplicates)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="empty($duplicates)">
               <xsl:attribute name="id">BR-FR-CO-10_EXT-FR-FE-46-2</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_EXT-FR-FE-46-2] : Chaque schéma (EXT-FR-FE-47) ne peut apparaître qu'une seule fois parmi les identifiants globaux du payeur (EXT-FR-FE-46). Schéma(s) en double : <xsl:text/>
                  <xsl:value-of select="string-join($duplicates, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SalesAgentTradeParty"
                 priority="1016"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SalesAgentTradeParty"/>
      <xsl:variable name="siretNode"
                    select="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <xsl:variable name="siret" select="normalize-space($siretNode)"/>
      <xsl:variable name="partySiren"
                    select="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>
      <xsl:variable name="siren"
                    select="if ($partySiren != '') then $partySiren else substring($siret, 1, 9)"/>
      <xsl:variable name="schemes"
                    select="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <xsl:variable name="duplicates"
                    select="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)">
               <xsl:attribute name="id">BR-FR-09_EXT-FR-FE-69</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-09_EXT-FR-FE-69] : Le SIRET de l'agent du vendeur (EXT-FR-FE-69, schéma 0009) doit comporter 14 chiffres<xsl:text/>
                  <xsl:value-of select="if ($partySiren != '') then ' et commencer par son SIREN' else ''"/>
                  <xsl:text/>. SIRET : "<xsl:text/>
                  <xsl:value-of select="$siret"/>
                  <xsl:text/>", SIREN : "<xsl:text/>
                  <xsl:value-of select="if ($partySiren != '') then $partySiren else 'absent'"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])">
               <xsl:attribute name="id">BR-FR-CO-10_EXT-FR-FE-69-1</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_EXT-FR-FE-69-1] : Chaque identifiant global de l'agent du vendeur (EXT-FR-FE-69) doit avoir un schéma (EXT-FR-FE-70) renseigné.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($duplicates)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="empty($duplicates)">
               <xsl:attribute name="id">BR-FR-CO-10_EXT-FR-FE-69-2</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_EXT-FR-FE-69-2] : Chaque schéma (EXT-FR-FE-70) ne peut apparaître qu'une seule fois parmi les identifiants globaux de l'agent du vendeur (EXT-FR-FE-69). Schéma(s) en double : <xsl:text/>
                  <xsl:value-of select="string-join($duplicates, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceeTradeParty"
                 priority="1015"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceeTradeParty"/>
      <xsl:variable name="siretNode"
                    select="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <xsl:variable name="siret" select="normalize-space($siretNode)"/>
      <xsl:variable name="partySiren"
                    select="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>
      <xsl:variable name="siren"
                    select="if ($partySiren != '') then $partySiren else substring($siret, 1, 9)"/>
      <xsl:variable name="schemes"
                    select="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <xsl:variable name="duplicates"
                    select="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)">
               <xsl:attribute name="id">BR-FR-09_EXT-FR-FE-92</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-09_EXT-FR-FE-92] : Le SIRET du facturé à (EXT-FR-FE-92, schéma 0009) doit comporter 14 chiffres<xsl:text/>
                  <xsl:value-of select="if ($partySiren != '') then ' et commencer par son SIREN' else ''"/>
                  <xsl:text/>. SIRET : "<xsl:text/>
                  <xsl:value-of select="$siret"/>
                  <xsl:text/>", SIREN : "<xsl:text/>
                  <xsl:value-of select="if ($partySiren != '') then $partySiren else 'absent'"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])">
               <xsl:attribute name="id">BR-FR-CO-10_EXT-FR-FE-92-1</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_EXT-FR-FE-92-1] : Chaque identifiant global du facturé à (EXT-FR-FE-92) doit avoir un schéma (EXT-FR-FE-92-1) renseigné.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($duplicates)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="empty($duplicates)">
               <xsl:attribute name="id">BR-FR-CO-10_EXT-FR-FE-92-2</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_EXT-FR-FE-92-2] : Chaque schéma (EXT-FR-FE-92-1) ne peut apparaître qu'une seule fois parmi les identifiants globaux du facturé à (EXT-FR-FE-92). Schéma(s) en double : <xsl:text/>
                  <xsl:value-of select="string-join($duplicates, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoicerTradeParty"
                 priority="1014"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoicerTradeParty"/>
      <xsl:variable name="siretNode"
                    select="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <xsl:variable name="siret" select="normalize-space($siretNode)"/>
      <xsl:variable name="partySiren"
                    select="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>
      <xsl:variable name="siren"
                    select="if ($partySiren != '') then $partySiren else substring($siret, 1, 9)"/>
      <xsl:variable name="schemes"
                    select="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <xsl:variable name="duplicates"
                    select="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)">
               <xsl:attribute name="id">BR-FR-09_EXT-FR-FE-115</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-09_EXT-FR-FE-115] : Le SIRET du facturant (EXT-FR-FE-115, schéma 0009) doit comporter 14 chiffres<xsl:text/>
                  <xsl:value-of select="if ($partySiren != '') then ' et commencer par son SIREN' else ''"/>
                  <xsl:text/>. SIRET : "<xsl:text/>
                  <xsl:value-of select="$siret"/>
                  <xsl:text/>", SIREN : "<xsl:text/>
                  <xsl:value-of select="if ($partySiren != '') then $partySiren else 'absent'"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])">
               <xsl:attribute name="id">BR-FR-CO-10_EXT-FR-FE-115-1</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_EXT-FR-FE-115-1] : Chaque identifiant global du facturant (EXT-FR-FE-115) doit avoir un schéma (EXT-FR-FE-116) renseigné.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($duplicates)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="empty($duplicates)">
               <xsl:attribute name="id">BR-FR-CO-10_EXT-FR-FE-115-2</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_EXT-FR-FE-115-2] : Chaque schéma (EXT-FR-FE-116) ne peut apparaître qu'une seule fois parmi les identifiants globaux du facturant (EXT-FR-FE-115). Schéma(s) en double : <xsl:text/>
                  <xsl:value-of select="string-join($duplicates, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeDelivery/ram:ShipToTradeParty"
                 priority="1013"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeDelivery/ram:ShipToTradeParty"/>
      <xsl:variable name="siretNode"
                    select="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <xsl:variable name="siret" select="normalize-space($siretNode)"/>
      <xsl:variable name="partySiren"
                    select="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>
      <xsl:variable name="siren"
                    select="if ($partySiren != '') then $partySiren else substring($siret, 1, 9)"/>
      <xsl:variable name="schemes"
                    select="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <xsl:variable name="duplicates"
                    select="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)">
               <xsl:attribute name="id">BR-FR-09_BT-71</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-09_BT-71] : L'identifiant du lieu de livraison (BT-71, schéma 0009) doit être un SIRET de 14 chiffres<xsl:text/>
                  <xsl:value-of select="if ($partySiren != '') then ' commençant par le SIREN du livré à' else ''"/>
                  <xsl:text/>. SIRET : "<xsl:text/>
                  <xsl:value-of select="$siret"/>
                  <xsl:text/>", SIREN : "<xsl:text/>
                  <xsl:value-of select="if ($partySiren != '') then $partySiren else 'absent'"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])">
               <xsl:attribute name="id">BR-FR-CO-10_BT-71-1</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_BT-71-1] : Chaque identifiant global du livré à (BT-71) doit avoir un schéma (BT-71-1) renseigné.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($duplicates)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="empty($duplicates)">
               <xsl:attribute name="id">BR-FR-CO-10_BT-71-2</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_BT-71-2] : Chaque schéma (BT-71-1) ne peut apparaître qu'une seule fois parmi les identifiants globaux du livré à (BT-71). Schéma(s) en double : <xsl:text/>
                  <xsl:value-of select="string-join($duplicates, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeDelivery/ram:ShipToTradeParty"
                 priority="1012"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeDelivery/ram:ShipToTradeParty"/>
      <xsl:variable name="siretNode"
                    select="(ram:GlobalID[normalize-space(@schemeID) = '0009'])[1]"/>
      <xsl:variable name="siret" select="normalize-space($siretNode)"/>
      <xsl:variable name="partySiren"
                    select="normalize-space((ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002'])[1])"/>
      <xsl:variable name="siren"
                    select="if ($partySiren != '') then $partySiren else substring($siret, 1, 9)"/>
      <xsl:variable name="lineID"
                    select="normalize-space(../../ram:AssociatedDocumentLineDocument/ram:LineID)"/>
      <xsl:variable name="schemes"
                    select="ram:GlobalID/normalize-space(@schemeID)[. != '']"/>
      <xsl:variable name="duplicates"
                    select="distinct-values($schemes[exists(index-of($schemes, .)[2])])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty($siretNode) or custom:check-siret-siren-coherence($siret, $siren)">
               <xsl:attribute name="id">BR-FR-09_EXT-FR-FE-146</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-09_EXT-FR-FE-146] : Ligne <xsl:text/>
                  <xsl:value-of select="normalize-space(../../ram:AssociatedDocumentLineDocument/ram:LineID)"/>
                  <xsl:text/> : l'identifiant du lieu de livraison de la ligne (EXT-FR-FE-146, schéma 0009) doit être un SIRET de 14 chiffres<xsl:text/>
                  <xsl:value-of select="if ($partySiren != '') then ' commençant par le SIREN du livré à de la ligne' else ''"/>
                  <xsl:text/>. SIRET : "<xsl:text/>
                  <xsl:value-of select="$siret"/>
                  <xsl:text/>", SIREN : "<xsl:text/>
                  <xsl:value-of select="if ($partySiren != '') then $partySiren else 'absent'"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty(ram:GlobalID[normalize-space(@schemeID) = ''])">
               <xsl:attribute name="id">BR-FR-CO-10_EXT-FR-FE-146-1</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_EXT-FR-FE-146-1] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : chaque identifiant global du livré à de la ligne (EXT-FR-FE-146) doit avoir un schéma (EXT-FR-FE-148) renseigné.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($duplicates)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="empty($duplicates)">
               <xsl:attribute name="id">BR-FR-CO-10_EXT-FR-FE-146-2</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-10_EXT-FR-FE-146-2] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : chaque schéma (EXT-FR-FE-148) ne peut apparaître qu'une seule fois parmi les identifiants globaux du livré à de la ligne (EXT-FR-FE-146). Schéma(s) en double : <xsl:text/>
                  <xsl:value-of select="string-join($duplicates, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTradeParty/ram:URIUniversalCommunication/ram:URIID"
                 priority="1011"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTradeParty/ram:URIUniversalCommunication/ram:URIID"/>
      <xsl:variable name="value" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(normalize-space(@schemeID) = '0225')         or (custom:is-valid-schemeid-format(.))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(normalize-space(@schemeID) = '0225') or (custom:is-valid-schemeid-format(.))">
               <xsl:attribute name="id">BR-FR-23_BT-34</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-23_BT-34] : L'adresse électronique du vendeur (BT-34, schéma 0225) "<xsl:text/>
                  <xsl:value-of select="."/>
                  <xsl:text/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="string-length($value) le $maxEndpointLength"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="string-length($value) le $maxEndpointLength">
               <xsl:attribute name="id">BR-FR-25_BT-34</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-25_BT-34] : L'adresse électronique du vendeur (BT-34, schéma <xsl:text/>
                  <xsl:value-of select="normalize-space(@schemeID)"/>
                  <xsl:text/>) ne doit pas dépasser <xsl:text/>
                  <xsl:value-of select="$maxEndpointLength"/>
                  <xsl:text/> caractères. Longueur actuelle : <xsl:text/>
                  <xsl:value-of select="string-length($value)"/>
                  <xsl:text/>. Valeur : "<xsl:text/>
                  <xsl:value-of select="$value"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerTradeParty/ram:URIUniversalCommunication/ram:URIID"
                 priority="1010"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerTradeParty/ram:URIUniversalCommunication/ram:URIID"/>
      <xsl:variable name="value" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(normalize-space(@schemeID) = '0225')         or (custom:is-valid-schemeid-format(.))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(normalize-space(@schemeID) = '0225') or (custom:is-valid-schemeid-format(.))">
               <xsl:attribute name="id">BR-FR-23_BT-49</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-23_BT-49] : L'adresse électronique de l'acheteur (BT-49, schéma 0225) "<xsl:text/>
                  <xsl:value-of select="."/>
                  <xsl:text/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="string-length($value) le $maxEndpointLength"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="string-length($value) le $maxEndpointLength">
               <xsl:attribute name="id">BR-FR-25_BT-49</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-25_BT-49] : L'adresse électronique de l'acheteur (BT-49, schéma <xsl:text/>
                  <xsl:value-of select="normalize-space(@schemeID)"/>
                  <xsl:text/>) ne doit pas dépasser <xsl:text/>
                  <xsl:value-of select="$maxEndpointLength"/>
                  <xsl:text/> caractères. Longueur actuelle : <xsl:text/>
                  <xsl:value-of select="string-length($value)"/>
                  <xsl:text/>. Valeur : "<xsl:text/>
                  <xsl:value-of select="$value"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerAgentTradeParty/ram:URIUniversalCommunication/ram:URIID"
                 priority="1009"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerAgentTradeParty/ram:URIUniversalCommunication/ram:URIID"/>
      <xsl:variable name="value" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(normalize-space(@schemeID) = '0225')         or (custom:is-valid-schemeid-format(.))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(normalize-space(@schemeID) = '0225') or (custom:is-valid-schemeid-format(.))">
               <xsl:attribute name="id">BR-FR-23_EXT-FR-FE-12</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-23_EXT-FR-FE-12] : L'adresse électronique de l'agent de l'acheteur (EXT-FR-FE-12, schéma 0225) "<xsl:text/>
                  <xsl:value-of select="."/>
                  <xsl:text/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="string-length($value) le $maxEndpointLength"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="string-length($value) le $maxEndpointLength">
               <xsl:attribute name="id">BR-FR-25_EXT-FR-FE-12</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-25_EXT-FR-FE-12] : L'adresse électronique de l'agent de l'acheteur (EXT-FR-FE-12, schéma <xsl:text/>
                  <xsl:value-of select="normalize-space(@schemeID)"/>
                  <xsl:text/>) ne doit pas dépasser <xsl:text/>
                  <xsl:value-of select="$maxEndpointLength"/>
                  <xsl:text/> caractères. Longueur actuelle : <xsl:text/>
                  <xsl:value-of select="string-length($value)"/>
                  <xsl:text/>. Valeur : "<xsl:text/>
                  <xsl:value-of select="$value"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:PayeeTradeParty/ram:URIUniversalCommunication/ram:URIID"
                 priority="1008"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:PayeeTradeParty/ram:URIUniversalCommunication/ram:URIID"/>
      <xsl:variable name="value" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(normalize-space(@schemeID) = '0225')         or (custom:is-valid-schemeid-format(.))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(normalize-space(@schemeID) = '0225') or (custom:is-valid-schemeid-format(.))">
               <xsl:attribute name="id">BR-FR-23_EXT-FR-FE-29</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-23_EXT-FR-FE-29] : L'adresse électronique du bénéficiaire (EXT-FR-FE-29, schéma 0225) "<xsl:text/>
                  <xsl:value-of select="."/>
                  <xsl:text/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="string-length($value) le $maxEndpointLength"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="string-length($value) le $maxEndpointLength">
               <xsl:attribute name="id">BR-FR-25_EXT-FR-FE-29</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-25_EXT-FR-FE-29] : L'adresse électronique du bénéficiaire (EXT-FR-FE-29, schéma <xsl:text/>
                  <xsl:value-of select="normalize-space(@schemeID)"/>
                  <xsl:text/>) ne doit pas dépasser <xsl:text/>
                  <xsl:value-of select="$maxEndpointLength"/>
                  <xsl:text/> caractères. Longueur actuelle : <xsl:text/>
                  <xsl:value-of select="string-length($value)"/>
                  <xsl:text/>. Valeur : "<xsl:text/>
                  <xsl:value-of select="$value"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:PayerTradeParty/ram:URIUniversalCommunication/ram:URIID"
                 priority="1007"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:PayerTradeParty/ram:URIUniversalCommunication/ram:URIID"/>
      <xsl:variable name="value" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(normalize-space(@schemeID) = '0225')         or (custom:is-valid-schemeid-format(.))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(normalize-space(@schemeID) = '0225') or (custom:is-valid-schemeid-format(.))">
               <xsl:attribute name="id">BR-FR-23_EXT-FR-FE-52</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-23_EXT-FR-FE-52] : L'adresse électronique du payeur (EXT-FR-FE-52, schéma 0225) "<xsl:text/>
                  <xsl:value-of select="."/>
                  <xsl:text/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="string-length($value) le $maxEndpointLength"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="string-length($value) le $maxEndpointLength">
               <xsl:attribute name="id">BR-FR-25_EXT-FR-FE-52</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-25_EXT-FR-FE-52] : L'adresse électronique du payeur (EXT-FR-FE-52, schéma <xsl:text/>
                  <xsl:value-of select="normalize-space(@schemeID)"/>
                  <xsl:text/>) ne doit pas dépasser <xsl:text/>
                  <xsl:value-of select="$maxEndpointLength"/>
                  <xsl:text/> caractères. Longueur actuelle : <xsl:text/>
                  <xsl:value-of select="string-length($value)"/>
                  <xsl:text/>. Valeur : "<xsl:text/>
                  <xsl:value-of select="$value"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SalesAgentTradeParty/ram:URIUniversalCommunication/ram:URIID"
                 priority="1006"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SalesAgentTradeParty/ram:URIUniversalCommunication/ram:URIID"/>
      <xsl:variable name="value" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(normalize-space(@schemeID) = '0225')         or (custom:is-valid-schemeid-format(.))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(normalize-space(@schemeID) = '0225') or (custom:is-valid-schemeid-format(.))">
               <xsl:attribute name="id">BR-FR-23_EXT-FR-FE-75</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-23_EXT-FR-FE-75] : L'adresse électronique de l'agent du vendeur (EXT-FR-FE-75, schéma 0225) "<xsl:text/>
                  <xsl:value-of select="."/>
                  <xsl:text/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="string-length($value) le $maxEndpointLength"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="string-length($value) le $maxEndpointLength">
               <xsl:attribute name="id">BR-FR-25_EXT-FR-FE-75</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-25_EXT-FR-FE-75] : L'adresse électronique de l'agent du vendeur (EXT-FR-FE-75, schéma <xsl:text/>
                  <xsl:value-of select="normalize-space(@schemeID)"/>
                  <xsl:text/>) ne doit pas dépasser <xsl:text/>
                  <xsl:value-of select="$maxEndpointLength"/>
                  <xsl:text/> caractères. Longueur actuelle : <xsl:text/>
                  <xsl:value-of select="string-length($value)"/>
                  <xsl:text/>. Valeur : "<xsl:text/>
                  <xsl:value-of select="$value"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceeTradeParty/ram:URIUniversalCommunication/ram:URIID"
                 priority="1005"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceeTradeParty/ram:URIUniversalCommunication/ram:URIID"/>
      <xsl:variable name="value" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(normalize-space(@schemeID) = '0225')         or (custom:is-valid-schemeid-format(.))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(normalize-space(@schemeID) = '0225') or (custom:is-valid-schemeid-format(.))">
               <xsl:attribute name="id">BR-FR-23_EXT-FR-FE-98</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-23_EXT-FR-FE-98] : L'adresse électronique du facturé à (EXT-FR-FE-98, schéma 0225) "<xsl:text/>
                  <xsl:value-of select="."/>
                  <xsl:text/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="string-length($value) le $maxEndpointLength"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="string-length($value) le $maxEndpointLength">
               <xsl:attribute name="id">BR-FR-25_EXT-FR-FE-98</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-25_EXT-FR-FE-98] : L'adresse électronique du facturé à (EXT-FR-FE-98, schéma <xsl:text/>
                  <xsl:value-of select="normalize-space(@schemeID)"/>
                  <xsl:text/>) ne doit pas dépasser <xsl:text/>
                  <xsl:value-of select="$maxEndpointLength"/>
                  <xsl:text/> caractères. Longueur actuelle : <xsl:text/>
                  <xsl:value-of select="string-length($value)"/>
                  <xsl:text/>. Valeur : "<xsl:text/>
                  <xsl:value-of select="$value"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoicerTradeParty/ram:URIUniversalCommunication/ram:URIID"
                 priority="1004"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoicerTradeParty/ram:URIUniversalCommunication/ram:URIID"/>
      <xsl:variable name="value" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(normalize-space(@schemeID) = '0225')         or (custom:is-valid-schemeid-format(.))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(normalize-space(@schemeID) = '0225') or (custom:is-valid-schemeid-format(.))">
               <xsl:attribute name="id">BR-FR-23_EXT-FR-FE-121</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-23_EXT-FR-FE-121] : L'adresse électronique du facturant (EXT-FR-FE-121, schéma 0225) "<xsl:text/>
                  <xsl:value-of select="."/>
                  <xsl:text/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="string-length($value) le $maxEndpointLength"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="string-length($value) le $maxEndpointLength">
               <xsl:attribute name="id">BR-FR-25_EXT-FR-FE-121</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-25_EXT-FR-FE-121] : L'adresse électronique du facturant (EXT-FR-FE-121, schéma <xsl:text/>
                  <xsl:value-of select="normalize-space(@schemeID)"/>
                  <xsl:text/>) ne doit pas dépasser <xsl:text/>
                  <xsl:value-of select="$maxEndpointLength"/>
                  <xsl:text/> caractères. Longueur actuelle : <xsl:text/>
                  <xsl:value-of select="string-length($value)"/>
                  <xsl:text/>. Valeur : "<xsl:text/>
                  <xsl:value-of select="$value"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTradeParty/ram:GlobalID[normalize-space(@schemeID) = '0224']"
                 priority="1003"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:SellerTradeParty/ram:GlobalID[normalize-space(@schemeID) = '0224']"/>
      <xsl:variable name="value" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-schemeid-format(.)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-schemeid-format(.)">
               <xsl:attribute name="id">BR-FR-24_BT-29</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-24_BT-29] : L'identifiant privé (code de routage) du vendeur (BT-29, schéma 0224) "<xsl:text/>
                  <xsl:value-of select="."/>
                  <xsl:text/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="string-length($value) le $maxCodeRoutageLength"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="string-length($value) le $maxCodeRoutageLength">
               <xsl:attribute name="id">BR-FR-26_BT-29</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-26_BT-29] : L'identifiant privé (code de routage) du vendeur (BT-29, schéma 0224) ne doit pas dépasser <xsl:text/>
                  <xsl:value-of select="$maxCodeRoutageLength"/>
                  <xsl:text/> caractères. Longueur actuelle : <xsl:text/>
                  <xsl:value-of select="string-length($value)"/>
                  <xsl:text/>. Valeur : "<xsl:text/>
                  <xsl:value-of select="$value"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerTradeParty/ram:GlobalID[normalize-space(@schemeID) = '0224']"
                 priority="1002"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:BuyerTradeParty/ram:GlobalID[normalize-space(@schemeID) = '0224']"/>
      <xsl:variable name="value" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-schemeid-format(.)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-schemeid-format(.)">
               <xsl:attribute name="id">BR-FR-24_BT-46</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-24_BT-46] : L'identifiant privé (code de routage) de l'acheteur (BT-46, schéma 0224) "<xsl:text/>
                  <xsl:value-of select="."/>
                  <xsl:text/>" ne respecte pas le format autorisé : seuls les caractères alphanumériques et les symboles « - », « _ » et « . » sont acceptés, sans espace.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="string-length($value) le $maxCodeRoutageLength"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="string-length($value) le $maxCodeRoutageLength">
               <xsl:attribute name="id">BR-FR-26_BT-46</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-26_BT-46] : L'identifiant privé (code de routage) de l'acheteur (BT-46, schéma 0224) ne doit pas dépasser <xsl:text/>
                  <xsl:value-of select="$maxCodeRoutageLength"/>
                  <xsl:text/> caractères. Longueur actuelle : <xsl:text/>
                  <xsl:value-of select="string-length($value)"/>
                  <xsl:text/>. Valeur : "<xsl:text/>
                  <xsl:value-of select="$value"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002']"
                 priority="1001"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="ram:SpecifiedLegalOrganization/ram:ID[normalize-space(@schemeID) = '0002']"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="matches(normalize-space(.), '^[0-9]{9}$')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="matches(normalize-space(.), '^[0-9]{9}$')">
               <xsl:attribute name="id">BR-FR-32_LEGALID</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-32_LEGALID] : Un identifiant légal de schéma 0002 (SIREN) doit comporter exactement 9 chiffres. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="."/>
                  <xsl:text/>", emplacement : <xsl:text/>
                  <xsl:value-of select="string-join((ancestor-or-self::*)[position() ge 3]/name(), '/')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="ram:GlobalID[normalize-space(@schemeID) = ('0002', '0231')]"
                 priority="1000"
                 mode="M67">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="ram:GlobalID[normalize-space(@schemeID) = ('0002', '0231')]"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="matches(normalize-space(.), '^[0-9]{9}$')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="matches(normalize-space(.), '^[0-9]{9}$')">
               <xsl:attribute name="id">BR-FR-32_GLOBALID</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-32_GLOBALID] : Un identifiant global de schéma <xsl:text/>
                  <xsl:value-of select="normalize-space(@schemeID)"/>
                  <xsl:text/> (<xsl:text/>
                  <xsl:value-of select="if (normalize-space(@schemeID) = '0231') then 'SIREN de l''assujetti unique' else 'SIREN'"/>
                  <xsl:text/>) doit comporter exactement 9 chiffres. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="."/>
                  <xsl:text/>", emplacement : <xsl:text/>
                  <xsl:value-of select="string-join((ancestor-or-self::*)[position() ge 3]/name(), '/')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <xsl:template match="text()" priority="-1" mode="M67"/>
   <xsl:template match="@*|node()" priority="-2" mode="M67">
      <xsl:apply-templates select="*" mode="M67"/>
   </xsl:template>
   <!--PATTERN BR-FR-TVABR-FR — TVA : catégories, taux autorisés, format des taux, VATEX-FR-CNWVAT-->
   <svrl:text xmlns:svrl="http://purl.oclc.org/dsdl/svrl">BR-FR — TVA : catégories, taux autorisés, format des taux, VATEX-FR-CNWVAT</svrl:text>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeAllowanceCharge/ram:CategoryTradeTax"
                 priority="1006"
                 mode="M68">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeAllowanceCharge/ram:CategoryTradeTax"/>
      <xsl:variable name="code" select="normalize-space((ram:CategoryCode)[1])"/>
      <xsl:variable name="bt15"
                    select="if (normalize-space(../ram:ChargeIndicator/udt:Indicator) = ('true', '1')) then 'BT-102 (charge)' else 'BT-95 (remise)'"/>
      <xsl:variable name="rate" select="normalize-space((ram:RateApplicablePercent)[1])"/>
      <xsl:variable name="bt16"
                    select="if (normalize-space(../ram:ChargeIndicator/udt:Indicator) = ('true', '1')) then 'de la charge de niveau document (BT-103)' else 'de la remise de niveau document (BT-96)'"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$code = $vatCategoryCodes"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="$code = $vatCategoryCodes">
               <xsl:attribute name="id">BR-FR-15_BT-95_BT-102</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-15_BT-95_BT-102] : Le code de catégorie de TVA de la <xsl:text/>
                  <xsl:value-of select="$bt15"/>
                  <xsl:text/> de niveau document est invalide ou absent : "<xsl:text/>
                  <xsl:value-of select="if ($code = '') then 'absent' else $code"/>
                  <xsl:text/>". Valeurs autorisées : <xsl:text/>
                  <xsl:value-of select="string-join($vatCategoryCodes, ', ')"/>
                  <xsl:text/>. Les codes L (îles Canaries) et M (Ceuta et Melilla) ne sont pas applicables en France.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($barTreatment != 'B2CINT')         or (empty(ram:RateApplicablePercent) or exists($rate[matches(., $vatRatePattern)][xs:decimal(.) = $vatRates]))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($barTreatment != 'B2CINT') or (empty(ram:RateApplicablePercent) or exists($rate[matches(., $vatRatePattern)][xs:decimal(.) = $vatRates]))">
               <xsl:attribute name="id">BR-FR-16_BT-96_BT-103</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-16_BT-96_BT-103] : Le taux de TVA <xsl:text/>
                  <xsl:value-of select="$bt16"/>
                  <xsl:text/> doit être exprimé en pourcentage, sans symbole « % » ni espace, avec au plus deux décimales, et faire partie des valeurs autorisées (<xsl:text/>
                  <xsl:value-of select="string-join(for $r in $vatRates return string($r), ', ')"/>
                  <xsl:text/>). Taux fourni : "<xsl:text/>
                  <xsl:value-of select="if ($rate = '') then 'absent' else $rate"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M68"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax"
                 priority="1005"
                 mode="M68">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax"/>
      <xsl:variable name="code" select="normalize-space((ram:CategoryCode)[1])"/>
      <xsl:variable name="vatRate" select="normalize-space((ram:RateApplicablePercent)[1])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$code = $vatCategoryCodes"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="$code = $vatCategoryCodes">
               <xsl:attribute name="id">BR-FR-15_BT-118</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-15_BT-118] : Le code de catégorie de TVA de la ventilation de TVA (BT-118) est invalide ou absent : "<xsl:text/>
                  <xsl:value-of select="if ($code = '') then 'absent' else $code"/>
                  <xsl:text/>". Valeurs autorisées : <xsl:text/>
                  <xsl:value-of select="string-join($vatCategoryCodes, ', ')"/>
                  <xsl:text/>. Les codes L (îles Canaries) et M (Ceuta et Melilla) ne sont pas applicables en France.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($barTreatment != 'B2CINT')         or (empty(ram:RateApplicablePercent) or exists($vatRate[matches(., $vatRatePattern)][xs:decimal(.) = $vatRates]))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($barTreatment != 'B2CINT') or (empty(ram:RateApplicablePercent) or exists($vatRate[matches(., $vatRatePattern)][xs:decimal(.) = $vatRates]))">
               <xsl:attribute name="id">BR-FR-16_BT-119</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-16_BT-119] : Le taux de TVA (BT-119) doit être exprimé en pourcentage, sans symbole « % » ni espace, avec au plus deux décimales, et faire partie des valeurs autorisées (<xsl:text/>
                  <xsl:value-of select="string-join(for $r in $vatRates return string($r), ', ')"/>
                  <xsl:text/>). Taux fourni : "<xsl:text/>
                  <xsl:value-of select="$vatRate"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M68"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:ApplicableTradeTax"
                 priority="1004"
                 mode="M68">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:ApplicableTradeTax"/>
      <xsl:variable name="lineID"
                    select="normalize-space((../../ram:AssociatedDocumentLineDocument/ram:LineID)[1])"/>
      <xsl:variable name="subType"
                    select="normalize-space(../../ram:AssociatedDocumentLineDocument/ram:LineStatusReasonCode)"/>
      <xsl:variable name="code" select="normalize-space((ram:CategoryCode)[1])"/>
      <xsl:variable name="vatRate" select="normalize-space((ram:RateApplicablePercent)[1])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$code = $vatCategoryCodes         or ($code = '' and $subType = ('GROUP', 'INFORMATION'))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="$code = $vatCategoryCodes or ($code = '' and $subType = ('GROUP', 'INFORMATION'))">
               <xsl:attribute name="id">BR-FR-15_BT-151</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-15_BT-151] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : le code de catégorie de TVA de la ligne (BT-151) est invalide ou absent : "<xsl:text/>
                  <xsl:value-of select="if ($code = '') then 'absent' else $code"/>
                  <xsl:text/>". Valeurs autorisées : <xsl:text/>
                  <xsl:value-of select="string-join($vatCategoryCodes, ', ')"/>
                  <xsl:text/>. Les codes L (îles Canaries) et M (Ceuta et Melilla) ne sont pas applicables en France. Le code ne peut être omis que sur une ligne GROUP ou INFORMATION.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($barTreatment != 'B2CINT')         or (empty(ram:RateApplicablePercent) or exists($vatRate[matches(., $vatRatePattern)][xs:decimal(.) = $vatRates]))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($barTreatment != 'B2CINT') or (empty(ram:RateApplicablePercent) or exists($vatRate[matches(., $vatRatePattern)][xs:decimal(.) = $vatRates]))">
               <xsl:attribute name="id">BR-FR-16_BT-152</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-16_BT-152] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : le taux de TVA (BT-152) doit être exprimé en pourcentage, sans symbole « % » ni espace, avec au plus deux décimales, et faire partie des valeurs autorisées (<xsl:text/>
                  <xsl:value-of select="string-join(for $r in $vatRates return string($r), ', ')"/>
                  <xsl:text/>). Taux fourni : "<xsl:text/>
                  <xsl:value-of select="$vatRate"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M68"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeAllowanceCharge/ram:CategoryTradeTax/ram:RateApplicablePercent"
                 priority="1003"
                 mode="M68">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeAllowanceCharge/ram:CategoryTradeTax/ram:RateApplicablePercent"/>
      <xsl:variable name="rate" select="normalize-space(.)"/>
      <xsl:variable name="bt"
                    select="if (normalize-space(../../ram:ChargeIndicator/udt:Indicator) = ('true', '1')) then 'de la charge de niveau document (BT-103)' else 'de la remise de niveau document (BT-96)'"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-percent-4-2-positive($rate)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-percent-4-2-positive($rate)">
               <xsl:attribute name="id">BR-FR-DEC-04_BT-96_BT-103</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-04_BT-96_BT-103] : Le taux de TVA <xsl:text/>
                  <xsl:value-of select="$bt"/>
                  <xsl:text/> « <xsl:text/>
                  <xsl:value-of select="$rate"/>
                  <xsl:text/> » est invalide. Il doit être positif ou nul (sans signe « - »), comporter au plus 2 décimales (séparateur « . ») et au maximum 4 chiffres, séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M68"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax/ram:RateApplicablePercent"
                 priority="1002"
                 mode="M68">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax/ram:RateApplicablePercent"/>
      <xsl:variable name="rate" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-percent-4-2-positive($rate)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-percent-4-2-positive($rate)">
               <xsl:attribute name="id">BR-FR-DEC-04_BT-119</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-04_BT-119] : Le taux de TVA de la ventilation de TVA (BT-119) « <xsl:text/>
                  <xsl:value-of select="$rate"/>
                  <xsl:text/> » est invalide. Il doit être positif ou nul (sans signe « - »), comporter au plus 2 décimales (séparateur « . ») et au maximum 4 chiffres, séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M68"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:ApplicableTradeTax/ram:RateApplicablePercent"
                 priority="1001"
                 mode="M68">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:ApplicableTradeTax/ram:RateApplicablePercent"/>
      <xsl:variable name="rate" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-percent-4-2-positive($rate)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-percent-4-2-positive($rate)">
               <xsl:attribute name="id">BR-FR-DEC-04_BT-152</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-04_BT-152] : Ligne <xsl:text/>
                  <xsl:value-of select="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/>
                  <xsl:text/> : le taux de TVA de la ligne (BT-152) « <xsl:text/>
                  <xsl:value-of select="$rate"/>
                  <xsl:text/> » est invalide. Il doit être positif ou nul (sans signe « - »), comporter au plus 2 décimales (séparateur « . ») et au maximum 4 chiffres, séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M68"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="ram:CategoryTradeTax/ram:ExemptionReasonCode[not($isCreditNote)] | ram:ApplicableTradeTax/ram:ExemptionReasonCode[not($isCreditNote)]"
                 priority="1000"
                 mode="M68">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="ram:CategoryTradeTax/ram:ExemptionReasonCode[not($isCreditNote)] | ram:ApplicableTradeTax/ram:ExemptionReasonCode[not($isCreditNote)]"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="upper-case(normalize-space(.)) != 'VATEX-FR-CNWVAT'"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="upper-case(normalize-space(.)) != 'VATEX-FR-CNWVAT'">
               <xsl:attribute name="id">BR-FR-CO-18-BT</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CO-18-BT] : Valeur VATEX-FR-CNWVAT trouvée en : <xsl:text/>
                  <xsl:value-of select="string-join((ancestor-or-self::*)[position() ge 3]/name(), '/')"/>
                  <xsl:text/>.
        Si le code type (BT-3 : <xsl:text/>
                  <xsl:value-of select="$typeCode"/>
                  <xsl:text/>) est différent de <xsl:text/>
                  <xsl:value-of select="string-join($creditNoteTypeCodes, ', ')"/>
                  <xsl:text/> (la facture n'est pas un avoir), alors le code VATEX-FR-CNWVAT ne peut pas être utilisé comme motif d'exonération de TVA en ventilation de TVA, en ligne, ou en remise ou charge de niveau document (BT-121, EXT-FR-FE-179, EXT-FR-FE-188, EXT-FR-FE-190).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M68"/>
   </xsl:template>
   <xsl:template match="text()" priority="-1" mode="M68"/>
   <xsl:template match="@*|node()" priority="-2" mode="M68">
      <xsl:apply-templates select="*" mode="M68"/>
   </xsl:template>
   <!--PATTERN BR-FR-FORMATSBR-FR — Formats et listes : identifiants de facture, dates, types de document, pièces jointes, montants, quantités, prix-->
   <svrl:text xmlns:svrl="http://purl.oclc.org/dsdl/svrl">BR-FR — Formats et listes : identifiants de facture, dates, types de document, pièces jointes, montants, quantités, prix</svrl:text>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:ID"
                 priority="1039"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:ID"/>
      <xsl:variable name="value" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="string-length($value) le $maxInvIDLength"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="string-length($value) le $maxInvIDLength">
               <xsl:attribute name="id">BR-FR-01_BT-1</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-01_BT-1] : Le numéro de facture (BT-1) ne doit pas dépasser <xsl:text/>
                  <xsl:value-of select="$maxInvIDLength"/>
                  <xsl:text/> caractères. Longueur actuelle : <xsl:text/>
                  <xsl:value-of select="string-length($value)"/>
                  <xsl:text/>. Valeur : "<xsl:text/>
                  <xsl:value-of select="$value"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="matches(., $idPattern)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="matches(., $idPattern)">
               <xsl:attribute name="id">BR-FR-02_BT-1</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-02_BT-1] : Le numéro de facture (BT-1) "<xsl:text/>
                  <xsl:value-of select="."/>
                  <xsl:text/>" contient des caractères non autorisés : seuls les caractères alphanumériques et les symboles « + », « - », « _ » et « / » sont acceptés, sans espace.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceReferencedDocument/ram:IssuerAssignedID"
                 priority="1038"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceReferencedDocument/ram:IssuerAssignedID"/>
      <xsl:variable name="value" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="string-length($value) le $maxInvIDLength"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="string-length($value) le $maxInvIDLength">
               <xsl:attribute name="id">BR-FR-01_BT-25</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-01_BT-25] : Le numéro de la facture antérieure (BT-25) ne doit pas dépasser <xsl:text/>
                  <xsl:value-of select="$maxInvIDLength"/>
                  <xsl:text/> caractères. Longueur actuelle : <xsl:text/>
                  <xsl:value-of select="string-length($value)"/>
                  <xsl:text/>. Valeur : "<xsl:text/>
                  <xsl:value-of select="$value"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="matches(., $idPattern)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="matches(., $idPattern)">
               <xsl:attribute name="id">BR-FR-02_BT-25</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-02_BT-25] : Le numéro de la facture antérieure (BT-25) "<xsl:text/>
                  <xsl:value-of select="."/>
                  <xsl:text/>" contient des caractères non autorisés : seuls les caractères alphanumériques et les symboles « + », « - », « _ » et « / » sont acceptés, sans espace.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:InvoiceReferencedDocument/ram:IssuerAssignedID"
                 priority="1037"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:InvoiceReferencedDocument/ram:IssuerAssignedID"/>
      <xsl:variable name="value" select="normalize-space(.)"/>
      <xsl:variable name="lineID"
                    select="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="string-length($value) le $maxInvIDLength"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="string-length($value) le $maxInvIDLength">
               <xsl:attribute name="id">BR-FR-01_EXT-FR-FE-136</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-01_EXT-FR-FE-136] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : le numéro de la facture antérieure référencée en ligne (EXT-FR-FE-136) ne doit pas dépasser <xsl:text/>
                  <xsl:value-of select="$maxInvIDLength"/>
                  <xsl:text/> caractères. Longueur actuelle : <xsl:text/>
                  <xsl:value-of select="string-length($value)"/>
                  <xsl:text/>. Valeur : "<xsl:text/>
                  <xsl:value-of select="$value"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="matches(., $idPattern)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="matches(., $idPattern)">
               <xsl:attribute name="id">BR-FR-02_EXT-FR-FE-136</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-02_EXT-FR-FE-136] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : le numéro de la facture antérieure référencée en ligne (EXT-FR-FE-136) "<xsl:text/>
                  <xsl:value-of select="."/>
                  <xsl:text/>" contient des caractères non autorisés : seuls les caractères alphanumériques et les symboles « + », « - », « _ » et « / » sont acceptés, sans espace.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:IssueDateTime/udt:DateTimeString"
                 priority="1036"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:IssueDateTime/udt:DateTimeString"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-date-format(.)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-date-format(.)">
               <xsl:attribute name="id">BR-FR-03_BT-2</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-03_BT-2] : La date d'émission (BT-2) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="normalize-space(.)"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax/ram:TaxPointDate/udt:DateString"
                 priority="1035"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax/ram:TaxPointDate/udt:DateString"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-date-format(.)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-date-format(.)">
               <xsl:attribute name="id">BR-FR-03_BT-7</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-03_BT-7] : La date du fait générateur de la TVA (BT-7) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="normalize-space(.)"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradePaymentTerms/ram:DueDateDateTime/udt:DateTimeString"
                 priority="1034"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradePaymentTerms/ram:DueDateDateTime/udt:DateTimeString"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-date-format(.)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-date-format(.)">
               <xsl:attribute name="id">BR-FR-03_BT-9</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-03_BT-9] : La date d'échéance (BT-9) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="normalize-space(.)"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceReferencedDocument/ram:FormattedIssueDateTime/qdt:DateTimeString"
                 priority="1033"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceReferencedDocument/ram:FormattedIssueDateTime/qdt:DateTimeString"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-date-format(.)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-date-format(.)">
               <xsl:attribute name="id">BR-FR-03_BT-26</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-03_BT-26] : La date d'émission de la facture antérieure (BT-26) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="normalize-space(.)"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeDelivery/ram:ActualDeliverySupplyChainEvent/ram:OccurrenceDateTime/udt:DateTimeString"
                 priority="1032"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeDelivery/ram:ActualDeliverySupplyChainEvent/ram:OccurrenceDateTime/udt:DateTimeString"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-date-format(.)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-date-format(.)">
               <xsl:attribute name="id">BR-FR-03_BT-72</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-03_BT-72] : La date de livraison effective (BT-72) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="normalize-space(.)"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:BillingSpecifiedPeriod/ram:StartDateTime/udt:DateTimeString"
                 priority="1031"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:BillingSpecifiedPeriod/ram:StartDateTime/udt:DateTimeString"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-date-format(.)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-date-format(.)">
               <xsl:attribute name="id">BR-FR-03_BT-73</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-03_BT-73] : La date de début de période de facturation (BT-73) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="normalize-space(.)"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:BillingSpecifiedPeriod/ram:EndDateTime/udt:DateTimeString"
                 priority="1030"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:BillingSpecifiedPeriod/ram:EndDateTime/udt:DateTimeString"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-date-format(.)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-date-format(.)">
               <xsl:attribute name="id">BR-FR-03_BT-74</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-03_BT-74] : La date de fin de période de facturation (BT-74) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="normalize-space(.)"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:InvoiceReferencedDocument/ram:FormattedIssueDateTime/qdt:DateTimeString"
                 priority="1029"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:InvoiceReferencedDocument/ram:FormattedIssueDateTime/qdt:DateTimeString"/>
      <xsl:variable name="lineID"
                    select="normalize-space((../../../../ram:AssociatedDocumentLineDocument/ram:LineID)[1])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-date-format(.)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-date-format(.)">
               <xsl:attribute name="id">BR-FR-03_EXT-FR-FE-138</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-03_EXT-FR-FE-138] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : la date d'émission de la facture antérieure référencée en ligne (EXT-FR-FE-138) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="normalize-space(.)"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeDelivery/ram:ActualDeliverySupplyChainEvent/ram:OccurrenceDateTime/udt:DateTimeString"
                 priority="1028"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeDelivery/ram:ActualDeliverySupplyChainEvent/ram:OccurrenceDateTime/udt:DateTimeString"/>
      <xsl:variable name="lineID"
                    select="normalize-space((../../../../ram:AssociatedDocumentLineDocument/ram:LineID)[1])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-date-format(.)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-date-format(.)">
               <xsl:attribute name="id">BR-FR-03_EXT-FR-FE-158</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-03_EXT-FR-FE-158] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : la date de livraison effective en ligne (EXT-FR-FE-158) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="normalize-space(.)"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:BillingSpecifiedPeriod/ram:StartDateTime/udt:DateTimeString"
                 priority="1027"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:BillingSpecifiedPeriod/ram:StartDateTime/udt:DateTimeString"/>
      <xsl:variable name="lineID"
                    select="normalize-space((../../../../ram:AssociatedDocumentLineDocument/ram:LineID)[1])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-date-format(.)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-date-format(.)">
               <xsl:attribute name="id">BR-FR-03_BT-134</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-03_BT-134] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : la date de début de période de facturation de la ligne (BT-134) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="normalize-space(.)"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:BillingSpecifiedPeriod/ram:EndDateTime/udt:DateTimeString"
                 priority="1026"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:BillingSpecifiedPeriod/ram:EndDateTime/udt:DateTimeString"/>
      <xsl:variable name="lineID"
                    select="normalize-space((../../../../ram:AssociatedDocumentLineDocument/ram:LineID)[1])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-date-format(.)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-date-format(.)">
               <xsl:attribute name="id">BR-FR-03_BT-135</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-03_BT-135] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : la date de fin de période de facturation de la ligne (BT-135) doit être une date valide au format AAAAMMJJ, avec une année comprise entre 2000 et 2099. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="normalize-space(.)"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:TypeCode"
                 priority="1025"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:ExchangedDocument/ram:TypeCode"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space(.) = $documentTypeCodes"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="normalize-space(.) = $documentTypeCodes">
               <xsl:attribute name="id">BR-FR-04_BT-3</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-04_BT-3] : Le code type de document (BT-3) "<xsl:text/>
                  <xsl:value-of select="normalize-space(.)"/>
                  <xsl:text/>" n'est pas autorisé. Valeurs acceptées : <xsl:text/>
                  <xsl:value-of select="string-join($documentTypeCodes, ', ')"/>
                  <xsl:text/>. Les autres codes de la norme UNTDID 1001 ne doivent pas être utilisés.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialContract)         or (not($isSpecialContractMV) or ($typeCode != '' and not($isSelfBilled)))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialContract) or (not($isSpecialContractMV) or ($typeCode != '' and not($isSelfBilled)))">
               <xsl:attribute name="id">BR-FR-MV-13_BT-3</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-MV-13_BT-3] : Lorsque le cadre de facturation (BT-23) est S8, B8 ou M8, le code type de facture (BT-3) ne doit pas être un type auto-facturé (<xsl:text/>
                  <xsl:value-of select="string-join($selfBilledTypeCodes, ', ')"/>
                  <xsl:text/>). Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$typeCode"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSpecialContract)         or (not($isSpecialContractBD) or $isSelfBilled)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSpecialContract) or (not($isSpecialContractBD) or $isSelfBilled)">
               <xsl:attribute name="id">BR-FR-BD-13_BT-3</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-BD-13_BT-3] : Lorsque le cadre de facturation (BT-23) est S9, B9 ou M9, le code type de facture (BT-3) doit être un type auto-facturé (<xsl:text/>
                  <xsl:value-of select="string-join($selfBilledTypeCodes, ', ')"/>
                  <xsl:text/>). Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$typeCode"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceReferencedDocument/ram:TypeCode"
                 priority="1024"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:InvoiceReferencedDocument/ram:TypeCode"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space(.) = $documentTypeCodes"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="normalize-space(.) = $documentTypeCodes">
               <xsl:attribute name="id">BR-FR-04_EXT-FR-FE-02</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-04_EXT-FR-FE-02] : Le code type de la facture antérieure (EXT-FR-FE-02) "<xsl:text/>
                  <xsl:value-of select="normalize-space(.)"/>
                  <xsl:text/>" n'est pas autorisé. Valeurs acceptées : <xsl:text/>
                  <xsl:value-of select="string-join($documentTypeCodes, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:InvoiceReferencedDocument/ram:TypeCode"
                 priority="1023"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:InvoiceReferencedDocument/ram:TypeCode"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space(.) = $documentTypeCodes"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="normalize-space(.) = $documentTypeCodes">
               <xsl:attribute name="id">BR-FR-04_EXT-FR-FE-137</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-04_EXT-FR-FE-137] : Ligne <xsl:text/>
                  <xsl:value-of select="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/>
                  <xsl:text/> : le code type de la facture antérieure référencée en ligne (EXT-FR-FE-137) "<xsl:text/>
                  <xsl:value-of select="normalize-space(.)"/>
                  <xsl:text/>" n'est pas autorisé. Valeurs acceptées : <xsl:text/>
                  <xsl:value-of select="string-join($documentTypeCodes, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:AdditionalReferencedDocument[normalize-space(ram:TypeCode) = '916']/ram:Name"
                 priority="1022"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeAgreement/ram:AdditionalReferencedDocument[normalize-space(ram:TypeCode) = '916']/ram:Name"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space(.) = $attachmentCodes"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="normalize-space(.) = $attachmentCodes">
               <xsl:attribute name="id">BR-FR-17_BT-123</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-17_BT-123] : Le code de qualification de la pièce jointe (BT-123) "<xsl:text/>
                  <xsl:value-of select="normalize-space(.)"/>
                  <xsl:text/>" est invalide. Valeurs acceptées : <xsl:text/>
                  <xsl:value-of select="string-join($attachmentCodes, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeAllowanceCharge/ram:ActualAmount"
                 priority="1021"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeAllowanceCharge/ram:ActualAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <xsl:variable name="bt"
                    select="if (normalize-space(../ram:ChargeIndicator/udt:Indicator) = ('true', '1')) then 'de la charge de niveau document (BT-99)' else 'de la remise de niveau document (BT-92)'"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-2($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-2($amount)">
               <xsl:attribute name="id">BR-FR-DEC-01_BT-92_BT-99</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-01_BT-92_BT-99] : Le montant <xsl:text/>
                  <xsl:value-of select="$bt"/>
                  <xsl:text/> « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeAllowanceCharge/ram:BasisAmount"
                 priority="1020"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeAllowanceCharge/ram:BasisAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <xsl:variable name="bt"
                    select="if (normalize-space(../ram:ChargeIndicator/udt:Indicator) = ('true', '1')) then 'de la charge de niveau document (BT-100)' else 'de la remise de niveau document (BT-93)'"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-2($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-2($amount)">
               <xsl:attribute name="id">BR-FR-DEC-01_BT-93_BT-100</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-01_BT-93_BT-100] : Le montant de base <xsl:text/>
                  <xsl:value-of select="$bt"/>
                  <xsl:text/> « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:LineTotalAmount"
                 priority="1019"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:LineTotalAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-2($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-2($amount)">
               <xsl:attribute name="id">BR-FR-DEC-01_BT-106</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-01_BT-106] : La somme des montants nets des lignes (BT-106) « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Elle doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:AllowanceTotalAmount"
                 priority="1018"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:AllowanceTotalAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-2($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-2($amount)">
               <xsl:attribute name="id">BR-FR-DEC-01_BT-107</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-01_BT-107] : La somme des remises de niveau document (BT-107) « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Elle doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:ChargeTotalAmount"
                 priority="1017"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:ChargeTotalAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-2($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-2($amount)">
               <xsl:attribute name="id">BR-FR-DEC-01_BT-108</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-01_BT-108] : La somme des charges de niveau document (BT-108) « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Elle doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:TaxBasisTotalAmount"
                 priority="1016"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:TaxBasisTotalAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-2($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-2($amount)">
               <xsl:attribute name="id">BR-FR-DEC-01_BT-109</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-01_BT-109] : Le montant total HT (BT-109) « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:TaxTotalAmount"
                 priority="1015"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:TaxTotalAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <xsl:variable name="bt"
                    select="if ($accCurrency != '' and $accCurrency != $invCurrency and normalize-space(@currencyID) = $accCurrency) then 'BT-111, devise de comptabilisation' else 'BT-110, devise de facture'"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-2($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-2($amount)">
               <xsl:attribute name="id">BR-FR-DEC-01_BT-110_BT-111</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-01_BT-110_BT-111] : Le montant total de TVA (<xsl:text/>
                  <xsl:value-of select="$bt"/>
                  <xsl:text/>) « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:GrandTotalAmount"
                 priority="1014"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:GrandTotalAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-2($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-2($amount)">
               <xsl:attribute name="id">BR-FR-DEC-01_BT-112</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-01_BT-112] : Le montant total TTC (BT-112) « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:TotalPrepaidAmount"
                 priority="1013"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:TotalPrepaidAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-2($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-2($amount)">
               <xsl:attribute name="id">BR-FR-DEC-01_BT-113</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-01_BT-113] : Le montant déjà payé (BT-113) « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:RoundingAmount"
                 priority="1012"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:RoundingAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-2($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-2($amount)">
               <xsl:attribute name="id">BR-FR-DEC-01_BT-114</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-01_BT-114] : Le montant d'arrondi (BT-114) « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:DuePayableAmount"
                 priority="1011"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:DuePayableAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-2($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-2($amount)">
               <xsl:attribute name="id">BR-FR-DEC-01_BT-115</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-01_BT-115] : Le montant net à payer (BT-115) « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax/ram:BasisAmount"
                 priority="1010"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax/ram:BasisAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-2($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-2($amount)">
               <xsl:attribute name="id">BR-FR-DEC-01_BT-116</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-01_BT-116] : La base d'imposition de la ventilation de TVA (BT-116) « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Elle doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax/ram:CalculatedAmount"
                 priority="1009"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax/ram:CalculatedAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-2($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-2($amount)">
               <xsl:attribute name="id">BR-FR-DEC-01_BT-117</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-01_BT-117] : Le montant de TVA de la ventilation (BT-117) « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeSettlementLineMonetarySummation/ram:LineTotalAmount"
                 priority="1008"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeSettlementLineMonetarySummation/ram:LineTotalAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-2($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-2($amount)">
               <xsl:attribute name="id">BR-FR-DEC-01_BT-131</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-01_BT-131] : Ligne <xsl:text/>
                  <xsl:value-of select="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/>
                  <xsl:text/> : le montant net de la ligne (BT-131) « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeSettlementLineMonetarySummation/ram:TaxTotalAmount"
                 priority="1007"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeSettlementLineMonetarySummation/ram:TaxTotalAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <xsl:variable name="ext"
                    select="if ($accCurrency != '' and $accCurrency != $invCurrency and normalize-space(@currencyID) = $accCurrency) then 'EXT-FR-FE-182, devise de comptabilisation' else 'EXT-FR-FE-181, devise de facture'"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-2($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-2($amount)">
               <xsl:attribute name="id">BR-FR-DEC-01_EXT-FR-FE-181_182</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-01_EXT-FR-FE-181_182] : Ligne <xsl:text/>
                  <xsl:value-of select="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/>
                  <xsl:text/> : le montant total de TVA de la ligne (<xsl:text/>
                  <xsl:value-of select="$ext"/>
                  <xsl:text/>) « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeAllowanceCharge/ram:ActualAmount"
                 priority="1006"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeAllowanceCharge/ram:ActualAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <xsl:variable name="bt"
                    select="if (normalize-space(../ram:ChargeIndicator/udt:Indicator) = ('true', '1')) then 'de la charge de ligne (BT-141)' else 'de la remise de ligne (BT-136)'"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-2($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-2($amount)">
               <xsl:attribute name="id">BR-FR-DEC-01_BT-136_BT-141</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-01_BT-136_BT-141] : Ligne <xsl:text/>
                  <xsl:value-of select="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/>
                  <xsl:text/> : le montant <xsl:text/>
                  <xsl:value-of select="$bt"/>
                  <xsl:text/> « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeAllowanceCharge/ram:BasisAmount"
                 priority="1005"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeAllowanceCharge/ram:BasisAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <xsl:variable name="bt"
                    select="if (normalize-space(../ram:ChargeIndicator/udt:Indicator) = ('true', '1')) then 'de la charge de ligne (BT-142)' else 'de la remise de ligne (BT-137)'"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-2($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-2($amount)">
               <xsl:attribute name="id">BR-FR-DEC-01_BT-137_BT-142</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-01_BT-137_BT-142] : Ligne <xsl:text/>
                  <xsl:value-of select="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/>
                  <xsl:text/> : le montant de base <xsl:text/>
                  <xsl:value-of select="$bt"/>
                  <xsl:text/> « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeDelivery/ram:BilledQuantity"
                 priority="1004"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeDelivery/ram:BilledQuantity"/>
      <xsl:variable name="quantity" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-4($quantity)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-4($quantity)">
               <xsl:attribute name="id">BR-FR-DEC-02_BT-129</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-02_BT-129] : Ligne <xsl:text/>
                  <xsl:value-of select="normalize-space(../../ram:AssociatedDocumentLineDocument/ram:LineID)"/>
                  <xsl:text/> : la quantité facturée (BT-129) « <xsl:text/>
                  <xsl:value-of select="$quantity"/>
                  <xsl:text/> » est invalide. Elle doit comporter au plus 4 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeAgreement/ram:NetPriceProductTradePrice/ram:BasisQuantity"
                 priority="1003"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeAgreement/ram:NetPriceProductTradePrice/ram:BasisQuantity"/>
      <xsl:variable name="quantity" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-4($quantity)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-4($quantity)">
               <xsl:attribute name="id">BR-FR-DEC-02_BT-149</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-02_BT-149] : Ligne <xsl:text/>
                  <xsl:value-of select="normalize-space(../../../ram:AssociatedDocumentLineDocument/ram:LineID)"/>
                  <xsl:text/> : la quantité de base du prix (BT-149) « <xsl:text/>
                  <xsl:value-of select="$quantity"/>
                  <xsl:text/> » est invalide. Elle doit comporter au plus 4 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeAgreement/ram:NetPriceProductTradePrice/ram:ChargeAmount"
                 priority="1002"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeAgreement/ram:NetPriceProductTradePrice/ram:ChargeAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <xsl:variable name="lineID"
                    select="normalize-space((../../../ram:AssociatedDocumentLineDocument/ram:LineID)[1])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="if ($isSpecialContractBD) then custom:is-valid-decimal-19-6($amount) else custom:is-valid-decimal-19-6-positive($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="if ($isSpecialContractBD) then custom:is-valid-decimal-19-6($amount) else custom:is-valid-decimal-19-6-positive($amount)">
               <xsl:attribute name="id">BR-FR-DEC-03_BT-146</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
          [BR-FR-DEC-03_BT-146] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : le prix net (BT-146) « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Il doit comporter au plus 6 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu. <xsl:text/>
                  <xsl:value-of select="if ($isSpecialContractBD) then 'Un montant négatif est autorisé (cadre de facturation S9, B9 ou M9).' else 'Il doit être positif (sans signe « - »).'"/>
                  <xsl:text/>
               </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeAgreement/ram:GrossPriceProductTradePrice/ram:AppliedTradeAllowanceCharge/ram:ActualAmount"
                 priority="1001"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeAgreement/ram:GrossPriceProductTradePrice/ram:AppliedTradeAllowanceCharge/ram:ActualAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <xsl:variable name="lineID"
                    select="normalize-space((../../../../ram:AssociatedDocumentLineDocument/ram:LineID)[1])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="if ($isSpecialContractBD) then custom:is-valid-decimal-19-6($amount) else custom:is-valid-decimal-19-6-positive($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="if ($isSpecialContractBD) then custom:is-valid-decimal-19-6($amount) else custom:is-valid-decimal-19-6-positive($amount)">
               <xsl:attribute name="id">BR-FR-DEC-03_BT-147</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
          [BR-FR-DEC-03_BT-147] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : la remise sur prix (BT-147) « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Elle doit comporter au plus 6 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu. <xsl:text/>
                  <xsl:value-of select="if ($isSpecialContractBD) then 'Un montant négatif est autorisé (cadre de facturation S9, B9 ou M9).' else 'Elle doit être positive (sans signe « - »).'"/>
                  <xsl:text/>
               </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeAgreement/ram:GrossPriceProductTradePrice/ram:ChargeAmount"
                 priority="1000"
                 mode="M69">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="rsm:CrossIndustryInvoice/rsm:SupplyChainTradeTransaction/ram:IncludedSupplyChainTradeLineItem/ram:SpecifiedLineTradeAgreement/ram:GrossPriceProductTradePrice/ram:ChargeAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <xsl:variable name="lineID"
                    select="normalize-space((../../../ram:AssociatedDocumentLineDocument/ram:LineID)[1])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="if ($isSpecialContractBD) then custom:is-valid-decimal-19-6($amount) else custom:is-valid-decimal-19-6-positive($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="if ($isSpecialContractBD) then custom:is-valid-decimal-19-6($amount) else custom:is-valid-decimal-19-6-positive($amount)">
               <xsl:attribute name="id">BR-FR-DEC-03_BT-148</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
          [BR-FR-DEC-03_BT-148] : Ligne <xsl:text/>
                  <xsl:value-of select="$lineID"/>
                  <xsl:text/> : le prix brut (BT-148) « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Il doit comporter au plus 6 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu. <xsl:text/>
                  <xsl:value-of select="if ($isSpecialContractBD) then 'Un montant négatif est autorisé (cadre de facturation S9, B9 ou M9).' else 'Il doit être positif (sans signe « - »).'"/>
                  <xsl:text/>
               </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
   <xsl:template match="text()" priority="-1" mode="M69"/>
   <xsl:template match="@*|node()" priority="-2" mode="M69">
      <xsl:apply-templates select="*" mode="M69"/>
   </xsl:template>
</xsl:stylesheet>
