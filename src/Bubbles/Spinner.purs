-- | Something to look at while you wait.
-- |
-- |     spinner = Spinner.new _ { frames = Spinner.dot, style = L.newStyle # L.foreground C.dolly }
-- |
-- | Start it with `Spinner.tick spinner` in your `init`, and hand it every event.
module Bubbles.Spinner
  ( Spinner
  , Options
  , new
  , tick
  , update
  , view
  , useSpinner
  , Frames
  , line
  , dot
  , miniDot
  , jump
  , pulse
  , points
  , globe
  , moon
  , monkey
  , meter
  , hamburger
  , ellipsis
  ) where

import Prelude

import Bubbletea (Cmd, Event, NativeCmd, NativeMsg, fromNative, toNative)
import Bubbletea.Hooks (Hooks, State, useCommand, useModel)
import Data.Tuple.Nested (type (/\), (/\))
import Lipgloss (Style, newStyle)

foreign import data Spinner :: Type

type Options = { frames :: Frames, style :: Style }

new :: (Options -> Options) -> Spinner
new configure = do
  let options = configure { frames: line, style: newStyle }
  newImpl options.frames options.style

foreign import newImpl :: Frames -> Style -> Spinner

-- | Start spinning.
tick :: forall msg. Spinner -> Cmd msg
tick spinner = fromNative (tickImpl spinner)

foreign import tickImpl :: Spinner -> NativeCmd

update :: forall msg. Event msg -> Spinner -> Spinner /\ Cmd msg
update event spinner = updateImpl (toNative event) spinner # fromStepped

foreign import updateImpl :: NativeMsg -> Spinner -> Stepped

-- | The spinner after a step, and the command the step asks for.
type Stepped = { model :: Spinner, cmd :: NativeCmd }

fromStepped :: forall msg. Stepped -> Spinner /\ Cmd msg
fromStepped { model, cmd } = model /\ fromNative cmd

view :: Spinner -> String
view = viewImpl

foreign import viewImpl :: Spinner -> String

-- | A spinner that spins from the start.
useSpinner :: (Options -> Options) -> Hooks (State Spinner)
useSpinner configure = do
  let spinner = new configure
  useCommand (tick spinner)
  useModel spinner update

-- | The animation.
foreign import data Frames :: Type

foreign import line :: Frames
foreign import dot :: Frames
foreign import miniDot :: Frames
foreign import jump :: Frames
foreign import pulse :: Frames
foreign import points :: Frames
foreign import globe :: Frames
foreign import moon :: Frames
foreign import monkey :: Frames
foreign import meter :: Frames
foreign import hamburger :: Frames
foreign import ellipsis :: Frames
