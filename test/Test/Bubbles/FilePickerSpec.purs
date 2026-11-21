module Test.Bubbles.FilePickerSpec (spec) where

import Prelude

import Bubbles.FilePicker (FilePicker)
import Bubbles.FilePicker as FilePicker
import Bubbletea (App, Cmd, Event(..))
import Bubbletea as Tea
import Bubbletea.Hooks (get, render)
import Bubbletea.Key (KeyCode(..), key)
import Bubbletea.Testing (Step(..))
import Bubbletea.Testing as Testing
import Data.Maybe (Maybe(..), maybe)
import Data.String (Pattern(..), contains)
import Data.Tuple.Nested (type (/\), (/\))
import Effect.Class (liftEffect)
import Test.Files (tempDir)
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual, shouldSatisfy)

type Picking = { picker :: FilePicker, picked :: Maybe String, refused :: Maybe String }

spec :: Spec Unit
spec = describe "Bubbles.FilePicker" do
  it "lists the directory, directories first" do
    dir <- tempDir files # liftEffect
    result <- Testing.runComponent [] (browsing dir identity)
    result.frame `shouldSatisfy` contains (Pattern "nested")
    result.frame `shouldSatisfy` contains (Pattern "apple.txt")
    result.frame `shouldSatisfy` contains (Pattern ("at " <> dir <> "/nested\n"))

  it "picks a file with enter" do
    dir <- tempDir files # liftEffect
    result <- Testing.runComponent [ Press (key Down), Press (key Enter) ] (browsing dir identity)
    result.frame `shouldSatisfy` contains (Pattern ("picked (Just \"" <> dir <> "/apple.txt\")"))

  it "opens directories and goes back" do
    dir <- tempDir files # liftEffect
    inside <- Testing.runComponent [ Press (key Enter) ] (browsing dir identity)
    inside.frame `shouldSatisfy` contains (Pattern "inner.md")
    inside.frame `shouldSatisfy` contains (Pattern ("in " <> dir <> "/nested\n"))
    back <- Testing.runComponent [ Press (key Enter), Press (key Left) ] (browsing dir identity)
    back.frame `shouldSatisfy` contains (Pattern ("in " <> dir <> "\n"))

  it "only picks the allowed types" do
    dir <- tempDir files # liftEffect
    result <- Testing.runComponent [ Press (key Down), Press (key Enter) ] (browsing dir _ { allowedTypes = [ ".md" ] })
    result.frame `shouldSatisfy` contains (Pattern "picked Nothing")

  it "tells the update which event picked a file" do
    dir <- tempDir files # liftEffect
    result <- Testing.run [ Press (key Down), Press (key Down), Press (key Enter) ] (picking dir)
    result.model.picked `shouldEqual` Just (dir <> "/banana.txt")
    result.model.refused `shouldEqual` Nothing

  it "tells the update which event tried to pick a file it doesn't allow" do
    dir <- tempDir files # liftEffect
    result <- Testing.run [ Press (key Down), Press (key Enter) ] (picking dir)
    result.model.refused `shouldEqual` Just (dir <> "/apple.txt")

  it "shows a fixed number of rows" do
    dir <- tempDir files # liftEffect
    result <- Testing.runComponent [] (browsing dir _ { height = 1 })
    result.frame `shouldSatisfy` (not <<< contains (Pattern "banana.txt"))
  where
  files = [ "apple.txt", "banana.txt", "nested/inner.md" ]

  browsing dir configure = do
    picker <- FilePicker.useFilePicker (configure <<< _ { currentDirectory = dir })
    render do
      current <- get picker
      pure $ Tea.view $
        FilePicker.view current
          <> "\nin " <> FilePicker.currentDirectory current
          <> "\nat " <> FilePicker.highlightedPath current
          <> "\npicked " <> show (FilePicker.path current)

  picking :: String -> App Picking Unit
  picking dir = do
    let picker = FilePicker.new _ { currentDirectory = dir, allowedTypes = [ "banana.txt" ] }
    { init: { picker, picked: Nothing, refused: Nothing } /\ FilePicker.init picker
    , update: pick
    , view: \model -> Tea.view (FilePicker.view model.picker)
    }

  pick :: Event Unit -> Picking -> Picking /\ Cmd Unit
  pick event model = do
    let picker /\ cmd = FilePicker.update event model.picker
    let picked = maybe model.picked Just (FilePicker.didSelectFile event picker)
    let refused = maybe model.refused Just (FilePicker.didSelectDisabledFile event picker)
    model { picker = picker, picked = picked, refused = refused } /\ cmd
