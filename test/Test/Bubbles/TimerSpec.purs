module Test.Bubbles.TimerSpec (spec) where

import Prelude

import Bubbles.Timer as Timer
import Bubbletea as Tea
import Bubbletea.Hooks (command, get, render, useKey)
import Bubbletea.Key (KeyCode(..))
import Bubbletea.Testing (Step(..))
import Bubbletea.Testing as Testing
import Data.String (Pattern(..), contains)
import Data.Time.Duration (Milliseconds(..))
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual, shouldSatisfy)

spec :: Spec Unit
spec = describe "Bubbles.Timer" do
  it "starts at its timeout" do
    let timer = Timer.new _ { timeout = Milliseconds 5000.0 }
    Timer.view timer `shouldEqual` "5s"
    Timer.remaining timer `shouldEqual` Milliseconds 5000.0
    Timer.timedout timer `shouldEqual` false

  it "counts down and times out" do
    result <- Testing.runComponent [ Wait (Milliseconds 600.0) ] (counting (Milliseconds 300.0))
    result.frame `shouldSatisfy` contains (Pattern "left 0s timed out")

  it "pauses" do
    result <- Testing.runComponent [ Type "s", Wait (Milliseconds 300.0) ] (counting (Milliseconds 10000.0))
    result.frame `shouldSatisfy` contains (Pattern "paused")
  where
  counting timeout = do
    timer <- Timer.useTimer _ { timeout = timeout, interval = Milliseconds 100.0 }
    useKey [ Char 's' ] (get timer >>= Timer.toggle >>> command)
    render do
      current <- get timer
      pure (Tea.view ("left " <> Timer.view current <> status current))
  status timer
    | Timer.timedout timer = " timed out"
    | Timer.running timer = " running"
    | otherwise = " paused"
