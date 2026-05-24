module Main where

import Prelude

import Bubbletea as Tea
import Bubbletea.Key as Key
import Bubbletea.Key (Binding)
import Bubbles.Help (Help)
import Bubbles.Help as Help
import Data.Either (Either(..))
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)

type Model = { help :: Help, showAll :: Boolean }

data Msg = Noop

up :: Binding
up = Key.withHelp "↑/k" "move up" (Key.binding { runes: [], texts: [ "up", "k" ] })

down :: Binding
down = Key.withHelp "↓/j" "move down" (Key.binding { runes: [], texts: [ "down", "j" ] })

left :: Binding
left = Key.withHelp "←/h" "page left" (Key.binding { runes: [], texts: [ "left", "h" ] })

right :: Binding
right = Key.withHelp "→/l" "page right" (Key.binding { runes: [], texts: [ "right", "l" ] })

quitB :: Binding
quitB = Key.withHelp "q" "quit" (Key.binding { runes: [ Tea.keyEsc ], texts: [ "ctrl+c", "q" ] })

helpB :: Binding
helpB = Key.withHelp "?" "toggle help" (Key.binding { runes: [], texts: [ "?" ] })

shortBindings :: Array Binding
shortBindings = [ up, down, helpB, quitB ]

fullBindings :: Array (Array Binding)
fullBindings = [ [ up, down ], [ left, right ], [ helpB, quitB ] ]

update :: Model -> Either Tea.SystemMsg Msg -> Model /\ Tea.Cmd Msg
update model = case _ of
  Right Noop -> model /\ Tea.none
  Left sys -> case sys of
    Tea.KeyPress key
      | Key.matches quitB key -> model /\ Tea.quit
      | Key.matches helpB key -> model { showAll = not model.showAll } /\ Tea.none
    _ -> model /\ Tea.none

view :: Model -> Tea.ViewSpec
view model = Tea.defaultView $
  "\n  Help demo (press ? for full help, q to quit)\n\n  " <> body <> "\n"
  where
  body = if model.showAll
    then Help.fullHelpView fullBindings model.help
    else Help.shortHelpView shortBindings model.help

main :: Effect Unit
main = do
  help <- Help.new { width: 80 }
  program <- Tea.newProgram
    { init: { help, showAll: false } /\ Tea.none
    , update
    , view
    , options: Tea.defaultOptions
    }
  _ <- Tea.runProgram program
  pure unit
