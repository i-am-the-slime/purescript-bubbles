module Test.Bubbles.ListSpec (spec) where

import Prelude

import Bubbles.List (List)
import Bubbles.List as List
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
import Data.Tuple.Nested (type (/\))
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual, shouldSatisfy)

spec :: Spec Unit
spec = describe "Bubbles.List" do
  it "shows its title and items" do
    let shown = Tea.stripAnsi (List.view groceries)
    shown `shouldSatisfy` contains (Pattern "Groceries")
    shown `shouldSatisfy` contains (Pattern "Pocky")
    shown `shouldSatisfy` contains (Pattern "Munchy sticks")

  it "selects the first item" do
    List.selectedItem groceries `shouldEqual` Just pocky
    List.index groceries `shouldEqual` 0

  it "moves with the keys" do
    List.selectedItem (pressing [ key Down, Key.char 'j', Key.char 'k' ] groceries) `shouldEqual` Just tofu
    List.index (pressing [ Key.char 'G' ] groceries) `shouldEqual` 2

  it "moves by hand" do
    List.index (List.cursorDown groceries) `shouldEqual` 1
    List.index (List.select 2 groceries) `shouldEqual` 2
    List.index (List.cursorUp (List.select 2 groceries)) `shouldEqual` 1

  it "quits on q unless told not to" do
    result <- Testing.runComponent [ Type "q" ] (showing identity)
    result.quit `shouldEqual` true
    kept <- Testing.runComponent [ Type "q" ] (showing _ { quitKeys = false })
    kept.quit `shouldEqual` false

  it "takes new items" do
    let changed = fst (List.insertItem 0 tofu (List.removeItem 1 (List.new _ { items = [ pocky, mochi ] })) :: List /\ Tea.Cmd Unit)
    List.items changed `shouldEqual` [ tofu, pocky ]
    List.items (fst (List.setItems [ mochi ] groceries :: List /\ Tea.Cmd Unit)) `shouldEqual` [ mochi ]

  it "takes a new title and size" do
    let changed = List.setSize 30 10 (List.setTitle "Snacks" groceries)
    List.title changed `shouldEqual` "Snacks"
    List.width changed `shouldEqual` 30
    List.height changed `shouldEqual` 10

  it "filters" do
    result <- Testing.runComponent [ Type "/", Type "moc", Press (key Enter) ] (showing identity)
    result.frame `shouldSatisfy` contains (Pattern "visible [\"Mochi\"]")
    result.frame `shouldSatisfy` contains (Pattern "picked (Just \"Mochi\") at 2")
    result.frame `shouldSatisfy` contains (Pattern "filtered true")

  it "knows while the filter is being typed" do
    result <- Testing.runComponent [ Type "/", Type "t" ] (showing identity)
    result.frame `shouldSatisfy` contains (Pattern "typing filter \"t\"")
  where
  pocky = { title: "Pocky", description: "Munchy sticks" }
  tofu = { title: "Tofu", description: "Soybean curd" }
  mochi = { title: "Mochi", description: "Rice cakes" }
  groceryList options = options { items = [ pocky, tofu, mochi ], title = "Groceries", width = 40, height = 20 }
  groceries = List.new groceryList
  showing configure = do
    list <- List.useList (configure <<< groceryList)
    render do
      current <- get list
      pure (Tea.view (summary current))
  summary list
    | List.settingFilter list = "typing filter " <> show (List.filterValue list)
    | otherwise =
        "visible " <> show (map _.title (List.visibleItems list))
          <> " picked " <> show (_.title <$> List.selectedItem list)
          <> " at " <> show (List.index list)
          <> " filtered " <> show (List.isFiltered list)
  pressing keys list = foldl press list keys
  press :: List -> Key -> List
  press list pressed = fst (List.update (KeyPress pressed :: Event Unit) list)
