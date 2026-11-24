module Textarea (main, app) where

import Prelude

import Bubbles.Textarea as Textarea
import Bubbletea as Tea
import Bubbletea.Hooks (Component, component, get, quit, render, runComponent, useKey, useKeystroke)
import Bubbletea.Key (KeyCode(..))
import Effect (Effect)

main :: Effect Unit
main = runComponent app

app :: Component Unit Void
app = component \_ -> do
  story <- Textarea.useTextarea _ { placeholder = "Once upon a time…", width = 60, height = 8, focused = true }
  useKey [ Esc ] quit
  useKeystroke [ "ctrl+c" ] quit
  render do
    current <- get story
    pure $ Tea.view $
      "\n  Tell me a story (esc to quit)\n\n"
        <> Textarea.view current
        <> "\n\n  " <> show (Textarea.lineCount current) <> " lines, " <> show (Textarea.length current) <> " characters\n"
