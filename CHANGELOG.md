# Changelog

## 1.0.0 (2026-12-01)

First stable release of `wsystem/einvoice` on Packagist. Install with `composer require wsystem/einvoice:^1.0`.

### Validator

- The severity levels of the official KoSIT XRechnung scenarios (`customLevel` in `scenarios.xml`, config 3.0.2) are now applied for standard XRechnung and XRechnung CVD, as KoSIT does, not only for XRechnung Extension (same tables as the W System engine 0.3.157.1). The official CVD samples (BR-CL-13) and unit codes outside the BR-CL-23 list in standard XRechnung are now accepted with a warning.
- **Customer-visible, stricter (matches KoSIT):** in standard XRechnung, CII-SR-452, CII-SR-453, CII-SR-454, CII-SR-465, CII-SR-466 and (UBL invoices) UBL-CR-646 now count as errors, so files that break them now fail. Example: Mustang's `XRECHNUNG_Einfach_fx.pdf` (two BT-41 elements, CII-SR-465), which the KoSIT validator rejects too.
- Fix hint for CII-SR-465 (seller contact) and CII-SR-466 (buyer contact): in XRechnung, use either a person name or a department in the contact, not both.
- Shared corpus synced from the W System validator (4 new fixtures; `XRECHNUNG_Einfach_fx.pdf` moved to `invalid/`), golden results regenerated from the W System engine.

## 0.9.0-beta.2

### Security

- beta.1 could use excessive memory on crafted compressed PDF streams; beta.2 caps decompression at 75 MB per PDF. All beta.1 users should upgrade.

## 0.9.0-beta.1

First public beta of `wsystem/einvoice`.

### Validator

- Offline `validate()` for UBL, CII and ZUGFeRD / Factur-X / XRechnung PDF/A-3: XML Schema plus EN 16931 and XRechnung 3.0.2 business rules.
- Default engine is `php-core` (`conformance: "pre-check"`, `checked.EN16931: "core-subset"`): a pure-PHP pre-check over the bundled official rule files, not the official engine.
- Optional SaxonC-HE extension (`ext-saxonc`) is auto-detected and reported as `engine: "saxonc"`, `conformance: "official"`.
- Optional `HttpValidator` (`engine: "remote"`) sends the file to the W System validator or API. Opt-in only; the invoice leaves the machine.
- `Parser::parse()` for UBL, CII and hybrid PDFs. `wsystem-einvoice rules:update` checks the published manifest and verifies SHA-256 before unpacking a newer official pack.

### Generator

- UBL 2.1 (EN 16931, XRechnung 3.0, Peppol BIS 3 structure) and UN/CEFACT CII D16B, byte-identical to the W System API (439 parity fixtures plus fuzzed invoices).
- ZUGFeRD 2.3 / Factur-X 1.07 (EN 16931 and XRECHNUNG profiles) as PDF/A-3b, built on setasign/fpdf (MIT). Credit notes and allowances/charges are in the XML and on the visual invoice.
- `EInvoice`, `Builder` and `Generator::create()` auto-use the validator when present; a PDF is only built when the XML is valid. Results include `engine` and `conformance`.

### CLI and packaging

- `vendor/bin/wsystem-einvoice` supports `create`, `validate`, `parse`, `rules:update`, `--version`, `--help`, `--format` and `--json`. Validate output uses the same engine and conformance labels as the PHP API.
- Composer `suggest` names `ext-saxonc`. `composer.lock` is committed and resolved for PHP 8.1 (PHPUnit 10.5) so the 8.1–8.4 CI matrix can install it. `tests/` (and the large fixtures), `.github/` and `phpunit.xml.dist` are `export-ignore`.
- README and the Packagist description state that the default install is a php-core pre-check; official EN 16931 / XRechnung rules need SaxonC or the W System validator/API. Peppol BIS 3 rules are not included.

CI checks generated files with the official KoSIT validator, veraPDF (PDF/A-3b) and Mustang.
