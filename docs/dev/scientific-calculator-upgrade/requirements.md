# scientific-calculator-upgrade Requirements

## Goal

Upgrade the current Android Flutter calculator app from a basic four-function calculator to a scientific calculator suitable for everyday study use.

## Non-Goal

- Spreadsheet-style formula editing
- Calculation history sync or cloud save
- User accounts
- Unit conversion
- Graph plotting

## Functions

- Keep current basic operations: `+`, `-`, `x`, `/`, `%`, sign toggle, clear, decimal, equals
- Add scientific functions in the same app screen
- MVP target scientific functions:
  - `sin`
  - `cos`
  - `tan`
  - `log`
  - `ln`
  - `sqrt`
  - `x^2`
  - `1/x`
  - constants `pi` and `e`
  - power input `x^y`

## Screens

- Single calculator screen only
- Existing display area remains at the top
- Button area expands to include scientific keys
- Layout must remain usable on Android phone screens in portrait orientation

## Input

- Tap input only
- Numeric entry uses the existing immediate calculator style
- Scientific function buttons apply to the current display value unless the function explicitly starts a pending operation (`x^y`)

## Error

- Division by zero shows a recoverable error state
- Invalid domain input also shows a recoverable error state
  - example: `sqrt(-1)`, `log(0)`, `ln(0)`, reciprocal of `0`
- Error state must clear on the next numeric input or `AC`

## Storage

- No persistence required
- No saved history required
- No settings storage unless angle mode is added later

## Constraint

- Allowed change scope is this repository only
- Flutter app remains Android-first
- Keep implementation MVP-sized and avoid adding packages unless clearly needed
- Existing basic calculator behavior must keep working

## Completion Criteria

- App launches as a scientific calculator
- Basic operations still work
- Scientific functions produce correct results within normal floating-point tolerance
- Error handling is recoverable and does not crash the app
- `flutter analyze`, `flutter test`, and `flutter build apk` pass

## Questions

- Confirm the scientific function set for MVP: is the proposed set (`sin`, `cos`, `tan`, `log`, `ln`, `sqrt`, `x^2`, `1/x`, `pi`, `e`, `x^y`) acceptable?
- Should trigonometric functions use degrees only for MVP, or do you want a `DEG/RAD` toggle now?
- Do you want strict immediate-execution behavior only, or should `x^y` and future functions support more expression-style input?
