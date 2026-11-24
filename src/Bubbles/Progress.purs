-- | A progress bar.
-- |
-- |     bar = Progress.new _ { width = 40, colors = [ L.color "#FF7CCB", L.color "#FDFF8C" ] }
-- |
-- | Draw it at a fixed percentage with `Progress.viewAs 0.5 bar`, or let it
-- | glide there: `Progress.setPercent 0.5 bar` gives you a command, and the
-- | frames come back as `Native` events for `update`; `view` draws where it's
-- | got to.
module Bubbles.Progress
  ( Progress
  , Options
  , new
  , update
  , view
  , viewAs
  , useProgress
  , percent
  , setPercent
  , incrPercent
  , decrPercent
  , animating
  , width
  , setWidth
  ) where

import Prelude

import Bubbletea (Cmd, Event, NativeCmd, NativeMsg, fromNative, toNative)
import Bubbletea.Hooks (Hooks, State, useModel)
import Data.Tuple.Nested (type (/\), (/\))
import Lipgloss (Color)

foreign import data Progress :: Type

type Options =
  { -- | The whole bar, with the percentage.
    width :: Int
  -- | No colors for the default purple, one for a solid bar, more for a gradient.
  , colors :: Array Color
  -- | Stretch the gradient over the filled part only, instead of the whole bar.
  , scaled :: Boolean
  , showPercentage :: Boolean
  -- | The characters for the filled and the empty part.
  , full :: String
  , empty :: String
  -- | How fast the animation springs to its target, and how much it bounces.
  , frequency :: Number
  , damping :: Number
  }

defaults :: Options
defaults =
  { width: 40
  , colors: []
  , scaled: false
  , showPercentage: true
  , full: "▌"
  , empty: "░"
  , frequency: 18.0
  , damping: 1.0
  }

new :: (Options -> Options) -> Progress
new configure = do
  let o = configure defaults
  newImpl o.width o.colors o.scaled o.showPercentage o.full o.empty o.frequency o.damping
foreign import newImpl :: Int -> Array Color -> Boolean -> Boolean -> String -> String -> Number -> Number -> Progress

update :: forall msg. Event msg -> Progress -> Progress /\ Cmd msg
update event progress = updateImpl (toNative event) progress # fromStepped
foreign import updateImpl :: NativeMsg -> Progress -> Stepped

-- | The bar after a step, and the command the step asks for.
type Stepped = { model :: Progress, cmd :: NativeCmd }

fromStepped :: forall msg. Stepped -> Progress /\ Cmd msg
fromStepped { model, cmd } = model /\ fromNative cmd

-- | The bar where the animation has got to.
view :: Progress -> String
view = viewImpl
foreign import viewImpl :: Progress -> String

-- | The bar at this percentage, from `0.0` to `1.0`, without animating.
viewAs :: Number -> Progress -> String
viewAs = viewAsImpl
foreign import viewAsImpl :: Number -> Progress -> String

-- | A progress bar as a hook. It gets every event, so it animates.
useProgress :: (Options -> Options) -> Hooks (State Progress)
useProgress configure = useModel (new configure) update

-- | Where it's going, from `0.0` to `1.0`.
percent :: Progress -> Number
percent = percentImpl
foreign import percentImpl :: Progress -> Number

-- | Animate to this percentage.
setPercent :: forall msg. Number -> Progress -> Progress /\ Cmd msg
setPercent target progress = setPercentImpl target progress # fromStepped
foreign import setPercentImpl :: Number -> Progress -> Stepped

incrPercent :: forall msg. Number -> Progress -> Progress /\ Cmd msg
incrPercent by progress = setPercent (percent progress + by) progress

decrPercent :: forall msg. Number -> Progress -> Progress /\ Cmd msg
decrPercent by progress = setPercent (percent progress - by) progress

-- | Whether it's still on its way.
animating :: Progress -> Boolean
animating = animatingImpl
foreign import animatingImpl :: Progress -> Boolean

width :: Progress -> Int
width = widthImpl
foreign import widthImpl :: Progress -> Int

setWidth :: Int -> Progress -> Progress
setWidth = setWidthImpl
foreign import setWidthImpl :: Int -> Progress -> Progress
