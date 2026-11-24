module Spinner (main, app) where

import Prelude

import Bubbles.Spinner as Spinner
import Bubbletea as Tea
import Bubbletea.Hooks (Component, component, get, quit, render, runComponent, useKey)
import Bubbletea.Key (KeyCode(..))
import Effect (Effect)
import Lipgloss as L
import Lipgloss.Charmtone as C

main :: Effect Unit
main = runComponent app

app :: Component Unit Void
app = component \_ -> do
  spinner <- Spinner.useSpinner _ { frames = Spinner.dot, style = L.newStyle # L.foreground C.dolly }
  useKey [ Char 'q', Esc, Enter ] quit
  render do
    current <- get spinner
    pure (Tea.view (" " <> Spinner.view current <> "  loading…  (q to quit)\n"))
