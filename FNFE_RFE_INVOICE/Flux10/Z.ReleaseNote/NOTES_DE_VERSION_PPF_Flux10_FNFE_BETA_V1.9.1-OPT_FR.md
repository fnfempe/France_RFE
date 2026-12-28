# Note de version – Schematron PPF Flux 10 (e-reporting) FNFE_BETA V1.9.1 OPT

| | |
|---|---|
| **Version** | FNFE_BETA V1.9.1 OPT (`PPF_Flux10_FNFE_BETA_V1.9.1-OPT.sch`), patterns regroupés |
| **Version de référence** | V1.9 PPF / AIFE (`PPF_Flux10_1_9_v0_5.sch`) |
| **Objet** | Flux 10 e-reporting : transactions (TB-2) et paiements (TB-3), Annexe 7 V1.9 |
| **Statut** | Uniquement pour tests et validation, ne pas utiliser en production |
| **Mainteneur** | Cyrille Sautereau pour le compte du FNFE-MPE |

---

## 1. Synthèse

La V1.9.1 OPT reprend toutes les règles de l'Annexe 7 V1.9 de la version PPF et :

- **ajoute les règles BR-FR-EREP-00 à 04** (Norme XP Z12-012, Annexe A, feuille « BR-France CTC ») pour les flux 10 échangés entre une Solution Compatible et une Plateforme Agréée. Les règles PPF G8.01, G6.22 et G7.51 ne s'appliquent plus qu'aux flux destinés au PPF ;
- **corrige plusieurs défauts de calcul et de format** de la V1.9 :
  - calculs G1.53 et G1.55 en nombres flottants, qui provoquent de faux rejets ;
  - `\d`, qui accepte les chiffres non latins ;
  - comparaisons de périodes faites sur des dates invalides ;
  - erreurs d'exécution quand un élément est répété ;
- **contrôle l'existence des codes devise** dans la liste ISO 4217 (G1.10) ;
- **rend les messages exploitables** : libellé et numéro TT de la donnée, valeur en défaut, identifiant de la facture ;
- **nomme tous les asserts** (attribut `id`) ;
- **regroupe les 96 patterns en 3**, ce qui rend la validation environ 8 fois plus rapide sur un flux volumineux.

> ⚠️ Les identifiants de pattern changent, ainsi que le texte de tous les messages et l'ordre des erreurs dans le rapport SVRL. Un outil qui exploite le rapport doit utiliser le nouvel identifiant d'assert (§7).

---

## 2. Volumétrie

| | V1.9 PPF | V1.9.1 OPT |
|---|---|---|
| Patterns | 96 (un par règle) | 3 (F10-TRANSMISSION, F10-TRANSACTIONS, F10-PAIEMENTS) |
| Rules | 96 | 81 |
| Asserts | 150, tous fatal | 156, tous fatal (+4 BR-FR-EREP, +2 G1.10 existence) |
| Asserts nommés (`id`) | 0 | 156 |
| Variables globales | 0 | 16 (formats, listes de codes, `$isPPF`) |

---

## 3. Flux PPF et flux entre Solution Compatible et Plateforme Agréée

La variable `$isPPF` vaut vrai quand l'identifiant de transmission (TT-1) commence par `PAPPF_` (BR-FR-EREP-00) :

| Donnée | Flux destiné au PPF (`PAPPF_…`) | Flux SC ↔ PA (autre TT-1) |
|---|---|---|
| Type de transmission (TT-4) | G8.01 : IN ou RE | **BR-FR-EREP-01** : IN, RE, CO ou MO |
| Type de la transmission précédente (TT-6) | **BR-FR-EREP-02** : IN | **BR-FR-EREP-02** : IN, CO ou MO |
| Émetteur, type et identifiant (TT-7 / TT-8) | G6.22 : 0238, matricule de 4 caractères | **BR-FR-EREP-03** : 0002, SIREN de 9 chiffres |
| Émetteur, rôle (TT-10) | G7.51 : WK | **BR-FR-EREP-04** : WK si TT-7 = 0238, sinon BY, DL, SE, AB, SR, WK, PE, PR, II ou IV |

En V1.9, G8.01, G6.22 et G7.51 s'appliquaient à tous les flux. Un flux SC ↔ PA, émis par un SIREN de type CO ou MO, était donc toujours rejeté.

---

## 4. Corrections

| Règles | Défaut en V1.9 | Correction en V1.9.1 |
|---|---|---|
| **G1.53** (factures et transactions) | Calculs en `number()` / `sum()` (nombres flottants) : 100.01 − 100.00 = 0,010000000000005116, qui dépasse la tolérance de 0,01. La facture est rejetée à tort | Calculs en `xs:decimal`, exacts |
| **G1.53** (factures) | `number(MonetaryTotal/TaxExclusiveAmount)` : erreur d'exécution XPTY0004 qui arrête toute la validation si le montant est répété | Premier montant (`[1]`), sans erreur ; les montants ne sont convertis que s'ils ont un format valide |
| **G1.53** (transactions) | Montant total (TT-82 ou TT-83) absent : `number(())` vaut NaN, donc l'assert échoue toujours (message « TaxExclusiveAmount (NaN) ») | Montant absent : pas de contrôle de cohérence |
| **G1.55** | Calcul en `number()` ; erreur d'exécution si un prix est répété | `xs:decimal`, premier prix |
| **G1.24** (5 règles) | `number(.)` accepte la notation scientifique (`2E1` = 20) | Valeur décimale (`castable as xs:decimal`) ; liste unique `$tauxTVA` |
| **Formats** (G1.09, G1.14, G1.15, G1.16, G7.07, G7.53, G6.26, G2.19 SIREN) | `\d` accepte tous les chiffres Unicode (arabo-indiens, pleine chasse…) | `[0-9]` |
| **G1.36** | Avec des chiffres non latins, G1.09 passe et G1.36 signale une année hors plage (NaN) | G1.09 signale le format ; G1.36 n'est évalué que sur une date au bon format (`xs:integer`) |
| **G6.25 / G6.20** (4 règles) | Comparaison dès que les deux dates sont présentes, même invalides (comparaison de chaînes sans signification, en plus de l'erreur G1.09) | Comparaison seulement si les deux dates sont au format AAAAMMJJ |

---

## 5. Nouveaux contrôles

| Règle | Objet |
|---|---|
| **BR-FR-EREP-01 à 04** | Voir §3 |
| **G1.10** (devise de la facture TT-22, des transactions TT-78, des encaissements TT-94 et TT-98) | En plus du format (3 lettres majuscules), le code doit exister dans la liste ISO 4217 de la norme EN16931 V1.3.17 (même liste que BR-CL-03 à 05). Exemples rejetés : `ZZZ`, `STD` (remplacé par `STN`) |

---

## 6. Messages

Tous les messages ont été réécrits, sans changer le code de règle entre crochets ni la source :

- **libellé et numéro TT de la donnée** à la place de `<name/>`. Le nom de balise seul (Amount, TaxableAmount, CountryId…) ne permettait pas de savoir de quelle donnée il s'agissait ;
- **valeur en défaut**, par exemple `Valeur : '2026-01-15'` ou `TT-21 : '262'` ;
- **contexte** : identifiant de la facture (TT-19) dans les règles portant sur la facture, date et catégorie dans G1.53 transactions, valeurs comparées et tolérance appliquée dans G1.53 et G1.55 ;
- **listes générées depuis les variables** dans G6.21 et G2.31, pour que le message et le test ne divergent pas.

---

## 7. Architecture et identifiants

### 7.1 Regroupement des patterns

- Chaque pattern entraîne un parcours complet du document : 96 parcours en V1.9, 3 en V1.9.1 OPT.
- Dans un pattern, une seule rule s'exécute par nœud. Les rules qui portent sur le même nœud sont donc fusionnées : TypeCode, émetteur (identifiant et rôle), facture (7 règles), identifiant du vendeur et identifiant de l'acheteur (G2.19a à f).
- Quand une rule fusionnée avait un prédicat dans son contexte, ce prédicat est reporté dans chacun de ses asserts. Par exemple, `Invoice[TypeCode = $typesAvoir]` devient `not(TypeCode = $typesAvoir) or (…)`.
- Le fichier contient en commentaire une table de correspondance des rules et leur position dans les 3 patterns.

### 7.2 Identifiants d'asserts

| Cas | Identifiant |
|---|---|
| Règles BR-FR-EREP | `BR-FR-EREP-01` à `04` |
| Pattern V1.9 avec un seul assert | identifiant du pattern V1.9, par exemple `F10-FACTURE-G1.01` |
| Pattern V1.9 avec plusieurs asserts | identifiant du pattern suivi de `-1`, `-2`… dans l'ordre, par exemple `F10-TRANSMISSION-G1.104-1` à `-4`, `F10-FACTURE-G1.09a-1` (G1.09) et `-2` (G1.36) |

L'identifiant figure dans le rapport SVRL (`failed-assert/@id`). Il permet de retrouver la règle V1.9 d'origine malgré le regroupement.

### 7.3 Effets visibles dans le rapport SVRL

- Les identifiants de pattern sont F10-TRANSMISSION, F10-TRANSACTIONS et F10-PAIEMENTS.
- Les erreurs sortent dans l'ordre du document, et non plus dans l'ordre des patterns.
- Le texte des messages change (§6).

---

## 8. Impacts pour les émetteurs

### 8.1 Nouveaux rejets possibles

- Flux SC ↔ PA : BR-FR-EREP-01, 03 et 04.
- Tout flux : BR-FR-EREP-02, quand une référence de transmission précédente est fournie.
- Codes devise au bon format mais inexistants (G1.10).
- Chiffres non latins dans les dates, montants, quantités, prix et SIREN.
- Taux de TVA en notation scientifique (G1.24).

### 8.2 Assouplissements et corrections de faux rejets

- Flux SC ↔ PA : G8.01, G6.22 et G7.51 ne s'appliquent plus.
- G1.53 : plus de rejet dû aux arrondis des nombres flottants.
- G1.53 transactions : plus de rejet quand le montant total est absent.
- G6.25 / G6.20 : plus d'erreur en double quand une date est invalide.
- Plus d'arrêt de la validation (XPTY0004) quand un montant ou un prix est répété (G1.53, G1.55).

### 8.3 Inchangé

Listes de codes : types de facture, cadres de facturation, catégories de TVA, codes d'exigibilité, types d'identifiant, taux de TVA, catégories de transactions. Longueurs et formats des identifiants. Règles G1.01, G1.02, G1.05, G1.32, G1.40, G1.60, G1.68, G1.102, G2.01, G2.19, G2.33, G6.21, G6.23, G6.27, G6.28, G6.29, P1.11 et S1.12, hors messages.

---

## 9. Vérification et mesures

- **Équivalence du regroupement** : la variante regroupée a été comparée à la variante V1.9.1 sans regroupement (un pattern par règle, comme la V1.9) sur 6 000 flux 10 générés aléatoirement :
  - flux PPF et SC / PA, rapports de transactions et de paiements ;
  - éléments absents, vides, répétés, valeurs invalides.

  Les 156 asserts se sont déclenchés au moins une fois. Les deux variantes produisent exactement les mêmes erreurs (identifiant, emplacement, message) sur chaque document.
- **Temps de validation** (Saxon HE 12, flux PPF valide). Ils ont été mesurés sur la variante V1.9.1 sans regroupement, de même structure que la V1.9 ; la V1.9 elle-même n'a pas été chronométrée.

| Factures | Un pattern par règle | V1.9.1 OPT |
|---:|---:|---:|
| 1 | 3,9 ms | 0,5 ms |
| 100 | 222 ms | 25 ms |
| 1 000 | 2 140 ms | 266 ms |
| 5 000 | 10 513 ms | 1 260 ms |

---