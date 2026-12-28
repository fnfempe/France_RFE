# Release notes – Schematron EXTENDED-CTC-FR-CII V1.5.0 (BETA)

| | |
|---|---|
| **Version** | V1.5.0_BETA (`EXTENDED-CTC-FR-CII`), for testing and validation only |
| **Previous version** | V1.4.0.04 (based on EN16931 V1.3.16) |
| **EN16931 baseline** | Schematron EN16931 V1.3.17 (2026-10-09) |
| **Applicable from** | January 2027 (exact date to be confirmed) |
| **Syntax** | UN/CEFACT CII D22B |
| **Licence** | EUPL V1.2 (the V1.4 header wrongly said "EUPL 1.4.0") |
| **Maintainer** | FNFE-MPE |

---

## 1. Summary

V1.5.0 aligns EXTENDED-CTC-FR with EN16931 V1.3.17. It also restructures the Schematron to fix defects that kept some rules from running, and to make the calculations more reliable.

The main changes are:

- **Architecture**: dedicated patterns, complete phases, no rule shadowing.
- **XPath robustness**: `[1]`, `normalize-space`, `castable as xs:decimal`, absolute contexts.
- **Performance**: global variables and XSLT keys (`xsl:key`).
- **Rewritten rules**: document totals, VAT breakdown, lines, sub-lines and payment means.
- **New rules** for the elements opened by EXTENDED-CTC-FR: amounts including VAT, line notes, party names, etc.
- **Code lists** updated (EN16931 V1.3.17).
- **Identifiers**: BR-FXEXT-xx asserts become BR-FREXT-xx, and categories L and M move from AF / AG to IG / IP (§7.2).

> ⚠️ Some rules that never fired in V1.4 are now active. Invoices accepted by V1.4 may therefore be rejected by V1.5 (see §9), and identifier mapping tables must be updated (see §7.2).

---

## 2. Architecture

### 2.1 Patterns and phases

| Phase | V1.4.0.04 | V1.5.0 |
|---|---|---|
| `EN16931-model-phase` | `EN16931-CII-Model` | `EN16931-CII-Model`, `EN16931-CII-Model-VATBreakdown`, `BR-FREXT-VAT-CATEGORIES`, `BR-FREXT-SUBLINES` |
| `codelist_phase` | `EN16931-Codes` | `EN16931-Codes` |
| `syntax_phase` | `EN16931-CII-Syntax` | `EN16931-CII-Syntax`, `EN16931-CII-DataTypes` |

In V1.4, the sub-line pattern and the BR-FXEXT-04 pattern had no `id` and belonged to no phase. They therefore did not run when validating by phase. V1.4 had 5 patterns, V1.5 has 7 (§11.2).

### 2.2 Shadowing removed

In a Schematron pattern, only the first rule whose context matches is executed. Several rules were shadowed in V1.4 and never fired:

| Rules | Cause in V1.4 | Fix in V1.5 |
|---|---|---|
| BR-45, 46, 47, 48, BR-DEC-19, 20 | Shadowed by the VAT category rules (BR-FREXT-xx-08) | Dedicated pattern `EN16931-CII-Model-VATBreakdown` |
| BR-CO-03 | Shadowed by the category rules | Moved to `/rsm:CrossIndustryInvoice` |
| BR-CO-18 | Evaluated on every line | Moved to `/rsm:CrossIndustryInvoice`, reported once |
| BR-49 | Shadowed by the BR-50 / BR-61 rule for credit transfers | BR-49, 50 and 61 merged into a single rule |
| CII-DT-010, 011, 012 | Shadowed by `//ram:TypeCode` | Merged into the `//ram:TypeCode` rule (`parent::rsm:ExchangedDocument` condition) |
| BR-AF-09, BR-AG-09 | `true()` and shadowed | Replaced by BR-FREXT-IG-09 and BR-FREXT-IP-09 (see §6) |
| VAT category rules | Overlapping contexts | Pattern `BR-FREXT-VAT-CATEGORIES`: one rule per category and per node (breakdown, line, allowance, charge), with mutually exclusive predicates |

### 2.3 Abstract rule

The calculations shared by the VAT breakdown rules (taxable amount and tax amount) are grouped in the abstract rule `VATBreakdownAmounts`. Each category rule calls it with `<extends rule="VATBreakdownAmounts"/>`.

---

## 3. XPath robustness

| Technique | Purpose | Examples |
|---|---|---|
| `(element)[1]` | Avoid XPTY0004 when an element is repeated (cardinality is checked elsewhere) | BR-DEC-xx, BR-25, BR-64, BR-56, BR-CO-25 |
| `normalize-space()` | Ignore stray whitespace, reject empty values | Codes, identifiers, names, reasons |
| `castable as xs:decimal` | Ignore non-numeric values, which the XSD already reports | All amount calculations |
| `xs:decimal` sums | Avoid `xs:double` rounding differences | BR-FREXT-CO-xx, BR-FREXT-xx-08, BR-CO-14 |
| Absolute contexts `/rsm:CrossIndustryInvoice/...` | Replace `//`: precise and faster contexts | Most business rules |
| `ChargeIndicator` | Accept `true` / `false` and `1` / `0` (`xs:boolean`) | Allowances, charges, keys |
| `upper-case(TypeCode) = 'VAT'` | Case-insensitive business rules (CII-DT-037 remains case-sensitive) | Category rules, BR-32, BR-37, BR-FREXT-CO-04 |
| Values in messages | Faster diagnosis: line identifier (BT-126), expected and computed amounts, codes | Most asserts |

---

## 4. Global variables and XSLT keys

### 4.1 Global variables (schema-level `<let>`)

| Variable | Content |
|---|---|
| `$invoiceCurrency`, `$accCurrency` | Invoice currency (BT-5) and VAT accounting currency (BT-6) |
| `$zeroDecimalCurrencies`, `$minorCurrencyUnit` | Currencies without decimals and minor currency unit (1 or 0.01) |
| `$countryCodes`, `$vatPrefixes` | ISO 3166-1, with 1A and XI, plus the EL prefix |
| `$currencyCodes` | ISO 4217 |
| `$icd6523Codes`, `$icd6523CodesExtended` | ISO 6523 ICD, plus BY and SE |
| `$chargeReasonCodes7161`, `$taxTypeCodes5153` | Charge reason codes and non-VAT taxes |
| `$vatCategoryCodes`, `$vatexCodes` | UNCL 5305 and VATEX |
| `$attributeCodeFx`, `$attributeCode6313`, `$attributeCode6063`, `$attributeCode7143`, `$attributeCode7405` | Item attribute codes (EXT-FR-FE-159), by `@listID` |
| `$seller`, `$sellerTaxRepresentative`, `$buyer` | Parties |
| `$hasSellerVATOrTaxID`, `$hasSellerVATID`, `$hasTaxRepVATID`, `$hasBuyerVATID`, `$hasBuyerLegalID` | Presence of identifiers, computed once per document |
| `$documentVatTaxes`, `$documentVatCategories` | VAT data of the document: DETAIL lines, document-level allowances and charges, logistics charges |
| `$allVatBreakdownKeys` | **Temporary**, used by the "ini" rules |

Code lists are now compared by sequence equality (`= $list`) instead of `contains()` on a string.

### 4.2 XSLT keys

| Key | Usage |
|---|---|
| `childLinesByParent` | Sub-lines: child lines of a GROUP line (BR-FREXT-08, BR-FREXT-12) |
| `linesByID` | Sub-lines: existence of the parent line (BR-FREXT-11) |
| `lineByVatBreakdownKey`, `allowanceByVatBreakdownKey`, `chargeByVatBreakdownKey`, `logisticsByVatBreakdownKey` | VAT breakdown, indexed by the key "category\|rate\|exemption code\|exemption text" (BR-FREXT-xx-08) |

These keys avoid scanning the whole invoice again for each VAT breakdown or each line: the cost goes from quadratic to linear.

---

## 5. Rewritten rules

### 5.1 Document totals (BG-22)

The rule has been rewritten: anchored context, calculations grouped in variables, `xs:decimal` sums.

- **BR-FREXT-CO-10, 11, 12, 13, 15**: the tolerance is 0.01 × the number of amounts actually summed.
- **Logistics service charges (BT-X-272)** are included in BT-108 and BT-109.
- A missing amount no longer produces a duplicate error: it is reported only by BR-12 to BR-15.
- **BR-CO-16**: BT-113 and BT-114 count as 0 when absent.
- **BR-DEC-13 and 15**: numeric check of decimals in the invoice currency and the accounting currency.

### 5.2 Presence of VAT categories (BR-FREXT-x-01)

- The check now works **in both directions**: a category appears in the VAT breakdown (BG-23) **if and only if** it is used on a DETAIL line, a document-level allowance or charge, or a logistics service charge.
- Logistics service charges (BT-X-273) are taken into account. Line and gross price allowances are excluded.
- Renamed in line with EN16931 V1.3.17: **BR-FREXT-AF-01** (L, IGIC) becomes **BR-FREXT-IG-01**, and **BR-FREXT-AG-01** (M, IPSI) becomes **BR-FREXT-IP-01**.

### 5.3 Taxable amount per VAT breakdown (BR-FREXT-xx-08)

- Calculated through XSLT keys, logistics charges included, DETAIL lines only.
- The rule accepts two modes during the transition period:
  - **rev** (EN16931 2026, target): aggregation by category, rate, exemption reason code **and** text;
  - **ini** (EN16931 2017, **temporary**): aggregation by category and rate only.
- Two **temporary** warnings report the difference between the two modes:
  - **BR-FREXT-xx-08rev**: the invoice is compliant in ini mode only and must be fixed before the transition ends;
  - **BR-FREXT-xx-08ini**: the invoice is compliant in rev mode only.

### 5.4 VAT amount (BR-FREXT-S-09)

The expected amount is rounded to the minor unit of the invoice currency (`$minorCurrencyUnit`). The tolerance is one minor unit per aggregated amount, with a minimum of 1.

### 5.5 Line rules (BG-25)

- A single line rule, with the `$isDetail` variable (subtype DETAIL or absent).
- A line without `AssociatedDocumentLineDocument` is now checked.
- **BR-FREXT-BR-26**: only the net price **without TypeCode** counts as the item net price (BT-146).
- **Line allowances and charges (BG-27 and BG-28)**:
  - the context is now `SpecifiedTradeAllowanceCharge`;
  - empty reasons are rejected;
  - BR-CO-07 and BR-CO-08 (always true) and BR-CO-23 (duplicate of BR-42) are commented out; same treatment at document level for BR-CO-05, BR-CO-06 and BR-CO-21 (duplicate of BR-33).

### 5.6 Billing periods (BR-29, BR-30, BR-CO-19, BR-CO-20)

Dates are compared only when both are valid YYYYMMDD dates. Format errors are reported by CII-DT-097. Empty dates are no longer accepted.

### 5.7 Payment means (BR-49, BR-50, BR-61)

The three rules are merged into a single rule.

- **BR-61** now detects a credit transfer (codes 30 and 58) **without any payee account**. With the EN16931 context on `PayeePartyCreditorFinancialAccount`, this case never fired.
- **BR-50** is checked on each account provided, without XPTY0004 when there are several.

### 5.8 Other rewritten rules

| Rule | Change |
|---|---|
| BR-17, BR-CO-26, BR-18 to 20, BR-56 | Absolute contexts, empty values rejected, no more XPTY0004 with several VAT identifiers |
| BR-CO-14 | Decimal comparison, non-numeric amounts ignored |
| BR-CO-09 | `$vatPrefixes` list (EL prefix kept) |
| BR-FREXT-54-1, 54-2 | Empty values rejected, line identifier added to the message |
| BR-52, BR-65 | Absolute contexts, `[1]`, each ClassCode checked; BR-52 covers header and line additional documents |
| **BR-51** | Card number (BT-87, V1.4 referred to BT-97): at most the first 6 and last 4 digits, with any masking characters in between (spaces and hyphens ignored). V1.4 rejected any value longer than 10 characters, including a correctly masked number |
| BR-31 to 37 | Normalized indicator (`0` / `1` accepted) |
| BR-31 to 33, BR-DEC-01/02 | Document allowances: context anchored on `ram:SpecifiedTradeAllowanceCharge`, empty category code and empty reason rejected, BR-CO-21 merged into BR-33 (message `[BR-33][BR-CO-21]`), BR-CO-05 commented out |
| BR-36, BR-37, BR-FREXT-BR-38, BR-DEC-05/06 | Document charges: context anchored on `ram:SpecifiedTradeAllowanceCharge`, empty category code and empty reason rejected, BR-CO-06 commented out |

### 5.9 Sub-lines (pattern BR-FREXT-SUBLINES)

- The pattern now has an `id` and belongs to `EN16931-model-phase`.
- Absolute context, `[1]` and `normalize-space` (no more XPTY0004).
- BR-FREXT-08 (sum of child lines) applies whenever a GROUP line carries a BT-131, including when a child line has no BT-131 (counted as 0). That case is also reported by BR-FREXT-12 (GROUP child line) or BR-FREXT-BR-24 (DETAIL child line).
- BR-FREXT-12 lists the GROUP child lines without BT-131.
- Parent and child lines are found through the `linesByID` and `childLinesByParent` keys.

### 5.10 Code lists

| Rule | Change |
|---|---|
| **BR-EXT-CL-07** | Positive context on `AdditionalReferencedDocument[TypeCode = '130']/ReferenceTypeCode` (BT-18-1 and BT-128-1). The former test was always true: **the code list was never checked** |
| **BR-FREXT-CL-20** | BR-FREXT-CL-20, 20-TAX and 20-LISTID merged into one rule. It covers document, line and gross price charges. An empty `@listID` is treated as absent |
| **BR-FREXT-CL-26** | Replaces BR-CL-26 and extends it to line-level delivery: the line-level GlobalID was checked by no rule |
| **BR-FREXT-CL-24** | MIME types list compared as a sequence; `application/xml` and `text/xml` accepted |
| **BR-FREXT-27** | Replaces BR-FXEXT-04, which was a warning and is now **fatal**. The item attribute code (EXT-FR-FE-159) is checked against the list given by `@listID`: FACTUR-X, 6313, 6063, 7143 or 7405 |

### 5.11 Syntax and data types

| Rule | Change |
|---|---|
| CII-FREXT-DT-027 | Identifier fixed (`CII-FREXTDT-027` in V1.4) |
| CII-FREXT-DT-018 | Renamed (`CII-EXT-DT-018` in V1.4) |
| CII-DT-013, 014 | Moved to the DataTypes pattern |
| CII-SR-221 | Moved back to the line item context: the EN 1.3.17 context change made it ineffective |
| CII-SR-475, 476 | Dedicated rule, no shadowing |
| CII-SR-035 | Moved to `AssociatedDocumentLineDocument` |
| CII-SR-464 | Message: "should not be used" (warning) instead of "shall not" |
| CII-SR-472 | Message fixed (V1.4 used the text of another rule) |
| CII-FREXT-SR-069, 072, BR-FREXT-54-1, 54-2 | Message prefix aligned with the assert identifier |

---

## 6. New rules

| Rule | Severity | Purpose |
|---|---|---|
| **BR-FREXT-CO-32** | warning | Line net amount (BT-131) = net price ÷ base quantity × invoiced quantity + charges − allowances. Tolerance of 2 minor currency units, aligned with EN16931:2026 |
| **BR-FREXT-IG-09**, **BR-FREXT-IP-09** | fatal | VAT amount for categories L (IGIC) and M (IPSI). Replace BR-AF-09 and BR-AG-09, which were always true |
| **BR-O-09**, **BR-O-10** | fatal | Category O: VAT amount equal to zero and exemption reason mandatory |
| **BR-FREXT-27** | fatal | Item attribute codes by `@listID` |
| **CII-FREXT-SR-040** | fatal | Each line note contains exactly one non-empty Content (line notes are repeatable) |
| **CII-FREXT-SR-041** | warning | At most one SubjectCode per line note |
| **CII-FREXT-SR-119** | warning | Gross price allowances and charges: indicator and amount |
| **CII-FREXT-SR-130** | fatal | Gross price allowance or charge: at most one CategoryTradeTax, with TypeCode VAT and an amount including VAT |
| **CII-FREXT-SR-191** | fatal | Line allowance or charge: CategoryTradeTax with TypeCode VAT and an amount including VAT |
| **CII-FREXT-SR-445**, **446** | fatal | Gross and net price: at most one IncludedTradeTax, with TypeCode VAT and an amount including VAT |
| **CII-FREXT-SR-453** | warning | Several payment terms allowed (instalments), each with at most one Description |
| **CII-FREXT-SR-462** | fatal | Several BT-8 in the VAT breakdown only if each is used on the lines |
| **CII-FREXT-SR-462-W** | warning | Line BT-8 codes should match those of the VAT breakdown |
| **CII-SR-FREXT-PARTYNAME-EXT-FR-FE-03, 43, 66, 89, 112** | fatal | Name mandatory for the buyer agent, payer, sales agent, invoicee and invoicer |
| **CII-DT-105**, **CII-DT-106** | fatal | EN16931 V1.3.17: `@mimeCode` and `@filename` mandatory on an attachment |

---

## 7. Relaxed, disabled or removed rules, changed identifiers

### 7.1 Rules

| Rule | Status |
|---|---|
| CII-SR-036, 037, 038 | Disabled: ParentLineID and LineStatusReasonCode are used for sub-lines |
| CII-SR-039, 040, 041 | Already commented out in V1.4; replaced by CII-FREXT-SR-040 and 041 (repeatable line notes, SubjectCode allowed) |
| CII-SR-119, 130, 191, 445, 446 | Replaced: allowances and charges, VAT and amounts including VAT allowed on prices and allowances |
| CII-SR-452, 453 | Replaced by CII-FREXT-SR-453 (several payment terms) |
| CII-SR-462 | Replaced by CII-FREXT-SR-462 and 462-W (line-level BT-8, EXT-FR-FE-180) |
| CII-SR-471 | Removed, as in EN16931 (wrong rule) |
| CII-FREXT-SR-439 | Removed: CII-SR-441 already checks the cardinality |
| CII-DT-098 | Introduced by EN16931 V1.3.17, disabled: exemption reason text allowed on document-level allowances and charges |
| BR-CO-07, BR-CO-08 | Commented out (always true) |
| BR-CO-23 | Commented out (duplicate of BR-42) |
| BR-CO-21 | Commented out (duplicate of BR-33) |
| BR-CO-05, BR-CO-06 | Commented out (always true) |
| BR-O-11 to 14 | Not applicable in EXTENDED-CTC-FR, kept as comments with rewritten tests |
| BR-FREXT-BR-27 | Still disabled: a negative net price is allowed |

### 7.2 Changed assert identifiers

| V1.4.0.04 | V1.5.0 |
|---|---|
| BR-FXEXT-S-08, BR-FXEXT-S-08ini, BR-FXEXT-S-08rev (same for Z, E, AE, IC, G, O) | BR-FREXT-S-08, BR-FREXT-S-08ini, BR-FREXT-S-08rev (same for Z, E, AE, IC, G, O) |
| BR-FXEXT-S-09 | BR-FREXT-S-09 |
| BR-FXEXT-AF-08 (+ ini, rev) | BR-FREXT-IG-08 (+ ini, rev) |
| BR-FXEXT-AG-08 (+ ini, rev) | BR-FREXT-IP-08 (+ ini, rev) |
| BR-FREXT-AF-01, BR-FREXT-AG-01 | BR-FREXT-IG-01, BR-FREXT-IP-01 |
| BR-AF-02 to 07 | BR-IG-02 to 07 |
| BR-AG-02 to 07 | BR-IP-02 to 07 |
| BR-AF-09, BR-AG-09 (always true) | BR-FREXT-IG-09, BR-FREXT-IP-09 |
| BR-FXEXT-04 (assert without `id` attribute) | BR-FREXT-27 |
| BR-CL-26 | BR-FREXT-CL-26 |
| CII-EXT-DT-018 | CII-FREXT-DT-018 |
| CII-FREXTDT-027 | CII-FREXT-DT-027 |
| BR-CO-23 | Included in the BR-42 message (`[BR-42][BR-CO-23]`) |
| BR-CO-21 | Included in the BR-33 message (`[BR-33][BR-CO-21]`) |
| CII-SR-452, CII-SR-453 | CII-FREXT-SR-453 |
| CII-SR-462 | CII-FREXT-SR-462, CII-FREXT-SR-462-W |
| CII-SR-119, 130, 191, 445, 446 | CII-FREXT-SR-119, 130, 191, 445, 446 |

> ℹ️ The meaning of the transition warnings changes. In V1.4, `-08ini` reported a failure of the ini mode and `-08rev` a failure of the rev mode, in addition to the fatal error. In V1.5, `-08rev` reports a breakdown compliant in ini mode only, `-08ini` a breakdown compliant in rev mode only, and no warning is raised when the fatal rule already fails.

---

## 8. Code lists – EN16931 V1.3.17

| List | Change |
|---|---|
| ISO 3166-1 (countries) | **AN** removed, **SS** added. 1A (Kosovo) and XI (Northern Ireland) kept |
| VAT prefixes (BR-CO-09) | **EL** kept, although removed from BR-CO-09 in EN16931 V1.3.17 (Greek VAT identifiers use EL) |
| ISO 4217 (currencies) | **STD** replaced by **STN** |
| ISO 6523 ICD | **0249, 0250, 0251** added |
| VATEX | **VATEX-ES** codes added (IVA, IGIC, IPSI) |
| CEF EAS (BR-CL-25) | **0219** and **0220** removed, **9960** added |
| Categories L and M | Identifiers aligned: BR-AF-xx (IGIC) becomes **BR-IG-xx** and BR-AG-xx (IPSI) becomes **BR-IP-xx** |

> ℹ️ EN16931 V1.3.17 swaps the identifiers: it uses BR-IP-xx for L (IGIC) and BR-IG-xx for M (IPSI). EXTENDED-CTC-FR uses the correct numbering (IG for IGIC, IP for IPSI). The commented-out EN rules keep the V1.3.17 identifiers for transparency. An issue will be raised with EN16931.

---

## 9. Impact for issuers

### 9.1 New possible rejections

These checks did not fire in V1.4, or did not exist:

- **VAT breakdown**:
  - BR-45 to 48 and BR-DEC-19/20 now apply to every category;
  - BR-FREXT-x-01 is checked in both directions: a category present in the breakdown but not used is rejected;
  - BR-O-09 and BR-O-10 apply to category O;
  - the VAT amount of categories L and M is checked (BR-FREXT-IG-09 and IP-09).
- **Logistics service charges**: they are included in the totals (BT-108, BT-109) and in the VAT breakdown.
- **Credit transfers**: a credit transfer without a payee account is rejected (BR-61).
- **Document allowances and charges**: empty category code (BR-32, BR-37) and empty reason (BR-33, BR-FREXT-BR-38) rejected.
- **Code lists**:
  - object identifier schemes (BR-EXT-CL-07) are checked;
  - item attribute codes (BR-FREXT-27) are now a fatal error.
- **Empty values rejected**: names, reasons, period dates, identifiers, line notes (CII-FREXT-SR-040).
- **Mandatory names** for the buyer agent, payer, sales agent, invoicee and invoicer.
- **Attachments**: `@mimeCode` and `@filename` mandatory (CII-DT-105 and 106).
- **Net price**: BR-FREXT-BR-26 requires a net price **without TypeCode**.

### 9.2 Relaxations

- Gross price allowances and charges, with VAT and amount including VAT.
- Amounts including VAT (IncludedTradeTax) on gross and net prices.
- CategoryTradeTax (amount including VAT) on line allowances and charges.
- Several payment terms (instalments).
- BT-8 (DueDateTypeCode) at line level.
- Repeatable line notes, with SubjectCode.
- Indicators `0` and `1` accepted.
- `VAT` TypeCode case-insensitive in business rules.

### 9.3 Transition period

- The **BR-FREXT-xx-08rev** warnings flag invoices that will no longer be accepted once only aggregation by exemption reason (EN16931 2026 target rule) applies.
- Issuers should now build the VAT breakdown by **category, rate, exemption reason code and text**.
- The "ini" rules and the `$allVatBreakdownKeys` variable will be removed in a later version.

---
