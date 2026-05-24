module Bubbles.Textarea
  ( Textarea
  , Msg
  , Options
  , new
  , update
  , handleSystem
  , view
  , value
  , focused
  , length
  , lineCount
  , line
  , width
  , height
  , focus
  , blur
  , reset
  , setValue
  , setWidth
  , setHeight
  , setCursorColumn
  , cursorStart
  , cursorEnd
  , cursorUp
  , cursorDown
  , insertString
  , blink
  , paste
  ) where

import Bubbletea (Cmd, SystemMsg)
import Data.Function.Uncurried (Fn2, runFn2)
import Data.Tuple.Nested (type (/\))
import Effect (Effect)
import Effect.Uncurried (EffectFn1, EffectFn2, runEffectFn1, runEffectFn2)
import Prim.Row (class Union)

foreign import data Textarea :: Type

foreign import data Msg :: Type

type Options =
  ( placeholder :: String
  , prompt :: String
  , charLimit :: Int
  , maxHeight :: Int
  , maxWidth :: Int
  , showLineNumbers :: Boolean
  , virtualCursor :: Boolean
  , width :: Int
  , height :: Int
  , autofocus :: Boolean
  )

foreign import newImpl :: forall r. EffectFn1 { | r } Textarea

new :: forall r r_. Union r r_ Options => { | r } -> Effect Textarea
new = runEffectFn1 newImpl

foreign import updateImpl :: Fn2 Msg Textarea (Textarea /\ Cmd Msg)

update :: Msg -> Textarea -> Textarea /\ Cmd Msg
update = runFn2 updateImpl

foreign import handleSystemImpl :: Fn2 SystemMsg Textarea (Textarea /\ Cmd Msg)

handleSystem :: SystemMsg -> Textarea -> Textarea /\ Cmd Msg
handleSystem = runFn2 handleSystemImpl

foreign import view :: Textarea -> String

foreign import value :: Textarea -> String

foreign import focused :: Textarea -> Boolean

foreign import length :: Textarea -> Int

foreign import lineCount :: Textarea -> Int

foreign import line :: Textarea -> Int

foreign import width :: Textarea -> Int

foreign import height :: Textarea -> Int

foreign import focusImpl :: EffectFn1 Textarea (Textarea /\ Cmd Msg)

focus :: Textarea -> Effect (Textarea /\ Cmd Msg)
focus = runEffectFn1 focusImpl

foreign import blurImpl :: EffectFn1 Textarea Textarea

blur :: Textarea -> Effect Textarea
blur = runEffectFn1 blurImpl

foreign import resetImpl :: EffectFn1 Textarea Textarea

reset :: Textarea -> Effect Textarea
reset = runEffectFn1 resetImpl

foreign import setValueImpl :: EffectFn2 String Textarea Textarea

setValue :: String -> Textarea -> Effect Textarea
setValue = runEffectFn2 setValueImpl

foreign import setWidthImpl :: EffectFn2 Int Textarea Textarea

setWidth :: Int -> Textarea -> Effect Textarea
setWidth = runEffectFn2 setWidthImpl

foreign import setHeightImpl :: EffectFn2 Int Textarea Textarea

setHeight :: Int -> Textarea -> Effect Textarea
setHeight = runEffectFn2 setHeightImpl

foreign import setCursorColumnImpl :: EffectFn2 Int Textarea Textarea

setCursorColumn :: Int -> Textarea -> Effect Textarea
setCursorColumn = runEffectFn2 setCursorColumnImpl

foreign import cursorStartImpl :: EffectFn1 Textarea Textarea

cursorStart :: Textarea -> Effect Textarea
cursorStart = runEffectFn1 cursorStartImpl

foreign import cursorEndImpl :: EffectFn1 Textarea Textarea

cursorEnd :: Textarea -> Effect Textarea
cursorEnd = runEffectFn1 cursorEndImpl

foreign import cursorUpImpl :: EffectFn1 Textarea Textarea

cursorUp :: Textarea -> Effect Textarea
cursorUp = runEffectFn1 cursorUpImpl

foreign import cursorDownImpl :: EffectFn1 Textarea Textarea

cursorDown :: Textarea -> Effect Textarea
cursorDown = runEffectFn1 cursorDownImpl

foreign import insertStringImpl :: EffectFn2 String Textarea Textarea

insertString :: String -> Textarea -> Effect Textarea
insertString = runEffectFn2 insertStringImpl

foreign import blink :: Cmd Msg

foreign import paste :: Cmd Msg
