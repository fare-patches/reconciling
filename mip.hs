-- mip.hs -- Meta-Implementation Protocol

{-# LANGUAGE UnicodeSyntax #-}
{-# LANGUAGE MultiParamTypeClasses #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE TypeOperators #-}

-- A Relation r encodes a "function" with effects, typically partiality and non-determinism, as per a Monad m.
class (Monad m) => Relation r m where
  applyRel :: (a `r` b) -> a -> m b
  composeRel :: (a `r` b) -> (b `r` c) -> a `r` c

-- Categories
class (Relation r m) => Category s r m where
  data Arr s :: *
  dom :: (Arr s) -> s
  cod :: (Arr s) -> s
  composeArrow :: (Arr s) -> (Arr s) -> (Arr s)
  applyArrow :: (Arr s) -> s `r` s

class (Category s r m) => OpSem s r m where
  advance :: s `r` Arr s
  done :: s -> Bool

class (OpSem a r m, OpSem c r m) => Implementation a c r m where
  -- functorial semantics
  interpret :: c `r` a
  mapInterpret :: (Arr c) `r` (Arr a)
  -- implementation with or without totality
  implement :: a `r` c
  -- with completeness, we can manually step
  step :: c -> (Arr a) `r` (Arr c)
  -- advance preservation
  advanceInterpration :: c `r` (Arr a)
  -- observability
  safePoint :: c `r` Arr c


main = return 0

