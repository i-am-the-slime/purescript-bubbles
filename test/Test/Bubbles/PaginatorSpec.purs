module Test.Bubbles.PaginatorSpec (spec) where

import Prelude

import Bubbles.Paginator (Kind(..), Paginator)
import Bubbles.Paginator as Paginator
import Bubbletea (Event(..))
import Bubbletea as Tea
import Bubbletea.Hooks (get, render)
import Bubbletea.Key (Key, KeyCode(..), key)
import Bubbletea.Key as Key
import Bubbletea.Testing (Step(..))
import Bubbletea.Testing as Testing
import Data.Array (foldl, range)
import Data.String (Pattern(..), contains)
import Data.Tuple (fst)
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual, shouldSatisfy)

spec :: Spec Unit
spec = describe "Bubbles.Paginator" do
  it "works out the pages from the items" do
    Paginator.totalPages pages `shouldEqual` 3
    Paginator.view pages `shouldEqual` "1/3"

  it "turns pages with the arrow keys and h/l, and stops at the ends" do
    Paginator.page (pressing [ key Right, Key.char 'l', Key.char 'l' ] pages) `shouldEqual` 2
    Paginator.page (pressing [ key Right, Key.char 'h', key Left ] pages) `shouldEqual` 0

  it "slices out the current page" do
    Paginator.slice items pages `shouldEqual` range 1 10
    Paginator.slice items (Paginator.setPage 2 pages) `shouldEqual` range 21 25
    Paginator.sliceBounds 25 (Paginator.nextPage pages) `shouldEqual` { start: 10, end: 20 }
    Paginator.itemsOnPage 25 (Paginator.setPage 2 pages) `shouldEqual` 5

  it "knows its ends" do
    Paginator.onFirstPage pages `shouldEqual` true
    Paginator.onLastPage (Paginator.setPage 2 pages) `shouldEqual` true
    Paginator.page (Paginator.setPage 9 pages) `shouldEqual` 2

  it "shows dots" do
    Paginator.view (Paginator.nextPage (Paginator.new _ { totalPages = 3, kind = Dots })) `shouldEqual` "○•○"

  it "follows a changing number of items" do
    Paginator.totalPages (Paginator.setItemCount 95 pages) `shouldEqual` 10
    Paginator.totalPages (Paginator.setTotalPages 4 pages) `shouldEqual` 4

  it "works as a hook" do
    result <- Testing.runComponent [ Type "ll" ] do
      paginator <- Paginator.usePaginator _ { perPage = 10, itemCount = 25 }
      render do
        current <- get paginator
        pure (Tea.view ("page " <> Paginator.view current))
    result.frame `shouldSatisfy` contains (Pattern "page 3/3")
  where
  items = range 1 25
  pages = Paginator.new _ { perPage = 10, itemCount = 25 }
  pressing keys paginator = foldl press paginator keys
  press :: Paginator -> Key -> Paginator
  press paginator pressed = fst (Paginator.update (KeyPress pressed :: Event Unit) paginator)
