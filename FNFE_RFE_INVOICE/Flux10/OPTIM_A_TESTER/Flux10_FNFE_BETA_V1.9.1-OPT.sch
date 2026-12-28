<?xml version='1.0' encoding='UTF-8'?>
<schema xmlns="http://purl.oclc.org/dsdl/schematron" queryBinding="xslt2" schemaVersion="ISO19757-3">

  <title>PPF — Flux 10 e-reporting — V1.9</title>
  
  <!--    
    version FNFE_BETA.1.9.1 OPT (patterns regroupés) sur la base de la version 1.9 AIFE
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


  <!-- MODIF FNFE_BETA V1.9.1 OPT - variante AVEC regroupement des patterns (mêmes règles, mêmes tests, mêmes messages que la variante SANS regroupement)

       Principe :
       1. Chaque pattern entraîne un parcours complet du document. Les 97 patterns de la variante SANS regroupement sont regroupés en 3 patterns,
          un par partie du flux : F10-TRANSMISSION (TB-1, /Report/ReportDocument), F10-TRANSACTIONS (TB-2, /Report/TransactionsReport),
          F10-PAIEMENTS (TB-3, /Report/PaymentsReport).
       2. Dans un pattern, une seule rule s'exécute par nœud (la première dont le contexte correspond). Les rules portant sur le même nœud sont donc
          fusionnées en une seule rule ; 100 rules deviennent 81 (9 + 58 + 14).
       3. Quand une rule fusionnée avait un prédicat dans son contexte (ex. Invoice[TypeCode = $typesAvoir]), ce prédicat est reporté
          dans chacun de ses asserts sous la forme not(prédicat) or (test) ; pour not($isPPF), la forme $isPPF or (test) est utilisée.
          Les rules seules sur leur nœud gardent leur contexte d'origine, prédicat compris.
       4. Aucun assert n'est modifié en dehors de ce report : 156 asserts, tous fatal, mêmes identifiants, mêmes messages.
       5. Les trois patterns de la V1.9 AIFE conservés en commentaire (G8.01, G6.22, G7.51 avant prise en compte de $isPPF) ne sont pas recopiés.
       6. Seule différence visible : l'ordre des erreurs dans le rapport SVRL (ordre du document au lieu de l'ordre des patterns) et les identifiants
          de pattern. Un outil qui filtre les résultats par pattern d'origine doit utiliser l'identifiant de l'assert (voir 7).
       7. Tous les asserts sont nommés (attribut id, repris dans le rapport SVRL) : BR-FR-EREP-01 à 04 inchangés ; les 152 autres portent l'identifiant
          du pattern de la variante SANS regroupement, suivi de -1, -2... quand ce pattern contient plusieurs asserts (dans l'ordre des asserts).
          Ex. : F10-FACTURE-G1.01, F10-TRANSMISSION-G1.104-1 à -4, F10-FACTURE-G1.09a-1 (G1.09) et -2 (G1.36).
          Les mêmes identifiants sont portés par la variante SANS regroupement.

       Vérification : 6 000 flux 10 générés aléatoirement (PPF et SC / PA, rapports de transactions et de paiements, éléments absents, vides, répétés,
       valeurs invalides) ; les 156 asserts se déclenchent au moins une fois et les deux variantes produisent exactement les mêmes erreurs
       (message et emplacement) sur chaque document.
       Mesures (Saxon HE 12, flux PPF valide, temps de validation) :
         factures      SANS regroupement   AVEC regroupement
              1             3,9 ms               0,5 ms
            100             222 ms                25 ms
          1 000           2 140 ms               266 ms
          5 000          10 513 ms             1 260 ms   (environ 8 fois plus rapide)

       Table de correspondance : rules de la variante SANS regroupement dans leur ordre d'origine, et leur position dans cette variante
       (pattern, numéro de rule R dans le pattern, rule fusionnée ou inchangée, prédicat reporté dans les asserts)

     N°  Pattern SANS regroupement            asserts  Pattern OPT   Rule Rule       Prédicat reporté dans les asserts
    ===  ==================================== =======  ============= ==== ========== =============================================
      1  F10-EREP / BR-FR-EREP-01              1     TRANSMISSION  R1   fusionnée  $isPPF or (...)
      2  F10-EREP / BR-FR-EREP-02              1     TRANSMISSION  R2   inchangée  
      3  F10-EREP / BR-FR-EREP-03              1     TRANSMISSION  R3   fusionnée  $isPPF or (...)
      4  F10-EREP / BR-FR-EREP-04              1     TRANSMISSION  R4   fusionnée  $isPPF or (...)
      5  F10-TRANSMISSION-G1.104               4     TRANSMISSION  R5   inchangée  
      6  F10-TRANSMISSION-G7.53                2     TRANSMISSION  R6   inchangée  
      7  F10-TRANSMISSION-G8.01                1     TRANSMISSION  R1   fusionnée  
      8  F10-TRANSMISSION-G6.29                1     TRANSMISSION  R7   inchangée  
      9  F10-EMETTEUR-G6.22                    2     TRANSMISSION  R3   fusionnée  
     10  F10-EMETTEUR-G7.51                    1     TRANSMISSION  R4   fusionnée  
     11  F10-DECLARANT-G6.26                   2     TRANSMISSION  R8   inchangée  
     12  F10-DECLARANT-G7.52                   1     TRANSMISSION  R9   inchangée  
     13  F10-PERIODE-TX-G1.09a                 2     TRANSACTIONS  R1   inchangée  
     14  F10-PERIODE-TX-G1.09b                 2     TRANSACTIONS  R2   inchangée  
     15  F10-PERIODE-TX-G6.25                  1     TRANSACTIONS  R3   inchangée  
     16  F10-FACTURE-G1.01                     1     TRANSACTIONS  R4   inchangée  
     17  F10-FACTURE-G1.02                     1     TRANSACTIONS  R5   inchangée  
     18  F10-FACTURE-G1.60                     1     TRANSACTIONS  R6   fusionnée  
     19  F10-FACTURE-S1.12                     1     TRANSACTIONS  R7   inchangée  
     20  F10-FACTURE-G1.05a                    4     TRANSACTIONS  R8   inchangée  
     21  F10-FACTURE-G1.09a                    2     TRANSACTIONS  R9   inchangée  
     22  F10-FACTURE-G1.09b                    2     TRANSACTIONS  R10  inchangée  
     23  F10-FACTURE-P1.11                     1     TRANSACTIONS  R11  inchangée  
     24  F10-FACTURE-G6.21                     1     TRANSACTIONS  R6   fusionnée  
     25  F10-FACTURE-G1.32a                    1     TRANSACTIONS  R6   fusionnée  not(TypeCode = $typesRectificative) or (...)
     26  F10-FACTURE-G1.32b                    1     TRANSACTIONS  R6   fusionnée  not(TypeCode = $typesAvoir) or (...)
     27  F10-FACTURE-G6.28                     1     TRANSACTIONS  R6   fusionnée  
     28  F10-FACTURE-G1.09c                    2     TRANSACTIONS  R12  inchangée  
     29  F10-FACTURE-G1.05b                    4     TRANSACTIONS  R13  inchangée  
     30  F10-VENDEUR-G2.19a                    1     TRANSACTIONS  R14  fusionnée  
     31  F10-VENDEUR-G2.19b                    1     TRANSACTIONS  R14  fusionnée  not(@schemeId = '0002') or (...)
     32  F10-VENDEUR-G2.19c                    1     TRANSACTIONS  R14  fusionnée  not(@schemeId = '0223') or (...)
     33  F10-VENDEUR-G2.19d                    1     TRANSACTIONS  R14  fusionnée  not(@schemeId = '0227') or (...)
     34  F10-VENDEUR-G2.19e                    1     TRANSACTIONS  R14  fusionnée  not(@schemeId = '0228') or (...)
     35  F10-VENDEUR-G2.19f                    1     TRANSACTIONS  R14  fusionnée  not(@schemeId = '0229') or (...)
     36  F10-VENDEUR-G2.33a                    1     TRANSACTIONS  R15  inchangée  
     37  F10-VENDEUR-G2.33b                    1     TRANSACTIONS  R16  inchangée  
     38  F10-VENDEUR-G1.102                    1     TRANSACTIONS  R6   fusionnée  not(TaxSubTotal/TaxCategory/Code = 'E') or (...)
     39  F10-VENDEUR-G2.01                     1     TRANSACTIONS  R17  inchangée  
     40  F10-ACHETEUR-G2.19a                   1     TRANSACTIONS  R18  fusionnée  
     41  F10-ACHETEUR-G2.19b                   1     TRANSACTIONS  R18  fusionnée  not(@schemeId = '0002') or (...)
     42  F10-ACHETEUR-G2.19c                   1     TRANSACTIONS  R18  fusionnée  not(@schemeId = '0223') or (...)
     43  F10-ACHETEUR-G2.19d                   1     TRANSACTIONS  R18  fusionnée  not(@schemeId = '0227') or (...)
     44  F10-ACHETEUR-G2.19e                   1     TRANSACTIONS  R18  fusionnée  not(@schemeId = '0228') or (...)
     45  F10-ACHETEUR-G2.19f                   1     TRANSACTIONS  R18  fusionnée  not(@schemeId = '0229') or (...)
     46  F10-ACHETEUR-G2.33a                   1     TRANSACTIONS  R19  inchangée  
     47  F10-ACHETEUR-G2.33b                   1     TRANSACTIONS  R20  inchangée  
     48  F10-ACHETEUR-G2.01                    1     TRANSACTIONS  R21  inchangée  
     49  F10-LIVRAISON-G1.09                   2     TRANSACTIONS  R22  inchangée  
     50  F10-LIVRAISON-G2.01                   1     TRANSACTIONS  R23  inchangée  
     51  F10-PERIODE-FAC-G1.09a                2     TRANSACTIONS  R24  inchangée  
     52  F10-PERIODE-FAC-G1.09b                2     TRANSACTIONS  R25  inchangée  
     53  F10-PERIODE-FAC-G6.20                 1     TRANSACTIONS  R26  inchangée  
     54  F10-REMISE-G2.31                      1     TRANSACTIONS  R27  inchangée  
     55  F10-REMISE-G1.24                      1     TRANSACTIONS  R28  inchangée  
     56  F10-REMISE-G1.14                      2     TRANSACTIONS  R29  inchangée  
     57  F10-TOTAL-G1.14a                      2     TRANSACTIONS  R30  inchangée  
     58  F10-TOTAL-TAXAMOUNT                   3     TRANSACTIONS  R31  inchangée  
     59  F10-TOTAL-G1.53                       2     TRANSACTIONS  R6   fusionnée  
     60  F10-TVA-G2.31                         1     TRANSACTIONS  R32  inchangée  
     61  F10-TVA-G1.24                         1     TRANSACTIONS  R33  inchangée  
     62  F10-TVA-G1.40                         1     TRANSACTIONS  R34  inchangée  
     63  F10-TVA-G1.14a                        2     TRANSACTIONS  R35  inchangée  
     64  F10-TVA-G1.14b                        2     TRANSACTIONS  R36  inchangée  
     65  F10-LIGNE-G1.09a                      2     TRANSACTIONS  R37  inchangée  
     66  F10-LIGNE-G1.09b                      2     TRANSACTIONS  R38  inchangée  
     67  F10-LIGNE-G6.20                       1     TRANSACTIONS  R39  inchangée  
     68  F10-LIGNE-G2.01                       1     TRANSACTIONS  R40  inchangée  
     69  F10-LIGNE-G1.14                       2     TRANSACTIONS  R41  inchangée  
     70  F10-LIGNE-G1.15                       2     TRANSACTIONS  R42  inchangée  
     71  F10-LIGNE-G1.16a                      2     TRANSACTIONS  R43  inchangée  
     72  F10-LIGNE-G1.16b                      2     TRANSACTIONS  R44  inchangée  
     73  F10-LIGNE-G1.16c                      2     TRANSACTIONS  R45  inchangée  
     74  F10-LIGNE-G1.55                       1     TRANSACTIONS  R46  inchangée  
     75  F10-LIGNE-G1.09c                      2     TRANSACTIONS  R47  inchangée  
     76  F10-LIGNE-G1.05                       4     TRANSACTIONS  R48  inchangée  
     77  F10-TRANSAC-G1.09                     2     TRANSACTIONS  R49  inchangée  
     78  F10-TRANSAC-G1.68                     1     TRANSACTIONS  R50  inchangée  
     79  F10-TRANSAC-P1.11                     1     TRANSACTIONS  R51  inchangée  
     80  F10-TRANSAC-G1.24b                    1     TRANSACTIONS  R52  inchangée  
     81  F10-TRANSAC-G1.14a                    2     TRANSACTIONS  R53  inchangée  
     82  F10-TRANSAC-G1.14b                    2     TRANSACTIONS  R54  inchangée  
     83  F10-TRANSAC-G1.14c                    2     TRANSACTIONS  R55  inchangée  
     84  F10-TRANSAC-G1.14d                    2     TRANSACTIONS  R56  inchangée  
     85  F10-TRANSAC-G1.53                     2     TRANSACTIONS  R57  inchangée  
     86  F10-PERIODE-PMT-G1.09a                2     PAIEMENTS     R1   inchangée  
     87  F10-PERIODE-PMT-G1.09b                2     PAIEMENTS     R2   inchangée  
     88  F10-PERIODE-PMT-G6.25                 1     PAIEMENTS     R3   inchangée  
     89  F10-PMT-FACTURE-G1.05                 4     PAIEMENTS     R4   inchangée  
     90  F10-PMT-FACTURE-G1.09                 2     PAIEMENTS     R5   inchangée  
     91  F10-PMT-ENCAISSEMENT-G1.09            2     PAIEMENTS     R6   inchangée  
     92  F10-PMT-ENCAISSEMENT-G1.24            1     PAIEMENTS     R7   inchangée  
     93  F10-PMT-ENCAISSEMENT-G6.27a           1     PAIEMENTS     R8   inchangée  
     94  F10-PMT-ENCAISSEMENT-G7.07            2     PAIEMENTS     R9   inchangée  
     95  F10-PMT-AGREGE-G1.09                  2     PAIEMENTS     R10  inchangée  
     96  F10-PMT-AGREGE-G1.24                  1     PAIEMENTS     R11  inchangée  
     97  F10-PMT-AGREGE-G6.27b                 1     PAIEMENTS     R12  inchangée  
     98  F10-PMT-AGREGE-G7.07                  2     PAIEMENTS     R13  inchangée  
     99  F10-PMT-DEVISE-G1.10                  2     PAIEMENTS     R14  inchangée  
    100  F10-TX-DEVISE-G1.10                   2     TRANSACTIONS  R58  inchangée  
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


  <!-- FNFE_BETA V1.9.1 OPT : pattern regroupé 1/3 - Transmission : document, émetteur, déclarant, règles BR-FR-EREP -->
  <pattern id="F10-TRANSMISSION">

    <!-- ===== R1 - rule fusionnée : F10-EREP, F10-TRANSMISSION-G8.01 ===== -->
    <rule context="/Report/ReportDocument/TypeCode">
      <!-- == F10-EREP - condition du contexte d'origine reportée dans les asserts : not($isPPF) == -->
      <!-- E-reporting entre Solution Compatible (SC) et Plateforme Agréée (PA) : règles BR-FR-EREP-01 à 04 (Norme XP Z12-012 Annexe A, feuille "BR-France CTC").
       Flux PPF (TT-1 commence par "PAPPF_") : TT-4, TT-7, TT-8 et TT-10 contrôlés par G8.01, G6.22 et G7.51 -->
      <!-- BR-FR-EREP-01 : type de transmission (TT-4), flux SC / PA uniquement -->
      <assert id="BR-FR-EREP-01" test="$isPPF or (normalize-space(.) = ('IN', 'RE', 'CO', 'MO'))" flag="fatal">[BR-FR-EREP-01] Pour un flux entre Solution Compatible et Plateforme Agréée (TT-1 ne commençant pas par "PAPPF_"), le type de transmission (TT-4) doit être IN, RE, CO ou MO. TT-4 : '<value-of select="."/>'. | Source : Norme XP Z12-012 Annexe A, feuille "BR-France CTC", BR-FR-EREP-01</assert>
      <!-- == F10-TRANSMISSION-G8.01 == -->
      <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
      <assert id="F10-TRANSMISSION-G8.01" test="not($isPPF) or . = ('IN', 'RE')" flag="fatal">[G8.01] Le type de transmission doit être IN (initiale) ou RE (rectificative). TT-4 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G8.01</assert>
    </rule>

    <!-- ===== R2 - F10-EREP ===== -->
    <!-- BR-FR-EREP-02 : type de la transmission précédente (TT-6), flux PPF et SC / PA (pas de règle PPF équivalente) -->
    <rule context="/Report/ReportDocument/References/ReportId">
      <assert id="BR-FR-EREP-02" test="if ($isPPF) then normalize-space(@schemeId) = 'IN' else normalize-space(@schemeId) = ('IN', 'CO', 'MO')" flag="fatal">[BR-FR-EREP-02] Le type de la transmission précédente (TT-6) doit être IN pour un flux destiné au PPF (TT-1 commençant par "PAPPF_"), ou IN, CO ou MO pour un flux entre Solution Compatible et Plateforme Agréée. TT-6 : '<value-of select="@schemeId"/>'. | Source : Norme XP Z12-012 Annexe A, feuille "BR-France CTC", BR-FR-EREP-02</assert>
    </rule>

    <!-- ===== R3 - rule fusionnée : F10-EREP, F10-EMETTEUR-G6.22 ===== -->
    <rule context="/Report/ReportDocument/Sender/Id">
      <!-- == F10-EREP - condition du contexte d'origine reportée dans les asserts : not($isPPF) == -->
      <!-- BR-FR-EREP-03 : identifiant de l'émetteur (TT-7 / TT-8), flux SC / PA uniquement -->
      <assert id="BR-FR-EREP-03" test="$isPPF or (normalize-space(@schemeId) = '0002' and matches(normalize-space(.), '^[0-9]{9}$'))" flag="fatal">[BR-FR-EREP-03] Pour un flux entre Solution Compatible et Plateforme Agréée (TT-1 ne commençant pas par "PAPPF_"), l'identifiant de l'émetteur (TT-8) doit être un SIREN de 9 chiffres avec le type d'identifiant (TT-7) 0002. TT-7 : '<value-of select="@schemeId"/>', TT-8 : '<value-of select="."/>'. | Source : Norme XP Z12-012 Annexe A, feuille "BR-France CTC", BR-FR-EREP-03</assert>
      <!-- == F10-EMETTEUR-G6.22 == -->
      <!-- MODIF FNFE_BETA V1.9.1 : valeurs en défaut dans les messages -->
      <assert id="F10-EMETTEUR-G6.22-1" test="not($isPPF) or @schemeId = '0238'" flag="fatal">[G6.22] Le type d'identifiant de l'émetteur doit être 0238 (plateforme agréée). TT-7 : '<value-of select="@schemeId"/>'. | Source : Annexe 7 V1.9 G6.22</assert>
      <assert id="F10-EMETTEUR-G6.22-2" test="not($isPPF) or string-length(.) = 4" flag="fatal">[G6.22] Le matricule de la plateforme émettrice doit comporter exactement 4 caractères. TT-8 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G6.22</assert>
    </rule>

    <!-- ===== R4 - rule fusionnée : F10-EREP, F10-EMETTEUR-G7.51 ===== -->
    <rule context="/Report/ReportDocument/Sender/RoleCode">
      <!-- == F10-EREP - condition du contexte d'origine reportée dans les asserts : not($isPPF) == -->
      <!-- BR-FR-EREP-04 : code rôle de l'émetteur (TT-10) selon TT-7, flux SC / PA uniquement -->
      <let name="schemeId" value="normalize-space((../Id/@schemeId)[1])"/>
      <assert id="BR-FR-EREP-04" test="$isPPF or (if ($schemeId = '0238') then normalize-space(.) = 'WK' else normalize-space(.) = ('BY', 'DL', 'SE', 'AB', 'SR', 'WK', 'PE', 'PR', 'II', 'IV'))" flag="fatal">[BR-FR-EREP-04] Le code rôle de l'émetteur (TT-10) doit être WK si le type d'identifiant de l'émetteur (TT-7) est 0238, sinon BY, DL, SE, AB, SR, WK, PE, PR, II ou IV (extrait de UNCL 3035). TT-7 : '<value-of select="$schemeId"/>', TT-10 : '<value-of select="."/>'. | Source : Norme XP Z12-012 Annexe A, feuille "BR-France CTC", BR-FR-EREP-04</assert>
      <!-- == F10-EMETTEUR-G7.51 == -->
      <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
      <assert id="F10-EMETTEUR-G7.51" test="not($isPPF) or . = 'WK'" flag="fatal">[G7.51] Le code rôle de l'émetteur doit être WK (plateforme agréée). TT-10 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G7.51</assert>
    </rule>

    <!-- ===== R5 - F10-TRANSMISSION-G1.104 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : regex dans la variable globale $reIdentifiant ; valeur en défaut dans les messages -->
    <rule context="/Report/ReportDocument/Id">
      <let name="v" value="string(.)"/>
      <assert id="F10-TRANSMISSION-G1.104-1" test="string-length($v) &lt;= 50" flag="fatal">[G1.104] L'identifiant de transmission ne peut pas dépasser 50 caractères. TT-1 : '<value-of select="$v"/>' (<value-of select="string-length($v)"/> caractères). | Source : Annexe 7 V1.9 G1.104</assert>
      <assert id="F10-TRANSMISSION-G1.104-2" test="not(starts-with($v, ' ') or ends-with($v, ' '))" flag="fatal">[G1.104] L'identifiant de transmission ne peut pas commencer ni terminer par un espace. TT-1 : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.104</assert>
      <assert id="F10-TRANSMISSION-G1.104-3" test="not(contains($v, '  '))" flag="fatal">[G1.104] L'identifiant de transmission ne peut pas contenir d'espaces consécutifs. TT-1 : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.104</assert>
      <assert id="F10-TRANSMISSION-G1.104-4" test="matches($v, $reIdentifiant)" flag="fatal">[G1.104] L'identifiant de transmission contient des caractères non autorisés. TT-1 : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.104</assert>
    </rule>

    <!-- ===== R6 - F10-TRANSMISSION-G7.53 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
    <rule context="/Report/ReportDocument/IssueDateTime/DateTimeString">
      <assert id="F10-TRANSMISSION-G7.53-1" test="matches(., '^[0-9]{14}$')" flag="fatal">[G7.53] La date-heure de transmission doit être au format AAAAMMJJHHMMSS. TT-3 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G7.53</assert>
      <assert id="F10-TRANSMISSION-G7.53-2" test="not(matches(., '^[0-9]{14}$')) or (xs:integer(substring(., 1, 4)) &gt;= 2000 and xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal">[G1.36] L'année de la date-heure de transmission doit être comprise entre 2000 et 2099. TT-3 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>

    <!-- ===== R7 - F10-TRANSMISSION-G6.29 ===== -->
    <rule context="/Report/ReportDocument">
      <assert id="F10-TRANSMISSION-G6.29" test="count((/Report/TransactionsReport, /Report/PaymentsReport)) = 1" flag="fatal">[G6.29] La transmission doit contenir exactement un rapport : soit un rapport de transactions (TB-2), soit un rapport de paiements (TB-3), mais pas les deux. | Source : Annexe 7 V1.9 G6.29</assert>
    </rule>

    <!-- ===== R8 - F10-DECLARANT-G6.26 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (SIREN en chiffres ASCII uniquement) ; valeurs en défaut dans les messages -->
    <rule context="/Report/ReportDocument/Issuer/Id">
      <assert id="F10-DECLARANT-G6.26-1" test="@schemeId = '0002'" flag="fatal">[G6.26] Le type d'identifiant du déclarant doit être 0002 (SIREN). TT-12 : '<value-of select="@schemeId"/>'. | Source : Annexe 7 V1.9 G6.26</assert>
      <assert id="F10-DECLARANT-G6.26-2" test="matches(., '^[0-9]{9}$')" flag="fatal">[G6.26] Le SIREN du déclarant doit comporter exactement 9 caractères numériques. TT-13 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G6.26</assert>
    </rule>

    <!-- ===== R9 - F10-DECLARANT-G7.52 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
    <rule context="/Report/ReportDocument/Issuer/RoleCode">
      <assert id="F10-DECLARANT-G7.52" test=". = ('BY', 'SE')" flag="fatal">[G7.52] Le code rôle du déclarant doit être BY (acheteur) ou SE (vendeur). TT-15 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G7.52</assert>
    </rule>
  </pattern>


  <!-- FNFE_BETA V1.9.1 OPT : pattern regroupé 2/3 - Rapport de transactions : période, factures, parties, TVA, lignes, transactions agrégées -->
  <pattern id="F10-TRANSACTIONS">

    <!-- ===== R1 - F10-PERIODE-TX-G1.09a ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/ReportPeriod/StartDate">
      <assert id="F10-PERIODE-TX-G1.09a-1" test="matches(., $reDate)" flag="fatal">[G1.09] La date de début de période de transmission (TT-17) doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert id="F10-PERIODE-TX-G1.09a-2" test="not(matches(., $reDate)) or (xs:integer(substring(., 1, 4)) &gt;= 2000 and xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal">[G1.36] L'année de la date de début de période de transmission (TT-17) doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>

    <!-- ===== R2 - F10-PERIODE-TX-G1.09b ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/ReportPeriod/EndDate">
      <assert id="F10-PERIODE-TX-G1.09b-1" test="matches(., $reDate)" flag="fatal">[G1.09] La date de fin de période de transmission (TT-18) doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert id="F10-PERIODE-TX-G1.09b-2" test="not(matches(., $reDate)) or (xs:integer(substring(., 1, 4)) &gt;= 2000 and xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal">[G1.36] L'année de la date de fin de période de transmission (TT-18) doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>

    <!-- ===== R3 - F10-PERIODE-TX-G6.25 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : comparaison uniquement si les deux dates sont au format AAAAMMJJ (sinon G1.09 signale déjà l'erreur,
       et la comparaison de chaînes n'aurait pas de sens) ; dates en défaut dans le message -->
    <rule context="/Report/TransactionsReport/ReportPeriod[matches(StartDate, $reDate) and matches(EndDate, $reDate)]">
      <assert id="F10-PERIODE-TX-G6.25" test="EndDate &gt; StartDate" flag="fatal">[G6.25] La date de fin de période de transmission ne peut pas être antérieure ou égale à la date de début. Début : '<value-of select="StartDate"/>', fin : '<value-of select="EndDate"/>'. | Source : Annexe 7 V1.9 G6.25</assert>
    </rule>

    <!-- ===== R4 - F10-FACTURE-G1.01 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : liste dans la variable globale $typesFacture ; valeur en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/TypeCode">
      <assert id="F10-FACTURE-G1.01" test=". = $typesFacture" flag="fatal">[G1.01] Le type de facture n'est pas autorisé par le PPF. TT-21 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.01</assert>
    </rule>

    <!-- ===== R5 - F10-FACTURE-G1.02 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : liste dans la variable globale $cadresFacturation ; valeur en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/BusinessProcess/ID">
      <assert id="F10-FACTURE-G1.02" test=". = $cadresFacturation" flag="fatal">[G1.02] Le cadre de facturation n'est pas autorisé. TT-28 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.02</assert>
    </rule>

    <!-- ===== R6 - rule fusionnée : F10-FACTURE-G1.60, F10-FACTURE-G6.21, F10-FACTURE-G1.32a, F10-FACTURE-G1.32b, F10-FACTURE-G6.28, F10-VENDEUR-G1.102, F10-TOTAL-G1.53 ===== -->
    <rule context="/Report/TransactionsReport/Invoice">
      <!-- == F10-FACTURE-G1.60 == -->
      <!-- MODIF FNFE_BETA V1.9.1 : types d'acompte dans la variable globale $typesAcompte ; valeurs en défaut dans le message -->
      <assert id="F10-FACTURE-G1.60" test="not(BusinessProcess/ID = ('B4','S4','M4') and TypeCode = $typesAcompte)" flag="fatal">[G1.60] Le type de facture est incompatible avec le cadre de facturation (acomptes interdits avec B4/S4/M4). TT-19 : '<value-of select="ID"/>', TT-21 : '<value-of select="TypeCode"/>', TT-28 : '<value-of select="BusinessProcess/ID"/>'. | Source : Annexe 7 V1.9 G1.60</assert>
      <!-- == F10-FACTURE-G6.21 == -->
      <!-- MODIF FNFE_BETA V1.9.1 : types d'avoir dans la variable globale $typesAvoir (aussi utilisée par G1.32), liste du message générée depuis la variable ; valeurs en défaut dans le message -->
      <assert id="F10-FACTURE-G6.21" test="not(TaxSubTotal/TaxCategory/TaxExemptionReasonCode = 'VATEX-FR-CNWVAT') or TypeCode = $typesAvoir" flag="fatal">[G6.21] Le code VATEX-FR-CNWVAT est réservé aux avoirs (types <value-of select="string-join($typesAvoir, ', ')"/>). TT-19 : '<value-of select="ID"/>', TT-21 : '<value-of select="TypeCode"/>'. | Source : Annexe 7 v1.9 G6.21</assert>
      <!-- == F10-FACTURE-G1.32a - condition du contexte d'origine reportée dans les asserts : TypeCode = $typesRectificative == -->
      <!-- MODIF FNFE_BETA V1.9.1 : types de facture rectificative dans la variable globale $typesRectificative ; valeurs en défaut dans le message -->
      <assert id="F10-FACTURE-G1.32a" test="not(TypeCode = $typesRectificative) or (count(ReferencedDocument) = 1 and ReferencedDocument/IssueDate)" flag="fatal">[G1.32] Une facture rectificative doit comporter une et une seule référence de facture antérieure avec sa date. TT-19 : '<value-of select="ID"/>', TT-21 : '<value-of select="TypeCode"/>', nombre de références : <value-of select="count(ReferencedDocument)"/>. | Source : Annexe 7 V1.9 G1.32</assert>
      <!-- == F10-FACTURE-G1.32b - condition du contexte d'origine reportée dans les asserts : TypeCode = $typesAvoir == -->
      <!-- MODIF FNFE_BETA V1.9.1 : types d'avoir dans la variable globale $typesAvoir ; valeurs en défaut dans le message -->
      <assert id="F10-FACTURE-G1.32b" test="not(TypeCode = $typesAvoir) or ((count(ReferencedDocument) &gt;= 1 and ReferencedDocument/IssueDate) or (exists(Line) and (every $l in Line satisfies (exists($l/ReferencedDocument/ID) and exists($l/ReferencedDocument/IssueDate)))))" flag="fatal">[G1.32] Un avoir doit comporter au moins une référence de facture antérieure avec sa date, en entête ou sur chaque ligne. TT-19 : '<value-of select="ID"/>', TT-21 : '<value-of select="TypeCode"/>'. | Source : Annexe 7 V1.9 G1.32</assert>
      <!-- == F10-FACTURE-G6.28 == -->
      <!-- MODIF FNFE_BETA V1.9.1 : identifiant de la facture dans le message -->
      <assert id="F10-FACTURE-G6.28" test="Buyer/CompanyId" flag="fatal">[G6.28] L'identifiant de l'acheteur est obligatoire pour une transmission B2B international. TT-19 : '<value-of select="ID"/>'. | Source : Annexe 7 V1.9 G6.28</assert>
      <!-- == F10-VENDEUR-G1.102 - condition du contexte d'origine reportée dans les asserts : TaxSubTotal/TaxCategory/Code = 'E' == -->
      <!-- MODIF FNFE_BETA V1.9.1 : identifiant de la facture dans le message -->
      <assert id="F10-VENDEUR-G1.102" test="not(TaxSubTotal/TaxCategory/Code = 'E') or (Seller/TaxRegistrationId or SellerTaxRepresentative/TaxRegistrationId)" flag="fatal">[G1.102] L'identifiant TVA du vendeur ou du représentant fiscal est obligatoire quand un code de catégorie TVA "E" est présent. TT-19 : '<value-of select="ID"/>'. | Source : Annexe 7 V1.9 G1.102</assert>
      <!-- == F10-TOTAL-G1.53 == -->
      <!-- MODIF FNFE_BETA V1.9.1 : calculs en xs:decimal au lieu de number() (double) : en double, 100.01 - 100.00 = 0,010000000000005116,
       qui dépasse la tolérance de 0,01 et rejetait à tort. Les montants ne sont convertis que s'ils ont un format valide
       (sinon $total... est vide et G1.14 signale l'erreur de format). \d remplacé par [0-9] (variable globale $reMontant2) -->
      <let name="amountsHTValides" value="every $m in (MonetaryTotal/TaxExclusiveAmount, TaxSubTotal/TaxableAmount) satisfies (matches(string($m), $reMontant2) and string-length(translate(string($m), '.', '')) &lt;= 19)"/>
      <let name="amountsTVAValides" value="every $m in (MonetaryTotal/TaxAmount, TaxSubTotal/TaxAmount) satisfies (matches(string($m), $reMontant2) and string-length(translate(string($m), '.', '')) &lt;= 19)"/>
      <let name="totalHT" value="if ($amountsHTValides) then xs:decimal((MonetaryTotal/TaxExclusiveAmount)[1]) else ()"/>
      <let name="sommeBasesHT" value="if ($amountsHTValides) then sum(for $m in TaxSubTotal/TaxableAmount return xs:decimal($m)) else ()"/>
      <let name="totalTVA" value="if ($amountsTVAValides) then xs:decimal((MonetaryTotal/TaxAmount)[1]) else ()"/>
      <let name="sommeTVA" value="if ($amountsTVAValides) then sum(for $m in TaxSubTotal/TaxAmount return xs:decimal($m)) else ()"/>
      <let name="toleranceHT" value="0.01 * count(TaxSubTotal/TaxableAmount)"/>
      <let name="toleranceTVA" value="0.01 * count(TaxSubTotal/TaxAmount)"/>
      <assert id="F10-TOTAL-G1.53-1" test="empty($totalHT) or abs($totalHT - $sommeBasesHT) le $toleranceHT" flag="fatal">[G1.53] Le montant total hors taxe (<value-of select="$totalHT"/>) doit être égal à la somme des bases d'imposition TVA (<value-of select="$sommeBasesHT"/>), avec une tolérance de 0,01 EUR par montant HT additionné (<value-of select="$toleranceHT"/>). TT-19 : '<value-of select="ID"/>'. | Source : Annexe 7 V1.9 G1.53</assert>
      <assert id="F10-TOTAL-G1.53-2" test="not(CurrencyCode = 'EUR') or empty($totalTVA) or abs($totalTVA - $sommeTVA) le $toleranceTVA" flag="fatal">[G1.53] Le montant total de TVA (<value-of select="$totalTVA"/>) doit être égal à la somme des montants de TVA par ventilation (<value-of select="$sommeTVA"/>), avec une tolérance de 0,01 EUR par montant TVA additionné (<value-of select="$toleranceTVA"/>). TT-19 : '<value-of select="ID"/>'. | Source : Annexe 7 V1.9 G1.53</assert>
    </rule>

    <!-- ===== R7 - F10-FACTURE-S1.12 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/BusinessProcess/TypeID">
      <assert id="F10-FACTURE-S1.12" test=". = 'urn.cpro.gouv.fr:1p0:ereporting'" flag="fatal">[S1.12] L'identifiant de profil doit être urn.cpro.gouv.fr:1p0:ereporting. TT-29 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 S1.12</assert>
    </rule>

    <!-- ===== R8 - F10-FACTURE-G1.05a ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : regex dans la variable globale $reIdentifiant (partagée avec G1.104) ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/ID">
      <let name="v" value="string(.)"/>
      <assert id="F10-FACTURE-G1.05a-1" test="string-length($v) &lt;= 35" flag="fatal">[G1.05] L'identifiant de facture ne peut pas dépasser 35 caractères. Valeur : '<value-of select="$v"/>' (<value-of select="string-length($v)"/> caractères). | Source : Annexe 7 V1.9 G1.05</assert>
      <assert id="F10-FACTURE-G1.05a-2" test="not(starts-with($v, ' ') or ends-with($v, ' '))" flag="fatal">[G1.05] L'identifiant de facture ne peut pas commencer ni terminer par un espace. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
      <assert id="F10-FACTURE-G1.05a-3" test="not(contains($v, '  '))" flag="fatal">[G1.05] L'identifiant de facture ne peut pas contenir d'espaces consécutifs. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
      <assert id="F10-FACTURE-G1.05a-4" test="matches($v, $reIdentifiant)" flag="fatal">[G1.05] L'identifiant de facture contient des caractères non autorisés. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
    </rule>

    <!-- ===== R9 - F10-FACTURE-G1.09a ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/IssueDate">
      <assert id="F10-FACTURE-G1.09a-1" test="matches(., $reDate)" flag="fatal">[G1.09] La date d'émission de la facture doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert id="F10-FACTURE-G1.09a-2" test="not(matches(., $reDate)) or (xs:integer(substring(., 1, 4)) &gt;= 2000 and xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal">[G1.36] L'année de la date d'émission de la facture doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>

    <!-- ===== R10 - F10-FACTURE-G1.09b ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/DueDate">
      <assert id="F10-FACTURE-G1.09b-1" test="matches(., $reDate)" flag="fatal">[G1.09] La date d'échéance de la facture doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert id="F10-FACTURE-G1.09b-2" test="not(matches(., $reDate)) or (xs:integer(substring(., 1, 4)) &gt;= 2000 and xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal">[G1.36] L'année de la date d'échéance de la facture doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>

    <!-- ===== R11 - F10-FACTURE-P1.11 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : liste dans la variable globale $codesExigibilite (factures et transactions) ; valeur en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/TaxDueDateTypeCode">
      <assert id="F10-FACTURE-P1.11" test=". = $codesExigibilite" flag="fatal">[P1.11] Le code d'exigibilité de la TVA doit appartenir à UNTDID 2475 (5, 29, 72) ou UNTDID 2005 (3, 35, 432). TT-24 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 P1.11</assert>
    </rule>

    <!-- ===== R12 - F10-FACTURE-G1.09c ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/ReferencedDocument/IssueDate">
      <assert id="F10-FACTURE-G1.09c-1" test="matches(., $reDate)" flag="fatal">[G1.09] La date de la facture antérieure doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert id="F10-FACTURE-G1.09c-2" test="not(matches(., $reDate)) or (xs:integer(substring(., 1, 4)) &gt;= 2000 and xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal">[G1.36] L'année de la date de la facture antérieure doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>

    <!-- ===== R13 - F10-FACTURE-G1.05b ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : regex dans la variable globale $reIdentifiant (partagée avec G1.104) ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/ReferencedDocument/ID">
      <let name="v" value="string(.)"/>
      <assert id="F10-FACTURE-G1.05b-1" test="string-length($v) &lt;= 35" flag="fatal">[G1.05] L'identifiant de la facture antérieure ne peut pas dépasser 35 caractères. Valeur : '<value-of select="$v"/>' (<value-of select="string-length($v)"/> caractères). | Source : Annexe 7 V1.9 G1.05</assert>
      <assert id="F10-FACTURE-G1.05b-2" test="not(starts-with($v, ' ') or ends-with($v, ' '))" flag="fatal">[G1.05] L'identifiant de la facture antérieure ne peut pas commencer ni terminer par un espace. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
      <assert id="F10-FACTURE-G1.05b-3" test="not(contains($v, '  '))" flag="fatal">[G1.05] L'identifiant de la facture antérieure ne peut pas contenir d'espaces consécutifs. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
      <assert id="F10-FACTURE-G1.05b-4" test="matches($v, $reIdentifiant)" flag="fatal">[G1.05] L'identifiant de la facture antérieure contient des caractères non autorisés. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
    </rule>

    <!-- ===== R14 - rule fusionnée : F10-VENDEUR-G2.19a, F10-VENDEUR-G2.19b, F10-VENDEUR-G2.19c, F10-VENDEUR-G2.19d, F10-VENDEUR-G2.19e, F10-VENDEUR-G2.19f ===== -->
    <rule context="/Report/TransactionsReport/Invoice/Seller/CompanyId">
      <!-- == F10-VENDEUR-G2.19a == -->
      <!-- MODIF FNFE_BETA V1.9.1 : liste dans la variable globale $typesIdentifiantPartie (vendeur et acheteur) ; valeur en défaut dans le message -->
      <assert id="F10-VENDEUR-G2.19a" test="@schemeId = $typesIdentifiantPartie" flag="fatal">[G2.19] Le type d'identifiant du vendeur doit être 0002, 0223, 0227, 0228 ou 0229. Type : '<value-of select="@schemeId"/>'. | Source : Annexe 7 V1.9 G2.19</assert>
      <!-- == F10-VENDEUR-G2.19b - condition du contexte d'origine reportée dans les asserts : @schemeId = '0002' == -->
      <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (SIREN en chiffres ASCII uniquement) ; valeur en défaut dans le message -->
      <assert id="F10-VENDEUR-G2.19b" test="not(@schemeId = '0002') or (matches(., '^[0-9]{9}$'))" flag="fatal">[G2.19] L'identifiant vendeur de type 0002 (SIREN) doit comporter exactement 9 chiffres. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G2.19</assert>
      <!-- == F10-VENDEUR-G2.19c - condition du contexte d'origine reportée dans les asserts : @schemeId = '0223' == -->
      <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
      <assert id="F10-VENDEUR-G2.19c" test="not(@schemeId = '0223') or (string-length(.) &lt;= 18)" flag="fatal">[G2.19] L'identifiant vendeur de type 0223 (UE_HORS_FRANCE) ne peut pas dépasser 18 caractères. Valeur : '<value-of select="."/>' (<value-of select="string-length(.)"/> caractères). | Source : Annexe 7 V1.9 G2.19</assert>
      <!-- == F10-VENDEUR-G2.19d - condition du contexte d'origine reportée dans les asserts : @schemeId = '0227' == -->
      <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
      <assert id="F10-VENDEUR-G2.19d" test="not(@schemeId = '0227') or (string-length(.) &lt;= 18)" flag="fatal">[G2.19] L'identifiant vendeur de type 0227 (HORS_UE) ne peut pas dépasser 18 caractères. Valeur : '<value-of select="."/>' (<value-of select="string-length(.)"/> caractères). | Source : Annexe 7 V1.9 G2.19</assert>
      <!-- == F10-VENDEUR-G2.19e - condition du contexte d'origine reportée dans les asserts : @schemeId = '0228' == -->
      <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
      <assert id="F10-VENDEUR-G2.19e" test="not(@schemeId = '0228') or (string-length(.) = (9, 10))" flag="fatal">[G2.19] L'identifiant vendeur de type 0228 (RIDET) doit comporter 9 ou 10 caractères. Valeur : '<value-of select="."/>' (<value-of select="string-length(.)"/> caractères). | Source : Annexe 7 v1.9 G2.19</assert>
      <!-- == F10-VENDEUR-G2.19f - condition du contexte d'origine reportée dans les asserts : @schemeId = '0229' == -->
      <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
      <assert id="F10-VENDEUR-G2.19f" test="not(@schemeId = '0229') or (string-length(.) = 9)" flag="fatal">[G2.19] L'identifiant vendeur de type 0229 (TAHITI) doit comporter exactement 9 caractères. Valeur : '<value-of select="."/>' (<value-of select="string-length(.)"/> caractères). | Source : Annexe 7 v1.9 G2.19</assert>
    </rule>

    <!-- ===== R15 - F10-VENDEUR-G2.33a ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : valeurs en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/Seller[CompanyId/@schemeId = ('0002','0223')]">
      <assert id="F10-VENDEUR-G2.33a" test="TaxRegistrationId" flag="fatal">[G2.33] L'identifiant TVA du vendeur est obligatoire quand le type d'identifiant est 0002 ou 0223. Identifiant : '<value-of select="CompanyId"/>', type : '<value-of select="CompanyId/@schemeId"/>'. | Source : Annexe 7 V1.9 G2.33</assert>
    </rule>

    <!-- ===== R16 - F10-VENDEUR-G2.33b ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/Seller/TaxRegistrationId">
      <assert id="F10-VENDEUR-G2.33b" test="@qualifyingId = 'VAT'" flag="fatal">[G2.33] Le qualifiant de l'identifiant TVA du vendeur doit être VAT. Qualifiant : '<value-of select="@qualifyingId"/>'. | Source : Annexe 7 V1.9 G2.33</assert>
    </rule>

    <!-- ===== R17 - F10-VENDEUR-G2.01 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/Seller/PostalAddress/CountryId">
      <assert id="F10-VENDEUR-G2.01" test="matches(., '^[A-Z]{2}$')" flag="fatal">[G2.01] Le code pays du vendeur (TT-35) doit être au format ISO 3166 alpha-2 (existence dans le référentiel non contrôlée). Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G2.01</assert>
    </rule>

    <!-- ===== R18 - rule fusionnée : F10-ACHETEUR-G2.19a, F10-ACHETEUR-G2.19b, F10-ACHETEUR-G2.19c, F10-ACHETEUR-G2.19d, F10-ACHETEUR-G2.19e, F10-ACHETEUR-G2.19f ===== -->
    <rule context="/Report/TransactionsReport/Invoice/Buyer/CompanyId">
      <!-- == F10-ACHETEUR-G2.19a == -->
      <!-- MODIF FNFE_BETA V1.9.1 : liste dans la variable globale $typesIdentifiantPartie (vendeur et acheteur) ; valeur en défaut dans le message -->
      <assert id="F10-ACHETEUR-G2.19a" test="@schemeId = $typesIdentifiantPartie" flag="fatal">[G2.19] Le type d'identifiant de l'acheteur doit être 0002, 0223, 0227, 0228 ou 0229. Type : '<value-of select="@schemeId"/>'. | Source : Annexe 7 V1.9 G2.19</assert>
      <!-- == F10-ACHETEUR-G2.19b - condition du contexte d'origine reportée dans les asserts : @schemeId = '0002' == -->
      <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (SIREN en chiffres ASCII uniquement) ; valeur en défaut dans le message -->
      <assert id="F10-ACHETEUR-G2.19b" test="not(@schemeId = '0002') or (matches(., '^[0-9]{9}$'))" flag="fatal">[G2.19] L'identifiant acheteur de type 0002 (SIREN) doit comporter exactement 9 chiffres. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G2.19</assert>
      <!-- == F10-ACHETEUR-G2.19c - condition du contexte d'origine reportée dans les asserts : @schemeId = '0223' == -->
      <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
      <assert id="F10-ACHETEUR-G2.19c" test="not(@schemeId = '0223') or (string-length(.) &lt;= 18)" flag="fatal">[G2.19] L'identifiant acheteur de type 0223 (UE_HORS_FRANCE) ne peut pas dépasser 18 caractères. Valeur : '<value-of select="."/>' (<value-of select="string-length(.)"/> caractères). | Source : Annexe 7 V1.9 G2.19</assert>
      <!-- == F10-ACHETEUR-G2.19d - condition du contexte d'origine reportée dans les asserts : @schemeId = '0227' == -->
      <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
      <assert id="F10-ACHETEUR-G2.19d" test="not(@schemeId = '0227') or (string-length(.) &lt;= 18)" flag="fatal">[G2.19] L'identifiant acheteur de type 0227 (HORS_UE) ne peut pas dépasser 18 caractères. Valeur : '<value-of select="."/>' (<value-of select="string-length(.)"/> caractères). | Source : Annexe 7 V1.9 G2.19</assert>
      <!-- == F10-ACHETEUR-G2.19e - condition du contexte d'origine reportée dans les asserts : @schemeId = '0228' == -->
      <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
      <assert id="F10-ACHETEUR-G2.19e" test="not(@schemeId = '0228') or (string-length(.) = (9, 10))" flag="fatal">[G2.19] L'identifiant acheteur de type 0228 (RIDET) doit comporter 9 ou 10 caractères. Valeur : '<value-of select="."/>' (<value-of select="string-length(.)"/> caractères). | Source : Annexe 7 v1.9 G2.19</assert>
      <!-- == F10-ACHETEUR-G2.19f - condition du contexte d'origine reportée dans les asserts : @schemeId = '0229' == -->
      <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
      <assert id="F10-ACHETEUR-G2.19f" test="not(@schemeId = '0229') or (string-length(.) = 9)" flag="fatal">[G2.19] L'identifiant acheteur de type 0229 (TAHITI) doit comporter exactement 9 caractères. Valeur : '<value-of select="."/>' (<value-of select="string-length(.)"/> caractères). | Source : Annexe 7 v1.9 G2.19</assert>
    </rule>

    <!-- ===== R19 - F10-ACHETEUR-G2.33a ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : valeurs en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/Buyer[CompanyId/@schemeId = ('0002','0223')]">
      <assert id="F10-ACHETEUR-G2.33a" test="TaxRegistrationId" flag="fatal">[G2.33] L'identifiant TVA de l'acheteur est obligatoire quand le type d'identifiant est 0002 ou 0223. Identifiant : '<value-of select="CompanyId"/>', type : '<value-of select="CompanyId/@schemeId"/>'. | Source : Annexe 7 V1.9 G2.33</assert>
    </rule>

    <!-- ===== R20 - F10-ACHETEUR-G2.33b ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/Buyer/TaxRegistrationId">
      <assert id="F10-ACHETEUR-G2.33b" test="@qualifyingId = 'VAT'" flag="fatal">[G2.33] Le qualifiant de l'identifiant TVA de l'acheteur doit être VAT. Qualifiant : '<value-of select="@qualifyingId"/>'. | Source : Annexe 7 V1.9 G2.33</assert>
    </rule>

    <!-- ===== R21 - F10-ACHETEUR-G2.01 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/Buyer/PostalAddress/CountryId">
      <assert id="F10-ACHETEUR-G2.01" test="matches(., '^[A-Z]{2}$')" flag="fatal">[G2.01] Le code pays de l'acheteur (TT-39) doit être au format ISO 3166 alpha-2 (existence dans le référentiel non contrôlée). Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G2.01</assert>
    </rule>

    <!-- ===== R22 - F10-LIVRAISON-G1.09 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/Delivery/Date">
      <assert id="F10-LIVRAISON-G1.09-1" test="matches(., $reDate)" flag="fatal">[G1.09] La date de livraison doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert id="F10-LIVRAISON-G1.09-2" test="not(matches(., $reDate)) or (xs:integer(substring(., 1, 4)) &gt;= 2000 and xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal">[G1.36] L'année de la date de livraison doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>

    <!-- ===== R23 - F10-LIVRAISON-G2.01 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/Delivery/Location/CountryId">
      <assert id="F10-LIVRAISON-G2.01" test="matches(., '^[A-Z]{2}$')" flag="fatal">[G2.01] Le code pays du lieu de livraison (TT-44) doit être au format ISO 3166 alpha-2 (existence dans le référentiel non contrôlée). Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G2.01</assert>
    </rule>

    <!-- ===== R24 - F10-PERIODE-FAC-G1.09a ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/InvoicePeriod/StartDate">
      <assert id="F10-PERIODE-FAC-G1.09a-1" test="matches(., $reDate)" flag="fatal">[G1.09] La date de début de période de facturation doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert id="F10-PERIODE-FAC-G1.09a-2" test="not(matches(., $reDate)) or (xs:integer(substring(., 1, 4)) &gt;= 2000 and xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal">[G1.36] L'année de la date de début de période de facturation doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>

    <!-- ===== R25 - F10-PERIODE-FAC-G1.09b ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/InvoicePeriod/EndDate">
      <assert id="F10-PERIODE-FAC-G1.09b-1" test="matches(., $reDate)" flag="fatal">[G1.09] La date de fin de période de facturation doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert id="F10-PERIODE-FAC-G1.09b-2" test="not(matches(., $reDate)) or (xs:integer(substring(., 1, 4)) &gt;= 2000 and xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal">[G1.36] L'année de la date de fin de période de facturation doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>

    <!-- ===== R26 - F10-PERIODE-FAC-G6.20 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : comparaison uniquement si les deux dates sont au format AAAAMMJJ (sinon G1.09 signale déjà l'erreur,
       et la comparaison de chaînes n'aurait pas de sens) ; dates en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/InvoicePeriod[matches(StartDate, $reDate) and matches(EndDate, $reDate)]">
      <assert id="F10-PERIODE-FAC-G6.20" test="EndDate &gt;= StartDate" flag="fatal">[G6.20] La date de fin de période de facturation ne peut pas être antérieure à la date de début. Début : '<value-of select="StartDate"/>', fin : '<value-of select="EndDate"/>'. | Source : Annexe 7 v1.9 G6.20</assert>
    </rule>

    <!-- ===== R27 - F10-REMISE-G2.31 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : liste dans la variable globale $categoriesTVA, liste du message générée depuis la variable ; valeur en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/AllowanceCharge/TaxCategoryCode">
      <assert id="F10-REMISE-G2.31" test=". = $categoriesTVA" flag="fatal">[G2.31] Le code de catégorie TVA des remises/charges doit appartenir à UNTDID 5305 (<value-of select="string-join($categoriesTVA, ', ')"/>). Code : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G2.31</assert>
    </rule>

    <!-- ===== R28 - F10-REMISE-G1.24 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : liste des taux dans la variable globale $tauxTVA (5 copies auparavant) ; comparaison en xs:decimal au lieu de number() ; valeur en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/AllowanceCharge/TaxPercent">
      <assert id="F10-REMISE-G1.24" test=". castable as xs:decimal and xs:decimal(.) = $tauxTVA" flag="fatal">[G1.24] Le taux de TVA des remises/charges n'est pas dans la liste autorisée. Taux : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.24</assert>
    </rule>

    <!-- ===== R29 - F10-REMISE-G1.14 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; (le nom de balise seul ne distingue pas les montants homonymes) ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/AllowanceCharge/Amount">
      <assert id="F10-REMISE-G1.14-1" test="matches(., $reMontant2)" flag="fatal">[G1.14] Le montant de la remise ou de la charge au niveau document (TT-45 / TT-48) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert id="F10-REMISE-G1.14-2" test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal">[G1.14] Le montant de la remise ou de la charge au niveau document (TT-45 / TT-48) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>

    <!-- ===== R30 - F10-TOTAL-G1.14a ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; (le nom de balise seul ne distingue pas les montants homonymes) ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/MonetaryTotal/TaxExclusiveAmount">
      <assert id="F10-TOTAL-G1.14a-1" test="matches(., $reMontant2)" flag="fatal">[G1.14] Le montant total hors TVA de la facture (TT-51) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert id="F10-TOTAL-G1.14a-2" test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal">[G1.14] Le montant total hors TVA de la facture (TT-51) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>

    <!-- ===== R31 - F10-TOTAL-TAXAMOUNT ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; ; valeurs en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/MonetaryTotal/TaxAmount">
      <assert id="F10-TOTAL-TAXAMOUNT-1" test="@CurrencyCode = 'EUR'" flag="fatal">[G6.23] Le montant total de TVA de la facture (TT-52) doit être exprimé en euros. Devise (TT-202) : '<value-of select="@CurrencyCode"/>'. | Source : Annexe 7 V1.9 G6.23</assert>
      <assert id="F10-TOTAL-TAXAMOUNT-2" test="matches(., $reMontant2)" flag="fatal">[G1.14] Le montant total de TVA de la facture (TT-52) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert id="F10-TOTAL-TAXAMOUNT-3" test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal">[G1.14] Le montant total de TVA de la facture (TT-52) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>

    <!-- ===== R32 - F10-TVA-G2.31 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : liste dans la variable globale $categoriesTVA, liste du message générée depuis la variable ; valeur en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/TaxSubTotal/TaxCategory/Code">
      <assert id="F10-TVA-G2.31" test=". = $categoriesTVA" flag="fatal">[G2.31] Le code de catégorie TVA doit appartenir à UNTDID 5305 (<value-of select="string-join($categoriesTVA, ', ')"/>). TT-56 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G2.31</assert>
    </rule>

    <!-- ===== R33 - F10-TVA-G1.24 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : liste des taux dans la variable globale $tauxTVA (5 copies auparavant) ; comparaison en xs:decimal au lieu de number() ; valeur en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/TaxSubTotal/TaxCategory/Percent">
      <assert id="F10-TVA-G1.24" test=". castable as xs:decimal and xs:decimal(.) = $tauxTVA" flag="fatal">[G1.24] Le taux de TVA n'est pas dans la liste autorisée. Taux : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.24</assert>
    </rule>

    <!-- ===== R34 - F10-TVA-G1.40 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : valeurs en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/TaxSubTotal[TaxCategory/Code = 'E']">
      <assert id="F10-TVA-G1.40" test="TaxCategory/TaxExemptionReasonCode and TaxCategory/TaxExemptionReason" flag="fatal">[G1.40] Le code et le libellé du motif d'exonération sont obligatoires quand le code de catégorie TVA est "E". TT-59 : '<value-of select="TaxCategory/TaxExemptionReasonCode"/>', TT-58 : '<value-of select="TaxCategory/TaxExemptionReason"/>'. | Source : Annexe 7 V1.9 G1.40</assert>
    </rule>

    <!-- ===== R35 - F10-TVA-G1.14a ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; (le nom de balise seul ne distingue pas les montants homonymes) ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/TaxSubTotal/TaxableAmount">
      <assert id="F10-TVA-G1.14a-1" test="matches(., $reMontant2)" flag="fatal">[G1.14] La base d'imposition du type de TVA (TT-54) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert id="F10-TVA-G1.14a-2" test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal">[G1.14] La base d'imposition du type de TVA (TT-54) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>

    <!-- ===== R36 - F10-TVA-G1.14b ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; (le nom de balise seul ne distingue pas les montants homonymes) ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/TaxSubTotal/TaxAmount">
      <assert id="F10-TVA-G1.14b-1" test="matches(., $reMontant2)" flag="fatal">[G1.14] Le montant de TVA du type de TVA (TT-55) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert id="F10-TVA-G1.14b-2" test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal">[G1.14] Le montant de TVA du type de TVA (TT-55) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>

    <!-- ===== R37 - F10-LIGNE-G1.09a ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/Line/InvoicePeriod/StartDate">
      <assert id="F10-LIGNE-G1.09a-1" test="matches(., $reDate)" flag="fatal">[G1.09] La date de début de période de ligne doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert id="F10-LIGNE-G1.09a-2" test="not(matches(., $reDate)) or (xs:integer(substring(., 1, 4)) &gt;= 2000 and xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal">[G1.36] L'année de la date de début de période de ligne doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>

    <!-- ===== R38 - F10-LIGNE-G1.09b ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/Line/InvoicePeriod/EndDate">
      <assert id="F10-LIGNE-G1.09b-1" test="matches(., $reDate)" flag="fatal">[G1.09] La date de fin de période de ligne doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert id="F10-LIGNE-G1.09b-2" test="not(matches(., $reDate)) or (xs:integer(substring(., 1, 4)) &gt;= 2000 and xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal">[G1.36] L'année de la date de fin de période de ligne doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>

    <!-- ===== R39 - F10-LIGNE-G6.20 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : comparaison uniquement si les deux dates sont au format AAAAMMJJ (sinon G1.09 signale déjà l'erreur,
       et la comparaison de chaînes n'aurait pas de sens) ; dates en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/Line/InvoicePeriod[matches(StartDate, $reDate) and matches(EndDate, $reDate)]">
      <assert id="F10-LIGNE-G6.20" test="EndDate &gt;= StartDate" flag="fatal">[G6.20] La date de fin de période de facturation de ligne ne peut pas être antérieure à la date de début. Début : '<value-of select="StartDate"/>', fin : '<value-of select="EndDate"/>'. | Source : Annexe 7 v1.9 G6.20</assert>
    </rule>

    <!-- ===== R40 - F10-LIGNE-G2.01 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/Line/Delivery/Location/CountryId">
      <assert id="F10-LIGNE-G2.01" test="matches(., '^[A-Z]{2}$')" flag="fatal">[G2.01] Le code pays du lieu de livraison de la ligne (TT-307) doit être au format ISO 3166 alpha-2 (existence dans le référentiel non contrôlée). Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G2.01</assert>
    </rule>

    <!-- ===== R41 - F10-LIGNE-G1.14 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; (le nom de balise seul ne distingue pas les montants homonymes) ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/Line/AllowanceCharge/Amount">
      <assert id="F10-LIGNE-G1.14-1" test="matches(., $reMontant2)" flag="fatal">[G1.14] Le montant de la remise ou de la charge de ligne (TT-67 / TT-68) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert id="F10-LIGNE-G1.14-2" test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal">[G1.14] Le montant de la remise ou de la charge de ligne (TT-67 / TT-68) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>

    <!-- ===== R42 - F10-LIGNE-G1.15 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] ; libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/Line/BilledQuantity">
      <assert id="F10-LIGNE-G1.15-1" test="matches(., '^-?[0-9]+(\.[0-9]{1,4})?$')" flag="fatal">[G1.15] La quantité facturée (TT-62) doit comporter au maximum 4 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.15</assert>
      <assert id="F10-LIGNE-G1.15-2" test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal">[G1.15] La quantité facturée (TT-62) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.15</assert>
    </rule>

    <!-- ===== R43 - F10-LIGNE-G1.16a ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $rePrix6) ; libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/Line/Price/PriceAmount">
      <assert id="F10-LIGNE-G1.16a-1" test="matches(., $rePrix6)" flag="fatal">[G1.16] Le prix net de l'article (TT-69) doit comporter au maximum 6 décimales, sans signe négatif, avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.16</assert>
      <assert id="F10-LIGNE-G1.16a-2" test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal">[G1.16] Le prix net de l'article (TT-69) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.16</assert>
    </rule>

    <!-- ===== R44 - F10-LIGNE-G1.16b ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $rePrix6) ; libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/Line/Price/AllowanceChargeAmount">
      <assert id="F10-LIGNE-G1.16b-1" test="matches(., $rePrix6)" flag="fatal">[G1.16] Le rabais sur le prix de l'article (TT-70) doit comporter au maximum 6 décimales, sans signe négatif, avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.16</assert>
      <assert id="F10-LIGNE-G1.16b-2" test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal">[G1.16] Le rabais sur le prix de l'article (TT-70) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.16</assert>
    </rule>

    <!-- ===== R45 - F10-LIGNE-G1.16c ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $rePrix6) ; libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/Line/Price/AllowanceChargeBaseAmount">
      <assert id="F10-LIGNE-G1.16c-1" test="matches(., $rePrix6)" flag="fatal">[G1.16] Le prix brut de l'article (TT-71) doit comporter au maximum 6 décimales, sans signe négatif, avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.16</assert>
      <assert id="F10-LIGNE-G1.16c-2" test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal">[G1.16] Le prix brut de l'article (TT-71) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.16</assert>
    </rule>

    <!-- ===== R46 - F10-LIGNE-G1.55 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : calcul en xs:decimal au lieu de number() (double) ; \d remplacé par [0-9] (variable globale $rePrix6) ; valeurs en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Invoice/Line/Price[PriceAmount and AllowanceChargeAmount and AllowanceChargeBaseAmount]">
      <let name="prixValides" value="every $m in (PriceAmount, AllowanceChargeAmount, AllowanceChargeBaseAmount) satisfies (matches(string($m), $rePrix6) and string-length(translate(string($m), '.', '')) &lt;= 19)"/>
      <assert id="F10-LIGNE-G1.55" test="not($prixValides) or abs(xs:decimal(PriceAmount[1]) - (xs:decimal(AllowanceChargeBaseAmount[1]) - xs:decimal(AllowanceChargeAmount[1]))) le 0.01" flag="fatal">[G1.55] Le prix net doit être égal au prix brut diminué du rabais (tolérance 0,01). Prix net (TT-69) : '<value-of select="PriceAmount"/>', prix brut (TT-71) : '<value-of select="AllowanceChargeBaseAmount"/>', rabais (TT-70) : '<value-of select="AllowanceChargeAmount"/>'. | Source : Annexe 7 V1.9 G1.55</assert>
    </rule>

    <!-- ===== R47 - F10-LIGNE-G1.09c ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/Line/ReferencedDocument/IssueDate">
      <assert id="F10-LIGNE-G1.09c-1" test="matches(., $reDate)" flag="fatal">[G1.09] La date de la facture antérieure à la ligne doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert id="F10-LIGNE-G1.09c-2" test="not(matches(., $reDate)) or (xs:integer(substring(., 1, 4)) &gt;= 2000 and xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal">[G1.36] L'année de la date de la facture antérieure à la ligne doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>

    <!-- ===== R48 - F10-LIGNE-G1.05 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : regex dans la variable globale $reIdentifiant (partagée avec G1.104) ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/Line/ReferencedDocument/ID">
      <let name="v" value="string(.)"/>
      <assert id="F10-LIGNE-G1.05-1" test="string-length($v) &lt;= 35" flag="fatal">[G1.05] L'identifiant de la facture antérieure à la ligne ne peut pas dépasser 35 caractères. Valeur : '<value-of select="$v"/>' (<value-of select="string-length($v)"/> caractères). | Source : Annexe 7 V1.9 G1.05</assert>
      <assert id="F10-LIGNE-G1.05-2" test="not(starts-with($v, ' ') or ends-with($v, ' '))" flag="fatal">[G1.05] L'identifiant de la facture antérieure à la ligne ne peut pas commencer ni terminer par un espace. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
      <assert id="F10-LIGNE-G1.05-3" test="not(contains($v, '  '))" flag="fatal">[G1.05] L'identifiant de la facture antérieure à la ligne ne peut pas contenir d'espaces consécutifs. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
      <assert id="F10-LIGNE-G1.05-4" test="matches($v, $reIdentifiant)" flag="fatal">[G1.05] L'identifiant de la facture antérieure à la ligne contient des caractères non autorisés. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
    </rule>

    <!-- ===== R49 - F10-TRANSAC-G1.09 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Transactions/Date">
      <assert id="F10-TRANSAC-G1.09-1" test="matches(., $reDate)" flag="fatal">[G1.09] La date des transactions doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert id="F10-TRANSAC-G1.09-2" test="not(matches(., $reDate)) or (xs:integer(substring(., 1, 4)) &gt;= 2000 and xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal">[G1.36] L'année de la date des transactions doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>

    <!-- ===== R50 - F10-TRANSAC-G1.68 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Transactions/CategoryCode">
      <assert id="F10-TRANSAC-G1.68" test=". = ('TLB1','TPS1','TNT1','TMA1')" flag="fatal">[G1.68] La catégorie de transactions doit être TLB1, TPS1, TNT1 ou TMA1. TT-81 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.68</assert>
    </rule>

    <!-- ===== R51 - F10-TRANSAC-P1.11 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : liste dans la variable globale $codesExigibilite (factures et transactions) ; valeur en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Transactions/TaxDueDateTypeCode">
      <assert id="F10-TRANSAC-P1.11" test=". = $codesExigibilite" flag="fatal">[P1.11] Le code d'exigibilité de la TVA doit appartenir à UNTDID 2475 (5, 29, 72) ou UNTDID 2005 (3, 35, 432). TT-80 : '<value-of select="."/>'. | Source : Annexe 7 V1.9 P1.11</assert>
    </rule>

    <!-- ===== R52 - F10-TRANSAC-G1.24b ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : liste des taux dans la variable globale $tauxTVA (5 copies auparavant) ; comparaison en xs:decimal au lieu de number() ; valeur en défaut dans le message -->
    <rule context="/Report/TransactionsReport/Transactions/TaxSubtotal/TaxPercent">
      <assert id="F10-TRANSAC-G1.24b" test=". castable as xs:decimal and xs:decimal(.) = $tauxTVA" flag="fatal">[G1.24] Le taux de TVA des transactions n'est pas dans la liste autorisée. Taux : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.24</assert>
    </rule>

    <!-- ===== R53 - F10-TRANSAC-G1.14a ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; (le nom de balise seul ne distingue pas les montants homonymes) ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Transactions/TaxExclusiveAmount">
      <assert id="F10-TRANSAC-G1.14a-1" test="matches(., $reMontant2)" flag="fatal">[G1.14] Le montant total HT des transactions (TT-82) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert id="F10-TRANSAC-G1.14a-2" test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal">[G1.14] Le montant total HT des transactions (TT-82) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>

    <!-- ===== R54 - F10-TRANSAC-G1.14b ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; (le nom de balise seul ne distingue pas les montants homonymes) ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Transactions/TaxTotal">
      <assert id="F10-TRANSAC-G1.14b-1" test="matches(., $reMontant2)" flag="fatal">[G1.14] Le montant total de TVA des transactions (TT-83) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert id="F10-TRANSAC-G1.14b-2" test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal">[G1.14] Le montant total de TVA des transactions (TT-83) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>

    <!-- ===== R55 - F10-TRANSAC-G1.14c ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; (le nom de balise seul ne distingue pas les montants homonymes) ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Transactions/TaxSubtotal/TaxableAmount">
      <assert id="F10-TRANSAC-G1.14c-1" test="matches(., $reMontant2)" flag="fatal">[G1.14] La base d'imposition des transactions (TT-87) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert id="F10-TRANSAC-G1.14c-2" test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal">[G1.14] La base d'imposition des transactions (TT-87) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>

    <!-- ===== R56 - F10-TRANSAC-G1.14d ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant2) ; libellé et numéro TT au lieu de &lt;name/&gt; (le nom de balise seul ne distingue pas les montants homonymes) ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Transactions/TaxSubtotal/TaxTotal">
      <assert id="F10-TRANSAC-G1.14d-1" test="matches(., $reMontant2)" flag="fatal">[G1.14] Le montant de TVA des transactions par taux (TT-88) doit comporter au maximum 2 décimales avec un séparateur point. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
      <assert id="F10-TRANSAC-G1.14d-2" test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal">[G1.14] Le montant de TVA des transactions par taux (TT-88) ne peut pas dépasser 19 chiffres hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.14</assert>
    </rule>

    <!-- ===== R57 - F10-TRANSAC-G1.53 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : calculs en xs:decimal au lieu de number() (double), même correction que F10-TOTAL-G1.53 ; \d remplacé par [0-9] (variable globale $reMontant2) -->
    <rule context="/Report/TransactionsReport/Transactions">
      <let name="amountsHTValides" value="every $m in (TaxExclusiveAmount, TaxSubtotal/TaxableAmount) satisfies (matches(string($m), $reMontant2) and string-length(translate(string($m), '.', '')) &lt;= 19)"/>
      <let name="amountsTVAValides" value="every $m in (TaxTotal, TaxSubtotal/TaxTotal) satisfies (matches(string($m), $reMontant2) and string-length(translate(string($m), '.', '')) &lt;= 19)"/>
      <let name="totalHT" value="if ($amountsHTValides) then xs:decimal((TaxExclusiveAmount)[1]) else ()"/>
      <let name="sommeBasesHT" value="if ($amountsHTValides) then sum(for $m in TaxSubtotal/TaxableAmount return xs:decimal($m)) else ()"/>
      <let name="totalTVA" value="if ($amountsTVAValides) then xs:decimal((TaxTotal)[1]) else ()"/>
      <let name="sommeTVA" value="if ($amountsTVAValides) then sum(for $m in TaxSubtotal/TaxTotal return xs:decimal($m)) else ()"/>
      <let name="toleranceHT" value="0.01 * count(TaxSubtotal/TaxableAmount)"/>
      <let name="toleranceTVA" value="0.01 * count(TaxSubtotal/TaxTotal)"/>
      <assert id="F10-TRANSAC-G1.53-1" test="empty($totalHT) or abs($totalHT - $sommeBasesHT) le $toleranceHT" flag="fatal">[G1.53] TaxExclusiveAmount (<value-of select="$totalHT"/>) doit être égal à la somme TaxableAmount (<value-of select="$sommeBasesHT"/>), avec une tolérance de 0,01 EUR par montant HT additionné (<value-of select="$toleranceHT"/>). Date (TT-77) : '<value-of select="Date"/>', catégorie (TT-81) : '<value-of select="CategoryCode"/>'. | Source : Annexe 7 V1.9 G1.53</assert>
      <assert id="F10-TRANSAC-G1.53-2" test="not(TransactionsCurrency = 'EUR') or empty($totalTVA) or abs($totalTVA - $sommeTVA) le $toleranceTVA" flag="fatal">[G1.53] TaxTotal (<value-of select="$totalTVA"/>) doit être égal à la somme TaxSubtotal/TaxTotal (<value-of select="$sommeTVA"/>), avec une tolérance de 0,01 EUR par montant TVA additionné (<value-of select="$toleranceTVA"/>). Date (TT-77) : '<value-of select="Date"/>', catégorie (TT-81) : '<value-of select="CategoryCode"/>'. | Source : Annexe 7 V1.9 G1.53</assert>
    </rule>

    <!-- ===== R58 - F10-TX-DEVISE-G1.10 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : libellé et numéro TT au lieu de &lt;name/&gt; (calculé selon le contexte, la rule ayant deux contextes) ;
       ajout du contrôle d'existence du code devise dans la liste ISO 4217 de la norme (variable globale $currencyCodes, EN16931 V1.3.17),
       le message de format ne mentionne donc plus "existence dans le référentiel non contrôlée" ; valeur en défaut dans les messages -->
    <rule context="/Report/TransactionsReport/Invoice/CurrencyCode |                    /Report/TransactionsReport/Transactions/TransactionsCurrency">
      <let name="libelle" value="if (self::TransactionsCurrency) then 'Le code devise des transactions (TT-78)' else 'Le code devise de la facture (TT-22)'"/>
      <assert id="F10-TX-DEVISE-G1.10-1" test="matches(., '^[A-Z]{3}$')" flag="fatal">[G1.10] <value-of select="$libelle"/> doit respecter le format ISO 4217 (3 lettres majuscules). Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.10</assert>
      <assert id="F10-TX-DEVISE-G1.10-2" test="not(matches(., '^[A-Z]{3}$')) or . = $currencyCodes" flag="fatal">[G1.10] <value-of select="$libelle"/> n'est pas un code de devise de la liste ISO 4217 (liste EN16931 V1.3.17). Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.10 ; EN16931 V1.3.17, liste ISO 4217</assert>
    </rule>
  </pattern>


  <!-- FNFE_BETA V1.9.1 OPT : pattern regroupé 3/3 - Rapport de paiements : période, factures, encaissements -->
  <pattern id="F10-PAIEMENTS">

    <!-- ===== R1 - F10-PERIODE-PMT-G1.09a ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
    <rule context="/Report/PaymentsReport/ReportPeriod/StartDate">
      <assert id="F10-PERIODE-PMT-G1.09a-1" test="matches(., $reDate)" flag="fatal">[G1.09] La date de début de période de paiements doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert id="F10-PERIODE-PMT-G1.09a-2" test="not(matches(., $reDate)) or (xs:integer(substring(., 1, 4)) &gt;= 2000 and xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal">[G1.36] L'année de la date de début de période de paiements doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>

    <!-- ===== R2 - F10-PERIODE-PMT-G1.09b ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
    <rule context="/Report/PaymentsReport/ReportPeriod/EndDate">
      <assert id="F10-PERIODE-PMT-G1.09b-1" test="matches(., $reDate)" flag="fatal">[G1.09] La date de fin de période de paiements doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert id="F10-PERIODE-PMT-G1.09b-2" test="not(matches(., $reDate)) or (xs:integer(substring(., 1, 4)) &gt;= 2000 and xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal">[G1.36] L'année de la date de fin de période de paiements doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>

    <!-- ===== R3 - F10-PERIODE-PMT-G6.25 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : comparaison uniquement si les deux dates sont au format AAAAMMJJ (sinon G1.09 signale déjà l'erreur,
       et la comparaison de chaînes n'aurait pas de sens) ; dates en défaut dans le message -->
    <rule context="/Report/PaymentsReport/ReportPeriod[matches(StartDate, $reDate) and matches(EndDate, $reDate)]">
      <assert id="F10-PERIODE-PMT-G6.25" test="EndDate &gt; StartDate" flag="fatal">[G6.25] La date de fin de période de paiements ne peut pas être antérieure ou égale à la date de début. Début : '<value-of select="StartDate"/>', fin : '<value-of select="EndDate"/>'. | Source : Annexe 7 V1.9 G6.25</assert>
    </rule>

    <!-- ===== R4 - F10-PMT-FACTURE-G1.05 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : regex dans la variable globale $reIdentifiant (partagée avec G1.104) ; valeur en défaut dans les messages -->
    <rule context="/Report/PaymentsReport/Invoice/InvoiceID">
      <let name="v" value="string(.)"/>
      <assert id="F10-PMT-FACTURE-G1.05-1" test="string-length($v) &lt;= 35" flag="fatal">[G1.05] L'identifiant de facture dans le rapport de paiements ne peut pas dépasser 35 caractères. Valeur : '<value-of select="$v"/>' (<value-of select="string-length($v)"/> caractères). | Source : Annexe 7 V1.9 G1.05</assert>
      <assert id="F10-PMT-FACTURE-G1.05-2" test="not(starts-with($v, ' ') or ends-with($v, ' '))" flag="fatal">[G1.05] L'identifiant de facture dans le rapport de paiements ne peut pas commencer ni terminer par un espace. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
      <assert id="F10-PMT-FACTURE-G1.05-3" test="not(contains($v, '  '))" flag="fatal">[G1.05] L'identifiant de facture dans le rapport de paiements ne peut pas contenir d'espaces consécutifs. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
      <assert id="F10-PMT-FACTURE-G1.05-4" test="matches($v, $reIdentifiant)" flag="fatal">[G1.05] L'identifiant de facture dans le rapport de paiements contient des caractères non autorisés. Valeur : '<value-of select="$v"/>'. | Source : Annexe 7 V1.9 G1.05</assert>
    </rule>

    <!-- ===== R5 - F10-PMT-FACTURE-G1.09 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
    <rule context="/Report/PaymentsReport/Invoice/IssueDate">
      <assert id="F10-PMT-FACTURE-G1.09-1" test="matches(., $reDate)" flag="fatal">[G1.09] La date d'émission de facture dans le rapport de paiements doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert id="F10-PMT-FACTURE-G1.09-2" test="not(matches(., $reDate)) or (xs:integer(substring(., 1, 4)) &gt;= 2000 and xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal">[G1.36] L'année de la date d'émission de facture dans le rapport de paiements doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>

    <!-- ===== R6 - F10-PMT-ENCAISSEMENT-G1.09 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
    <rule context="/Report/PaymentsReport/Invoice/Payment/Date">
      <assert id="F10-PMT-ENCAISSEMENT-G1.09-1" test="matches(., $reDate)" flag="fatal">[G1.09] La date d'encaissement doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert id="F10-PMT-ENCAISSEMENT-G1.09-2" test="not(matches(., $reDate)) or (xs:integer(substring(., 1, 4)) &gt;= 2000 and xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal">[G1.36] L'année de la date d'encaissement doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>

    <!-- ===== R7 - F10-PMT-ENCAISSEMENT-G1.24 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : liste des taux dans la variable globale $tauxTVA (5 copies auparavant) ; comparaison en xs:decimal au lieu de number() ; valeur en défaut dans le message -->
    <rule context="/Report/PaymentsReport/Invoice/Payment/SubTotals/TaxPercent">
      <assert id="F10-PMT-ENCAISSEMENT-G1.24" test=". castable as xs:decimal and xs:decimal(.) = $tauxTVA" flag="fatal">[G1.24] Le taux de TVA dans le rapport de paiements n'est pas dans la liste autorisée. Taux : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.24</assert>
    </rule>

    <!-- ===== R8 - F10-PMT-ENCAISSEMENT-G6.27a ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
    <rule context="/Report/PaymentsReport/Invoice/Payment/SubTotals[CurrencyCode]">
      <assert id="F10-PMT-ENCAISSEMENT-G6.27a" test="not(matches(CurrencyCode, '^[A-Z]{3}$')) or CurrencyCode = 'EUR'" flag="fatal">[G6.27] Le montant encaissé doit être exprimé en euros. TT-94 : '<value-of select="CurrencyCode"/>'. | Source : Annexe 7 V1.9 G6.27</assert>
    </rule>

    <!-- ===== R9 - F10-PMT-ENCAISSEMENT-G7.07 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant6) ; libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans les messages -->
    <rule context="/Report/PaymentsReport/Invoice/Payment/SubTotals/Amount">
      <assert id="F10-PMT-ENCAISSEMENT-G7.07-1" test="matches(., $reMontant6)" flag="fatal">[G7.07] Le montant encaissé (TT-95) doit comporter au maximum 6 décimales avec un séparateur point (signe négatif autorisé). Valeur : '<value-of select="."/>'. | Source : Annexe 7 v1.9 G7.07</assert>
      <assert id="F10-PMT-ENCAISSEMENT-G7.07-2" test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal">[G7.07] Le montant encaissé (TT-95) ne peut pas dépasser 19 caractères, signe négatif compris, hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 v1.9 G7.07</assert>
    </rule>

    <!-- ===== R10 - F10-PMT-AGREGE-G1.09 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reDate) ; année convertie en xs:integer au lieu de number() ; valeur en défaut dans les messages -->
    <rule context="/Report/PaymentsReport/Transactions/Payment/Date">
      <assert id="F10-PMT-AGREGE-G1.09-1" test="matches(., $reDate)" flag="fatal">[G1.09] La date d'encaissement agrégé doit être au format AAAAMMJJ. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.09</assert>
      <assert id="F10-PMT-AGREGE-G1.09-2" test="not(matches(., $reDate)) or (xs:integer(substring(., 1, 4)) &gt;= 2000 and xs:integer(substring(., 1, 4)) &lt;= 2099)" flag="fatal">[G1.36] L'année de la date d'encaissement agrégé doit être comprise entre 2000 et 2099. Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.36</assert>
    </rule>

    <!-- ===== R11 - F10-PMT-AGREGE-G1.24 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : liste des taux dans la variable globale $tauxTVA (5 copies auparavant) ; comparaison en xs:decimal au lieu de number() ; valeur en défaut dans le message -->
    <rule context="/Report/PaymentsReport/Transactions/Payment/SubTotals/TaxPercent">
      <assert id="F10-PMT-AGREGE-G1.24" test=". castable as xs:decimal and xs:decimal(.) = $tauxTVA" flag="fatal">[G1.24] Le taux de TVA de l'encaissement agrégé n'est pas dans la liste autorisée. Taux : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.24</assert>
    </rule>

    <!-- ===== R12 - F10-PMT-AGREGE-G6.27b ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : valeur en défaut dans le message -->
    <rule context="/Report/PaymentsReport/Transactions/Payment/SubTotals[CurrencyCode]">
      <assert id="F10-PMT-AGREGE-G6.27b" test="not(matches(CurrencyCode, '^[A-Z]{3}$')) or CurrencyCode = 'EUR'" flag="fatal">[G6.27] Le montant encaissé agrégé doit être exprimé en euros. TT-98 : '<value-of select="CurrencyCode"/>'. | Source : Annexe 7 V1.9 G6.27</assert>
    </rule>

    <!-- ===== R13 - F10-PMT-AGREGE-G7.07 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : \d remplacé par [0-9] (variable globale $reMontant6) ; libellé et numéro TT au lieu de &lt;name/&gt; ; valeur en défaut dans les messages -->
    <rule context="/Report/PaymentsReport/Transactions/Payment/SubTotals/Amount">
      <assert id="F10-PMT-AGREGE-G7.07-1" test="matches(., $reMontant6)" flag="fatal">[G7.07] Le montant encaissé agrégé (TT-99) doit comporter au maximum 6 décimales avec un séparateur point (signe négatif autorisé). Valeur : '<value-of select="."/>'. | Source : Annexe 7 v1.9 G7.07</assert>
      <assert id="F10-PMT-AGREGE-G7.07-2" test="string-length(translate(., '.', '')) &lt;= 19" flag="fatal">[G7.07] Le montant encaissé agrégé (TT-99) ne peut pas dépasser 19 caractères, signe négatif compris, hors séparateur. Valeur : '<value-of select="."/>'. | Source : Annexe 7 v1.9 G7.07</assert>
    </rule>

    <!-- ===== R14 - F10-PMT-DEVISE-G1.10 ===== -->
    <!-- MODIF FNFE_BETA V1.9.1 : libellé et numéro TT au lieu de &lt;name/&gt; (calculé selon le contexte, la rule ayant deux contextes) ;
       ajout du contrôle d'existence du code devise dans la liste ISO 4217 de la norme (variable globale $currencyCodes, EN16931 V1.3.17),
       le message de format ne mentionne donc plus "existence dans le référentiel non contrôlée" ; valeur en défaut dans les messages -->
    <rule context="/Report/PaymentsReport/Invoice/Payment/SubTotals/CurrencyCode |                    /Report/PaymentsReport/Transactions/Payment/SubTotals/CurrencyCode">
      <let name="libelle" value="if (ancestor::Transactions) then 'Le code devise de l''encaissement agrégé (TT-98)' else 'Le code devise de l''encaissement (TT-94)'"/>
      <assert id="F10-PMT-DEVISE-G1.10-1" test="matches(., '^[A-Z]{3}$')" flag="fatal">[G1.10] <value-of select="$libelle"/> doit respecter le format ISO 4217 (3 lettres majuscules). Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.10</assert>
      <assert id="F10-PMT-DEVISE-G1.10-2" test="not(matches(., '^[A-Z]{3}$')) or . = $currencyCodes" flag="fatal">[G1.10] <value-of select="$libelle"/> n'est pas un code de devise de la liste ISO 4217 (liste EN16931 V1.3.17). Valeur : '<value-of select="."/>'. | Source : Annexe 7 V1.9 G1.10 ; EN16931 V1.3.17, liste ISO 4217</assert>
    </rule>
  </pattern>

</schema>