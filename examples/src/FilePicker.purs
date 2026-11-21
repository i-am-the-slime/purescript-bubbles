module FilePicker (main, app, Model) where

import Prelude

import Bubbles.FilePicker as Picker
import Bubbletea (App, Cmd, Event(..))
import Bubbletea as Tea
import Bubbletea.Key (KeyCode(..))
import Data.Maybe (Maybe(..))
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)

type Model = { picker :: Picker.FilePicker, picked :: Maybe String, refused :: Maybe String }

main :: Effect Unit
main = Tea.run (app ".")

-- Only Markdown and PureScript files can be picked.
app :: String -> App Model Unit
app directory = do
  let picker = Picker.new _ { currentDirectory = directory, allowedTypes = [ ".md", ".purs" ], height = 15 }
  { init: { picker, picked: Nothing, refused: Nothing } /\ Picker.init picker, update, view }

update :: Event Unit -> Model -> Model /\ Cmd Unit
update event model = case event of
  KeyPress { code: Char 'q' } -> model /\ Tea.quit
  KeyPress { code: Char 'c', ctrl: true } -> model /\ Tea.quit
  _ -> do
    let picker /\ cmd = Picker.update event model.picker
    let picked = Picker.didSelectFile event picker
    let refused = Picker.didSelectDisabledFile event picker
    model { picker = picker, picked = if picked == Nothing then model.picked else picked, refused = refused } /\ cmd

view :: Model -> Tea.View
view model = Tea.view ("\n  " <> header <> "\n\n" <> Picker.view model.picker <> "\n")
  where
  header = case model.refused, model.picked of
    Just path, _ -> path <> " is not a .md or .purs file."
    _, Just path -> "Picked: " <> path
    _, _ -> "Pick a .md or .purs file (enter) • h/← up • q quit"
