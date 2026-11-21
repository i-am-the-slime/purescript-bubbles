module Test.Bubbles.StopwatchSpec (spec) where

import Prelude

import Bubbles.Stopwatch as Stopwatch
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
spec = describe "Bubbles.Stopwatch" do
  it "starts at zero, stopped" do
    let stopwatch = Stopwatch.new identity
    Stopwatch.view stopwatch `shouldEqual` "0s"
    Stopwatch.running stopwatch `shouldEqual` false
    Stopwatch.elapsed stopwatch `shouldEqual` Milliseconds 0.0

  it "counts up once started" do
    result <- Testing.runComponent [ Wait (Milliseconds 350.0) ] (watching identity)
    result.frame `shouldSatisfy` contains (Pattern "running")
    result.frame `shouldSatisfy` (not <<< contains (Pattern "elapsed 0s"))

  it "stops and resets" do
    result <- Testing.runComponent [ Wait (Milliseconds 250.0), Type "s", Type "r" ] (watching identity)
    result.frame `shouldSatisfy` contains (Pattern "elapsed 0s stopped")
  where
  watching configure = do
    stopwatch <- Stopwatch.useStopwatch (configure <<< _ { interval = Milliseconds 100.0 })
    useKey [ Char 's' ] (get stopwatch >>= Stopwatch.toggle >>> command)
    useKey [ Char 'r' ] (get stopwatch >>= Stopwatch.reset >>> command)
    render do
      current <- get stopwatch
      pure (Tea.view ("elapsed " <> Stopwatch.view current <> if Stopwatch.running current then " running" else " stopped"))
