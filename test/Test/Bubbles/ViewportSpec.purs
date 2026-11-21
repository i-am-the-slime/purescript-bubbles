module Test.Bubbles.ViewportSpec (spec) where

import Prelude

import Bubbles.Viewport (Viewport)
import Bubbles.Viewport as Viewport
import Bubbletea (Event(..))
import Bubbletea as Tea
import Bubbletea.Hooks (get, render)
import Bubbletea.Key (Key, KeyCode(..), key)
import Bubbletea.Key as Key
import Bubbletea.Testing (Step(..))
import Bubbletea.Testing as Testing
import Data.Array (foldl, range)
import Data.String (Pattern(..), contains, joinWith)
import Data.Tuple (fst)
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual, shouldSatisfy)

spec :: Spec Unit
spec = describe "Bubbles.Viewport" do
  it "shows as many lines as it is high" do
    Viewport.visibleLineCount pager `shouldEqual` 5
    Viewport.totalLineCount pager `shouldEqual` 30
    Viewport.view pager `shouldSatisfy` contains (Pattern "line 5")
    Viewport.view pager `shouldSatisfy` (not <<< contains (Pattern "line 6"))

  it "scrolls with j, k and the arrow keys" do
    Viewport.yOffset (pressing [ Key.char 'j', Key.char 'j', key Down, Key.char 'k' ] pager) `shouldEqual` 2

  it "pages with page down" do
    Viewport.yOffset (pressing [ key PgDown ] pager) `shouldEqual` 5

  it "stops at the bottom" do
    let bottom = Viewport.gotoBottom pager
    Viewport.atBottom bottom `shouldEqual` true
    Viewport.yOffset bottom `shouldEqual` 25
    Viewport.yOffset (Viewport.scrollDown 3 bottom) `shouldEqual` 25
    Viewport.scrollPercent bottom `shouldEqual` 1.0
    Viewport.view bottom `shouldSatisfy` contains (Pattern "line 30")

  it "scrolls by hand" do
    Viewport.yOffset (Viewport.scrollDown 4 pager) `shouldEqual` 4
    Viewport.yOffset (Viewport.halfPageDown pager) `shouldEqual` 2
    Viewport.atTop (Viewport.gotoTop (Viewport.pageDown pager)) `shouldEqual` true

  it "takes new content and a new size" do
    let resized = Viewport.setHeight 2 (Viewport.setContent "one\ntwo\nthree" pager)
    Viewport.content resized `shouldEqual` "one\ntwo\nthree"
    Viewport.height resized `shouldEqual` 2
    Viewport.view resized `shouldSatisfy` (not <<< contains (Pattern "three"))

  it "works as a hook" do
    result <- Testing.runComponent [ Type "jjj" ] do
      viewport <- Viewport.useViewport _ { height = 5, content = text }
      render do
        current <- get viewport
        pure (Tea.view (Viewport.view current <> "\noffset " <> show (Viewport.yOffset current)))
    result.frame `shouldSatisfy` contains (Pattern "offset 3")
    result.frame `shouldSatisfy` contains (Pattern "line 4")
  where
  text = joinWith "\n" (map (\i -> "line " <> show i) (range 1 30))
  pager = Viewport.new _ { width = 20, height = 5, content = text }
  pressing keys viewport = foldl press viewport keys
  press :: Viewport -> Key -> Viewport
  press viewport pressed = fst (Viewport.update (KeyPress pressed :: Event Unit) viewport)
