#!/bin/sh
# Install the package from this checkout into a fresh Composer project (like a Packagist install) and create every
# format through the CLI and the PHP API, using the README paths. Used by the CI jobs "no-gd" (stock php:8.4-cli,
# no ext-gd, so Composer resolves setasign/fpdf 1.8.2) and "prefer-lowest".
# Usage: tools/ci/install-smoke.sh [repo-dir] [version]
set -eu
repo=$(cd "${1:-.}" && pwd)
version=${2:-$(php -r 'require $argv[1]; echo WSystem\EInvoice\Version::VERSION;' "$repo/src/Version.php")}
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
cd "$dir"
cat > composer.json <<JSON
{"repositories": [{"type": "path", "url": "$repo", "options": {"symlink": false, "versions": {"wsystem/einvoice": "$version"}}}],
 "minimum-stability": "stable"}
JSON
composer require "wsystem/einvoice:^1.0" --no-interaction --no-progress
if php -m | grep -qi '^gd$'; then echo "ext-gd: loaded"; else echo "ext-gd: not loaded"; fi
composer show setasign/fpdf | grep '^versions'
ex=vendor/wsystem/einvoice/examples/invoice.json
vendor/bin/wsystem-einvoice --version
vendor/bin/wsystem-einvoice create "$ex" invoice.xml
vendor/bin/wsystem-einvoice validate invoice.xml
for f in zugferd factur-x zugferd-xrechnung; do
  vendor/bin/wsystem-einvoice create --format "$f" "$ex" "$f.pdf"
  vendor/bin/wsystem-einvoice validate "$f.pdf"
  vendor/bin/wsystem-einvoice parse "$f.pdf" > /dev/null
done
php -r '
require "vendor/autoload.php";
$in = json_decode(file_get_contents($argv[1]), true);
$in["format"] = "zugferd";
$r = (new WSystem\EInvoice\EInvoice())->create($in);
if (strncmp($r["pdf"] ?? "", "%PDF-", 5) !== 0) { fwrite(STDERR, "EInvoice::create() gave no PDF\n"); exit(1); }
echo "EInvoice::create() zugferd: ", strlen($r["pdf"]), " bytes\n";
' "$ex"
echo "install smoke ok: wsystem/einvoice $version"
