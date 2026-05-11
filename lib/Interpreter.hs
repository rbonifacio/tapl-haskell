module Interpreter where

import AST

eval :: Expr -> Maybe Value
eval ETrue  = Just VTrue
eval EFalse = Just VFalse
eval Zero   = Just (VNum VZero)

eval (If c e1 e2) = case eval c of
  Just VTrue  -> eval e1
  Just VFalse -> eval e2
  _           -> Nothing

eval (Succ e) = case eval e of
  Just (VNum nv) -> Just (VNum (VSucc nv))
  _              -> Nothing

eval (Pred e) = case eval e of
  Just (VNum VZero)      -> Just (VNum VZero)
  Just (VNum (VSucc nv)) -> Just (VNum nv)
  _                      -> Nothing

eval (IsZero e) = case eval e of
  Just (VNum VZero)    -> Just VTrue
  Just (VNum (VSucc _)) -> Just VFalse
  _                     -> Nothing
