# StyleSeed - Design Lock
<!-- Selections persist here. This file cannot waive StyleSeed core invariants. -->
- App domain: social
- Surface: mobile-app
- Surface adapter: product-ui
- Page type: form
- Output grammar: consumer-service
- Grammar path: built-in:engine/RULESETS.md
- Grammar fallback: consumer-service
- Reference confidence: n/a
- Aesthetic profile: none
- Skin: Falling
- Primary action: #F9CC2E
- Font: Pretendard
- Radius: soft
- Elevation: dark=tonal grouping + restrained overlay + hairline stroke
- Density: comfortable
- Motion: restrained press feedback + purposeful selection/timer progress
- Imagery/data role: photo-first profile evidence; topic context before matching decisions
- Signature move: daily topic card resolves into a timed profile decision loop
- Locked: 2026-07-31

## Product Identity

Falling is a Korean daily-topic dating SNS. Preserve the current identity: dark neutral app
surfaces, warm yellow selection/action, photo-first cards, compact Korean copy, and fast
topic-to-profile decisions. Orange and red are reserved for countdown urgency or destructive
severity, not decoration.

## Native Token Mapping

- Brand/action: `DSKitAsset.Color.primary500` (`#F9CC2E`)
- Surface: `DSKitAsset.Color.neutral700` (`#161616`)
- Raised/topic surface: `DSKitAsset.Color.topicBackground` (`#252525`)
- Hairline: `DSKitAsset.Color.topicBorder` (`#2D2D2D`) or `neutral600`
- Text primary: `DSKitAsset.Color.neutral50`
- Text secondary: `DSKitAsset.Color.neutral300` / `neutral400`
- Urgency ramp: `THTOrange100` -> `THTOrange200` -> `THTOrange300` -> `THTRed`
- Typography: `UIFont.tht*` / Pretendard only
- Primary CTA height: 52-54, radius 12-16, full width where it completes a flow

## Screen Audit Order

1. Falling topic selection and main card flow
2. Like list and matching states
3. Chat list and room surfaces
4. Signup/onboarding forms
5. MyPage and profile management
