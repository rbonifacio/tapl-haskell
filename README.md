# Lambda — Expression Language Interpreter

A Haskell implementation of a small expression language with booleans and natural numbers, following the style of Pierce's *Types and Programming Languages* (TAPL), Chapter 3.

## Language

The language supports two base types:

**Booleans**
```
true
false
if <expr> then <expr> else <expr>
```

**Natural numbers (Peano arithmetic)**
```
0
succ <expr>
pred <expr>
iszero <expr>
```

## Modules

### `AST`

Defines the abstract syntax tree and type language.

```haskell
data Expr = ETrue | EFalse
          | If Expr Expr Expr
          | Zero
          | Succ Expr | Pred Expr
          | IsZero Expr

data Type = TBool | TNat | Type `TArrow` Type
```

`TArrow` is defined but not yet used in this branch — it is reserved for a future function type extension.

### `Interpreter`

Implements a **small-step** operational semantics driven to a final value.

In the small-step approach, evaluation is defined as a binary relation `e → e'` ("expression `e` reduces to `e'` in one step"). Each step rewrites the *smallest reducible sub-expression* (a redex) according to a fixed set of rules, leaving the rest of the term unchanged. Evaluation then proceeds by repeatedly applying single steps until the expression is a **value** — a term that cannot be reduced further (here: `true`, `false`, or a numeric value of the form `succ (succ (... zero))`).

This contrasts with a *big-step* (natural) semantics, where a single judgment `e ⇓ v` relates an expression directly to its final value. Small-step semantics makes the intermediate states of computation explicit, which simplifies reasoning about non-termination, errors, and the order in which sub-expressions are evaluated.

In the code, `eval'` implements one reduction step and `eval` is the driver that iterates it to a value:

- `eval' :: Expr -> Expr` — applies one reduction step.
- `eval  :: Expr -> Expr` — repeatedly applies `eval'` until a value is reached.
- `isValue`, `isNumericValue` — classify values (no further reduction possible).

**Reduction rules implemented:**

| Expression | Reduces to |
|---|---|
| `if true then e1 else e2` | `e1` |
| `if false then e1 else e2` | `e2` |
| `pred 0` | `0` |
| `pred (succ n)` | `n` (when `n` is a numeric value) |
| `iszero 0` | `true` |
| `iszero (succ n)` | `false` (when `n` is a numeric value) |
| any sub-expression | reduce the sub-expression (congruence rules) |

## Building

```bash
cabal build
```

## Running the Tests

```bash
cabal test
```

The test suite (HUnit) covers values, `if` expressions, `pred`, `iszero`, and nested combinations.

## Project Structure

```
lib/
  AST.hs          -- Expr and Type definitions
  Interpreter.hs  -- Small-step evaluator
test/
  Main.hs         -- HUnit test suite
lambda.cabal      -- Build configuration
```
