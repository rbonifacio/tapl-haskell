module Interpreter where

import AST

eval :: Expr -> Expr
eval e
 | isValue e = e
 | otherwise =
   let e' = eval' e
   in eval e'

eval' :: Expr -> Expr
eval' e = case e of
  (If ETrue e1 _e2) -> e1
  (If EFalse _e1 e2) -> e2
  (If c e1 e2) ->
    let c' = eval' c
    in If c' e1 e2

  (Succ e1) ->
    let e1' = eval' e1
    in Succ e1'

  (Pred Zero) -> Zero
  (Pred (Succ e1)) | isNumericValue e1 -> e1
  (Pred e1) ->
    let e1' = eval' e1
    in Pred e1'

  (IsZero Zero) -> ETrue
  (IsZero (Succ e1)) | isNumericValue e1 -> EFalse
  (IsZero e1) ->
    let e1' = eval' e1
    in IsZero e1'

  _ -> error "impossible."


isValue :: Expr -> Bool
isValue ETrue = True
isValue EFalse = True
isValue e = isNumericValue e

isNumericValue :: Expr -> Bool
isNumericValue Zero = True
isNumericValue (Succ e) = isNumericValue e
isNumericValue _ = False
