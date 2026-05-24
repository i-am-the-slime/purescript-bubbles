module Main where

import Prelude

import Bubbletea as Tea
import Bubbletea.Key as Key
import Bubbles.Progress (Progress)
import Bubbles.Progress as Progress
import Data.Either (Either(..))
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)

type Model = { pg :: Progress }

data Msg = PgMsg Progress.Msg

update :: Model -> Either Tea.SystemMsg Msg -> Model /\ Tea.Cmd Msg
update model = case _ of
  Right (PgMsg m) -> do
    let newPg /\ cmd = Progress.update m model.pg
    model { pg = newPg } /\ map PgMsg cmd
  Left sys -> case sys of
    Tea.KeyPress key | Key.matches quit key -> model /\ Tea.quit
    _ -> do
      let newPg /\ cmd = Progress.handleSystem sys model.pg
      model { pg = newPg } /\ map PgMsg cmd
  where
  quit = Key.binding { runes: [ Tea.keyEsc ], texts: [ "ctrl+c", "q" ] }

view :: Model -> Tea.ViewSpec
view model = Tea.defaultView $
  "\n  Animating progress (q to quit)\n\n  "
  <> Progress.view model.pg <> "\n"

main :: Effect Unit
main = do
  pg <- Progress.new
    { width: 50
    , gradientA: "#FF7CCB"
    , gradientB: "#FDFF8C"
    }
  pg' /\ cmd <- Progress.setPercent 1.0 pg
  program <- Tea.newProgram
    { init: { pg: pg' } /\ map PgMsg cmd
    , update
    , view
    , options: Tea.defaultOptions
    }
  _ <- Tea.runProgram program
  pure unit
