# Release notes – BR-FR-CDV CDAR Schematron V1.5.0 (BETA)

| | |
|---|---|
| **Version** | V1.5.0_BETA (`BR-FR-CDV-Schematron-CDAR`), OPT version, for testing and validation only |
| **Previous version** | V1.4.0.04 (fix04 of 4 September 2026) |
| **Scope** | Invoice life cycle status message (CDV) in UN/CEFACT CrossDomainAcknowledgementAndResponse (CDAR) format |
| **Application** | January 2027 (exact dates to be confirmed) |
| **Licence** | EUPL V1.2 (the V1.4 header wrongly stated "EUPL version 1.4.0") |
| **Maintainer** | FNFE-MPE |

---

## 1. Summary

V1.5.0 fixes the many V1.4 rules that never fired, completes the format checks (dates, timestamps, amounts, identifiers) and adds checks for status 212 "Paid" and for the MONO CDV. It is restructured into 3 patterns, which roughly halves validation time.

Main changes:

- **Inoperative rules fixed**: 8 V1.4 presence checks could never fail (§4).
- **Format checks**: timestamps in format 204 (YYYYMMDDhhmmss) and dates in format 102 (YYYYMMDD) checked against real calendar dates; length and characters of the invoice number.
- **Status 212 "Paid"**: rule BR-FR-CDV-14 is replaced by BR-FR-CDV-19 (presence of the MEN block) and BR-FR-CDV-20 (full content of the MEN block).
- **Status reasons**: BR-FR-CDV-15 and BR-FR-CDV-CL-09 take into account the own status of each status detail (MDT-115).
- **MONO CDV**: a single referenced invoice and indicator MDT-74 set to `false` (BR-FR-CDV-21).
- **Architecture**: global variables, absolute contexts, 3 patterns instead of 28.
- **Messages**: rewritten, with the faulty value and the invoice concerned, and a prefix aligned with the assert identifier.

> ⚠️ Several rules that never fired in V1.4 are now active, and several tests are stricter. CDVs accepted in V1.4 may therefore be rejected in V1.5 (§9). Pattern identifiers and some assert identifiers change (§7).

---

## 2. Architecture

### 2.1 Size

| | V1.4.0.04 | V1.5.0 |
|---|---|---|
| Patterns | 28 | 3 |
| Rules | 30 | 16 |
| Asserts | 43 (40 fatal, 3 warning) | 56 (49 fatal, 7 warning) |
| Global variables | 0 | 35 |
| `xsl:function` functions | 18 (14 unused) | 7 (4 unused) |

### 2.2 Grouping into 3 patterns

Each pattern is a full pass over the document, and within a pattern only one rule fires per node. All rules on the same node are therefore merged into a single rule, and patterns are grouped by document level:

| V1.5 pattern | Content |
|---|---|
| `BR-FR-CDV-ENTETE` | Root (CDV-01/02, CDV-21, CL-01), exchanged document (CDV-03 to 07, CL-02, CL-03), recipients (CDV-08, CL-04) |
| `BR-FR-CDV-REPONSE` | Acknowledgement document (CDV-09/18), referenced invoice (CDV-10 to 13, 15, 16, 17, 19, CL-05, CL-09) and its codes (BR-FR-04, CL-06, CL-07, CL-08) |
| `BR-FR-CDV-STATUTS` | Status details (CDV-15, 16, 19, CL-06, CL-09, CL-10) and reported data (CDV-20, CL-11, BR-FR-DEC-01) |

- A condition that was in a rule context (for example `[$isSentToPPF]`) is moved into each of its asserts as `not(condition) or (test)`.
- Two local variables are renamed to avoid duplicate names within a rule: `$status15` (BR-FR-CDV-15) and `$statusMDT88` (BR-FR-CDV-CL-05).
- The file contains a rule mapping table as a comment: for each rule, its position in the OPT version, its asserts and the conditions moved into the tests.
- A tool that filters SVRL results by pattern identifier must be adapted; assert identifiers do not depend on the grouping.

### 2.3 Global variables

| Variable | Content |
|---|---|
| `$contextParameterMDT2`, `$businessProcessCodes`, `$maxPPFBusinessProcessLength` | Business process (MDT-2), allowed values, maximum length for the PPF (3) |
| `$contextParameterMDT3`, `$isSentToPPF`, `$isNotSentToPPF` | CDV profile (MDT-3): `einvoicingF2` (PPF) or `invoice` (exchanges between platforms) |
| `$isRecipientPPF` | Single recipient = PPF: role DFH, identifier 0000 in scheme 0238 |
| `$ackTypeCode` | CDV type (MDT-77): 23 (processing) or 305 (transmission) |
| `$isB2G` | B2G invoice: sender 9999 in scheme 0238 |
| `$documentTypeCodes`, `$roleCodesEM`, `$roleCodesDEST` | Invoice types (MDT-91), sender and recipient roles |
| `$cdarTransmissionStatusCodes`, `$cdarTreatmentStatusCodes` | MDT-88 statuses per phase |
| `$cdvStatusCode`, `$reasonRequiredStatusCodes` | Invoice statuses (MDT-105, MDT-115), statuses requiring a reason |
| `$statusReasonCodes`, `$reasonStatus…`, `$reasonsByStatus` | Status reasons (MDT-113), reasons allowed per status ("status#reason" pairs) |
| `$requestedActionCodes`, `$MDT207Codes` | Action codes (MDT-121), reported data reason codes (MDT-207) |
| `$vatRates`, `$vatRatePattern`, `$currencyCodes` | VAT rates, rate format, ISO 4217 currencies (MDG-43) |
| `$maxObjectIDLength`, `$maxInvIDLength`, `$invoiceIDPattern` | Length (100 for status 501, 35 otherwise) and characters of the invoice number (MDT-87) |

Code lists are compared by sequence equality (`= $list`), instead of `tokenize()` or chains of `or`.

### 2.4 Functions

- **Removed**, as unused in CDAR: `is-valid-id-format`, `is-valid-document-type-code`, `is-valid-billing-mode`, `check-siret-siren-coherence`, `is-valid-bar-treatment`, `is-valid-eas-code`, `is-valid-vat-category-code`, `is-valid-vat-rate`, `is-valid-attachment-code`, `is-valid-schemeid-format`; and, replaced by variables, `is-valid-invoice-status-code`, `is-valid-status-reason-code`, `is-valid-invoice-action-code`.
- **`custom:is-valid-date-format`** rewritten: real date checked with `castable as xs:date`, spaces tolerated, optional parameter.
- **`custom:is-valid-datetime-format`** added: timestamp in format 204, hour 24 rejected, real date.
- **Decimal functions**: `\d` replaced by `[0-9]` (in XPath, `\d` also matches non-Latin digits).

---

## 3. XPath robustness

| Technique | Purpose |
|---|---|
| Absolute contexts `/rsm:CrossDomainAcknowledgementAndResponse/...` | Precise and faster context; several relative V1.4 contexts did not target the right node |
| `normalize-space()` | Stray spaces ignored, empty values rejected |
| `(element)[1]` | No more XPTY0004 error when an element is repeated |
| Sequence comparisons | `$code = $list` instead of chains of `or` |
| Values in messages | Received value, invoice (MDT-87), recipient or status detail number |

---

## 4. V1.4 rules that never fired

| Rule | V1.4 defect | V1.5 fix |
|---|---|---|
| **BR-FR-CDV-01** (MDG-3) | Context on the element to check and test `.`: the rule only ran when the element was present, and then always succeeded | Root context, non-empty MDT-3 required |
| **BR-FR-CDV-04** (MDG-4) | Same defect (context `IssueDateTime`, test `.`) | Context `ExchangedDocument`; presence and format 204 |
| **BR-FR-CDV-05** (MDG-9) | Same defect (context `SenderTradeParty`) | Context `ExchangedDocument` |
| **BR-FR-CDV-06** (MDT-21) | Same defect (context `RoleCode`) | Non-empty role required when the sender is present |
| **BR-FR-CDV-10** (MDT-87) | Same defect (context `IssuerAssignedID`) | Context on the referenced invoice; presence, length, characters |
| **BR-FR-CDV-07_MDT-38_no** | Second rule with the same context in the pattern: shadowed by the first one; its test (`count(...) ge 0`) was always true anyway | Single rule; MDT-38 forbidden in 305 outside the PPF |
| **BR-FR-CDV-07_MDT-38_yes** | Context `IssuerTradeParty`: a missing status creator was not detected | Context `ExchangedDocument` |
| **BR-FR-CDV-09** (MDT-77) | Context `TypeCode`: a missing type was not detected | Context `AcknowledgementDocument` |
| **BR-FR-CDV-13** (MDT-129) | Context `IssuerTradeParty`: a missing seller was not detected | Context on the referenced invoice |

---

## 5. Rewritten rules

| Rule | Change |
|---|---|
| **BR-FR-04** (MDT-91) | Anchored context, normalised value, accepted values listed in the message |
| **BR-FR-CDV-01 / 02** (MDT-3) | Merged into one root rule, no double error when MDT-3 is missing. BR-FR-CDV-02 is split: allowed value (`_MDT-3`) and consistency with the PPF (`_MDT-59`, new identifier). **Recipients** are counted (V1.4 counted their GlobalIDs), and role DFH and identifier 0000/0238 must be on the **same** recipient |
| **BR-FR-CDV-03** (MDT-4) | Non-empty identifier required (an empty element was accepted) |
| **BR-FR-CDV-04** (MDG-4) | Presence, then format 204 and real date and time (`_MDG-4_format`, new) |
| **BR-FR-CDV-05 / 06** | Merged, no double error when the sender is missing |
| **BR-FR-CDV-07** (MDT-38) | Required in 23 **and in 305 sent to the PPF**; forbidden in 305 outside the PPF (no GlobalID, even empty) |
| **BR-FR-CDV-08** (MDT-73) | Normalised role, empty address rejected, recipient identified in the message |
| **BR-FR-CDV-09 / 18** | CDV type (MDT-77) and status creation timestamp (MDT-78, new) in the same rule |
| **BR-FR-CDV-10** (MDT-87) | Presence; maximum length 35 (100 for status 501, where the object may not be an invoice); allowed characters (letters, digits, + _ / -) as a **warning**, except for status 501 |
| **BR-FR-CDV-11** (MDG-35) | Status read on the current invoice (V1.4 tested the status of all invoices); non-empty date; format 102 and real date (`_MDT-100_format`, new), also checked in 501 when the date is provided |
| **BR-FR-CDV-12** (MDT-105) | Non-empty status required |
| **BR-FR-CDV-13** (MDT-129) | Empty identifiers ignored; the SIREN warning (scheme 0002) is no longer raised in addition to the error when no identifier is provided |
| **BR-FR-CDV-15** (MDT-113) | The reason for the main status (MDT-105) must be in a status detail **without its own status** (V1.4 accepted a reason from any detail, including a history entry). A status detail carrying its own status (MDT-115) that requires a reason must contain that reason (`_MDT-115`, new). Labels fixed: 206 = Partially approved, 208 = Suspended (swapped in the V1.4 message) |
| **BR-FR-CDV-16** (MDT-124-2) | Non-empty number; integer from 1 to 999 (`_format`, warning); unique per invoice (`_unique`, warning) |
| **BR-FR-CDV-CL-01** (MDT-2) | Root context: MDT-2 checked even when `ExchangedDocumentContext` is missing; recipients counted |
| **BR-FR-CDV-CL-02 / CL-03** | Normalised roles, lists in variables, check limited to types 23 and 305 |
| **BR-FR-CDV-CL-04 / CL-07 / CL-08** | Normalised values, recipient or invoice identified in the message |
| **BR-FR-CDV-CL-05** (MDT-88) | Check limited to types 23 and 305. In V1.4, a missing MDT-77 type applied both lists at once |
| **BR-FR-CDV-CL-06** (MDT-105, MDT-115) | Still a warning (bilateral codes possible); full list in the message (V1.4 displayed "200, 201, ..., 228") |
| **BR-FR-CDV-CL-09** (MDT-113) | Rewritten (see below) |
| **BR-FR-CDV-CL-10 / CL-11** | Normalised values; CL-11 reports as a warning an MDG-43 group without an MDT-207 code (`_MDG-43_MDT-207`, new) |

### BR-FR-CDV-CL-09: status reasons

- **V1.4**: one rule on each reason, with 10 asserts (general list, then one assert per status 200, 206, 207, 208, 210, 210 B2G, 213, 221, 501). One error was raised for each faulty reason.
- **V1.5**:
  - `BR-FR-CDV-CL-09_MDT-113`: unknown reasons, reported once per invoice, with their list;
  - `BR-FR-CDV-CL-09_MDT-105`: reasons of status details without their own status, checked against the main status;
  - `BR-FR-CDV-CL-09_MDT-115`: reasons of a status detail carrying its own status, checked against that status.
- Reasons allowed per status are defined once (`$reasonStatus…`), and the choice between the standard 210 list and the B2G 210 list is made by `$isB2G`.
- A status without a reason list (for example 212) is not checked per status, as in V1.4.
- An empty reason is no longer reported by CL-09; a missing reason is still detected by BR-FR-CDV-15 for the statuses that require one.

---

## 6. New rules

| Rule | Severity | Purpose |
|---|---|---|
| **BR-FR-CDV-17** (MDT-91) | fatal | Invoice type required for a CDV sent to the PPF, except status 501 |
| **BR-FR-CDV-18** (MDT-78) | fatal | Status creation timestamp required, in format 204, real date and time |
| **BR-FR-CDV-19** | fatal | Status 212 (Paid): an MDG-43 group with code MEN is required, in a status detail without its own status (main status) or in the status detail carrying status 212 (`_MDT-115`) |
| **BR-FR-CDV-20** | fatal | Content of every MEN group: amount paid including VAT (MDT-215), ISO 4217 currency (MDT-216), payment date in format 102 (MDT-219), allowed VAT rate (MDT-224) |
| **BR-FR-CDV-21** | fatal | MONO CDV: indicator MDT-74 set to `false`, a single acknowledgement document, a single referenced invoice |
| **BR-FR-DEC-01** (MDT-215) | fatal | Format of reported data amounts: at most 19 characters, 2 decimals |
| New asserts in existing rules | | CDV-02_MDT-59, CDV-04_MDG-4_format, CDV-10_MDT-87_length, CDV-10_MDT-87_characters (warning), CDV-11_MDT-100_format, CDV-15_MDT-115, CDV-16_MDT-124-2_format (warning), CDV-16_MDT-124-2_unique (warning), CL-11_MDG-43_MDT-207 (warning) |

---

## 7. Removed rules and changed identifiers

### 7.1 Removed rules

| V1.4 rule | Replacement |
|---|---|
| **BR-FR-CDV-14_MDT-207** (status 212) | BR-FR-CDV-19 and BR-FR-CDV-20. V1.4 only required the amount and the rate in MEN blocks, without any format, currency or date check |
| BR-FR-CDV-CL-09_MDT-113_200, _206, _207, _208, _210, _210B2G, _213, _221, _501 | BR-FR-CDV-CL-09_MDT-105 and BR-FR-CDV-CL-09_MDT-115 |

### 7.2 Identifiers

- **Patterns**: the 28 V1.4 identifiers (BR-FR-04, BR-FR-CDV-01 to 16, BR-FR-CDV-CL-01 to 11) are replaced by `BR-FR-CDV-ENTETE`, `BR-FR-CDV-REPONSE` and `BR-FR-CDV-STATUTS`.
- **Asserts**: apart from the removals and additions above, V1.4 identifiers are kept.
- **Message prefix**: it now matches the assert identifier (`[BR-FR-CDV-01_MDG-3]` instead of `[BR-FR-CDV-01/MDG-3]`). Tools that parse message text must be adapted.

---

## 8. Code lists

| List | Change |
|---|---|
| Invoice types (MDT-91), roles (MDT-21, MDT-40, MDT-59, MDT-158), MDT-88 statuses, invoice statuses (MDT-105, MDT-115), action codes (MDT-121), MDT-207 codes | Unchanged, moved to global variables |
| Status reasons (MDT-113) | General list unchanged |
| Reasons allowed for **210 B2G** | **CONTACT_ACHTR** now accepted: it was in the V1.4 message but not in its test |
| Reasons allowed for **207 (Dispute)** | **DEST_INC** is no longer accepted (it was in the V1.4 list): see §10 |
| Currencies (MDT-216) | New ISO 4217 list (STN instead of STD) |
| VAT rates (MDT-224) | 0, 0.9, 1.05, 1.75, 2.1, 5.5, 7, 8.5, 9.2, 9.6, 10, 13, 19.6, 20, 20.6; compared as decimal values (20, 20.0 and 20.00 are equal) |

---

## 9. Impact for issuers

### 9.1 New possible rejections

- **Presence**: profile MDT-3, issue date MDG-4, sender block MDG-9 and its role, invoice number MDT-87, CDV type MDT-77, seller MDT-129 (missing block) are now actually checked.
- **Empty values rejected**: MDT-3, MDT-4, MDT-21, MDT-38, MDT-73, MDT-87, MDT-100, MDT-105, MDT-124-2.
- **Formats**: timestamps MDG-4 and MDT-78 in format 204; invoice date MDT-100 in format 102; invoice number of at most 35 characters (100 in 501); MDT-215 amounts.
- **Status creator (MDT-38)**: required in 305 sent to the PPF, forbidden in 305 outside the PPF.
- **einvoicingF2 profile**: the single recipient must carry both role DFH and identifier 0000/0238.
- **Status 212**: complete MEN block (amount, currency, date, rate).
- **Reasons**: the reason for the main status must be in a detail without its own status; a status detail carrying a status that requires a reason must contain that reason; DEST_INC rejected in 207.
- **Invoice type (MDT-91)** required for a CDV sent to the PPF, except 501.
- **MONO CDV**: a single invoice and MDT-74 set to `false`.

### 9.2 Relaxations

- CONTACT_ACHTR accepted in 210 B2G.
- Status 501: invoice number length raised to 100 characters, free characters.
- Values surrounded by spaces accepted (normalisation).
- No more double errors (missing MDT-3, missing sender, seller without identifier, missing MDT-77 type for CL-05).

### 9.3 New warnings

- Characters not allowed in the invoice number (BR-FR-CDV-10_MDT-87_characters).
- Sequence number outside 1 to 999, or duplicated within an invoice (BR-FR-CDV-16).
- MDG-43 group without an MDT-207 code (BR-FR-CDV-CL-11_MDG-43_MDT-207).

---