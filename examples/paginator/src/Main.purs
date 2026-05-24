module Main where

import Prelude

import Bubbletea as Tea
import Bubbletea.Key as Key
import Bubbles.Paginator (Paginator)
import Bubbles.Paginator as Paginator
import Data.Array ((..), length, slice)
import Data.Either (Either(..))
import Data.Foldable (intercalate)
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)

type Model = { pg :: Paginator }

data Msg = PgMsg Paginator.Msg

items :: Array String
items = map (\i -> "  Item #" <> show i) (1 .. 100)

update :: Model -> Either Tea.SystemMsg Msg -> Model /\ Tea.Cmd Msg
update model = case _ of
  Right (PgMsg m) -> do
    let newPg /\ cmd = Paginator.update m model.pg
    model { pg = newPg } /\ map PgMsg cmd
  Left sys -> case sys of
    Tea.KeyPress key | Key.matches quit key -> model /\ Tea.quit
    _ -> do
      let newPg /\ cmd = Paginator.handleSystem sys model.pg
      model { pg = newPg } /\ map PgMsg cmd
  where
  quit = Key.binding { runes: [ Tea.keyEsc ], texts: [ "ctrl+c", "q" ] }

view :: Model -> Tea.ViewSpec
view model = Tea.defaultView $
  "\n  Items (h/l or ←/→ to page • q to quit)\n\n"
  <> intercalate "\n" pageItems <> "\n\n  " <> Paginator.view model.pg <> "\n"
  where
  start /\ end = Paginator.getSliceBounds (length items) model.pg
  pageItems = slice start end items

main :: Effect Unit
main = do
  pg <- Paginator.new { perPage: 10, totalPages: 10 }
  pg' <- Paginator.setType Paginator.Dots pg
  program <- Tea.newProgram
    { init: { pg: pg' } /\ Tea.none
    , update
    , view
    , options: Tea.defaultOptions
    }
  _ <- Tea.runProgram program
  pure unit
