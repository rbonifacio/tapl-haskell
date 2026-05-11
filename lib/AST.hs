module AST where

data Expr = ETrue
          | EFalse
          | If {cond :: Expr, exprThen :: Expr, exprElse :: Expr}
          | Zero
          | Succ Expr
          | Pred Expr
          | IsZero Expr
     deriving (Eq, Show)

data NumericValue = VZero | VSucc NumericValue
     deriving (Eq, Show)

data Value = VTrue | VFalse | VNum NumericValue
     deriving (Eq, Show)
