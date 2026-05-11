module Main (main) where

import Test.HUnit
import AST
import Interpreter

-- Values evaluate to themselves
testEvalETrue :: Test
testEvalETrue = TestCase $ assertEqual "eval ETrue = ETrue" ETrue (eval ETrue)

testEvalEFalse :: Test
testEvalEFalse = TestCase $ assertEqual "eval EFalse = EFalse" EFalse (eval EFalse)

testEvalZero :: Test
testEvalZero = TestCase $ assertEqual "eval Zero = Zero" Zero (eval Zero)

testEvalSuccZero :: Test
testEvalSuccZero = TestCase $ assertEqual "eval (Succ Zero) = Succ Zero" (Succ Zero) (eval (Succ Zero))

-- If expressions
testEvalIfTrue :: Test
testEvalIfTrue = TestCase $
  assertEqual "if true then 0 else succ 0 => 0"
    Zero
    (eval (If ETrue Zero (Succ Zero)))

testEvalIfFalse :: Test
testEvalIfFalse = TestCase $
  assertEqual "if false then 0 else succ 0 => succ 0"
    (Succ Zero)
    (eval (If EFalse Zero (Succ Zero)))

testEvalIfNestedCond :: Test
testEvalIfNestedCond = TestCase $
  assertEqual "if (if true then true else false) then 0 else succ 0 => 0"
    Zero
    (eval (If (If ETrue ETrue EFalse) Zero (Succ Zero)))

-- Pred
testEvalPredZero :: Test
testEvalPredZero = TestCase $
  assertEqual "pred 0 => 0" Zero (eval (Pred Zero))

testEvalPredSuccZero :: Test
testEvalPredSuccZero = TestCase $
  assertEqual "pred (succ 0) => 0" Zero (eval (Pred (Succ Zero)))

testEvalPredSuccSuccZero :: Test
testEvalPredSuccSuccZero = TestCase $
  assertEqual "pred (succ (succ 0)) => succ 0"
    (Succ Zero)
    (eval (Pred (Succ (Succ Zero))))

-- IsZero
testEvalIsZeroZero :: Test
testEvalIsZeroZero = TestCase $
  assertEqual "iszero 0 => true" ETrue (eval (IsZero Zero))

testEvalIsZeroSuccZero :: Test
testEvalIsZeroSuccZero = TestCase $
  assertEqual "iszero (succ 0) => false" EFalse (eval (IsZero (Succ Zero)))

testEvalIsZeroSuccSuccZero :: Test
testEvalIsZeroSuccSuccZero = TestCase $
  assertEqual "iszero (succ (succ 0)) => false" EFalse (eval (IsZero (Succ (Succ Zero))))

-- Nested expressions
testEvalIsZeroIfExpr :: Test
testEvalIsZeroIfExpr = TestCase $
  assertEqual "iszero (if true then 0 else succ 0) => true"
    ETrue
    (eval (IsZero (If ETrue Zero (Succ Zero))))

testEvalSuccPredSuccZero :: Test
testEvalSuccPredSuccZero = TestCase $
  assertEqual "succ (pred (succ 0)) => succ 0"
    (Succ Zero)
    (eval (Succ (Pred (Succ Zero))))

tests :: Test
tests = TestList
  [ TestLabel "ETrue is value"           testEvalETrue
  , TestLabel "EFalse is value"          testEvalEFalse
  , TestLabel "Zero is value"            testEvalZero
  , TestLabel "Succ Zero is value"       testEvalSuccZero
  , TestLabel "If true branch"           testEvalIfTrue
  , TestLabel "If false branch"          testEvalIfFalse
  , TestLabel "If nested cond"           testEvalIfNestedCond
  , TestLabel "Pred Zero"                testEvalPredZero
  , TestLabel "Pred Succ Zero"           testEvalPredSuccZero
  , TestLabel "Pred Succ Succ Zero"      testEvalPredSuccSuccZero
  , TestLabel "IsZero Zero"              testEvalIsZeroZero
  , TestLabel "IsZero Succ Zero"         testEvalIsZeroSuccZero
  , TestLabel "IsZero Succ Succ Zero"    testEvalIsZeroSuccSuccZero
  , TestLabel "IsZero If expr"           testEvalIsZeroIfExpr
  , TestLabel "Succ Pred Succ Zero"      testEvalSuccPredSuccZero
  ]

main :: IO ()
main = do
  result <- runTestTT tests
  if errors result + failures result > 0
    then fail "Some tests failed."
    else return ()
