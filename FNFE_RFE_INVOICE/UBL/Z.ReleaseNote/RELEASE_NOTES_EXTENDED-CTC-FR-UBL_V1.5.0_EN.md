# Release notes – EXTENDED-CTC-FR-UBL Schematron V1.5.0 (BETA)

| | |
|---|---|
| **Version** | V1.5.0_BETA (`EXTENDED-CTC-FR-UBL`), for testing and validation only |
| **Previous version** | V1.4.0.04 (based on EN16931 V1.3.16) |
| **EN16931 base** | EN16931 Schematron V1.3.17 (2026-10-09) |
| **Applicable** | January 2027 (exact date to be confirmed) |
| **Syntax** | OASIS UBL 2.1 (Invoice and CreditNote) |
| **Licence** | EUPL V1.2 (the V1.4 header wrongly said "version 1.4.0") |
| **Maintainer** | FNFE-MPE |

---

## 1. Summary

V1.5.0 aligns EXTENDED-CTC-FR UBL with EN16931 V1.3.17 and with the CII version. It also restructures the Schematron so that every rule runs in phase-based validation, and makes the calculations more reliable.

Main changes:

- **Architecture**: patterns renamed and reorganised, complete phases (the syntax and sub-line patterns were in no phase).
- **XPath robustness**: `[1]`, `normalize-space`, `castable as xs:decimal`, absolute contexts, `ChargeIndicator` without FORG0001 errors.
- **Performance**: global variables and XSLT keys (`xsl:key`).
- **Rewrite** of the totals, VAT breakdown, line, sub-line, note and payment means rules.
- **Single DETAIL predicate** for totals, VAT breakdown and line rules (three different readings in V1.4).
- **New rules**: single gross price, line period, concatenated notes, party names, etc.
- **Messages** of the BR-FREXT-CO-xx and BR-FREXT-xx-08 rules are now in English (French in V1.4).
- **Identifiers**: categories L and M move from AF / AG to IG / IP, and several identifiers are fixed (§7.2).
- **Alignment with CII**: same identifiers and same behaviour for business rules, checked with equivalent test cases (§10, §11.5).

> ⚠️ Some rules that never fired in V1.4 are now active, and several tests are stricter. Invoices accepted in V1.4 may therefore be rejected in V1.5 (see §9), and identifier mapping tables must be updated (see §7.2).

---

## 2. Architecture

### 2.1 Patterns and phases

| Phase | V1.4.0.04 | V1.5.0 |
|---|---|---|
| `EN16931-model-phase` (V1.4: `EN16931model_phase`) | `UBL-model` | `EN16931-UBL-Model`, `BR-FREXT-VAT-CATEGORIES`, `BR-FREXT-SUBLINES` |
| `codelist_phase` | `Codesmodel` | `EN16931-Codes` |
| `syntax_phase` | *(none)* | `EN16931-UBL-Syntax` |

In V1.4, the `UBL-syntax` and `UBL-EXTENDED-CTC-FR` patterns (sub-lines and BR-FREXT-04) belonged to no phase, so they did not run in phase-based validation. V1.4 had 4 patterns, V1.5 has 5.

### 2.2 Rule-chaining defects fixed

| Rules | Cause in V1.4 | Fix in V1.5 |
|---|---|---|
| BR-FREXT-CL-20, 20-TAX, 20-LISTID | Three rules on the same node: with an empty or space-padded `@listID`, no rule checked the code, or only the LISTID rule applied | One rule, three asserts (§5.10) |
| BR-DEC-13, BR-DEC-15 | `@currencyID = cbc:DocumentCurrencyCode` evaluated relative to `cbc:TaxAmount`: always true, **never checked** | Comparison with `$invoiceCurrency` and `$accCurrency` |
| `(A \| B)/C` contexts | Parenthesised union pattern, not allowed in XSLT 2.0 (only accepted by an XSLT 3.0 processor) | `A/C \| B/C` patterns (BR-55, UBL-SR-06, UBL-SR-07, sub-lines) |
| Per-VAT-category rules | One rule per category on `TaxCategory`, with `ChargeIndicator = false()` predicates (FORG0001 on an invalid indicator) | `BR-FREXT-VAT-CATEGORIES` pattern: one rule per category and per node (breakdown, line, allowance, charge), mutually exclusive predicates |

### 2.3 Abstract rule

The calculations shared by the VAT breakdown rules (taxable amount and VAT amount) are grouped in the abstract rule `VATBreakdownAmounts`. Each category rule calls it with `<extends rule="VATBreakdownAmounts"/>`. The context of the breakdown rules moves from `cac:TaxCategory` to `cac:TaxSubtotal`: the location reported in the SVRL changes.

---

## 3. XPath robustness

| Technique | Purpose | Examples |
|---|---|---|
| `(element)[1]` | Avoid XPTY0004 when an element is repeated (cardinality is checked elsewhere) | Amounts, category codes, exemption reasons |
| `normalize-space()` | Ignore stray spaces, reject empty values | Codes, identifiers, names, reasons |
| `castable as xs:decimal` | Ignore non-numeric values, already reported by the XSD | All amount calculations, rates |
| `xs:decimal` sums | Avoid `xs:double` rounding errors | BR-FREXT-CO-xx, BR-FREXT-xx-08, BR-CO-14 |
| Absolute contexts `/ubl:Invoice/...`, `/cn:CreditNote/...`, `/*/...` | Precise context (excludes homonymous line or allowance elements) and faster | Most business rules |
| `ChargeIndicator` | Accept `true` / `false` and `1` / `0`, without FORG0001 | Allowances, charges, keys |
| `upper-case(TaxScheme/ID) = 'VAT'` | Case-insensitive business rules | Category rules, BR-32, BR-37, BR-47, BR-FREXT-CO-04 |
| Values in messages | Faster diagnosis: line identifier (BT-126), expected and computed amounts, codes | Most asserts |

---

## 4. Global variables and XSLT keys

### 4.1 Global variables (schema-level `<let>`)

| Variable | Content |
|---|---|
| `$invoiceID` | Invoice number (BT-1), read once |
| `$lineStatusCode` | Line subtypes: DETAIL, GROUP, INFORMATION |
| `$invoiceCurrency`, `$accCurrency` | Invoice currency (BT-5) and VAT accounting currency (BT-6) |
| `$zeroDecimalCurrencies`, `$minorCurrencyUnit` | Zero-decimal currencies and minor currency unit (1 or 0.01) |
| `$invoiceTypeCodes`, `$creditNoteTypeCodes` | UNTDID 1001 (invoices and credit notes) |
| `$countryCodes`, `$vatPrefixes` | ISO 3166-1 with 1A and XI, plus the EL prefix |
| `$currencyCodes` | ISO 4217 |
| `$icd6523Codes`, `$icd6523CodesExtended` | ISO 6523 ICD, plus BY and SE |
| `$chargeReasonCodes7161`, `$taxTypeCodes5153` | Charge reasons and non-VAT taxes |
| `$vatCategoryCodes`, `$vatexCodes` | UNCL 5305 and VATEX |
| `$attributeCodeFx`, `$attributeCode6313`, `$attributeCode6063`, `$attributeCode7143`, `$attributeCode7405` | Item attribute codes (EXT-FR-FE-159), by `@listID` |
| `$seller`, `$sellerTaxRepresentative`, `$buyer` | Parties |
| `$hasSellerVATOrTaxID`, `$hasSellerVATID`, `$hasTaxRepVATID`, `$hasBuyerVATID`, `$hasBuyerLegalID` | Presence of identifiers, computed once per document |
| `$detailLines` | DETAIL lines: subtype DETAIL, empty or absent (single definition) |
| `$documentVatTaxes`, `$documentVatCategories` | Document VAT data: DETAIL lines, document-level allowances and charges |
| `$allVatBreakdownKeys` | **Temporary**, used by the "ini" rules |

Code lists are now compared by sequence equality (`= $list`), no longer by `contains()` on a string.

### 4.2 XSLT keys

| Key | Use |
|---|---|
| `childLinesByParent` | Sub-lines: child lines of a GROUP line (BR-FREXT-08, BR-FREXT-12) |
| `linesByID` | Sub-lines: existence of the parent line (BR-FREXT-11) |
| `lineByVatBreakdownKey`, `allowanceByVatBreakdownKey`, `chargeByVatBreakdownKey` | VAT breakdown, indexed by the key "category\|rate\|exemption code\|exemption text" (BR-FREXT-xx-08) |

In V1.4, each VAT breakdown ran six `//cac:InvoiceLine | //cac:CreditNoteLine` scans: the cost was quadratic. The keys make it linear.

---

## 5. Rewritten rules

### 5.1 Document totals (BG-22)

The rule has been rewritten: anchored context, calculations grouped in variables, `xs:decimal` sums, DETAIL lines read from `$detailLines`.

- **BR-FREXT-CO-10, 11, 12, 13, 15**: the tolerance is 0.01 × the number of amounts actually summed.
- A missing amount no longer produces a duplicate error: missing BT-106 or BT-109 is reported only by BR-12 or BR-13.
- **BR-FREXT-CO-15**: when BT-110 is not provided in the invoice currency (or is provided more than once), **BT-112 must equal BT-109**. V1.4 announced this check in its message but did not perform it.
- **BR-CO-16**: BT-113 and BT-114 are 0 when absent.
- **BR-53** moves into this rule. It requires BT-111 when BT-6 is present, and **now rejects BT-6 equal to BT-5**, as CII V1.4 already did (see §10).
- **BR-DEC-13 and 15** are actually checked (§2.2).
- Messages in English, with the compared values.

### 5.2 Presence of VAT categories (BR-FREXT-x-01)

- Simplified test: a category appears in the VAT breakdown (BG-23) **if and only if** it is used on a DETAIL line, a document-level allowance or a document-level charge. The result is the same as V1.4 in both directions.
- Breakdown categories are taken into account only when `TaxScheme/ID` is `VAT`.
- The message lists the document categories and the breakdown categories.
- Renaming aligned with EN16931 V1.3.17: **BR-FREXT-AF-01** (L, IGIC) becomes **BR-FREXT-IG-01**, and **BR-FREXT-AG-01** (M, IPSI) becomes **BR-FREXT-IP-01**.

### 5.3 Taxable amount per breakdown (BR-FREXT-xx-08)

- Computed with XSLT keys, DETAIL lines only, context on `cac:TaxSubtotal`.
- Exemption code compared in upper case (BR-CL-22 accepts lower case); rate normalised as `xs:decimal` (20, 20.0 and 20.00 are equal).
- The rule accepts two modes during the transition period:
  - **rev** (EN16931 2026, target): aggregation by category, rate, exemption code **and** text;
  - **ini** (EN16931 2017, **temporary**): aggregation by category and rate only.
- Two **temporary** warnings report the gap between the modes:
  - **BR-FREXT-xx-08rev**: invoice compliant in ini mode only, to be fixed before the end of the transition;
  - **BR-FREXT-xx-08ini**: invoice compliant in rev mode only.
- Messages fixed: BR-FREXT-S-08 started with `[BR-FREXT-S-08ini]`, BR-FREXT-IC-08 carried "warning" and "Taux zéro", BR-FREXT-O-08ini started with `[BR-FREXT-o-08ini]`, and the warnings of several categories said "Exonéré de TVA".

### 5.4 VAT amount (BR-FREXT-S-09, BR-FREXT-IG-09, BR-FREXT-IP-09)

- The expected amount is rounded to the minor unit of the currency (`$minorCurrencyUnit`).
- The tolerance is one unit per aggregated amount, with a minimum of 1. In V1.4, BR-FREXT-S-09 counted only the rev-mode amounts: the tolerance could drop to 0.
- Categories L and M use the same rule. They replace BR-AF-09 and BR-AG-09, whose tolerance was ±1 currency unit: **the check is stricter**.

### 5.5 Line rules (BG-25)

- A single `$isDetail` variable, identical in the model and syntax patterns, and aligned with `$detailLines`.
- In V1.4, lines whose billing reference carries the invoice number without a subtype were excluded from the DETAIL rules; they are now treated as DETAIL.
- **UBL-FREXT-SR-48** used another predicate in V1.4 (`not(cac:BillingReference/.../cbc:ID)`): a line referencing a preceding invoice without a subtype could have no category. It must now have exactly one.
- **BR-FREXT-BR-22, 23, 24, 26**: new identifiers (§7.2); BR-FREXT-BR-26 message fixed (`[BR-26]` in V1.4).
- **BR-FREXT-CO-04**: an empty category code is rejected.
- **Line allowances and charges (BG-27, BG-28)**, aligned with CII:
  - anchored context, normalised indicator;
  - empty reasons rejected;
  - BR-CO-23 (duplicate of BR-42) is merged into BR-42, BR-CO-07 and BR-CO-08 (always true) are commented out;
  - BR-44 and BR-CO-24 are replaced by BR-FREXT-BR-44, which also mentions the non-VAT tax reason code (BT-193);
  - line identifier in the messages, decimals checked with `[1]` and `normalize-space`.

### 5.6 Invoicing periods (BR-29, BR-30, BR-CO-19, BR-FREXT-CO-20)

- Dates are compared only when both are valid (no FORG0001; the format is checked by the XSD).
- BR-CO-19 applies only to the document period (`/*/cac:InvoicePeriod`).
- **BR-FREXT-CO-20** replaces BR-CO-20: a line period may contain only the VAT point date code (EXT-FR-FE-180). An empty date or code is not enough.

### 5.7 Payment means (BR-49, BR-50, BR-61)

The three rules are grouped in one rule on `/*/cac:PaymentMeans` (payment means under an allowance or charge are excluded). The payment means code is normalised. The result is the same as V1.4 for BR-49 and BR-61. BR-50 checks each account provided.

### 5.8 Other rewritten rules

| Rule | Change |
|---|---|
| **BR-51** | Moves from **warning to fatal**. Card number (BT-87): at most the first 6 and the last 4 digits, with any masking characters in between (spaces and hyphens ignored). V1.4 rejected any value longer than 10 characters, even a correctly masked number |
| BR-CO-25 | Due date (BT-9) and payment terms (BT-20) read at document level only, empty values rejected, non-numeric amount ignored |
| BR-CO-26 | Empty identifiers rejected, SEPA scheme case-insensitive |
| BR-CO-09 | `$vatPrefixes` list, whole 2-character prefix compared. V1.4 accepted a 1-character or empty prefix |
| BR-CO-14 | Decimal comparison, non-numeric amounts ignored |
| BR-CO-03 | Simplified test, same result |
| BR-32, BR-37, BR-47, BR-55, BR-57 | Empty values rejected |
| BR-33, BR-DEC-01/02 | Document allowances aligned with CII and with line allowances: empty reason rejected, BR-CO-21 merged into BR-33 (message `[BR-33][BR-CO-21]`), BR-CO-05 commented out, decimals checked with `[1]` and `normalize-space` |
| BR-FREXT-BR-38, BR-DEC-05/06 | Document charges aligned with CII: empty reason rejected, BR-CO-06 commented out, decimals checked with `[1]` and `normalize-space` |
| BR-52, BR-17, BR-18 to 20, BR-56 | Absolute contexts; BR-56 uses `$hasTaxRepVATID` |
| BR-x-02 to 07 (S, Z, E, AE, K, G, L, M), BR-O-05 to 07 | Moved to `BR-FREXT-VAT-CATEGORIES`, on each line, allowance or charge: the error is reported per element (once per document in V1.4), with the line identifier |
| BR-x-09, BR-x-10 | On `cac:TaxSubtotal`; empty exemption reason rejected (BR-E-10, BR-AE-10, BR-IC-10, BR-G-10, BR-O-10) |
| BR-IC-11, BR-IC-12, BR-B-01, BR-B-02 | Rewritten with breakdown and document categories, same result |
| BR-FREXT-54-1, 54-2 | Anchored context, empty unit rejected, message prefix fixed (`[BR-54-1]` in V1.4) |

### 5.9 Sub-lines (BR-FREXT-SUBLINES pattern)

- Pattern attached to `EN16931-model-phase` (renamed; V1.4: `UBL-EXTENDED-CTC-FR`).
- Absolute context, `[1]` and `normalize-space`: no more XPTY0004 when a line carries several billing references.
- The subtype and the parent line are read in the **same** billing reference (the one carrying the invoice number and a subtype).
- **BR-FREXT-05** checks every subtype carried by a reference to the invoice number.
- **BR-FREXT-06** reports a parent line given in a reference without subtype.
- **BR-FREXT-08** is skipped when BT-131 is not numeric; **BR-FREXT-12** lists the GROUP child lines without BT-131.
- Parent and child lines are found with the `linesByID` and `childLinesByParent` keys.

### 5.10 Code lists

| Rule | Change |
|---|---|
| **BR-FREXT-CL-20** | BR-FREXT-CL-20, 20-TAX and 20-LISTID grouped in one rule. An empty `@listID` is treated as absent: the code is checked against UNCL 7161 |
| **BR-CL-08** | Moved to `EN16931-Codes`; completed by two warnings on concatenated notes (§6) |
| **BR-FREXT-CL-10** | SEPA accepted only for the seller or payee identifier (exact paths instead of `ancestor::`) |
| **BR-FREXT-CL-27** | The double leading space of the former list accepted an empty value: fixed |
| **BR-FREXT-27** | Replaces BR-FREXT-04. The item attribute code (EXT-FR-FE-159) is checked against the list given by `@listID`: FACTUR-X, 6313, 6063, 7143 or 7405 (without `@listID`: FACTUR-X or 6313) |
| BR-CL-01, BR-CL-06 | Anchored contexts; BR-CL-06 applies only to the document BT-8 |
| BR-CL-03 to 05, 11, 14 to 18, 21, 22 | Lists in global variables (§8) |
| BR-CL-13, BR-CL-16, BR-FREXT-CL-24 | Same lists, simplified test |
| BR-CL-19 | Normalised indicator |
| **BR-EXT-CL-07** | Replaces BR-CL-07 (CII alignment): positive anchored context (BT-18-1 in the header, BT-128-1 on lines, normalised `DocumentTypeCode` = 130), level and code in the message |

### 5.11 UBL syntax

| Rule | Change |
|---|---|
| UBL-FREXT-CR-490 | Identifier fixed (`CII-FREXT-CR-490` in V1.4) and message fixed (V1.4 quoted `CII-FREXT-SR-366`) |
| UBL-FREXT-CR-645 | Message prefix fixed (`[UBL-FREXT-CR-410]` in V1.4) |
| UBL-CR-412 | `../cn:CreditNote` replaced by `exists(self::cn:CreditNote)`, same result |
| UBL-SR-44, UBL-SR-47 | `distinct-values` on normalised values |
| UBL-SR-19, UBL-SR-21 | No longer reject a payee without a name (the `!=` comparison failed on a missing value); the name is still required by BR-17 |
| UBL-SR-30, UBL-SR-31 | Normalised indicator |
| UBL-SR-33, 43, 26 to 28, 22, 23, 06, 07 | Contexts anchored at document level |

---

## 6. New rules

| Rule | Severity | Purpose |
|---|---|---|
| **BR-FREXT-CO-20** | fatal | Line period: start date, end date or VAT point date code (EXT-FR-FE-180). Replaces BR-CO-20 |
| **BR-FREXT-CL-06** | fatal | Line VAT point date code (EXT-FR-FE-180): 3, 35 or 432 |
| **BR-FREXT-CL-08-1** | warning | All subject codes of a concatenated note are in UNCL 4451 |
| **BR-FREXT-CL-08-2** | warning | Each subject code of a concatenated note is followed by a text |
| **FREXT-UBL-SR-01** | fatal | Several price allowances or charges are allowed, but the gross price (BT-148, `cbc:BaseAmount`) must have the same value in each |
| **UBL-SR-FREXT-PARTYNAME-EXT-FR-FE-03, 43, 66, 89, 112** | fatal | Name required for the buyer agent, payer, sales agent, invoicee and invoicer |
| **BR-FREXT-27** | fatal | Item attribute codes by `@listID` (replaces BR-FREXT-04) |
| **BR-FREXT-CO-32** | warning | Line net amount (BT-131) = net price (BT-146) ÷ base quantity (BT-149, 1 by default) × invoiced quantity (BT-129) + line charges (BT-141) − line allowances (BT-136), DETAIL lines or lines without subtype. Tolerance of 2 minor currency units (2 for a currency without decimals, 0.02 otherwise). Aligned with CII |
| **BR-FREXT-CL-26** | fatal | Replaces BR-CL-26: Deliver to location identifier (BT-71) at document and line level, context anchored on `cac:Delivery` (the INCOTERMS location `cac:DeliveryTerms/cac:DeliveryLocation` is excluded), level given in the message. Aligned with CII |
| **BR-FREXT-BR-38** | fatal | Replaces BR-38 and BR-CO-22: document charge reason or reason code, including a non-VAT tax reason code (BT-177). Aligned with CII |
| **BR-FREXT-BR-44** | fatal | Replaces BR-44 and BR-CO-24: line charge reason or reason code, including a non-VAT tax reason code (BT-193), empty reason rejected. Aligned with CII |
| **BR-EXT-CL-07** | fatal | Replaces BR-CL-07: object identifier scheme (BT-18-1 / BT-128-1) in UNTDID 1153. Aligned with CII |

---

## 7. Disabled or removed rules, changed identifiers

### 7.1 Rules

| Rule | Status |
|---|---|
| **BR-AG-01** | **Removed** (commented out as BR-IP-01). It had remained active in V1.4 alongside BR-FREXT-AG-01, whereas BR-AF-01 was disabled |
| BR-AF-09, BR-AG-09 | Replaced by BR-FREXT-IG-09 and BR-FREXT-IP-09 (§5.4) |
| BR-CO-20 | Replaced by BR-FREXT-CO-20 |
| BR-FREXT-04 | Replaced by BR-FREXT-27 |
| BR-38, BR-CO-22 | Replaced by BR-FREXT-BR-38 |
| BR-44, BR-CO-24 | Replaced by BR-FREXT-BR-44 |
| BR-CO-23 | Merged into BR-42 |
| BR-CO-21 | Merged into BR-33 |
| BR-CO-05, BR-CO-06 | Disabled (always true) |
| BR-CO-07, BR-CO-08 | Disabled (always true) |
| BR-IG-10, BR-IP-10 (V1.4: BR-AF-10, BR-AG-10) | Disabled: an exemption reason is allowed for categories L and M, as in CII |
| BR-CL-07 | Replaced by BR-EXT-CL-07 |
| BR-CL-26 | Replaced by BR-FREXT-CL-26 |
| BR-FREXT-BR-27 (V1.4: BR-FREXT-27, commented out) | Still disabled: a negative net price is allowed |
| BR-x-01, BR-x-08, BR-S-09, BR-S-10, BR-Z-10, BR-O-02 to 04, BR-O-11 to 14, BR-CO-10 to 13, BR-CO-15, BR-CO-17, BR-22 to 24, BR-26 to 28, BR-CO-04, BR-54 | Still disabled, as in V1.4 |

### 7.2 Changed assert identifiers

| V1.4.0.04 | V1.5.0 |
|---|---|
| BR-FREXT-AF-01, BR-FREXT-AG-01 | BR-FREXT-IG-01, BR-FREXT-IP-01 |
| BR-AF-02 to 07 | BR-IG-02 to 07 |
| BR-AG-02 to 07 | BR-IP-02 to 07 |
| BR-FREXT-AF-08 (+ ini, rev) | BR-FREXT-IG-08 (+ ini, rev) |
| BR-FREXT-AG-08 (+ ini, rev) | BR-FREXT-IP-08 (+ ini, rev) |
| BR-AF-09, BR-AG-09 | BR-FREXT-IG-09, BR-FREXT-IP-09 |
| BR-AF-10, BR-AG-10 | Disabled (BR-IG-10, BR-IP-10 commented out), aligned with CII |
| BR-AG-01 | Removed (§7.1) |
| BR-FREXT-22, 23, 24, 26 | BR-FREXT-BR-22, 23, 24, 26 |
| BR-FREXT-04 | BR-FREXT-27 |
| CII-FREXT-CR-490 | UBL-FREXT-CR-490 |
| BR-CO-20 | BR-FREXT-CO-20 |
| BR-CL-26 | BR-FREXT-CL-26 |
| BR-44, BR-CO-24 | BR-FREXT-BR-44 |
| BR-CO-23 | Merged into BR-42 (message [BR-42][BR-CO-23]) |
| BR-CO-21 | Merged into BR-33 (message [BR-33][BR-CO-21]) |
| BR-CO-05, BR-CO-06 | Disabled (always true) |
| BR-38, BR-CO-22 | BR-FREXT-BR-38 |
| BR-CL-07 | BR-EXT-CL-07 |
| BR-CO-07, BR-CO-08 | Disabled (always true) |

> ℹ️ The meaning of the transition warnings changes. In V1.4, `-08ini` reported a failure of ini mode and `-08rev` a failure of rev mode, in addition to the fatal error. In V1.5, `-08rev` reports a breakdown compliant in ini mode only, `-08ini` a breakdown compliant in rev mode only, and no warning is raised when the fatal rule already fails.

---

## 8. Code lists – EN16931 V1.3.17

| List | Change |
|---|---|
| ISO 3166-1 (countries) | Unchanged (AN already absent, SS already present in V1.4). 1A (Kosovo) and XI (Northern Ireland) kept |
| VAT prefixes (BR-CO-09) | **EL** kept, although removed from BR-CO-09 in EN16931 V1.3.17 (Greek VAT numbers use EL) |
| ISO 4217 (currencies) | **STD** replaced by **STN** |
| ISO 6523 ICD | **0249, 0250, 0251** added (BR-CL-11, 21, BR-FREXT-CL-10, BR-FREXT-CL-26) |
| VATEX | **VATEX-ES** codes added (IVA, IGIC, IPSI) |
| CEF EAS (BR-CL-25) | **0219** and **0220** removed, **9960** added |
| Categories L and M | Identifiers aligned: BR-AF-xx (IGIC) becomes **BR-IG-xx** and BR-AG-xx (IPSI) becomes **BR-IP-xx** |

---

## 9. Impact for issuers

### 9.1 Possible new rejections

- **Phases**: phase-based validation now runs the UBL syntax and sub-line rules.
- **Totals**:
  - BT-112 must equal BT-109 when BT-110 is missing in the invoice currency (BR-FREXT-CO-15);
  - BT-6 equal to BT-5 is rejected (BR-53);
  - BT-110 and BT-111 decimals are checked (BR-DEC-13, 15).
- **VAT breakdown**: VAT amount of categories L and M checked to the currency unit (instead of ±1).
- **Lines**: a line with a reference to the invoice number but no subtype is treated as DETAIL (quantity, amount, price and category required); UBL-FREXT-SR-48 requires a category on lines referencing a preceding invoice.
- **Payment card**: BR-51 becomes fatal.
- **Prices**: single gross price across price allowances and charges (FREXT-UBL-SR-01).
- **Allowances and charges**: empty reason rejected (BR-33, BR-FREXT-BR-38, BR-42, BR-FREXT-BR-44); empty line period rejected (BR-FREXT-CO-20).
- **Delivery and invoiced objects**: line delivery location identifier checked (BR-FREXT-CL-26); object identifier scheme checked even when `DocumentTypeCode` contains spaces (BR-EXT-CL-07).
- **New warning**, no rejection: BR-FREXT-CO-32 (line net amount consistency).
- **Code lists**: charge reasons with an empty `@listID`, 1-character VAT prefixes, empty INCOTERMS, SEPA outside seller and payee, item attribute codes (`@listID` 6063, 7143, 7405 now checked).
- **Empty values rejected**: VAT category codes, exemption reasons, preceding invoice references, delivery country, BT-9 and BT-20 (BR-CO-25).
- **Required names** for the buyer agent, payer, sales agent, invoicee and invoicer.
- **Messages**: BR-FREXT-CO-xx and BR-FREXT-xx-08 messages are in English; tools that parse message text must be adapted.

### 9.2 Relaxations

- Masked card number (6 + 4 digits) accepted beyond 10 characters.
- Line period with only the VAT point date code.
- Exemption reason allowed for categories L and M (BR-IG-10 and BR-IP-10 disabled).
- Indicators `0` and `1` accepted; invalid indicator no longer causes a runtime error.
- `VAT` TaxScheme case-insensitive in business rules.
- VAT rates compared as decimal values.

### 9.3 Transition period

- **BR-FREXT-xx-08rev** warnings flag invoices that will no longer be accepted once only aggregation by exemption reason (EN16931 2026 target rule) applies.
- Issuers should already build a VAT breakdown by **category, rate, exemption code and text**.
- The "ini" rules and the `$allVatBreakdownKeys` variable will be removed in a later version.

---