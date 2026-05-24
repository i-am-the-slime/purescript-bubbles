module Main where

import Prelude

import Bubbletea as Tea
import Bubbletea.Key as Key
import Bubbles.Spinner (Spinner)
import Bubbles.Spinner as Spinner
import Data.Either (Either(..))
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)
import Lipgloss as L

type Model = { spinner :: Spinner }

data Msg = SpinnerMsg Spinner.Msg

update :: Model -> Either Tea.SystemMsg Msg -> Model /\ Tea.Cmd Msg
update model = case _ of
  Right (SpinnerMsg sm) ->
    let
      newSpinner /\ cmd = Spinner.update sm model.spinner
    in
      model { spinner = newSpinner } /\ map SpinnerMsg cmd
  Left (Tea.KeyPress key)
    | Key.matches quit key -> model /\ Tea.quit
  _ -> model /\ Tea.none
  where
  quit = Key.binding { runes: [ Tea.keyEnter, Tea.keyEsc ], texts: [ "q" ] }

view :: Model -> Tea.ViewSpec
view model = Tea.defaultView (" " <> Spinner.view model.spinner <> "  loading…  (q to quit)\n")

main :: Effect Unit
main = do
  baseStyle <- L.newStyle
  let style = baseStyle # L.foreground (L.color "205")
  spinner <- Spinner.new { spinner: Spinner.dot, style }
  program <- Tea.newProgram
    { init: { spinner } /\ map SpinnerMsg (Spinner.tick spinner)
    , update
    , view
    , options: Tea.defaultOptions
    }
  _ <- Tea.runProgram program
  pure unit
