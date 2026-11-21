module Test.Main where

import Prelude

import Bubbles.Table as Table
import Bubbletea.Key (KeyCode(..), key)
import Bubbletea.Testing (Step(..))
import Bubbletea.Testing as Test
import Data.Identity (Identity(..))
import Data.Maybe (Maybe(..))
import Data.Newtype (un)
import Data.String (Pattern(..), contains)
import Data.Time.Duration (Milliseconds(..))
import Effect (Effect)
import Effect.Aff (launchAff_)
import Effect.Class (liftEffect)
import FilePicker as FilePicker
import Help as Help
import List as List
import Paginator as Paginator
import Progress as Progress
import Spinner as Spinner
import Stopwatch as Stopwatch
import Table as TableExample
import Test.Exit (exit)
import Test.Files (tempDir)
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual, shouldSatisfy)
import Test.Spec.Reporter.Console (consoleReporter)
import Test.Spec.Runner (defaultConfig, evalSpecT)
import Test.Spec.Summary (successful)
import TextInput as TextInput
import Bubbles.TextInput as Input
import Textarea as Textarea
import Timer as Timer
import Viewport as Viewport
import Bubbles.Viewport as Pager

main :: Effect Unit
main = launchAff_ do
  results <- un Identity (evalSpecT (defaultConfig { exit = false, timeout = Just (Milliseconds 10000.0) }) [ consoleReporter ] specs)
  unless (successful results) (exit 1 # liftEffect)

specs :: Spec Unit
specs = describe "examples" do
  it "TextInput takes a Pokémon and quits on esc" do
    result <- Test.run [ Type "Mew", Press (key Enter), Press (key Esc) ] TextInput.app
    Input.value result.model.input `shouldEqual` "Mew"
    result.frame `shouldSatisfy` contains (Pattern "You picked: Mew")
    result.quit `shouldEqual` true

  it "Spinner spins until q" do
    result <- Test.runComponent [ Wait (Milliseconds 200.0), Type "q" ] Spinner.app
    result.frame `shouldSatisfy` contains (Pattern "loading…")
    result.quit `shouldEqual` true

  it "Viewport scrolls and quits" do
    result <- Test.run [ ResizeTo { width: 80, height: 14 }, Type "jjj", Press (key PgDown), Type "q" ] Viewport.app
    Pager.yOffset result.model.pager `shouldEqual` 13
    result.frame `shouldSatisfy` contains (Pattern "line 14 of")
    result.quit `shouldEqual` true

  it "Progress fills up by itself" do
    result <- Test.runComponent [ Wait (Milliseconds 4000.0) ] Progress.app
    result.frame `shouldSatisfy` contains (Pattern "100%")
    result.frame `shouldSatisfy` contains (Pattern "Done!")

  it "Stopwatch runs, stops and resets" do
    running <- Test.runComponent [ Wait (Milliseconds 300.0) ] Stopwatch.app
    running.frame `shouldSatisfy` contains (Pattern "s stop")
    reset <- Test.runComponent [ Wait (Milliseconds 300.0), Type "s", Type "r", Type "q" ] Stopwatch.app
    reset.frame `shouldSatisfy` contains (Pattern "Elapsed: 0s")
    reset.frame `shouldSatisfy` contains (Pattern "s start")
    reset.quit `shouldEqual` true

  it "Timer quits once it runs out" do
    result <- Test.run [ Wait (Milliseconds 700.0) ] (Timer.app (Milliseconds 300.0))
    result.quit `shouldEqual` true

  it "Timer pauses" do
    result <- Test.run [ Type "s", Wait (Milliseconds 300.0) ] (Timer.app (Milliseconds 10000.0))
    result.frame `shouldSatisfy` contains (Pattern "Paused at")
    result.quit `shouldEqual` false

  it "Table picks a city" do
    result <- Test.run [ Type "jj", Press (key Enter) ] TableExample.app
    result.model.picked `shouldEqual` Just [ "3", "Shanghai", "China", "28,516,904" ]
    result.frame `shouldSatisfy` contains (Pattern "Picked: 3, Shanghai")

  it "Table ignores the keys once blurred" do
    result <- Test.run [ Press (key Esc), Type "jj" ] TableExample.app
    Table.cursor result.model.table `shouldEqual` 0

  it "List filters and picks" do
    result <- Test.run [ Type "/", Type "tof", Press (key Enter), Press (key Enter) ] List.app
    result.model.picked `shouldEqual` Just "Tofu"
    result.frame `shouldSatisfy` contains (Pattern "Picked: Tofu")

  it "List quits on q" do
    result <- Test.run [ Type "q" ] List.app
    result.quit `shouldEqual` true

  it "Textarea writes lines" do
    result <- Test.runComponent [ Type "roses", Press (key Enter), Type "violets", Press (key Esc) ] Textarea.app
    result.frame `shouldSatisfy` contains (Pattern "2 lines, 13 characters")
    result.quit `shouldEqual` true

  it "Help toggles the full help" do
    short <- Test.runComponent [ Press (key Up) ] Help.app
    short.frame `shouldSatisfy` contains (Pattern "You pressed: up")
    short.frame `shouldSatisfy` contains (Pattern "↑/k move up • ↓/j move down")
    full <- Test.runComponent [ Type "?" ] Help.app
    full.frame `shouldSatisfy` (not <<< contains (Pattern "•"))
    full.frame `shouldSatisfy` contains (Pattern "→/l move right")
    quit <- Test.runComponent [ Type "q" ] Help.app
    quit.quit `shouldEqual` true

  it "Paginator pages through the items" do
    result <- Test.run [ Type "ll", Press (key Right), Press (key Left) ] Paginator.app
    result.frame `shouldSatisfy` contains (Pattern "Item 21")
    result.frame `shouldSatisfy` (not <<< contains (Pattern "Item 31"))

  it "FilePicker picks the files it allows" do
    dir <- tempDir [ "notes.md", "photo.png" ] # liftEffect
    picked <- Test.run [ Press (key Enter) ] (FilePicker.app dir)
    picked.model.picked `shouldEqual` Just (dir <> "/notes.md")
    picked.frame `shouldSatisfy` contains (Pattern "Picked: ")
    refused <- Test.run [ Press (key Down), Press (key Enter), Type "q" ] (FilePicker.app dir)
    refused.model.refused `shouldEqual` Just (dir <> "/photo.png")
    refused.frame `shouldSatisfy` contains (Pattern "is not a .md or .purs file")
    refused.quit `shouldEqual` true
