# Phase05C – Secret Management

Separate offline module SecretPolicy.psm1. Test-SMGSecretReadiness recomputes 05B admission, then validates the secret-reference policy and synthetic certificate metadata. No secret value is read, written or returned; no certificate store or vault is contacted. RuntimeEnabled, ExecutionAuthorized and SecretResolved are always false. A PlanReady result is not proof of certificate possession or actual cloud authentication.

## Backend strategy

- CertificateStore: symbolic reference to a later Windows certificate-store resolver. Real key access must be verified under the exact scheduled identity; private key should be non-exportable where supported. No arbitrary path or thumbprint supplied by requests.
- VaultCertificate: symbolic reference to a future approved vault certificate resolver. Backend identity, ACL, version pinning, availability and actual signing capability require independent live validation.
- DelegatedInteractive: no stored credential reference; normal interactive authentication and MFA remain Phase06 responsibilities.
- Passwords, client secrets, exported PFX, inline key material, raw tokens and ad hoc file paths are not supported by this phase.

These are proposed backend abstractions, not implemented provider integrations. Do not copy real credentials into example JSON, Git, logs or issue text. The existing SQLManiak.SecretStore project may be considered later, but no dependency is introduced. DPAPI LocalMachine alone does not establish per-identity isolation; storage ACL and threat model are mandatory.

## Contract and lifecycle

One reference per application-certificate grant; exact tenant/policy revision and identity binding. ReferenceId, Locator and Version are symbolic aliases. Separate metadata observations contain version, backend, source, state, observation UTC, certificate validity and declared private-key usability. No arbitrary extra fields. Synthetic observations expire after 24 hours; future timestamps rejected; validity uses [NotBeforeUtc, NotAfterUtc). Expiry warning is inclusive and configurable 1–90 days. Missing/stale evidence is Unknown, unavailable/revoked/expired key is Denied. Warn is not a permission grant.

Rotation: create a new key in the approved backend, register public certificate through a separately approved identity process, verify possession and access using the actual scheduled account, update the reference version atomically under change control, validate new authentication, retain prior version only for approved overlap, revoke retired credential after successful cutover. Rollback requires a still-valid authorized previous version and explicit approval. Never fall back automatically to another credential. Old observations cannot satisfy a new version. Phase05C models this last condition, not actual rotation.

## Boundaries

Policy and observations are caller-supplied synthetic dictionaries, not independently authenticated evidence. No signed policy store, certificate resolver, secure key lifecycle, ACL verification or real secret resolution exists yet. The future live broker must independently authenticate policy and observation sources, verify certificate identity, key possession, validity, revocation as applicable, tenant/app registration and capability. Alias fields are not a general redaction mechanism. Output contains only fixed symbolic decisions and reasons.

[Identity policy](Identity_Least_Privilege.md) · [Acceptance](../../validation/Phase05C_Acceptance.md).
