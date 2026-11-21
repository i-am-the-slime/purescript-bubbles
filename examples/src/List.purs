module List (main, app, Model) where

import Prelude

import Bubbles.List as Groceries
import Bubbletea (App, Cmd, Event(..))
import Bubbletea as Tea
import Bubbletea.Key (KeyCode(..))
import Data.Maybe (Maybe(..))
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)

type Model = { list :: Groceries.List, picked :: Maybe String }

main :: Effect Unit
main = Tea.run app

app :: App Model Unit
app = { init: { list, picked: Nothing } /\ mempty, update, view }
  where
  list = Groceries.new _ { items = groceries, title = "Groceries", width = 60, height = 20 }

update :: Event Unit -> Model -> Model /\ Cmd Unit
update event model = case event of
  KeyPress { code: Enter } | not (Groceries.settingFilter model.list) ->
    model { picked = _.title <$> Groceries.selectedItem model.list } /\ mempty
  Resize size -> model { list = Groceries.setSize size.width (size.height - 2) model.list } /\ mempty
  _ -> do
    let list /\ cmd = Groceries.update event model.list
    model { list = list } /\ cmd

view :: Model -> Tea.View
view model = Tea.view ("\n" <> Groceries.view model.list <> "\n" <> picked)
  where
  picked = case model.picked of
    Just title -> "  Picked: " <> title
    Nothing -> "  enter to pick"

groceries :: Array Groceries.Item
groceries =
  [ { title: "Pocky", description: "Munchy stick treats" }
  , { title: "Strawberries", description: "Fresh and red" }
  , { title: "Tofu", description: "A soybean curd" }
  , { title: "Mochi", description: "Sweet rice cakes" }
  , { title: "Hot sauce", description: "Spicy condiment" }
  , { title: "Lasagne", description: "Layered pasta dish" }
  , { title: "Tea", description: "A warming beverage" }
  , { title: "Coffee", description: "Roasted bean drink" }
  , { title: "Kimchi", description: "Fermented cabbage" }
  , { title: "Gyoza", description: "Pan-fried dumplings" }
  ]
