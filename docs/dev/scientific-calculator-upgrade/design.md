# scientific-calculator-upgrade Design

## Structure

- Keep the current single-screen app architecture
- Extend `CalculatorEngine` rather than introducing a large parser
- Update the existing calculator screen to render an expanded scientific keypad

## Main Components

- `lib/main.dart`
  - Extend the current button model and layout to include scientific keys
  - Keep one `CalculatorPage` and one display area
- `lib/calculator_engine.dart`
  - Add scientific operations and domain validation
  - Add any extra state needed for `x^y` and optional angle mode
- `test/calculator_engine_test.dart`
  - Add unit tests for new scientific functions and invalid-domain cases
- `test/widget_test.dart`
  - Keep one smoke test that verifies a representative scientific interaction path

## Data Model

- `displayValue`: text currently shown
- `storedValue`: left-hand operand for pending binary operations
- `pendingOperator`: current binary operator
- `replaceDisplay`: whether the next digit replaces the display
- `errorState`: whether the calculator is in a recoverable error state
- Additional planned state for this feature:
  - `angleMode` only if `DEG/RAD` is approved
  - reuse `pendingOperator` for `x^y` as a binary scientific operation

## State Management

- Keep `StatefulWidget` + in-memory `CalculatorEngine`
- UI stays thin and forwards button presses to engine methods
- Engine remains the single source of truth for arithmetic behavior

## Exception Handling

- Domain-invalid scientific operations return an error state instead of throwing
- UI reuses the current error display path
- Next numeric input resets the error state

## Test Strategy

- Unit-test each new unary function
- Unit-test `x^y` as a binary operation
- Unit-test invalid domain paths
- Keep widget coverage minimal but ensure the expanded keypad remains usable

## Implementation Notes

- Prefer direct `dart:math` usage instead of adding a dependency
- Keep the interaction model consistent with the current calculator so the feature remains predictable
