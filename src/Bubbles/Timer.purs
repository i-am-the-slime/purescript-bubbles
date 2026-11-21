-- | Counts down to zero.
-- |
-- |     countdown = Timer.new _ { timeout = Milliseconds 10000.0, interval = Milliseconds 100.0 }
-- |
-- | Put `Timer.init countdown` in your `init` and hand it every event; its
-- | ticks arrive as `Native` events. Check `Timer.timedout` after an update to
-- | see whether it's run out.
module Bubbles.Timer
  ( Timer
  , Options
  , new
  , init
  , update
  , view
  , useTimer
  , start
  , stop
  , toggle
  , running
  , timedout
  , remaining
  ) where

import Prelude

import Bubbletea (Cmd, Event, NativeCmd, NativeMsg, fromNative, toNative)
import Bubbletea.Hooks (Hooks, State, useCommand, useModel)
import Data.Newtype (un)
import Data.Time.Duration (Milliseconds(..))
import Data.Tuple.Nested (type (/\), (/\))

foreign import data Timer :: Type

-- | `timeout` is where it starts, `interval` how often it ticks down.
type Options = { timeout :: Milliseconds, interval :: Milliseconds }

new :: (Options -> Options) -> Timer
new configure = do
  let options = configure { timeout: Milliseconds 60000.0, interval: Milliseconds 1000.0 }
  newImpl (un Milliseconds options.timeout) (un Milliseconds options.interval)

-- | Start ticking. A new timer counts as running, but it needs this to move.
init :: forall msg. Timer -> Cmd msg
init timer = fromNative (initImpl timer)

update :: forall msg. Event msg -> Timer -> Timer /\ Cmd msg
update event timer = updateImpl (\next cmd -> next /\ fromNative cmd) (toNative event) timer

-- | The time left, like `9.5s`.
view :: Timer -> String
view = viewImpl

-- | A timer that runs from the start.
useTimer :: (Options -> Options) -> Hooks (State Timer)
useTimer configure = do
  let timer = new configure
  useCommand (init timer)
  useModel timer update

-- | Resume. Does nothing once it's timed out.
start :: forall msg. Timer -> Cmd msg
start timer = fromNative (startImpl timer)

-- | Pause.
stop :: forall msg. Timer -> Cmd msg
stop timer = fromNative (stopImpl timer)

toggle :: forall msg. Timer -> Cmd msg
toggle timer = fromNative (toggleImpl timer)

running :: Timer -> Boolean
running = runningImpl

timedout :: Timer -> Boolean
timedout = timedoutImpl

remaining :: Timer -> Milliseconds
remaining timer = Milliseconds (remainingImpl timer)

foreign import newImpl :: Number -> Number -> Timer
foreign import initImpl :: Timer -> NativeCmd
foreign import updateImpl :: forall r. (Timer -> NativeCmd -> r) -> NativeMsg -> Timer -> r
foreign import viewImpl :: Timer -> String
foreign import startImpl :: Timer -> NativeCmd
foreign import stopImpl :: Timer -> NativeCmd
foreign import toggleImpl :: Timer -> NativeCmd
foreign import runningImpl :: Timer -> Boolean
foreign import timedoutImpl :: Timer -> Boolean
foreign import remainingImpl :: Timer -> Number
