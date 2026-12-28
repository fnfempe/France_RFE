# Release notes – Schematron BR-FR-Flux2-UBL V1.5.0 (BETA)

| | |
|---|---|
| **Version** | V1.5.0_BETA (`BR-FR-Flux2-Schematron-UBL-OPT`), for testing and validation only |
| **Previous version** | V1.4.0.04 (fix04 of 2026-09-04), FATAL mode applicable from 1 October 2026 |
| **Applicable from** | Issuing and receiving in January 2027 (exact date to be confirmed) |
| **Syntax** | OASIS UBL 2.1 (Invoice and CreditNote) |
| **Complements** | Schematron EXTENDED-CTC-FR-UBL V1.5.0 |
| **Licence** | EUPL V1.2 (the V1.4 header wrongly said "EUPL 1.4.0") |
| **Maintainer** | FNFE-MPE |

---

## 1. Summary

V1.5.0 reorganises the Schematron for the French flow 2 rules (BR-FR) in UBL syntax to make it faster, more robust and easier to maintain. It fixes rules that never fired, supports Peppol invoices and adds a few checks. It is aligned with the CII version: same rules, same assert identifiers, same messages.

The main changes are:

- **Reorganisation**: 59 patterns, 142 rules and 175 asserts in V1.4; **5 patterns**, 76 rules and 178 asserts in V1.5, with no rule shadowing.
- **Global variables**: code lists, billing framework, document type, currencies, identifiers, BAR treatment. They replace the code list functions.
- **XSLT keys** (`xsl:key`) to find the parent line and the child lines.
- **External `bar` parameter**: the BAR treatment can be passed at validation time when the invoice has no BAR note.
- **Peppol invoices**: the billing framework is read from the additional document reference `CADRE_DE_FACTURATION`.
- **Optimisation**: about 5 to 6 times faster than V1.4.0.04, up to 11.6 times on a 3,000-line S8 multi-vendor invoice (§5).
- **XPath robustness**: `[1]`, `normalize-space`, `castable as xs:decimal`, `[0-9]` instead of `\d`.
- **Fixes** for inoperative or shadowed rules: BR-FR-09 (EXT-FR-FE-146), BR-FR-10, BR-FR-16 (BT-103, BT-152 of credit notes), BR-FR-27, BR-FR-29, BR-FR-30, BR-FR-03 (BT-9 of credit notes), BR-FR-DEC-01 (BT-111), BR-FR-MV-12.
- **New rules**: BR-FR-BT-6, BR-FR-CO-13, BR-FR-CO-18, and presence checks in the MV and BD rules.
- **Messages** prefixed with the identifier in brackets (`[BR-FR-xx_BT-yy]`), harmonised with CII. They give the value found, the line number (BT-126) and the accepted values.

> ⚠️ Some rules that never fired in V1.4 are now active, and many assert identifiers change (alignment with CII). Invoices accepted by V1.4 may be rejected by V1.5 (see §9), and identifier mapping tables must be updated (see §8.3).

---

## 2. Architecture

### 2.1 Reorganisation into 5 patterns

With the ISO skeleton, each pattern is one full pass over the document. Going from 59 to 5 patterns cuts the number of passes accordingly.

| V1.5 pattern | Content | V1.4 patterns included |
|---|---|---|
| `BR-FR-DOCUMENT` | A single rule on the root (`ubl:Invoice` or `cn:CreditNote`) | BR-FR-05, 06, 08, 10, 11, 12, 13, 18, 20, 21, 22, 29, 31, CO-03, CO-04, CO-05, CO-07, CO-08, CO-09, CO-12, CO-14, CO-15, MV-02, BD-02, MV-11, MV-12, and the new BR-FR-BT-6 and CO-13 |
| `BR-FR-LIGNES` | A single rule for the line (`cac:InvoiceLine` or `cac:CreditNoteLine`), plus item attributes (BG-32) | BR-FR-27, 28, 30, MV-01, MV-03, MV-05, MV-06, MV-07, MV-08, MV-09, MV-10, MV-14, BD-14 |
| `BR-FR-PARTIES` | One rule per party, per delivery location and per electronic address; 0224, 0002 and 0231 identifiers | BR-FR-09, 23, 24, 25, 26, 32, CO-10 |
| `BR-FR-TVA` | One rule per VAT node (document allowance or charge, breakdown, line), rates, exemption codes | BR-FR-15, 16, DEC-04, and the new CO-18 |
| `BR-FR-FORMATS` | Invoice identifiers, dates, document types, attachments, amounts, quantities, prices | BR-FR-01, 02, 03, 04, 17, DEC-01, DEC-02, DEC-03, MV-13, BD-13 |

A **rule index**, placed after the functions, gives for each rule (in BR-FR, CO, DEC, MV/BD order) its pattern, its context nodes and its assert identifiers.

### 2.2 Shadowing and inoperative rules removed

In a pattern, only one rule runs per node: the first whose context matches. To merge without shadowing:

- rules on the same node are combined into **a single rule**;
- conditions that were in the context move into the test, as `not(condition) or (test)`.

V1.4 shadowing and defects fixed:

| Rule | Defect in V1.4 | Fix in V1.5 |
|---|---|---|
| BR-FR-27 | Context `ubl:Invoice/cac:Item/...`: the item sits under the line, **the rule never fired** | Context `cac:InvoiceLine/cac:Item/cac:AdditionalItemProperty` (and credit note) |
| BR-FR-29 | AFL and AVV counted **inside each** `AdditionalDocumentReference`, which has a single `cbc:ID`: duplicates were never detected | Counted across the whole invoice, invoiced objects (`DocumentTypeCode` 130) |
| BR-FR-30 | Same defect at line level (`DocumentReference`) | Counted across the whole line |
| BR-FR-09 (EXT-FR-FE-146) | Context on `DeliveryLocation`, then `cac:DeliveryLocation/cbc:ID` looked up under that node: **the SIRET was never found** | Context on the line `cac:Delivery` |
| BR-FR-10 | Context on `PartyLegalEntity`: a seller **without** `PartyLegalEntity` was not reported | Context on the root |
| BR-FR-16 (BT-103) | Same context as the BT-96 rule: **it never ran** | Single BT-96 / BT-103 rule |
| BR-FR-16 (BT-152) | Context `cac:InvoiceLine/...`: **credit note lines** were not checked | `cac:InvoiceLine` and `cac:CreditNoteLine` |
| BR-FR-03 (BT-9) | Context `cn:CreditNote/cbc:DueDate`, which does not exist in UBL: the due date of a **credit note** was not checked | `cn:CreditNote/cac:PaymentMeans/cbc:PaymentDueDate` |
| BR-FR-DEC-01 (BT-111) | Same context as the BT-110 rule: **it never ran** | Single BT-110 / BT-111 rule |
| BR-FR-01 | The format was checked twice (BR-FR-01 and BR-FR-02): double error | BR-FR-01 = length, BR-FR-02 = format |
| BR-FR-15 | Second L / M assert redundant with the first (double error); wrong identifier `BR-FR-08_BT-151-2` | One assert per BT |
| BR-FR-MV-12 | `preceding::` compared with every preceding AFL, including those of DETAIL lines: possible false positives | Comparison limited to the AFL of GROUP lines without parent |
| BR-FR-CO-09 (BT-23-3) | `string($dueDate)` on two dates (DueDate and PaymentDueDate): dynamic error | `$dueDates` variable |
| BR-FR-MV-01, MV-11 | Pattern-level `let`, `$invoiceID` defined in MV-01 and used by other patterns | Global variables; all `let` at the top of the rule (ISO Schematron) |

### 2.3 In-file documentation

- Rule index (§2.1).
- Each global variable has a "used by" comment listing the rules and variables that use it.
- Each merge is commented (`MODIF V1.5`), with the instruction to follow before adding a rule to a pattern.

---

## 3. XPath robustness

| Technique | Purpose | Examples |
|---|---|---|
| `(element)[1]` | Avoid XPTY0004 when an element is repeated | BR-FR-09, 10, 12, 13, 21/22, CO-03, CO-09, CO-15, MV-06/07 |
| `normalize-space()` | Ignore stray whitespace, reject empty values | Codes, `schemeID`, `unitCode`, `currencyID`, line subtypes |
| `castable as xs:decimal` | Report a non-numeric amount without a dynamic error | CO-09, MV-05, MV-09, MV-10 |
| `[0-9]` instead of `\d` | `\d` accepts any Unicode digit | SIREN, SIRET, amounts, quantities, rates |
| `castable as xs:date` | Simple and exact date check | BR-FR-03 |
| Contexts anchored on the root (`/*/`, `ubl:Invoice/…`, `cn:CreditNote/…`) | Precise contexts, invoices and credit notes handled the same way | BR-FR-03, 09, 23, 25, DEC-01 |
| Reading `#CODE#value` notes | All BAR and TXD notes read, value up to the next `#` | BR-FR-20/31, CO-14 |
| `ChargeIndicator` | Accept `true` / `false` and `1` / `0`, distinguish allowance and charge in messages | BR-FR-15, 16, DEC-01, DEC-04 |
| Values in messages | Faster diagnosis: line number, values found, accepted values, location | All asserts |

---

## 4. Global variables, parameter and XSLT keys

### 4.1 Global variables (schema-level `<let>`)

| Variable | Content |
|---|---|
| `$isPeppol`, `$peppolCustomizationID` | Peppol BIS Billing 3.0 invoice (`cbc:CustomizationID`) |
| `$cadreDeFacturation`, `$cadreDeFacturationCodes` | Billing framework (BT-23): `cbc:ProfileID`, or in Peppol the `AdditionalDocumentReference` described as `CADRE_DE_FACTURATION`; list of the 20 allowed frameworks |
| `$isSpecialContract`, `$isSpecialContractMV`, `$isSpecialContractBD` | Frameworks S8, B8, M8, S9, B9, M9 |
| `$typeCode`, `$documentTypeCodes` | Document type (BT-3, `InvoiceTypeCode` or `CreditNoteTypeCode`) and sorted list of the 16 allowed types |
| `$creditNoteTypeCodes`, `$priorRefCreditNoteTypeCodes`, `$selfBilledTypeCodes`, `$correctiveTypeCodes`, `$prePaymentTypeCodes`, `$mvCorrectionTypeCodes`, `$bdCorrectionTypeCodes` | Document type families, with the booleans `$isCreditNote`, `$needsPriorRef`, `$isSelfBilled`, `$isCorrective`, `$isMVCorrection`, `$isBDCorrection` |
| `$paidCdfCodes`, `$finalInvCdfCodes`, `$specialContractCodes`, `$avvAllowedCodes` | Billing framework families |
| `$invCurrency`, `$accCurrency`, `$minorCurrencyUnit` | Currencies BT-5 and BT-6, minor currency unit (1 for currencies without decimals, otherwise 0.01) |
| `$sellerID`, `$buyerID`, `$invoiceID`, `$issueDate`, `$dueDates` | Seller and buyer SIREN (scheme 0002 CompanyID, otherwise first CompanyID), BT-1, BT-2, non-empty BT-9 (`DueDate` or `PaymentDueDate`) |
| `$vatRates`, `$vatRatePattern`, `$vatCategoryCodes`, `$attachmentCodes`, `$barTreatmentCodes` | VAT rates, VAT categories, attachment codes, BAR treatments |
| `$idPattern`, `$maxInvIDLength`, `$maxEndpointLength`, `$maxCodeRoutageLength` | Identifier format (BR-FR-02) and maximum lengths (35, 125, 100) |
| `$hasAUID`, `$isAUMember`, `$txdValue` | Single VAT group (CO-13 to CO-15) |
| `$barNoteValue`, `$barParamValue`, `$barTreatment`, `$barSource` | BAR treatment used and its source |

Code lists are compared by sequence equality (`= $list`) and shown in messages with `string-join`.

### 4.2 External `bar` parameter

The BAR treatment used is, in order:

1. the value of the first non-empty `#BAR#value` note;
2. otherwise, the value of the XSLT parameter `bar` passed when the validation starts;
3. otherwise, `NOT_SPECIFIED`.

BR-FR-11, BR-FR-16, BR-FR-21 and BR-FR-22 therefore also apply to invoices without a BAR note when the platform passes the parameter. A block of variables to activate is provided as a comment for processors that cannot pass a parameter.

### 4.3 XSLT keys

| Key | Usage |
|---|---|
| `lineByID` | Parent line found by its identifier (BR-FR-MV-06, MV-07) |
| `childLinesByParent` | Child lines of a GROUP line, found by the identifier of their parent line (`BillingReferenceLine/cbc:ID` of the first reference to the invoice itself that has a subtype). Same definition as EXTENDED-CTC-FR-UBL; used by BR-FR-MV-05 and MV-10 |

### 4.4 Functions

| Function | Change |
|---|---|
| `is-valid-date-format` | YYYY-MM-DD format through `castable as xs:date`. Leading and trailing spaces tolerated, time zone rejected |
| `is-valid-schemeid-format` | The "+" character is no longer allowed (BR-FR-23, BR-FR-24) |
| `is-valid-decimal-*`, `is-valid-percent-4-2-positive` | `[0-9]` instead of `\d`; length measured with `translate` instead of `replace` (same result) |
| `check-siret-siren-coherence` | `[0-9]` instead of `\d` |
| `is-valid-id-format` | Removed: BR-FR-02 applies `$idPattern` to the raw value (tab or line break at the start or end rejected) |
| `is-valid-document-type-code`, `is-valid-billing-mode`, `is-valid-bar-treatment`, `is-valid-eas-code`, `is-valid-vat-category-code`, `is-valid-vat-rate`, `is-valid-attachment-code`, `isSpecialContract`, `isSpecialContractMV`, `isSpecialContractBD` | Removed, replaced by global variables (`is-valid-eas-code` was used by no rule) |

---

## 5. Optimisation

| Technique | Effect |
|---|---|
| 5 patterns instead of 59 | 5 passes over the document instead of 59 |
| Global variables | Framework, type, currencies, identifiers computed once per document |
| Conditions in the tests (`not($isSpecialContract) or …`) | The test stops as soon as the condition is false: MV/BD rules cost almost nothing on an ordinary invoice |
| Guarded expensive variables (`if (…) then … else ()`) | GROUP lines, sub-lines, linked breakdowns, parent line, DETAIL lines: computed only when the rule applies |
| Shared variables within a rule | An expression used by several rules is computed once (notes, electronic addresses, GROUP lines without parent, AFL number…) |
| `lineByID` and `childLinesByParent` keys | Parent and child lines found without scanning the lines again: the cost stays proportional to the number of lines, S8 invoices included |

Measurements (Saxon 12, median, invoices without errors) between the original V1.4.0.04 file and the `BR-FR-Flux2-Schematron-UBL-OPT` version:

| Invoice | V1.4.0.04 | V1.5 OPT | Gain |
|---|---|---|---|
| S1, 50 lines | 74 ms | 14 ms | × 5.1 |
| S1, 1,000 lines | 1,350 ms | 257 ms | × 5.3 |
| S1, 3,000 lines | 4,382 ms | 745 ms | × 5.9 |
| S8, 50 lines | 113 ms | 21 ms | × 5.4 |
| S8, 1,000 lines | 3,316 ms | 420 ms | × 7.9 |
| S8, 3,000 lines | 16,787 ms | 1,446 ms | × 11.6 |

On multi-vendor invoices (S8), the V1.4 time per line grows with invoice size (3.3 ms at 1,000 lines, 5.6 ms at 3,000 lines): several rules scan all lines for each line (parent line lookup in MV-06/07, child lines in MV-05/10, `preceding::` in MV-12). In V1.5 it stays roughly constant (0.42 to 0.48 ms) thanks to the `lineByID` and `childLinesByParent` keys. Compilation is also faster (144 ms against 239 ms).

Most of the gain comes from the merge: the same V1.5 split into 49 separate patterns is about 4 times slower than the 5-pattern version.

Equivalence between the 49-pattern and 5-pattern versions was checked on 101 test invoices and credit notes, with 4 values of the `bar` parameter (404 validations): they produce exactly the same errors (identifier, severity, location, text).

> ℹ️ Moving the MV/BD rules into a dedicated pattern was measured: it is slower (about +10%), because one more pattern costs a full traversal even when none of its rules apply.

---

## 6. Rewritten rules

### 6.1 Identifiers, dates and codes (BR-FR-01 to BR-FR-08)

| Rule | Change |
|---|---|
| BR-FR-01 / 02 | BR-FR-01 checks the length (normalised value), BR-FR-02 the format (raw value). Line number for EXT-FR-FE-136 |
| BR-FR-03 | Anchored contexts; BT-9 of the credit note (`PaymentDueDate`) checked. Message fixed: YYYY-MM-DD format (V1.4 announced YYYYMMDD) |
| BR-FR-04 | Normalised code, single `$documentTypeCodes` list shown in the message |
| BR-FR-05 / 06 | Identifiers by code (`_PMT`, `_PMD`, `_AAB`, `_TXD`) instead of `-1`, `-2`… |
| BR-FR-08 | Framework read from `cbc:ProfileID` or, in Peppol, from the `CADRE_DE_FACTURATION` reference; source shown in the message |

### 6.2 Parties and identifiers (BR-FR-09 to 13, 23 to 26, 32, CO-10)

| Rule | Change |
|---|---|
| BR-FR-09 | First SIRET and first SIREN, normalised; EXT-FR-FE-146 fixed (§2.2). The message says "SIREN absent" when the fallback on the SIRET applies |
| BR-FR-10 | Root context (§2.2); the message distinguishes a missing, empty or invalid identifier |
| BR-FR-11 | Applies as soon as the treatment used is B2B (note or parameter); the source is given |
| BR-FR-12 / 13 | First EndpointID; an address present but empty is rejected |
| BR-FR-23 | "+" rejected; normalised `schemeID`; party named in the message |
| BR-FR-24 / 26 | Format and length in the same rule; length on the normalised value |
| BR-FR-25 | Length on the normalised value; scheme shown |
| BR-FR-32 | Contexts without `//`; value and location in the message |
| BR-FR-CO-10 | An empty `schemeID` is rejected (V1.4 only rejected a missing attribute); duplicate schemes are listed |

### 6.3 BAR treatment (BR-FR-20, 21, 22, 31)

| Rule | Change |
|---|---|
| BR-FR-31_BT-21 | All BAR notes must carry **the same** value; two identical BAR notes are accepted (V1.4 rejected them) |
| BR-FR-31_BT-22 | Value of **each** BAR note checked (V1.4 only read the first one) |
| BR-FR-20_BT-21 | Now checks the value of the `bar` **parameter** |
| BR-FR-21 / 22 | SIREN taken from `$buyerID` / `$sellerID`; **an empty SIREN is rejected** (in V1.4, `starts-with(x, '')` was always true) |

### 6.4 VAT (BR-FR-15 to 18)

| Rule | Change |
|---|---|
| BR-FR-15 | One assert per BT. **A missing category code is rejected** (V1.4 accepted it), except on GROUP and INFORMATION lines. Allowance and charge distinguished |
| BR-FR-16 | **Not checked when the treatment is B2CINT.** BT-103 and BT-152 of credit notes checked (§2.2). Rates compared numerically with `$vatRates` (at most 2 decimals, no space or leading zero) |
| BR-FR-17 | Normalised description; in Peppol, `CADRE_DE_FACTURATION` is accepted |
| BR-FR-18 | Normalised description |

### 6.5 Item attributes and invoiced objects (BR-FR-27 to 30)

| Rule | Change |
|---|---|
| BR-FR-27 | Context fixed (§2.2); line number |
| BR-FR-28 | Same rule as BR-FR-27; normalised `unitCode`; the message states the situation |
| BR-FR-29 / 30 | Counting fixed (§2.2); only invoiced objects (`DocumentTypeCode` 130) are counted; values listed |

### 6.6 Consistency rules (CO-03 to CO-15)

| Rule | Change |
|---|---|
| CO-03 | Also applies to an `Invoice` document of type 262; first occurrences, normalised |
| CO-04 | Type read on invoices and credit notes; number of references (BT-25) checked separately from the number and date (BT-26) |
| CO-05 | Non-empty numbers and dates required; an empty subtype counts as DETAIL; lines without a reference listed |
| CO-07 | Earlier due dates listed; Peppol framework taken into account |
| **CO-09** | Rounding taken into account: **BT-112 = BT-113 − BT-114** (V1.4: BT-113 = BT-112) |
| CO-12 | Non-empty VAT amount in EUR required; normalised `currencyID` |
| CO-14 / 15 | All TXD notes read; CO-15 requires a non-empty VAT number (`TaxScheme` = VAT); the message says what is missing |

### 6.7 Numeric formats (DEC-01 to DEC-04)

| Rule | Change |
|---|---|
| DEC-01 | BT-110 and BT-111 merged (§2.2); contexts anchored on the root; allowance and charge distinguished; line number. Line VAT total amount (EXT-FR-FE-181 / 182) checked by a dedicated rule (§7) |
| DEC-02 | Context on `BaseQuantity` (BT-149); an empty base quantity is rejected |
| DEC-03 | Context on `PriceAmount` (BT-146); an empty price is rejected. The message says whether a negative amount is allowed (S9, B9, M9) |
| DEC-04 | Message fixed: a zero rate is allowed |

### 6.8 Multi-vendor and bidirectional (MV, BD)

| Rule | Change |
|---|---|
| MV-01 | Normalised invoice number; several line references handled |
| MV-02 | An empty `BillingReferenceLine` counts as missing |
| BD-02 | BT-30 and BT-47 asserts replaced by GROUP-ROLES; title added |
| **MV-03** | **AVV**: whitelist `$avvAllowedCodes` (frameworks outside families 8 and 9) instead of excluding only M8, S8, B8. EXT-FR-FE-182 required only if BT-6 differs from BT-5 |
| MV-05 | DETAIL or GROUP child lines, found through the `childLinesByParent` key. Tolerance of one minor currency unit per child line (minimum 1) |
| MV-06 / 07 / 08 | Parent line through the `lineByID` key; presence and consistency with the parent reported separately. If the parent does not exist, EXTENDED-CTC-FR reports it |
| MV-09 / 10 | `castable` amounts; tolerance of one minor currency unit per breakdown (MV-09) or per sub-line (MV-10), at least one |
| **MV-11** | Simplified and reported once: a GROUP line without parent of the main seller carries an AFL equal to BT-1 |
| MV-12 | False positives removed (§2.2); duplicates listed |
| MV-13 / BD-13 | `$selfBilledTypeCodes` list; BD-13 title fixed |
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
| **BR-FR-DEC-01_EXT-FR-FE-181_182** | fatal | Format of the line VAT total amount (`cac:InvoiceLine/cac:TaxTotal/cbc:TaxAmount`), in invoice currency (EXT-FR-FE-181) or accounting currency (EXT-FR-FE-182): at most 2 decimals and 19 characters |

---

## 8. Relaxed and removed rules, changed identifiers

### 8.1 Relaxations

- BR-FR-31: several BAR notes with the same value accepted.
- BR-FR-03, 04, 08, 17, 18: leading and trailing spaces tolerated.
- BR-FR-16: not checked for the B2CINT treatment.
- BR-FR-17: `CADRE_DE_FACTURATION` accepted in Peppol.
- BR-FR-MV-03 (EXT-FR-FE-182): required only if BT-6 ≠ BT-5.
- MV-05, MV-09, MV-10: tolerance of at least one minor currency unit.

### 8.2 Removed

| Item | Reason |
|---|---|
| BR-FR-01_BT-1-2, BR-FR-01_BT-25-2, BR-FR-01_EXT-FR-FE-136-2 | Format already checked by BR-FR-02 (double error) |
| BR-FR-15_BT-95_BT-102-2, BR-FR-15_BT-118-2, BR-FR-08_BT-151-2 | Codes L and M already rejected by the main assert (double error) |
| BR-FR-BD-02_BT-30, BR-FR-BD-02_BT-47 | Replaced by BR-FR-BD-02_GROUP-ROLES |
| 11 functions (7 code lists, `isSpecialContract`, `isSpecialContractMV`, `isSpecialContractBD` and `is-valid-id-format`); 8 of 19 remain | Replaced by global variables (§4.4) |

### 8.3 Changed assert identifiers

| V1.4.0.04 | V1.5.0 |
|---|---|
| BR-FR-01_BT-1-1, BR-FR-01_BT-25-1, BR-FR-01_EXT-FR-FE-136-1 | BR-FR-01_BT-1, BR-FR-01_BT-25, BR-FR-01_EXT-FR-FE-136 |
| BR-FR-05_BT-22-1 / -2 / -3 | BR-FR-05_BT-22_PMT / _PMD / _AAB |
| BR-FR-06_BT-21-1 / -2 / -3 / -4 | BR-FR-06_BT-21_PMT / _PMD / _AAB / _TXD |
| BR-FR-15_BT-95_BT-102-1 | BR-FR-15_BT-95_BT-102 |
| BR-FR-15_BT-118-1 | BR-FR-15_BT-118 |
| BR-FR-15_BT-151-1 | BR-FR-15_BT-151 |
| BR-FR-16_BT-96, BR-FR-16_BT-103 | BR-FR-16_BT-96_BT-103 |
| BR-FR-20_BT-21 (note value) | BR-FR-31_BT-22; BR-FR-20_BT-21 checks the `bar` parameter |
| BR-FR-28-Value | BR-FR-28_BG-32 |
| BR-FR-30_BT-21 (BR-FR-31 pattern) | BR-FR-31_BT-21 |
| BR-FR-32-LEGALID, BR-FR-32-ID | BR-FR-32_LEGALID, BR-FR-32_GLOBALID |
| BR-FR-CO-04_BT-3 | BR-FR-CO-04_BT-25 (+ BR-FR-CO-04_BT-26) |
| BR-FR-DEC-01_BT-110, BR-FR-DEC-01_BT-111 | BR-FR-DEC-01_BT-110_BT-111 |
| BR-FR-DEC-01_BT-110 on a line VAT amount (relative context) | BR-FR-DEC-01_EXT-FR-FE-181_182 |
| BR-FR-MV-08_BT-128 (presence and prefix) | BR-FR-MV-08_EXT-FR-FE-178 (presence), BR-FR-MV-08_BT-128 (prefix) |
| BR-FR-MV-BD_BT-3 | BR-FR-BD-13_BT-3 |
| BR-FR-MV-14-EXT-FR-FE-136 / 138 | BR-FR-MV-14_EXT-FR-FE-136 / 138 |
| BR-FR-BD-14-EXT-FR-FE-136 / 138 | BR-FR-BD-14_EXT-FR-FE-136 / 138 |

All pattern identifiers change (5 patterns instead of 59). A tool that filters results by pattern should use the assert identifiers instead. UBL assert identifiers are now **identical to the CII ones**.

---

## 9. Impact for issuers and platforms

### 9.1 New possible rejections

- Previously inoperative rules: BR-FR-27 (item attributes), BR-FR-29 and 30 (duplicate AFL and AVV), BR-FR-09 (SIRET of the line delivery location), BR-FR-10 (seller without legal entity), BR-FR-16 (credit note line rates), BR-FR-03 (credit note due date), BR-FR-DEC-01 (BT-111).
- Missing VAT category code outside GROUP or INFORMATION lines (BR-FR-15).
- "+" character in 0225 addresses and 0224 routing codes (BR-FR-23, BR-FR-24).
- Tab or line break at the start or end of an invoice identifier (BR-FR-02).
- Electronic address, price, base quantity, attachment description or `schemeID` present but empty (BR-FR-12, 13, 17, DEC-02, DEC-03, CO-10).
- BAR note with a value outside the list, even if it is not the first one (BR-FR-31_BT-22).
- Empty SIREN in B2B treatment (BR-FR-21, BR-FR-22).
- Already paid invoice where BT-112 ≠ BT-113 − BT-114 (CO-09).
- Corrective invoice whose preceding invoice reference has no number or date (CO-04).
- TXD note "MEMBRE_ASSUJETTI_UNIQUE" without a 0231 identifier (CO-13); tax representative without a VAT number under the VAT scheme (CO-15); VATEX-FR-CNWVAT outside a credit note (CO-18).
- Frameworks 8 and 9: AVV outside the list (MV-03); missing date on a preceding invoice reference (MV-14, BD-14).

### 9.2 Line VAT amount

In V1.4, the relative context `cac:TaxTotal/cbc:TaxAmount` of BR-FR-DEC-01 also checked, implicitly, the line VAT amount (EXT-FR-FE-181), under the identifier BR-FR-DEC-01_BT-110. In V1.5, the BT-110 / BT-111 context is anchored on the root and the line amount has its own rule: BR-FR-DEC-01_EXT-FR-FE-181_182, which distinguishes invoice currency (EXT-FR-FE-181) and accounting currency (EXT-FR-FE-182). The check is unchanged; only the identifier changes.

### 9.3 Integration

- Pass the `bar` parameter when the platform knows the treatment and the invoice has no BAR note. Without parameter or note, BR-FR-11, 21 and 22 (B2B treatment) do not apply, and BR-FR-16 applies.
- Peppol invoices: the billing framework must be given in an `AdditionalDocumentReference` described as `CADRE_DE_FACTURATION`.
- Update the identifier mapping tables (§8.3).
- BR-FR-BT-6 and BR-FR-20_BAR-MISMATCH are warnings and do not block the invoice.

---