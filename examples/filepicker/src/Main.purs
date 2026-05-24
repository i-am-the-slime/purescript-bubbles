module Main where

import Prelude

import Bubbletea as Tea
import Bubbletea.Key as Key
import Bubbles.FilePicker (FilePicker)
import Bubbles.FilePicker as FilePicker
import Data.Either (Either(..))
import Data.Maybe (Maybe(..))
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)

type Model = { fp :: FilePicker, picked :: String }

data Msg = FpMsg FilePicker.Msg

update :: Model -> Either Tea.SystemMsg Msg -> Model /\ Tea.Cmd Msg
update model = case _ of
  Right (FpMsg fm) ->
    let newFp /\ cmd = FilePicker.update fm model.fp
    in model { fp = newFp } /\ map FpMsg cmd
  Left sys -> case sys of
    Tea.KeyPress key | Key.matches quit key -> model /\ Tea.quit
    _ ->
      let newFp /\ cmd = FilePicker.handleSystem sys model.fp
          model' = model { fp = newFp }
      in case FilePicker.didSelectFile sys newFp of
        Just p -> model' { picked = p } /\ map FpMsg cmd
        Nothing -> model' /\ map FpMsg cmd
  where
  quit = Key.binding { runes: [ Tea.keyEsc ], texts: [ "ctrl+c", "q" ] }

view :: Model -> Tea.ViewSpec
view model = Tea.defaultView $
  "\n  " <> header <> "\n\n" <> FilePicker.view model.fp <> "\n"
  where
  header = if model.picked == ""
    then "Pick a file (enter) • h/← to go up • q to quit"
    else "Picked: " <> model.picked

main :: Effect Unit
main = do
  fp <- FilePicker.new
    { currentDirectory: "."
    , autoHeight: false
    , height: 15
    , fileAllowed: true
    , dirAllowed: false
    }
  program <- Tea.newProgram
    { init: { fp, picked: "" } /\ map FpMsg (FilePicker.init fp)
    , update
    , view
    , options: Tea.defaultOptions
    }
  _ <- Tea.runProgram program
  pure unit
