# Note de version – Schematron BR-FR-CDV CDAR V1.5.0 (BETA)

| | |
|---|---|
| **Version** | V1.5.0_BETA (`BR-FR-CDV-Schematron-CDAR`), version OPT, uniquement pour tests et validation |
| **Version précédente** | V1.4.0.04 (fix04 du 4 septembre 2026) |
| **Objet** | Compte-rendu de vie (CDV) au format UN/CEFACT CrossDomainAcknowledgementAndResponse (CDAR) |
| **Application** | Janvier 2027 (dates exactes à confirmer) |
| **Licence** | EUPL V1.2 (l'en-tête V1.4 indiquait par erreur « EUPL version 1.4.0 ») |
| **Mainteneur** | FNFE-MPE |

---

## 1. Synthèse

La V1.5.0 corrige les nombreuses règles de la V1.4 qui ne se déclenchaient jamais, complète les contrôles de format (dates, horodatages, montants, identifiants) et ajoute les contrôles du statut 212 « Encaissée » et du CDV MONO. Elle est restructurée en 3 patterns, ce qui divise environ par deux le temps de validation.

Les évolutions principales sont les suivantes :

- **Règles inopérantes corrigées** : 8 contrôles de présence de la V1.4 ne pouvaient jamais échouer (§4).
- **Contrôles de format** : horodatages au format 204 (AAAAMMJJhhmmss) et dates au format 102 (AAAAMMJJ) vérifiés sur des dates réelles ; longueur et caractères du numéro de facture.
- **Statut 212 « Encaissée »** : la règle BR-FR-CDV-14 est remplacée par BR-FR-CDV-19 (présence du bloc MEN) et BR-FR-CDV-20 (contenu complet du bloc MEN).
- **Motifs de statut** : BR-FR-CDV-15 et BR-FR-CDV-CL-09 tiennent compte du statut propre de chaque détail de statut (MDT-115).
- **CDV MONO** : une seule facture référencée et indicateur MDT-74 à `false` (BR-FR-CDV-21).
- **Architecture** : variables globales, contextes absolus, 3 patterns au lieu de 28.
- **Messages** : messages réécrits, valeur en cause et facture concernée indiquées, préfixe aligné sur l'identifiant de l'assert.

> ⚠️ Plusieurs règles qui ne se déclenchaient jamais en V1.4 sont désormais actives, et plusieurs tests sont plus stricts. Des CDV acceptés en V1.4 peuvent donc être rejetés en V1.5 (§9). Les identifiants des patterns et une partie des identifiants d'asserts changent (§7).

---

## 2. Architecture

### 2.1 Volumétrie

| | V1.4.0.04 | V1.5.0 |
|---|---|---|
| Patterns | 28 | 3 |
| Rules | 30 | 16 |
| Asserts | 43 (40 fatal, 3 warning) | 56 (49 fatal, 7 warning) |
| Variables globales | 0 | 35 |
| Fonctions `xsl:function` | 18 (dont 14 inutilisées) | 7 (dont 4 inutilisées) |

### 2.2 Regroupement en 3 patterns

Chaque pattern entraîne un parcours complet du document, et dans un pattern une seule rule s'exécute par nœud. Toutes les règles portant sur un même nœud sont donc réunies dans une seule rule, et les patterns sont regroupés par niveau du document :

| Pattern V1.5 | Contenu |
|---|---|
| `BR-FR-CDV-ENTETE` | Racine (CDV-01/02, CDV-21, CL-01), document échangé (CDV-03 à 07, CL-02, CL-03), destinataires (CDV-08, CL-04) |
| `BR-FR-CDV-REPONSE` | Document de réponse (CDV-09/18), facture référencée (CDV-10 à 13, 15, 16, 17, 19, CL-05, CL-09) et ses codes (BR-FR-04, CL-06, CL-07, CL-08) |
| `BR-FR-CDV-STATUTS` | Détails de statut (CDV-15, 16, 19, CL-06, CL-09, CL-10) et données à reporter (CDV-20, CL-11, BR-FR-DEC-01) |

- Une condition qui figurait dans le contexte d'une règle (par exemple `[$isSentToPPF]`) est reportée dans chacun de ses asserts sous la forme `not(condition) or (test)`.
- Deux variables locales sont renommées pour éviter les homonymes dans une même rule : `$status15` (BR-FR-CDV-15) et `$statusMDT88` (BR-FR-CDV-CL-05).
- Le fichier contient en commentaire une table de correspondance des règles : pour chacune, sa position dans la version OPT, ses asserts et les conditions reportées.
- Un outil qui filtre les résultats SVRL par identifiant de pattern doit être adapté ; les identifiants d'asserts ne dépendent pas du regroupement.

### 2.3 Variables globales

| Variable | Contenu |
|---|---|
| `$contextParameterMDT2`, `$businessProcessCodes`, `$maxPPFBusinessProcessLength` | Cadre de traitement (MDT-2), valeurs autorisées, longueur maximale pour le PPF (3) |
| `$contextParameterMDT3`, `$isSentToPPF`, `$isNotSentToPPF` | Profil du CDV (MDT-3) : `einvoicingF2` (PPF) ou `invoice` (échanges entre plateformes) |
| `$isRecipientPPF` | Destinataire unique = PPF : rôle DFH, matricule 0000 en schéma 0238 |
| `$ackTypeCode` | Type de CDV (MDT-77) : 23 (traitement) ou 305 (transmission) |
| `$isB2G` | Facture B2G : émetteur 9999 en schéma 0238 |
| `$documentTypeCodes`, `$roleCodesEM`, `$roleCodesDEST` | Types de facture (MDT-91), rôles de l'émetteur et des destinataires |
| `$cdarTransmissionStatusCodes`, `$cdarTreatmentStatusCodes` | Statuts MDT-88 par phase |
| `$cdvStatusCode`, `$reasonRequiredStatusCodes` | Statuts de facture (MDT-105, MDT-115), statuts exigeant un motif |
| `$statusReasonCodes`, `$reasonStatus…`, `$reasonsByStatus` | Motifs de statut (MDT-113), motifs autorisés par statut (couples « statut#motif ») |
| `$requestedActionCodes`, `$MDT207Codes` | Codes action (MDT-121), codes motif de donnée à reporter (MDT-207) |
| `$vatRates`, `$vatRatePattern`, `$currencyCodes` | Taux de TVA, format du taux, devises ISO 4217 (MDG-43) |
| `$maxObjectIDLength`, `$maxInvIDLength`, `$invoiceIDPattern` | Longueur (100 en statut 501, 35 sinon) et caractères du numéro de facture (MDT-87) |

Les listes de codes sont comparées par égalité de séquence (`= $liste`), et non plus par `tokenize()` ou par une suite de `or`.

### 2.4 Fonctions

- **Supprimées**, car inutilisées dans le CDAR : `is-valid-id-format`, `is-valid-document-type-code`, `is-valid-billing-mode`, `check-siret-siren-coherence`, `is-valid-bar-treatment`, `is-valid-eas-code`, `is-valid-vat-category-code`, `is-valid-vat-rate`, `is-valid-attachment-code`, `is-valid-schemeid-format` ; et, remplacées par des variables, `is-valid-invoice-status-code`, `is-valid-status-reason-code`, `is-valid-invoice-action-code`.
- **`custom:is-valid-date-format`** réécrite : date réelle vérifiée par `castable as xs:date`, espaces tolérés, paramètre facultatif.
- **`custom:is-valid-datetime-format`** ajoutée : horodatage au format 204, heure 24 refusée, date réelle.
- **Fonctions décimales** : `\d` remplacé par `[0-9]` (en XPath, `\d` accepte aussi les chiffres non latins).

---

## 3. Robustesse XPath

| Technique | Objectif |
|---|---|
| Contextes absolus `/rsm:CrossDomainAcknowledgementAndResponse/...` | Contexte précis et plus rapide ; plusieurs contextes relatifs V1.4 ne visaient pas le bon nœud |
| `normalize-space()` | Espaces parasites ignorés, valeurs vides refusées |
| `(élément)[1]` | Plus d'erreur XPTY0004 lorsqu'un élément est répété |
| Comparaisons de séquences | `$code = $liste` au lieu de suites de `or` |
| Valeurs dans les messages | Valeur reçue, facture (MDT-87), numéro de destinataire ou de détail de statut |

---

## 4. Règles V1.4 qui ne se déclenchaient jamais

| Règle | Défaut en V1.4 | Correction en V1.5 |
|---|---|---|
| **BR-FR-CDV-01** (MDG-3) | Contexte sur l'élément à contrôler et test `.` : la règle ne s'exécutait que si l'élément était présent, et réussissait alors toujours | Contexte racine, MDT-3 non vide exigé |
| **BR-FR-CDV-04** (MDG-4) | Même défaut (contexte `IssueDateTime`, test `.`) | Contexte `ExchangedDocument` ; présence et format 204 |
| **BR-FR-CDV-05** (MDG-9) | Même défaut (contexte `SenderTradeParty`) | Contexte `ExchangedDocument` |
| **BR-FR-CDV-06** (MDT-21) | Même défaut (contexte `RoleCode`) | Rôle non vide exigé lorsque l'émetteur est présent |
| **BR-FR-CDV-10** (MDT-87) | Même défaut (contexte `IssuerAssignedID`) | Contexte sur la facture référencée ; présence, longueur, caractères |
| **BR-FR-CDV-07_MDT-38_no** | Deuxième rule de même contexte dans le pattern : masquée par la première ; son test (`count(...) ge 0`) était de toute façon toujours vrai | Une seule rule ; MDT-38 interdit en 305 hors PPF |
| **BR-FR-CDV-07_MDT-38_yes** | Contexte `IssuerTradeParty` : un créateur du statut absent n'était pas détecté | Contexte `ExchangedDocument` |
| **BR-FR-CDV-09** (MDT-77) | Contexte `TypeCode` : un type absent n'était pas détecté | Contexte `AcknowledgementDocument` |
| **BR-FR-CDV-13** (MDT-129) | Contexte `IssuerTradeParty` : un vendeur absent n'était pas détecté | Contexte sur la facture référencée |

---

## 5. Règles refondues

| Règle | Évolution |
|---|---|
| **BR-FR-04** (MDT-91) | Contexte ancré, valeur normalisée, liste des valeurs acceptées dans le message |
| **BR-FR-CDV-01 / 02** (MDT-3) | Réunies dans une rule racine, sans double erreur si MDT-3 est absent. BR-FR-CDV-02 est scindée : valeur autorisée (`_MDT-3`) et cohérence avec le PPF (`_MDT-59`, nouvel identifiant). Les **destinataires** sont comptés (la V1.4 comptait leurs GlobalID), et le rôle DFH et le matricule 0000/0238 doivent porter sur le **même** destinataire |
| **BR-FR-CDV-03** (MDT-4) | Identifiant non vide exigé (une balise vide était acceptée) |
| **BR-FR-CDV-04** (MDG-4) | Présence, puis format 204 et date-heure réelle (`_MDG-4_format`, nouveau) |
| **BR-FR-CDV-05 / 06** | Réunies, sans double erreur si l'émetteur est absent |
| **BR-FR-CDV-07** (MDT-38) | Obligatoire en 23 **et en 305 transmis au PPF** ; interdit en 305 hors PPF (aucun GlobalID, même vide) |
| **BR-FR-CDV-08** (MDT-73) | Rôle normalisé, adresse vide refusée, destinataire identifié dans le message |
| **BR-FR-CDV-09 / 18** | Type de CDV (MDT-77) et horodatage de création du statut (MDT-78, nouveau) dans une même rule |
| **BR-FR-CDV-10** (MDT-87) | Présence ; longueur maximale 35 (100 en statut 501, l'objet pouvant ne pas être une facture) ; caractères autorisés (lettres, chiffres, + _ / -) en **warning**, hors statut 501 |
| **BR-FR-CDV-11** (MDG-35) | Statut lu sur la facture courante (la V1.4 testait le statut de toutes les factures) ; date non vide ; format 102 et date réelle (`_MDT-100_format`, nouveau), contrôlés aussi en 501 si la date est fournie |
| **BR-FR-CDV-12** (MDT-105) | Statut non vide exigé |
| **BR-FR-CDV-13** (MDT-129) | Identifiants vides ignorés ; le warning SIREN (schéma 0002) n'est plus émis en plus de l'erreur lorsqu'aucun identifiant n'est fourni |
| **BR-FR-CDV-15** (MDT-113) | Le motif du statut principal (MDT-105) doit figurer dans un détail de statut **sans statut propre** (la V1.4 acceptait un motif de n'importe quel détail, y compris un historique). Un détail de statut qui porte son propre statut (MDT-115) exigeant un motif doit contenir ce motif (`_MDT-115`, nouveau). Libellés corrigés : 206 = Approuvée partiellement, 208 = Suspendue (inversés dans le message V1.4) |
| **BR-FR-CDV-16** (MDT-124-2) | Numéro non vide ; entier de 1 à 999 (`_format`, warning) ; unicité par facture (`_unique`, warning) |
| **BR-FR-CDV-CL-01** (MDT-2) | Contexte racine : MDT-2 contrôlé même si `ExchangedDocumentContext` est absent ; destinataires comptés |
| **BR-FR-CDV-CL-02 / CL-03** | Rôles normalisés, listes en variables, contrôle limité aux types 23 et 305 |
| **BR-FR-CDV-CL-04 / CL-07 / CL-08** | Valeurs normalisées, destinataire ou facture identifié dans le message |
| **BR-FR-CDV-CL-05** (MDT-88) | Contrôle limité aux types 23 et 305. En V1.4, un type MDT-77 absent appliquait les deux listes à la fois |
| **BR-FR-CDV-CL-06** (MDT-105, MDT-115) | Toujours en warning (codes bilatéraux possibles) ; liste complète dans le message (la V1.4 affichait « 200, 201, ..., 228 ») |
| **BR-FR-CDV-CL-09** (MDT-113) | Réécrite (voir ci-dessous) |
| **BR-FR-CDV-CL-10 / CL-11** | Valeurs normalisées ; CL-11 signale en warning un groupe MDG-43 sans code MDT-207 (`_MDG-43_MDT-207`, nouveau) |

### BR-FR-CDV-CL-09 : motifs de statut

- **V1.4** : une rule sur chaque motif, avec 10 asserts (liste générale, puis un assert par statut 200, 206, 207, 208, 210, 210 B2G, 213, 221, 501). Une erreur était émise pour chaque motif en cause.
- **V1.5** :
  - `BR-FR-CDV-CL-09_MDT-113` : motifs inconnus, signalés une seule fois par facture, avec leur liste ;
  - `BR-FR-CDV-CL-09_MDT-105` : motifs des détails de statut sans statut propre, contrôlés selon le statut principal ;
  - `BR-FR-CDV-CL-09_MDT-115` : motifs d'un détail de statut qui porte son propre statut, contrôlés selon ce statut.
- Les motifs autorisés par statut sont définis une seule fois (`$reasonStatus…`), et le choix entre la liste 210 standard et la liste 210 B2G se fait par `$isB2G`.
- Un statut sans liste de motifs (par exemple 212) n'est pas contrôlé par statut, comme en V1.4.
- Un motif vide n'est plus signalé par CL-09 ; l'absence de motif reste détectée par BR-FR-CDV-15 pour les statuts qui l'exigent.

---

## 6. Nouvelles règles

| Règle | Gravité | Objet |
|---|---|---|
| **BR-FR-CDV-17** (MDT-91) | fatal | Type de facture obligatoire pour un CDV transmis au PPF, sauf statut 501 |
| **BR-FR-CDV-18** (MDT-78) | fatal | Horodatage de création du statut obligatoire, au format 204, date et heure réelles |
| **BR-FR-CDV-19** | fatal | Statut 212 (Encaissée) : un groupe MDG-43 de code MEN est obligatoire, dans un détail de statut sans statut propre (statut principal) ou dans le détail de statut qui porte le statut 212 (`_MDT-115`) |
| **BR-FR-CDV-20** | fatal | Contenu de tout groupe MEN : montant encaissé TTC (MDT-215), devise ISO 4217 (MDT-216), date d'encaissement au format 102 (MDT-219), taux de TVA autorisé (MDT-224) |
| **BR-FR-CDV-21** | fatal | CDV MONO : indicateur MDT-74 à `false`, un seul document de réponse, une seule facture référencée |
| **BR-FR-DEC-01** (MDT-215) | fatal | Format des montants des données à reporter : 19 caractères au plus, 2 décimales |
| Nouveaux asserts des règles existantes | | CDV-02_MDT-59, CDV-04_MDG-4_format, CDV-10_MDT-87_length, CDV-10_MDT-87_characters (warning), CDV-11_MDT-100_format, CDV-15_MDT-115, CDV-16_MDT-124-2_format (warning), CDV-16_MDT-124-2_unique (warning), CL-11_MDG-43_MDT-207 (warning) |

---

## 7. Règles supprimées et identifiants modifiés

### 7.1 Règles supprimées

| Règle V1.4 | Remplacement |
|---|---|
| **BR-FR-CDV-14_MDT-207** (statut 212) | BR-FR-CDV-19 et BR-FR-CDV-20. La V1.4 n'exigeait dans les blocs MEN que le montant et le taux, sans contrôle de format, de devise ni de date |
| BR-FR-CDV-CL-09_MDT-113_200, _206, _207, _208, _210, _210B2G, _213, _221, _501 | BR-FR-CDV-CL-09_MDT-105 et BR-FR-CDV-CL-09_MDT-115 |

### 7.2 Identifiants

- **Patterns** : les 28 identifiants V1.4 (BR-FR-04, BR-FR-CDV-01 à 16, BR-FR-CDV-CL-01 à 11) sont remplacés par `BR-FR-CDV-ENTETE`, `BR-FR-CDV-REPONSE` et `BR-FR-CDV-STATUTS`.
- **Asserts** : en dehors des suppressions et ajouts ci-dessus, les identifiants V1.4 sont conservés.
- **Préfixe des messages** : il reprend l'identifiant de l'assert (`[BR-FR-CDV-01_MDG-3]` au lieu de `[BR-FR-CDV-01/MDG-3]`). Les outils qui analysent le texte des messages doivent être adaptés.

---

## 8. Listes de codes

| Liste | Évolution |
|---|---|
| Types de facture (MDT-91), rôles (MDT-21, MDT-40, MDT-59, MDT-158), statuts MDT-88, statuts de facture (MDT-105, MDT-115), codes action (MDT-121), codes MDT-207 | Inchangées, passées en variables globales |
| Motifs de statut (MDT-113) | Liste générale inchangée |
| Motifs autorisés en **210 B2G** | **CONTACT_ACHTR** désormais accepté : il figurait dans le message V1.4 mais pas dans son test |
| Motifs autorisés en **207 (Litige)** | **DEST_INC** n'est plus accepté (présent dans la liste V1.4) : voir §10 |
| Devises (MDT-216) | Nouvelle liste ISO 4217 (STN à la place de STD) |
| Taux de TVA (MDT-224) | 0, 0,9, 1,05, 1,75, 2,1, 5,5, 7, 8,5, 9,2, 9,6, 10, 13, 19,6, 20, 20,6 ; comparés en valeur décimale (20, 20.0 et 20.00 sont égaux) |

---

## 9. Impacts pour les émetteurs

### 9.1 Nouveaux rejets possibles

- **Présence** : profil MDT-3, date d'émission MDG-4, bloc émetteur MDG-9 et son rôle, numéro de facture MDT-87, type de CDV MDT-77, vendeur MDT-129 (bloc absent) sont désormais réellement contrôlés.
- **Valeurs vides refusées** : MDT-3, MDT-4, MDT-21, MDT-38, MDT-73, MDT-87, MDT-100, MDT-105, MDT-124-2.
- **Formats** : horodatages MDG-4 et MDT-78 au format 204 ; date de facture MDT-100 au format 102 ; numéro de facture de 35 caractères au plus (100 en 501) ; montants MDT-215.
- **Créateur du statut (MDT-38)** : obligatoire en 305 transmis au PPF, interdit en 305 hors PPF.
- **Profil einvoicingF2** : le destinataire unique doit porter à la fois le rôle DFH et le matricule 0000/0238.
- **Statut 212** : bloc MEN complet (montant, devise, date, taux).
- **Motifs** : le motif du statut principal doit figurer dans un détail sans statut propre ; un détail de statut qui porte un statut exigeant un motif doit avoir son motif ; DEST_INC refusé en 207.
- **Type de facture (MDT-91)** obligatoire pour un CDV transmis au PPF, sauf 501.
- **CDV MONO** : une seule facture et MDT-74 à `false`.

### 9.2 Assouplissements

- CONTACT_ACHTR accepté en 210 B2G.
- Statut 501 : longueur du numéro portée à 100 caractères, caractères libres.
- Valeurs entourées d'espaces acceptées (normalisation).
- Plus de double erreur (MDT-3 absent, émetteur absent, vendeur sans identifiant, type MDT-77 absent pour CL-05).

### 9.3 Warnings ajoutés

- Caractères non autorisés dans le numéro de facture (BR-FR-CDV-10_MDT-87_characters).
- Numéro incrémental hors 1 à 999, ou en double dans une même facture (BR-FR-CDV-16).
- Groupe MDG-43 sans code MDT-207 (BR-FR-CDV-CL-11_MDG-43_MDT-207).

---