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

update :: forall msg. Event msg -> Textarea -> Textarea /\ Cmd msg
update event textarea = updateImpl (\next cmd -> next /\ fromNative cmd) (toNative event) textarea

view :: Textarea -> String
view = viewImpl

-- | Start the cursor blinking. Put it in your `init`.
blink :: forall msg. Cmd msg
blink = fromNative blinkImpl

-- | A text area as a hook. It gets every event.
useTextarea :: (Options -> Options) -> Hooks (State Textarea)
useTextarea configure = do
  useCommand blink
  useModel (new configure) update

value :: Textarea -> String
value = valueImpl

-- | Replace the text; the cursor goes to the end.
setValue :: String -> Textarea -> Textarea
setValue = setValueImpl

-- | Type this at the cursor.
insertString :: String -> Textarea -> Textarea
insertString = insertStringImpl

focused :: Textarea -> Boolean
focused = focusedImpl

-- | Take the keyboard; the command starts the cursor blinking.
focus :: forall msg. Textarea -> Textarea /\ Cmd msg
focus textarea = focusImpl (\next cmd -> next /\ fromNative cmd) textarea

blur :: Textarea -> Textarea
blur = blurImpl

-- | Empty it.
reset :: Textarea -> Textarea
reset = resetImpl

-- | The cursor's line, from `0`.
line :: Textarea -> Int
line = lineImpl

-- | The cursor's column, from `0`.
column :: Textarea -> Int
column = columnImpl

lineCount :: Textarea -> Int
lineCount = lineCountImpl

-- | How many characters there are, counting line breaks.
length :: Textarea -> Int
length = lengthImpl

-- | To the start of the line.
cursorStart :: Textarea -> Textarea
cursorStart = cursorStartImpl

-- | To the end of the line.
cursorEnd :: Textarea -> Textarea
cursorEnd = cursorEndImpl

cursorUp :: Textarea -> Textarea
cursorUp = cursorUpImpl

cursorDown :: Textarea -> Textarea
cursorDown = cursorDownImpl

setCursorColumn :: Int -> Textarea -> Textarea
setCursorColumn = setCursorColumnImpl

-- | To the very start of the text.
moveToBegin :: Textarea -> Textarea
moveToBegin = moveToBeginImpl

-- | To the very end of the text.
moveToEnd :: Textarea -> Textarea
moveToEnd = moveToEndImpl

width :: Textarea -> Int
width = widthImpl

setWidth :: Int -> Textarea -> Textarea
setWidth = setWidthImpl

height :: Textarea -> Int
height = heightImpl

setHeight :: Int -> Textarea -> Textarea
setHeight = setHeightImpl

foreign import newImpl :: String -> String -> Int -> Int -> Int -> Boolean -> Boolean -> Textarea
foreign import updateImpl :: forall r. (Textarea -> NativeCmd -> r) -> NativeMsg -> Textarea -> r
foreign import viewImpl :: Textarea -> String
foreign import blinkImpl :: NativeCmd
foreign import valueImpl :: Textarea -> String
foreign import setValueImpl :: String -> Textarea -> Textarea
foreign import insertStringImpl :: String -> Textarea -> Textarea
foreign import focusedImpl :: Textarea -> Boolean
foreign import focusImpl :: forall r. (Textarea -> NativeCmd -> r) -> Textarea -> r
foreign import blurImpl :: Textarea -> Textarea
foreign import resetImpl :: Textarea -> Textarea
foreign import lineImpl :: Textarea -> Int
foreign import columnImpl :: Textarea -> Int
foreign import lineCountImpl :: Textarea -> Int
foreign import lengthImpl :: Textarea -> Int
foreign import cursorStartImpl :: Textarea -> Textarea
foreign import cursorEndImpl :: Textarea -> Textarea
foreign import cursorUpImpl :: Textarea -> Textarea
foreign import cursorDownImpl :: Textarea -> Textarea
foreign import setCursorColumnImpl :: Int -> Textarea -> Textarea
foreign import moveToBeginImpl :: Textarea -> Textarea
foreign import moveToEndImpl :: Textarea -> Textarea
foreign import widthImpl :: Textarea -> Int
foreign import setWidthImpl :: Int -> Textarea -> Textarea
foreign import heightImpl :: Textarea -> Int
foreign import setHeightImpl :: Int -> Textarea -> Textarea
