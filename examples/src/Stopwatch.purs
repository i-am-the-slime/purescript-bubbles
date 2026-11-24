module Stopwatch (main, app) where

import Prelude

import Bubbles.Help as Help
import Bubbles.Stopwatch as Stopwatch
import Bubbletea as Tea
import Bubbletea.Hooks (Component, command, component, get, quit, render, runComponent, useKey)
import Bubbletea.Key (KeyCode(..), binding)
import Data.Time.Duration (Milliseconds(..))
import Effect (Effect)

main :: Effect Unit
main = runComponent app

app :: Component Unit Void
app = component \_ -> do
  stopwatch <- Stopwatch.useStopwatch _ { interval = Milliseconds 100.0 }
  useKey [ Char 's' ] (get stopwatch >>= Stopwatch.toggle >>> command)
  useKey [ Char 'r' ] (get stopwatch >>= Stopwatch.reset >>> command)
  useKey [ Char 'q', Esc ] quit
  render do
    current <- get stopwatch
    pure (Tea.view ("\n  Elapsed: " <> Stopwatch.view current <> "\n\n  " <> Help.shortView (keys current) help <> "\n"))
  where
  help = Help.new identity
  keys current =
    [ binding [ "s" ] { key: "s", desc: if Stopwatch.running current then "stop" else "start" }
    , binding [ "r" ] { key: "r", desc: "reset" }
    , binding [ "q" ] { key: "q", desc: "quit" }
    ]
