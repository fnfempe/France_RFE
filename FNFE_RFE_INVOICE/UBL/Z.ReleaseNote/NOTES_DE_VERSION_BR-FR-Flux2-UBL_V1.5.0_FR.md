# Note de version – Schematron BR-FR-Flux2-UBL V1.5.0 (BETA)

| | |
|---|---|
| **Version** | V1.5.0_BETA (`BR-FR-Flux2-Schematron-UBL-OPT`), uniquement pour tests et validation |
| **Version précédente** | V1.4.0.04 (fix04 du 2026-09-04), mode FATAL applicable au 1er octobre 2026 |
| **Application** | Émission et réception en janvier 2027 (date exacte à confirmer) |
| **Syntaxe** | OASIS UBL 2.1 (Invoice et CreditNote) |
| **Complément de** | Schematron EXTENDED-CTC-FR-UBL V1.5.0 |
| **Licence** | EUPL V1.2 (l'en-tête V1.4 indiquait par erreur « EUPL 1.4.0 ») |
| **Mainteneur** | FNFE-MPE |

---

## 1. Synthèse

La V1.5.0 réorganise le Schematron des règles françaises du flux 2 (BR-FR) en syntaxe UBL pour le rendre plus rapide, plus robuste et plus facile à maintenir. Elle corrige des règles qui ne se déclenchaient jamais, prend en charge les factures Peppol et ajoute quelques contrôles. Elle est alignée sur la version CII : mêmes règles, mêmes identifiants d'assert, mêmes messages.

Les évolutions principales sont les suivantes :

- **Réorganisation** : 59 patterns, 142 rules et 175 asserts en V1.4 ; **5 patterns**, 76 rules et 178 asserts en V1.5, sans aucun masquage entre règles.
- **Variables globales** : listes de codes, cadre de facturation, type de document, devises, identifiants, traitement BAR. Elles remplacent les fonctions de listes de codes.
- **Clés XSLT** (`xsl:key`) pour retrouver la ligne parente et les lignes filles.
- **Paramètre externe `bar`** : le traitement BAR peut être fourni à la validation quand la facture n'a pas de note BAR.
- **Factures Peppol** : le cadre de facturation est lu dans la référence de document additionnelle `CADRE_DE_FACTURATION`.
- **Optimisation** : environ 5 à 6 fois plus rapide que la V1.4.0.04, jusqu'à 11,6 fois sur une facture multi-vendeur S8 de 3 000 lignes (§5).
- **Robustesse XPath** : `[1]`, `normalize-space`, `castable as xs:decimal`, `[0-9]` au lieu de `\d`.
- **Corrections** de règles inopérantes ou masquées : BR-FR-09 (EXT-FR-FE-146), BR-FR-10, BR-FR-16 (BT-103, BT-152 des avoirs), BR-FR-27, BR-FR-29, BR-FR-30, BR-FR-03 (BT-9 des avoirs), BR-FR-DEC-01 (BT-111), BR-FR-MV-12.
- **Nouvelles règles** : BR-FR-BT-6, BR-FR-CO-13, BR-FR-CO-18, et des contrôles de présence dans les règles MV et BD.
- **Messages** préfixés par l'identifiant entre crochets (`[BR-FR-xx_BT-yy]`), harmonisés avec le CII. Ils donnent la valeur trouvée, le numéro de ligne (BT-126) et les valeurs acceptées.

> ⚠️ Certaines règles qui ne se déclenchaient jamais en V1.4 sont désormais actives, et de nombreux identifiants d'assert changent (alignement sur le CII). Des factures acceptées en V1.4 peuvent être rejetées en V1.5 (voir §9), et les tables de correspondance des identifiants doivent être mises à jour (voir §8.3).

---

## 2. Architecture

### 2.1 Réorganisation en 5 patterns

Avec le squelette ISO, chaque pattern correspond à un parcours complet du document. Le passage de 59 à 5 patterns divise d'autant le nombre de parcours.

| Pattern V1.5 | Contenu | Patterns V1.4 repris |
|---|---|---|
| `BR-FR-DOCUMENT` | Une seule rule sur la racine (`ubl:Invoice` ou `cn:CreditNote`) | BR-FR-05, 06, 08, 10, 11, 12, 13, 18, 20, 21, 22, 29, 31, CO-03, CO-04, CO-05, CO-07, CO-08, CO-09, CO-12, CO-14, CO-15, MV-02, BD-02, MV-11, MV-12, et les nouvelles BR-FR-BT-6 et CO-13 |
| `BR-FR-LIGNES` | Une seule rule pour la ligne (`cac:InvoiceLine` ou `cac:CreditNoteLine`), plus les attributs d'article (BG-32) | BR-FR-27, 28, 30, MV-01, MV-03, MV-05, MV-06, MV-07, MV-08, MV-09, MV-10, MV-14, BD-14 |
| `BR-FR-PARTIES` | Une rule par partie, par lieu de livraison et par adresse électronique ; identifiants 0224, 0002 et 0231 | BR-FR-09, 23, 24, 25, 26, 32, CO-10 |
| `BR-FR-TVA` | Une rule par nœud de TVA (remise ou charge de document, ventilation, ligne), taux, codes d'exonération | BR-FR-15, 16, DEC-04, et la nouvelle CO-18 |
| `BR-FR-FORMATS` | Identifiants de facture, dates, types de document, pièces jointes, montants, quantités, prix | BR-FR-01, 02, 03, 04, 17, DEC-01, DEC-02, DEC-03, MV-13, BD-13 |

Un **index des règles**, placé après les fonctions, donne pour chaque règle (dans l'ordre BR-FR, CO, DEC, MV/BD) son pattern, ses nœuds de contexte et les identifiants de ses asserts.

### 2.2 Suppression des masquages et règles inopérantes

Dans un pattern, une seule rule s'exécute par nœud : la première dont le contexte correspond. Pour regrouper sans masquer :

- les règles qui portent sur le même nœud sont réunies dans **une seule rule** ;
- les conditions qui étaient dans le contexte passent dans le test, sous la forme `not(condition) or (test)`.

Masquages et défauts de la V1.4 corrigés :

| Règle | Défaut en V1.4 | Correction en V1.5 |
|---|---|---|
| BR-FR-27 | Contexte `ubl:Invoice/cac:Item/...` : l'article est sous la ligne, **la règle ne se déclenchait jamais** | Contexte `cac:InvoiceLine/cac:Item/cac:AdditionalItemProperty` (et avoir) |
| BR-FR-29 | Comptage des AFL et AVV **dans chaque** `AdditionalDocumentReference`, qui n'a qu'un `cbc:ID` : le doublon n'était jamais détecté | Comptage sur toute la facture, objets facturés (`DocumentTypeCode` 130) |
| BR-FR-30 | Même défaut au niveau ligne (`DocumentReference`) | Comptage sur toute la ligne |
| BR-FR-09 (EXT-FR-FE-146) | Contexte sur `DeliveryLocation`, puis recherche de `cac:DeliveryLocation/cbc:ID` sous ce nœud : **le SIRET n'était jamais trouvé** | Contexte sur `cac:Delivery` de la ligne |
| BR-FR-10 | Contexte sur `PartyLegalEntity` : un vendeur **sans** `PartyLegalEntity` n'était pas signalé | Contexte sur la racine |
| BR-FR-16 (BT-103) | Rule de même contexte que BT-96 : **elle ne s'exécutait jamais** | Une seule rule BT-96 / BT-103 |
| BR-FR-16 (BT-152) | Contexte `cac:InvoiceLine/...` : les **lignes d'avoir** n'étaient pas contrôlées | `cac:InvoiceLine` et `cac:CreditNoteLine` |
| BR-FR-03 (BT-9) | Contexte `cn:CreditNote/cbc:DueDate`, qui n'existe pas en UBL : la date d'échéance d'un **avoir** n'était pas contrôlée | `cn:CreditNote/cac:PaymentMeans/cbc:PaymentDueDate` |
| BR-FR-DEC-01 (BT-111) | Rule de même contexte que BT-110 : **elle ne s'exécutait jamais** | Une seule rule BT-110 / BT-111 |
| BR-FR-01 | Le format était contrôlé deux fois (BR-FR-01 et BR-FR-02) : double erreur | BR-FR-01 = longueur, BR-FR-02 = format |
| BR-FR-15 | Second assert L / M redondant avec le premier (double erreur) ; identifiant `BR-FR-08_BT-151-2` erroné | Un seul assert par BT |
| BR-FR-MV-12 | `preceding::` comparait avec tous les AFL précédents, y compris ceux des lignes DETAIL : faux positifs possibles | Comparaison limitée aux AFL des lignes GROUP sans parent |
| BR-FR-CO-09 (BT-23-3) | `string($dueDate)` sur deux dates (DueDate et PaymentDueDate) : erreur dynamique | Variable `$dueDates` |
| BR-FR-MV-01, MV-11 | `let` au niveau du pattern, `$invoiceID` défini dans MV-01 et utilisé par les autres patterns | Variables globales ; tous les `let` en tête de rule (norme ISO Schematron) |

### 2.3 Documentation dans le fichier

- Index des règles (§2.1).
- Chaque variable globale porte un commentaire « utilisée par » qui liste les règles et les variables qui l'utilisent.
- Chaque regroupement est commenté (`MODIF V1.5`), avec la consigne à suivre avant d'ajouter une rule dans un pattern.

---

## 3. Robustesse XPath

| Technique | Objectif | Exemples |
|---|---|---|
| `(élément)[1]` | Éviter l'erreur XPTY0004 lorsqu'un élément est répété | BR-FR-09, 10, 12, 13, 21/22, CO-03, CO-09, CO-15, MV-06/07 |
| `normalize-space()` | Ignorer les espaces parasites, rejeter les valeurs vides | Codes, `schemeID`, `unitCode`, `currencyID`, sous-types de ligne |
| `castable as xs:decimal` | Signaler un montant non numérique sans erreur dynamique | CO-09, MV-05, MV-09, MV-10 |
| `[0-9]` au lieu de `\d` | `\d` accepte tous les chiffres Unicode | SIREN, SIRET, montants, quantités, taux |
| `castable as xs:date` | Contrôle de date simple et exact | BR-FR-03 |
| Contextes ancrés sur la racine (`/*/`, `ubl:Invoice/…`, `cn:CreditNote/…`) | Contextes précis, factures et avoirs traités de la même façon | BR-FR-03, 09, 23, 25, DEC-01 |
| Lecture des notes `#CODE#valeur` | Toutes les notes BAR et TXD lues, valeur jusqu'au `#` suivant | BR-FR-20/31, CO-14 |
| Indicateur `ChargeIndicator` | Accepter `true` / `false` et `1` / `0`, distinguer remise et charge dans les messages | BR-FR-15, 16, DEC-01, DEC-04 |
| Valeurs dans les messages | Diagnostic plus rapide : numéro de ligne, valeurs trouvées, valeurs acceptées, emplacement | Tous les asserts |

---

## 4. Variables globales, paramètre et clés XSLT

### 4.1 Variables globales (`<let>` au niveau du schéma)

| Variable | Contenu |
|---|---|
| `$isPeppol`, `$peppolCustomizationID` | Facture Peppol BIS Billing 3.0 (`cbc:CustomizationID`) |
| `$cadreDeFacturation`, `$cadreDeFacturationCodes` | Cadre de facturation (BT-23) : `cbc:ProfileID`, ou en Peppol l'`AdditionalDocumentReference` de description `CADRE_DE_FACTURATION` ; liste des 20 cadres autorisés |
| `$isSpecialContract`, `$isSpecialContractMV`, `$isSpecialContractBD` | Cadres S8, B8, M8, S9, B9, M9 |
| `$typeCode`, `$documentTypeCodes` | Type de document (BT-3, `InvoiceTypeCode` ou `CreditNoteTypeCode`) et liste des 16 types autorisés, triée |
| `$creditNoteTypeCodes`, `$priorRefCreditNoteTypeCodes`, `$selfBilledTypeCodes`, `$correctiveTypeCodes`, `$prePaymentTypeCodes`, `$mvCorrectionTypeCodes`, `$bdCorrectionTypeCodes` | Familles de types de document, avec les booléens `$isCreditNote`, `$needsPriorRef`, `$isSelfBilled`, `$isCorrective`, `$isMVCorrection`, `$isBDCorrection` |
| `$paidCdfCodes`, `$finalInvCdfCodes`, `$specialContractCodes`, `$avvAllowedCodes` | Familles de cadres de facturation |
| `$invCurrency`, `$accCurrency`, `$minorCurrencyUnit` | Devises BT-5 et BT-6, plus petite unité monétaire (1 pour les devises sans décimale, sinon 0,01) |
| `$sellerID`, `$buyerID`, `$invoiceID`, `$issueDate`, `$dueDates` | SIREN du vendeur et de l'acheteur (CompanyID de schéma 0002, à défaut premier CompanyID), BT-1, BT-2, BT-9 non vides (`DueDate` ou `PaymentDueDate`) |
| `$vatRates`, `$vatRatePattern`, `$vatCategoryCodes`, `$attachmentCodes`, `$barTreatmentCodes` | Taux de TVA, catégories de TVA, codes de pièces jointes, traitements BAR |
| `$idPattern`, `$maxInvIDLength`, `$maxEndpointLength`, `$maxCodeRoutageLength` | Format des identifiants (BR-FR-02) et longueurs maximales (35, 125, 100) |
| `$hasAUID`, `$isAUMember`, `$txdValue` | Assujetti unique (CO-13 à CO-15) |
| `$barNoteValue`, `$barParamValue`, `$barTreatment`, `$barSource` | Traitement BAR retenu et sa source |

Les listes de codes sont comparées par égalité de séquence (`= $liste`) et affichées dans les messages par `string-join`.

### 4.2 Paramètre externe `bar`

Le traitement BAR retenu est, dans l'ordre :

1. la valeur de la première note `#BAR#valeur` non vide ;
2. sinon, la valeur du paramètre XSLT `bar` passé au lancement de la validation ;
3. sinon, `NOT_SPECIFIED`.

BR-FR-11, BR-FR-16, BR-FR-21 et BR-FR-22 s'appliquent donc aussi aux factures sans note BAR lorsque la plateforme fournit le paramètre. Un bloc de variables à activer est fourni en commentaire pour les processeurs qui ne savent pas passer de paramètre.

### 4.3 Clés XSLT

| Clé | Usage |
|---|---|
| `lineByID` | Ligne parente retrouvée par son identifiant (BR-FR-MV-06, MV-07) |
| `childLinesByParent` | Lignes filles d'une ligne GROUP, retrouvées par l'identifiant de leur ligne parente (`BillingReferenceLine/cbc:ID` de la première référence à la facture elle-même ayant un sous-type). Définition identique à l'EXTENDED-CTC-FR-UBL ; utilisée par BR-FR-MV-05 et MV-10 |

### 4.4 Fonctions

| Fonction | Évolution |
|---|---|
| `is-valid-date-format` | Format AAAA-MM-JJ par `castable as xs:date`. Espaces de début et de fin tolérés, fuseau horaire refusé |
| `is-valid-schemeid-format` | Le caractère « + » n'est plus autorisé (BR-FR-23, BR-FR-24) |
| `is-valid-decimal-*`, `is-valid-percent-4-2-positive` | `[0-9]` au lieu de `\d` ; longueur mesurée par `translate` au lieu de `replace` (même résultat) |
| `check-siret-siren-coherence` | `[0-9]` au lieu de `\d` |
| `is-valid-id-format` | Supprimée : BR-FR-02 utilise `$idPattern` sur la valeur brute (tabulation ou retour à la ligne en début ou fin refusés) |
| `is-valid-document-type-code`, `is-valid-billing-mode`, `is-valid-bar-treatment`, `is-valid-eas-code`, `is-valid-vat-category-code`, `is-valid-vat-rate`, `is-valid-attachment-code`, `isSpecialContract`, `isSpecialContractMV`, `isSpecialContractBD` | Supprimées, remplacées par des variables globales (`is-valid-eas-code` n'était utilisée par aucune règle) |

---

## 5. Optimisation

| Technique | Effet |
|---|---|
| 5 patterns au lieu de 59 | 5 parcours du document au lieu de 59 |
| Variables globales | Cadre, type, devises, identifiants calculés une seule fois par document |
| Conditions dans les tests (`not($isSpecialContract) or …`) | Le test s'arrête dès que la condition est fausse : les règles MV/BD ne coûtent presque rien sur une facture courante |
| Variables coûteuses protégées (`if (…) then … else ()`) | Lignes GROUP, sous-lignes, ventilations liées, ligne parente, lignes DETAIL : calculées seulement quand la règle s'applique |
| Variables communes dans une rule | Une expression partagée par plusieurs règles est calculée une seule fois (notes, adresses électroniques, lignes GROUP sans parent, numéro AFL…) |
| Clés `lineByID` et `childLinesByParent` | Ligne parente et lignes filles trouvées sans reparcourir les lignes : le coût reste proportionnel au nombre de lignes, y compris sur les factures S8 |

Mesures (Saxon 12, médiane, factures sans erreur) entre le fichier V1.4.0.04 d'origine et la version `BR-FR-Flux2-Schematron-UBL-OPT` :

| Facture | V1.4.0.04 | V1.5 OPT | Gain |
|---|---|---|---|
| S1, 50 lignes | 74 ms | 14 ms | × 5,1 |
| S1, 1 000 lignes | 1 350 ms | 257 ms | × 5,3 |
| S1, 3 000 lignes | 4 382 ms | 745 ms | × 5,9 |
| S8, 50 lignes | 113 ms | 21 ms | × 5,4 |
| S8, 1 000 lignes | 3 316 ms | 420 ms | × 7,9 |
| S8, 3 000 lignes | 16 787 ms | 1 446 ms | × 11,6 |

Sur les factures multi-vendeur (S8), le temps par ligne de la V1.4 augmente avec la taille de la facture (3,3 ms à 1 000 lignes, 5,6 ms à 3 000 lignes) : plusieurs règles reparcourent toutes les lignes pour chaque ligne (recherche de la ligne parente MV-06/07, lignes enfants MV-05/10, `preceding::` de MV-12). En V1.5, il reste à peu près constant (0,42 à 0,48 ms) grâce aux clés `lineByID` et `childLinesByParent`. La compilation est aussi plus rapide (144 ms contre 239 ms).

Le gain vient surtout du regroupement : la même V1.5 organisée en 49 patterns séparés est environ 4 fois plus lente que la version à 5 patterns.

L'équivalence entre la version à 49 patterns et la version à 5 patterns a été vérifiée sur 101 factures et avoirs de test, avec 4 valeurs du paramètre `bar` (404 validations) : elles produisent exactement les mêmes erreurs (identifiant, gravité, emplacement, texte).

> ℹ️ Isoler les règles MV/BD dans un pattern dédié a été mesuré : c'est plus lent (environ +10 %), car un pattern de plus coûte un parcours complet même quand aucune de ses rules ne s'applique.

---

## 6. Règles refondues

### 6.1 Identifiants, dates et codes (BR-FR-01 à BR-FR-08)

| Règle | Évolution |
|---|---|
| BR-FR-01 / 02 | BR-FR-01 contrôle la longueur (valeur normalisée), BR-FR-02 le format (valeur brute). Numéro de ligne pour EXT-FR-FE-136 |
| BR-FR-03 | Contextes ancrés ; BT-9 de l'avoir (`PaymentDueDate`) contrôlé. Message corrigé : format AAAA-MM-JJ (la V1.4 annonçait AAAAMMJJ) |
| BR-FR-04 | Code normalisé, liste unique `$documentTypeCodes` affichée dans le message |
| BR-FR-05 / 06 | Identifiants par code (`_PMT`, `_PMD`, `_AAB`, `_TXD`) au lieu de `-1`, `-2`… |
| BR-FR-08 | Cadre lu dans `cbc:ProfileID` ou, en Peppol, dans la référence `CADRE_DE_FACTURATION` ; source indiquée dans le message |

### 6.2 Parties et identifiants (BR-FR-09 à 13, 23 à 26, 32, CO-10)

| Règle | Évolution |
|---|---|
| BR-FR-09 | Premier SIRET et premier SIREN normalisés ; EXT-FR-FE-146 corrigé (§2.2). Le message indique « SIREN absent » quand le repli sur le SIRET s'applique |
| BR-FR-10 | Contexte racine (§2.2) ; le message distingue identifiant absent, vide ou invalide |
| BR-FR-11 | S'applique dès que le traitement retenu est B2B (note ou paramètre) ; la source est indiquée |
| BR-FR-12 / 13 | Premier EndpointID ; une adresse présente mais vide est rejetée |
| BR-FR-23 | « + » refusé ; `schemeID` normalisé ; partie nommée dans le message |
| BR-FR-24 / 26 | Format et longueur dans la même rule ; longueur sur la valeur normalisée |
| BR-FR-25 | Longueur sur la valeur normalisée ; schéma affiché |
| BR-FR-32 | Contextes sans `//` ; valeur et emplacement dans le message |
| BR-FR-CO-10 | Un `schemeID` vide est rejeté (la V1.4 ne refusait que l'attribut absent) ; les schémas en double sont listés |

### 6.3 Traitement BAR (BR-FR-20, 21, 22, 31)

| Règle | Évolution |
|---|---|
| BR-FR-31_BT-21 | Toutes les notes BAR doivent porter **la même** valeur ; deux notes BAR identiques sont acceptées (la V1.4 les rejetait) |
| BR-FR-31_BT-22 | Valeur de **chaque** note BAR contrôlée (la V1.4 ne lisait que la première) |
| BR-FR-20_BT-21 | Contrôle désormais la valeur du **paramètre** `bar` |
| BR-FR-21 / 22 | SIREN pris sur `$buyerID` / `$sellerID` ; **un SIREN vide est rejeté** (en V1.4, `starts-with(x, '')` était toujours vrai) |

### 6.4 TVA (BR-FR-15 à 18)

| Règle | Évolution |
|---|---|
| BR-FR-15 | Un seul assert par BT. **Un code de catégorie absent est rejeté** (la V1.4 l'acceptait), sauf sur les lignes GROUP et INFORMATION. Remise et charge distinguées |
| BR-FR-16 | **Non contrôlée si le traitement est B2CINT.** BT-103 et BT-152 des avoirs contrôlés (§2.2). Taux comparés numériquement à `$vatRates` (2 décimales au plus, sans espace ni zéro initial) |
| BR-FR-17 | Description normalisée ; en Peppol, `CADRE_DE_FACTURATION` est accepté |
| BR-FR-18 | Description normalisée |

### 6.5 Attributs d'article et objets facturés (BR-FR-27 à 30)

| Règle | Évolution |
|---|---|
| BR-FR-27 | Contexte corrigé (§2.2) ; numéro de ligne |
| BR-FR-28 | Même rule que BR-FR-27 ; `unitCode` normalisé ; le message précise la situation |
| BR-FR-29 / 30 | Comptage corrigé (§2.2) ; seuls les objets facturés (`DocumentTypeCode` 130) sont comptés ; valeurs listées |

### 6.6 Cohérences (CO-03 à CO-15)

| Règle | Évolution |
|---|---|
| CO-03 | S'applique aussi à un document `Invoice` de type 262 ; premières occurrences normalisées |
| CO-04 | Type lu sur la facture et l'avoir ; nombre de références (BT-25) contrôlé séparément du numéro et de la date (BT-26) |
| CO-05 | Numéros et dates non vides exigés ; un sous-type vide vaut DETAIL ; lignes sans référence listées |
| CO-07 | Dates d'échéance antérieures listées ; cadre Peppol pris en compte |
| **CO-09** | Arrondi pris en compte : **BT-112 = BT-113 − BT-114** (V1.4 : BT-113 = BT-112) |
| CO-12 | Montant de TVA en EUR non vide exigé ; `currencyID` normalisé |
| CO-14 / 15 | Toutes les notes TXD lues ; CO-15 exige un numéro de TVA (`TaxScheme` = VAT) non vide ; le message précise ce qui manque |

### 6.7 Formats numériques (DEC-01 à DEC-04)

| Règle | Évolution |
|---|---|
| DEC-01 | BT-110 et BT-111 réunis (§2.2) ; contextes ancrés sur la racine ; remise et charge distinguées ; numéro de ligne. Montant total de TVA de la ligne (EXT-FR-FE-181 / 182) contrôlé par une rule dédiée (§7) |
| DEC-02 | Contexte sur `BaseQuantity` (BT-149) ; une quantité de base vide est rejetée |
| DEC-03 | Contexte sur `PriceAmount` (BT-146) ; un prix vide est rejeté. Le message indique si un montant négatif est autorisé (S9, B9, M9) |
| DEC-04 | Message corrigé : un taux nul est autorisé |

### 6.8 Multi-vendeur et bidirectionnel (MV, BD)

| Règle | Évolution |
|---|---|
| MV-01 | Numéro de facture normalisé ; plusieurs références de ligne gérées |
| MV-02 | Un `BillingReferenceLine` vide vaut absent |
| BD-02 | Asserts BT-30 et BT-47 remplacés par GROUP-ROLES ; titre ajouté |
| **MV-03** | **AVV** : liste blanche `$avvAllowedCodes` (cadres hors familles 8 et 9) au lieu de l'exclusion de M8, S8, B8 seulement. EXT-FR-FE-182 exigé seulement si BT-6 diffère de BT-5 |
| MV-05 | Lignes enfants DETAIL ou GROUP, trouvées par la clé `childLinesByParent`. Tolérance d'une unité monétaire minimale par ligne enfant (minimum 1) |
| MV-06 / 07 / 08 | Ligne parente par la clé `lineByID` ; présence et cohérence avec la parente signalées séparément. Si la parente n'existe pas, l'EXTENDED-CTC-FR le signale |
| MV-09 / 10 | Montants `castable` ; tolérance d'une unité monétaire minimale par ventilation (MV-09) ou par sous-ligne (MV-10), au moins une |
| **MV-11** | Simplifiée et signalée une seule fois : une ligne GROUP sans parent du vendeur principal porte un AFL égal au BT-1 |
| MV-12 | Faux positifs supprimés (§2.2) ; doublons listés |
| MV-13 / BD-13 | Liste `$selfBilledTypeCodes` ; titre de BD-13 corrigé |
| MV-14 / BD-14 | Une date est exigée sur **chaque** référence antérieure renseignée |

---

## 7. Nouvelles règles

| Règle | Gravité | Objet |
|---|---|---|
| **BR-FR-BT-6_BT-5** | warning | BT-6, s'il est présent, doit être différent de BT-5 |
| **BR-FR-CO-13_BT-29-1** | fatal | Une note TXD « MEMBRE_ASSUJETTI_UNIQUE » exige un identifiant du vendeur de schéma 0231 |
| **BR-FR-CO-18-BT** | fatal | VATEX-FR-CNWVAT réservé aux avoirs (BT-121, EXT-FR-FE-179, 188, 190) |
| **BR-FR-20_BAR-MISMATCH** | warning | Note BAR et paramètre `bar` valides mais différents (la note est retenue) |
| **BR-FR-31_BT-22** | fatal | Valeur de chaque note BAR dans la liste |
| **BR-FR-CO-04_BT-26** | fatal | Référence antérieure d'une facture rectificative avec numéro et date |
| **BR-FR-MV-05_BT-131** | fatal | Total HT d'une ligne GROUP sans parent obligatoire et numérique |
| **BR-FR-MV-06_EXT-FR-FE-167-PARENT**, **BR-FR-MV-07_BT-128-PARENT** | fatal | Cohérence avec la ligne parente (séparée du contrôle de présence) |
| **BR-FR-MV-08_EXT-FR-FE-178** | fatal | Motif d'exonération obligatoire sur les lignes DETAIL (séparé du préfixe `#numéro#`) |
| **BR-FR-MV-10_EXT-FR-FE-184-FORMAT** | fatal | Montant TTC d'une ligne GROUP valide s'il est présent |
| **BR-FR-BD-02_GROUP-ROLES** | fatal | Les deux lignes GROUP sans parent portent l'une le SIREN du vendeur, l'autre celui de l'acheteur |
| **BR-FR-DEC-01_EXT-FR-FE-181_182** | fatal | Format du montant total de TVA de la ligne (`cac:InvoiceLine/cac:TaxTotal/cbc:TaxAmount`), en devise de facture (EXT-FR-FE-181) ou de comptabilisation (EXT-FR-FE-182) : 2 décimales au plus, 19 caractères au plus |

---

## 8. Règles assouplies, supprimées et identifiants modifiés

### 8.1 Assouplissements

- BR-FR-31 : plusieurs notes BAR de même valeur acceptées.
- BR-FR-03, 04, 08, 17, 18 : espaces de début et de fin tolérés.
- BR-FR-16 : non contrôlée pour le traitement B2CINT.
- BR-FR-17 : `CADRE_DE_FACTURATION` accepté en Peppol.
- BR-FR-MV-03 (EXT-FR-FE-182) : exigé seulement si BT-6 ≠ BT-5.
- MV-05, MV-09, MV-10 : tolérance d'au moins une unité monétaire minimale.

### 8.2 Supprimés

| Élément | Raison |
|---|---|
| BR-FR-01_BT-1-2, BR-FR-01_BT-25-2, BR-FR-01_EXT-FR-FE-136-2 | Format déjà contrôlé par BR-FR-02 (double erreur) |
| BR-FR-15_BT-95_BT-102-2, BR-FR-15_BT-118-2, BR-FR-08_BT-151-2 | Codes L et M déjà refusés par l'assert principal (double erreur) |
| BR-FR-BD-02_BT-30, BR-FR-BD-02_BT-47 | Remplacés par BR-FR-BD-02_GROUP-ROLES |
| 11 fonctions (7 listes de codes, `isSpecialContract`, `isSpecialContractMV`, `isSpecialContractBD` et `is-valid-id-format`) ; il en reste 8 sur 19 | Remplacées par des variables globales (§4.4) |

### 8.3 Identifiants d'assert modifiés

| V1.4.0.04 | V1.5.0 |
|---|---|
| BR-FR-01_BT-1-1, BR-FR-01_BT-25-1, BR-FR-01_EXT-FR-FE-136-1 | BR-FR-01_BT-1, BR-FR-01_BT-25, BR-FR-01_EXT-FR-FE-136 |
| BR-FR-05_BT-22-1 / -2 / -3 | BR-FR-05_BT-22_PMT / _PMD / _AAB |
| BR-FR-06_BT-21-1 / -2 / -3 / -4 | BR-FR-06_BT-21_PMT / _PMD / _AAB / _TXD |
| BR-FR-15_BT-95_BT-102-1 | BR-FR-15_BT-95_BT-102 |
| BR-FR-15_BT-118-1 | BR-FR-15_BT-118 |
| BR-FR-15_BT-151-1 | BR-FR-15_BT-151 |
| BR-FR-16_BT-96, BR-FR-16_BT-103 | BR-FR-16_BT-96_BT-103 |
| BR-FR-20_BT-21 (valeur de la note) | BR-FR-31_BT-22 ; BR-FR-20_BT-21 contrôle le paramètre `bar` |
| BR-FR-28-Value | BR-FR-28_BG-32 |
| BR-FR-30_BT-21 (pattern BR-FR-31) | BR-FR-31_BT-21 |
| BR-FR-32-LEGALID, BR-FR-32-ID | BR-FR-32_LEGALID, BR-FR-32_GLOBALID |
| BR-FR-CO-04_BT-3 | BR-FR-CO-04_BT-25 (+ BR-FR-CO-04_BT-26) |
| BR-FR-DEC-01_BT-110, BR-FR-DEC-01_BT-111 | BR-FR-DEC-01_BT-110_BT-111 |
| BR-FR-DEC-01_BT-110 sur un montant de TVA de ligne (contexte relatif) | BR-FR-DEC-01_EXT-FR-FE-181_182 |
| BR-FR-MV-08_BT-128 (présence et préfixe) | BR-FR-MV-08_EXT-FR-FE-178 (présence), BR-FR-MV-08_BT-128 (préfixe) |
| BR-FR-MV-BD_BT-3 | BR-FR-BD-13_BT-3 |
| BR-FR-MV-14-EXT-FR-FE-136 / 138 | BR-FR-MV-14_EXT-FR-FE-136 / 138 |
| BR-FR-BD-14-EXT-FR-FE-136 / 138 | BR-FR-BD-14_EXT-FR-FE-136 / 138 |

Les identifiants de pattern changent tous (5 patterns au lieu de 59). Un outil qui filtre les résultats par pattern doit utiliser les identifiants d'assert. Les identifiants d'assert UBL sont désormais **identiques à ceux du CII**.

---

## 9. Impacts pour les émetteurs et les plateformes

### 9.1 Nouveaux rejets possibles

- Règles auparavant inopérantes : BR-FR-27 (attributs d'article), BR-FR-29 et 30 (AFL et AVV en double), BR-FR-09 (SIRET du lieu de livraison de ligne), BR-FR-10 (vendeur sans entité juridique), BR-FR-16 (taux des lignes d'avoir), BR-FR-03 (date d'échéance des avoirs), BR-FR-DEC-01 (BT-111).
- Code de catégorie de TVA absent hors lignes GROUP ou INFORMATION (BR-FR-15).
- Caractère « + » dans les adresses 0225 et les codes de routage 0224 (BR-FR-23, BR-FR-24).
- Tabulation ou retour à la ligne en début ou fin d'identifiant de facture (BR-FR-02).
- Adresse électronique, prix, quantité de base, description de pièce jointe ou `schemeID` présents mais vides (BR-FR-12, 13, 17, DEC-02, DEC-03, CO-10).
- Note BAR de valeur non autorisée, même si elle n'est pas la première (BR-FR-31_BT-22).
- SIREN vide en traitement B2B (BR-FR-21, BR-FR-22).
- Facture déjà payée dont BT-112 ≠ BT-113 − BT-114 (CO-09).
- Facture rectificative dont la référence antérieure n'a pas de numéro ou de date (CO-04).
- Note TXD « MEMBRE_ASSUJETTI_UNIQUE » sans identifiant 0231 (CO-13) ; représentant fiscal sans numéro de TVA de schéma VAT (CO-15) ; VATEX-FR-CNWVAT hors avoir (CO-18).
- Cadres 8 et 9 : AVV hors liste (MV-03) ; date manquante sur une référence antérieure (MV-14, BD-14).

### 9.2 Montant de TVA de ligne

En V1.4, le contexte relatif `cac:TaxTotal/cbc:TaxAmount` de BR-FR-DEC-01 contrôlait aussi, sans le dire, le montant de TVA de ligne (EXT-FR-FE-181), avec l'identifiant BR-FR-DEC-01_BT-110. En V1.5, le contexte BT-110 / BT-111 est ancré sur la racine et le montant de ligne a sa propre rule : BR-FR-DEC-01_EXT-FR-FE-181_182, qui distingue la devise de facture (EXT-FR-FE-181) et la devise de comptabilisation (EXT-FR-FE-182). Le contrôle est inchangé, seul l'identifiant change.

### 9.3 Intégration

- Passer le paramètre `bar` quand la plateforme connaît le traitement et que la facture n'a pas de note BAR. Sans paramètre ni note, BR-FR-11, 21 et 22 (traitement B2B) ne s'appliquent pas, et BR-FR-16 s'applique.
- Factures Peppol : le cadre de facturation doit figurer dans une `AdditionalDocumentReference` de description `CADRE_DE_FACTURATION`.
- Mettre à jour les tables de correspondance des identifiants (§8.3).
- BR-FR-BT-6 et BR-FR-20_BAR-MISMATCH sont des avertissements et ne bloquent pas la facture.

---