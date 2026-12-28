# Note de version – Schematron BR-FR-Flux2-CII V1.5.0 (BETA)

| | |
|---|---|
| **Version** | V1.5.0_BETA (`BR-FR-Flux2-Schematron-CII-OPT`), uniquement pour tests et validation |
| **Version précédente** | V1.4.0.04 (fix04 du 2026-09-04), mode FATAL applicable au 1er octobre 2026 |
| **Application** | Émission et réception en janvier 2027 (date exacte à confirmer) |
| **Syntaxe** | UN/CEFACT CII D22B |
| **Complément de** | Schematron EXTENDED-CTC-FR-CII V1.5.0 |
| **Licence** | EUPL V1.2 (l'en-tête V1.4 indiquait par erreur « EUPL 1.4.0 ») |
| **Mainteneur** | FNFE-MPE |

---

## 1. Synthèse

La V1.5.0 réorganise le Schematron des règles françaises du flux 2 (BR-FR) pour le rendre plus rapide, plus robuste et plus facile à maintenir. Elle corrige des règles qui ne se déclenchaient jamais et ajoute quelques contrôles.

Les évolutions principales sont les suivantes :

- **Réorganisation** : 58 patterns en V1.4 (140 rules, 171 asserts), **5 patterns** en V1.5 (77 rules, 178 asserts), sans aucun masquage entre règles.
- **Variables globales** : listes de codes, cadre de facturation, type de document, devises, identifiants, traitement BAR. Elles remplacent les fonctions de listes de codes.
- **Clés XSLT** (`xsl:key`) pour retrouver la ligne parente et les lignes filles.
- **Paramètre externe `bar`** : le traitement BAR peut être fourni à la validation quand la facture n'a pas de note BAR.
- **Optimisation** : environ 6 fois plus rapide que la V1.4.0.04 sur une facture courante, jusqu'à 11 fois sur une facture multi-vendeur de 3 000 lignes (§5).
- **Robustesse XPath** : `[1]`, `normalize-space`, `castable as xs:decimal`, `[0-9]` au lieu de `\d`.
- **Corrections** de règles inopérantes ou masquées : BR-FR-30, BR-FR-DEC-01 (BT-111), BR-FR-MV-01, BR-FR-MV-03, BR-FR-MV-12.
- **Nouvelles règles** : BR-FR-BT-6, BR-FR-CO-13, BR-FR-CO-18, et des contrôles de présence dans les règles MV et BD.
- **Messages** préfixés par l'identifiant entre crochets (`[BR-FR-xx_BT-yy]`), harmonisés avec l'UBL. Ils donnent la valeur trouvée, le numéro de ligne (BT-126) et les valeurs acceptées.

> ⚠️ Certaines règles qui ne se déclenchaient jamais en V1.4 sont désormais actives, et plusieurs identifiants d'assert changent. Des factures acceptées en V1.4 peuvent être rejetées en V1.5 (voir §9), et les tables de correspondance des identifiants doivent être mises à jour (voir §8.3).

---

## 2. Architecture

### 2.1 Réorganisation en 5 patterns

Avec le squelette ISO, chaque pattern correspond à un parcours complet du document. Le passage de 58 à 5 patterns divise d'autant le nombre de parcours.

| Pattern V1.5 | Contenu | Patterns V1.4 repris |
|---|---|---|
| `BR-FR-DOCUMENT` | Une rule par nœud : racine, `ExchangedDocument`, `SupplyChainTradeTransaction`, `ApplicableHeaderTradeAgreement` | BR-FR-05, 06, 08, 10, 11, 12, 13, 18, 20, 21, 22, 29, 31, CO-03, CO-04, CO-05, CO-07, CO-08, CO-09, CO-12, CO-14, CO-15, MV-02, BD-02, MV-11, MV-12, et les nouvelles BR-FR-BT-6 et CO-13 |
| `BR-FR-LIGNES` | Une seule rule pour la ligne (BG-25), plus les attributs d'article (BG-32) | BR-FR-27, 28, 30, MV-01, MV-03, MV-05, MV-06, MV-07, MV-08, MV-09, MV-10, MV-14, BD-14 |
| `BR-FR-PARTIES` | Une rule par partie (10 parties), une rule par adresse électronique, identifiants 0224, 0002 et 0231 | BR-FR-09, 23, 24, 25, 26, 32, CO-10 |
| `BR-FR-TVA` | Une rule par nœud de TVA (remise ou charge de document, ventilation, ligne), taux, codes d'exonération | BR-FR-15, 16, DEC-04, et la nouvelle CO-18 |
| `BR-FR-FORMATS` | Identifiants de facture, dates, types de document, pièces jointes, montants, quantités, prix | BR-FR-01, 02, 03, 04, 17, DEC-01, DEC-02, DEC-03, MV-13, BD-13 |

Un **index des règles**, placé après les fonctions, donne pour chaque règle (dans l'ordre BR-FR, CO, DEC, MV/BD) son pattern, ses nœuds de contexte et les identifiants de ses asserts.

### 2.2 Suppression des masquages

Dans un pattern, une seule rule s'exécute par nœud : la première dont le contexte correspond. Pour regrouper sans masquer :

- les règles qui portent sur le même nœud sont réunies dans **une seule rule** ;
- les conditions qui étaient dans le contexte passent dans le test, sous la forme `not(condition) or (test)`.

Exemples : BR-FR-09 et CO-10 sur les mêmes parties ; BR-FR-23 (filtre 0225) et BR-FR-25 sur le même URIID ; BR-FR-15 et BR-FR-16 (filtre B2CINT) sur les mêmes nœuds de TVA ; BR-FR-04 et MV/BD-13 sur BT-3 ; les sept règles de ligne.

Masquages et défauts de la V1.4 corrigés :

| Règle | Défaut en V1.4 | Correction en V1.5 |
|---|---|---|
| BR-FR-DEC-01 (BT-111) | La rule BT-111 avait le même contexte que la rule BT-110 : **elle ne s'exécutait jamais** | Une seule rule BT-110 / BT-111 |
| BR-FR-30 | XPath erroné (`IncludedSupplyChainTradeLineItem/AdditionalReferencedDocument`) : **la règle ne se déclenchait jamais** | Chemin corrigé : `SpecifiedLineTradeSettlement/AdditionalReferencedDocument` |
| BR-FR-MV-01 | Contexte sur `LineStatusReasonCode` : un sous-type **absent** n'était pas détecté | Contexte sur la ligne |
| BR-FR-MV-03 (AFL, AVV) | Rules sur l'élément AFL ou AVV : leur **absence** n'était pas détectée | Contrôles intégrés à la rule de la ligne GROUP |
| BR-FR-MV-12 | `preceding::ram:IssuerAssignedID` comparait avec tous les IssuerAssignedID précédents (BT-25, BT-18…) : faux positifs | Comparaison limitée aux AFL des lignes GROUP sans parent |
| BR-FR-MV-03, MV-11 | `let` placés entre les asserts (MV-03) et au niveau du pattern (MV-11) | Tous les `let` en tête de rule, comme l'exige la norme ISO Schematron |
| BR-FR-DEC-01 (messages) | Pour BT-92 à BT-111, la balise `value-of` était échappée et s'affichait en texte | Messages corrigés |

### 2.3 Documentation dans le fichier

- Index des règles (§2.1).
- Chaque variable globale porte un commentaire « utilisée par » qui liste les règles et les variables qui l'utilisent.
- Chaque regroupement est commenté (`MODIF V1.5-OPT`), avec la consigne à suivre avant d'ajouter une rule dans un pattern.

---

## 3. Robustesse XPath

| Technique | Objectif | Exemples |
|---|---|---|
| `(élément)[1]` | Éviter l'erreur XPTY0004 lorsqu'un élément est répété | BR-FR-09, 10, 12, 13, 21/22, CO-03, CO-09, CO-15 |
| `normalize-space()` | Ignorer les espaces parasites, rejeter les valeurs vides | Codes, `schemeID`, `unitCode`, `currencyID`, sous-types de ligne |
| `castable as xs:decimal` | Signaler un montant non numérique sans erreur dynamique | CO-09, MV-05, MV-09, MV-10 |
| `[0-9]` au lieu de `\d` | `\d` accepte tous les chiffres Unicode (arabes, devanagari…) | SIREN, SIRET, montants, quantités, taux |
| `castable as xs:date` | Contrôle de date simple et exact | BR-FR-03 |
| Contextes absolus | Remplacer `//` et les chemins relatifs | BR-FR-03, BR-FR-32, CO-10 |
| Indicateur `ChargeIndicator` | Accepter `true` / `false` et `1` / `0`, distinguer remise et charge dans les messages | BR-FR-15, 16, DEC-01, DEC-04 |
| Valeurs dans les messages | Diagnostic plus rapide : numéro de ligne, valeurs trouvées, valeurs acceptées, emplacement | Tous les asserts |

---

## 4. Variables globales, paramètre et clé XSLT

### 4.1 Variables globales (`<let>` au niveau du schéma)

| Variable | Contenu |
|---|---|
| `$cadreDeFacturation`, `$cadreDeFacturationCodes` | Cadre de facturation (BT-23), premier ID normalisé, et liste des 20 cadres autorisés |
| `$isSpecialContract`, `$isSpecialContractMV`, `$isSpecialContractBD` | Cadres S8, B8, M8, S9, B9, M9 |
| `$typeCode`, `$documentTypeCodes` | Type de document (BT-3) et liste des 16 types autorisés, triée |
| `$creditNoteTypeCodes`, `$priorRefCreditNoteTypeCodes`, `$selfBilledTypeCodes`, `$correctiveTypeCodes`, `$prePaymentTypeCodes`, `$mvCorrectionTypeCodes`, `$bdCorrectionTypeCodes` | Familles de types de document, avec les booléens `$isCreditNote`, `$needsPriorRef`, `$isSelfBilled`, `$isCorrective`, `$isMVCorrection`, `$isBDCorrection` |
| `$paidCdfCodes`, `$finalInvCdfCodes`, `$specialContractCodes`, `$avvAllowedCodes` | Familles de cadres de facturation |
| `$invCurrency`, `$accCurrency`, `$minorCurrencyUnit` | Devises BT-5 et BT-6, plus petite unité monétaire (1 pour les devises sans décimale, sinon 0,01) |
| `$sellerID`, `$buyerID`, `$invoiceID`, `$issueDate`, `$dueDates` | SIREN du vendeur et de l'acheteur (schéma 0002, à défaut premier identifiant légal), BT-1, BT-2, BT-9 non vides |
| `$vatRates`, `$vatRatePattern`, `$vatCategoryCodes`, `$attachmentCodes`, `$barTreatmentCodes` | Taux de TVA, catégories de TVA, codes de pièces jointes, traitements BAR |
| `$idPattern`, `$maxInvIDLength`, `$maxEndpointLength`, `$maxCodeRoutageLength` | Format des identifiants (BR-FR-02) et longueurs maximales (35, 125, 100) |
| `$hasAUID`, `$isAUMember`, `$txdValue` | Assujetti unique (CO-13 à CO-15) |
| `$barNoteValue`, `$barParamValue`, `$barTreatment`, `$barSource` | Traitement BAR retenu et sa source |

Les listes de codes sont comparées par égalité de séquence (`= $liste`) et affichées dans les messages par `string-join`.

### 4.2 Paramètre externe `bar`

Le traitement BAR retenu est, dans l'ordre :

1. la valeur de la note de code sujet BAR (BT-22) ;
2. sinon, la valeur du paramètre XSLT `bar` passé au lancement de la validation ;
3. sinon, `NOT_SPECIFIED`.

BR-FR-11, BR-FR-16, BR-FR-21 et BR-FR-22 s'appliquent donc aussi aux factures sans note BAR lorsque la plateforme fournit le paramètre. Un bloc de variables à activer est fourni en commentaire pour les processeurs qui ne savent pas passer de paramètre.

### 4.3 Clés XSLT

| Clé | Usage |
|---|---|
| `lineByID` | Ligne parente retrouvée par son identifiant (BR-FR-MV-06, MV-07), sans reparcourir toutes les lignes pour chaque ligne |
| `childLinesByParent` | Lignes filles d'une ligne GROUP, retrouvées par l'identifiant de leur ligne parente (BR-FR-MV-05, MV-10) |

### 4.4 Fonctions

| Fonction | Évolution |
|---|---|
| `is-valid-date-format` | `castable as xs:date`. La valeur doit faire exactement 8 chiffres (la V1.4 ne contrôlait que les 8 premiers caractères). Espaces de début et de fin tolérés |
| `is-valid-schemeid-format` | Le caractère « + » n'est plus autorisé (BR-FR-23, BR-FR-24) |
| `is-valid-decimal-*`, `is-valid-percent-4-2-positive` | `[0-9]` au lieu de `\d` ; longueur mesurée par `translate` au lieu de `replace` (même résultat, aligné sur l'UBL) |
| `check-siret-siren-coherence` | `[0-9]` au lieu de `\d` |
| `is-valid-id-format` | Supprimée, remplacée par la variable globale `$idPattern` appliquée à la valeur brute : tabulation ou retour à la ligne en début ou fin refusés (BR-FR-02) |
| `is-valid-document-type-code`, `is-valid-billing-mode`, `is-valid-bar-treatment`, `is-valid-eas-code`, `is-valid-vat-category-code`, `is-valid-vat-rate`, `is-valid-attachment-code`, `isSpecialContract`, `isSpecialContractMV`, `isSpecialContractBD` | Supprimées, remplacées par des variables globales (`is-valid-eas-code` n'était utilisée par aucune règle) |

---

## 5. Optimisation

| Technique | Effet |
|---|---|
| 5 patterns au lieu de 58 | 5 parcours du document au lieu de 58 |
| Variables globales | Cadre, type, devises, identifiants calculés une seule fois par document |
| Conditions dans les tests (`not($isSpecialContract) or …`) | Le test s'arrête dès que la condition est fausse : les règles MV/BD ne coûtent presque rien sur une facture courante |
| Variables coûteuses protégées (`if (…) then … else ()`) | Sous-lignes, ventilations liées, ligne parente, lignes DETAIL : calculées seulement quand la règle s'applique |
| Variables communes dans une rule | Une expression partagée par plusieurs règles est calculée une seule fois (adresses électroniques, lignes GROUP sans parent, numéro AFL…) |
| Clés `lineByID` et `childLinesByParent` | Recherche de la ligne parente et des lignes filles sans reparcourir les lignes : le coût reste proportionnel au nombre de lignes, y compris sur les factures S8 |

Mesures (SaxonC 12 HE, temps médian de validation, factures valides générées) :

| Facture | V1.4.0.04 | V1.5 OPT | Gain |
|---|---|---|---|
| S1, 50 lignes | 71 ms | 12 ms | × 5,7 |
| S1, 1 000 lignes | 1 349 ms | 237 ms | × 5,7 |
| S1, 3 000 lignes | 4 183 ms | 650 ms | × 6,4 |
| S8, 50 lignes | 98 ms | 17 ms | × 5,9 |
| S8, 1 000 lignes | 2 466 ms | 311 ms | × 7,9 |
| S8, 3 000 lignes | 12 093 ms | 1 069 ms | × 11,3 |

Sur les factures multi-vendeur (S8), la V1.4 reparcourait toutes les lignes pour chaque ligne GROUP (MV-05, MV-10) et pour chaque ligne (MV-06, MV-07) : son temps augmentait plus vite que le nombre de lignes. Avec les clés XSLT, la V1.5 reste proportionnelle au nombre de lignes. La compilation est aussi plus rapide (128 ms contre 216 ms).

Le gain vient surtout du regroupement : la même V1.5 organisée en 49 patterns séparés est environ 4,5 fois plus lente que la version à 5 patterns.

L'équivalence entre la version à 49 patterns et la version à 5 patterns a été vérifiée sur 89 factures de test, avec 4 valeurs du paramètre `bar` (356 validations) : elles produisent exactement les mêmes erreurs (identifiant, gravité, emplacement, texte).

> ℹ️ Isoler les règles MV/BD dans un pattern dédié a été mesuré : c'est plus lent (+10 % sur 50 lignes), car un pattern de plus coûte un parcours complet même quand aucune de ses rules ne s'applique.

---

## 6. Règles refondues

### 6.1 Identifiants, dates et codes (BR-FR-01 à BR-FR-08)

| Règle | Évolution |
|---|---|
| BR-FR-01 / 02 | Longueur mesurée sur la valeur normalisée, format contrôlé sur la valeur brute. Numéro de ligne pour EXT-FR-FE-136 |
| BR-FR-03 | Contextes absolus. Une valeur de plus de 8 caractères est rejetée |
| BR-FR-04 | Code normalisé, liste unique `$documentTypeCodes` affichée dans le message |
| BR-FR-05 / 06 | Code sujet normalisé |
| BR-FR-08 | Contexte sur la racine : l'absence du bloc `ExchangedDocumentContext` est détectée |

### 6.2 Parties et identifiants (BR-FR-09 à 13, 23 à 26, 32, CO-10)

| Règle | Évolution |
|---|---|
| BR-FR-09 | Premier SIRET et premier SIREN normalisés : plus d'erreur avec plusieurs GlobalID 0009 ou ID 0002. Le message indique « SIREN absent » quand le repli sur le SIRET s'applique |
| BR-FR-10 | Le message distingue identifiant absent, vide ou invalide |
| BR-FR-11 | S'applique dès que le traitement retenu est B2B (note ou paramètre) ; la source est indiquée |
| BR-FR-12 / 13 | Premier URIID ; une adresse électronique présente mais vide est rejetée |
| BR-FR-23 | « + » refusé ; `schemeID` normalisé ; partie nommée dans le message |
| BR-FR-24 / 26 | Format et longueur dans la même rule ; longueur sur la valeur normalisée |
| BR-FR-25 | Longueur sur la valeur normalisée ; schéma affiché |
| BR-FR-32 | Contextes sans `//` ; valeur et emplacement dans le message |
| BR-FR-CO-10 | Un `schemeID` vide est rejeté ; les schémas en double sont listés |

### 6.3 Traitement BAR (BR-FR-20, 21, 22, 31)

| Règle | Évolution |
|---|---|
| BR-FR-31_BT-21 | Toutes les notes BAR doivent porter **la même** valeur ; deux notes BAR identiques sont acceptées |
| BR-FR-31_BT-22 | Valeur de chaque note BAR contrôlée (ancien contrôle de BR-FR-20). Une note BAR vide est ignorée |
| BR-FR-20_BT-21 | Contrôle désormais la valeur du **paramètre** `bar` |
| BR-FR-21 / 22 | SIREN pris sur `$buyerID` / `$sellerID` ; **un SIREN vide est rejeté** (en V1.4, `starts-with(x, '')` était toujours vrai) |

### 6.4 TVA (BR-FR-15 à 18)

| Règle | Évolution |
|---|---|
| BR-FR-15 | Un seul assert par BT (les codes L et M produisaient deux erreurs). Remise et charge distinguées. Code vide toléré sur les lignes GROUP et INFORMATION |
| BR-FR-16 | **Non contrôlée si le traitement est B2CINT.** Taux comparés numériquement à `$vatRates` (2 décimales au plus, sans espace ni zéro initial). Taux présent mais vide rejeté |
| BR-FR-17 | Contexte sur la description (BT-123) des pièces jointes de type 916 ; description vide rejetée |
| BR-FR-18 | Description normalisée |

### 6.5 Attributs d'article et objets facturés (BR-FR-27 à 30)

| Règle | Évolution |
|---|---|
| BR-FR-27 / 28 | Une seule rule BG-32 ; `unitCode` normalisé ; le message précise la situation |
| BR-FR-29 | Seuls les objets facturés (`TypeCode` 130) sont comptés ; un AFL ou AVV sans IssuerAssignedID est détecté |
| BR-FR-30 | XPath corrigé (§2.2), `TypeCode` 130, numéro de ligne |

### 6.6 Cohérences (CO-03 à CO-15)

| Règle | Évolution |
|---|---|
| CO-03 | Premières occurrences normalisées |
| CO-04 | Nombre de références (BT-25) contrôlé séparément du numéro et de la date (BT-26), que le message V1.4 annonçait sans les vérifier |
| CO-05 | Numéros et dates non vides exigés ; un sous-type vide vaut DETAIL ; lignes sans référence listées |
| CO-07 | Dates d'échéance antérieures listées |
| **CO-09** | Arrondi pris en compte : **BT-112 = BT-113 − BT-114** (V1.4 : BT-113 = BT-112) |
| CO-12 | Montant de TVA en EUR non vide exigé ; `currencyID` normalisé |
| CO-14 / 15 | CO-15 exige un numéro de TVA non vide de schéma VA ; le message précise ce qui manque |

### 6.7 Formats numériques (DEC-01 à DEC-04)

| Règle | Évolution |
|---|---|
| DEC-01 | Messages corrigés ; BT-110 et BT-111 réunis (§2.2) ; remise et charge distinguées ; numéro de ligne. Nouveau contrôle du montant total de TVA de la ligne (EXT-FR-FE-181 / 182, §7) |
| DEC-02 | Numéro de ligne, quantité nommée |
| DEC-03 | Le message indique si un montant négatif est autorisé (S9, B9, M9) |
| DEC-04 | Message corrigé : un taux nul est autorisé |

### 6.8 Multi-vendeur et bidirectionnel (MV, BD)

| Règle | Évolution |
|---|---|
| MV-01 | Sous-type absent détecté (§2.2) |
| MV-02 | Un ParentLineID vide vaut absent |
| BD-02 | Asserts BT-31 et BT-47 remplacés par GROUP-ROLES |
| **MV-03** | AFL et AVV **obligatoires** sur la ligne GROUP sans parent. **AVV** : liste blanche `$avvAllowedCodes` (cadres hors familles 8 et 9) au lieu de l'exclusion de M8, S8, B8 seulement. EXT-FR-FE-182 exigé seulement si BT-6 diffère de BT-5 |
| MV-05 | Lignes enfants DETAIL ou GROUP, trouvées par la clé `childLinesByParent`. Tolérance d'une unité monétaire minimale par ligne enfant (minimum 1) |
| MV-06 / 07 / 08 | Ligne parente par la clé `lineByID` ; présence et cohérence avec la parente signalées séparément. Si la parente n'existe pas, BR-FREXT-11 (EXTENDED-CTC-FR) le signale |
| MV-09 / 10 | Montants `castable` ; tolérance d'une unité monétaire minimale par ventilation (MV-09) ou par sous-ligne (MV-10), au moins une |
| **MV-11** | Simplifiée et signalée une seule fois : une ligne GROUP sans parent du vendeur principal porte un AFL égal au BT-1 |
| MV-12 | Faux positifs supprimés (§2.2) ; doublons listés |
| MV-13 / BD-13 | Liste `$selfBilledTypeCodes` |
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
| **BR-FR-DEC-01_EXT-FR-FE-181_182** | fatal | Format du montant total de TVA de la ligne (`SpecifiedTradeSettlementLineMonetarySummation/TaxTotalAmount`), en devise de facture (EXT-FR-FE-181) ou de comptabilisation (EXT-FR-FE-182) : 2 décimales au plus, 19 caractères au plus. Ce montant n'était contrôlé par aucune règle BR-FR en V1.4 |

---

## 8. Règles assouplies, supprimées et identifiants modifiés

### 8.1 Assouplissements

- BR-FR-31 : plusieurs notes BAR de même valeur acceptées ; note BAR vide ignorée.
- BR-FR-03, 04, 05, 06, 08, 18, 20 : espaces de début et de fin tolérés.
- BR-FR-15 : code de catégorie vide toléré sur les lignes GROUP et INFORMATION.
- BR-FR-16 : non contrôlée pour le traitement B2CINT.
- BR-FR-MV-03 (EXT-FR-FE-182) : exigé seulement si BT-6 ≠ BT-5.
- MV-05, MV-09, MV-10 : tolérance d'au moins une unité monétaire minimale.

### 8.2 Supprimés

| Élément | Raison |
|---|---|
| BR-FR-15_BT-95_BT-102_LM, _BT-118_LM, _BT-151_LM | Codes L et M déjà refusés par l'assert principal (double erreur) |
| BR-FR-BD-02_BT-31, BR-FR-BD-02_BT-47 | Remplacés par BR-FR-BD-02_GROUP-ROLES |
| 11 fonctions (10 listes de codes et `is-valid-id-format`) | Remplacées par des variables globales (§4.4) |

### 8.3 Identifiants d'assert modifiés

| V1.4.0.04 | V1.5.0 |
|---|---|
| BR-FR-03_EXT-FR-FE-134, BR-FR-03_EXT-FR-FE-135 | BR-FR-03_BT-134, BR-FR-03_BT-135 |
| BR-FR-15_BT-95_BT-118 | BR-FR-15_BT-118 |
| BR-FR-15_BT-95_BT-151 | BR-FR-15_BT-151 |
| BR-FR-20_BT-21 (valeur de la note) | BR-FR-31_BT-22 ; BR-FR-20_BT-21 contrôle le paramètre `bar` |
| BR-FR-28-Value | BR-FR-28_BG-32 |
| BR-FR-32-LEGALID, BR-FR-32-GLOBALID | BR-FR-32_LEGALID, BR-FR-32_GLOBALID |
| BR-FR-CO-04_BT-4 | BR-FR-CO-04_BT-25 (+ BR-FR-CO-04_BT-26) |
| BR-FR-DEC-01_BT-110, BR-FR-DEC-01_BT-111 | BR-FR-DEC-01_BT-110_BT-111 |
| BR-FR-MV-08_BT-128 (présence et préfixe) | BR-FR-MV-08_EXT-FR-FE-178 (présence), BR-FR-MV-08_BT-128 (préfixe) |
| BR-FR-MV-14-EXT-FR-FE-136 / 138 | BR-FR-MV-14_EXT-FR-FE-136 / 138 |
| BR-FR-BD-14-EXT-FR-FE-136 / 138 | BR-FR-BD-14_EXT-FR-FE-136 / 138 |

Les identifiants de pattern changent tous (5 patterns au lieu de 58). Un outil qui filtre les résultats par pattern doit utiliser les identifiants d'assert.

---

## 9. Impacts pour les émetteurs et les plateformes

### 9.1 Nouveaux rejets possibles

- BR-FR-30 (AFL et AVV de ligne) et BR-FR-DEC-01 (BT-111), auparavant inopérantes.
- Montant total de TVA de ligne (EXT-FR-FE-181 / 182) mal formaté (BR-FR-DEC-01_EXT-FR-FE-181_182, nouveau contrôle).
- Date de plus de 8 caractères, par exemple avec une heure (BR-FR-03).
- Caractère « + » dans les adresses 0225 et les codes de routage 0224 (BR-FR-23, BR-FR-24).
- Tabulation ou retour à la ligne en début ou fin d'identifiant de facture (BR-FR-02).
- Adresse électronique, taux de TVA, description de pièce jointe ou `schemeID` présents mais vides (BR-FR-12, 13, 16, 17, CO-10).
- SIREN vide en traitement B2B (BR-FR-21, BR-FR-22).
- Facture déjà payée dont BT-112 ≠ BT-113 − BT-114 (CO-09).
- Facture rectificative dont la référence antérieure n'a pas de numéro ou de date (CO-04).
- Note TXD « MEMBRE_ASSUJETTI_UNIQUE » sans identifiant 0231 (CO-13) ; VATEX-FR-CNWVAT hors avoir (CO-18).
- Cadres 8 et 9 : sous-type absent (MV-01) ; AFL ou AVV absent, AVV hors liste (MV-03) ; date manquante sur une référence antérieure (MV-14, BD-14).

### 9.2 Intégration

- Passer le paramètre `bar` quand la plateforme connaît le traitement et que la facture n'a pas de note BAR. Sans paramètre ni note, BR-FR-11, 21 et 22 (traitement B2B) ne s'appliquent pas, et BR-FR-16 s'applique.
- Mettre à jour les tables de correspondance des identifiants (§8.3).
- BR-FR-BT-6 et BR-FR-20_BAR-MISMATCH sont des avertissements et ne bloquent pas la facture.

---
