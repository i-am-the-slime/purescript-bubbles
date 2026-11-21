module Test.Main where

import Prelude

import Data.Identity (Identity(..))
import Data.Newtype (un)
import Effect (Effect)
import Effect.Aff (launchAff_)
import Effect.Class (liftEffect)
import Test.Bubbles.FilePickerSpec as FilePickerSpec
import Test.Bubbles.HelpSpec as HelpSpec
import Test.Bubbles.ListSpec as ListSpec
import Test.Bubbles.PaginatorSpec as PaginatorSpec
import Test.Bubbles.ProgressSpec as ProgressSpec
import Test.Bubbles.SpinnerSpec as SpinnerSpec
import Test.Bubbles.StopwatchSpec as StopwatchSpec
import Test.Bubbles.TableSpec as TableSpec
import Test.Bubbles.TextareaSpec as TextareaSpec
import Test.Bubbles.TextInputSpec as TextInputSpec
import Test.Bubbles.TimerSpec as TimerSpec
import Test.Bubbles.ViewportSpec as ViewportSpec
import Test.Exit (exit)
import Test.Spec (Spec)
import Test.Spec.Reporter.Console (consoleReporter)
import Test.Spec.Runner (defaultConfig, evalSpecT)
import Test.Spec.Summary (successful)

main :: Effect Unit
main = launchAff_ do
  results <- un Identity (evalSpecT (defaultConfig { exit = false }) [ consoleReporter ] specs)
  unless (successful results) (exit 1 # liftEffect)

specs :: Spec Unit
specs = do
  TextInputSpec.spec
  SpinnerSpec.spec
  ViewportSpec.spec
  PaginatorSpec.spec
  HelpSpec.spec
  StopwatchSpec.spec
  TimerSpec.spec
  ProgressSpec.spec
  TableSpec.spec
  TextareaSpec.spec
  ListSpec.spec
  FilePickerSpec.spec
