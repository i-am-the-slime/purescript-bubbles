-- | The key help at the bottom of the screen: `↑/k up • q quit`, or all of it
-- | in columns.
-- |
-- |     up = Key.binding [ "up", "k" ] { key: "↑/k", desc: "up" }
-- |     quit = Key.binding [ "q", "ctrl+c" ] { key: "q", desc: "quit" }
-- |
-- |     Help.view [ [ up, down ], [ quit ] ] model.help
-- |
-- | `view` shows the groups on one line, or as columns once you `toggle` it.
module Bubbles.Help
  ( Help
  , Options
  , new
  , update
  , view
  , shortView
  , fullView
  , useHelp
  , showAll
  , setShowAll
  , toggle
  , width
  , setWidth
  ) where

import Prelude

import Bubbletea (Cmd, Event, NativeCmd, NativeMsg, fromNative, toNative)
import Bubbletea.Hooks (Hooks, State, useModel)
import Bubbletea.Key (Binding)
import Bubbletea.Key as Key
import Data.Array (concat)
import Data.Tuple.Nested (type (/\), (/\))

foreign import data Help :: Type

type Options =
  { -- | Cut the short help off with `ellipsis` beyond this. `0` for no limit.
    width :: Int
  -- | Start with the full help.
  , showAll :: Boolean
  , shortSeparator :: String
  , fullSeparator :: String
  , ellipsis :: String
  }

defaults :: Options
defaults = { width: 0, showAll: false, shortSeparator: " • ", fullSeparator: "    ", ellipsis: "…" }

new :: (Options -> Options) -> Help
new configure = do
  let options = configure defaults
  newImpl options.width options.showAll options.shortSeparator options.fullSeparator options.ellipsis
foreign import newImpl :: Int -> Boolean -> String -> String -> String -> Help

-- | Help doesn't react to anything; this is here so it fits in like the others.
update :: forall msg. Event msg -> Help -> Help /\ Cmd msg
update event help = updateImpl (toNative event) help # fromStepped
foreign import updateImpl :: NativeMsg -> Help -> Stepped

-- | Help after a step, and the command the step asks for.
type Stepped = { model :: Help, cmd :: NativeCmd }

fromStepped :: forall msg. Stepped -> Help /\ Cmd msg
fromStepped { model, cmd } = model /\ fromNative cmd

-- | The groups on one line, or as columns when `showAll` is on.
view :: Array (Array Binding) -> Help -> String
view groups help
  | showAll help = fullView groups help
  | otherwise = shortView (concat groups) help

-- | One line.
shortView :: Array Binding -> Help -> String
shortView bindings = shortViewImpl (map Key.keys bindings) (map helpKey bindings) (map helpDesc bindings)
foreign import shortViewImpl :: Array (Array String) -> Array String -> Array String -> Help -> String

-- | A column for every group.
fullView :: Array (Array Binding) -> Help -> String
fullView groups = fullViewImpl (map (map Key.keys) groups) (map (map helpKey) groups) (map (map helpDesc) groups)
foreign import fullViewImpl :: Array (Array (Array String)) -> Array (Array String) -> Array (Array String) -> Help -> String

-- | Help as a hook, to toggle with `modify help Help.toggle`.
useHelp :: (Options -> Options) -> Hooks (State Help)
useHelp configure = useModel (new configure) update

showAll :: Help -> Boolean
showAll = showAllImpl
foreign import showAllImpl :: Help -> Boolean

setShowAll :: Boolean -> Help -> Help
setShowAll = setShowAllImpl
foreign import setShowAllImpl :: Boolean -> Help -> Help

-- | Switch between the short and the full help.
toggle :: Help -> Help
toggle help = setShowAll (not (showAll help)) help

width :: Help -> Int
width = widthImpl
foreign import widthImpl :: Help -> Int

setWidth :: Int -> Help -> Help
setWidth = setWidthImpl
foreign import setWidthImpl :: Int -> Help -> Help

helpKey :: Binding -> String
helpKey = _.key <<< Key.help

helpDesc :: Binding -> String
helpDesc = _.desc <<< Key.help
