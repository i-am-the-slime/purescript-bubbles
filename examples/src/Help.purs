module Help (main, app) where

import Prelude

import Bubbles.Help as Help
import Bubbletea as Tea
import Bubbletea.Hooks (Component, component, get, modify, quit, render, runComponent, set, useEvent, useResize, useState)
import Bubbletea.Key (Binding, binding, matches)
import Bubbletea (Event(..))
import Data.Array (find)
import Data.Maybe (Maybe(..))
import Effect (Effect)

main :: Effect Unit
main = runComponent app

app :: Component Unit Void
app = component \_ -> do
  help <- Help.useHelp identity
  lastKey <- useState "nothing yet"
  useResize \size -> modify help (Help.setWidth size.width)
  useEvent case _ of
    KeyPress pressed
      | matches quitKey pressed -> quit
      | matches helpKey pressed -> modify help Help.toggle
      | otherwise -> case find (\b -> matches b pressed) arrows of
          Just _ -> set lastKey pressed.keystroke
          Nothing -> pure unit
    _ -> pure unit
  render do
    current <- get help
    pressed <- get lastKey
    pure $ Tea.view $
      "\n  You pressed: " <> pressed <> "\n\n" <> Help.view groups current <> "\n"
  where
  groups = [ arrows, [ helpKey, quitKey ] ]

arrows :: Array Binding
arrows =
  [ binding [ "up", "k" ] { key: "↑/k", desc: "move up" }
  , binding [ "down", "j" ] { key: "↓/j", desc: "move down" }
  , binding [ "left", "h" ] { key: "←/h", desc: "move left" }
  , binding [ "right", "l" ] { key: "→/l", desc: "move right" }
  ]

helpKey :: Binding
helpKey = binding [ "?" ] { key: "?", desc: "toggle help" }

quitKey :: Binding
quitKey = binding [ "q", "esc", "ctrl+c" ] { key: "q", desc: "quit" }
