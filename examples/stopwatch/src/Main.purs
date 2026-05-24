module Main where

import Prelude

import Bubbletea as Tea
import Bubbletea.Key as Key
import Bubbles.Stopwatch (Stopwatch)
import Bubbles.Stopwatch as Stopwatch
import Data.Either (Either(..))
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)

type Model = { sw :: Stopwatch }

data Msg = SwMsg Stopwatch.Msg

update :: Model -> Either Tea.SystemMsg Msg -> Model /\ Tea.Cmd Msg
update model = case _ of
  Right (SwMsg m) -> do
    let newSw /\ cmd = Stopwatch.update m model.sw
    model { sw = newSw } /\ map SwMsg cmd
  Left sys -> case sys of
    Tea.KeyPress key
      | Key.matches quit key -> model /\ Tea.quit
      | Key.matches toggle key -> model /\ map SwMsg (Stopwatch.toggle model.sw)
      | Key.matches reset key -> model /\ map SwMsg (Stopwatch.reset model.sw)
    _ -> do
      let newSw /\ cmd = Stopwatch.handleSystem sys model.sw
      model { sw = newSw } /\ map SwMsg cmd
  where
  quit = Key.binding { runes: [ Tea.keyEsc ], texts: [ "ctrl+c", "q" ] }
  toggle = Key.binding { runes: [], texts: [ "s" ] }
  reset = Key.binding { runes: [], texts: [ "r" ] }

view :: Model -> Tea.ViewSpec
view model = Tea.defaultView $
  "\n  Elapsed: " <> Stopwatch.view model.sw
  <> "\n  s: start/stop • r: reset • q: quit\n"

main :: Effect Unit
main = do
  sw <- Stopwatch.new { intervalMs: 100 }
  program <- Tea.newProgram
    { init: { sw } /\ map SwMsg (Stopwatch.start sw)
    , update
    , view
    , options: Tea.defaultOptions
    }
  _ <- Tea.runProgram program
  pure unit
