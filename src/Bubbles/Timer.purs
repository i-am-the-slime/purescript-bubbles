module Bubbles.Timer
  ( Timer
  , Msg
  , Options
  , new
  , update
  , handleSystem
  , view
  , id
  , running
  , timedout
  , init
  , start
  , stop
  , toggle
  ) where

import Bubbletea (Cmd, SystemMsg)
import Data.Function.Uncurried (Fn2, runFn2)
import Data.Tuple.Nested (type (/\))
import Effect (Effect)
import Effect.Uncurried (EffectFn2, runEffectFn2)
import Prim.Row (class Union)

foreign import data Timer :: Type

foreign import data Msg :: Type

-- | `intervalMs` is the tick period; default 1000.
type Options =
  ( intervalMs :: Int
  )

foreign import newImpl :: forall r. EffectFn2 Int { | r } Timer

-- | `new timeoutMs options`. Counts down from `timeoutMs` (milliseconds).
new :: forall r r_. Union r r_ Options => Int -> { | r } -> Effect Timer
new = runEffectFn2 newImpl

foreign import updateImpl :: Fn2 Msg Timer (Timer /\ Cmd Msg)

update :: Msg -> Timer -> Timer /\ Cmd Msg
update = runFn2 updateImpl

foreign import handleSystemImpl :: Fn2 SystemMsg Timer (Timer /\ Cmd Msg)

handleSystem :: SystemMsg -> Timer -> Timer /\ Cmd Msg
handleSystem = runFn2 handleSystemImpl

foreign import view :: Timer -> String

foreign import id :: Timer -> Int

foreign import running :: Timer -> Boolean

foreign import timedout :: Timer -> Boolean

foreign import init :: Timer -> Cmd Msg

foreign import start :: Timer -> Cmd Msg

foreign import stop :: Timer -> Cmd Msg

foreign import toggle :: Timer -> Cmd Msg
