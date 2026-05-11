module Main (main) where

import Test.HUnit
import AST
import Interpreter

-- Values evaluate to themselves
testEvalETrue :: Test
testEvalETrue = TestCase $ assertEqual "eval ETrue = VTrue" (Just VTrue) (eval ETrue)

testEvalEFalse :: Test
testEvalEFalse = TestCase $ assertEqual "eval EFalse = VFalse" (Just VFalse) (eval EFalse)

testEvalZero :: Test
testEvalZero = TestCase $ assertEqual "eval Zero = VNum VZero" (Just (VNum VZero)) (eval Zero)

testEvalSuccZero :: Test
testEvalSuccZero = TestCase $
  assertEqual "eval (Succ Zero) = VNum (VSucc VZero)"
    (Just (VNum (VSucc VZero)))
    (eval (Succ Zero))

-- If expressions
testEvalIfTrue :: Test
testEvalIfTrue = TestCase $
  assertEqual "if true then 0 else succ 0 => 0"
    (Just (VNum VZero))
    (eval (If ETrue Zero (Succ Zero)))

testEvalIfFalse :: Test
testEvalIfFalse = TestCase $
  assertEqual "if false then 0 else succ 0 => succ 0"
    (Just (VNum (VSucc VZero)))
    (eval (If EFalse Zero (Succ Zero)))

testEvalIfNestedCond :: Test
testEvalIfNestedCond = TestCase $
  assertEqual "if (if true then true else false) then 0 else succ 0 => 0"
    (Just (VNum VZero))
    (eval (If (If ETrue ETrue EFalse) Zero (Succ Zero)))

-- Pred
testEvalPredZero :: Test
testEvalPredZero = TestCase $
  assertEqual "pred 0 => 0" (Just (VNum VZero)) (eval (Pred Zero))

testEvalPredSuccZero :: Test
testEvalPredSuccZero = TestCase $
  assertEqual "pred (succ 0) => 0" (Just (VNum VZero)) (eval (Pred (Succ Zero)))

testEvalPredSuccSuccZero :: Test
testEvalPredSuccSuccZero = TestCase $
  assertEqual "pred (succ (succ 0)) => succ 0"
    (Just (VNum (VSucc VZero)))
    (eval (Pred (Succ (Succ Zero))))

-- IsZero
testEvalIsZeroZero :: Test
testEvalIsZeroZero = TestCase $
  assertEqual "iszero 0 => true" (Just VTrue) (eval (IsZero Zero))

testEvalIsZeroSuccZero :: Test
testEvalIsZeroSuccZero = TestCase $
  assertEqual "iszero (succ 0) => false" (Just VFalse) (eval (IsZero (Succ Zero)))

testEvalIsZeroSuccSuccZero :: Test
testEvalIsZeroSuccSuccZero = TestCase $
  assertEqual "iszero (succ (succ 0)) => false" (Just VFalse) (eval (IsZero (Succ (Succ Zero))))

-- Nested expressions
testEvalIsZeroIfExpr :: Test
testEvalIsZeroIfExpr = TestCase $
  assertEqual "iszero (if true then 0 else succ 0) => true"
    (Just VTrue)
    (eval (IsZero (If ETrue Zero (Succ Zero))))

testEvalSuccPredSuccZero :: Test
testEvalSuccPredSuccZero = TestCase $
  assertEqual "succ (pred (succ 0)) => succ 0"
    (Just (VNum (VSucc VZero)))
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
