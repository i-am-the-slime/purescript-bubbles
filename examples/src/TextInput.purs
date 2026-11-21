module TextInput (main, app, Model) where

import Prelude

import Bubbles.TextInput (TextInput)
import Bubbles.TextInput as TextInput
import Bubbletea (App, Cmd, Event(..))
import Bubbletea as Tea
import Bubbletea.Key (KeyCode(..))
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)

type Model = { input :: TextInput, submitted :: String }

main :: Effect Unit
main = Tea.run app

app :: App Model Unit
app =
  { init: { input: TextInput.new _ { placeholder = "Pikachu", charLimit = 64, width = 32, focused = true }, submitted: "" } /\ TextInput.blink
  , update
  , view
  }

update :: Event Unit -> Model -> Model /\ Cmd Unit
update event model = case event of
  KeyPress { code: Esc } -> model /\ Tea.quit
  KeyPress { code: Char 'c', ctrl: true } -> model /\ Tea.quit
  KeyPress { code: Enter } -> model { submitted = TextInput.value model.input } /\ mempty
  _ -> do
    let input /\ cmd = TextInput.update event model.input
    model { input = input } /\ cmd

view :: Model -> Tea.View
view model = Tea.view $
  "\n  What is your favourite Pokémon?\n\n  "
    <> TextInput.view model.input
    <> "\n\n  "
    <> footer
    <> "\n"
  where
  footer
    | model.submitted == "" = "(enter to submit, esc to quit)"
    | otherwise = "You picked: " <> model.submitted
