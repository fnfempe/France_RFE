<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<xsl:stylesheet xmlns:custom="http://www.example.org/custom"
                xmlns:iso="http://purl.oclc.org/dsdl/schematron"
                xmlns:qdt="urn:un:unece:uncefact:data:standard:QualifiedDataType:100"
                xmlns:ram="urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100"
                xmlns:rsm="urn:un:unece:uncefact:data:standard:CrossDomainAcknowledgementAndResponse:100"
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
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron"
                 name="custom:is-valid-date-format"
                 as="xs:boolean">
      <xsl:param name="date" as="xs:string?"/>
      <xsl:variable name="d" select="normalize-space($date)"/>
      <xsl:sequence select="matches($d, '^20[0-9]{6}$')       and concat(substring($d, 1, 4), '-', substring($d, 5, 2), '-', substring($d, 7, 2)) castable as xs:date"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron"
                 name="custom:is-valid-datetime-format"
                 as="xs:boolean">
      <xsl:param name="dateTime" as="xs:string?"/>
      <xsl:variable name="s" select="normalize-space($dateTime)"/>
      <xsl:sequence select="matches($s, '^20[0-9]{2}(0[1-9]|1[0-2])(0[1-9]|[12][0-9]|3[01])([01][0-9]|2[0-3])[0-5][0-9][0-5][0-9]$')       and concat(substring($s, 1, 4), '-', substring($s, 5, 2), '-', substring($s, 7, 2), 'T',       substring($s, 9, 2), ':', substring($s, 11, 2), ':', substring($s, 13, 2)) castable as xs:dateTime"/>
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
      <xsl:sequence select="matches($quantity, '^[-]?[0-9]{1,19}(\.[0-9]{1,4})?$') and string-length(replace($quantity, '\.', '')) le 19"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron"
                 name="custom:is-valid-decimal-19-6-positive"
                 as="xs:boolean">
      <xsl:param name="amount" as="xs:string?"/>
      <xsl:sequence select="matches($amount, '^[0-9]{1,19}(\.[0-9]{1,6})?$') and string-length(replace($amount, '\.', '')) le 19"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron"
                 name="custom:is-valid-decimal-19-6"
                 as="xs:boolean">
      <xsl:param name="amount" as="xs:string?"/>
      <xsl:sequence select="matches($amount, '^[-]?[0-9]{1,19}(\.[0-9]{1,6})?$') and string-length(replace($amount, '\.', '')) le 19"/>
   </xsl:function>
   <xsl:function xmlns="http://purl.oclc.org/dsdl/schematron"
                 name="custom:is-valid-percent-4-2-positive"
                 as="xs:boolean">
      <xsl:param name="percent" as="xs:string?"/>
      <xsl:sequence select="matches($percent, '^[0-9]{1,4}(\.[0-9]{1,2})?$') and string-length(replace($percent, '\.', '')) le 4"/>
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
         <svrl:ns-prefix-in-attribute-values uri="urn:un:unece:uncefact:data:standard:CrossDomainAcknowledgementAndResponse:100"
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
            <xsl:attribute name="id">BR-FR-CDV-ENTETE</xsl:attribute>
            <xsl:attribute name="name">Contrôles de l'en-tête du CDV : racine, document échangé, destinataires</xsl:attribute>
            <xsl:apply-templates/>
         </svrl:active-pattern>
         <xsl:apply-templates select="/" mode="M48"/>
         <svrl:active-pattern>
            <xsl:attribute name="document">
               <xsl:value-of select="document-uri(/)"/>
            </xsl:attribute>
            <xsl:attribute name="id">BR-FR-CDV-REPONSE</xsl:attribute>
            <xsl:attribute name="name">Contrôles du document de réponse et de la facture référencée</xsl:attribute>
            <xsl:apply-templates/>
         </svrl:active-pattern>
         <xsl:apply-templates select="/" mode="M49"/>
         <svrl:active-pattern>
            <xsl:attribute name="document">
               <xsl:value-of select="document-uri(/)"/>
            </xsl:attribute>
            <xsl:attribute name="id">BR-FR-CDV-STATUTS</xsl:attribute>
            <xsl:attribute name="name">Contrôles des détails de statut (MDG-37) et des données à reporter (MDG-43)</xsl:attribute>
            <xsl:apply-templates/>
         </svrl:active-pattern>
         <xsl:apply-templates select="/" mode="M50"/>
      </svrl:schematron-output>
   </xsl:template>
   <!--SCHEMATRON PATTERNS-->
   <xsl:param name="contextParameterMDT2"
              select="normalize-space((/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocumentContext/ram:BusinessProcessSpecifiedDocumentContextParameter/ram:ID)[1])"/>
   <xsl:param name="businessProcessCodes"
              select="('REGULATED', 'NON_REGULATED', 'B2C', 'B2CINT', 'B2BINT', 'OUTOFSCOPE')"/>
   <xsl:param name="maxPPFBusinessProcessLength" select="3"/>
   <xsl:param name="contextParameterMDT3"
              select="normalize-space(/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocumentContext/ram:GuidelineSpecifiedDocumentContextParameter/ram:ID)"/>
   <xsl:param name="isSentToPPF"
              select="$contextParameterMDT3 = 'urn.cpro.gouv.fr:1p0:CDV:einvoicingF2'"/>
   <xsl:param name="isNotSentToPPF"
              select="$contextParameterMDT3 = 'urn.cpro.gouv.fr:1p0:CDV:invoice'"/>
   <xsl:param name="isRecipientPPF"
              select="count(/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocument/ram:RecipientTradeParty) = 1     and exists(/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocument/ram:RecipientTradeParty     [normalize-space(ram:RoleCode) = 'DFH']     [ram:GlobalID[normalize-space(@schemeID) = '0238'][normalize-space(.) = '0000']])"/>
   <xsl:param name="documentTypeCodes"
              select="('380', '389', '393', '501', '386', '500', '384', '471', '472', '473', '261', '262', '381', '396', '502', '503')"/>
   <xsl:param name="roleCodesEM"
              select="('BY', 'SE', 'DL', 'AB', 'SR', 'PE', 'PR', 'II', 'IV', 'WK')"/>
   <xsl:param name="roleCodesDEST"
              select="('BY', 'SE', 'DL', 'AB', 'SR', 'PE', 'PR', 'II', 'IV', 'WK', 'DFH')"/>
   <xsl:param name="ackTypeCode"
              select="normalize-space((/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:TypeCode)[1])"/>
   <xsl:param name="isB2G"
              select="exists(/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocument/ram:SenderTradeParty/ram:GlobalID[normalize-space(@schemeID) = '0238'][normalize-space(.) = '9999'])"/>
   <xsl:param name="cdarTransmissionStatusCodes"
              select="('10', '51', '43', '8', '48')"/>
   <xsl:param name="cdarTreatmentStatusCodes"
              select="('45', '39', '37', '50', '49', '47', '46', '1', '5')"/>
   <xsl:param name="cdvStatusCode"
              select="('200', '201', '202', '203', '204', '205', '206', '207', '208', '209', '210', '211', '212', '213', '214',     '220', '221', '224', '225', '226', '227', '228',     '250', '251',     '300', '301', '400', '401', '500', '501', '601')"/>
   <xsl:param name="reasonRequiredStatusCodes"
              select="('206', '207', '208', '210', '213', '501')"/>
   <xsl:param name="statusReasonCodes"
              select="('RETRAIT_MAN_SERV', 'ST_CT_NON_DECLAR', 'SUPPR_COMP_AVOIR', 'TRANSF_PMNT_REGIE', 'CONTACT_ACHTR',     'NON_TRANSMISE', 'JUSTIF_ABS', 'ROUTAGE_ERR', 'AUTRE', 'COORD_BANC_ERR',     'TX_TVA_ERR', 'MONTANTTOTAL_ERR', 'CALCUL_ERR', 'NON_CONFORME', 'DOUBLON',     'DEST_INC', 'DEST_ERR', 'TRANSAC_INC', 'EMMET_INC', 'CONTRAT_TERM',     'DOUBLE_FACT', 'CMD_ERR', 'ADR_ERR', 'SIRET_ERR', 'CODE_ROUTAGE_ERR',     'REF_CT_ABSENT', 'REF_ERR', 'PU_ERR', 'REM_ERR', 'QTE_ERR',     'ART_ERR', 'MODPAI_ERR', 'QUALITE_ERR', 'LIVR_INCOMP',     'REJ_SEMAN', 'REJ_UNI', 'REJ_COH', 'REJ_ADR', 'REJ_CONT_B2G', 'REJ_REF_PJ', 'REJ_ASS_PJ',     'IRR_VIDE_F', 'IRR_TYPE_F', 'IRR_SYNTAX', 'IRR_TAILLE_PJ', 'IRR_NOM_PJ',     'IRR_VID_PJ', 'IRR_EXT_DOC', 'IRR_TAILLE_F', 'IRR_ANTIVIRUS', 'IRR_NOM_F')"/>
   <xsl:param name="reasonStatus200Depose" select="('NON_TRANSMISE')"/>
   <xsl:param name="reasonStatus206AppPartiel"
              select="('AUTRE', 'CMD_ERR', 'SIRET_ERR', 'CODE_ROUTAGE_ERR', 'REF_CT_ABSENT', 'REF_ERR', 'PU_ERR', 'REM_ERR', 'QTE_ERR', 'ART_ERR', 'MODPAI_ERR', 'QUALITE_ERR', 'LIVR_INCOMP')"/>
   <xsl:param name="reasonStatus207Litige"
              select="('AUTRE', 'COORD_BANC_ERR', 'TX_TVA_ERR', 'MONTANTTOTAL_ERR', 'CALCUL_ERR', 'NON_CONFORME', 'DOUBLON', 'DEST_ERR', 'TRANSAC_INC', 'EMMET_INC', 'CONTRAT_TERM', 'DOUBLE_FACT', 'CMD_ERR', 'ADR_ERR', 'SIRET_ERR', 'CODE_ROUTAGE_ERR', 'REF_CT_ABSENT', 'REF_ERR', 'PU_ERR', 'REM_ERR', 'QTE_ERR', 'ART_ERR', 'MODPAI_ERR', 'QUALITE_ERR', 'LIVR_INCOMP')"/>
   <xsl:param name="reasonStatus208Suspendue"
              select="('JUSTIF_ABS', 'COORD_BANC_ERR', 'CMD_ERR', 'SIRET_ERR', 'CODE_ROUTAGE_ERR', 'REF_CT_ABSENT', 'REF_ERR')"/>
   <xsl:param name="reasonStatus210Refus"
              select="('TX_TVA_ERR', 'MONTANTTOTAL_ERR', 'CALCUL_ERR', 'NON_CONFORME', 'DOUBLON', 'DEST_ERR', 'TRANSAC_INC', 'EMMET_INC', 'CONTRAT_TERM', 'DOUBLE_FACT', 'CMD_ERR', 'ADR_ERR', 'REF_CT_ABSENT')"/>
   <xsl:param name="reasonStatus210RefusB2G"
              select="('RETRAIT_MAN_SERV', 'ST_CT_NON_DECLAR', 'SUPPR_COMP_AVOIR', 'TRANSF_PMNT_REGIE', 'CONTACT_ACHTR', 'AUTRE', 'COORD_BANC_ERR', 'TX_TVA_ERR', 'MONTANTTOTAL_ERR', 'CALCUL_ERR', 'NON_CONFORME', 'DOUBLON', 'DEST_ERR', 'TRANSAC_INC', 'EMMET_INC', 'CONTRAT_TERM', 'DOUBLE_FACT', 'CMD_ERR', 'ADR_ERR', 'REF_CT_ABSENT', 'LIVR_INCOMP')"/>
   <xsl:param name="reasonStatus213Rejet"
              select="('MONTANTTOTAL_ERR', 'CALCUL_ERR', 'DOUBLON', 'DEST_INC', 'ADR_ERR', 'REJ_SEMAN', 'REJ_UNI', 'REJ_COH', 'REJ_ADR', 'REJ_CONT_B2G', 'REJ_REF_PJ', 'REJ_ASS_PJ')"/>
   <xsl:param name="reasonStatus221ErrRoutage" select="('ROUTAGE_ERR')"/>
   <xsl:param name="reasonStatus501Irrecevable"
              select="('IRR_VIDE_F', 'IRR_TYPE_F', 'IRR_SYNTAX', 'IRR_TAILLE_PJ', 'IRR_NOM_PJ', 'IRR_VID_PJ', 'IRR_EXT_DOC', 'IRR_TAILLE_F', 'IRR_ANTIVIRUS', 'IRR_NOM_F')"/>
   <xsl:param name="reasonsByStatus"
              select="(     for $r in $reasonStatus200Depose return concat('200#', $r),     for $r in $reasonStatus206AppPartiel return concat('206#', $r),     for $r in $reasonStatus207Litige return concat('207#', $r),     for $r in $reasonStatus208Suspendue return concat('208#', $r),     for $r in (if ($isB2G) then $reasonStatus210RefusB2G else $reasonStatus210Refus) return concat('210#', $r),     for $r in $reasonStatus213Rejet return concat('213#', $r),     for $r in $reasonStatus221ErrRoutage return concat('221#', $r),     for $r in $reasonStatus501Irrecevable return concat('501#', $r))"/>
   <xsl:param name="requestedActionCodes"
              select="('NOA', 'PIN', 'NIN', 'CNF', 'CNP', 'CNA', 'OTH')"/>
   <xsl:param name="MDT207Codes"
              select="('MEN', 'MPA', 'RAP', 'ESC', 'RAB', 'REM', 'MAP', 'MAPTTC', 'MNA', 'MNATTC', 'CBB', 'DIV', 'DVA', 'MAJ')"/>
   <xsl:param name="vatRates"
              select="(0, 0.9, 1.05, 1.75, 2.1, 5.5, 7, 8.5, 9.2, 9.6, 10, 13, 19.6, 20, 20.6)"/>
   <xsl:param name="vatRatePattern" select="'^(0|[1-9][0-9]*)(\.[0-9]{1,2})?$'"/>
   <xsl:param name="maxObjectIDLength" select="100"/>
   <xsl:param name="maxInvIDLength" select="35"/>
   <xsl:param name="invoiceIDPattern" select="'^[A-Za-z0-9+_/\-]+$'"/>
   <xsl:param name="currencyCodes"
              select="('AED','AFN','ALL','AMD','AOA','ARS','AUD','AWG','AZN','BAM','BBD','BDT','BHD','BIF','BMD','BND','BOB','BOV','BRL','BSD',     'BTN','BWP','BYN','BZD','CAD','CDF','CHE','CHF','CHW','CLF','CLP','CNY','CNH','COP','COU','CRC','CUP','CVE','CZK','DJF',     'DKK','DOP','DZD','EGP','ERN','ETB','EUR','FJD','FKP','GBP','GEL','GHS','GIP','GMD','GNF','GTQ','GYD','HKD','HNL','HTG',     'HUF','IDR','ILS','INR','IQD','IRR','ISK','JMD','JOD','JPY','KES','KGS','KHR','KMF','KPW','KRW','KWD','KYD','KZT','LAK',     'LBP','LKR','LRD','LSL','LYD','MAD','MDL','MGA','MKD','MMK','MNT','MOP','MRU','MUR','MVR','MWK','MXN','MXV','MYR','MZN',     'NAD','NGN','NIO','NOK','NPR','NZD','OMR','PAB','PEN','PGK','PHP','PKR','PLN','PYG','QAR','RON','RSD','RUB','RWF','SAR',     'SBD','SCR','SDG','SEK','SGD','SHP','SLE','SOS','SRD','SSP','STN','SVC','SYP','SZL','THB','TJS','TMT','TND','TOP','TRY',     'TTD','TWD','TZS','UAH','UGX','USD','USN','UYI','UYU','UYW','UZS','VED','VES','VND','VUV','WST','XAF','XAG','XAU','XBA',     'XBB','XBC','XBD','XCD','XCG','XDR','XOF','XPD','XPF','XPT','XSU','XTS','XUA','XXX','YER','ZAR','ZMW','ZWG')"/>
   <!--PATTERN BR-FR-CDV-ENTETEContrôles de l'en-tête du CDV : racine, document échangé, destinataires-->
   <svrl:text xmlns:svrl="http://purl.oclc.org/dsdl/svrl">Contrôles de l'en-tête du CDV : racine, document échangé, destinataires</svrl:text>
   <!--RULE -->
   <xsl:template match="/rsm:CrossDomainAcknowledgementAndResponse"
                 priority="1003"
                 mode="M48">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossDomainAcknowledgementAndResponse"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$contextParameterMDT3 != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="$contextParameterMDT3 != ''">
               <xsl:attribute name="id">BR-FR-CDV-01_MDG-3</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-01_MDG-3] : Le profil du CDV (MDG-3 / MDT-3) est obligatoire. État actuel : <xsl:text/>
                  <xsl:value-of select="if (empty(rsm:ExchangedDocumentContext/ram:GuidelineSpecifiedDocumentContextParameter/ram:ID)) then 'absent' else 'présent mais vide'"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$contextParameterMDT3 = '' or $isSentToPPF or $isNotSentToPPF"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="$contextParameterMDT3 = '' or $isSentToPPF or $isNotSentToPPF">
               <xsl:attribute name="id">BR-FR-CDV-02_MDT-3</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-02_MDT-3] : Le profil du CDV (MDT-3) doit être "urn.cpro.gouv.fr:1p0:CDV:invoice" ou "urn.cpro.gouv.fr:1p0:CDV:einvoicingF2". Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$contextParameterMDT3"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSentToPPF) or $isRecipientPPF"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSentToPPF) or $isRecipientPPF">
               <xsl:attribute name="id">BR-FR-CDV-02_MDT-59</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-02_MDT-59] : Le profil "urn.cpro.gouv.fr:1p0:CDV:einvoicingF2" (MDT-3) n'est autorisé que si le seul destinataire (MDT-59) est le PPF (rôle DFH, matricule 0000 en schéma 0238). Nombre de destinataires : <xsl:text/>
                  <xsl:value-of select="count(rsm:ExchangedDocument/ram:RecipientTradeParty)"/>
                  <xsl:text/>, rôle(s) : "<xsl:text/>
                  <xsl:value-of select="string-join(rsm:ExchangedDocument/ram:RecipientTradeParty/ram:RoleCode/normalize-space(.), ', ')"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:variable name="ackDocs" select="rsm:AcknowledgementDocument"/>
      <xsl:variable name="multipleIndicator"
                    select="normalize-space(($ackDocs/ram:MultipleReferencesIndicator/udt:Indicator)[1])"/>
      <xsl:variable name="references" select="$ackDocs/ram:ReferenceReferencedDocument"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$multipleIndicator = ('false', '0')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="$multipleIndicator = ('false', '0')">
               <xsl:attribute name="id">BR-FR-CDV-21_MDT-74</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-21_MDT-74] : L'indicateur CDV MONO / MULTI (MDT-74) est obligatoire et doit valoir "false" (CDV relatif à un unique document). Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="if ($multipleIndicator = '') then 'absent' else $multipleIndicator"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="count($ackDocs) = 1"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="count($ackDocs) = 1">
               <xsl:attribute name="id">BR-FR-CDV-21_MDG-25</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-21_MDG-25] : Un CDV MONO ne doit contenir qu'un seul document de réponse (rsm:AcknowledgementDocument). Nombre trouvé : <xsl:text/>
                  <xsl:value-of select="count($ackDocs)"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="count($references) = 1"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="count($references) = 1">
               <xsl:attribute name="id">BR-FR-CDV-21_MDG-28</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-21_MDG-28] : Un CDV MONO ne doit référencer qu'une seule facture (ram:ReferenceReferencedDocument). Nombre trouvé : <xsl:text/>
                  <xsl:value-of select="count($references)"/>
                  <xsl:text/>, facture(s) : <xsl:text/>
                  <xsl:value-of select="string-join($references/normalize-space((ram:IssuerAssignedID)[1]), ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="if ($isRecipientPPF)         then string-length($contextParameterMDT2) le $maxPPFBusinessProcessLength         else $contextParameterMDT2 = $businessProcessCodes"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="if ($isRecipientPPF) then string-length($contextParameterMDT2) le $maxPPFBusinessProcessLength else $contextParameterMDT2 = $businessProcessCodes">
               <xsl:attribute name="id">BR-FR-CDV-CL-01_MDT-2</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-CL-01_MDT-2] : <xsl:text/>
                  <xsl:value-of select="if ($isRecipientPPF)           then concat('Pour un CDV destiné au PPF (destinataire unique DFH, matricule 0000), MDT-2 doit comporter au plus ', $maxPPFBusinessProcessLength, ' caractères.')           else concat('MDT-2 doit être l''une des valeurs suivantes : ', string-join($businessProcessCodes, ', '), '.')"/>
                  <xsl:text/> Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$contextParameterMDT2"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M48"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocument"
                 priority="1002"
                 mode="M48">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocument"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space((ram:ID)[1]) != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="normalize-space((ram:ID)[1]) != ''">
               <xsl:attribute name="id">BR-FR-CDV-03_MDT-4</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-03_MDT-4] : L'identifiant du CDV (MDT-4) est obligatoire. État actuel : <xsl:text/>
                  <xsl:value-of select="if (empty(ram:ID)) then 'absent' else 'présent mais vide'"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:variable name="issueDateTime"
                    select="normalize-space((ram:IssueDateTime/udt:DateTimeString)[1])"/>
      <xsl:variable name="issueDateTimeFormat"
                    select="normalize-space((ram:IssueDateTime/udt:DateTimeString/@format)[1])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$issueDateTime != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="$issueDateTime != ''">
               <xsl:attribute name="id">BR-FR-CDV-04_MDG-4</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-04_MDG-4] : La date et l'heure d'émission du CDV (MDG-4) sont obligatoires. État actuel : <xsl:text/>
                  <xsl:value-of select="if (empty(ram:IssueDateTime/udt:DateTimeString)) then 'absente' else 'présente mais vide'"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$issueDateTime = '' or ($issueDateTimeFormat = '204' and custom:is-valid-datetime-format($issueDateTime))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="$issueDateTime = '' or ($issueDateTimeFormat = '204' and custom:is-valid-datetime-format($issueDateTime))">
               <xsl:attribute name="id">BR-FR-CDV-04_MDG-4_format</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-04_MDG-4_format] : La date et l'heure d'émission du CDV (MDG-4) doivent être valides au format 204 (AAAAMMJJhhmmss). Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$issueDateTime"/>
                  <xsl:text/>", format : "<xsl:text/>
                  <xsl:value-of select="$issueDateTimeFormat"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="exists(ram:SenderTradeParty)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="exists(ram:SenderTradeParty)">
               <xsl:attribute name="id">BR-FR-CDV-05_MDG-9</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-05_MDG-9] : Le bloc émetteur du CDV (MDG-9) est obligatoire.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty(ram:SenderTradeParty) or normalize-space((ram:SenderTradeParty/ram:RoleCode)[1]) != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty(ram:SenderTradeParty) or normalize-space((ram:SenderTradeParty/ram:RoleCode)[1]) != ''">
               <xsl:attribute name="id">BR-FR-CDV-06_MDT-21</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-06_MDT-21] : Le rôle de l'émetteur du CDV (MDT-21) est obligatoire. État actuel : <xsl:text/>
                  <xsl:value-of select="if (empty(ram:SenderTradeParty/ram:RoleCode)) then 'absent' else 'présent mais vide'"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:variable name="issuerID"
                    select="normalize-space((ram:IssuerTradeParty/ram:GlobalID[normalize-space(.) != ''])[1])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($ackTypeCode = ('23', '305')) or (not($ackTypeCode = '23' or $isSentToPPF) or $issuerID != '')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($ackTypeCode = ('23', '305')) or (not($ackTypeCode = '23' or $isSentToPPF) or $issuerID != '')">
               <xsl:attribute name="id">BR-FR-CDV-07_MDT-38_yes</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-07_MDT-38_yes] : L'identifiant du créateur du statut (MDT-38) doit être renseigné <xsl:text/>
                  <xsl:value-of select="if ($ackTypeCode = '23') then 'pour un statut de traitement (MDT-77 = 23)' else 'pour un statut de transmission (MDT-77 = 305) transmis au PPF (MDT-3 = urn.cpro.gouv.fr:1p0:CDV:einvoicingF2)'"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($ackTypeCode = ('23', '305')) or ($ackTypeCode != '305' or $isSentToPPF or empty(ram:IssuerTradeParty/ram:GlobalID))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($ackTypeCode = ('23', '305')) or ($ackTypeCode != '305' or $isSentToPPF or empty(ram:IssuerTradeParty/ram:GlobalID))">
               <xsl:attribute name="id">BR-FR-CDV-07_MDT-38_no</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-07_MDT-38_no] : Pour un statut de transmission (MDT-77 = 305) qui n'est pas transmis au PPF, l'identifiant du créateur du statut (MDT-38) ne doit pas être transmis. Identifiant(s) trouvé(s) (<xsl:text/>
                  <xsl:value-of select="count(ram:IssuerTradeParty/ram:GlobalID)"/>
                  <xsl:text/>) : "<xsl:text/>
                  <xsl:value-of select="string-join(ram:IssuerTradeParty/ram:GlobalID/normalize-space(.), ', ')"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:variable name="senderRole"
                    select="normalize-space((ram:SenderTradeParty/ram:RoleCode)[1])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($ackTypeCode = ('305', '23')) or ($ackTypeCode != '305' or $senderRole = 'WK')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($ackTypeCode = ('305', '23')) or ($ackTypeCode != '305' or $senderRole = 'WK')">
               <xsl:attribute name="id">BR-FR-CDV-CL-02_MDT-21_305</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-CL-02_MDT-21_305] : Lorsque le type de CDV (MDT-77) est "305" (statut de transmission), le rôle de l'émetteur (MDT-21) doit être "WK". Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$senderRole"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($ackTypeCode = ('305', '23')) or ($ackTypeCode != '23' or $senderRole = $roleCodesEM)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($ackTypeCode = ('305', '23')) or ($ackTypeCode != '23' or $senderRole = $roleCodesEM)">
               <xsl:attribute name="id">BR-FR-CDV-CL-02_MDT-21_23</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-CL-02_MDT-21_23] : Lorsque le type de CDV (MDT-77) est "23" (statut de traitement), le rôle de l'émetteur (MDT-21) doit être l'un des suivants : <xsl:text/>
                  <xsl:value-of select="string-join($roleCodesEM, ', ')"/>
                  <xsl:text/>. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$senderRole"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:variable name="issuerRole"
                    select="normalize-space((ram:IssuerTradeParty/ram:RoleCode)[1])"/>
      <xsl:variable name="issuerRoleCodes23" select="$roleCodesEM[. != 'WK']"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($ackTypeCode = ('305', '23')) or ($ackTypeCode != '305' or $issuerRole = 'WK')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($ackTypeCode = ('305', '23')) or ($ackTypeCode != '305' or $issuerRole = 'WK')">
               <xsl:attribute name="id">BR-FR-CDV-CL-03_MDT-40_305</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-CL-03_MDT-40_305] : Lorsque le type de CDV (MDT-77) est "305" (statut de transmission), le rôle du créateur (Issuer) du statut (MDT-40) doit être "WK". Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$issuerRole"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($ackTypeCode = ('305', '23')) or ($ackTypeCode != '23' or $issuerRole = $issuerRoleCodes23)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($ackTypeCode = ('305', '23')) or ($ackTypeCode != '23' or $issuerRole = $issuerRoleCodes23)">
               <xsl:attribute name="id">BR-FR-CDV-CL-03_MDT-40_23</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-CL-03_MDT-40_23] : Lorsque le type de CDV (MDT-77) est "23" (statut de traitement), le rôle du créateur (Issuer) du statut (MDT-40) doit être l'un des suivants : <xsl:text/>
                  <xsl:value-of select="string-join($issuerRoleCodes23, ', ')"/>
                  <xsl:text/>. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$issuerRole"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M48"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocument/ram:RecipientTradeParty[not(normalize-space((ram:RoleCode)[1]) = ('WK', 'DFH'))]"
                 priority="1001"
                 mode="M48">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocument/ram:RecipientTradeParty[not(normalize-space((ram:RoleCode)[1]) = ('WK', 'DFH'))]"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space((ram:URIUniversalCommunication/ram:URIID)[1]) != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="normalize-space((ram:URIUniversalCommunication/ram:URIID)[1]) != ''">
               <xsl:attribute name="id">BR-FR-CDV-08_MDT-73</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-08_MDT-73] : Lorsque le rôle du destinataire (MDT-59) n'est ni "WK" ni "DFH", son adresse électronique (MDT-73) est obligatoire. Destinataire n° <xsl:text/>
                  <xsl:value-of select="count(preceding-sibling::ram:RecipientTradeParty) + 1"/>
                  <xsl:text/>, rôle : "<xsl:text/>
                  <xsl:value-of select="normalize-space((ram:RoleCode)[1])"/>
                  <xsl:text/>", adresse : <xsl:text/>
                  <xsl:value-of select="if (empty(ram:URIUniversalCommunication/ram:URIID)) then 'absente' else 'présente mais vide'"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M48"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocument/ram:RecipientTradeParty/ram:RoleCode"
                 priority="1000"
                 mode="M48">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:ExchangedDocument/ram:RecipientTradeParty/ram:RoleCode"/>
      <xsl:variable name="recipientRole" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$recipientRole = $roleCodesDEST"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="$recipientRole = $roleCodesDEST">
               <xsl:attribute name="id">BR-FR-CDV-CL-04_MDT-59</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-CL-04_MDT-59] : Le rôle du destinataire (MDT-59), s'il est présent, doit être l'un des suivants : <xsl:text/>
                  <xsl:value-of select="string-join($roleCodesDEST, ', ')"/>
                  <xsl:text/>. Destinataire n° <xsl:text/>
                  <xsl:value-of select="count(../preceding-sibling::ram:RecipientTradeParty) + 1"/>
                  <xsl:text/> (identifiant : "<xsl:text/>
                  <xsl:value-of select="normalize-space((../ram:GlobalID)[1])"/>
                  <xsl:text/>"), valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$recipientRole"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M48"/>
   </xsl:template>
   <xsl:template match="text()" priority="-1" mode="M48"/>
   <xsl:template match="@*|node()" priority="-2" mode="M48">
      <xsl:apply-templates select="*" mode="M48"/>
   </xsl:template>
   <!--PATTERN BR-FR-CDV-REPONSEContrôles du document de réponse et de la facture référencée-->
   <svrl:text xmlns:svrl="http://purl.oclc.org/dsdl/svrl">Contrôles du document de réponse et de la facture référencée</svrl:text>
   <!--RULE -->
   <xsl:template match="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument"
                 priority="1005"
                 mode="M49">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument"/>
      <xsl:variable name="ackType" select="normalize-space((ram:TypeCode)[1])"/>
      <xsl:variable name="timestamp"
                    select="normalize-space((ram:IssueDateTime/udt:DateTimeString)[1])"/>
      <xsl:variable name="timestampFormat"
                    select="normalize-space((ram:IssueDateTime/udt:DateTimeString/@format)[1])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$ackType = ('23', '305')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="$ackType = ('23', '305')">
               <xsl:attribute name="id">BR-FR-CDV-09_MDT-77</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-09_MDT-77] : Le type de CDV (MDT-77) est obligatoire et doit être "23" (statut de traitement) ou "305" (statut de transmission). Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="if ($ackType = '') then 'absent' else $ackType"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$timestampFormat = '204' and custom:is-valid-datetime-format($timestamp)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="$timestampFormat = '204' and custom:is-valid-datetime-format($timestamp)">
               <xsl:attribute name="id">BR-FR-CDV-18_MDT-78</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-18_MDT-78] : L'horodatage de création du statut (MDT-78) est obligatoire et doit être une date et heure valides (heure CET) au format 204 (AAAAMMJJhhmmss). Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$timestamp"/>
                  <xsl:text/>", format : "<xsl:text/>
                  <xsl:value-of select="$timestampFormat"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M49"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument"
                 priority="1004"
                 mode="M49">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument"/>
      <xsl:variable name="invoiceID" select="normalize-space((ram:IssuerAssignedID)[1])"/>
      <xsl:variable name="is501" select="normalize-space(ram:ProcessConditionCode) = '501'"/>
      <xsl:variable name="maxLength"
                    select="if ($is501) then $maxObjectIDLength else $maxInvIDLength"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$invoiceID != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="$invoiceID != ''">
               <xsl:attribute name="id">BR-FR-CDV-10_MDT-87</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-10_MDT-87] : L'identifiant de la facture référencée (MDT-87) est obligatoire.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="string-length($invoiceID) le $maxLength"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="string-length($invoiceID) le $maxLength">
               <xsl:attribute name="id">BR-FR-CDV-10_MDT-87_length</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-10_MDT-87_length] : L'identifiant de la facture référencée (MDT-87) ne doit pas dépasser <xsl:text/>
                  <xsl:value-of select="$maxLength"/>
                  <xsl:text/> caractères<xsl:text/>
                  <xsl:value-of select="if ($is501) then ' pour un statut 501 (Irrecevable)' else ''"/>
                  <xsl:text/>. Longueur actuelle : <xsl:text/>
                  <xsl:value-of select="string-length($invoiceID)"/>
                  <xsl:text/>, valeur : "<xsl:text/>
                  <xsl:value-of select="$invoiceID"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$is501 or $invoiceID = '' or matches($invoiceID, $invoiceIDPattern)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="$is501 or $invoiceID = '' or matches($invoiceID, $invoiceIDPattern)">
               <xsl:attribute name="id">BR-FR-CDV-10_MDT-87_characters</xsl:attribute>
               <xsl:attribute name="flag">warning</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-10_MDT-87_characters] : L'identifiant de la facture référencée (MDT-87) contient des caractères non autorisés pour un numéro de facture (lettres, chiffres, + _ / -). Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$invoiceID"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:variable name="invoiceDate"
                    select="normalize-space((ram:FormattedIssueDateTime/qdt:DateTimeString)[1])"/>
      <xsl:variable name="invoiceDateFormat"
                    select="normalize-space((ram:FormattedIssueDateTime/qdt:DateTimeString/@format)[1])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space(ram:ProcessConditionCode) = '501' or $invoiceDate != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="normalize-space(ram:ProcessConditionCode) = '501' or $invoiceDate != ''">
               <xsl:attribute name="id">BR-FR-CDV-11_MDG-35</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-11_MDG-35] : La date de la facture référencée (MDG-35 / MDT-100) est obligatoire, sauf si le statut (MDT-105) est 501 (Irrecevable). Facture "<xsl:text/>
                  <xsl:value-of select="normalize-space((ram:IssuerAssignedID)[1])"/>
                  <xsl:text/>" (MDT-87), statut actuel : "<xsl:text/>
                  <xsl:value-of select="normalize-space(ram:ProcessConditionCode)"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$invoiceDate = ''         or ($invoiceDateFormat = '102' and custom:is-valid-date-format($invoiceDate))         or ($invoiceDateFormat = '204' and custom:is-valid-datetime-format($invoiceDate))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="$invoiceDate = '' or ($invoiceDateFormat = '102' and custom:is-valid-date-format($invoiceDate)) or ($invoiceDateFormat = '204' and custom:is-valid-datetime-format($invoiceDate))">
               <xsl:attribute name="id">BR-FR-CDV-11_MDT-100_format</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-11_MDT-100_format] : La date de la facture référencée (MDT-100) doit être une date valide au format 102 (AAAAMMJJ) ou une date et heure valides au format 204 (AAAAMMJJhhmmss), avec une année comprise entre 2000 et 2099, le format étant indiqué en MDT-100-1. Facture "<xsl:text/>
                  <xsl:value-of select="normalize-space((ram:IssuerAssignedID)[1])"/>
                  <xsl:text/>" (MDT-87), valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$invoiceDate"/>
                  <xsl:text/>", format (MDT-100-1) : "<xsl:text/>
                  <xsl:value-of select="$invoiceDateFormat"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space((ram:ProcessConditionCode)[1]) != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="normalize-space((ram:ProcessConditionCode)[1]) != ''">
               <xsl:attribute name="id">BR-FR-CDV-12_MDT-105</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-12_MDT-105] : Le code statut de la facture (MDT-105) est obligatoire. Facture "<xsl:text/>
                  <xsl:value-of select="normalize-space((ram:IssuerAssignedID)[1])"/>
                  <xsl:text/>" (MDT-87), état actuel : <xsl:text/>
                  <xsl:value-of select="if (empty(ram:ProcessConditionCode)) then 'absent' else 'présent mais vide'"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:variable name="sellerIDs"
                    select="ram:IssuerTradeParty/ram:GlobalID[normalize-space(.) != '']"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space(ram:ProcessConditionCode) = '501' or exists($sellerIDs)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="normalize-space(ram:ProcessConditionCode) = '501' or exists($sellerIDs)">
               <xsl:attribute name="id">BR-FR-CDV-13_MDT-129</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-13_MDT-129] : L'identifiant du vendeur de la facture référencée (MDT-129) est obligatoire, sauf si le statut (MDT-105) est 501 (Irrecevable). Au moins une valeur doit correspondre à l'identifiant légal du vendeur de la facture (BT-30). Facture "<xsl:text/>
                  <xsl:value-of select="normalize-space((ram:IssuerAssignedID)[1])"/>
                  <xsl:text/>" (MDT-87), statut actuel : "<xsl:text/>
                  <xsl:value-of select="normalize-space(ram:ProcessConditionCode)"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space(ram:ProcessConditionCode) = '501' or empty($sellerIDs) or exists($sellerIDs[normalize-space(@schemeID) = '0002'])"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="normalize-space(ram:ProcessConditionCode) = '501' or empty($sellerIDs) or exists($sellerIDs[normalize-space(@schemeID) = '0002'])">
               <xsl:attribute name="id">BR-FR-CDV-13_MDT-129-2</xsl:attribute>
               <xsl:attribute name="flag">warning</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-13_MDT-129-2] : Aucun identifiant du vendeur (MDT-129) n'a le schéma 0002 (SIREN). C'est une erreur, sauf si le vendeur n'est pas assujetti à la TVA. Facture "<xsl:text/>
                  <xsl:value-of select="normalize-space((ram:IssuerAssignedID)[1])"/>
                  <xsl:text/>" (MDT-87), schéma(s) présent(s) : <xsl:text/>
                  <xsl:value-of select="string-join($sellerIDs/normalize-space(@schemeID), ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:variable name="status15" select="normalize-space(ram:ProcessConditionCode)"/>
      <xsl:variable name="currentReasonCodes"
                    select="ram:SpecifiedDocumentStatus[normalize-space(ram:ProcessConditionCode) = '']/ram:ReasonCode[normalize-space(.) != '']"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($status15 = $reasonRequiredStatusCodes) or exists($currentReasonCodes)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($status15 = $reasonRequiredStatusCodes) or exists($currentReasonCodes)">
               <xsl:attribute name="id">BR-FR-CDV-15_MDT-113</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-15_MDT-113] : Le statut <xsl:text/>
                  <xsl:value-of select="$status15"/>
                  <xsl:text/> (MDT-105) exige un motif (MDT-113) dans un détail de statut (MDG-37) sans code statut propre. Statuts concernés : <xsl:text/>
                  <xsl:value-of select="string-join($reasonRequiredStatusCodes, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:variable name="sequences"
                    select="ram:SpecifiedDocumentStatus/ram:SequenceNumeric/normalize-space(.)[. != '']"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(count(ram:SpecifiedDocumentStatus) gt 1) or (count($sequences) = count(distinct-values($sequences)))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(count(ram:SpecifiedDocumentStatus) gt 1) or (count($sequences) = count(distinct-values($sequences)))">
               <xsl:attribute name="id">BR-FR-CDV-16_MDT-124-2_unique</xsl:attribute>
               <xsl:attribute name="flag">warning</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-16_MDT-124-2_unique] : Les numéros incrémentaux des détails de statut (MDT-124-2) d'une même facture devraient être distincts. Facture "<xsl:text/>
                  <xsl:value-of select="normalize-space((ram:IssuerAssignedID)[1])"/>
                  <xsl:text/>" (MDT-87), numéro(s) en double : <xsl:text/>
                  <xsl:value-of select="string-join(distinct-values($sequences[index-of($sequences, .)[2]]), ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not($isSentToPPF) or (normalize-space(ram:ProcessConditionCode) = '501' or normalize-space(ram:TypeCode) != '')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not($isSentToPPF) or (normalize-space(ram:ProcessConditionCode) = '501' or normalize-space(ram:TypeCode) != '')">
               <xsl:attribute name="id">BR-FR-CDV-17_MDT-91</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-17_MDT-91] : Le code type de la facture objet du CDV (MDT-91) est obligatoire pour un CDV transmis au PPF, sauf si le statut (MDT-105) est 501 (Irrecevable). Statut actuel : "<xsl:text/>
                  <xsl:value-of select="normalize-space(ram:ProcessConditionCode)"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(normalize-space(ram:ProcessConditionCode) = '212') or (exists(ram:SpecifiedDocumentStatus[normalize-space(ram:ProcessConditionCode) = '']/ram:SpecifiedDocumentCharacteristic[normalize-space(ram:TypeCode) = 'MEN']))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(normalize-space(ram:ProcessConditionCode) = '212') or (exists(ram:SpecifiedDocumentStatus[normalize-space(ram:ProcessConditionCode) = '']/ram:SpecifiedDocumentCharacteristic[normalize-space(ram:TypeCode) = 'MEN']))">
               <xsl:attribute name="id">BR-FR-CDV-19_MDG-43_MDT-207</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-19_MDG-43_MDT-207] : Si le statut (MDT-105) est 212 (Encaissée), il doit exister, dans un bloc statut sans statut propre (MDT-115 absent ou vide), un groupe de données à reporter (MDG-43) dont le code motif de donnée (MDT-207) est "MEN". Code(s) MDT-207 présent(s) dans ces blocs : "<xsl:text/>
                  <xsl:value-of select="string-join(ram:SpecifiedDocumentStatus[normalize-space(ram:ProcessConditionCode) = '']/ram:SpecifiedDocumentCharacteristic/ram:TypeCode/normalize-space(.), ', ')"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:variable name="ackType" select="normalize-space(../ram:TypeCode)"/>
      <xsl:variable name="statusMDT88" select="normalize-space((ram:StatusCode)[1])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(normalize-space(../ram:TypeCode) = ('305', '23')) or ($ackType != '305' or empty(ram:StatusCode) or $statusMDT88 = $cdarTransmissionStatusCodes)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(normalize-space(../ram:TypeCode) = ('305', '23')) or ($ackType != '305' or empty(ram:StatusCode) or $statusMDT88 = $cdarTransmissionStatusCodes)">
               <xsl:attribute name="id">BR-FR-CDV-CL-05_MDT-88_305</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-CL-05_MDT-88_305] : Lorsque le type de CDV (MDT-77) est "305" (phase Transmission), le statut (MDT-88), s'il est présent, doit être l'un des codes suivants : <xsl:text/>
                  <xsl:value-of select="string-join($cdarTransmissionStatusCodes, ', ')"/>
                  <xsl:text/>. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$statusMDT88"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(normalize-space(../ram:TypeCode) = ('305', '23')) or ($ackType != '23' or empty(ram:StatusCode) or $statusMDT88 = $cdarTreatmentStatusCodes)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(normalize-space(../ram:TypeCode) = ('305', '23')) or ($ackType != '23' or empty(ram:StatusCode) or $statusMDT88 = $cdarTreatmentStatusCodes)">
               <xsl:attribute name="id">BR-FR-CDV-CL-05_MDT-88_23</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-CL-05_MDT-88_23] : Lorsque le type de CDV (MDT-77) est "23" (phase Traitement), le statut (MDT-88), s'il est présent, doit être l'un des codes suivants : <xsl:text/>
                  <xsl:value-of select="string-join($cdarTreatmentStatusCodes, ', ')"/>
                  <xsl:text/>. Valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$statusMDT88"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:variable name="status" select="normalize-space((ram:ProcessConditionCode)[1])"/>
      <xsl:variable name="authorizedStatusReasonCodes"
                    select="for $p in $reasonsByStatus[starts-with(., concat($status, '#'))] return substring-after($p, '#')"/>
      <xsl:variable name="allReasonCodes"
                    select="ram:SpecifiedDocumentStatus/ram:ReasonCode/normalize-space(.)[. != '']"/>
      <xsl:variable name="unknownStatusReasonCodes"
                    select="$allReasonCodes[not(. = $statusReasonCodes)]"/>
      <xsl:variable name="knownStatusReasonCodes"
                    select="ram:SpecifiedDocumentStatus[normalize-space(ram:ProcessConditionCode) = '']/ram:ReasonCode/normalize-space(.)[. = $statusReasonCodes]"/>
      <xsl:variable name="reasonOutOfStatus"
                    select="$knownStatusReasonCodes[not(. = $authorizedStatusReasonCodes)]"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($unknownStatusReasonCodes)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty($unknownStatusReasonCodes)">
               <xsl:attribute name="id">BR-FR-CDV-CL-09_MDT-113</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-CL-09_MDT-113] : Code(s) motif de statut (MDT-113) non autorisé(s) : <xsl:text/>
                  <xsl:value-of select="string-join($unknownStatusReasonCodes, ', ')"/>
                  <xsl:text/>. Valeurs acceptées : <xsl:text/>
                  <xsl:value-of select="string-join($statusReasonCodes, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="empty($authorizedStatusReasonCodes) or empty($reasonOutOfStatus)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="empty($authorizedStatusReasonCodes) or empty($reasonOutOfStatus)">
               <xsl:attribute name="id">BR-FR-CDV-CL-09_MDT-105</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-CL-09_MDT-105] : Motif(s) MDT-113 non autorisé(s) pour le statut <xsl:text/>
                  <xsl:value-of select="$status"/>
                  <xsl:text/> (MDT-105) : <xsl:text/>
                  <xsl:value-of select="string-join($reasonOutOfStatus, ', ')"/>
                  <xsl:text/>. Motifs autorisés : <xsl:text/>
                  <xsl:value-of select="string-join($authorizedStatusReasonCodes, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M49"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:TypeCode"
                 priority="1003"
                 mode="M49">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:TypeCode"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="normalize-space(.) = $documentTypeCodes"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="normalize-space(.) = $documentTypeCodes">
               <xsl:attribute name="id">BR-FR-04_MDT-91</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-04_MDT-91] : Le code type de la facture référencée (MDT-91) "<xsl:text/>
                  <xsl:value-of select="normalize-space(.)"/>
                  <xsl:text/>" n'est pas autorisé. Valeurs acceptées : <xsl:text/>
                  <xsl:value-of select="string-join($documentTypeCodes, ', ')"/>
                  <xsl:text/>. Les autres codes de la norme UNTDID 1001 ne doivent pas être utilisés.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M49"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:ProcessConditionCode"
                 priority="1002"
                 mode="M49">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:ProcessConditionCode"/>
      <xsl:variable name="code" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$code = $cdvStatusCode"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="$code = $cdvStatusCode">
               <xsl:attribute name="id">BR-FR-CDV-CL-06_MDT-105</xsl:attribute>
               <xsl:attribute name="flag">warning</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-CL-06_MDT-105] : Le code de statut de facture (MDT-105) "<xsl:text/>
                  <xsl:value-of select="$code"/>
                  <xsl:text/>" ne fait pas partie de la liste des codes autorisés : <xsl:text/>
                  <xsl:value-of select="string-join($cdvStatusCode, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M49"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:IssuerTradeParty/ram:RoleCode"
                 priority="1001"
                 mode="M49">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:IssuerTradeParty/ram:RoleCode"/>
      <xsl:variable name="sellerRole" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$sellerRole = 'SE'"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="$sellerRole = 'SE'">
               <xsl:attribute name="id">BR-FR-CDV-CL-07_MDT-132</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-CL-07_MDT-132] : Le rôle du vendeur de la facture référencée (MDT-132), s'il est présent, doit être "SE" (vendeur). Facture "<xsl:text/>
                  <xsl:value-of select="normalize-space((../../ram:IssuerAssignedID)[1])"/>
                  <xsl:text/>" (MDT-87), valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$sellerRole"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M49"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:RecipientTradeParty/ram:RoleCode"
                 priority="1000"
                 mode="M49">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:RecipientTradeParty/ram:RoleCode"/>
      <xsl:variable name="recipientRole" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$recipientRole = $roleCodesDEST"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="$recipientRole = $roleCodesDEST">
               <xsl:attribute name="id">BR-FR-CDV-CL-08_MDT-158</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-CL-08_MDT-158] : Le rôle du destinataire du document référencé (MDT-158), s'il est présent, doit être l'un des suivants : <xsl:text/>
                  <xsl:value-of select="string-join($roleCodesDEST, ', ')"/>
                  <xsl:text/>. Facture "<xsl:text/>
                  <xsl:value-of select="normalize-space((../../ram:IssuerAssignedID)[1])"/>
                  <xsl:text/>" (MDT-87), destinataire n° <xsl:text/>
                  <xsl:value-of select="count(../preceding-sibling::ram:RecipientTradeParty) + 1"/>
                  <xsl:text/>, valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$recipientRole"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M49"/>
   </xsl:template>
   <xsl:template match="text()" priority="-1" mode="M49"/>
   <xsl:template match="@*|node()" priority="-2" mode="M49">
      <xsl:apply-templates select="*" mode="M49"/>
   </xsl:template>
   <!--PATTERN BR-FR-CDV-STATUTSContrôles des détails de statut (MDG-37) et des données à reporter (MDG-43)-->
   <svrl:text xmlns:svrl="http://purl.oclc.org/dsdl/svrl">Contrôles des détails de statut (MDG-37) et des données à reporter (MDG-43)</svrl:text>
   <!--RULE -->
   <xsl:template match="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus"
                 priority="1005"
                 mode="M50">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus"/>
      <xsl:variable name="status15" select="normalize-space(ram:ProcessConditionCode)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(normalize-space(ram:ProcessConditionCode) != '') or (not($status15 = $reasonRequiredStatusCodes) or normalize-space(ram:ReasonCode) != '')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(normalize-space(ram:ProcessConditionCode) != '') or (not($status15 = $reasonRequiredStatusCodes) or normalize-space(ram:ReasonCode) != '')">
               <xsl:attribute name="id">BR-FR-CDV-15_MDT-115</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-15_MDT-115] : Le détail de statut <xsl:text/>
                  <xsl:value-of select="$status15"/>
                  <xsl:text/> (MDT-115) doit comporter un motif (MDT-113). Statuts concernés : <xsl:text/>
                  <xsl:value-of select="string-join($reasonRequiredStatusCodes, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:variable name="sequence" select="normalize-space((ram:SequenceNumeric)[1])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$sequence != ''"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="$sequence != ''">
               <xsl:attribute name="id">BR-FR-CDV-16_MDT-124-2</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-16_MDT-124-2] : Chaque détail de statut (MDG-37) doit contenir un numéro incrémental (MDT-124-2). Facture "<xsl:text/>
                  <xsl:value-of select="normalize-space((../ram:IssuerAssignedID)[1])"/>
                  <xsl:text/>" (MDT-87), détail de statut n° <xsl:text/>
                  <xsl:value-of select="count(preceding-sibling::ram:SpecifiedDocumentStatus) + 1"/>
                  <xsl:text/>, état actuel : <xsl:text/>
                  <xsl:value-of select="if (empty(ram:SequenceNumeric)) then 'absent' else 'présent mais vide'"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$sequence = '' or matches($sequence, '^[1-9][0-9]{0,2}$')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="$sequence = '' or matches($sequence, '^[1-9][0-9]{0,2}$')">
               <xsl:attribute name="id">BR-FR-CDV-16_MDT-124-2_format</xsl:attribute>
               <xsl:attribute name="flag">warning</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-16_MDT-124-2_format] : Le numéro incrémental du détail de statut (MDT-124-2) doit être un entier positif de 3 chiffres au plus (1 à 999), sans décimale ni zéro initial. Facture "<xsl:text/>
                  <xsl:value-of select="normalize-space((../ram:IssuerAssignedID)[1])"/>
                  <xsl:text/>" (MDT-87), détail de statut n° <xsl:text/>
                  <xsl:value-of select="count(preceding-sibling::ram:SpecifiedDocumentStatus) + 1"/>
                  <xsl:text/>, valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$sequence"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(normalize-space(ram:ProcessConditionCode) = '212') or (exists(ram:SpecifiedDocumentCharacteristic[normalize-space(ram:TypeCode) = 'MEN']))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(normalize-space(ram:ProcessConditionCode) = '212') or (exists(ram:SpecifiedDocumentCharacteristic[normalize-space(ram:TypeCode) = 'MEN']))">
               <xsl:attribute name="id">BR-FR-CDV-19_MDG-43_MDT-207_MDT-115</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-19_MDG-43_MDT-207_MDT-115] : Si le statut d'un bloc statut (MDT-115) est 212 (Encaissée), ce bloc doit contenir un groupe de données à reporter (MDG-43) dont le code motif de donnée (MDT-207) est "MEN". Code(s) MDT-207 présent(s) dans le bloc : "<xsl:text/>
                  <xsl:value-of select="string-join(ram:SpecifiedDocumentCharacteristic/ram:TypeCode/normalize-space(.), ', ')"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:variable name="status" select="normalize-space((ram:ProcessConditionCode)[1])"/>
      <xsl:variable name="authorizedStatusReasonCodes"
                    select="for $p in $reasonsByStatus[starts-with(., concat($status, '#'))] return substring-after($p, '#')"/>
      <xsl:variable name="knownStatusReasonCodes"
                    select="ram:ReasonCode/normalize-space(.)[. = $statusReasonCodes]"/>
      <xsl:variable name="reasonOutOfStatus"
                    select="$knownStatusReasonCodes[not(. = $authorizedStatusReasonCodes)]"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(normalize-space(ram:ProcessConditionCode) != '') or (empty($authorizedStatusReasonCodes) or empty($reasonOutOfStatus))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(normalize-space(ram:ProcessConditionCode) != '') or (empty($authorizedStatusReasonCodes) or empty($reasonOutOfStatus))">
               <xsl:attribute name="id">BR-FR-CDV-CL-09_MDT-115</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-CL-09_MDT-115] : Motif(s) MDT-113 non autorisé(s) pour le statut <xsl:text/>
                  <xsl:value-of select="$status"/>
                  <xsl:text/> (MDT-115) de ce détail de statut : <xsl:text/>
                  <xsl:value-of select="string-join($reasonOutOfStatus, ', ')"/>
                  <xsl:text/>. Motifs autorisés : <xsl:text/>
                  <xsl:value-of select="string-join($authorizedStatusReasonCodes, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M50"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:ProcessConditionCode"
                 priority="1004"
                 mode="M50">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:ProcessConditionCode"/>
      <xsl:variable name="code" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$code = $cdvStatusCode"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="$code = $cdvStatusCode">
               <xsl:attribute name="id">BR-FR-CDV-CL-06_MDT-115</xsl:attribute>
               <xsl:attribute name="flag">warning</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-CL-06_MDT-115] : Le code de statut du détail de statut (MDT-115) "<xsl:text/>
                  <xsl:value-of select="$code"/>
                  <xsl:text/>" ne fait pas partie de la liste des codes autorisés : <xsl:text/>
                  <xsl:value-of select="string-join($cdvStatusCode, ', ')"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M50"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:RequestedActionCode"
                 priority="1003"
                 mode="M50">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:RequestedActionCode"/>
      <xsl:variable name="actionCode" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$actionCode = $requestedActionCodes"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="$actionCode = $requestedActionCodes">
               <xsl:attribute name="id">BR-FR-CDV-CL-10_MDT-121</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-CL-10_MDT-121] : Le code action de facture (MDT-121) doit être l'un des suivants : <xsl:text/>
                  <xsl:value-of select="string-join($requestedActionCodes, ', ')"/>
                  <xsl:text/>. Facture "<xsl:text/>
                  <xsl:value-of select="normalize-space((../../ram:IssuerAssignedID)[1])"/>
                  <xsl:text/>" (MDT-87), valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$actionCode"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M50"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic"
                 priority="1002"
                 mode="M50">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic"/>
      <xsl:variable name="amount" select="normalize-space((ram:ValueAmount)[1])"/>
      <xsl:variable name="currency"
                    select="normalize-space((ram:ValueAmount/@currencyID)[1])"/>
      <xsl:variable name="date"
                    select="normalize-space((ram:ValueDateTime/udt:DateTimeString)[1])"/>
      <xsl:variable name="dateFormat"
                    select="normalize-space((ram:ValueDateTime/udt:DateTimeString/@format)[1])"/>
      <xsl:variable name="rate" select="normalize-space((ram:ValuePercent)[1])"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(normalize-space(ram:TypeCode) = 'MEN') or ($amount != '')"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(normalize-space(ram:TypeCode) = 'MEN') or ($amount != '')">
               <xsl:attribute name="id">BR-FR-CDV-20_MDG-43_MDT-215</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-20_MDG-43_MDT-215] : Le groupe de données à reporter MEN (MDG-43) doit contenir le montant encaissé TTC (MDT-215). Facture "<xsl:text/>
                  <xsl:value-of select="normalize-space((../../ram:IssuerAssignedID)[1])"/>
                  <xsl:text/>" (MDT-87), état actuel : <xsl:text/>
                  <xsl:value-of select="if (empty(ram:ValueAmount)) then 'absent' else 'présent mais vide'"/>
                  <xsl:text/>.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(normalize-space(ram:TypeCode) = 'MEN') or ($amount = '' or $currency = $currencyCodes)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(normalize-space(ram:TypeCode) = 'MEN') or ($amount = '' or $currency = $currencyCodes)">
               <xsl:attribute name="id">BR-FR-CDV-20_MDG-43_MDT-216</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-20_MDG-43_MDT-216] : Le montant encaissé du groupe MEN (MDG-43) doit avoir une devise (MDT-216) présente et conforme à la norme ISO 4217 alpha-3 (ex. : EUR). Facture "<xsl:text/>
                  <xsl:value-of select="normalize-space((../../ram:IssuerAssignedID)[1])"/>
                  <xsl:text/>" (MDT-87), valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$currency"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(normalize-space(ram:TypeCode) = 'MEN') or ($dateFormat = '102' and custom:is-valid-date-format($date))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(normalize-space(ram:TypeCode) = 'MEN') or ($dateFormat = '102' and custom:is-valid-date-format($date))">
               <xsl:attribute name="id">BR-FR-CDV-20_MDG-43_MDT-219</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-20_MDG-43_MDT-219] : Le groupe de données à reporter MEN (MDG-43) doit contenir une date d'encaissement (MDT-219) valide au format 102 (AAAAMMJJ). Facture "<xsl:text/>
                  <xsl:value-of select="normalize-space((../../ram:IssuerAssignedID)[1])"/>
                  <xsl:text/>" (MDT-87), valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$date"/>
                  <xsl:text/>", format : "<xsl:text/>
                  <xsl:value-of select="$dateFormat"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="not(normalize-space(ram:TypeCode) = 'MEN') or (matches($rate, $vatRatePattern) and (if ($rate castable as xs:decimal) then xs:decimal($rate) = $vatRates else false()))"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="not(normalize-space(ram:TypeCode) = 'MEN') or (matches($rate, $vatRatePattern) and (if ($rate castable as xs:decimal) then xs:decimal($rate) = $vatRates else false()))">
               <xsl:attribute name="id">BR-FR-CDV-20_MDG-43_MDT-224</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-20_MDG-43_MDT-224] : Le groupe de données à reporter MEN (MDG-43) doit contenir un taux de TVA (MDT-224) valide, parmi : <xsl:text/>
                  <xsl:value-of select="string-join(for $v in $vatRates return string($v), ', ')"/>
                  <xsl:text/>. Facture "<xsl:text/>
                  <xsl:value-of select="normalize-space((../../ram:IssuerAssignedID)[1])"/>
                  <xsl:text/>" (MDT-87), valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$rate"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="exists(ram:TypeCode)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl" test="exists(ram:TypeCode)">
               <xsl:attribute name="id">BR-FR-CDV-CL-11_MDG-43_MDT-207</xsl:attribute>
               <xsl:attribute name="flag">warning</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-CL-11_MDG-43_MDT-207] : Un groupe de données à reporter (MDG-43) devrait contenir un code motif de donnée (MDT-207), sans quoi la donnée reportée ne peut pas être interprétée. Facture "<xsl:text/>
                  <xsl:value-of select="normalize-space((../../ram:IssuerAssignedID)[1])"/>
                  <xsl:text/>" (MDT-87), groupe n° <xsl:text/>
                  <xsl:value-of select="count(preceding-sibling::ram:SpecifiedDocumentCharacteristic) + 1"/>
                  <xsl:text/> du bloc statut.
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M50"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic/ram:TypeCode"
                 priority="1001"
                 mode="M50">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic/ram:TypeCode"/>
      <xsl:variable name="characteristicCode" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="$characteristicCode = $MDT207Codes"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="$characteristicCode = $MDT207Codes">
               <xsl:attribute name="id">BR-FR-CDV-CL-11_MDT-207</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-CDV-CL-11_MDT-207] : Le code motif de donnée à reporter (MDT-207) doit être l'un des suivants : <xsl:text/>
                  <xsl:value-of select="string-join($MDT207Codes, ', ')"/>
                  <xsl:text/>. Facture "<xsl:text/>
                  <xsl:value-of select="normalize-space((../../../ram:IssuerAssignedID)[1])"/>
                  <xsl:text/>" (MDT-87), valeur actuelle : "<xsl:text/>
                  <xsl:value-of select="$characteristicCode"/>
                  <xsl:text/>".
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M50"/>
   </xsl:template>
   <!--RULE -->
   <xsl:template match="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic/ram:ValueAmount"
                 priority="1000"
                 mode="M50">
      <svrl:fired-rule xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                       context="/rsm:CrossDomainAcknowledgementAndResponse/rsm:AcknowledgementDocument/ram:ReferenceReferencedDocument/ram:SpecifiedDocumentStatus/ram:SpecifiedDocumentCharacteristic/ram:ValueAmount"/>
      <xsl:variable name="amount" select="normalize-space(.)"/>
      <!--ASSERT -->
      <xsl:choose>
         <xsl:when test="custom:is-valid-decimal-19-2($amount)"/>
         <xsl:otherwise>
            <svrl:failed-assert xmlns:svrl="http://purl.oclc.org/dsdl/svrl"
                                test="custom:is-valid-decimal-19-2($amount)">
               <xsl:attribute name="id">BR-FR-DEC-01_MDT-215</xsl:attribute>
               <xsl:attribute name="flag">fatal</xsl:attribute>
               <xsl:attribute name="location">
                  <xsl:apply-templates select="." mode="schematron-select-full-path"/>
               </xsl:attribute>
               <svrl:text>
        [BR-FR-DEC-01_MDT-215] : Le montant (MDT-215) « <xsl:text/>
                  <xsl:value-of select="$amount"/>
                  <xsl:text/> » est invalide. Il doit comporter au plus 2 décimales (séparateur « . ») et au maximum 19 caractères, signe « - » compris et séparateur exclu. Facture "<xsl:text/>
                  <xsl:value-of select="normalize-space((../../../ram:IssuerAssignedID)[1])"/>
                  <xsl:text/>" (MDT-87), code motif de donnée : "<xsl:text/>
                  <xsl:value-of select="normalize-space((../ram:TypeCode)[1])"/>
                  <xsl:text/>" (MDT-207).
      </svrl:text>
            </svrl:failed-assert>
         </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="*" mode="M50"/>
   </xsl:template>
   <xsl:template match="text()" priority="-1" mode="M50"/>
   <xsl:template match="@*|node()" priority="-2" mode="M50">
      <xsl:apply-templates select="*" mode="M50"/>
   </xsl:template>
</xsl:stylesheet>
