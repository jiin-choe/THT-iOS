# SignUp Flow and Backend Contract

This document records the intended onboarding contract for the redesigned SignUp flow.
It exists so iOS, backend, and server developers can connect the shortened onboarding without guessing which fields are required.

## Product Direction

The first-run signup should collect only the minimum data needed for legal compliance, account safety, and the first match experience.
Profile enrichment fields should move to Settings/Profile after signup and be marketed as optional match-quality improvements.

Do not silently send fake defaults for skipped optional fields. If a value was not provided by the user, the backend contract should support either omitting the field, sending `null`, or updating it later through a profile endpoint.

## First Signup: Required Before Home

These are the intended required fields for the shortened signup:

| Step | User-facing purpose | Backend field / expected mapping | Notes |
| --- | --- | --- | --- |
| Age check | Confirm the user is 18+ | `birthDay` | Must not be shown as public profile data. |
| Required agreements | Terms, privacy, community/safety rules | `agreement` | Required and optional agreements must remain distinguishable. Marketing consent cannot block signup. |
| Account auth | Prevent duplicate/fraud accounts | `phoneNumber`, `snsType`, `snsUniqueID`, `email` when available | Contacts permission is not part of required signup. |
| Nickname | Public profile name | `username` | Reject phone numbers, external IDs, URLs, impersonation. |
| Match basics | First recommendation criteria | `gender`, `preferGender` | Explain visibility/change rules clearly. |
| Region | First match area | `locationRequest` | Request precise location only when needed; never expose exact location to other users. |
| Profile photo | Safety/trust baseline | `photoList` | The short-flow preview requests one representative photo. Up to two more can be added after signup. Reject IDs, contact info, and photos of other people. |

## After Signup: Optional Profile Completion

These fields should not block first signup unless backend policy explicitly requires them.
Prompt them after signup with honest benefit copy, for example:

- Interests: "대화 시작이 쉬워져요."
- Introduction: "호감 신호가 늘어요."
- Lifestyle: "더 잘 맞는 사람을 찾는 데 도움이 돼요."
- Ideal type: "추천 기준을 더 세밀하게 맞출 수 있어요."

Optional profile fields:

| Field | Current iOS / backend name | Suggested endpoint behavior |
| --- | --- | --- |
| Height | `tall` | Profile update after signup |
| Smoking | `smoking` | Profile update after signup |
| Drinking | `drinking` | Profile update after signup |
| Religion | `religion` | Profile update after signup |
| Interests | `interestList` / `interestsList` | Profile update after signup |
| Ideal type | `idealTypeList` | Profile update after signup |
| Introduction | `introduction` | Profile update after signup |
| Hide friends / contacts | `contacts` | Optional safety feature with separate permission rationale |

## Current Implementation Status

As of this redesign, `PendingUser.toRequest(contacts:deviceKey:imageURL:)` still guards the following fields as required:

- `introduction`
- `location`
- `tall`
- `drinking`
- `smoking`
- `religion`

That means the production signup API can still fail if the iOS coordinator skips those screens.
Do not bypass this by injecting placeholder values. The backend contract should be updated first, or a separate lightweight signup request should be added.

The separate iOS short-signup transport boundary is now implemented but is not
routed from the production coordinator. `ShortSignUpReq` contains only the
server-required account, match-basic, coarse-region, agreement-evidence, and
bootstrap-photo fields. It requires a phone verification proof, all four
versioned agreement decisions, and one through three unique bootstrap asset IDs.
It never serializes contacts, precise coordinates, optional profile fields, or
legacy client-uploaded photo URLs.

Production routing remains blocked until the real phone challenge returns the
server proof, the owned photo bootstrap flow returns asset IDs, and the approved
versioned agreement catalog is available. The legacy long-signup route remains
unchanged while those owners are incomplete.

Signup drafts no longer store `PendingUser` in ordinary app preferences. They
use a schema-versioned, device-only Keychain envelope with a seven-day expiry.
Malformed, incompatible, future-dated, and expired values fail closed. Local
draft photos use complete file protection, are excluded from backup, and are
removed when a draft is discarded, replaced by another phone identity, or
successfully submitted. Phone verification proofs and bootstrap claim IDs are
never persisted, so an expired proof must route through server-owned
reauthentication while preserving only the approved profile draft fields.

The iOS client recognizes the stable remote code
`PHONE_VERIFICATION_REQUIRED` on short signup and photo-bootstrap calls. It
discards memory-only proof claims, preserves the protected profile draft, and
routes the same phone through server verification before resuming. It never
parses localized error messages. The current Spring server does not yet emit
this code, so production reauthentication remains disconnected until the
server contract and deployed end-to-end tests are complete.

Recommended backend-compatible paths:

1. Add a lightweight signup request where only the first-signup fields are required.
2. Keep optional profile values nullable/omittable in signup.
3. Add or reuse profile update endpoints for optional enrichment fields.
4. Return profile completion metadata so the app can show "match quality" prompts after signup.

## Demo Preview

`SignUpDemo` supports a design preview route:

```sh
xcrun simctl launch <device-id> com.tht.signupdemo -signupScreen flow
```

The implemented preview sequence is:

1. Intro.
2. Phone ownership verification with deterministic preview code `123456`.
3. Required agreements, separated from optional marketing consent.
4. Nickname.
5. Adult birthdate confirmation and gender.
6. Preferred gender.
7. One representative photo.
8. Manually selected coarse district.
9. Completion prompt with a dismissible optional-profile route.

Open a specific state with `-signupStep` and optionally prefill synthetic values:

```sh
xcrun simctl launch <device-id> com.tht.signupdemo \
  -signupScreen flow \
  -signupStep agreements \
  -signupAutofill YES
```

Supported step values are `intro`, `phone`, `agreements`, `nickname`, `basics`,
`preference`, `photo`, `region`, `complete`, and `optional-profile`.

Preview values stay in memory and are not uploaded. The preview does not read contacts,
request precise location, send an SMS, create an account, or persist optional profile choices.

The preview lives in:

`Projects/Features/SignUp/Demo/Src/Coordinator/SignUpFlowPreviewViewController.swift`

The preview is not yet the production coordinator. Use it to align product, design, iOS,
Android, and backend on the shortened signup contract before changing production API behavior.
Production migration remains blocked until the signup request accepts omitted optional values
without fabricated defaults.
