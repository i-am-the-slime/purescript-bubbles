-- | Counts up from zero.
-- |
-- |     watch = Stopwatch.new _ { interval = Milliseconds 100.0 }
-- |
-- | Put `Stopwatch.start watch` in your `init` and hand it every event; its
-- | ticks arrive as `Native` events.
module Bubbles.Stopwatch
  ( Stopwatch
  , Options
  , new
  , update
  , view
  , useStopwatch
  , start
  , stop
  , toggle
  , reset
  , running
  , elapsed
  ) where

import Prelude

import Bubbletea (Cmd, Event, NativeCmd, NativeMsg, fromNative, toNative)
import Bubbletea.Hooks (Hooks, State, useCommand, useModel)
import Data.Newtype (un)
import Data.Time.Duration (Milliseconds(..))
import Data.Tuple.Nested (type (/\), (/\))

foreign import data Stopwatch :: Type

-- | `interval` is how often it ticks, and what `view` rounds down to.
type Options = { interval :: Milliseconds }

new :: (Options -> Options) -> Stopwatch
new configure = do
  let options = configure { interval: Milliseconds 1000.0 }
  newImpl (un Milliseconds options.interval)

update :: forall msg. Event msg -> Stopwatch -> Stopwatch /\ Cmd msg
update event stopwatch = updateImpl (\next cmd -> next /\ fromNative cmd) (toNative event) stopwatch

-- | The time so far, like `1m2.3s`.
view :: Stopwatch -> String
view = viewImpl

-- | A stopwatch that runs from the start.
useStopwatch :: (Options -> Options) -> Hooks (State Stopwatch)
useStopwatch configure = do
  let stopwatch = new configure
  useCommand (start stopwatch)
  useModel stopwatch update

start :: forall msg. Stopwatch -> Cmd msg
start stopwatch = fromNative (startImpl stopwatch)

stop :: forall msg. Stopwatch -> Cmd msg
stop stopwatch = fromNative (stopImpl stopwatch)

toggle :: forall msg. Stopwatch -> Cmd msg
toggle stopwatch = fromNative (toggleImpl stopwatch)

-- | Back to zero. It keeps running if it was.
reset :: forall msg. Stopwatch -> Cmd msg
reset stopwatch = fromNative (resetImpl stopwatch)

running :: Stopwatch -> Boolean
running = runningImpl

elapsed :: Stopwatch -> Milliseconds
elapsed stopwatch = Milliseconds (elapsedImpl stopwatch)

foreign import newImpl :: Number -> Stopwatch
foreign import updateImpl :: forall r. (Stopwatch -> NativeCmd -> r) -> NativeMsg -> Stopwatch -> r
foreign import viewImpl :: Stopwatch -> String
foreign import startImpl :: Stopwatch -> NativeCmd
foreign import stopImpl :: Stopwatch -> NativeCmd
foreign import toggleImpl :: Stopwatch -> NativeCmd
foreign import resetImpl :: Stopwatch -> NativeCmd
foreign import runningImpl :: Stopwatch -> Boolean
foreign import elapsedImpl :: Stopwatch -> Number
