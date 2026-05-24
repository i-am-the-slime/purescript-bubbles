module Bubbles.Stopwatch
  ( Stopwatch
  , Msg
  , Options
  , new
  , update
  , handleSystem
  , view
  , id
  , running
  , elapsedMs
  , init
  , start
  , stop
  , toggle
  , reset
  ) where

import Bubbletea (Cmd, SystemMsg)
import Data.Function.Uncurried (Fn2, runFn2)
import Data.Tuple.Nested (type (/\))
import Effect (Effect)
import Effect.Uncurried (EffectFn1, runEffectFn1)
import Prim.Row (class Union)

foreign import data Stopwatch :: Type

foreign import data Msg :: Type

-- | `intervalMs` is the tick period in milliseconds (default 1000).
type Options =
  ( intervalMs :: Int
  )

foreign import newImpl :: forall r. EffectFn1 { | r } Stopwatch

new :: forall r r_. Union r r_ Options => { | r } -> Effect Stopwatch
new = runEffectFn1 newImpl

foreign import updateImpl :: Fn2 Msg Stopwatch (Stopwatch /\ Cmd Msg)

update :: Msg -> Stopwatch -> Stopwatch /\ Cmd Msg
update = runFn2 updateImpl

foreign import handleSystemImpl :: Fn2 SystemMsg Stopwatch (Stopwatch /\ Cmd Msg)

handleSystem :: SystemMsg -> Stopwatch -> Stopwatch /\ Cmd Msg
handleSystem = runFn2 handleSystemImpl

foreign import view :: Stopwatch -> String

foreign import id :: Stopwatch -> Int

foreign import running :: Stopwatch -> Boolean

foreign import elapsedMs :: Stopwatch -> Int

foreign import init :: Stopwatch -> Cmd Msg

foreign import start :: Stopwatch -> Cmd Msg

foreign import stop :: Stopwatch -> Cmd Msg

foreign import toggle :: Stopwatch -> Cmd Msg

foreign import reset :: Stopwatch -> Cmd Msg
