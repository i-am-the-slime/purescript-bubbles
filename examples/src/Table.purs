module Table (main, app, Model) where

import Prelude

import Bubbles.Table as Cities
import Bubbletea (App, Cmd, Event(..))
import Bubbletea as Tea
import Bubbletea.Key (KeyCode(..))
import Data.Maybe (Maybe(..))
import Data.String (joinWith)
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)
import Lipgloss as L

type Model = { table :: Cities.Table, picked :: Maybe (Array String) }

main :: Effect Unit
main = Tea.run app

app :: App Model Unit
app = { init: { table, picked: Nothing } /\ mempty, update, view }
  where
  table = Cities.new _
    { columns = [ { title: "Rank", width: 4 }, { title: "City", width: 14 }, { title: "Country", width: 12 }, { title: "Population", width: 12 } ]
    , rows = cities
    , height = 8
    , focused = true
    , headerStyle = Cities.defaultHeaderStyle # L.bold true # L.borderSides L.normalBorder { top: false, right: false, bottom: true, left: false }
    }

update :: Event Unit -> Model -> Model /\ Cmd Unit
update event model = case event of
  KeyPress { code: Char 'q' } -> model /\ Tea.quit
  KeyPress { code: Char 'c', ctrl: true } -> model /\ Tea.quit
  KeyPress { code: Esc } -> model { table = toggleFocus model.table } /\ mempty
  KeyPress { code: Enter } -> model { picked = Cities.selectedRow model.table } /\ mempty
  _ -> do
    let table /\ cmd = Cities.update event model.table
    model { table = table } /\ cmd
  where
  toggleFocus table
    | Cities.focused table = Cities.blur table
    | otherwise = Cities.focus table

view :: Model -> Tea.View
view model = Tea.view ("\n" <> Cities.view model.table <> "\n  " <> picked <> "\n  (j/k or ↑/↓ • enter to pick • esc to focus • q to quit)\n")
  where
  picked = case model.picked of
    Just row -> "Picked: " <> joinWith ", " row
    Nothing -> ""

cities :: Array (Array String)
cities =
  [ [ "1", "Tokyo", "Japan", "37,274,000" ]
  , [ "2", "Delhi", "India", "32,065,760" ]
  , [ "3", "Shanghai", "China", "28,516,904" ]
  , [ "4", "Dhaka", "Bangladesh", "22,478,116" ]
  , [ "5", "São Paulo", "Brazil", "22,429,800" ]
  , [ "6", "Mexico City", "Mexico", "22,085,140" ]
  , [ "7", "Cairo", "Egypt", "21,750,020" ]
  , [ "8", "Beijing", "China", "21,333,332" ]
  , [ "9", "Mumbai", "India", "20,961,472" ]
  , [ "10", "Osaka", "Japan", "19,059,856" ]
  , [ "11", "Chongqing", "China", "16,874,740" ]
  , [ "12", "Karachi", "Pakistan", "16,839,950" ]
  ]
