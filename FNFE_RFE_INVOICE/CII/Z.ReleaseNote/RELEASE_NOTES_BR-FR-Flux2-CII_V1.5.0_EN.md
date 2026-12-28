# Release notes – Schematron BR-FR-Flux2-CII V1.5.0 (BETA)

| | |
|---|---|
| **Version** | V1.5.0_BETA (`BR-FR-Flux2-Schematron-CII-OPT`), for testing and validation only |
| **Previous version** | V1.4.0.04 (fix04 of 2026-09-04), FATAL mode applicable from 1 October 2026 |
| **Applicable from** | Issuing and receiving in January 2027 (exact date to be confirmed) |
| **Syntax** | UN/CEFACT CII D22B |
| **Complements** | Schematron EXTENDED-CTC-FR-CII V1.5.0 |
| **Licence** | EUPL V1.2 (the V1.4 header wrongly said "EUPL 1.4.0") |
| **Maintainer** | FNFE-MPE |

---

## 1. Summary

V1.5.0 reorganises the Schematron for the French flow 2 rules (BR-FR) to make it faster, more robust and easier to maintain. It fixes rules that never fired and adds a few checks.

The main changes are:

- **Reorganisation**: 58 patterns in V1.4 (140 rules, 171 asserts), **5 patterns** in V1.5 (77 rules, 178 asserts), with no rule shadowing.
- **Global variables**: code lists, billing framework, document type, currencies, identifiers, BAR treatment. They replace the code list functions.
- **XSLT keys** (`xsl:key`) to find the parent line and the child lines.
- **External `bar` parameter**: the BAR treatment can be passed at validation time when the invoice has no BAR note.
- **Optimisation**: about 6 times faster than V1.4.0.04 on an ordinary invoice, up to 11 times on a 3,000-line multi-vendor invoice (§5).
- **XPath robustness**: `[1]`, `normalize-space`, `castable as xs:decimal`, `[0-9]` instead of `\d`.
- **Fixes** for inoperative or shadowed rules: BR-FR-30, BR-FR-DEC-01 (BT-111), BR-FR-MV-01, BR-FR-MV-03, BR-FR-MV-12.
- **New rules**: BR-FR-BT-6, BR-FR-CO-13, BR-FR-CO-18, and presence checks in the MV and BD rules.
- **Messages** prefixed with the identifier in brackets (`[BR-FR-xx_BT-yy]`), harmonised with UBL. They give the value found, the line number (BT-126) and the accepted values.

> ⚠️ Some rules that never fired in V1.4 are now active, and several assert identifiers change. Invoices accepted by V1.4 may be rejected by V1.5 (see §9), and identifier mapping tables must be updated (see §8.3).

---

## 2. Architecture

### 2.1 Reorganisation into 5 patterns

With the ISO skeleton, each pattern is one full pass over the document. Going from 58 to 5 patterns cuts the number of passes accordingly.

| V1.5 pattern | Content | V1.4 patterns included |
|---|---|---|
| `BR-FR-DOCUMENT` | One rule per node: root, `ExchangedDocument`, `SupplyChainTradeTransaction`, `ApplicableHeaderTradeAgreement` | BR-FR-05, 06, 08, 10, 11, 12, 13, 18, 20, 21, 22, 29, 31, CO-03, CO-04, CO-05, CO-07, CO-08, CO-09, CO-12, CO-14, CO-15, MV-02, BD-02, MV-11, MV-12, and the new BR-FR-BT-6 and CO-13 |
| `BR-FR-LIGNES` | A single rule for the line (BG-25), plus item attributes (BG-32) | BR-FR-27, 28, 30, MV-01, MV-03, MV-05, MV-06, MV-07, MV-08, MV-09, MV-10, MV-14, BD-14 |
| `BR-FR-PARTIES` | One rule per party (10 parties), one rule per electronic address, 0224, 0002 and 0231 identifiers | BR-FR-09, 23, 24, 25, 26, 32, CO-10 |
| `BR-FR-TVA` | One rule per VAT node (document allowance or charge, breakdown, line), rates, exemption codes | BR-FR-15, 16, DEC-04, and the new CO-18 |
| `BR-FR-FORMATS` | Invoice identifiers, dates, document types, attachments, amounts, quantities, prices | BR-FR-01, 02, 03, 04, 17, DEC-01, DEC-02, DEC-03, MV-13, BD-13 |

A **rule index**, placed after the functions, gives for each rule (in BR-FR, CO, DEC, MV/BD order) its pattern, its context nodes and its assert identifiers.

### 2.2 Shadowing removed

In a pattern, only one rule runs per node: the first whose context matches. To merge without shadowing:

- rules on the same node are combined into **a single rule**;
- conditions that were in the context move into the test, as `not(condition) or (test)`.

Examples: BR-FR-09 and CO-10 on the same parties; BR-FR-23 (0225 filter) and BR-FR-25 on the same URIID; BR-FR-15 and BR-FR-16 (B2CINT filter) on the same VAT nodes; BR-FR-04 and MV/BD-13 on BT-3; the seven line rules.

V1.4 shadowing and defects fixed:

| Rule | Defect in V1.4 | Fix in V1.5 |
|---|---|---|
| BR-FR-DEC-01 (BT-111) | The BT-111 rule had the same context as the BT-110 rule: **it never ran** | Single BT-110 / BT-111 rule |
| BR-FR-30 | Wrong XPath (`IncludedSupplyChainTradeLineItem/AdditionalReferencedDocument`): **the rule never fired** | Path fixed: `SpecifiedLineTradeSettlement/AdditionalReferencedDocument` |
| BR-FR-MV-01 | Context on `LineStatusReasonCode`: a **missing** subtype was not detected | Context on the line |
| BR-FR-MV-03 (AFL, AVV) | Rules on the AFL or AVV element: their **absence** was not detected | Checks moved into the GROUP line rule |
| BR-FR-MV-12 | `preceding::ram:IssuerAssignedID` compared with every preceding IssuerAssignedID (BT-25, BT-18…): false positives | Comparison limited to the AFL of GROUP lines without parent |
| BR-FR-MV-03, MV-11 | `let` placed between asserts (MV-03) and at pattern level (MV-11) | All `let` at the top of the rule, as ISO Schematron requires |
| BR-FR-DEC-01 (messages) | For BT-92 to BT-111, the `value-of` tag was escaped and displayed as text | Messages fixed |

### 2.3 In-file documentation

- Rule index (§2.1).
- Each global variable has a "used by" comment listing the rules and variables that use it.
- Each merge is commented (`MODIF V1.5-OPT`), with the instruction to follow before adding a rule to a pattern.

---

## 3. XPath robustness

| Technique | Purpose | Examples |
|---|---|---|
| `(element)[1]` | Avoid XPTY0004 when an element is repeated | BR-FR-09, 10, 12, 13, 21/22, CO-03, CO-09, CO-15 |
| `normalize-space()` | Ignore stray whitespace, reject empty values | Codes, `schemeID`, `unitCode`, `currencyID`, line subtypes |
| `castable as xs:decimal` | Report a non-numeric amount without a dynamic error | CO-09, MV-05, MV-09, MV-10 |
| `[0-9]` instead of `\d` | `\d` accepts any Unicode digit (Arabic, Devanagari…) | SIREN, SIRET, amounts, quantities, rates |
| `castable as xs:date` | Simple and exact date check | BR-FR-03 |
| Absolute contexts | Replace `//` and relative paths | BR-FR-03, BR-FR-32, CO-10 |
| `ChargeIndicator` | Accept `true` / `false` and `1` / `0`, distinguish allowance and charge in messages | BR-FR-15, 16, DEC-01, DEC-04 |
| Values in messages | Faster diagnosis: line number, values found, accepted values, location | All asserts |

---

## 4. Global variables, parameter and XSLT key

### 4.1 Global variables (schema-level `<let>`)

| Variable | Content |
|---|---|
| `$cadreDeFacturation`, `$cadreDeFacturationCodes` | Billing framework (BT-23), first normalised ID, and list of the 20 allowed frameworks |
| `$isSpecialContract`, `$isSpecialContractMV`, `$isSpecialContractBD` | Frameworks S8, B8, M8, S9, B9, M9 |
| `$typeCode`, `$documentTypeCodes` | Document type (BT-3) and sorted list of the 16 allowed types |
| `$creditNoteTypeCodes`, `$priorRefCreditNoteTypeCodes`, `$selfBilledTypeCodes`, `$correctiveTypeCodes`, `$prePaymentTypeCodes`, `$mvCorrectionTypeCodes`, `$bdCorrectionTypeCodes` | Document type families, with the booleans `$isCreditNote`, `$needsPriorRef`, `$isSelfBilled`, `$isCorrective`, `$isMVCorrection`, `$isBDCorrection` |
| `$paidCdfCodes`, `$finalInvCdfCodes`, `$specialContractCodes`, `$avvAllowedCodes` | Billing framework families |
| `$invCurrency`, `$accCurrency`, `$minorCurrencyUnit` | Currencies BT-5 and BT-6, minor currency unit (1 for currencies without decimals, otherwise 0.01) |
| `$sellerID`, `$buyerID`, `$invoiceID`, `$issueDate`, `$dueDates` | Seller and buyer SIREN (scheme 0002, otherwise first legal identifier), BT-1, BT-2, non-empty BT-9 |
| `$vatRates`, `$vatRatePattern`, `$vatCategoryCodes`, `$attachmentCodes`, `$barTreatmentCodes` | VAT rates, VAT categories, attachment codes, BAR treatments |
| `$idPattern`, `$maxInvIDLength`, `$maxEndpointLength`, `$maxCodeRoutageLength` | Identifier format (BR-FR-02) and maximum lengths (35, 125, 100) |
| `$hasAUID`, `$isAUMember`, `$txdValue` | Single VAT group (CO-13 to CO-15) |
| `$barNoteValue`, `$barParamValue`, `$barTreatment`, `$barSource` | BAR treatment used and its source |

Code lists are compared by sequence equality (`= $list`) and shown in messages with `string-join`.

### 4.2 External `bar` parameter

The BAR treatment used is, in order:

1. the value of the note with subject code BAR (BT-22);
2. otherwise, the value of the XSLT parameter `bar` passed when the validation starts;
3. otherwise, `NOT_SPECIFIED`.

BR-FR-11, BR-FR-16, BR-FR-21 and BR-FR-22 therefore also apply to invoices without a BAR note when the platform passes the parameter. A block of variables to activate is provided as a comment for processors that cannot pass a parameter.

### 4.3 XSLT keys

| Key | Usage |
|---|---|
| `lineByID` | Parent line found by its identifier (BR-FR-MV-06, MV-07), without scanning all lines for each line |
| `childLinesByParent` | Child lines of a GROUP line, found by the identifier of their parent line (BR-FR-MV-05, MV-10) |

### 4.4 Functions

| Function | Change |
|---|---|
| `is-valid-date-format` | `castable as xs:date`. The value must be exactly 8 digits (V1.4 only checked the first 8 characters). Leading and trailing spaces tolerated |
| `is-valid-schemeid-format` | The "+" character is no longer allowed (BR-FR-23, BR-FR-24) |
| `is-valid-decimal-*`, `is-valid-percent-4-2-positive` | `[0-9]` instead of `\d`; length measured with `translate` instead of `replace` (same result, aligned with UBL) |
| `check-siret-siren-coherence` | `[0-9]` instead of `\d` |
| `is-valid-id-format` | Removed, replaced by the global variable `$idPattern` applied to the raw value: tab or line break at the start or end rejected (BR-FR-02) |
| `is-valid-document-type-code`, `is-valid-billing-mode`, `is-valid-bar-treatment`, `is-valid-eas-code`, `is-valid-vat-category-code`, `is-valid-vat-rate`, `is-valid-attachment-code`, `isSpecialContract`, `isSpecialContractMV`, `isSpecialContractBD` | Removed, replaced by global variables (`is-valid-eas-code` was used by no rule) |

---

## 5. Optimisation

| Technique | Effect |
|---|---|
| 5 patterns instead of 58 | 5 passes over the document instead of 58 |
| Global variables | Framework, type, currencies, identifiers computed once per document |
| Conditions in the tests (`not($isSpecialContract) or …`) | The test stops as soon as the condition is false: MV/BD rules cost almost nothing on an ordinary invoice |
| Guarded expensive variables (`if (…) then … else ()`) | Sub-lines, linked breakdowns, parent line, DETAIL lines: computed only when the rule applies |
| Shared variables within a rule | An expression used by several rules is computed once (electronic addresses, GROUP lines without parent, AFL number…) |
| `lineByID` and `childLinesByParent` keys | Parent and child lines found without scanning the lines again: the cost stays proportional to the number of lines, S8 invoices included |

Measurements (SaxonC 12 HE, median validation time, generated valid invoices):

| Invoice | V1.4.0.04 | V1.5 OPT | Gain |
|---|---|---|---|
| S1, 50 lines | 71 ms | 12 ms | × 5.7 |
| S1, 1,000 lines | 1,349 ms | 237 ms | × 5.7 |
| S1, 3,000 lines | 4,183 ms | 650 ms | × 6.4 |
| S8, 50 lines | 98 ms | 17 ms | × 5.9 |
| S8, 1,000 lines | 2,466 ms | 311 ms | × 7.9 |
| S8, 3,000 lines | 12,093 ms | 1,069 ms | × 11.3 |

On multi-vendor invoices (S8), V1.4 scanned all lines again for each GROUP line (MV-05, MV-10) and for each line (MV-06, MV-07): its time grew faster than the number of lines. With the XSLT keys, V1.5 stays proportional to the number of lines. Compilation is also faster (128 ms against 216 ms).

Most of the gain comes from the grouping: the same V1.5 organised in 49 separate patterns is about 4.5 times slower than the 5-pattern version.

Equivalence between the 49-pattern and 5-pattern versions was checked on 89 test invoices with 4 values of the `bar` parameter (356 validations): they produce exactly the same errors (identifier, severity, location, text).

> ℹ️ Isolating the MV/BD rules in a dedicated pattern was measured: it is slower (+10% at 50 lines), because an extra pattern costs a full pass even when none of its rules applies.

---

## 6. Rewritten rules

### 6.1 Identifiers, dates and codes (BR-FR-01 to BR-FR-08)

| Rule | Change |
|---|---|
| BR-FR-01 / 02 | Length measured on the normalised value, format checked on the raw value. Line number for EXT-FR-FE-136 |
| BR-FR-03 | Absolute contexts. A value longer than 8 characters is rejected |
| BR-FR-04 | Normalised code, single `$documentTypeCodes` list shown in the message |
| BR-FR-05 / 06 | Normalised subject code |
| BR-FR-08 | Context on the root: a missing `ExchangedDocumentContext` block is detected |

### 6.2 Parties and identifiers (BR-FR-09 to 13, 23 to 26, 32, CO-10)

| Rule | Change |
|---|---|
| BR-FR-09 | First SIRET and first SIREN, normalised: no more error with several GlobalID 0009 or ID 0002. The message says "SIREN absent" when the fallback on the SIRET applies |
| BR-FR-10 | The message distinguishes a missing, empty or invalid identifier |
| BR-FR-11 | Applies as soon as the treatment used is B2B (note or parameter); the source is given |
| BR-FR-12 / 13 | First URIID; an electronic address present but empty is rejected |
| BR-FR-23 | "+" rejected; normalised `schemeID`; party named in the message |
| BR-FR-24 / 26 | Format and length in the same rule; length on the normalised value |
| BR-FR-25 | Length on the normalised value; scheme shown |
| BR-FR-32 | Contexts without `//`; value and location in the message |
| BR-FR-CO-10 | An empty `schemeID` is rejected; duplicate schemes are listed |

### 6.3 BAR treatment (BR-FR-20, 21, 22, 31)

| Rule | Change |
|---|---|
| BR-FR-31_BT-21 | All BAR notes must carry **the same** value; two identical BAR notes are accepted |
| BR-FR-31_BT-22 | Value of each BAR note checked (former BR-FR-20 check). An empty BAR note is ignored |
| BR-FR-20_BT-21 | Now checks the value of the `bar` **parameter** |
| BR-FR-21 / 22 | SIREN taken from `$buyerID` / `$sellerID`; **an empty SIREN is rejected** (in V1.4, `starts-with(x, '')` was always true) |

### 6.4 VAT (BR-FR-15 to 18)

| Rule | Change |
|---|---|
| BR-FR-15 | One assert per BT (codes L and M produced two errors). Allowance and charge distinguished. Empty code tolerated on GROUP and INFORMATION lines |
| BR-FR-16 | **Not checked when the treatment is B2CINT.** Rates compared numerically with `$vatRates` (at most 2 decimals, no space or leading zero). Rate present but empty rejected |
| BR-FR-17 | Context on the description (BT-123) of type 916 attachments; empty description rejected |
| BR-FR-18 | Normalised description |

### 6.5 Item attributes and invoiced objects (BR-FR-27 to 30)

| Rule | Change |
|---|---|
| BR-FR-27 / 28 | One BG-32 rule; normalised `unitCode`; the message states the situation |
| BR-FR-29 | Only invoiced objects (`TypeCode` 130) are counted; an AFL or AVV without IssuerAssignedID is detected |
| BR-FR-30 | XPath fixed (§2.2), `TypeCode` 130, line number |

### 6.6 Consistency rules (CO-03 to CO-15)

| Rule | Change |
|---|---|
| CO-03 | First occurrences, normalised |
| CO-04 | Number of references (BT-25) checked separately from the number and date (BT-26), which the V1.4 message announced but did not check |
| CO-05 | Non-empty numbers and dates required; an empty subtype counts as DETAIL; lines without a reference listed |
| CO-07 | Earlier due dates listed |
| **CO-09** | Rounding taken into account: **BT-112 = BT-113 − BT-114** (V1.4: BT-113 = BT-112) |
| CO-12 | Non-empty VAT amount in EUR required; normalised `currencyID` |
| CO-14 / 15 | CO-15 requires a non-empty VAT number with scheme VA; the message says what is missing |

### 6.7 Numeric formats (DEC-01 to DEC-04)

| Rule | Change |
|---|---|
| DEC-01 | Messages fixed; BT-110 and BT-111 merged (§2.2); allowance and charge distinguished; line number. New check of the line VAT total amount (EXT-FR-FE-181 / 182, §7) |
| DEC-02 | Line number, quantity named |
| DEC-03 | The message says whether a negative amount is allowed (S9, B9, M9) |
| DEC-04 | Message fixed: a zero rate is allowed |

### 6.8 Multi-vendor and bidirectional (MV, BD)

| Rule | Change |
|---|---|
| MV-01 | Missing subtype detected (§2.2) |
| MV-02 | An empty ParentLineID counts as missing |
| BD-02 | BT-31 and BT-47 asserts replaced by GROUP-ROLES |
| **MV-03** | AFL and AVV **mandatory** on the GROUP line without parent. **AVV**: whitelist `$avvAllowedCodes` (frameworks outside families 8 and 9) instead of excluding only M8, S8, B8. EXT-FR-FE-182 required only if BT-6 differs from BT-5 |
| MV-05 | DETAIL or GROUP child lines, found through the `childLinesByParent` key. Tolerance of one minor currency unit per child line (minimum 1) |
| MV-06 / 07 / 08 | Parent line through the `lineByID` key; presence and consistency with the parent reported separately. If the parent does not exist, BR-FREXT-11 (EXTENDED-CTC-FR) reports it |
| MV-09 / 10 | `castable` amounts; tolerance of one minor currency unit per breakdown (MV-09) or per sub-line (MV-10), at least one |
| **MV-11** | Simplified and reported once: a GROUP line without parent of the main seller carries an AFL equal to BT-1 |
| MV-12 | False positives removed (§2.2); duplicates listed |
| MV-13 / BD-13 | `$selfBilledTypeCodes` list |
| MV-14 / BD-14 | A date is required on **each** preceding invoice reference provided |

---

## 7. New rules

| Rule | Severity | Purpose |
|---|---|---|
| **BR-FR-BT-6_BT-5** | warning | BT-6, if present, must differ from BT-5 |
| **BR-FR-CO-13_BT-29-1** | fatal | A TXD note "MEMBRE_ASSUJETTI_UNIQUE" requires a seller identifier with scheme 0231 |
| **BR-FR-CO-18-BT** | fatal | VATEX-FR-CNWVAT reserved for credit notes (BT-121, EXT-FR-FE-179, 188, 190) |
| **BR-FR-20_BAR-MISMATCH** | warning | BAR note and `bar` parameter both valid but different (the note is used) |
| **BR-FR-31_BT-22** | fatal | Each BAR note value in the list |
| **BR-FR-CO-04_BT-26** | fatal | Preceding invoice reference of a corrective invoice with number and date |
| **BR-FR-MV-05_BT-131** | fatal | Net amount of a GROUP line without parent mandatory and numeric |
| **BR-FR-MV-06_EXT-FR-FE-167-PARENT**, **BR-FR-MV-07_BT-128-PARENT** | fatal | Consistency with the parent line (split from the presence check) |
| **BR-FR-MV-08_EXT-FR-FE-178** | fatal | Exemption reason mandatory on DETAIL lines (split from the `#number#` prefix) |
| **BR-FR-MV-10_EXT-FR-FE-184-FORMAT** | fatal | Amount including VAT of a GROUP line valid if present |
| **BR-FR-BD-02_GROUP-ROLES** | fatal | Of the two GROUP lines without parent, one carries the seller SIREN and the other the buyer SIREN |
| **BR-FR-DEC-01_EXT-FR-FE-181_182** | fatal | Format of the line VAT total amount (`SpecifiedTradeSettlementLineMonetarySummation/TaxTotalAmount`), in invoice currency (EXT-FR-FE-181) or accounting currency (EXT-FR-FE-182): at most 2 decimals and 19 characters. No BR-FR rule checked this amount in V1.4 |

---

## 8. Relaxed and removed rules, changed identifiers

### 8.1 Relaxations

- BR-FR-31: several BAR notes with the same value accepted; empty BAR note ignored.
- BR-FR-03, 04, 05, 06, 08, 18, 20: leading and trailing spaces tolerated.
- BR-FR-15: empty category code tolerated on GROUP and INFORMATION lines.
- BR-FR-16: not checked for the B2CINT treatment.
- BR-FR-MV-03 (EXT-FR-FE-182): required only if BT-6 ≠ BT-5.
- MV-05, MV-09, MV-10: tolerance of at least one minor currency unit.

### 8.2 Removed

| Item | Reason |
|---|---|
| BR-FR-15_BT-95_BT-102_LM, _BT-118_LM, _BT-151_LM | Codes L and M already rejected by the main assert (double error) |
| BR-FR-BD-02_BT-31, BR-FR-BD-02_BT-47 | Replaced by BR-FR-BD-02_GROUP-ROLES |
| 11 functions (10 code list functions and `is-valid-id-format`) | Replaced by global variables (§4.4) |

### 8.3 Changed assert identifiers

| V1.4.0.04 | V1.5.0 |
|---|---|
| BR-FR-03_EXT-FR-FE-134, BR-FR-03_EXT-FR-FE-135 | BR-FR-03_BT-134, BR-FR-03_BT-135 |
| BR-FR-15_BT-95_BT-118 | BR-FR-15_BT-118 |
| BR-FR-15_BT-95_BT-151 | BR-FR-15_BT-151 |
| BR-FR-20_BT-21 (note value) | BR-FR-31_BT-22; BR-FR-20_BT-21 checks the `bar` parameter |
| BR-FR-28-Value | BR-FR-28_BG-32 |
| BR-FR-32-LEGALID, BR-FR-32-GLOBALID | BR-FR-32_LEGALID, BR-FR-32_GLOBALID |
| BR-FR-CO-04_BT-4 | BR-FR-CO-04_BT-25 (+ BR-FR-CO-04_BT-26) |
| BR-FR-DEC-01_BT-110, BR-FR-DEC-01_BT-111 | BR-FR-DEC-01_BT-110_BT-111 |
| BR-FR-MV-08_BT-128 (presence and prefix) | BR-FR-MV-08_EXT-FR-FE-178 (presence), BR-FR-MV-08_BT-128 (prefix) |
| BR-FR-MV-14-EXT-FR-FE-136 / 138 | BR-FR-MV-14_EXT-FR-FE-136 / 138 |
| BR-FR-BD-14-EXT-FR-FE-136 / 138 | BR-FR-BD-14_EXT-FR-FE-136 / 138 |

All pattern identifiers change (5 patterns instead of 58). A tool that filters results by pattern should use the assert identifiers instead.

---

## 9. Impact for issuers and platforms

### 9.1 New possible rejections

- BR-FR-30 (line AFL and AVV) and BR-FR-DEC-01 (BT-111), previously inoperative.
- Badly formatted line VAT total amount (EXT-FR-FE-181 / 182) (BR-FR-DEC-01_EXT-FR-FE-181_182, new check).
- Date longer than 8 characters, for example with a time (BR-FR-03).
- "+" character in 0225 addresses and 0224 routing codes (BR-FR-23, BR-FR-24).
- Tab or line break at the start or end of an invoice identifier (BR-FR-02).
- Electronic address, VAT rate, attachment description or `schemeID` present but empty (BR-FR-12, 13, 16, 17, CO-10).
- Empty SIREN in B2B treatment (BR-FR-21, BR-FR-22).
- Already paid invoice where BT-112 ≠ BT-113 − BT-114 (CO-09).
- Corrective invoice whose preceding invoice reference has no number or date (CO-04).
- TXD note "MEMBRE_ASSUJETTI_UNIQUE" without a 0231 identifier (CO-13); VATEX-FR-CNWVAT outside a credit note (CO-18).
- Frameworks 8 and 9: missing subtype (MV-01); missing AFL or AVV, AVV outside the list (MV-03); missing date on a preceding invoice reference (MV-14, BD-14).

### 9.2 Integration

- Pass the `bar` parameter when the platform knows the treatment and the invoice has no BAR note. Without parameter or note, BR-FR-11, 21 and 22 (B2B treatment) do not apply, and BR-FR-16 applies.
- Update the identifier mapping tables (§8.3).
- BR-FR-BT-6 and BR-FR-20_BAR-MISMATCH are warnings and do not block the invoice.

---
