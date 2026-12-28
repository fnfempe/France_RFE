# Release notes – PPF Flux 10 (e-reporting) Schematron FNFE_BETA V1.9.1 OPT

| | |
|---|---|
| **Version** | FNFE_BETA V1.9.1 OPT (`PPF_Flux10_FNFE_BETA_V1.9.1-OPT.sch`), grouped patterns |
| **Reference version** | V1.9 PPF / AIFE (`PPF_Flux10_1_9_v0_5.sch`) |
| **Scope** | Flux 10 e-reporting: transactions (TB-2) and payments (TB-3), Annexe 7 V1.9 |
| **Status** | For testing and validation only, not for production use |
| **Maintainer** | Cyrille Sautereau on behalf of FNFE-MPE |

---

## 1. Summary

V1.9.1 OPT keeps all the Annexe 7 V1.9 rules of the PPF version and:

- **adds rules BR-FR-EREP-00 to 04** (Standard XP Z12-012, Annex A, "BR-France CTC" sheet) for Flux 10 files exchanged between a Compatible Solution (SC) and an Accredited Platform (PA). PPF rules G8.01, G6.22 and G7.51 now apply only to flows sent to the PPF;
- **fixes several calculation and format defects** of V1.9:
  - G1.53 and G1.55 computed with floating-point numbers, which causes false rejections;
  - `\d`, which accepts non-Latin digits;
  - period comparisons performed on invalid dates;
  - runtime errors when an element is repeated;
- **checks that currency codes exist** in the ISO 4217 list (G1.10);
- **makes messages actionable**: data label and TT number, faulty value, invoice identifier;
- **names every assert** (`id` attribute);
- **groups the 96 patterns into 3**, which makes validation about 8 times faster on a large flow.

> ⚠️ Pattern identifiers change, as do the text of every message and the order of errors in the SVRL report. A tool that reads the report must use the new assert identifier (§7).

---

## 2. Size

| | V1.9 PPF | V1.9.1 OPT |
|---|---|---|
| Patterns | 96 (one per rule) | 3 (F10-TRANSMISSION, F10-TRANSACTIONS, F10-PAIEMENTS) |
| Rules | 96 | 81 |
| Asserts | 150, all fatal | 156, all fatal (+4 BR-FR-EREP, +2 G1.10 existence) |
| Named asserts (`id`) | 0 | 156 |
| Global variables | 0 | 16 (formats, code lists, `$isPPF`) |

---

## 3. PPF flows and flows between Compatible Solution and Accredited Platform

The `$isPPF` variable is true when the transmission identifier (TT-1) starts with `PAPPF_` (BR-FR-EREP-00):

| Data | Flow sent to the PPF (`PAPPF_…`) | SC ↔ PA flow (other TT-1) |
|---|---|---|
| Transmission type (TT-4) | G8.01: IN or RE | **BR-FR-EREP-01**: IN, RE, CO or MO |
| Previous transmission type (TT-6) | **BR-FR-EREP-02**: IN | **BR-FR-EREP-02**: IN, CO or MO |
| Sender, scheme and identifier (TT-7 / TT-8) | G6.22: 0238, 4-character registration number | **BR-FR-EREP-03**: 0002, 9-digit SIREN |
| Sender, role (TT-10) | G7.51: WK | **BR-FR-EREP-04**: WK if TT-7 = 0238, otherwise BY, DL, SE, AB, SR, WK, PE, PR, II or IV |

In V1.9, G8.01, G6.22 and G7.51 applied to every flow. An SC ↔ PA flow sent by a SIREN, with type CO or MO, was therefore always rejected.

---

## 4. Fixes

| Rules | V1.9 defect | V1.9.1 fix |
|---|---|---|
| **G1.53** (invoices and transactions) | Computed with `number()` / `sum()` (floating-point numbers): 100.01 − 100.00 = 0.010000000000005116, which exceeds the 0.01 tolerance. The invoice is wrongly rejected | Computed exactly with `xs:decimal` |
| **G1.53** (invoices) | `number(MonetaryTotal/TaxExclusiveAmount)`: runtime error XPTY0004, which stops the whole validation if the amount is repeated | First amount (`[1]`), no error; amounts are converted only when their format is valid |
| **G1.53** (transactions) | Total amount (TT-82 or TT-83) missing: `number(())` is NaN, so the assert always fails (message "TaxExclusiveAmount (NaN)") | Amount missing: no consistency check |
| **G1.55** | Computed with `number()`; runtime error if a price is repeated | `xs:decimal`, first price |
| **G1.24** (5 rules) | `number(.)` accepts scientific notation (`2E1` = 20) | Decimal value (`castable as xs:decimal`); single `$tauxTVA` list |
| **Formats** (G1.09, G1.14, G1.15, G1.16, G7.07, G7.53, G6.26, G2.19 SIREN) | `\d` accepts every Unicode digit (Arabic-Indic, full-width…) | `[0-9]` |
| **G1.36** | With non-Latin digits, G1.09 passes and G1.36 reports a year out of range (NaN) | G1.09 reports the format; G1.36 is evaluated only on a correctly formatted date (`xs:integer`) |
| **G6.25 / G6.20** (4 rules) | Comparison as soon as both dates are present, even invalid (meaningless string comparison, on top of the G1.09 error) | Comparison only when both dates are in YYYYMMDD format |

---

## 5. New checks

| Rule | Purpose |
|---|---|
| **BR-FR-EREP-01 to 04** | See §3 |
| **G1.10** (currency of the invoice TT-22, of transactions TT-78, of payments TT-94 and TT-98) | Besides the format (3 capital letters), the code must exist in the ISO 4217 list of EN16931 V1.3.17 (same list as BR-CL-03 to 05). Rejected examples: `ZZZ`, `STD` (replaced by `STN`) |

---

## 6. Messages

All messages have been rewritten, with the rule code in brackets and the source unchanged:

- **data label and TT number** instead of `<name/>`. The element name alone (Amount, TaxableAmount, CountryId…) did not say which data was concerned;
- **faulty value**, for example `Valeur : '2026-01-15'` or `TT-21 : '262'`;
- **context**: invoice identifier (TT-19) in invoice-level rules, date and category in G1.53 transactions, compared values and applied tolerance in G1.53 and G1.55;
- **lists generated from variables** in G6.21 and G2.31, so that the message and the test cannot diverge.

Messages remain in French.

---

## 7. Architecture and identifiers

### 7.1 Pattern grouping

- Each pattern means a full pass over the document: 96 passes in V1.9, 3 in V1.9.1 OPT.
- Within a pattern, only one rule fires per node. Rules on the same node are therefore merged: TypeCode, sender (identifier and role), invoice (7 rules), seller identifier and buyer identifier (G2.19a to f).
- When a merged rule had a predicate in its context, the predicate is moved into each of its asserts. For example, `Invoice[TypeCode = $typesAvoir]` becomes `not(TypeCode = $typesAvoir) or (…)`.
- The file contains, as a comment, a mapping table of the rules and their position in the 3 patterns.

### 7.2 Assert identifiers

| Case | Identifier |
|---|---|
| BR-FR-EREP rules | `BR-FR-EREP-01` to `04` |
| V1.9 pattern with a single assert | V1.9 pattern identifier, for example `F10-FACTURE-G1.01` |
| V1.9 pattern with several asserts | pattern identifier followed by `-1`, `-2`… in order, for example `F10-TRANSMISSION-G1.104-1` to `-4`, `F10-FACTURE-G1.09a-1` (G1.09) and `-2` (G1.36) |

The identifier appears in the SVRL report (`failed-assert/@id`). It identifies the original V1.9 rule despite the grouping.

### 7.3 Visible effects in the SVRL report

- Pattern identifiers are F10-TRANSMISSION, F10-TRANSACTIONS and F10-PAIEMENTS.
- Errors are reported in document order, no longer in pattern order.
- Message text changes (§6).

---

## 8. Impact for issuers

### 8.1 New possible rejections

- SC ↔ PA flows: BR-FR-EREP-01, 03 and 04.
- Any flow: BR-FR-EREP-02, when a previous transmission reference is provided.
- Currency codes with a valid format that do not exist (G1.10).
- Non-Latin digits in dates, amounts, quantities, prices and SIREN.
- VAT rates in scientific notation (G1.24).

### 8.2 Relaxations and false-rejection fixes

- SC ↔ PA flows: G8.01, G6.22 and G7.51 no longer apply.
- G1.53: no more rejections caused by floating-point rounding.
- G1.53 transactions: no more rejection when the total amount is missing.
- G6.25 / G6.20: no more duplicate error when a date is invalid.
- No more validation stop (XPTY0004) when an amount or a price is repeated (G1.53, G1.55).

### 8.3 Unchanged

Code lists: invoice types, billing frameworks, VAT categories, VAT due date codes, identifier schemes, VAT rates, transaction categories. Identifier lengths and formats. Rules G1.01, G1.02, G1.05, G1.32, G1.40, G1.60, G1.68, G1.102, G2.01, G2.19, G2.33, G6.21, G6.23, G6.27, G6.28, G6.29, P1.11 and S1.12, apart from their messages.

---

## 9. Verification and measurements

- **Grouping equivalence**: the grouped variant was compared with the ungrouped V1.9.1 variant (one pattern per rule, like V1.9) on 6,000 randomly generated Flux 10 files:
  - PPF and SC / PA flows, transaction and payment reports;
  - missing, empty and repeated elements, invalid values.

  All 156 asserts fired at least once. Both variants produce exactly the same errors (identifier, location, message) on every document.
- **Validation time** (Saxon HE 12, valid PPF flow). Measured on the ungrouped V1.9.1 variant, which has the same structure as V1.9; V1.9 itself was not timed.

| Invoices | One pattern per rule | V1.9.1 OPT |
|---:|---:|---:|
| 1 | 3.9 ms | 0.5 ms |
| 100 | 222 ms | 25 ms |
| 1,000 | 2,140 ms | 266 ms |
| 5,000 | 10,513 ms | 1,260 ms |

---