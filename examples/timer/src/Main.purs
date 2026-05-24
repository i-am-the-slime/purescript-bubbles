module Main where

import Prelude

import Bubbletea as Tea
import Bubbletea.Key as Key
import Bubbles.Timer (Timer)
import Bubbles.Timer as Timer
import Data.Either (Either(..))
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)

type Model = { tm :: Timer }

data Msg = TmMsg Timer.Msg

update :: Model -> Either Tea.SystemMsg Msg -> Model /\ Tea.Cmd Msg
update model = case _ of
  Right (TmMsg m) -> do
    let newTm /\ cmd = Timer.update m model.tm
    if Timer.timedout newTm then model { tm = newTm } /\ Tea.quit
    else model { tm = newTm } /\ map TmMsg cmd
  Left sys -> case sys of
    Tea.KeyPress key
      | Key.matches quit key -> model /\ Tea.quit
      | Key.matches toggle key -> model /\ map TmMsg (Timer.toggle model.tm)
    _ -> do
      let newTm /\ cmd = Timer.handleSystem sys model.tm
      model { tm = newTm } /\ map TmMsg cmd
  where
  quit = Key.binding { runes: [ Tea.keyEsc ], texts: [ "ctrl+c", "q" ] }
  toggle = Key.binding { runes: [], texts: [ "s" ] }

view :: Model -> Tea.ViewSpec
view model = Tea.defaultView $
  "\n  Time left: " <> Timer.view model.tm
  <> "\n  s: pause/resume • q: quit\n"

main :: Effect Unit
main = do
  tm <- Timer.new 10000 { intervalMs: 100 }
  program <- Tea.newProgram
    { init: { tm } /\ map TmMsg (Timer.init tm)
    , update
    , view
    , options: Tea.defaultOptions
    }
  _ <- Tea.runProgram program
  pure unit
