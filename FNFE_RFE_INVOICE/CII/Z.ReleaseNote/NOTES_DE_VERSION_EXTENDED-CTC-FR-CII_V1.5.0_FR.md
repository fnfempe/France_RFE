# Note de version – Schematron EXTENDED-CTC-FR-CII V1.5.0 (BETA)

| | |
|---|---|
| **Version** | V1.5.0_BETA (`EXTENDED-CTC-FR-CII`), uniquement pour tests et validation |
| **Version précédente** | V1.4.0.04 (basée sur EN16931 V1.3.16) |
| **Base EN16931** | Schematron EN16931 V1.3.17 (2026-10-09) |
| **Application** | Janvier 2027 (date exacte à confirmer) |
| **Syntaxe** | UN/CEFACT CII D22B |
| **Licence** | EUPL V1.2 (l'en-tête V1.4 indiquait par erreur « EUPL 1.4.0 ») |
| **Mainteneur** | FNFE-MPE |

---

## 1. Synthèse

La V1.5.0 aligne l'EXTENDED-CTC-FR sur l'EN16931 V1.3.17. Elle restructure aussi le Schematron pour corriger des défauts qui empêchaient certaines règles de s'exécuter, et pour fiabiliser les calculs.

Les évolutions principales sont les suivantes :

- **Architecture** : patterns dédiés, phases complètes, aucun masquage entre règles.
- **Robustesse XPath** : `[1]`, `normalize-space`, `castable as xs:decimal`, contextes absolus.
- **Performance** : variables globales et clés XSLT (`xsl:key`).
- **Refonte** des règles de totaux, de ventilation de TVA, de lignes, de sous-lignes et de moyens de paiement.
- **Nouvelles règles** sur les éléments ouverts par l'EXTENDED-CTC-FR : prix TTC, notes de ligne, noms des parties, etc.
- **Listes de codes** mises à jour (EN16931 V1.3.17).
- **Identifiants** : les asserts BR-FXEXT-xx deviennent BR-FREXT-xx, et les catégories L et M passent de AF / AG à IG / IP (§7.2).

> ⚠️ Certaines règles qui ne se déclenchaient jamais en V1.4 sont désormais actives. Des factures acceptées en V1.4 peuvent donc être rejetées en V1.5 (voir §9), et les tables de correspondance des identifiants doivent être mises à jour (voir §7.2).

---

## 2. Architecture

### 2.1 Patterns et phases

| Phase | V1.4.0.04 | V1.5.0 |
|---|---|---|
| `EN16931-model-phase` | `EN16931-CII-Model` | `EN16931-CII-Model`, `EN16931-CII-Model-VATBreakdown`, `BR-FREXT-VAT-CATEGORIES`, `BR-FREXT-SUBLINES` |
| `codelist_phase` | `EN16931-Codes` | `EN16931-Codes` |
| `syntax_phase` | `EN16931-CII-Syntax` | `EN16931-CII-Syntax`, `EN16931-CII-DataTypes` |

En V1.4, les patterns des sous-lignes et de BR-FXEXT-04 n'avaient pas d'`id` et n'appartenaient à aucune phase. Ils ne s'exécutaient donc pas lors d'une validation par phase. La V1.4 comptait 5 patterns, la V1.5 en compte 7 (§11.2).

### 2.2 Suppression des masquages

Dans un pattern Schematron, seule la première rule dont le contexte correspond s'exécute. Plusieurs règles étaient ainsi masquées en V1.4 et ne se déclenchaient jamais :

| Règles | Cause en V1.4 | Correction en V1.5 |
|---|---|---|
| BR-45, 46, 47, 48, BR-DEC-19, 20 | Masquées par les rules des catégories de TVA (BR-FREXT-xx-08) | Pattern dédié `EN16931-CII-Model-VATBreakdown` |
| BR-CO-03 | Masquée par les rules de catégorie | Déplacée sur `/rsm:CrossIndustryInvoice` |
| BR-CO-18 | Évaluée sur chaque ligne | Déplacée sur `/rsm:CrossIndustryInvoice`, signalée une seule fois |
| BR-49 | Masquée par la rule BR-50 / BR-61 pour les virements | BR-49, 50 et 61 réunies dans une seule rule |
| CII-DT-010, 011, 012 | Masquées par `//ram:TypeCode` | Fusionnées dans la rule `//ram:TypeCode` (condition `parent::rsm:ExchangedDocument`) |
| BR-AF-09, BR-AG-09 | `true()` et masquées | Remplacées par BR-FREXT-IG-09 et BR-FREXT-IP-09 (voir §5) |
| Règles par catégorie de TVA | Contextes qui se recouvraient | Pattern `BR-FREXT-VAT-CATEGORIES` : une rule par catégorie et par nœud (ventilation, ligne, remise, charge), avec des prédicats mutuellement exclusifs |

### 2.3 Rule abstraite

Les calculs partagés par les règles de ventilation de TVA (base d'imposition et montant de TVA) sont regroupés dans la rule abstraite `VATBreakdownAmounts`. Chaque rule de catégorie l'appelle par `<extends rule="VATBreakdownAmounts"/>`.

---

## 3. Robustesse XPath

| Technique | Objectif | Exemples |
|---|---|---|
| `(élément)[1]` | Éviter l'erreur XPTY0004 lorsqu'un élément est répété (la cardinalité est contrôlée par ailleurs) | BR-DEC-xx, BR-25, BR-64, BR-56, BR-CO-25 |
| `normalize-space()` | Ignorer les espaces parasites, rejeter les valeurs vides | Codes, identifiants, noms, motifs |
| `castable as xs:decimal` | Ignorer les valeurs non numériques, que l'XSD signale déjà | Tous les calculs de montants |
| Sommes en `xs:decimal` | Éviter les écarts d'arrondi propres aux `xs:double` | BR-FREXT-CO-xx, BR-FREXT-xx-08, BR-CO-14 |
| Contextes absolus `/rsm:CrossIndustryInvoice/...` | Remplacer `//` : contexte précis et plus rapide | La plupart des rules métier |
| Indicateur `ChargeIndicator` | Accepter `true` / `false` et `1` / `0` (`xs:boolean`) | Remises, charges, clés |
| `upper-case(TypeCode) = 'VAT'` | Règles métier insensibles à la casse (CII-DT-037 reste sensible à la casse) | Règles de catégorie, BR-32, BR-37, BR-FREXT-CO-04 |
| Valeurs dans les messages | Diagnostic plus rapide : identifiant de ligne (BT-126), montants attendus et calculés, codes | La plupart des asserts |

---

## 4. Variables globales et clés XSLT

### 4.1 Variables globales (`<let>` au niveau du schéma)

| Variable | Contenu |
|---|---|
| `$invoiceCurrency`, `$accCurrency` | Devise de facture (BT-5) et devise de comptabilisation de la TVA (BT-6) |
| `$zeroDecimalCurrencies`, `$minorCurrencyUnit` | Devises sans décimale et plus petite unité monétaire (1 ou 0,01) |
| `$countryCodes`, `$vatPrefixes` | ISO 3166-1, avec 1A et XI, plus le préfixe EL |
| `$currencyCodes` | ISO 4217 |
| `$icd6523Codes`, `$icd6523CodesExtended` | ISO 6523 ICD, plus BY et SE |
| `$chargeReasonCodes7161`, `$taxTypeCodes5153` | Motifs de charges et taxes hors TVA |
| `$vatCategoryCodes`, `$vatexCodes` | UNCL 5305 et VATEX |
| `$attributeCodeFx`, `$attributeCode6313`, `$attributeCode6063`, `$attributeCode7143`, `$attributeCode7405` | Codes d'attribut d'article (EXT-FR-FE-159), selon `@listID` |
| `$seller`, `$sellerTaxRepresentative`, `$buyer` | Parties |
| `$hasSellerVATOrTaxID`, `$hasSellerVATID`, `$hasTaxRepVATID`, `$hasBuyerVATID`, `$hasBuyerLegalID` | Présence des identifiants, calculée une seule fois par document |
| `$documentVatTaxes`, `$documentVatCategories` | Données de TVA du document : lignes DETAIL, remises et charges de document, frais logistiques |
| `$allVatBreakdownKeys` | **Temporaire**, utilisée par les règles « ini » |

Les listes de codes sont désormais comparées par égalité de séquence (`= $liste`), et non plus par `contains()` sur une chaîne.

### 4.2 Clés XSLT

| Clé | Usage |
|---|---|
| `childLinesByParent` | Sous-lignes : lignes filles d'une ligne GROUP (BR-FREXT-08, BR-FREXT-12) |
| `linesByID` | Sous-lignes : existence de la ligne parente (BR-FREXT-11) |
| `lineByVatBreakdownKey`, `allowanceByVatBreakdownKey`, `chargeByVatBreakdownKey`, `logisticsByVatBreakdownKey` | Ventilation de TVA, indexée par la clé « catégorie\|taux\|code d'exonération\|texte d'exonération » (BR-FREXT-xx-08) |

Ces clés évitent de reparcourir toute la facture pour chaque ventilation ou chaque ligne : le coût passe de quadratique à linéaire.

---

## 5. Règles refondues

### 5.1 Totaux du document (BG-22)

La rule a été réécrite : contexte ancré, calculs regroupés dans des variables, sommes en `xs:decimal`.

- **BR-FREXT-CO-10, 11, 12, 13, 15** : la tolérance vaut 0,01 × nombre de montants réellement additionnés.
- Les **frais logistiques (BT-X-272)** entrent dans BT-108 et BT-109.
- Un montant absent ne produit plus d'erreur en double : il est signalé uniquement par BR-12 à BR-15.
- **BR-CO-16** : BT-113 et BT-114 valent 0 lorsqu'ils sont absents.
- **BR-DEC-13 et 15** : contrôle numérique des décimales sur la devise de facture et la devise de comptabilisation.

### 5.2 Présence des catégories de TVA (BR-FREXT-x-01)

- Le contrôle porte désormais **dans les deux sens** : une catégorie figure dans la ventilation (BG-23) **si et seulement si** elle est utilisée sur une ligne DETAIL, une remise ou une charge de document, ou un frais logistique.
- Les frais logistiques (BT-X-273) sont pris en compte. Les remises de ligne et de prix brut sont exclues.
- Renommage aligné sur l'EN16931 V1.3.17 : **BR-FREXT-AF-01** (L, IGIC) devient **BR-FREXT-IG-01**, et **BR-FREXT-AG-01** (M, IPSI) devient **BR-FREXT-IP-01**.

### 5.3 Base d'imposition par ventilation (BR-FREXT-xx-08)

- Calcul par clés XSLT, frais logistiques inclus, lignes DETAIL uniquement.
- La règle accepte deux modes pendant la période de transition :
  - **rev** (EN16931 2026, cible) : agrégation par catégorie, taux, code **et** texte d'exonération ;
  - **ini** (EN16931 2017, **temporaire**) : agrégation par catégorie et taux uniquement.
- Deux avertissements **temporaires** signalent l'écart entre les deux modes :
  - **BR-FREXT-xx-08rev** : facture conforme en mode ini seulement, à corriger avant la fin de la transition ;
  - **BR-FREXT-xx-08ini** : facture conforme en mode rev seulement.

### 5.4 Montant de TVA (BR-FREXT-S-09)

Le montant attendu est arrondi à la plus petite unité monétaire de la devise (`$minorCurrencyUnit`). La tolérance vaut une unité par montant agrégé, avec un minimum de 1.

### 5.5 Règles de ligne (BG-25)

- Une seule rule de ligne, avec la variable `$isDetail` (sous-type DETAIL ou absent).
- Une ligne sans `AssociatedDocumentLineDocument` est désormais contrôlée.
- **BR-FREXT-BR-26** : seul le prix net **sans TypeCode** vaut prix net de l'article (BT-146).
- **Remises et charges de ligne (BG-27 et BG-28)** :
  - le contexte porte désormais sur `SpecifiedTradeAllowanceCharge` ;
  - les motifs vides sont refusés ;
  - BR-CO-07 et BR-CO-08 (toujours vraies) ainsi que BR-CO-23 (doublon de BR-42) sont passées en commentaire ; même traitement au niveau document pour BR-CO-05, BR-CO-06 et BR-CO-21 (doublon de BR-33).

### 5.6 Périodes de facturation (BR-29, BR-30, BR-CO-19, BR-CO-20)

Les dates sont comparées seulement si elles sont toutes deux au format AAAAMMJJ valide. Les erreurs de format sont signalées par CII-DT-097. Les dates vides ne sont plus acceptées.

### 5.7 Moyens de paiement (BR-49, BR-50, BR-61)

Les trois règles sont réunies dans une seule rule.

- **BR-61** détecte désormais un virement (codes 30 et 58) **sans aucun compte bénéficiaire**. Avec le contexte de l'EN16931 sur `PayeePartyCreditorFinancialAccount`, ce cas ne se déclenchait jamais.
- **BR-50** est contrôlée sur chaque compte fourni, sans erreur XPTY0004 lorsqu'il y en a plusieurs.

### 5.8 Autres règles réécrites

| Règle | Évolution |
|---|---|
| BR-17, BR-CO-26, BR-18 à 20, BR-56 | Contextes absolus, valeurs vides refusées, plus d'erreur XPTY0004 avec plusieurs identifiants de TVA |
| BR-CO-14 | Comparaison décimale, montants non numériques ignorés |
| BR-CO-09 | Liste `$vatPrefixes` (préfixe EL conservé) |
| BR-FREXT-54-1, 54-2 | Valeurs vides refusées, identifiant de ligne ajouté au message |
| BR-52, BR-65 | Contextes absolus, `[1]`, chaque ClassCode contrôlé ; BR-52 porte sur les documents additionnels d'en-tête et de ligne |
| **BR-51** | Numéro de carte (BT-87, la V1.4 citait BT-97) : au plus les 6 premiers et les 4 derniers chiffres, avec n'importe quels caractères de masquage entre les deux (espaces et tirets ignorés). La V1.4 refusait toute valeur de plus de 10 caractères, y compris un numéro correctement masqué |
| BR-31 à 37 | Indicateur normalisé (`0` / `1` acceptés) |
| BR-31 à 33, BR-DEC-01/02 | Remises de document : contexte ancré sur `ram:SpecifiedTradeAllowanceCharge`, code de catégorie et motif vides refusés, BR-CO-21 fusionnée dans BR-33 (message `[BR-33][BR-CO-21]`), BR-CO-05 passée en commentaire |
| BR-36, BR-37, BR-FREXT-BR-38, BR-DEC-05/06 | Charges de document : contexte ancré sur `ram:SpecifiedTradeAllowanceCharge`, code de catégorie et motif vides refusés, BR-CO-06 passée en commentaire |

### 5.9 Sous-lignes (pattern BR-FREXT-SUBLINES)

- Pattern identifié et rattaché à la phase `EN16931-model-phase`.
- Contexte absolu, `[1]` et `normalize-space` (plus d'erreur XPTY0004).
- BR-FREXT-08 (somme des lignes filles) s'applique dès qu'une ligne GROUP porte un BT-131, y compris lorsqu'une ligne fille n'a pas de BT-131 (compté pour 0). Ce cas est aussi signalé par BR-FREXT-12 (ligne fille GROUP) ou BR-FREXT-BR-24 (ligne fille DETAIL).
- BR-FREXT-12 liste les lignes filles GROUP sans BT-131.
- Les lignes parentes et filles sont recherchées par les clés `linesByID` et `childLinesByParent`.

### 5.10 Listes de codes

| Règle | Évolution |
|---|---|
| **BR-EXT-CL-07** | Contexte positif sur `AdditionalReferencedDocument[TypeCode = '130']/ReferenceTypeCode` (BT-18-1 et BT-128-1). L'ancien test était toujours vrai : **la liste n'était jamais contrôlée** |
| **BR-FREXT-CL-20** | BR-FREXT-CL-20, 20-TAX et 20-LISTID réunies dans une seule rule. Elle couvre les charges de document, de ligne et de prix brut. Un `@listID` vide est traité comme absent |
| **BR-FREXT-CL-26** | Remplace BR-CL-26 et s'étend à la livraison de ligne : le GlobalID de ligne n'était contrôlé par aucune règle |
| **BR-FREXT-CL-24** | Liste des types MIME en séquence ; `application/xml` et `text/xml` acceptés |
| **BR-FREXT-27** | Remplace BR-FXEXT-04, qui était un avertissement et devient **fatal**. Le code d'attribut (EXT-FR-FE-159) est contrôlé selon la liste indiquée par `@listID` : FACTUR-X, 6313, 6063, 7143 ou 7405 |

### 5.11 Syntaxe et types de données

| Règle | Évolution |
|---|---|
| CII-FREXT-DT-027 | Identifiant corrigé (`CII-FREXTDT-027` en V1.4) |
| CII-FREXT-DT-018 | Renommée (`CII-EXT-DT-018` en V1.4) |
| CII-DT-013, 014 | Déplacées dans le pattern DataTypes |
| CII-SR-221 | Replacée sur le contexte de ligne : le changement de contexte de l'EN 1.3.17 la rendait inopérante |
| CII-SR-475, 476 | Rule dédiée, aucun masquage |
| CII-SR-035 | Déplacée sur `AssociatedDocumentLineDocument` |
| CII-SR-464 | Message : « should not be used » (warning) au lieu de « shall not » |
| CII-SR-472 | Message corrigé (la V1.4 reprenait le texte d'une autre règle) |
| CII-FREXT-SR-069, 072, BR-FREXT-54-1, 54-2 | Préfixe des messages aligné sur l'identifiant de l'assert |

---

## 6. Nouvelles règles

| Règle | Gravité | Objet |
|---|---|---|
| **BR-FREXT-CO-32** | warning | Montant net de ligne (BT-131) = prix net ÷ quantité de base × quantité facturée + charges − remises. Tolérance de 2 unités monétaires, alignée sur l'EN16931:2026 |
| **BR-FREXT-IG-09**, **BR-FREXT-IP-09** | fatal | Montant de TVA des catégories L (IGIC) et M (IPSI). Remplacent BR-AF-09 et BR-AG-09, qui étaient toujours vraies |
| **BR-O-09**, **BR-O-10** | fatal | Catégorie O : montant de TVA nul et motif d'exonération obligatoire |
| **BR-FREXT-27** | fatal | Codes d'attribut d'article selon `@listID` |
| **CII-FREXT-SR-040** | fatal | Chaque note de ligne contient exactement un Content non vide (notes répétables) |
| **CII-FREXT-SR-041** | warning | Au plus un SubjectCode par note de ligne |
| **CII-FREXT-SR-119** | warning | Remises et charges sur prix brut : indicateur et montant |
| **CII-FREXT-SR-130** | fatal | Remise ou charge sur prix brut : au plus une CategoryTradeTax, avec TypeCode VAT et montant TTC |
| **CII-FREXT-SR-191** | fatal | Remise ou charge de ligne : CategoryTradeTax avec TypeCode VAT et montant TTC |
| **CII-FREXT-SR-445**, **446** | fatal | Prix brut et prix net : au plus une IncludedTradeTax, avec TypeCode VAT et montant TTC |
| **CII-FREXT-SR-453** | warning | Plusieurs conditions de paiement possibles (échéances), avec au plus une Description chacune |
| **CII-FREXT-SR-462** | fatal | Plusieurs BT-8 en ventilation seulement si chacun est utilisé sur les lignes |
| **CII-FREXT-SR-462-W** | warning | Les BT-8 des lignes devraient correspondre à ceux de la ventilation |
| **CII-SR-FREXT-PARTYNAME-EXT-FR-FE-03, 43, 66, 89, 112** | fatal | Nom obligatoire pour l'agent de l'acheteur, le payeur, l'agent commercial, le facturé et le facturant |
| **CII-DT-105**, **CII-DT-106** | fatal | EN16931 V1.3.17 : `@mimeCode` et `@filename` obligatoires sur une pièce jointe |

---

## 7. Règles assouplies, désactivées ou supprimées, identifiants modifiés

### 7.1 Règles

| Règle | Statut |
|---|---|
| CII-SR-036, 037, 038 | Désactivées : ParentLineID et LineStatusReasonCode sont utilisés pour les sous-lignes |
| CII-SR-039, 040, 041 | Déjà en commentaire en V1.4 ; remplacées par CII-FREXT-SR-040 et 041 (notes de ligne répétables, SubjectCode autorisé) |
| CII-SR-119, 130, 191, 445, 446 | Remplacées : remises et charges, TVA et montants TTC autorisés sur les prix et les remises |
| CII-SR-452, 453 | Remplacées par CII-FREXT-SR-453 (plusieurs conditions de paiement) |
| CII-SR-462 | Remplacée par CII-FREXT-SR-462 et 462-W (BT-8 au niveau ligne, EXT-FR-FE-180) |
| CII-SR-471 | Supprimée, comme dans l'EN16931 (règle erronée) |
| CII-FREXT-SR-439 | Supprimée : CII-SR-441 contrôle déjà la cardinalité |
| CII-DT-098 | Introduite par l'EN16931 V1.3.17, désactivée : texte d'exonération autorisé sur les remises et charges de document |
| BR-CO-07, BR-CO-08 | Passées en commentaire (toujours vraies) |
| BR-CO-23 | Passée en commentaire (doublon de BR-42) |
| BR-CO-21 | Passée en commentaire (doublon de BR-33) |
| BR-CO-05, BR-CO-06 | Passées en commentaire (toujours vraies) |
| BR-O-11 à 14 | Non applicables en EXTENDED-CTC-FR, conservées en commentaire avec des tests réécrits |
| BR-FREXT-BR-27 | Reste désactivée : un prix net négatif est autorisé |

### 7.2 Identifiants d'assert modifiés

| V1.4.0.04 | V1.5.0 |
|---|---|
| BR-FXEXT-S-08, BR-FXEXT-S-08ini, BR-FXEXT-S-08rev (idem Z, E, AE, IC, G, O) | BR-FREXT-S-08, BR-FREXT-S-08ini, BR-FREXT-S-08rev (idem Z, E, AE, IC, G, O) |
| BR-FXEXT-S-09 | BR-FREXT-S-09 |
| BR-FXEXT-AF-08 (+ ini, rev) | BR-FREXT-IG-08 (+ ini, rev) |
| BR-FXEXT-AG-08 (+ ini, rev) | BR-FREXT-IP-08 (+ ini, rev) |
| BR-FREXT-AF-01, BR-FREXT-AG-01 | BR-FREXT-IG-01, BR-FREXT-IP-01 |
| BR-AF-02 à 07 | BR-IG-02 à 07 |
| BR-AG-02 à 07 | BR-IP-02 à 07 |
| BR-AF-09, BR-AG-09 (toujours vraies) | BR-FREXT-IG-09, BR-FREXT-IP-09 |
| BR-FXEXT-04 (assert sans attribut `id`) | BR-FREXT-27 |
| BR-CL-26 | BR-FREXT-CL-26 |
| CII-EXT-DT-018 | CII-FREXT-DT-018 |
| CII-FREXTDT-027 | CII-FREXT-DT-027 |
| BR-CO-23 | Repris dans le message de BR-42 (`[BR-42][BR-CO-23]`) |
| BR-CO-21 | Repris dans le message de BR-33 (`[BR-33][BR-CO-21]`) |
| CII-SR-452, CII-SR-453 | CII-FREXT-SR-453 |
| CII-SR-462 | CII-FREXT-SR-462, CII-FREXT-SR-462-W |
| CII-SR-119, 130, 191, 445, 446 | CII-FREXT-SR-119, 130, 191, 445, 446 |

> ℹ️ Le sens des avertissements de transition change. En V1.4, `-08ini` signalait l'échec du mode ini et `-08rev` l'échec du mode rev, en plus de l'erreur fatale. En V1.5, `-08rev` signale une ventilation conforme en mode ini seulement, `-08ini` une ventilation conforme en mode rev seulement, et aucun avertissement n'est émis lorsque la règle fatale échoue déjà.

---

## 8. Listes de codes – EN16931 V1.3.17

| Liste | Évolution |
|---|---|
| ISO 3166-1 (pays) | **AN** retiré, **SS** ajouté. 1A (Kosovo) et XI (Irlande du Nord) conservés |
| Préfixes de TVA (BR-CO-09) | **EL** conservé, bien que retiré de BR-CO-09 dans l'EN16931 V1.3.17 (les numéros de TVA grecs utilisent EL) |
| ISO 4217 (devises) | **STD** remplacé par **STN** |
| ISO 6523 ICD | **0249, 0250, 0251** ajoutés |
| VATEX | Codes **VATEX-ES** ajoutés (IVA, IGIC, IPSI) |
| CEF EAS (BR-CL-25) | **0219** et **0220** retirés, **9960** ajouté |
| Catégories L et M | Identifiants alignés : BR-AF-xx (IGIC) devient **BR-IG-xx** et BR-AG-xx (IPSI) devient **BR-IP-xx** |

> ℹ️ L'EN16931 V1.3.17 inverse les identifiants : elle utilise BR-IP-xx pour L (IGIC) et BR-IG-xx pour M (IPSI). L'EXTENDED-CTC-FR utilise la numérotation correcte (IG pour IGIC, IP pour IPSI). Les règles EN en commentaire gardent les identifiants de la V1.3.17 par transparence. Une issue sera ouverte auprès de l'EN16931.

---

## 9. Impacts pour les émetteurs

### 9.1 Nouveaux rejets possibles

Ces contrôles ne se déclenchaient pas en V1.4, ou n'existaient pas :

- **Ventilation de TVA** :
  - BR-45 à 48 et BR-DEC-19/20 s'appliquent désormais à toutes les catégories ;
  - BR-FREXT-x-01 est contrôlée dans les deux sens : une catégorie présente en ventilation mais inutilisée est rejetée ;
  - BR-O-09 et BR-O-10 s'appliquent à la catégorie O ;
  - le montant de TVA des catégories L et M est contrôlé (BR-FREXT-IG-09 et IP-09).
- **Frais logistiques** : ils sont pris en compte dans les totaux (BT-108, BT-109) et dans la ventilation de TVA.
- **Virements** : un virement sans compte bénéficiaire est rejeté (BR-61).
- **Remises et charges de document** : code de catégorie vide (BR-32, BR-37) et motif vide (BR-33, BR-FREXT-BR-38) refusés.
- **Listes de codes** :
  - les schémas d'identification d'objet (BR-EXT-CL-07) sont contrôlés ;
  - les codes d'attribut d'article (BR-FREXT-27) sont désormais en erreur fatale.
- **Valeurs vides refusées** : noms, motifs, dates de période, identifiants, notes de ligne (CII-FREXT-SR-040).
- **Noms obligatoires** pour l'agent de l'acheteur, le payeur, l'agent commercial, le facturé et le facturant.
- **Pièces jointes** : `@mimeCode` et `@filename` obligatoires (CII-DT-105 et 106).
- **Prix net** : BR-FREXT-BR-26 exige un prix net **sans TypeCode**.

### 9.2 Assouplissements

- Remises et charges sur prix brut, avec TVA et montant TTC.
- Montants TTC (IncludedTradeTax) sur les prix brut et net.
- CategoryTradeTax (montant TTC) sur les remises et charges de ligne.
- Plusieurs conditions de paiement (échéances).
- BT-8 (DueDateTypeCode) au niveau ligne.
- Notes de ligne répétables, avec SubjectCode.
- Indicateurs `0` et `1` acceptés.
- TypeCode `VAT` insensible à la casse dans les règles métier.

### 9.3 Période de transition

- Les avertissements **BR-FREXT-xx-08rev** signalent les factures qui ne seront plus acceptées lorsque seule l'agrégation par motif d'exonération (règle cible EN16931 2026) s'appliquera.
- Les émetteurs doivent dès maintenant construire une ventilation de TVA par **catégorie, taux, code et texte d'exonération**.
- Les règles « ini » et la variable `$allVatBreakdownKeys` seront supprimées dans une version ultérieure.

---
