module Test.Bubbles.TableSpec (spec) where

import Prelude

import Bubbles.Table (Table)
import Bubbles.Table as Table
import Bubbletea (Event(..))
import Bubbletea as Tea
import Bubbletea.Hooks (get, render)
import Bubbletea.Key (Key, KeyCode(..), key)
import Bubbletea.Key as Key
import Bubbletea.Testing (Step(..))
import Bubbletea.Testing as Testing
import Data.Array (foldl)
import Data.Maybe (Maybe(..))
import Data.String (Pattern(..), contains)
import Data.Tuple (fst)
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual, shouldSatisfy)

spec :: Spec Unit
spec = describe "Bubbles.Table" do
  it "shows the header and the rows" do
    let shown = Tea.stripAnsi (Table.view cities)
    shown `shouldSatisfy` contains (Pattern "City")
    shown `shouldSatisfy` contains (Pattern "Shanghai")

  it "selects the first row" do
    Table.selectedRow cities `shouldEqual` Just [ "Tokyo", "Japan" ]

  it "moves with the keys while focused" do
    Table.selectedRow (pressing [ key Down, Key.char 'j', Key.char 'k' ] cities) `shouldEqual` Just [ "Delhi", "India" ]
    Table.cursor (pressing [ Key.char 'G' ] cities) `shouldEqual` 2

  it "ignores the keys while blurred" do
    Table.cursor (pressing [ key Down ] (Table.blur cities)) `shouldEqual` 0
    Table.focused (Table.focus (Table.blur cities)) `shouldEqual` true

  it "moves by hand" do
    Table.cursor (Table.moveDown 2 cities) `shouldEqual` 2
    Table.cursor (Table.moveUp 1 (Table.gotoBottom cities)) `shouldEqual` 1
    Table.cursor (Table.setCursor 1 cities) `shouldEqual` 1

  it "has nothing selected without rows" do
    Table.selectedRow (Table.setRows [] cities) `shouldEqual` Nothing

  it "takes new rows and columns" do
    let renamed = Table.setColumns [ { title: "Town", width: 8 } ] (Table.setRows [ [ "Paris" ] ] cities)
    Table.rows renamed `shouldEqual` [ [ "Paris" ] ]
    Table.columns renamed `shouldEqual` [ { title: "Town", width: 8 } ]
    Tea.stripAnsi (Table.view renamed) `shouldSatisfy` contains (Pattern "Town")

  it "works as a hook" do
    result <- Testing.runComponent [ Type "jj" ] do
      table <- Table.useTable citiesTable
      render do
        current <- get table
        pure (Tea.view ("picked " <> show (Table.selectedRow current)))
    result.frame `shouldSatisfy` contains (Pattern "picked (Just [\"Shanghai\",\"China\"])")
  where
  citiesTable options = options
    { columns = [ { title: "City", width: 12 }, { title: "Country", width: 10 } ]
    , rows = [ [ "Tokyo", "Japan" ], [ "Delhi", "India" ], [ "Shanghai", "China" ] ]
    , height = 5
    , focused = true
    }
  cities = Table.new citiesTable
  pressing keys table = foldl press table keys
  press :: Table -> Key -> Table
  press table pressed = fst (Table.update (KeyPress pressed :: Event Unit) table)
