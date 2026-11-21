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

-- | Help doesn't react to anything; this is here so it fits in like the others.
update :: forall msg. Event msg -> Help -> Help /\ Cmd msg
update event help = updateImpl (\next cmd -> next /\ fromNative cmd) (toNative event) help

-- | The groups on one line, or as columns when `showAll` is on.
view :: Array (Array Binding) -> Help -> String
view groups help
  | showAll help = fullView groups help
  | otherwise = shortView (concat groups) help

-- | One line.
shortView :: Array Binding -> Help -> String
shortView bindings = shortViewImpl (map Key.keys bindings) (map helpKey bindings) (map helpDesc bindings)

-- | A column for every group.
fullView :: Array (Array Binding) -> Help -> String
fullView groups = fullViewImpl (map (map Key.keys) groups) (map (map helpKey) groups) (map (map helpDesc) groups)

-- | Help as a hook, to toggle with `modify help Help.toggle`.
useHelp :: (Options -> Options) -> Hooks (State Help)
useHelp configure = useModel (new configure) update

showAll :: Help -> Boolean
showAll = showAllImpl

setShowAll :: Boolean -> Help -> Help
setShowAll = setShowAllImpl

-- | Switch between the short and the full help.
toggle :: Help -> Help
toggle help = setShowAll (not (showAll help)) help

width :: Help -> Int
width = widthImpl

setWidth :: Int -> Help -> Help
setWidth = setWidthImpl

helpKey :: Binding -> String
helpKey = _.key <<< Key.help

helpDesc :: Binding -> String
helpDesc = _.desc <<< Key.help

foreign import newImpl :: Int -> Boolean -> String -> String -> String -> Help
foreign import updateImpl :: forall r. (Help -> NativeCmd -> r) -> NativeMsg -> Help -> r
foreign import shortViewImpl :: Array (Array String) -> Array String -> Array String -> Help -> String
foreign import fullViewImpl :: Array (Array (Array String)) -> Array (Array String) -> Array (Array String) -> Help -> String
foreign import showAllImpl :: Help -> Boolean
foreign import setShowAllImpl :: Boolean -> Help -> Help
foreign import widthImpl :: Help -> Int
foreign import setWidthImpl :: Int -> Help -> Help
