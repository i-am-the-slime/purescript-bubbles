module Bubbles.TextInput
  ( TextInput
  , Msg
  , Options
  , new
  , update
  , handleSystem
  , view
  , value
  , focused
  , position
  , focus
  , blur
  , reset
  , setValue
  , setWidth
  , setCursor
  , cursorStart
  , cursorEnd
  , setSuggestions
  , currentSuggestion
  , availableSuggestions
  , blink
  ) where

import Bubbletea (Cmd, SystemMsg)
import Bubbletea.Hookable (class Hookable)
import Data.Function.Uncurried (Fn2, runFn2)
import Data.Tuple.Nested (type (/\))
import Effect (Effect)
import Effect.Uncurried (EffectFn1, EffectFn2, runEffectFn1, runEffectFn2)
import Prim.Row (class Union)

instance Hookable TextInput Msg where
  hookUpdate = update
  hookHandleSystem = handleSystem
  hookView = view

foreign import data TextInput :: Type

-- | TextInput's own message type. Opaque from PureScript; parents wrap it in
-- | their own variant (e.g. `data AppMsg = TextInputMsg TextInput.Msg | …`).
foreign import data Msg :: Type

type Options =
  ( placeholder :: String
  , prompt :: String
  , charLimit :: Int
  , width :: Int
  , autofocus :: Boolean
  , showSuggestions :: Boolean
  , suggestions :: Array String
  )

foreign import newImpl :: forall r. EffectFn1 { | r } TextInput

new :: forall r r_. Union r r_ Options => { | r } -> Effect TextInput
new = runEffectFn1 newImpl

foreign import updateImpl :: Fn2 Msg TextInput (TextInput /\ Cmd Msg)

update :: Msg -> TextInput -> TextInput /\ Cmd Msg
update = runFn2 updateImpl

-- | Forward a `SystemMsg` (KeyPress, Paste, etc.) into the textinput's own
-- | Update. Use this from your parent `update` for keys you don't intercept,
-- | so the textinput sees typed characters and editing keys.
foreign import handleSystemImpl :: Fn2 SystemMsg TextInput (TextInput /\ Cmd Msg)

handleSystem :: SystemMsg -> TextInput -> TextInput /\ Cmd Msg
handleSystem = runFn2 handleSystemImpl

foreign import view :: TextInput -> String

foreign import value :: TextInput -> String

foreign import focused :: TextInput -> Boolean

foreign import position :: TextInput -> Int

foreign import currentSuggestion :: TextInput -> String

foreign import availableSuggestions :: TextInput -> Array String

foreign import focusImpl :: EffectFn1 TextInput (TextInput /\ Cmd Msg)

focus :: TextInput -> Effect (TextInput /\ Cmd Msg)
focus = runEffectFn1 focusImpl

foreign import blurImpl :: EffectFn1 TextInput TextInput

blur :: TextInput -> Effect TextInput
blur = runEffectFn1 blurImpl

foreign import resetImpl :: EffectFn1 TextInput TextInput

reset :: TextInput -> Effect TextInput
reset = runEffectFn1 resetImpl

foreign import setValueImpl :: EffectFn2 String TextInput TextInput

setValue :: String -> TextInput -> Effect TextInput
setValue = runEffectFn2 setValueImpl

foreign import setWidthImpl :: EffectFn2 Int TextInput TextInput

setWidth :: Int -> TextInput -> Effect TextInput
setWidth = runEffectFn2 setWidthImpl

foreign import setCursorImpl :: EffectFn2 Int TextInput TextInput

setCursor :: Int -> TextInput -> Effect TextInput
setCursor = runEffectFn2 setCursorImpl

foreign import cursorStartImpl :: EffectFn1 TextInput TextInput

cursorStart :: TextInput -> Effect TextInput
cursorStart = runEffectFn1 cursorStartImpl

foreign import cursorEndImpl :: EffectFn1 TextInput TextInput

cursorEnd :: TextInput -> Effect TextInput
cursorEnd = runEffectFn1 cursorEndImpl

foreign import setSuggestionsImpl :: EffectFn2 (Array String) TextInput TextInput

setSuggestions :: Array String -> TextInput -> Effect TextInput
setSuggestions = runEffectFn2 setSuggestionsImpl

-- | Initial cursor-blink command. Send this from `init` to start the cursor
-- | blinking before the user has typed anything.
foreign import blink :: Cmd Msg
