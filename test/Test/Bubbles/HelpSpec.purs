module Test.Bubbles.HelpSpec (spec) where

import Prelude

import Bubbles.Help as Help
import Bubbletea as Tea
import Bubbletea.Hooks (get, modify, render, useKey)
import Bubbletea.Key (KeyCode(..), binding)
import Bubbletea.Testing (Step(..))
import Bubbletea.Testing as Testing
import Data.String (Pattern(..), contains)
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual, shouldSatisfy)

spec :: Spec Unit
spec = describe "Bubbles.Help" do
  it "shows the bindings on one line" do
    Tea.stripAnsi (Help.shortView [ up, quit ] help) `shouldEqual` "↑/k up • q quit"

  it "shows a column for every group" do
    let full = Tea.stripAnsi (Help.fullView [ [ up, down ], [ quit ] ] help)
    full `shouldSatisfy` contains (Pattern "↑/k up      q quit")
    full `shouldSatisfy` contains (Pattern "↓/j down")

  it "switches between the two" do
    Tea.stripAnsi (Help.view groups help) `shouldEqual` "↑/k up • ↓/j down • q quit"
    Help.showAll (Help.toggle help) `shouldEqual` true
    Tea.stripAnsi (Help.view groups (Help.toggle help)) `shouldSatisfy` contains (Pattern "\n")

  it "cuts off what doesn't fit" do
    Tea.stripAnsi (Help.view groups (Help.setWidth 20 help)) `shouldEqual` "↑/k up • ↓/j down …"

  it "takes its separators" do
    Tea.stripAnsi (Help.shortView [ up, quit ] (Help.new _ { shortSeparator = " | " })) `shouldEqual` "↑/k up | q quit"

  it "works as a hook" do
    result <- Testing.runComponent [ Type "?" ] do
      helpState <- Help.useHelp identity
      useKey [ Char '?' ] (modify helpState Help.toggle)
      render do
        current <- get helpState
        pure (Tea.view (Help.view groups current))
    result.frame `shouldSatisfy` contains (Pattern "↓/j down")
    result.frame `shouldSatisfy` (not <<< contains (Pattern "•"))
  where
  help = Help.new identity
  up = binding [ "up", "k" ] { key: "↑/k", desc: "up" }
  down = binding [ "down", "j" ] { key: "↓/j", desc: "down" }
  quit = binding [ "q" ] { key: "q", desc: "quit" }
  groups = [ [ up, down ], [ quit ] ]
