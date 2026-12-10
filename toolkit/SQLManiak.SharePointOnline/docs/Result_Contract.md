# Result contract – schema 1

One check observation per object, not aggregate tenant health. No arbitrary detail string in 04A. Caller is responsible for safe identifiers and correct status.

| Property | Type | Rule |
|---|---|---|
| SchemaVersion | integer | 1 |
| RunId | string | non-empty GUID D format |
| CheckId | string | stable symbolic ASCII identifier, 1–80 chars |
| Status | string | PASS/WARN/FAIL/UNKNOWN/BLOCKED/NOT RUN |
| ReasonCode | string | symbolic ASCII code, 1–80 chars |
| CapturedUtc | string | UTC round-trip timestamp |
| DurationMs | integer | nonnegative; 0 means no elapsed duration supplied or zero measured |

PASS = observed expected outcome; WARN = observed condition needing review; FAIL = observed failed check; UNKNOWN = insufficient/error evidence; BLOCKED = prerequisite missing or unsafe; NOT RUN = not executed. Constructor does not independently validate evidence. No status aggregation or automatic compliance decision in 04A. Future schema changes must be versioned. No URL/UPN in CheckId/ReasonCode even if syntactically valid.

Example: Foundation.Smoke / PASS / LOCAL_SMOKE; diagnostic fixture only.
