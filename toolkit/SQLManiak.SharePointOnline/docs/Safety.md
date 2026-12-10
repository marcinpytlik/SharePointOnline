# Safety and scope

- Foundation is offline only; module import must not connect, install, update modules, write output or invoke legacy scripts.
- Future read operations require explicit approved tenant/site and identity, no implicit default tenant or fallback to admin account.
- Only least privilege; no credential storage, automatic consent, MFA bypass or global policy changes.
- No automatic remediation, permanent deletion, hold/retention changes, bulk restore or production certification.
- Results use controlled identifiers and reason codes. Never place tokens, credentials, raw audit payloads, real URL/UPN or customer content in public Git.
- Future reports outside repository, access-controlled; explicit approval for sensitive inventory and exports. Result identifiers are not automatic redaction.
- UNKNOWN/BLOCKED/NOT RUN never means healthy. Errors cannot be silently converted into PASS.
- Test fixtures synthetic; local acceptance and real tenant validation separately recorded.

Production use prohibited until appropriate scope, module compatibility and runtime validation are approved.
