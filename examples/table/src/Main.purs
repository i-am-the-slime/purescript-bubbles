module Main where

import Prelude

import Bubbletea as Tea
import Bubbletea.Key as Key
import Bubbles.Table (Table)
import Bubbles.Table as Table
import Data.Either (Either(..))
import Data.Maybe (Maybe(..))
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)

type Model = { table :: Table, picked :: String }

data Msg = TableMsg Table.Msg

update :: Model -> Either Tea.SystemMsg Msg -> Model /\ Tea.Cmd Msg
update model = case _ of
  Right (TableMsg tm) ->
    let newT /\ cmd = Table.update tm model.table
    in model { table = newT } /\ map TableMsg cmd
  Left sys -> case sys of
    Tea.KeyPress key
      | Key.matches quit key -> model /\ Tea.quit
      | Key.matches enter key ->
          model { picked = pickedLabel (Table.selectedRow model.table) } /\ Tea.none
    _ ->
      let newT /\ cmd = Table.handleSystem sys model.table
      in model { table = newT } /\ map TableMsg cmd
  where
  quit = Key.binding { runes: [ Tea.keyEsc ], texts: [ "ctrl+c", "q" ] }
  enter = Key.binding { runes: [ Tea.keyEnter ], texts: [] }
  pickedLabel = case _ of
    Just row -> "Selected: " <> show row
    Nothing -> "(no row)"

view :: Model -> Tea.ViewSpec
view model = Tea.defaultView $
  "\n" <> Table.view model.table <> "\n  " <> model.picked
    <> "\n  (j/k or arrows • enter to pick • q to quit)\n"

main :: Effect Unit
main = do
  table <- Table.new
    { width: 60
    , height: 10
    , focus: true
    , columns:
        [ { title: "Rank", width: 6 }
        , { title: "City", width: 18 }
        , { title: "Country", width: 18 }
        , { title: "Population", width: 14 }
        ]
    , rows:
        [ [ "1", "Tokyo", "Japan", "37,400,068" ]
        , [ "2", "Delhi", "India", "28,514,000" ]
        , [ "3", "Shanghai", "China", "25,582,000" ]
        , [ "4", "São Paulo", "Brazil", "21,650,000" ]
        , [ "5", "Mexico City", "Mexico", "21,581,000" ]
        , [ "6", "Cairo", "Egypt", "20,076,000" ]
        , [ "7", "Mumbai", "India", "19,980,000" ]
        , [ "8", "Beijing", "China", "19,618,000" ]
        , [ "9", "Dhaka", "Bangladesh", "19,578,000" ]
        , [ "10", "Osaka", "Japan", "19,281,000" ]
        , [ "11", "New York", "USA", "18,819,000" ]
        , [ "12", "Karachi", "Pakistan", "15,400,000" ]
        , [ "13", "Buenos Aires", "Argentina", "14,967,000" ]
        , [ "14", "Chongqing", "China", "14,838,000" ]
        , [ "15", "Istanbul", "Türkiye", "14,751,000" ]
        ]
    }
  program <- Tea.newProgram
    { init: { table, picked: "" } /\ Tea.none
    , update
    , view
    , options: Tea.defaultOptions
    }
  _ <- Tea.runProgram program
  pure unit
