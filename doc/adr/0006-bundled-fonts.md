# 0006. Oswald and Manrope bundled

**Status:** Accepted · 2026-12-22

## Decision

The package bundles Oswald (display) and Manrope (text) as variable fonts
under `assets/fonts/`, with their OFL 1.1 licenses next to them. Both cover
Latin and Cyrillic. Text styles reference them with
`package: 'neobrutalism'`. Apps can replace the families through
`NeoTypography`.

## Consequences

About 340 KB added to apps that use the package. Text renders the same on
every platform with no network or setup.
