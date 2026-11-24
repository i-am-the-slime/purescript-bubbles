-- | A one-line text field.
-- |
-- |     input = TextInput.new _ { placeholder = "Pikachu", focused = true }
-- |
-- | In `update`, hand it the events you don't handle yourself:
-- |
-- |     _ -> do
-- |       let input /\ cmd = TextInput.update event model.input
-- |       model { input = input } /\ cmd
module Bubbles.TextInput
  ( TextInput
  , Options
  , new
  , update
  , view
  , blink
  , value
  , setValue
  , focused
  , focus
  , blur
  , reset
  , position
  , setCursor
  , currentSuggestion
  , useTextInput
  ) where

import Prelude

import Bubbletea (Cmd, Event, NativeCmd, NativeMsg, fromNative, toNative)
import Bubbletea.Hooks (Hooks, State, useCommand, useModel)
import Data.Tuple.Nested (type (/\), (/\))

foreign import data TextInput :: Type

type Options =
  { placeholder :: String
  , prompt :: String
  -- | `0` for no limit.
  , charLimit :: Int
  -- | `0` to grow with the text.
  , width :: Int
  , focused :: Boolean
  -- | Show `*` for every character.
  , password :: Boolean
  -- | Completions to offer while typing: tab accepts one.
  , suggestions :: Array String
  }

defaults :: Options
defaults =
  { placeholder: ""
  , prompt: "> "
  , charLimit: 0
  , width: 0
  , focused: false
  , password: false
  , suggestions: []
  }

new :: (Options -> Options) -> TextInput
new configure = do
  let options = configure defaults
  newImpl options.placeholder options.prompt options.charLimit options.width options.focused options.password options.suggestions

foreign import newImpl :: String -> String -> Int -> Int -> Boolean -> Boolean -> Array String -> TextInput

update :: forall msg. Event msg -> TextInput -> TextInput /\ Cmd msg
update event input = updateImpl (toNative event) input # fromStepped

foreign import updateImpl :: NativeMsg -> TextInput -> Stepped

-- | The field after a step, and the command the step asks for.
type Stepped = { model :: TextInput, cmd :: NativeCmd }

fromStepped :: forall msg. Stepped -> TextInput /\ Cmd msg
fromStepped { model, cmd } = model /\ fromNative cmd

view :: TextInput -> String
view = viewImpl

foreign import viewImpl :: TextInput -> String

-- | Start the cursor blinking. Put it in your `init`.
blink :: forall msg. Cmd msg
blink = fromNative blinkImpl

foreign import blinkImpl :: NativeCmd

value :: TextInput -> String
value = valueImpl

foreign import valueImpl :: TextInput -> String

setValue :: String -> TextInput -> TextInput
setValue = setValueImpl

foreign import setValueImpl :: String -> TextInput -> TextInput

focused :: TextInput -> Boolean
focused = focusedImpl

foreign import focusedImpl :: TextInput -> Boolean

-- | Take the keyboard; the command starts the cursor blinking.
focus :: forall msg. TextInput -> TextInput /\ Cmd msg
focus input = focusImpl input # fromStepped

foreign import focusImpl :: TextInput -> Stepped

blur :: TextInput -> TextInput
blur = blurImpl

foreign import blurImpl :: TextInput -> TextInput

-- | Empty it.
reset :: TextInput -> TextInput
reset = resetImpl

foreign import resetImpl :: TextInput -> TextInput

-- | Where the cursor is, in characters.
position :: TextInput -> Int
position = positionImpl

foreign import positionImpl :: TextInput -> Int

setCursor :: Int -> TextInput -> TextInput
setCursor = setCursorImpl

foreign import setCursorImpl :: Int -> TextInput -> TextInput

currentSuggestion :: TextInput -> String
currentSuggestion = currentSuggestionImpl

foreign import currentSuggestionImpl :: TextInput -> String

-- | A text field as a hook. It gets every event.
useTextInput :: (Options -> Options) -> Hooks (State TextInput)
useTextInput configure = do
  useCommand blink
  useModel (new configure) update
