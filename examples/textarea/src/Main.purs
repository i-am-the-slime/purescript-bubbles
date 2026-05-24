module Main where

import Prelude

import Bubbletea as Tea
import Bubbletea.Key as Key
import Bubbles.Textarea (Textarea)
import Bubbles.Textarea as Textarea
import Data.Either (Either(..))
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)

type Model = { ta :: Textarea }

data Msg = TaMsg Textarea.Msg

update :: Model -> Either Tea.SystemMsg Msg -> Model /\ Tea.Cmd Msg
update model = case _ of
  Right (TaMsg tm) ->
    let newTa /\ cmd = Textarea.update tm model.ta
    in model { ta = newTa } /\ map TaMsg cmd
  Left sys -> case sys of
    Tea.KeyPress key | Key.matches quit key -> model /\ Tea.quit
    _ ->
      let newTa /\ cmd = Textarea.handleSystem sys model.ta
      in model { ta = newTa } /\ map TaMsg cmd
  where
  quit = Key.binding { runes: [ Tea.keyEsc ], texts: [ "ctrl+c" ] }

view :: Model -> Tea.ViewSpec
view model = Tea.defaultView $
  "\n  Write away (esc / ctrl+c to quit)\n\n" <> Textarea.view model.ta <> "\n"

main :: Effect Unit
main = do
  ta <- Textarea.new
    { placeholder: "Type something here…"
    , width: 60
    , height: 8
    , autofocus: true
    }
  program <- Tea.newProgram
    { init: { ta } /\ map TaMsg Textarea.blink
    , update
    , view
    , options: Tea.defaultOptions
    }
  _ <- Tea.runProgram program
  pure unit
