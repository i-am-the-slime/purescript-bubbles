module Progress (main, app) where

import Prelude

import Bubbles.Progress as Progress
import Bubbletea as Tea
import Bubbletea.Hooks (Component, command, component, get, quit, render, runComponent, set, useKey, useTick)
import Bubbletea.Key (KeyCode(..))
import Data.Time.Duration (Milliseconds(..))
import Data.Tuple.Nested ((/\))
import Effect (Effect)
import Lipgloss as L

main :: Effect Unit
main = runComponent app

app :: Component Unit Void
app = component \_ -> do
  bar <- Progress.useProgress _ { width = 50, colors = [ L.color "#FF7CCB", L.color "#FDFF8C" ] }
  useTick (Milliseconds 700.0) (advance bar)
  useKey [ Char 'q', Esc ] quit
  render do
    current <- get bar
    pure (Tea.view ("\n  " <> Progress.view current <> "\n\n  " <> status current <> "\n"))
  where
  advance bar = do
    current <- get bar
    let next /\ cmd = Progress.incrPercent 0.25 current
    set bar next
    command cmd
  status bar
    | Progress.percent bar >= 1.0 && not (Progress.animating bar) = "Done! (q to quit)"
    | otherwise = "Filling up… (q to quit)"
