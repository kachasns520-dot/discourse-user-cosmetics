# Changelog

All notable changes to `discourse-user-cosmetics` are documented here.

Release notes for 2.0.1.

## [2.0.1] - 2026-12-26

### Fixed

- Isolated entitlement provider failures, refreshed showcase caches with user cache versions, and replaced hardcoded light/dark colors with native theme variables.
- Removed Turkish locales and completed Simplified Chinese localization for default cosmetics.

## [2.0.0] - 2026-12-23

### Added

- Public Integration API for ownership, batched entitlements, grants, and cosmetic selection operations.
- Atomic four-slot cosmetic selection contract for Store/live-preview consumers.
- Saved cosmetic loadouts with create, rename, delete, list, and atomic apply operations.
- Native profile cosmetic showcase with an ordered, entitlement-validated public presentation contract.
- Versioned Integration Contract v1 manifest with capability discovery for ownership, entitlements, grants, selections, loadouts, and showcase support.
- Native admin/catalog release improvements included by the final release candidate.
- Simplified Chinese (zh_CN) client and server locales.

### Changed

- Store-facing integrations use explicit public contracts instead of relying on Base internals.
- Cosmetic presentation respects reduced-motion preferences and exposes clearer keyboard focus states.
- Integration capabilities are derived from the public methods actually available at runtime so partially loaded or older installations are not falsely advertised as supporting a feature.

### Fixed

- Reconciled cosmetic state with server truth during bootstrap so stale selections are not retained on mobile/current-user surfaces after refresh.
- Improved stylesheet/cache reconciliation for late-mounted cosmetic surfaces.
- Deferred current-user live-sync out of the render pass and disabled the profile-primary mount that caused an infinite re-render loop.

### Compatibility

- `discourse-user-cosmetics` remains the authoritative owner of cosmetic catalog data, entitlements, grants, active selections, loadouts, and showcase state.
- Dependency direction remains one-way: `discourse-user-cosmetics-store` may consume this plugin; this plugin does not depend on the Store.
- Integration Contract major version remains `1`.
