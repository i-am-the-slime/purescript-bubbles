module Main where

import Prelude

import Bubbletea as Tea
import Bubbletea.Key as Key
import Bubbles.List (List)
import Bubbles.List as List
import Data.Either (Either(..))
import Data.Maybe (Maybe(..))
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)

type Model = { list :: List, picked :: String }

data Msg = ListMsg List.Msg

groceries :: Array List.Item
groceries =
  [ { title: "Pocky", description: "Munchy stick treats", filterValue: "Pocky" }
  , { title: "Strawberries", description: "Fresh and red", filterValue: "Strawberries" }
  , { title: "Tofu", description: "A soybean curd", filterValue: "Tofu" }
  , { title: "Mochi", description: "Sweet rice cakes", filterValue: "Mochi" }
  , { title: "Hot sauce", description: "Spicy condiment", filterValue: "Hot sauce" }
  , { title: "Lasagne", description: "Layered pasta dish", filterValue: "Lasagne" }
  , { title: "Tea", description: "A warming beverage", filterValue: "Tea" }
  , { title: "Coffee", description: "Roasted bean drink", filterValue: "Coffee" }
  ]

update :: Model -> Either Tea.SystemMsg Msg -> Model /\ Tea.Cmd Msg
update model = case _ of
  Right (ListMsg m) -> do
    let newList /\ cmd = List.update m model.list
    model { list = newList } /\ map ListMsg cmd
  Left sys -> case sys of
    Tea.KeyPress key
      | Key.matches quit key && not (List.settingFilter model.list) ->
          model /\ Tea.quit
      | Key.matches pick key && not (List.settingFilter model.list) ->
          pickCurrent model
    _ -> do
      let newList /\ cmd = List.handleSystem sys model.list
      model { list = newList } /\ map ListMsg cmd
  where
  quit = Key.binding { runes: [ Tea.keyEsc ], texts: [ "ctrl+c", "q" ] }
  pick = Key.binding { runes: [], texts: [ "enter" ] }
  pickCurrent m = case List.selectedItem m.list of
    Just it -> m { picked = it.title } /\ Tea.none
    Nothing -> m /\ Tea.none

view :: Model -> Tea.ViewSpec
view model = Tea.defaultView $
  "\n" <> header <> "\n" <> List.view model.list <> "\n"
  where
  header = if model.picked == ""
    then "  ↑/↓ navigate • / filter • enter to pick • q to quit"
    else "  Picked: " <> model.picked

main :: Effect Unit
main = do
  list <- List.new groceries 60 20
  list' <- List.setTitle "Groceries" list
  program <- Tea.newProgram
    { init: { list: list', picked: "" } /\ Tea.none
    , update
    , view
    , options: Tea.defaultOptions
    }
  _ <- Tea.runProgram program
  pure unit
