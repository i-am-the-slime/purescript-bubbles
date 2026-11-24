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
foreign import newImpl :: Number -> Number -> Timer

-- | Start ticking. A new timer counts as running, but it needs this to move.
init :: forall msg. Timer -> Cmd msg
init timer = fromNative (initImpl timer)
foreign import initImpl :: Timer -> NativeCmd

update :: forall msg. Event msg -> Timer -> Timer /\ Cmd msg
update event timer = updateImpl (toNative event) timer # fromStepped
foreign import updateImpl :: NativeMsg -> Timer -> Stepped

-- | The timer after a step, and the command the step asks for.
type Stepped = { model :: Timer, cmd :: NativeCmd }

fromStepped :: forall msg. Stepped -> Timer /\ Cmd msg
fromStepped { model, cmd } = model /\ fromNative cmd

-- | The time left, like `9.5s`.
view :: Timer -> String
view = viewImpl
foreign import viewImpl :: Timer -> String

-- | A timer that runs from the start.
useTimer :: (Options -> Options) -> Hooks (State Timer)
useTimer configure = do
  let timer = new configure
  useCommand (init timer)
  useModel timer update

-- | Resume. Does nothing once it's timed out.
start :: forall msg. Timer -> Cmd msg
start timer = fromNative (startImpl timer)
foreign import startImpl :: Timer -> NativeCmd

-- | Pause.
stop :: forall msg. Timer -> Cmd msg
stop timer = fromNative (stopImpl timer)
foreign import stopImpl :: Timer -> NativeCmd

toggle :: forall msg. Timer -> Cmd msg
toggle timer = fromNative (toggleImpl timer)
foreign import toggleImpl :: Timer -> NativeCmd

running :: Timer -> Boolean
running = runningImpl
foreign import runningImpl :: Timer -> Boolean

timedout :: Timer -> Boolean
timedout = timedoutImpl
foreign import timedoutImpl :: Timer -> Boolean

remaining :: Timer -> Milliseconds
remaining timer = Milliseconds (remainingImpl timer)
foreign import remainingImpl :: Timer -> Number
