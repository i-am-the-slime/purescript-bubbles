module Test.Bubbles.ProgressSpec (spec) where

import Prelude

import Bubbles.Progress as Progress
import Bubbletea as Tea
import Bubbletea.Hooks (command, get, render, set, useKey)
import Bubbletea.Key (KeyCode(..))
import Bubbletea.Testing (Step(..))
import Bubbletea.Testing as Testing
import Data.String (Pattern(..), contains)
import Data.Time.Duration (Milliseconds(..))
import Data.Tuple (fst)
import Data.Tuple.Nested (type (/\), (/\))
import Lipgloss as L
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual, shouldSatisfy)

spec :: Spec Unit
spec = describe "Bubbles.Progress" do
  it "draws a fixed percentage" do
    Tea.stripAnsi (Progress.viewAs 0.5 bar) `shouldEqual` "#####-----  50%"

  it "leaves out the percentage" do
    Tea.stripAnsi (Progress.viewAs 1.0 (Progress.new _ { width = 4, showPercentage = false, full = "#" })) `shouldEqual` "####"

  it "takes colors" do
    Tea.stripAnsi (Progress.viewAs 0.3 (Progress.new _ { colors = [ L.color "#FF7CCB", L.color "#FDFF8C" ], width = 10 })) `shouldSatisfy` contains (Pattern "30%")

  it "sets its target before it gets there" do
    let target = fst (Progress.setPercent 0.8 bar :: _ /\ Tea.Cmd Unit)
    Progress.percent target `shouldEqual` 0.8
    Progress.animating target `shouldEqual` true
    Tea.stripAnsi (Progress.view target) `shouldEqual` "----------   0%"
    Progress.percent (fst (Progress.incrPercent 0.5 target :: _ /\ Tea.Cmd Unit)) `shouldEqual` 1.0

  it "animates to the target" do
    result <- Testing.runComponent [ Type "g", Wait (Milliseconds 1500.0) ] do
      progress <- Progress.useProgress _ { width = 15, full = "#", empty = "-" }
      useKey [ Char 'g' ] do
        current <- get progress
        let next /\ cmd = Progress.setPercent 0.5 current
        set progress next
        command cmd
      render do
        current <- get progress
        pure (Tea.view (Progress.view current <> if Progress.animating current then " moving" else " still"))
    result.frame `shouldSatisfy` contains (Pattern "#####-----  50% still")
  where
  bar = Progress.new _ { width = 15, full = "#", empty = "-" }
