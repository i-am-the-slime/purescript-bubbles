module Main where

import Prelude

import Bubbletea as Tea
import Bubbletea.Key as Key
import Bubbles.TextInput (TextInput)
import Bubbles.TextInput as TextInput
import Data.Either (Either(..))
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)

type Model = { input :: TextInput, submitted :: String }

data Msg = TextInputMsg TextInput.Msg

update :: Model -> Either Tea.SystemMsg Msg -> Model /\ Tea.Cmd Msg
update model = case _ of
  Right (TextInputMsg im) ->
    let
      newInput /\ cmd = TextInput.update im model.input
    in
      model { input = newInput } /\ map TextInputMsg cmd
  Left sys -> case sys of
    Tea.KeyPress key
      | Key.matches quit key -> model /\ Tea.quit
      | Key.matches submit key ->
          model { submitted = TextInput.value model.input } /\ Tea.none
    _ ->
      let
        newInput /\ cmd = TextInput.handleSystem sys model.input
      in
        model { input = newInput } /\ map TextInputMsg cmd
  where
  quit = Key.binding { runes: [ Tea.keyEsc ], texts: [ "ctrl+c" ] }
  submit = Key.binding { runes: [ Tea.keyEnter ], texts: [] }

view :: Model -> Tea.ViewSpec
view model = Tea.defaultView
  ( "\n  What is your favourite Pokémon?\n\n  "
      <> TextInput.view model.input
      <> "\n\n  "
      <> (if model.submitted == "" then "(enter to submit, esc to quit)" else "You picked: " <> model.submitted)
      <> "\n"
  )

main :: Effect Unit
main = do
  input <- TextInput.new
    { placeholder: "Pikachu"
    , charLimit: 64
    , width: 32
    , autofocus: true
    }
  program <- Tea.newProgram
    { init: { input, submitted: "" } /\ map TextInputMsg TextInput.blink
    , update
    , view
    , options: Tea.defaultOptions
    }
  _ <- Tea.runProgram program
  pure unit
