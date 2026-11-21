module Test.Bubbles.SpinnerSpec (spec) where

import Prelude

import Bubbles.Spinner as Spinner
import Bubbletea as Tea
import Bubbletea.Hooks (get, modify, render, useEffect, useState)
import Bubbletea.Testing (Step(..))
import Bubbletea.Testing as Testing
import Data.Array (length, nub, snoc)
import Data.String (Pattern(..), contains)
import Data.Time.Duration (Milliseconds(..))
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual, shouldSatisfy)

spec :: Spec Unit
spec = describe "Bubbles.Spinner" do
  it "starts on its first frame" do
    Spinner.view (Spinner.new _ { frames = Spinner.line }) `shouldEqual` "|"

  it "moves on by itself" do
    result <- Testing.runComponent [ Wait (Milliseconds 450.0) ] do
      spinner <- Spinner.useSpinner _ { frames = Spinner.line }
      seen <- useState []
      useEffect (Spinner.view <$> get spinner) \frame -> modify seen (nub <<< flip snoc frame)
      render do
        frames <- get seen
        pure (Tea.view ("frames seen: " <> show (length frames)))
    result.frame `shouldSatisfy` contains (Pattern "frames seen: 4")
