<?xml version="1.0" encoding="UTF-8"?>
<schema xmlns="http://purl.oclc.org/dsdl/schematron"
        queryBinding="xslt2"
        schemaVersion="ISO19757-3">

  <title>PPF — Flux 10 e-reporting — V1.9</title>
  
  <!--    
    version FNFE_BETA.1.9.1 sur la base de la version 1.9 AIFE
    Maintenu par Cyrille Sautereau pour le compte du FNFE-MPE.
    
    UNIQUEMENT POUR TESTS ET VALIDATION (NE PAS UTILISER EN PRODUCTION)
-->
  

  <!-- MODIF FNFE_BETA V1.9.1 - variante SANS regroupement : mêmes patterns et même ordre que la V1.9, chaque modification est commentée.
       1. \d remplacé par [0-9] : en XPath 2.0, \d accepte tous les chiffres Unicode (chiffres arabo-indiens, pleine chasse...)
       2. calculs en xs:decimal au lieu de number() (double) : en double, 100.01 - 100.00 = 0,010000000000005116,
          ce qui dépasse une tolérance de 0,01 et rejette à tort
       3. variables globales pour les valeurs répétées (formats, taux de TVA) : une seule définition à maintenir
       4. valeurs en défaut ajoutées dans les messages
       5. G6.20 / G6.25 : comparaison des dates uniquement si elles sont au format AAAAMMJJ
       6. <name/> remplacé par le libellé de la donnée et son numéro TT : le nom de balise seul (Amount, TaxableAmount, CountryId...)
          ne permet pas de savoir de quelle donnée il s'agit, plusieurs données portant le même nom
       7. listes de codes métier dans des variables globales (types de facture, cadres de facturation, catégories de TVA...)
       8. G1.10 : contrôle d'existence des codes devise dans la liste ISO 4217 de la norme EN16931 V1.3.17
       Masquage : un pattern par règle, aucun masquage possible -->

  <!-- AJOUT FNFE_BETA V1.9.1 Règles BR-FR-EREP-XX pour échanges entre PA
        MODIF des règles F10-TRANSMISSION-G8.01, F10-EMETTEUR-G6.22, F10-EMETTEUR-G7.51 pour les exécuter uniquement pour des échanges entre PA et PPF 
  -->


  <!-- MODIF FNFE_BETA V1.9.1 : déclaration du préfixe xs, nécessaire pour xs:decimal et xs:integer -->
  <ns prefix="xs" uri="http://www.w3.org/2001/XMLSchema"/>

  <!-- BR-FR-EREP-00 (Norme XP Z12-012 Annexe A, feuille "BR-France CTC") : flux 10 destiné au PPF si TT-1 commence par "PAPPF_", sinon flux entre Solution Compatible et Plateforme Agréée -->
  <let name="isPPF" value="starts-with(normalize-space((/Report/ReportDocument/Id)[1]), 'PAPPF_')"/>

  <!-- MODIF FNFE_BETA V1.9.1 : variables globales pour les formats et listes répétés dans plusieurs patterns ([0-9] au lieu de \d) -->
  <!-- G1.09 : date AAAAMMJJ (17 patterns) -->
  <let name="reDate" value="'^[0-9]{8}$'"/>
  <!-- G1.14 : montant à 2 décimales (11 patterns + G1.53) -->
  <let name="reMontant2" value="'^-?[0-9]+(\.[0-9]{1,2})?$'"/>
  <!-- G7.07 : montant encaissé à 6 décimales (2 patterns) -->
  <let name="reMontant6" value="'^-?[0-9]+(\.[0-9]{1,6})?$'"/>
  <!-- G1.16 : prix à 6 décimales sans signe (3 patterns + G1.55) -->
  <let name="rePrix6" value="'^[0-9]+(\.[0-9]{1,6})?$'"/>
  <!-- G1.104 / G1.05 : caractères autorisés dans les identifiants (5 patterns) -->
  <let name="reIdentifiant" value="'^[a-zA-Z0-9 \-\+_/]+$'"/>
  <!-- G1.24 : taux de TVA autorisés, littéraux xs:decimal (5 patterns) -->
  <let name="tauxTVA" value="(0, 0.9, 1.05, 1.75, 2.1, 5.5, 7, 8.5, 9.2, 9.6, 10, 13, 19.6, 20, 20.6)"/>

  <!-- MODIF FNFE_BETA V1.9.1 : listes de codes métier dans des variables globales (une seule définition, utilisée dans les tests et, si besoin, dans les messages) -->
  <!-- G1.01 : types de facture acceptés par le PPF (TT-21) - A NOTER que 262 n'est pas accepté dans un flux 10 ou 1 (bien que possible dans les flux 2, 8 et 9 -->
  <let name="typesFacture" value="('261','380','381','384','386','389','393','396','471','472','473','500','501','502','503')"/>
  <!-- G6.21 / G1.32 : types d'avoir. A NOTER 262 non accepté -->
  <let name="typesAvoir" value="('261','381','396','502','503')"/>
  <!-- G1.32 : types de facture rectificative -->
  <let name="typesRectificative" value="('384','471','472','473')"/>
  <!-- G1.60 : types de facture d'acompte -->
  <let name="typesAcompte" value="('386','500','503')"/>
  <!-- G1.02 : cadres de facturation (TT-28). A NOTER : les cadres de facturation 8 et 9 n'ont pas d'objet en flux 10 ou 1 -->
  <let name="cadresFacturation" value="('B1','S1','M1','B2','S2','M2','B4','S4','M4','S5','S6','B7','S7')"/>
  <!-- G2.31 : catégories de TVA, extrait de UNTDID 5305 (TT-46, TT-49, TT-56). A NOTER : pas les codes M, L, B -->
  <let name="categoriesTVA" value="('S','E','AE','K','G','O','Z')"/>
  <!-- P1.11 : codes d'exigibilité de la TVA, UNTDID 2475 et UNTDID 2005 (TT-24, TT-80). A NOTER : les codes utilisés en UBL ou en CII (suivant la source) -->
  <let name="codesExigibilite" value="('5','29','72','3','35','432')"/>
  <!-- G2.19 : types d'identifiant du vendeur et de l'acheteur (TT-33-1, TT-37) -->
  <let name="typesIdentifiantPartie" value="('0002','0223','0227','0228','0229')"/>
  <!-- G1.10 : codes devise ISO 4217 alpha-3 (EN16931 V1.3.17 :  même liste que BR-CL-03, BR-CL-04 et BR-CL-05 des Schematron EN16931 -->
  <let name="currencyCodes" value="('AED', 'AFN', 'ALL', 'AMD', 'AOA', 'ARS', 'AUD', 'AWG', 'AZN', 'BAM', 'BBD', 'BDT', 'BHD', 'BIF', 'BMD', 'BND','BOB', 'BOV', 'BRL', 'BSD', 'BTN', 'BWP', 'BYN', 'BZD', 'CAD', 'CDF', 'CHE', 'CHF', 'CHW', 'CLF', 'CLP', 'CNH', 'CNY', 'COP', 'COU', 'CRC', 'CUP','CVE', 'CZK', 'DJF', 'DKK', 'DOP', 'DZD', 'EGP', 'ERN', 'ETB', 'EUR', 'FJD', 'FKP', 'GBP', 'GEL', 'GHS', 'GIP', 'GMD', 'GNF', 'GTQ', 'GYD', 'HKD','HNL', 'HTG', 'HUF', 'IDR', 'ILS', 'INR', 'IQD', 'IRR', 'ISK', 'JMD', 'JOD', 'JPY', 'KES', 'KGS', 'KHR', 'KMF', 'KPW', 'KRW', 'KWD', 'KYD', 'KZT', 'LAK','LBP', 'LKR', 'LRD', 'LSL', 'LYD', 'MAD', 'MDL', 'MGA', 'MKD', 'MMK', 'MNT', 'MOP', 'MRU', 'MUR', 'MVR', 'MWK', 'MXN', 'MXV', 'MYR', 'MZN', 'NAD','NGN', 'NIO', 'NOK', 'NPR', 'NZD', 'OMR', 'PAB', 'PEN', 'PGK', 'PHP', 'PKR', 'PLN', 'PYG', 'QAR', 'RON', 'RSD', 'RUB', 'RWF', 'SAR', 'SBD', 'SCR','SDG', 'SEK', 'SGD', 'SHP', 'SLE', 'SOS', 'SRD', 'SSP', 'STN', 'SVC', 'SYP', 'SZL', 'THB', 'TJS', 'TMT', 'TND', 'TOP', 'TRY', 'TTD', 'TWD', 'TZS', 'UAH','UGX', 'USD', 'USN', 'UYI', 'UYU', 'UYW', 'UZS', 'VES', 'VED', 'VND', 'VUV', 'WST', 'XAF', 'XAG', 'XAU', 'XBA', 'XBB', 'XBC', 'XBD', 'XCD', 'XCG','XDR', 'XOF', 'XPD', 'XPF', 'XPT', 'XSU', 'XTS', 'XUA', 'XXX', 'YER', 'ZAR', 'ZMW', 'ZWG')"/>


  <!-- E-reporting entre Solution Compatible (SC) et Plateforme Agréée (PA) : règles BR-FR-EREP-01 à 04 (Norme XP Z12-012 Annexe A, feuille "BR-France CTC").
       Flux PPF (TT-1 commence par "PAPPF_") : TT-4, TT-7, TT-8 et TT-10 contrôlés par G8.01, G6.22 et G7.51 -->
  <pattern id="F10-EREP">

    <!-- BR-FR-EREP-01 : type de transmission (TT-4), flux SC / PA uniquement -->
    <rule context="/Report/ReportDocument/TypeCode[not($isPPF)]">
      <assert id="BR-FR-EREP-01" test="normalize-space(.) = ('IN', 'RE', 'CO', 'MO')" flag="fatal"
        >[BR-FR-EREP-01] Pour un flux entre Solution Compatible et Plateforme Agréée (TT-1 ne commençant pas par "PAPPF_"), le type de transmission (TT-4) doit être IN, RE, CO ou MO. TT-4 : '<value-of select="."/>'. | Source : Norme XP Z12-012 Annexe A, feuille "BR-France CTC", BR-FR-EREP-01</assert>
    </rule>

    <!-- BR-FR-EREP-02 : type de la transmission précédente (TT-6), flux PPF et SC / PA (pas de règle PPF équivalente) -->
    <rule context="/Report/ReportDocument/References/ReportId">
      <assert id="BR-FR-EREP-02" test="if ($isPPF) then normalize-space(@schemeId) = 'IN' else normalize-space(@schemeId) = ('IN', 'CO', 'MO')" flag="fatal"
        >[BR-FR-EREP-02] Le type de la transmission précédente (TT-6) doit être IN pour un flux destiné au PPF (TT-1 commençant par "PAPPF_"), ou IN, CO ou MO pour un flux entre Solution Compatible et Plateforme Agréée. TT-6 : '<value-of select="@schemeId"/>'. | Source : Norme XP Z12-012 Annexe A, feuille "BR-France CTC", BR-FR-EREP-02</assert>
    </rule>

    <!-- BR-FR-EREP-03 : identifiant de l'émetteur (TT-7 / TT-8), flux SC / PA uniquement -->
    <rule context="/Report/ReportDocument/Sender/Id[not($isPPF)]">
      <assert id="BR-FR-EREP-03" test="normalize-space(@schemeId) = '0002' and matches(normalize-space(.), '^[0-9]{9}$')" flag="fatal"
        >[BR-FR-EREP-03] Pour un flux entre Solution Compatible et Plateforme Agréée (TT-1 ne commençant pas par "PAPPF_"), l'identifiant de l'émetteur (TT-8) doit être un SIREN de 9 chiffres avec le type d'identifiant (TT-7) 0002. TT-7 : '<value-of select="@schemeId"/>', TT-8 : '<value-of select="."/>'. | Source : Norme XP Z12-012 Annexe A, feuille "BR-France CTC", BR-FR-EREP-03</assert>
    </rule>

    <!-- BR-FR-EREP-04 : code rôle de l'émetteur (TT-10) selon TT-7, flux SC / PA uniquement -->
    <rule context="/Report/ReportDocument/Sender/RoleCode[not($isPPF)]">
      <let name="schemeId" value="normalize-space((../Id/@schemeId)[1])"/>
      <assert id="BR-FR-EREP-04" test="if ($schemeId = '0238') then normalize-space(.) = 'WK' else normalize-space(.) = ('BY', 'DL', 'SE', 'AB', 'SR', 'WK', 'PE', 'PR', 'II', 'IV')" flag="fatal"
        >[BR-FR-EREP-04] Le code rôle de l'émetteur (TT-10) doit être WK si le type d'identifiant de l'émetteur (TT-7) est 0238, sinon BY, DL, SE, AB, SR, WK, PE, PR, II ou IV (extrait de UNCL 3035). TT-7 : '<value-of select="$schemeId"/>', TT-10 : '<value-of select="."/>'. | Source : Norme XP Z12-012 Annexe A, feuille "BR-France CTC", BR-FR-EREP-04</assert>
    </rule>

  </pattern>


  <!-- MODIF FNFE_BETA V1.9.1 : regex dans la variable globale $reIdentifiant ; valeur en défaut dans les messages -->
  <pattern id="F10-TRANSMISSION-G1.104">
    <rule context="/Report/ReportDocument/Id">
      <let name="v" value="string(.)"/>
      <assert test="string-length($v) &lt;= 50" flag="fatal"
        >[G1.104] L'identifiant de transmission ne peut pas dépasser 50 caractères. TT-1 : '<value-of select="$v"/>' (<value-of select="string-length($v)"/> caractères). | Source : Annexe 7 V1.9 G1.104</assert>
      <assert test="not(starts-with($v, ' ') or ends-with($v, ' '))" flag="fatal"
        >[G1.104] L'identifiant de transmission ne peut pas commencer ni terminer par un espace. TT-1 : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.104</assert>
      <assert test="not(contains($v, '  '))" flag="fatal"
        >[G1.104] L'identifiant de transmission ne peut pas contenir d'espaces consécutifs. TT-1 : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.104</assert>
      <assert test="matches($v, $reIdentifiant)" flag="fatal"
        >[G1.104] L'identifiant de transmission contient des caractères non autorisés. TT-1 : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.104</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
  <pattern id="F10-TRANSMISSION-G7.53">
    <rule context="/Report/ReportDocument/IssueDateTime/DateTimeString">
      <assert test="matches(., '^[0-9]{14}$')" flag="fatal"
        >[G7.53] La date-heure de transmission doit être au format AAAAMMJJHHMMSS. TT-3 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G7.53</assert>
      <assert test="not(matches(., '^[0-9]{14}$')) or
                    (xs:integer(substring(., 1, 4)) &gt;= 2000 and
                     xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal"
        >[G1.36] L'année de la date-heure de transmission doit être comprise entre 2000 et 2099. TT-3 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>
  </pattern>

<!-- Modification pour tenir compte de la variable isPPF
  <pattern id="F10-TRANSMISSION-G8.01">
    <rule context="/Report/ReportDocument/TypeCode">
      <assert test=". = ('IN', 'RE')" flag="fatal"
        >[G8.01] Le type de transmission doit être IN (initiale) ou RE (rectificative). | Source : Annexe 7 V1.9 G8.01</assert>
    </rule>
  </pattern>
-->


  <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
  <pattern id="F10-TRANSMISSION-G8.01">
    <rule context="/Report/ReportDocument/TypeCode">
      <assert test="not($isPPF) or . = ('IN', 'RE')" flag="fatal"
        >[G8.01] Le type de transmission doit être IN (initiale) ou RE (rectificative). TT-4 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G8.01</assert>
    </rule>
  </pattern>

  <pattern id="F10-TRANSMISSION-G6.29">
    <rule context="/Report/ReportDocument">
      <assert test="count((/Report/TransactionsReport, /Report/PaymentsReport)) = 1" flag="fatal"
        >[G6.29] La transmission doit contenir exactement un rapport : soit un rapport de transactions (TB-2), soit un rapport de paiements (TB-3), mais pas les deux. | Source : Annexe 7 V1.9 G6.29</assert>
    </rule>
  </pattern>

  <!-- Modification pour tenir compte de la variable isPPF
  <pattern id="F10-EMETTEUR-G6.22">
    <rule context="/Report/ReportDocument/Sender/Id">
      <assert test="@schemeId = '0238'" flag="fatal"
        >[G6.22] Le type d'identifiant de l'émetteur doit être 0238 (plateforme agréée). | Source : Annexe 7 V1.9 G6.22</assert>
      <assert test="string-length(.) = 4" flag="fatal"
        >[G6.22] Le matricule de la plateforme émettrice doit comporter exactement 4 caractères. | Source : Annexe 7 V1.9 G6.22</assert>
    </rule>
  </pattern>
  -->

  <!-- MODIF FNFE_BETA V1.9.1 : valeurs en défaut dans les messages -->
  <pattern id="F10-EMETTEUR-G6.22">
    <rule context="/Report/ReportDocument/Sender/Id">
      <assert test="not($isPPF) or @schemeId = '0238'" flag="fatal"
        >[G6.22] Le type d'identifiant de l'émetteur doit être 0238 (plateforme agréée). TT-7 : '<value-of select="@schemeId"/>'. | Source : Annexe 7 V1.9 G6.22</assert>
      <assert test="not($isPPF) or string-length(.) = 4" flag="fatal"
        >[G6.22] Le matricule de la plateforme émettrice doit comporter exactement 4 caractères. TT-8 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G6.22</assert>
    </rule>
  </pattern>


  <!-- Modification pour tenir compte de la variable isPPF
  <pattern id="F10-EMETTEUR-G7.51">
    <rule context="/Report/ReportDocument/Sender/RoleCode">
      <assert test=". = 'WK'" flag="fatal"
        >[G7.51] Le code rôle de l'émetteur doit être WK (plateforme agréée). | Source : Annexe 7 V1.9 G7.51</assert>
    </rule>
  </pattern>
  -->


  <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
  <pattern id="F10-EMETTEUR-G7.51">
    <rule context="/Report/ReportDocument/Sender/RoleCode">
      <assert test="not($isPPF) or . = 'WK'" flag="fatal"
        >[G7.51] Le code rôle de l'émetteur doit être WK (plateforme agréée). TT-10 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G7.51</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (SIREN en chiffres ASCII uniquement) ; valeurs en défaut dans les messages -->
  <pattern id="F10-DECLARANT-G6.26">
    <rule context="/Report/ReportDocument/Issuer/Id">
      <assert test="@schemeId = '0002'" flag="fatal"
        >[G6.26] Le type d'identifiant du déclarant doit être 0002 (SIREN). TT-12 : '<value-of select="@schemeId"/>'. | Source : Annexe 7 V1.9 G6.26</assert>
      <assert test="matches(., '^[0-9]{9}$')" flag="fatal"
        >[G6.26] Le SIREN du déclarant doit comporter exactement 9 caractères numériques. TT-13 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G6.26</assert>
    </rule>
  </pattern>


  <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
  <pattern id="F10-DECLARANT-G7.52">
    <rule context="/Report/ReportDocument/Issuer/RoleCode">
      <assert test=". = ('BY', 'SE')" flag="fatal"
        >[G7.52] Le code rôle du déclarant doit être BY (acheteur) ou SE (vendeur). TT-15 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G7.52</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans les messages -->
  <pattern id="F10-PERIODE-TX-G1.09a">
    <rule context="/Report/TransactionsReport/ReportPeriod/StartDate">
      <assert test="matches(., $reDate)" flag="fatal"
        >[G1.09] La date de début de période de transmission (TT-17) doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert test="not(matches(., $reDate)) or
                    (xs:integer(substring(., 1, 4)) &gt;= 2000 and
                     xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal"
        >[G1.36] L'année de la date de début de période de transmission (TT-17) doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans les messages -->
  <pattern id="F10-PERIODE-TX-G1.09b">
    <rule context="/Report/TransactionsReport/ReportPeriod/EndDate">
      <assert test="matches(., $reDate)" flag="fatal"
        >[G1.09] La date de fin de période de transmission (TT-18) doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert test="not(matches(., $reDate)) or
                    (xs:integer(substring(., 1, 4)) &gt;= 2000 and
                     xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal"
        >[G1.36] L'année de la date de fin de période de transmission (TT-18) doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : comparaison uniquement si les deux dates sont au format AAAAMMJJ (sinon G1.09 signale déjà l'erreur,
       et la comparaison de chaînes n'aurait pas de sens) ; dates en défaut dans le message -->
  <pattern id="F10-PERIODE-TX-G6.25">
    <rule context="/Report/TransactionsReport/ReportPeriod[matches(StartDate, $reDate) and matches(EndDate, $reDate)]">
      <assert test="EndDate &gt; StartDate" flag="fatal"
        >[G6.25] La date de fin de période de transmission ne peut pas être antérieure ou égale à la date de début. Début : '<value-of select="StartDate"/>', fin : '<value-of select="EndDate"/>'. | Source : Annexe 7 V1.9 G6.25</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : liste dans la variable globale $typesFacture ; valeur en défaut dans le message -->
  <pattern id="F10-FACTURE-G1.01">
    <rule context="/Report/TransactionsReport/Invoice/TypeCode">
      <assert test=". = $typesFacture" flag="fatal"
        >[G1.01] Le type de facture n'est pas autorisé par le PPF. TT-21 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.01</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : liste dans la variable globale $cadresFacturation ; valeur en défaut dans le message -->
  <pattern id="F10-FACTURE-G1.02">
    <rule context="/Report/TransactionsReport/Invoice/BusinessProcess/ID">
      <assert test=". = $cadresFacturation" flag="fatal"
        >[G1.02] Le cadre de facturation n'est pas autorisé. TT-28 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.02</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : types d'acompte dans la variable globale $typesAcompte ; valeurs en défaut dans le message -->
  <pattern id="F10-FACTURE-G1.60">
    <rule context="/Report/TransactionsReport/Invoice">
      <assert test="not(BusinessProcess/ID = ('B4','S4','M4') and
                        TypeCode = $typesAcompte)" flag="fatal"
        >[G1.60] Le type de facture est incompatible avec le cadre de facturation (acomptes interdits avec B4/S4/M4). TT-19 : '<value-of select="ID"/>', TT-21 : '<value-of select="TypeCode"/>', TT-28 : '<value-of select="BusinessProcess/ID"/>'. | Source : Annexe 7 V1.9 G1.60</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
  <pattern id="F10-FACTURE-S1.12">
    <rule context="/Report/TransactionsReport/Invoice/BusinessProcess/TypeID">
      <assert test=". = 'urn.cpro.gouv.fr:1p0:ereporting'" flag="fatal"
        >[S1.12] L'identifiant de profil doit être urn.cpro.gouv.fr:1p0:ereporting. TT-29 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 S1.12</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : regex dans la variable globale $reIdentifiant (partagée avec G1.104) ; valeur en défaut dans les messages -->
  <pattern id="F10-FACTURE-G1.05a">
    <rule context="/Report/TransactionsReport/Invoice/ID">
      <let name="v" value="string(.)"/>
      <assert test="string-length($v) &lt;= 35" flag="fatal"
        >[G1.05] L'identifiant de facture ne peut pas dépasser 35 caractères. Valeur : '<value-of select="$v"/>' (<value-of select="string-length($v)"/> caractères). | Source : Annexe 7 V1.9 G1.05</assert>
      <assert test="not(starts-with($v, ' ') or ends-with($v, ' '))" flag="fatal"
        >[G1.05] L'identifiant de facture ne peut pas commencer ni terminer par un espace. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
      <assert test="not(contains($v, '  '))" flag="fatal"
        >[G1.05] L'identifiant de facture ne peut pas contenir d'espaces consécutifs. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
      <assert test="matches($v, $reIdentifiant)" flag="fatal"
        >[G1.05] L'identifiant de facture contient des caractères non autorisés. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
  <pattern id="F10-FACTURE-G1.09a">
    <rule context="/Report/TransactionsReport/Invoice/IssueDate">
      <assert test="matches(., $reDate)" flag="fatal"
        >[G1.09] La date d'émission de la facture doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert test="not(matches(., $reDate)) or
                    (xs:integer(substring(., 1, 4)) &gt;= 2000 and
                     xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal"
        >[G1.36] L'année de la date d'émission de la facture doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
  <pattern id="F10-FACTURE-G1.09b">
    <rule context="/Report/TransactionsReport/Invoice/DueDate">
      <assert test="matches(., $reDate)" flag="fatal"
        >[G1.09] La date d'échéance de la facture doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert test="not(matches(., $reDate)) or
                    (xs:integer(substring(., 1, 4)) &gt;= 2000 and
                     xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal"
        >[G1.36] L'année de la date d'échéance de la facture doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : liste dans la variable globale $codesExigibilite (factures et transactions) ; valeur en défaut dans le message -->
  <pattern id="F10-FACTURE-P1.11">
    <rule context="/Report/TransactionsReport/Invoice/TaxDueDateTypeCode">
      <assert test=". = $codesExigibilite" flag="fatal"
        >[P1.11] Le code d'exigibilité de la TVA doit appartenir à UNTDID 2475 (5, 29, 72) ou UNTDID 2005 (3, 35, 432). TT-24 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 P1.11</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : types d'avoir dans la variable globale $typesAvoir (aussi utilisée par G1.32), liste du message générée depuis la variable ; valeurs en défaut dans le message -->
  <pattern id="F10-FACTURE-G6.21">
    <rule context="/Report/TransactionsReport/Invoice">
      <assert test="not(TaxSubTotal/TaxCategory/TaxExemptionReasonCode = 'VATEX-FR-CNWVAT')
                    or TypeCode = $typesAvoir" flag="fatal"
        >[G6.21] Le code VATEX-FR-CNWVAT est réservé aux avoirs (types <value-of select="string-join($typesAvoir, ', ')"/>). TT-19 : '<value-of select="ID"/>', TT-21 : '<value-of select="TypeCode"/>'. | Source : Annexe 7 v1.9 G6.21</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : types de facture rectificative dans la variable globale $typesRectificative ; valeurs en défaut dans le message -->
  <pattern id="F10-FACTURE-G1.32a">
    <rule context="/Report/TransactionsReport/Invoice[TypeCode = $typesRectificative]">
      <assert test="count(ReferencedDocument) = 1 and ReferencedDocument/IssueDate" flag="fatal"
        >[G1.32] Une facture rectificative doit comporter une et une seule référence de facture antérieure avec sa date. TT-19 : '<value-of select="ID"/>', TT-21 : '<value-of select="TypeCode"/>', nombre de références : <value-of select="count(ReferencedDocument)"/>. | Source : Annexe 7 V1.9 G1.32</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : types d'avoir dans la variable globale $typesAvoir ; valeurs en défaut dans le message -->
  <pattern id="F10-FACTURE-G1.32b">
    <rule context="/Report/TransactionsReport/Invoice[TypeCode = $typesAvoir]">
      <assert test="(count(ReferencedDocument) &gt;= 1 and ReferencedDocument/IssueDate)
                    or (exists(Line) and
                        (every $l in Line satisfies
                           (exists($l/ReferencedDocument/ID) and
                           exists($l/ReferencedDocument/IssueDate))))" flag="fatal"
        >[G1.32] Un avoir doit comporter au moins une référence de facture antérieure avec sa date, en entête ou sur chaque ligne. TT-19 : '<value-of select="ID"/>', TT-21 : '<value-of select="TypeCode"/>'. | Source : Annexe 7 V1.9 G1.32</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : identifiant de la facture dans le message -->
  <pattern id="F10-FACTURE-G6.28">
    <rule context="/Report/TransactionsReport/Invoice">
      <assert test="Buyer/CompanyId" flag="fatal"
        >[G6.28] L'identifiant de l'acheteur est obligatoire pour une transmission B2B international. TT-19 : '<value-of select="ID"/>'. | Source : Annexe 7 V1.9 G6.28</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
  <pattern id="F10-FACTURE-G1.09c">
    <rule context="/Report/TransactionsReport/Invoice/ReferencedDocument/IssueDate">
      <assert test="matches(., $reDate)" flag="fatal"
        >[G1.09] La date de la facture antérieure doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert test="not(matches(., $reDate)) or
                    (xs:integer(substring(., 1, 4)) &gt;= 2000 and
                     xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal"
        >[G1.36] L'année de la date de la facture antérieure doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : regex dans la variable globale $reIdentifiant (partagée avec G1.104) ; valeur en défaut dans les messages -->
  <pattern id="F10-FACTURE-G1.05b">
    <rule context="/Report/TransactionsReport/Invoice/ReferencedDocument/ID">
      <let name="v" value="string(.)"/>
      <assert test="string-length($v) &lt;= 35" flag="fatal"
        >[G1.05] L'identifiant de la facture antérieure ne peut pas dépasser 35 caractères. Valeur : '<value-of select="$v"/>' (<value-of select="string-length($v)"/> caractères). | Source : Annexe 7 V1.9 G1.05</assert>
      <assert test="not(starts-with($v, ' ') or ends-with($v, ' '))" flag="fatal"
        >[G1.05] L'identifiant de la facture antérieure ne peut pas commencer ni terminer par un espace. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
      <assert test="not(contains($v, '  '))" flag="fatal"
        >[G1.05] L'identifiant de la facture antérieure ne peut pas contenir d'espaces consécutifs. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
      <assert test="matches($v, $reIdentifiant)" flag="fatal"
        >[G1.05] L'identifiant de la facture antérieure contient des caractères non autorisés. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : liste dans la variable globale $typesIdentifiantPartie (vendeur et acheteur) ; valeur en défaut dans le message -->
  <pattern id="F10-VENDEUR-G2.19a">
    <rule context="/Report/TransactionsReport/Invoice/Seller/CompanyId">
      <assert test="@schemeId = $typesIdentifiantPartie" flag="fatal"
        >[G2.19] Le type d'identifiant du vendeur doit être 0002, 0223, 0227, 0228 ou 0229. Type : '<value-of select="@schemeId"/>'. | Source : Annexe 7 V1.9 G2.19</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (SIREN en chiffres ASCII uniquement) ; valeur en défaut dans le message -->
  <pattern id="F10-VENDEUR-G2.19b">
    <rule context="/Report/TransactionsReport/Invoice/Seller/CompanyId[@schemeId = '0002']">
      <assert test="matches(., '^[0-9]{9}$')" flag="fatal"
        >[G2.19] L'identifiant vendeur de type 0002 (SIREN) doit comporter exactement 9 chiffres. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G2.19</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
  <pattern id="F10-VENDEUR-G2.19c">
    <rule context="/Report/TransactionsReport/Invoice/Seller/CompanyId[@schemeId = '0223']">
      <assert test="string-length(.) &lt;= 18" flag="fatal"
        >[G2.19] L'identifiant vendeur de type 0223 (UE_HORS_FRANCE) ne peut pas dépasser 18 caractères. Valeur : '<value-of select="."/>' (<value-of select="string-length(.)"/> caractères). | Source : Annexe 7 V1.9 G2.19</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
  <pattern id="F10-VENDEUR-G2.19d">
    <rule context="/Report/TransactionsReport/Invoice/Seller/CompanyId[@schemeId = '0227']">
      <assert test="string-length(.) &lt;= 18" flag="fatal"
        >[G2.19] L'identifiant vendeur de type 0227 (HORS_UE) ne peut pas dépasser 18 caractères. Valeur : '<value-of select="."/>' (<value-of select="string-length(.)"/> caractères). | Source : Annexe 7 V1.9 G2.19</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
  <pattern id="F10-VENDEUR-G2.19e">
    <rule context="/Report/TransactionsReport/Invoice/Seller/CompanyId[@schemeId = '0228']">
      <assert test="string-length(.) = (9, 10)" flag="fatal"
        >[G2.19] L'identifiant vendeur de type 0228 (RIDET) doit comporter 9 ou 10 caractères. Valeur : '<value-of select="."/>' (<value-of select="string-length(.)"/> caractères). | Source : Annexe 7 v1.9 G2.19</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
  <pattern id="F10-VENDEUR-G2.19f">
    <rule context="/Report/TransactionsReport/Invoice/Seller/CompanyId[@schemeId = '0229']">
      <assert test="string-length(.) = 9" flag="fatal"
        >[G2.19] L'identifiant vendeur de type 0229 (TAHITI) doit comporter exactement 9 caractères. Valeur : '<value-of select="."/>' (<value-of select="string-length(.)"/> caractères). | Source : Annexe 7 v1.9 G2.19</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : valeurs en défaut dans le message -->
  <pattern id="F10-VENDEUR-G2.33a">
    <rule context="/Report/TransactionsReport/Invoice/Seller[CompanyId/@schemeId = ('0002','0223')]">
      <assert test="TaxRegistrationId" flag="fatal"
        >[G2.33] L'identifiant TVA du vendeur est obligatoire quand le type d'identifiant est 0002 ou 0223. Identifiant : '<value-of select="CompanyId"/>', type : '<value-of select="CompanyId/@schemeId"/>'. | Source : Annexe 7 V1.9 G2.33</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
  <pattern id="F10-VENDEUR-G2.33b">
    <rule context="/Report/TransactionsReport/Invoice/Seller/TaxRegistrationId">
      <assert test="@qualifyingId = 'VAT'" flag="fatal"
        >[G2.33] Le qualifiant de l'identifiant TVA du vendeur doit être VAT. Qualifiant : '<value-of select="@qualifyingId"/>'. | Source : Annexe 7 V1.9 G2.33</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : identifiant de la facture dans le message -->
  <pattern id="F10-VENDEUR-G1.102">
    <rule context="/Report/TransactionsReport/Invoice[TaxSubTotal/TaxCategory/Code = 'E']">
      <assert test="Seller/TaxRegistrationId or
                    SellerTaxRepresentative/TaxRegistrationId" flag="fatal"
        >[G1.102] L'identifiant TVA du vendeur ou du représentant fiscal est obligatoire quand un code de catégorie TVA "E" est présent. TT-19 : '<value-of select="ID"/>'. | Source : Annexe 7 V1.9 G1.102</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans le message -->
  <pattern id="F10-VENDEUR-G2.01">
    <rule context="/Report/TransactionsReport/Invoice/Seller/PostalAddress/CountryId">
      <assert test="matches(., '^[A-Z]{2}$')" flag="fatal"
        >[G2.01] Le code pays du vendeur (TT-35) doit être au format ISO 3166 alpha-2 (existence dans le référentiel non contrôlée). Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G2.01</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : liste dans la variable globale $typesIdentifiantPartie (vendeur et acheteur) ; valeur en défaut dans le message -->
  <pattern id="F10-ACHETEUR-G2.19a">
    <rule context="/Report/TransactionsReport/Invoice/Buyer/CompanyId">
      <assert test="@schemeId = $typesIdentifiantPartie" flag="fatal"
        >[G2.19] Le type d'identifiant de l'acheteur doit être 0002, 0223, 0227, 0228 ou 0229. Type : '<value-of select="@schemeId"/>'. | Source : Annexe 7 V1.9 G2.19</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (SIREN en chiffres ASCII uniquement) ; valeur en défaut dans le message -->
  <pattern id="F10-ACHETEUR-G2.19b">
    <rule context="/Report/TransactionsReport/Invoice/Buyer/CompanyId[@schemeId = '0002']">
      <assert test="matches(., '^[0-9]{9}$')" flag="fatal"
        >[G2.19] L'identifiant acheteur de type 0002 (SIREN) doit comporter exactement 9 chiffres. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G2.19</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
  <pattern id="F10-ACHETEUR-G2.19c">
    <rule context="/Report/TransactionsReport/Invoice/Buyer/CompanyId[@schemeId = '0223']">
      <assert test="string-length(.) &lt;= 18" flag="fatal"
        >[G2.19] L'identifiant acheteur de type 0223 (UE_HORS_FRANCE) ne peut pas dépasser 18 caractères. Valeur : '<value-of select="."/>' (<value-of select="string-length(.)"/> caractères). | Source : Annexe 7 V1.9 G2.19</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
  <pattern id="F10-ACHETEUR-G2.19d">
    <rule context="/Report/TransactionsReport/Invoice/Buyer/CompanyId[@schemeId = '0227']">
      <assert test="string-length(.) &lt;= 18" flag="fatal"
        >[G2.19] L'identifiant acheteur de type 0227 (HORS_UE) ne peut pas dépasser 18 caractères. Valeur : '<value-of select="."/>' (<value-of select="string-length(.)"/> caractères). | Source : Annexe 7 V1.9 G2.19</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
  <pattern id="F10-ACHETEUR-G2.19e">
    <rule context="/Report/TransactionsReport/Invoice/Buyer/CompanyId[@schemeId = '0228']">
      <assert test="string-length(.) = (9, 10)" flag="fatal"
        >[G2.19] L'identifiant acheteur de type 0228 (RIDET) doit comporter 9 ou 10 caractères. Valeur : '<value-of select="."/>' (<value-of select="string-length(.)"/> caractères). | Source : Annexe 7 v1.9 G2.19</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
  <pattern id="F10-ACHETEUR-G2.19f">
    <rule context="/Report/TransactionsReport/Invoice/Buyer/CompanyId[@schemeId = '0229']">
      <assert test="string-length(.) = 9" flag="fatal"
        >[G2.19] L'identifiant acheteur de type 0229 (TAHITI) doit comporter exactement 9 caractères. Valeur : '<value-of select="."/>' (<value-of select="string-length(.)"/> caractères). | Source : Annexe 7 v1.9 G2.19</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : valeurs en défaut dans le message -->
  <pattern id="F10-ACHETEUR-G2.33a">
    <rule context="/Report/TransactionsReport/Invoice/Buyer[CompanyId/@schemeId = ('0002','0223')]">
      <assert test="TaxRegistrationId" flag="fatal"
        >[G2.33] L'identifiant TVA de l'acheteur est obligatoire quand le type d'identifiant est 0002 ou 0223. Identifiant : '<value-of select="CompanyId"/>', type : '<value-of select="CompanyId/@schemeId"/>'. | Source : Annexe 7 V1.9 G2.33</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
  <pattern id="F10-ACHETEUR-G2.33b">
    <rule context="/Report/TransactionsReport/Invoice/Buyer/TaxRegistrationId">
      <assert test="@qualifyingId = 'VAT'" flag="fatal"
        >[G2.33] Le qualifiant de l'identifiant TVA de l'acheteur doit être VAT. Qualifiant : '<value-of select="@qualifyingId"/>'. | Source : Annexe 7 V1.9 G2.33</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans le message -->
  <pattern id="F10-ACHETEUR-G2.01">
    <rule context="/Report/TransactionsReport/Invoice/Buyer/PostalAddress/CountryId">
      <assert test="matches(., '^[A-Z]{2}$')" flag="fatal"
        >[G2.01] Le code pays de l'acheteur (TT-39) doit être au format ISO 3166 alpha-2 (existence dans le référentiel non contrôlée). Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G2.01</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
  <pattern id="F10-LIVRAISON-G1.09">
    <rule context="/Report/TransactionsReport/Invoice/Delivery/Date">
      <assert test="matches(., $reDate)" flag="fatal"
        >[G1.09] La date de livraison doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert test="not(matches(., $reDate)) or
                    (xs:integer(substring(., 1, 4)) &gt;= 2000 and
                     xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal"
        >[G1.36] L'année de la date de livraison doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans le message -->
  <pattern id="F10-LIVRAISON-G2.01">
    <rule context="/Report/TransactionsReport/Invoice/Delivery/Location/CountryId">
      <assert test="matches(., '^[A-Z]{2}$')" flag="fatal"
        >[G2.01] Le code pays du lieu de livraison (TT-44) doit être au format ISO 3166 alpha-2 (existence dans le référentiel non contrôlée). Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G2.01</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
  <pattern id="F10-PERIODE-FAC-G1.09a">
    <rule context="/Report/TransactionsReport/Invoice/InvoicePeriod/StartDate">
      <assert test="matches(., $reDate)" flag="fatal"
        >[G1.09] La date de début de période de facturation doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert test="not(matches(., $reDate)) or
                    (xs:integer(substring(., 1, 4)) &gt;= 2000 and
                     xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal"
        >[G1.36] L'année de la date de début de période de facturation doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
  <pattern id="F10-PERIODE-FAC-G1.09b">
    <rule context="/Report/TransactionsReport/Invoice/InvoicePeriod/EndDate">
      <assert test="matches(., $reDate)" flag="fatal"
        >[G1.09] La date de fin de période de facturation doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert test="not(matches(., $reDate)) or
                    (xs:integer(substring(., 1, 4)) &gt;= 2000 and
                     xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal"
        >[G1.36] L'année de la date de fin de période de facturation doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : comparaison uniquement si les deux dates sont au format AAAAMMJJ (sinon G1.09 signale déjà l'erreur,
       et la comparaison de chaînes n'aurait pas de sens) ; dates en défaut dans le message -->
  <pattern id="F10-PERIODE-FAC-G6.20">
    <rule context="/Report/TransactionsReport/Invoice/InvoicePeriod[matches(StartDate, $reDate) and matches(EndDate, $reDate)]">
      <assert test="EndDate &gt;= StartDate" flag="fatal"
        >[G6.20] La date de fin de période de facturation ne peut pas être antérieure à la date de début. Début : '<value-of select="StartDate"/>', fin : '<value-of select="EndDate"/>'. | Source : Annexe 7 v1.9 G6.20</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : liste dans la variable globale $categoriesTVA, liste du message générée depuis la variable ; valeur en défaut dans le message -->
  <pattern id="F10-REMISE-G2.31">
    <rule context="/Report/TransactionsReport/Invoice/AllowanceCharge/TaxCategoryCode">
      <assert test=". = $categoriesTVA" flag="fatal"
        >[G2.31] Le code de catégorie TVA des remises/charges doit appartenir à UNTDID 5305 (<value-of select="string-join($categoriesTVA, ', ')"/>). Code : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G2.31</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : liste des taux dans la variable globale $tauxTVA (5 copies auparavant) ; comparaison en xs:decimal au lieu de number() ; valeur en défaut dans le message -->
  <pattern id="F10-REMISE-G1.24">
    <rule context="/Report/TransactionsReport/Invoice/AllowanceCharge/TaxPercent">
      <assert test=". castable as xs:decimal and xs:decimal(.) = $tauxTVA" flag="fatal"
        >[G1.24] Le taux de TVA des remises/charges n'est pas dans la liste autorisée. Taux : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.24</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; (le nom de balise seul ne distingue pas les montants homonymes) ; valeur en défaut dans les messages -->
  <pattern id="F10-REMISE-G1.14">
    <rule context="/Report/TransactionsReport/Invoice/AllowanceCharge/Amount">
      <assert test="matches(., $reMontant2)" flag="fatal"
        >[G1.14] Le montant de la remise ou de la charge au niveau document (TT-45 / TT-48) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal"
        >[G1.14] Le montant de la remise ou de la charge au niveau document (TT-45 / TT-48) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; (le nom de balise seul ne distingue pas les montants homonymes) ; valeur en défaut dans les messages -->
  <pattern id="F10-TOTAL-G1.14a">
    <rule context="/Report/TransactionsReport/Invoice/MonetaryTotal/TaxExclusiveAmount">
      <assert test="matches(., $reMontant2)" flag="fatal"
        >[G1.14] Le montant total hors TVA de la facture (TT-51) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal"
        >[G1.14] Le montant total hors TVA de la facture (TT-51) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; ; valeurs en défaut dans les messages -->
  <pattern id="F10-TOTAL-TAXAMOUNT">
    <rule context="/Report/TransactionsReport/Invoice/MonetaryTotal/TaxAmount">
      <assert test="@CurrencyCode = 'EUR'" flag="fatal"
        >[G6.23] Le montant total de TVA de la facture (TT-52) doit être exprimé en euros. Devise (TT-202) : '<value-of select="@CurrencyCode"/>'. | Source : Annexe 7 V1.9 G6.23</assert>
      <assert test="matches(., $reMontant2)" flag="fatal"
        >[G1.14] Le montant total de TVA de la facture (TT-52) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal"
        >[G1.14] Le montant total de TVA de la facture (TT-52) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : calculs en xs:decimal au lieu de number() (double) : en double, 100.01 - 100.00 = 0,010000000000005116,
       qui dépasse la tolérance de 0,01 et rejetait à tort. Les montants ne sont convertis que s'ils ont un format valide
       (sinon $total... est vide et G1.14 signale l'erreur de format). \d remplacé par [0-9] (variable globale $reMontant2) -->
  <pattern id="F10-TOTAL-G1.53">
    <rule context="/Report/TransactionsReport/Invoice">
      <let name="amountsHTValides" value="every $m in (MonetaryTotal/TaxExclusiveAmount, TaxSubTotal/TaxableAmount) satisfies (matches(string($m), $reMontant2) and string-length(translate(string($m), '.', '')) &lt;= 19)"/>
      <let name="amountsTVAValides" value="every $m in (MonetaryTotal/TaxAmount, TaxSubTotal/TaxAmount) satisfies (matches(string($m), $reMontant2) and string-length(translate(string($m), '.', '')) &lt;= 19)"/>
      <let name="totalHT"      value="if ($amountsHTValides) then xs:decimal((MonetaryTotal/TaxExclusiveAmount)[1]) else ()"/>
      <let name="sommeBasesHT" value="if ($amountsHTValides) then sum(for $m in TaxSubTotal/TaxableAmount return xs:decimal($m)) else ()"/>
      <let name="totalTVA"     value="if ($amountsTVAValides) then xs:decimal((MonetaryTotal/TaxAmount)[1]) else ()"/>
      <let name="sommeTVA"     value="if ($amountsTVAValides) then sum(for $m in TaxSubTotal/TaxAmount return xs:decimal($m)) else ()"/>
      <let name="toleranceHT"  value="0.01 * count(TaxSubTotal/TaxableAmount)"/>
      <let name="toleranceTVA" value="0.01 * count(TaxSubTotal/TaxAmount)"/>

      <assert test="empty($totalHT) or abs($totalHT - $sommeBasesHT) le $toleranceHT" flag="fatal"
        >[G1.53] Le montant total hors taxe (<value-of select="$totalHT"/>) doit être égal à la somme des bases d'imposition TVA (<value-of select="$sommeBasesHT"/>), avec une tolérance de 0,01 EUR par montant HT additionné (<value-of select="$toleranceHT"/>). TT-19 : '<value-of select="ID"/>'. | Source : Annexe 7 V1.9 G1.53</assert>
      <assert test="not(CurrencyCode = 'EUR') or empty($totalTVA) or abs($totalTVA - $sommeTVA) le $toleranceTVA" flag="fatal"
        >[G1.53] Le montant total de TVA (<value-of select="$totalTVA"/>) doit être égal à la somme des montants de TVA par ventilation (<value-of select="$sommeTVA"/>), avec une tolérance de 0,01 EUR par montant TVA additionné (<value-of select="$toleranceTVA"/>). TT-19 : '<value-of select="ID"/>'. | Source : Annexe 7 V1.9 G1.53</assert>
    </rule>
  </pattern>


  <!-- MODIF FNFE_BETA V1.9.1 : liste dans la variable globale $categoriesTVA, liste du message générée depuis la variable ; valeur en défaut dans le message -->
  <pattern id="F10-TVA-G2.31">
    <rule context="/Report/TransactionsReport/Invoice/TaxSubTotal/TaxCategory/Code">
      <assert test=". = $categoriesTVA" flag="fatal"
        >[G2.31] Le code de catégorie TVA doit appartenir à UNTDID 5305 (<value-of select="string-join($categoriesTVA, ', ')"/>). TT-56 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G2.31</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : liste des taux dans la variable globale $tauxTVA (5 copies auparavant) ; comparaison en xs:decimal au lieu de number() ; valeur en défaut dans le message -->
  <pattern id="F10-TVA-G1.24">
    <rule context="/Report/TransactionsReport/Invoice/TaxSubTotal/TaxCategory/Percent">
      <assert test=". castable as xs:decimal and xs:decimal(.) = $tauxTVA" flag="fatal"
        >[G1.24] Le taux de TVA n'est pas dans la liste autorisée. Taux : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.24</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : valeurs en défaut dans le message -->
  <pattern id="F10-TVA-G1.40">
    <rule context="/Report/TransactionsReport/Invoice/TaxSubTotal[TaxCategory/Code = 'E']">
      <assert test="TaxCategory/TaxExemptionReasonCode and TaxCategory/TaxExemptionReason" flag="fatal"
        >[G1.40] Le code et le libellé du motif d'exonération sont obligatoires quand le code de catégorie TVA est "E". TT-59 : '<value-of select="TaxCategory/TaxExemptionReasonCode"/>', TT-58 : '<value-of select="TaxCategory/TaxExemptionReason"/>'. | Source : Annexe 7 V1.9 G1.40</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; (le nom de balise seul ne distingue pas les montants homonymes) ; valeur en défaut dans les messages -->
  <pattern id="F10-TVA-G1.14a">
    <rule context="/Report/TransactionsReport/Invoice/TaxSubTotal/TaxableAmount">
      <assert test="matches(., $reMontant2)" flag="fatal"
        >[G1.14] La base d'imposition du type de TVA (TT-54) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal"
        >[G1.14] La base d'imposition du type de TVA (TT-54) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; (le nom de balise seul ne distingue pas les montants homonymes) ; valeur en défaut dans les messages -->
  <pattern id="F10-TVA-G1.14b">
    <rule context="/Report/TransactionsReport/Invoice/TaxSubTotal/TaxAmount">
      <assert test="matches(., $reMontant2)" flag="fatal"
        >[G1.14] Le montant de TVA du type de TVA (TT-55) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal"
        >[G1.14] Le montant de TVA du type de TVA (TT-55) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
  <pattern id="F10-LIGNE-G1.09a">
    <rule context="/Report/TransactionsReport/Invoice/Line/InvoicePeriod/StartDate">
      <assert test="matches(., $reDate)" flag="fatal"
        >[G1.09] La date de début de période de ligne doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert test="not(matches(., $reDate)) or
                    (xs:integer(substring(., 1, 4)) &gt;= 2000 and
                     xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal"
        >[G1.36] L'année de la date de début de période de ligne doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
  <pattern id="F10-LIGNE-G1.09b">
    <rule context="/Report/TransactionsReport/Invoice/Line/InvoicePeriod/EndDate">
      <assert test="matches(., $reDate)" flag="fatal"
        >[G1.09] La date de fin de période de ligne doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert test="not(matches(., $reDate)) or
                    (xs:integer(substring(., 1, 4)) &gt;= 2000 and
                     xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal"
        >[G1.36] L'année de la date de fin de période de ligne doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : comparaison uniquement si les deux dates sont au format AAAAMMJJ (sinon G1.09 signale déjà l'erreur,
       et la comparaison de chaînes n'aurait pas de sens) ; dates en défaut dans le message -->
  <pattern id="F10-LIGNE-G6.20">
    <rule context="/Report/TransactionsReport/Invoice/Line/InvoicePeriod[matches(StartDate, $reDate) and matches(EndDate, $reDate)]">
      <assert test="EndDate &gt;= StartDate" flag="fatal"
        >[G6.20] La date de fin de période de facturation de ligne ne peut pas être antérieure à la date de début. Début : '<value-of select="StartDate"/>', fin : '<value-of select="EndDate"/>'. | Source : Annexe 7 v1.9 G6.20</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans le message -->
  <pattern id="F10-LIGNE-G2.01">
    <rule context="/Report/TransactionsReport/Invoice/Line/Delivery/Location/CountryId">
      <assert test="matches(., '^[A-Z]{2}$')" flag="fatal"
        >[G2.01] Le code pays du lieu de livraison de la ligne (TT-307) doit être au format ISO 3166 alpha-2 (existence dans le référentiel non contrôlée). Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G2.01</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; (le nom de balise seul ne distingue pas les montants homonymes) ; valeur en défaut dans les messages -->
  <pattern id="F10-LIGNE-G1.14">
    <rule context="/Report/TransactionsReport/Invoice/Line/AllowanceCharge/Amount">
      <assert test="matches(., $reMontant2)" flag="fatal"
        >[G1.14] Le montant de la remise ou de la charge de ligne (TT-67 / TT-68) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal"
        >[G1.14] Le montant de la remise ou de la charge de ligne (TT-67 / TT-68) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] ; libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans les messages -->
  <pattern id="F10-LIGNE-G1.15">
    <rule context="/Report/TransactionsReport/Invoice/Line/BilledQuantity">
      <assert test="matches(., '^-?[0-9]+(\.[0-9]{1,4})?$')" flag="fatal"
        >[G1.15] La quantité facturée (TT-62) doit comporter au maximum 4 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.15</assert>
      <assert test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal"
        >[G1.15] La quantité facturée (TT-62) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.15</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $rePrix6) ; libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans les messages -->
  <pattern id="F10-LIGNE-G1.16a">
    <rule context="/Report/TransactionsReport/Invoice/Line/Price/PriceAmount">
      <assert test="matches(., $rePrix6)" flag="fatal"
        >[G1.16] Le prix net de l'article (TT-69) doit comporter au maximum 6 décimales, sans signe négatif, avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.16</assert>
      <assert test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal"
        >[G1.16] Le prix net de l'article (TT-69) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.16</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $rePrix6) ; libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans les messages -->
  <pattern id="F10-LIGNE-G1.16b">
    <rule context="/Report/TransactionsReport/Invoice/Line/Price/AllowanceChargeAmount">
      <assert test="matches(., $rePrix6)" flag="fatal"
        >[G1.16] Le rabais sur le prix de l'article (TT-70) doit comporter au maximum 6 décimales, sans signe négatif, avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.16</assert>
      <assert test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal"
        >[G1.16] Le rabais sur le prix de l'article (TT-70) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.16</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $rePrix6) ; libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans les messages -->
  <pattern id="F10-LIGNE-G1.16c">
    <rule context="/Report/TransactionsReport/Invoice/Line/Price/AllowanceChargeBaseAmount">
      <assert test="matches(., $rePrix6)" flag="fatal"
        >[G1.16] Le prix brut de l'article (TT-71) doit comporter au maximum 6 décimales, sans signe négatif, avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.16</assert>
      <assert test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal"
        >[G1.16] Le prix brut de l'article (TT-71) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.16</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : calcul en xs:decimal au lieu de number() (double) ; \d remplacé par [0-9] (variable globale $rePrix6) ; valeurs en défaut dans le message -->
  <pattern id="F10-LIGNE-G1.55">
    <rule context="/Report/TransactionsReport/Invoice/Line/Price[PriceAmount and AllowanceChargeAmount and AllowanceChargeBaseAmount]">
      <let name="prixValides" value="every $m in (PriceAmount, AllowanceChargeAmount, AllowanceChargeBaseAmount) satisfies (matches(string($m), $rePrix6) and string-length(translate(string($m), '.', '')) &lt;= 19)"/>
      <assert test="not($prixValides) or abs(xs:decimal(PriceAmount[1]) - (xs:decimal(AllowanceChargeBaseAmount[1]) - xs:decimal(AllowanceChargeAmount[1]))) le 0.01" flag="fatal"
        >[G1.55] Le prix net doit être égal au prix brut diminué du rabais (tolérance 0,01). Prix net (TT-69) : '<value-of select="PriceAmount"/>', prix brut (TT-71) : '<value-of select="AllowanceChargeBaseAmount"/>', rabais (TT-70) : '<value-of select="AllowanceChargeAmount"/>'. | Source : Annexe 7 V1.9 G1.55</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
  <pattern id="F10-LIGNE-G1.09c">
    <rule context="/Report/TransactionsReport/Invoice/Line/ReferencedDocument/IssueDate">
      <assert test="matches(., $reDate)" flag="fatal"
        >[G1.09] La date de la facture antérieure à la ligne doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert test="not(matches(., $reDate)) or
                    (xs:integer(substring(., 1, 4)) &gt;= 2000 and
                     xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal"
        >[G1.36] L'année de la date de la facture antérieure à la ligne doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : regex dans la variable globale $reIdentifiant (partagée avec G1.104) ; valeur en défaut dans les messages -->
  <pattern id="F10-LIGNE-G1.05">
    <rule context="/Report/TransactionsReport/Invoice/Line/ReferencedDocument/ID">
      <let name="v" value="string(.)"/>
      <assert test="string-length($v) &lt;= 35" flag="fatal"
        >[G1.05] L'identifiant de la facture antérieure à la ligne ne peut pas dépasser 35 caractères. Valeur : '<value-of select="$v"/>' (<value-of select="string-length($v)"/> caractères). | Source : Annexe 7 V1.9 G1.05</assert>
      <assert test="not(starts-with($v, ' ') or ends-with($v, ' '))" flag="fatal"
        >[G1.05] L'identifiant de la facture antérieure à la ligne ne peut pas commencer ni terminer par un espace. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
      <assert test="not(contains($v, '  '))" flag="fatal"
        >[G1.05] L'identifiant de la facture antérieure à la ligne ne peut pas contenir d'espaces consécutifs. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
      <assert test="matches($v, $reIdentifiant)" flag="fatal"
        >[G1.05] L'identifiant de la facture antérieure à la ligne contient des caractères non autorisés. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
  <pattern id="F10-TRANSAC-G1.09">
    <rule context="/Report/TransactionsReport/Transactions/Date">
      <assert test="matches(., $reDate)" flag="fatal"
        >[G1.09] La date des transactions doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert test="not(matches(., $reDate)) or
                    (xs:integer(substring(., 1, 4)) &gt;= 2000 and
                     xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal"
        >[G1.36] L'année de la date des transactions doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
  <pattern id="F10-TRANSAC-G1.68">
    <rule context="/Report/TransactionsReport/Transactions/CategoryCode">
      <assert test=". = ('TLB1','TPS1','TNT1','TMA1')" flag="fatal"
        >[G1.68] La catégorie de transactions doit être TLB1, TPS1, TNT1 ou TMA1. TT-81 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.68</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : liste dans la variable globale $codesExigibilite (factures et transactions) ; valeur en défaut dans le message -->
  <pattern id="F10-TRANSAC-P1.11">
    <rule context="/Report/TransactionsReport/Transactions/TaxDueDateTypeCode">
      <assert test=". = $codesExigibilite" flag="fatal"
        >[P1.11] Le code d'exigibilité de la TVA doit appartenir à UNTDID 2475 (5, 29, 72) ou UNTDID 2005 (3, 35, 432). TT-80 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 P1.11</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : liste des taux dans la variable globale $tauxTVA (5 copies auparavant) ; comparaison en xs:decimal au lieu de number() ; valeur en défaut dans le message -->
  <pattern id="F10-TRANSAC-G1.24b">
    <rule context="/Report/TransactionsReport/Transactions/TaxSubtotal/TaxPercent">
      <assert test=". castable as xs:decimal and xs:decimal(.) = $tauxTVA" flag="fatal"
        >[G1.24] Le taux de TVA des transactions n'est pas dans la liste autorisée. Taux : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.24</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; (le nom de balise seul ne distingue pas les montants homonymes) ; valeur en défaut dans les messages -->
  <pattern id="F10-TRANSAC-G1.14a">
    <rule context="/Report/TransactionsReport/Transactions/TaxExclusiveAmount">
      <assert test="matches(., $reMontant2)" flag="fatal"
        >[G1.14] Le montant total HT des transactions (TT-82) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal"
        >[G1.14] Le montant total HT des transactions (TT-82) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; (le nom de balise seul ne distingue pas les montants homonymes) ; valeur en défaut dans les messages -->
  <pattern id="F10-TRANSAC-G1.14b">
    <rule context="/Report/TransactionsReport/Transactions/TaxTotal">
      <assert test="matches(., $reMontant2)" flag="fatal"
        >[G1.14] Le montant total de TVA des transactions (TT-83) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal"
        >[G1.14] Le montant total de TVA des transactions (TT-83) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; (le nom de balise seul ne distingue pas les montants homonymes) ; valeur en défaut dans les messages -->
  <pattern id="F10-TRANSAC-G1.14c">
    <rule context="/Report/TransactionsReport/Transactions/TaxSubtotal/TaxableAmount">
      <assert test="matches(., $reMontant2)" flag="fatal"
        >[G1.14] La base d'imposition des transactions (TT-87) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal"
        >[G1.14] La base d'imposition des transactions (TT-87) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; (le nom de balise seul ne distingue pas les montants homonymes) ; valeur en défaut dans les messages -->
  <pattern id="F10-TRANSAC-G1.14d">
    <rule context="/Report/TransactionsReport/Transactions/TaxSubtotal/TaxTotal">
      <assert test="matches(., $reMontant2)" flag="fatal"
        >[G1.14] Le montant de TVA des transactions par taux (TT-88) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal"
        >[G1.14] Le montant de TVA des transactions par taux (TT-88) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : calculs en xs:decimal au lieu de number() (double), même correction que F10-TOTAL-G1.53 ; \d remplacé par [0-9] (variable globale $reMontant2) -->
  <pattern id="F10-TRANSAC-G1.53">
    <rule context="/Report/TransactionsReport/Transactions">
      <let name="amountsHTValides" value="every $m in (TaxExclusiveAmount, TaxSubtotal/TaxableAmount) satisfies (matches(string($m), $reMontant2) and string-length(translate(string($m), '.', '')) &lt;= 19)"/>
      <let name="amountsTVAValides" value="every $m in (TaxTotal, TaxSubtotal/TaxTotal) satisfies (matches(string($m), $reMontant2) and string-length(translate(string($m), '.', '')) &lt;= 19)"/>
      <let name="totalHT"      value="if ($amountsHTValides) then xs:decimal((TaxExclusiveAmount)[1]) else ()"/>
      <let name="sommeBasesHT" value="if ($amountsHTValides) then sum(for $m in TaxSubtotal/TaxableAmount return xs:decimal($m)) else ()"/>
      <let name="totalTVA"     value="if ($amountsTVAValides) then xs:decimal((TaxTotal)[1]) else ()"/>
      <let name="sommeTVA"     value="if ($amountsTVAValides) then sum(for $m in TaxSubtotal/TaxTotal return xs:decimal($m)) else ()"/>
      <let name="toleranceHT"  value="0.01 * count(TaxSubtotal/TaxableAmount)"/>
      <let name="toleranceTVA" value="0.01 * count(TaxSubtotal/TaxTotal)"/>
      <assert test="empty($totalHT) or abs($totalHT - $sommeBasesHT) le $toleranceHT" flag="fatal"
        >[G1.53] TaxExclusiveAmount (<value-of select="$totalHT"/>) doit être égal à la somme TaxableAmount (<value-of select="$sommeBasesHT"/>), avec une tolérance de 0,01 EUR par montant HT additionné (<value-of select="$toleranceHT"/>). Date (TT-77) : '<value-of select="Date"/>', catégorie (TT-81) : '<value-of select="CategoryCode"/>'. | Source : Annexe 7 V1.9 G1.53</assert>
      <assert test="not(TransactionsCurrency = 'EUR') or empty($totalTVA) or abs($totalTVA - $sommeTVA) le $toleranceTVA" flag="fatal"
        >[G1.53] TaxTotal (<value-of select="$totalTVA"/>) doit être égal à la somme TaxSubtotal/TaxTotal (<value-of select="$sommeTVA"/>), avec une tolérance de 0,01 EUR par montant TVA additionné (<value-of select="$toleranceTVA"/>). Date (TT-77) : '<value-of select="Date"/>', catégorie (TT-81) : '<value-of select="CategoryCode"/>'. | Source : Annexe 7 V1.9 G1.53</assert>
    </rule>
  </pattern>


  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
  <pattern id="F10-PERIODE-PMT-G1.09a">
    <rule context="/Report/PaymentsReport/ReportPeriod/StartDate">
      <assert test="matches(., $reDate)" flag="fatal"
        >[G1.09] La date de début de période de paiements doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert test="not(matches(., $reDate)) or
                    (xs:integer(substring(., 1, 4)) &gt;= 2000 and
                     xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal"
        >[G1.36] L'année de la date de début de période de paiements doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
  <pattern id="F10-PERIODE-PMT-G1.09b">
    <rule context="/Report/PaymentsReport/ReportPeriod/EndDate">
      <assert test="matches(., $reDate)" flag="fatal"
        >[G1.09] La date de fin de période de paiements doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert test="not(matches(., $reDate)) or
                    (xs:integer(substring(., 1, 4)) &gt;= 2000 and
                     xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal"
        >[G1.36] L'année de la date de fin de période de paiements doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : comparaison uniquement si les deux dates sont au format AAAAMMJJ (sinon G1.09 signale déjà l'erreur,
       et la comparaison de chaînes n'aurait pas de sens) ; dates en défaut dans le message -->
  <pattern id="F10-PERIODE-PMT-G6.25">
    <rule context="/Report/PaymentsReport/ReportPeriod[matches(StartDate, $reDate) and matches(EndDate, $reDate)]">
      <assert test="EndDate &gt; StartDate" flag="fatal"
        >[G6.25] La date de fin de période de paiements ne peut pas être antérieure ou égale à la date de début. Début : '<value-of select="StartDate"/>', fin : '<value-of select="EndDate"/>'. | Source : Annexe 7 V1.9 G6.25</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : regex dans la variable globale $reIdentifiant (partagée avec G1.104) ; valeur en défaut dans les messages -->
  <pattern id="F10-PMT-FACTURE-G1.05">
    <rule context="/Report/PaymentsReport/Invoice/InvoiceID">
      <let name="v" value="string(.)"/>
      <assert test="string-length($v) &lt;= 35" flag="fatal"
        >[G1.05] L'identifiant de facture dans le rapport de paiements ne peut pas dépasser 35 caractères. Valeur : '<value-of select="$v"/>' (<value-of select="string-length($v)"/> caractères). | Source : Annexe 7 V1.9 G1.05</assert>
      <assert test="not(starts-with($v, ' ') or ends-with($v, ' '))" flag="fatal"
        >[G1.05] L'identifiant de facture dans le rapport de paiements ne peut pas commencer ni terminer par un espace. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
      <assert test="not(contains($v, '  '))" flag="fatal"
        >[G1.05] L'identifiant de facture dans le rapport de paiements ne peut pas contenir d'espaces consécutifs. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
      <assert test="matches($v, $reIdentifiant)" flag="fatal"
        >[G1.05] L'identifiant de facture dans le rapport de paiements contient des caractères non autorisés. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
  <pattern id="F10-PMT-FACTURE-G1.09">
    <rule context="/Report/PaymentsReport/Invoice/IssueDate">
      <assert test="matches(., $reDate)" flag="fatal"
        >[G1.09] La date d'émission de facture dans le rapport de paiements doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert test="not(matches(., $reDate)) or
                    (xs:integer(substring(., 1, 4)) &gt;= 2000 and
                     xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal"
        >[G1.36] L'année de la date d'émission de facture dans le rapport de paiements doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
  <pattern id="F10-PMT-ENCAISSEMENT-G1.09">
    <rule context="/Report/PaymentsReport/Invoice/Payment/Date">
      <assert test="matches(., $reDate)" flag="fatal"
        >[G1.09] La date d'encaissement doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert test="not(matches(., $reDate)) or
                    (xs:integer(substring(., 1, 4)) &gt;= 2000 and
                     xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal"
        >[G1.36] L'année de la date d'encaissement doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : liste des taux dans la variable globale $tauxTVA (5 copies auparavant) ; comparaison en xs:decimal au lieu de number() ; valeur en défaut dans le message -->
  <pattern id="F10-PMT-ENCAISSEMENT-G1.24">
    <rule context="/Report/PaymentsReport/Invoice/Payment/SubTotals/TaxPercent">
      <assert test=". castable as xs:decimal and xs:decimal(.) = $tauxTVA" flag="fatal"
        >[G1.24] Le taux de TVA dans le rapport de paiements n'est pas dans la liste autorisée. Taux : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.24</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
  <pattern id="F10-PMT-ENCAISSEMENT-G6.27a">
    <rule context="/Report/PaymentsReport/Invoice/Payment/SubTotals[CurrencyCode]">
      <assert test="not(matches(CurrencyCode, '^[A-Z]{3}$')) or CurrencyCode = 'EUR'" flag="fatal"
        >[G6.27] Le montant encaissé doit être exprimé en euros. TT-94 : '<value-of select="CurrencyCode"/>'. | Source : Annexe 7 V1.9 G6.27</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant6) ; libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans les messages -->
  <pattern id="F10-PMT-ENCAISSEMENT-G7.07">
    <rule context="/Report/PaymentsReport/Invoice/Payment/SubTotals/Amount">
      <assert test="matches(., $reMontant6)" flag="fatal"
        >[G7.07] Le montant encaissé (TT-95) doit comporter au maximum 6 décimales avec un séparateur point (signe négatif autorisé). Valeur : '<value-of select="."/>'. | Source : Annexe 7 v1.9 G7.07</assert>
      <assert test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal"
        >[G7.07] Le montant encaissé (TT-95) ne peut pas dépasser 19 caractères, signe négatif compris, hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 v1.9 G7.07</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
  <pattern id="F10-PMT-AGREGE-G1.09">
    <rule context="/Report/PaymentsReport/Transactions/Payment/Date">
      <assert test="matches(., $reDate)" flag="fatal"
        >[G1.09] La date d'encaissement agrégé doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert test="not(matches(., $reDate)) or
                    (xs:integer(substring(., 1, 4)) &gt;= 2000 and
                     xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal"
        >[G1.36] L'année de la date d'encaissement agrégé doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : liste des taux dans la variable globale $tauxTVA (5 copies auparavant) ; comparaison en xs:decimal au lieu de number() ; valeur en défaut dans le message -->
  <pattern id="F10-PMT-AGREGE-G1.24">
    <rule context="/Report/PaymentsReport/Transactions/Payment/SubTotals/TaxPercent">
      <assert test=". castable as xs:decimal and xs:decimal(.) = $tauxTVA" flag="fatal"
        >[G1.24] Le taux de TVA de l'encaissement agrégé n'est pas dans la liste autorisée. Taux : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.24</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
  <pattern id="F10-PMT-AGREGE-G6.27b">
    <rule context="/Report/PaymentsReport/Transactions/Payment/SubTotals[CurrencyCode]">
      <assert test="not(matches(CurrencyCode, '^[A-Z]{3}$')) or CurrencyCode = 'EUR'" flag="fatal"
        >[G6.27] Le montant encaissé agrégé doit être exprimé en euros. TT-98 : '<value-of select="CurrencyCode"/>'. | Source : Annexe 7 V1.9 G6.27</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant6) ; libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans les messages -->
  <pattern id="F10-PMT-AGREGE-G7.07">
    <rule context="/Report/PaymentsReport/Transactions/Payment/SubTotals/Amount">
      <assert test="matches(., $reMontant6)" flag="fatal"
        >[G7.07] Le montant encaissé agrégé (TT-99) doit comporter au maximum 6 décimales avec un séparateur point (signe négatif autorisé). Valeur : '<value-of select="."/>'. | Source : Annexe 7 v1.9 G7.07</assert>
      <assert test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal"
        >[G7.07] Le montant encaissé agrégé (TT-99) ne peut pas dépasser 19 caractères, signe négatif compris, hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 v1.9 G7.07</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : libellé et numéro TT au lieu de &lt;name/&gt; (calculé selon le contexte, la rule ayant deux contextes) ;
       ajout du contrôle d'existence du code devise dans la liste ISO 4217 de la norme (variable globale $currencyCodes, EN16931 V1.3.17),
       le message de format ne mentionne donc plus "existence dans le référentiel non contrôlée" ; valeur en défaut dans les messages -->
  <pattern id="F10-PMT-DEVISE-G1.10">
    <rule context="/Report/PaymentsReport/Invoice/Payment/SubTotals/CurrencyCode |
                   /Report/PaymentsReport/Transactions/Payment/SubTotals/CurrencyCode">
      <let name="libelle" value="if (ancestor::Transactions) then 'Le code devise de l''encaissement agrégé (TT-98)' else 'Le code devise de l''encaissement (TT-94)'"/>
      <assert test="matches(., '^[A-Z]{3}$')" flag="fatal"
        >[G1.10] <value-of select="$libelle"/> doit respecter le format ISO 4217 (3 lettres majuscules). Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.10</assert>
      <assert test="not(matches(., '^[A-Z]{3}$')) or . = $currencyCodes" flag="fatal"
        >[G1.10] <value-of select="$libelle"/> n'est pas un code de devise de la liste ISO 4217 (liste EN16931 V1.3.17). Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.10 ; EN16931 V1.3.17, liste ISO 4217</assert>
    </rule>
  </pattern>

  <!-- MODIF FNFE_BETA V1.9.1 : libellé et numéro TT au lieu de &lt;name/&gt; (calculé selon le contexte, la rule ayant deux contextes) ;
       ajout du contrôle d'existence du code devise dans la liste ISO 4217 de la norme (variable globale $currencyCodes, EN16931 V1.3.17),
       le message de format ne mentionne donc plus "existence dans le référentiel non contrôlée" ; valeur en défaut dans les messages -->
  <pattern id="F10-TX-DEVISE-G1.10">
    <rule context="/Report/TransactionsReport/Invoice/CurrencyCode |
                   /Report/TransactionsReport/Transactions/TransactionsCurrency">
      <let name="libelle" value="if (self::TransactionsCurrency) then 'Le code devise des transactions (TT-78)' else 'Le code devise de la facture (TT-22)'"/>
      <assert test="matches(., '^[A-Z]{3}$')" flag="fatal"
        >[G1.10] <value-of select="$libelle"/> doit respecter le format ISO 4217 (3 lettres majuscules). Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.10</assert>
      <assert test="not(matches(., '^[A-Z]{3}$')) or . = $currencyCodes" flag="fatal"
        >[G1.10] <value-of select="$libelle"/> n'est pas un code de devise de la liste ISO 4217 (liste EN16931 V1.3.17). Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.10 ; EN16931 V1.3.17, liste ISO 4217</assert>
    </rule>
  </pattern>

</schema>
