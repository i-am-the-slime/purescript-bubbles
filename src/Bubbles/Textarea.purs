-- | A text field for many lines.
-- |
-- |     notes = Textarea.new _ { placeholder = "Once upon a time…", width = 60, height = 8, focused = true }
-- |
-- | Hand it the events you don't handle yourself, and put `Textarea.blink` in
-- | your `init` so the cursor blinks. Enter inserts a new line, so pick
-- | another key, like `esc` or `ctrl+s`, to finish.
module Bubbles.Textarea
  ( Textarea
  , Options
  , new
  , update
  , view
  , blink
  , useTextarea
  , value
  , setValue
  , insertString
  , focused
  , focus
  , blur
  , reset
  , line
  , column
  , lineCount
  , length
  , cursorStart
  , cursorEnd
  , cursorUp
  , cursorDown
  , setCursorColumn
  , moveToBegin
  , moveToEnd
  , width
  , setWidth
  , height
  , setHeight
  ) where

import Prelude

import Bubbletea (Cmd, Event, NativeCmd, NativeMsg, fromNative, toNative)
import Bubbletea.Hooks (Hooks, State, useCommand, useModel)
import Data.Tuple.Nested (type (/\), (/\))

foreign import data Textarea :: Type

type Options =
  { placeholder :: String
  -- | In front of every line.
  , prompt :: String
  , width :: Int
  , height :: Int
  -- | `0` for no limit.
  , charLimit :: Int
  , showLineNumbers :: Boolean
  , focused :: Boolean
  }

defaults :: Options
defaults =
  { placeholder: ""
  , prompt: "┃ "
  , width: 40
  , height: 6
  , charLimit: 0
  , showLineNumbers: true
  , focused: false
  }

new :: (Options -> Options) -> Textarea
new configure = do
  let o = configure defaults
  newImpl o.placeholder o.prompt o.width o.height o.charLimit o.showLineNumbers o.focused
foreign import newImpl :: String -> String -> Int -> Int -> Int -> Boolean -> Boolean -> Textarea

update :: forall msg. Event msg -> Textarea -> Textarea /\ Cmd msg
update event textarea = updateImpl (toNative event) textarea # fromStepped
foreign import updateImpl :: NativeMsg -> Textarea -> Stepped

-- | The text area after a step, and the command the step asks for.
type Stepped = { model :: Textarea, cmd :: NativeCmd }

fromStepped :: forall msg. Stepped -> Textarea /\ Cmd msg
fromStepped { model, cmd } = model /\ fromNative cmd

view :: Textarea -> String
view = viewImpl
foreign import viewImpl :: Textarea -> String

-- | Start the cursor blinking. Put it in your `init`.
blink :: forall msg. Cmd msg
blink = fromNative blinkImpl
foreign import blinkImpl :: NativeCmd

-- | A text area as a hook. It gets every event.
useTextarea :: (Options -> Options) -> Hooks (State Textarea)
useTextarea configure = do
  useCommand blink
  useModel (new configure) update

value :: Textarea -> String
value = valueImpl
foreign import valueImpl :: Textarea -> String

-- | Replace the text; the cursor goes to the end.
setValue :: String -> Textarea -> Textarea
setValue = setValueImpl
foreign import setValueImpl :: String -> Textarea -> Textarea

-- | Type this at the cursor.
insertString :: String -> Textarea -> Textarea
insertString = insertStringImpl
foreign import insertStringImpl :: String -> Textarea -> Textarea

focused :: Textarea -> Boolean
focused = focusedImpl
foreign import focusedImpl :: Textarea -> Boolean

-- | Take the keyboard; the command starts the cursor blinking.
focus :: forall msg. Textarea -> Textarea /\ Cmd msg
focus textarea = focusImpl textarea # fromStepped
foreign import focusImpl :: Textarea -> Stepped

blur :: Textarea -> Textarea
blur = blurImpl
foreign import blurImpl :: Textarea -> Textarea

-- | Empty it.
reset :: Textarea -> Textarea
reset = resetImpl
foreign import resetImpl :: Textarea -> Textarea

-- | The cursor's line, from `0`.
line :: Textarea -> Int
line = lineImpl
foreign import lineImpl :: Textarea -> Int

-- | The cursor's column, from `0`.
column :: Textarea -> Int
column = columnImpl
foreign import columnImpl :: Textarea -> Int

lineCount :: Textarea -> Int
lineCount = lineCountImpl
foreign import lineCountImpl :: Textarea -> Int

-- | How many characters there are, counting line breaks.
length :: Textarea -> Int
length = lengthImpl
foreign import lengthImpl :: Textarea -> Int

-- | To the start of the line.
cursorStart :: Textarea -> Textarea
cursorStart = cursorStartImpl
foreign import cursorStartImpl :: Textarea -> Textarea

-- | To the end of the line.
cursorEnd :: Textarea -> Textarea
cursorEnd = cursorEndImpl
foreign import cursorEndImpl :: Textarea -> Textarea

cursorUp :: Textarea -> Textarea
cursorUp = cursorUpImpl
foreign import cursorUpImpl :: Textarea -> Textarea

cursorDown :: Textarea -> Textarea
cursorDown = cursorDownImpl
foreign import cursorDownImpl :: Textarea -> Textarea

setCursorColumn :: Int -> Textarea -> Textarea
setCursorColumn = setCursorColumnImpl
foreign import setCursorColumnImpl :: Int -> Textarea -> Textarea

-- | To the very start of the text.
moveToBegin :: Textarea -> Textarea
moveToBegin = moveToBeginImpl
foreign import moveToBeginImpl :: Textarea -> Textarea

-- | To the very end of the text.
moveToEnd :: Textarea -> Textarea
moveToEnd = moveToEndImpl
foreign import moveToEndImpl :: Textarea -> Textarea

width :: Textarea -> Int
width = widthImpl
foreign import widthImpl :: Textarea -> Int

setWidth :: Int -> Textarea -> Textarea
setWidth = setWidthImpl
foreign import setWidthImpl :: Int -> Textarea -> Textarea

height :: Textarea -> Int
height = heightImpl
foreign import heightImpl :: Textarea -> Int

setHeight :: Int -> Textarea -> Textarea
setHeight = setHeightImpl
foreign import setHeightImpl :: Int -> Textarea -> Textarea
