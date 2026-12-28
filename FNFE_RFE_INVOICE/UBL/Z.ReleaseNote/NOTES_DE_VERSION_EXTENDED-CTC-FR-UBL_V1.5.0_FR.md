# Note de version – Schematron EXTENDED-CTC-FR-UBL V1.5.0 (BETA)

| | |
|---|---|
| **Version** | V1.5.0_BETA (`EXTENDED-CTC-FR-UBL`), uniquement pour tests et validation |
| **Version précédente** | V1.4.0.04 (basée sur EN16931 V1.3.16) |
| **Base EN16931** | Schematron EN16931 V1.3.17 (2026-10-09) |
| **Application** | Janvier 2027 (date exacte à confirmer) |
| **Syntaxe** | OASIS UBL 2.1 (Invoice et CreditNote) |
| **Licence** | EUPL V1.2 (l'en-tête V1.4 indiquait par erreur « version 1.4.0 ») |
| **Mainteneur** | FNFE-MPE |

---

## 1. Synthèse

La V1.5.0 aligne l'EXTENDED-CTC-FR UBL sur l'EN16931 V1.3.17 et sur la version CII. Elle restructure aussi le Schematron pour que toutes les règles s'exécutent en validation par phase, et pour fiabiliser les calculs.

Les évolutions principales sont les suivantes :

- **Architecture** : patterns renommés et réorganisés, phases complètes (les patterns de syntaxe et de sous-lignes n'étaient dans aucune phase).
- **Robustesse XPath** : `[1]`, `normalize-space`, `castable as xs:decimal`, contextes absolus, indicateur `ChargeIndicator` sans erreur FORG0001.
- **Performance** : variables globales et clés XSLT (`xsl:key`).
- **Refonte** des règles de totaux, de ventilation de TVA, de lignes, de sous-lignes, de notes et de moyens de paiement.
- **Prédicat DETAIL unique** pour les totaux, la ventilation de TVA et les règles de ligne (trois lectures différentes en V1.4).
- **Nouvelles règles** : prix brut unique, période de ligne, notes concaténées, noms des parties, etc.
- **Messages** des règles BR-FREXT-CO-xx et BR-FREXT-xx-08 désormais en anglais (en français en V1.4).
- **Identifiants** : les catégories L et M passent de AF / AG à IG / IP, et plusieurs identifiants sont corrigés (§7.2).
- **Alignement sur la CII** : mêmes identifiants et même comportement pour les règles métier, vérifiés par des cas de test équivalents (§10, §11.5).

> ⚠️ Certaines règles qui ne se déclenchaient jamais en V1.4 sont désormais actives, et plusieurs tests sont plus stricts. Des factures acceptées en V1.4 peuvent donc être rejetées en V1.5 (voir §9), et les tables de correspondance des identifiants doivent être mises à jour (voir §7.2).

---

## 2. Architecture

### 2.1 Patterns et phases

| Phase | V1.4.0.04 | V1.5.0 |
|---|---|---|
| `EN16931-model-phase` (V1.4 : `EN16931model_phase`) | `UBL-model` | `EN16931-UBL-Model`, `BR-FREXT-VAT-CATEGORIES`, `BR-FREXT-SUBLINES` |
| `codelist_phase` | `Codesmodel` | `EN16931-Codes` |
| `syntax_phase` | *(absente)* | `EN16931-UBL-Syntax` |

En V1.4, les patterns `UBL-syntax` et `UBL-EXTENDED-CTC-FR` (sous-lignes et BR-FREXT-04) n'appartenaient à aucune phase. Ils ne s'exécutaient donc pas lors d'une validation par phase. La V1.4 comptait 4 patterns, la V1.5 en compte 5.

### 2.2 Défauts corrigés dans l'enchaînement des règles

| Règles | Cause en V1.4 | Correction en V1.5 |
|---|---|---|
| BR-FREXT-CL-20, 20-TAX, 20-LISTID | Trois rules sur le même nœud : avec un `@listID` vide ou entouré d'espaces, aucune rule ne contrôlait le code, ou seule la rule LISTID s'appliquait | Une seule rule, trois asserts (§5.10) |
| BR-DEC-13, BR-DEC-15 | Comparaison `@currencyID = cbc:DocumentCurrencyCode` évaluée par rapport à `cbc:TaxAmount` : toujours vraie, **jamais contrôlée** | Comparaison avec `$invoiceCurrency` et `$accCurrency` |
| Contextes `(A \| B)/C` | Motif avec union entre parenthèses, non admis en XSLT 2.0 (accepté seulement par un processeur XSLT 3.0) | Motifs `A/C \| B/C` (BR-55, UBL-SR-06, UBL-SR-07, sous-lignes) |
| Règles par catégorie de TVA | Une rule par catégorie sur `TaxCategory`, avec prédicats `ChargeIndicator = false()` (erreur FORG0001 sur un indicateur invalide) | Pattern `BR-FREXT-VAT-CATEGORIES` : une rule par catégorie et par nœud (ventilation, ligne, remise, charge), prédicats mutuellement exclusifs |

### 2.3 Rule abstraite

Les calculs partagés par les règles de ventilation de TVA (base d'imposition et montant de TVA) sont regroupés dans la rule abstraite `VATBreakdownAmounts`. Chaque rule de catégorie l'appelle par `<extends rule="VATBreakdownAmounts"/>`. Le contexte des règles de ventilation passe de `cac:TaxCategory` à `cac:TaxSubtotal` : l'emplacement indiqué dans le rapport SVRL change.

---

## 3. Robustesse XPath

| Technique | Objectif | Exemples |
|---|---|---|
| `(élément)[1]` | Éviter l'erreur XPTY0004 lorsqu'un élément est répété (la cardinalité est contrôlée par ailleurs) | Montants, codes de catégorie, motifs d'exonération |
| `normalize-space()` | Ignorer les espaces parasites, rejeter les valeurs vides | Codes, identifiants, noms, motifs |
| `castable as xs:decimal` | Ignorer les valeurs non numériques, que l'XSD signale déjà | Tous les calculs de montants, taux |
| Sommes en `xs:decimal` | Éviter les écarts d'arrondi propres aux `xs:double` | BR-FREXT-CO-xx, BR-FREXT-xx-08, BR-CO-14 |
| Contextes absolus `/ubl:Invoice/...`, `/cn:CreditNote/...`, `/*/...` | Contexte précis (exclut les éléments homonymes de ligne ou de remise) et plus rapide | La plupart des rules métier |
| Indicateur `ChargeIndicator` | Accepter `true` / `false` et `1` / `0`, sans erreur FORG0001 | Remises, charges, clés |
| `upper-case(TaxScheme/ID) = 'VAT'` | Règles métier insensibles à la casse | Règles de catégorie, BR-32, BR-37, BR-47, BR-FREXT-CO-04 |
| Valeurs dans les messages | Diagnostic plus rapide : identifiant de ligne (BT-126), montants attendus et calculés, codes | La plupart des asserts |

---

## 4. Variables globales et clés XSLT

### 4.1 Variables globales (`<let>` au niveau du schéma)

| Variable | Contenu |
|---|---|
| `$invoiceID` | Numéro de facture (BT-1), lu une seule fois |
| `$lineStatusCode` | Sous-types de ligne : DETAIL, GROUP, INFORMATION |
| `$invoiceCurrency`, `$accCurrency` | Devise de facture (BT-5) et devise de comptabilisation de la TVA (BT-6) |
| `$zeroDecimalCurrencies`, `$minorCurrencyUnit` | Devises sans décimale et plus petite unité monétaire (1 ou 0,01) |
| `$invoiceTypeCodes`, `$creditNoteTypeCodes` | UNTDID 1001 (factures et avoirs) |
| `$countryCodes`, `$vatPrefixes` | ISO 3166-1, avec 1A et XI, plus le préfixe EL |
| `$currencyCodes` | ISO 4217 |
| `$icd6523Codes`, `$icd6523CodesExtended` | ISO 6523 ICD, plus BY et SE |
| `$chargeReasonCodes7161`, `$taxTypeCodes5153` | Motifs de charges et taxes hors TVA |
| `$vatCategoryCodes`, `$vatexCodes` | UNCL 5305 et VATEX |
| `$attributeCodeFx`, `$attributeCode6313`, `$attributeCode6063`, `$attributeCode7143`, `$attributeCode7405` | Codes d'attribut d'article (EXT-FR-FE-159), selon `@listID` |
| `$seller`, `$sellerTaxRepresentative`, `$buyer` | Parties |
| `$hasSellerVATOrTaxID`, `$hasSellerVATID`, `$hasTaxRepVATID`, `$hasBuyerVATID`, `$hasBuyerLegalID` | Présence des identifiants, calculée une seule fois par document |
| `$detailLines` | Lignes DETAIL : sous-type DETAIL, vide ou absent (définition unique) |
| `$documentVatTaxes`, `$documentVatCategories` | Données de TVA du document : lignes DETAIL, remises et charges de document |
| `$allVatBreakdownKeys` | **Temporaire**, utilisée par les règles « ini » |

Les listes de codes sont désormais comparées par égalité de séquence (`= $liste`), et non plus par `contains()` sur une chaîne.

### 4.2 Clés XSLT

| Clé | Usage |
|---|---|
| `childLinesByParent` | Sous-lignes : lignes filles d'une ligne GROUP (BR-FREXT-08, BR-FREXT-12) |
| `linesByID` | Sous-lignes : existence de la ligne parente (BR-FREXT-11) |
| `lineByVatBreakdownKey`, `allowanceByVatBreakdownKey`, `chargeByVatBreakdownKey` | Ventilation de TVA, indexée par la clé « catégorie\|taux\|code d'exonération\|texte d'exonération » (BR-FREXT-xx-08) |

En V1.4, chaque ventilation relançait six parcours `//cac:InvoiceLine | //cac:CreditNoteLine` : le coût était quadratique. Les clés le rendent linéaire.

---

## 5. Règles refondues

### 5.1 Totaux du document (BG-22)

La rule a été réécrite : contexte ancré, calculs regroupés dans des variables, sommes en `xs:decimal`, lignes DETAIL lues dans `$detailLines`.

- **BR-FREXT-CO-10, 11, 12, 13, 15** : la tolérance vaut 0,01 × nombre de montants réellement additionnés.
- Un montant absent ne produit plus d'erreur en double : BT-106 ou BT-109 absent est signalé uniquement par BR-12 ou BR-13.
- **BR-FREXT-CO-15** : lorsque BT-110 n'est pas fourni dans la devise de facture (ou l'est plusieurs fois), **BT-112 doit être égal à BT-109**. La V1.4 annonçait ce contrôle dans son message mais ne le faisait pas.
- **BR-CO-16** : BT-113 et BT-114 valent 0 lorsqu'ils sont absents.
- **BR-53** est déplacée dans cette rule. Elle exige BT-111 lorsque BT-6 est fourni, et **refuse désormais BT-6 égal à BT-5**, comme la V1.4 CII le faisait déjà (voir §10).
- **BR-DEC-13 et 15** sont réellement contrôlées (§2.2).
- Messages en anglais, avec les valeurs comparées.

### 5.2 Présence des catégories de TVA (BR-FREXT-x-01)

- Test simplifié : une catégorie figure dans la ventilation (BG-23) **si et seulement si** elle est utilisée sur une ligne DETAIL, une remise ou une charge de document. Le résultat est identique à la V1.4 dans les deux sens.
- Les catégories de la ventilation ne sont retenues que si `TaxScheme/ID` vaut `VAT`.
- Le message liste les catégories du document et celles de la ventilation.
- Renommage aligné sur l'EN16931 V1.3.17 : **BR-FREXT-AF-01** (L, IGIC) devient **BR-FREXT-IG-01**, et **BR-FREXT-AG-01** (M, IPSI) devient **BR-FREXT-IP-01**.

### 5.3 Base d'imposition par ventilation (BR-FREXT-xx-08)

- Calcul par clés XSLT, lignes DETAIL uniquement, contexte sur `cac:TaxSubtotal`.
- Code d'exonération comparé en majuscules (BR-CL-22 accepte les minuscules) ; taux normalisé en `xs:decimal` (20, 20.0 et 20.00 sont égaux).
- La règle accepte deux modes pendant la période de transition :
  - **rev** (EN16931 2026, cible) : agrégation par catégorie, taux, code **et** texte d'exonération ;
  - **ini** (EN16931 2017, **temporaire**) : agrégation par catégorie et taux uniquement.
- Deux avertissements **temporaires** signalent l'écart entre les deux modes :
  - **BR-FREXT-xx-08rev** : facture conforme en mode ini seulement, à corriger avant la fin de la transition ;
  - **BR-FREXT-xx-08ini** : facture conforme en mode rev seulement.
- Messages corrigés : BR-FREXT-S-08 commençait par `[BR-FREXT-S-08ini]`, BR-FREXT-IC-08 portait « warning » et « Taux zéro », BR-FREXT-O-08ini commençait par `[BR-FREXT-o-08ini]`, et les avertissements de plusieurs catégories indiquaient « Exonéré de TVA ».

### 5.4 Montant de TVA (BR-FREXT-S-09, BR-FREXT-IG-09, BR-FREXT-IP-09)

- Le montant attendu est arrondi à la plus petite unité monétaire de la devise (`$minorCurrencyUnit`).
- La tolérance vaut une unité par montant agrégé, avec un minimum de 1. En V1.4, BR-FREXT-S-09 comptait seulement les montants du mode rev : la tolérance pouvait tomber à 0.
- Les catégories L et M utilisent la même règle. Elles remplacent BR-AF-09 et BR-AG-09, dont la tolérance était de ±1 unité monétaire : **le contrôle est plus strict**.

### 5.5 Règles de ligne (BG-25)

- Une seule variable `$isDetail`, identique dans les patterns modèle et syntaxe, et alignée sur `$detailLines`.
- En V1.4, les lignes dont la référence de facturation porte le numéro de facture sans sous-type étaient exclues des règles DETAIL ; elles sont désormais traitées comme DETAIL.
- **UBL-FREXT-SR-48** utilisait en V1.4 un autre prédicat (`not(cac:BillingReference/.../cbc:ID)`) : une ligne référençant une facture antérieure sans sous-type pouvait n'avoir aucune catégorie. Elle doit désormais en avoir exactement une.
- **BR-FREXT-BR-22, 23, 24, 26** : nouveaux identifiants (§7.2) ; message de BR-FREXT-BR-26 corrigé (`[BR-26]` en V1.4).
- **BR-FREXT-CO-04** : un code de catégorie vide est refusé.
- **Remises et charges de ligne (BG-27, BG-28)**, alignées sur la CII :
  - contexte ancré, indicateur normalisé ;
  - motifs vides refusés ;
  - BR-CO-23 (doublon de BR-42) est fusionnée dans BR-42, BR-CO-07 et BR-CO-08 (toujours vraies) sont passées en commentaire ;
  - BR-44 et BR-CO-24 sont remplacées par BR-FREXT-BR-44, qui mentionne aussi le code de taxe hors TVA (BT-193) ;
  - identifiant de ligne dans les messages, décimales contrôlées avec `[1]` et `normalize-space`.

### 5.6 Périodes de facturation (BR-29, BR-30, BR-CO-19, BR-FREXT-CO-20)

- Dates comparées uniquement si elles sont toutes deux valides (plus d'erreur FORG0001, le format est contrôlé par l'XSD).
- BR-CO-19 porte uniquement sur la période du document (`/*/cac:InvoicePeriod`).
- **BR-FREXT-CO-20** remplace BR-CO-20 : une période de ligne peut ne contenir que le code de date d'exigibilité de la TVA (EXT-FR-FE-180). Une date ou un code vide ne suffit pas.

### 5.7 Moyens de paiement (BR-49, BR-50, BR-61)

Les trois règles sont réunies dans une seule rule, sur `/*/cac:PaymentMeans` (les moyens de paiement sous une remise ou charge sont exclus). Le code de moyen de paiement est normalisé. Le résultat est identique à la V1.4 pour BR-49 et BR-61. BR-50 vérifie chaque compte fourni.

### 5.8 Autres règles réécrites

| Règle | Évolution |
|---|---|
| **BR-51** | Passe de **warning à fatal**. Numéro de carte (BT-87) : au plus les 6 premiers et les 4 derniers chiffres, avec n'importe quels caractères de masquage entre les deux (espaces et tirets ignorés). La V1.4 refusait toute valeur de plus de 10 caractères, y compris un numéro correctement masqué |
| BR-CO-25 | Date d'échéance (BT-9) et conditions de paiement (BT-20) lues au niveau document uniquement, valeurs vides refusées, montant non numérique ignoré |
| BR-CO-26 | Identifiants vides refusés, schéma SEPA insensible à la casse |
| BR-CO-09 | Liste `$vatPrefixes`, préfixe de 2 caractères comparé en entier. La V1.4 acceptait un préfixe d'un caractère ou vide |
| BR-CO-14 | Comparaison décimale, montants non numériques ignorés |
| BR-CO-03 | Test simplifié, résultat identique |
| BR-32, BR-37, BR-47, BR-55, BR-57 | Valeurs vides refusées |
| BR-33, BR-DEC-01/02 | Remises de document alignées sur la CII et sur les remises de ligne : motif vide refusé, BR-CO-21 fusionnée dans BR-33 (message `[BR-33][BR-CO-21]`), BR-CO-05 passée en commentaire, décimales contrôlées avec `[1]` et `normalize-space` |
| BR-FREXT-BR-38, BR-DEC-05/06 | Charges de document alignées sur la CII : motif vide refusé, BR-CO-06 passée en commentaire, décimales contrôlées avec `[1]` et `normalize-space` |
| BR-52, BR-17, BR-18 à 20, BR-56 | Contextes absolus ; BR-56 utilise `$hasTaxRepVATID` |
| BR-x-02 à 07 (S, Z, E, AE, K, G, L, M), BR-O-05 à 07 | Déplacées dans `BR-FREXT-VAT-CATEGORIES`, sur chaque ligne, remise ou charge : l'erreur est signalée par élément (une fois par document en V1.4), avec l'identifiant de ligne |
| BR-x-09, BR-x-10 | Sur `cac:TaxSubtotal` ; motif d'exonération vide refusé (BR-E-10, BR-AE-10, BR-IC-10, BR-G-10, BR-O-10) |
| BR-IC-11, BR-IC-12, BR-B-01, BR-B-02 | Réécrites avec les catégories de la ventilation et du document, résultat identique |
| BR-FREXT-54-1, 54-2 | Contexte ancré, unité vide refusée, préfixe du message corrigé (`[BR-54-1]` en V1.4) |

### 5.9 Sous-lignes (pattern BR-FREXT-SUBLINES)

- Pattern rattaché à la phase `EN16931-model-phase` (renommé, V1.4 : `UBL-EXTENDED-CTC-FR`).
- Contexte absolu, `[1]` et `normalize-space` : plus d'erreur XPTY0004 lorsqu'une ligne porte plusieurs références de facturation.
- Le sous-type et la ligne parente sont lus dans la **même** référence de facturation (celle qui porte le numéro de facture et un sous-type).
- **BR-FREXT-05** contrôle chaque sous-type porté par une référence au numéro de facture.
- **BR-FREXT-06** signale une ligne parente indiquée dans une référence sans sous-type.
- **BR-FREXT-08** est ignorée si BT-131 n'est pas numérique ; **BR-FREXT-12** liste les lignes filles GROUP sans BT-131.
- Les lignes parentes et filles sont recherchées par les clés `linesByID` et `childLinesByParent`.

### 5.10 Listes de codes

| Règle | Évolution |
|---|---|
| **BR-FREXT-CL-20** | BR-FREXT-CL-20, 20-TAX et 20-LISTID réunies dans une seule rule. Un `@listID` vide est traité comme absent : le code est contrôlé dans UNCL 7161 |
| **BR-CL-08** | Déplacée dans `EN16931-Codes` ; complétée par deux avertissements sur les notes concaténées (§6) |
| **BR-FREXT-CL-10** | SEPA accepté uniquement pour l'identifiant du vendeur ou du bénéficiaire (chemins exacts au lieu de `ancestor::`) |
| **BR-FREXT-CL-27** | La double espace en tête de l'ancienne liste acceptait une valeur vide : corrigé |
| **BR-FREXT-27** | Remplace BR-FREXT-04. Le code d'attribut (EXT-FR-FE-159) est contrôlé selon la liste indiquée par `@listID` : FACTUR-X, 6313, 6063, 7143 ou 7405 (sans `@listID` : FACTUR-X ou 6313) |
| BR-CL-01, BR-CL-06 | Contextes ancrés ; BR-CL-06 porte uniquement sur le BT-8 du document |
| BR-CL-03 à 05, 11, 14 à 18, 21, 22 | Listes en variables globales (§8) |
| BR-CL-13, BR-CL-16, BR-FREXT-CL-24 | Mêmes listes, test simplifié |
| BR-CL-19 | Indicateur normalisé |
| **BR-EXT-CL-07** | Remplace BR-CL-07 (alignement CII) : contexte positif ancré (BT-18-1 en en-tête, BT-128-1 en ligne, `DocumentTypeCode` = 130 normalisé), niveau et code dans le message |

### 5.11 Syntaxe UBL

| Règle | Évolution |
|---|---|
| UBL-FREXT-CR-490 | Identifiant corrigé (`CII-FREXT-CR-490` en V1.4) et message corrigé (la V1.4 citait `CII-FREXT-SR-366`) |
| UBL-FREXT-CR-645 | Préfixe du message corrigé (`[UBL-FREXT-CR-410]` en V1.4) |
| UBL-CR-412 | `../cn:CreditNote` remplacé par `exists(self::cn:CreditNote)`, résultat identique |
| UBL-SR-44, UBL-SR-47 | `distinct-values` sur les valeurs normalisées |
| UBL-SR-19, UBL-SR-21 | Ne refusent plus un bénéficiaire sans nom (la comparaison `!=` échouait sur une valeur absente) ; le nom reste exigé par BR-17 |
| UBL-SR-30, UBL-SR-31 | Indicateur normalisé |
| UBL-SR-33, 43, 26 à 28, 22, 23, 06, 07 | Contextes ancrés au niveau document |

---

## 6. Nouvelles règles

| Règle | Gravité | Objet |
|---|---|---|
| **BR-FREXT-CO-20** | fatal | Période de ligne : date de début, date de fin ou code de date d'exigibilité (EXT-FR-FE-180). Remplace BR-CO-20 |
| **BR-FREXT-CL-06** | fatal | Code de date d'exigibilité de ligne (EXT-FR-FE-180) : 3, 35 ou 432 |
| **BR-FREXT-CL-08-1** | warning | Tous les codes sujets d'une note concaténée sont dans UNCL 4451 |
| **BR-FREXT-CL-08-2** | warning | Chaque code sujet d'une note concaténée est suivi d'un texte |
| **FREXT-UBL-SR-01** | fatal | Plusieurs remises ou charges sur prix autorisées, mais le prix brut (BT-148, `cbc:BaseAmount`) doit avoir la même valeur dans chacune |
| **UBL-SR-FREXT-PARTYNAME-EXT-FR-FE-03, 43, 66, 89, 112** | fatal | Nom obligatoire pour l'agent de l'acheteur, le payeur, l'agent commercial, le facturé et le facturant |
| **BR-FREXT-27** | fatal | Codes d'attribut d'article selon `@listID` (remplace BR-FREXT-04) |
| **BR-FREXT-CO-32** | warning | Montant net de ligne (BT-131) = prix net (BT-146) ÷ quantité de base (BT-149, 1 par défaut) × quantité facturée (BT-129) + charges de ligne (BT-141) − remises de ligne (BT-136), lignes DETAIL ou sans sous-type. Tolérance de 2 unités monétaires (2 pour une devise sans décimale, 0,02 sinon). Alignée sur la CII |
| **BR-FREXT-CL-26** | fatal | Remplace BR-CL-26 : identifiant du lieu de livraison (BT-71) au niveau document et ligne, contexte ancré sur `cac:Delivery` (le lieu INCOTERMS `cac:DeliveryTerms/cac:DeliveryLocation` est exclu), niveau indiqué dans le message. Alignée sur la CII |
| **BR-FREXT-BR-38** | fatal | Remplace BR-38 et BR-CO-22 : motif ou code de motif de charge de document, y compris un code de taxe hors TVA (BT-177). Alignée sur la CII |
| **BR-FREXT-BR-44** | fatal | Remplace BR-44 et BR-CO-24 : motif ou code de motif de charge de ligne, y compris un code de taxe hors TVA (BT-193), motif vide refusé. Alignée sur la CII |
| **BR-EXT-CL-07** | fatal | Remplace BR-CL-07 : schéma d'identifiant d'objet (BT-18-1 / BT-128-1) dans UNTDID 1153. Alignée sur la CII |

---

## 7. Règles désactivées ou supprimées, identifiants modifiés

### 7.1 Règles

| Règle | Statut |
|---|---|
| **BR-AG-01** | **Supprimée** (passée en commentaire sous le nom BR-IP-01). Elle était restée active en V1.4 à côté de BR-FREXT-AG-01, alors que BR-AF-01 était désactivée |
| BR-AF-09, BR-AG-09 | Remplacées par BR-FREXT-IG-09 et BR-FREXT-IP-09 (§5.4) |
| BR-CO-20 | Remplacée par BR-FREXT-CO-20 |
| BR-FREXT-04 | Remplacée par BR-FREXT-27 |
| BR-38, BR-CO-22 | Remplacées par BR-FREXT-BR-38 |
| BR-44, BR-CO-24 | Remplacées par BR-FREXT-BR-44 |
| BR-CO-23 | Fusionnée dans BR-42 |
| BR-CO-21 | Fusionnée dans BR-33 |
| BR-CO-05, BR-CO-06 | Désactivées (toujours vraies) |
| BR-CO-07, BR-CO-08 | Désactivées (toujours vraies) |
| BR-IG-10, BR-IP-10 (V1.4 : BR-AF-10, BR-AG-10) | Désactivées : un motif d'exonération est autorisé en catégories L et M, comme en CII |
| BR-CL-07 | Remplacée par BR-EXT-CL-07 |
| BR-CL-26 | Remplacée par BR-FREXT-CL-26 |
| BR-FREXT-BR-27 (V1.4 : BR-FREXT-27, en commentaire) | Reste désactivée : un prix net négatif est autorisé |
| BR-x-01, BR-x-08, BR-S-09, BR-S-10, BR-Z-10, BR-O-02 à 04, BR-O-11 à 14, BR-CO-10 à 13, BR-CO-15, BR-CO-17, BR-22 à 24, BR-26 à 28, BR-CO-04, BR-54 | Restent désactivées, comme en V1.4 |

### 7.2 Identifiants d'assert modifiés

| V1.4.0.04 | V1.5.0 |
|---|---|
| BR-FREXT-AF-01, BR-FREXT-AG-01 | BR-FREXT-IG-01, BR-FREXT-IP-01 |
| BR-AF-02 à 07 | BR-IG-02 à 07 |
| BR-AG-02 à 07 | BR-IP-02 à 07 |
| BR-FREXT-AF-08 (+ ini, rev) | BR-FREXT-IG-08 (+ ini, rev) |
| BR-FREXT-AG-08 (+ ini, rev) | BR-FREXT-IP-08 (+ ini, rev) |
| BR-AF-09, BR-AG-09 | BR-FREXT-IG-09, BR-FREXT-IP-09 |
| BR-AF-10, BR-AG-10 | Désactivées (BR-IG-10, BR-IP-10 en commentaire), alignement CII |
| BR-AG-01 | Supprimée (§7.1) |
| BR-FREXT-22, 23, 24, 26 | BR-FREXT-BR-22, 23, 24, 26 |
| BR-FREXT-04 | BR-FREXT-27 |
| CII-FREXT-CR-490 | UBL-FREXT-CR-490 |
| BR-CO-20 | BR-FREXT-CO-20 |
| BR-CL-26 | BR-FREXT-CL-26 |
| BR-44, BR-CO-24 | BR-FREXT-BR-44 |
| BR-CO-23 | Fusionnée dans BR-42 (message [BR-42][BR-CO-23]) |
| BR-CO-21 | Fusionnée dans BR-33 (message [BR-33][BR-CO-21]) |
| BR-CO-05, BR-CO-06 | Désactivées (toujours vraies) |
| BR-38, BR-CO-22 | BR-FREXT-BR-38 |
| BR-CL-07 | BR-EXT-CL-07 |
| BR-CO-07, BR-CO-08 | Désactivées (toujours vraies) |

> ℹ️ Le sens des avertissements de transition change. En V1.4, `-08ini` signalait l'échec du mode ini et `-08rev` l'échec du mode rev, en plus de l'erreur fatale. En V1.5, `-08rev` signale une ventilation conforme en mode ini seulement, `-08ini` une ventilation conforme en mode rev seulement, et aucun avertissement n'est émis lorsque la règle fatale échoue déjà.

---

## 8. Listes de codes – EN16931 V1.3.17

| Liste | Évolution |
|---|---|
| ISO 3166-1 (pays) | Inchangée (AN déjà absent, SS déjà présent en V1.4). 1A (Kosovo) et XI (Irlande du Nord) conservés |
| Préfixes de TVA (BR-CO-09) | **EL** conservé, bien que retiré de BR-CO-09 dans l'EN16931 V1.3.17 (les numéros de TVA grecs utilisent EL) |
| ISO 4217 (devises) | **STD** remplacé par **STN** |
| ISO 6523 ICD | **0249, 0250, 0251** ajoutés (BR-CL-11, 21, BR-FREXT-CL-10, BR-FREXT-CL-26) |
| VATEX | Codes **VATEX-ES** ajoutés (IVA, IGIC, IPSI) |
| CEF EAS (BR-CL-25) | **0219** et **0220** retirés, **9960** ajouté |
| Catégories L et M | Identifiants alignés : BR-AF-xx (IGIC) devient **BR-IG-xx** et BR-AG-xx (IPSI) devient **BR-IP-xx** |

---

## 9. Impacts pour les émetteurs

### 9.1 Nouveaux rejets possibles

- **Phases** : une validation par phase exécute désormais la syntaxe UBL et les sous-lignes.
- **Totaux** :
  - BT-112 doit être égal à BT-109 lorsque BT-110 est absent dans la devise de facture (BR-FREXT-CO-15) ;
  - BT-6 égal à BT-5 est refusé (BR-53) ;
  - les décimales de BT-110 et BT-111 sont contrôlées (BR-DEC-13, 15).
- **Ventilation de TVA** : montant de TVA des catégories L et M contrôlé à l'unité monétaire près (au lieu de ±1).
- **Lignes** : une ligne avec une référence au numéro de facture sans sous-type est traitée comme DETAIL (quantité, montant, prix, catégorie obligatoires) ; UBL-FREXT-SR-48 exige une catégorie pour les lignes qui référencent une facture antérieure.
- **Carte de paiement** : BR-51 devient fatale.
- **Prix** : prix brut unique sur les remises et charges de prix (FREXT-UBL-SR-01).
- **Remises et charges** : motif vide refusé (BR-33, BR-FREXT-BR-38, BR-42, BR-FREXT-BR-44) ; période de ligne vide refusée (BR-FREXT-CO-20).
- **Livraison et objets facturés** : identifiant du lieu de livraison de ligne contrôlé (BR-FREXT-CL-26) ; schéma d'identifiant d'objet contrôlé même lorsque `DocumentTypeCode` contient des espaces (BR-EXT-CL-07).
- **Nouvel avertissement**, sans rejet : BR-FREXT-CO-32 (cohérence du montant net de ligne).
- **Listes de codes** : motifs de charge avec `@listID` vide, préfixes de TVA d'un caractère, INCOTERMS vide, SEPA hors vendeur et bénéficiaire, codes d'attribut d'article (`@listID` 6063, 7143, 7405 désormais contrôlés).
- **Valeurs vides refusées** : catégories de TVA, motifs d'exonération, références de facture antérieure, pays de livraison, BT-9 et BT-20 (BR-CO-25).
- **Noms obligatoires** pour l'agent de l'acheteur, le payeur, l'agent commercial, le facturé et le facturant.
- **Messages** : les messages BR-FREXT-CO-xx et BR-FREXT-xx-08 sont en anglais ; les outils qui analysent le texte des messages doivent être adaptés.

### 9.2 Assouplissements

- Carte de paiement masquée (6 + 4 chiffres) acceptée au-delà de 10 caractères.
- Période de ligne avec le seul code de date d'exigibilité.
- Motif d'exonération accepté en catégories L et M (BR-IG-10 et BR-IP-10 désactivées).
- Indicateurs `0` et `1` acceptés ; indicateur invalide sans erreur d'exécution.
- TaxScheme `VAT` insensible à la casse dans les règles métier.
- Taux de TVA comparés en valeur décimale.

### 9.3 Période de transition

- Les avertissements **BR-FREXT-xx-08rev** signalent les factures qui ne seront plus acceptées lorsque seule l'agrégation par motif d'exonération (règle cible EN16931 2026) s'appliquera.
- Les émetteurs doivent dès maintenant construire une ventilation de TVA par **catégorie, taux, code et texte d'exonération**.
- Les règles « ini » et la variable `$allVatBreakdownKeys` seront supprimées dans une version ultérieure.

---