-- | A window onto text that's taller or wider than the screen.
-- |
-- |     pager = Viewport.new _ { width = 80, height = 20, content = longText }
-- |
-- | Hand it the events you don't handle yourself: it scrolls with the arrow
-- | keys, `j`/`k`, page up and down, `u`/`d`, and the mouse wheel.
module Bubbles.Viewport
  ( Viewport
  , Options
  , new
  , update
  , view
  , useViewport
  , content
  , setContent
  , width
  , height
  , setWidth
  , setHeight
  , yOffset
  , setYOffset
  , xOffset
  , setXOffset
  , scrollUp
  , scrollDown
  , scrollLeft
  , scrollRight
  , pageUp
  , pageDown
  , halfPageUp
  , halfPageDown
  , gotoTop
  , gotoBottom
  , atTop
  , atBottom
  , scrollPercent
  , totalLineCount
  , visibleLineCount
  ) where

import Prelude

import Bubbletea (Cmd, Event, NativeCmd, NativeMsg, fromNative, toNative)
import Bubbletea.Hooks (Hooks, State, useModel)
import Data.Tuple.Nested (type (/\), (/\))

foreign import data Viewport :: Type

type Options =
  { width :: Int
  , height :: Int
  , content :: String
  -- | Wrap long lines instead of scrolling sideways.
  , softWrap :: Boolean
  -- | Scroll with the mouse wheel; turn on `Tea.mouse` in your view too.
  , mouseWheel :: Boolean
  }

defaults :: Options
defaults = { width: 80, height: 24, content: "", softWrap: false, mouseWheel: true }

new :: (Options -> Options) -> Viewport
new configure = do
  let options = configure defaults
  newImpl options.width options.height options.content options.softWrap options.mouseWheel
foreign import newImpl :: Int -> Int -> String -> Boolean -> Boolean -> Viewport

update :: forall msg. Event msg -> Viewport -> Viewport /\ Cmd msg
update event viewport = updateImpl (toNative event) viewport # fromStepped
foreign import updateImpl :: NativeMsg -> Viewport -> Stepped

-- | The viewport after a step, and the command the step asks for.
type Stepped = { model :: Viewport, cmd :: NativeCmd }

fromStepped :: forall msg. Stepped -> Viewport /\ Cmd msg
fromStepped { model, cmd } = model /\ fromNative cmd

view :: Viewport -> String
view = viewImpl
foreign import viewImpl :: Viewport -> String

-- | A viewport as a hook. It gets every event.
useViewport :: (Options -> Options) -> Hooks (State Viewport)
useViewport configure = useModel (new configure) update

content :: Viewport -> String
content = contentImpl
foreign import contentImpl :: Viewport -> String

-- | Replace the text. It stays scrolled where it was, unless that's past the end.
setContent :: String -> Viewport -> Viewport
setContent = setContentImpl
foreign import setContentImpl :: String -> Viewport -> Viewport

width :: Viewport -> Int
width = widthImpl
foreign import widthImpl :: Viewport -> Int

height :: Viewport -> Int
height = heightImpl
foreign import heightImpl :: Viewport -> Int

setWidth :: Int -> Viewport -> Viewport
setWidth = setWidthImpl
foreign import setWidthImpl :: Int -> Viewport -> Viewport

setHeight :: Int -> Viewport -> Viewport
setHeight = setHeightImpl
foreign import setHeightImpl :: Int -> Viewport -> Viewport

-- | How many lines it's scrolled down.
yOffset :: Viewport -> Int
yOffset = yOffsetImpl
foreign import yOffsetImpl :: Viewport -> Int

setYOffset :: Int -> Viewport -> Viewport
setYOffset = setYOffsetImpl
foreign import setYOffsetImpl :: Int -> Viewport -> Viewport

-- | How many columns it's scrolled right.
xOffset :: Viewport -> Int
xOffset = xOffsetImpl
foreign import xOffsetImpl :: Viewport -> Int

setXOffset :: Int -> Viewport -> Viewport
setXOffset = setXOffsetImpl
foreign import setXOffsetImpl :: Int -> Viewport -> Viewport

-- | `scrollDown 3` moves the text up by three lines.
scrollUp :: Int -> Viewport -> Viewport
scrollUp = scrollUpImpl
foreign import scrollUpImpl :: Int -> Viewport -> Viewport

scrollDown :: Int -> Viewport -> Viewport
scrollDown = scrollDownImpl
foreign import scrollDownImpl :: Int -> Viewport -> Viewport

scrollLeft :: Int -> Viewport -> Viewport
scrollLeft = scrollLeftImpl
foreign import scrollLeftImpl :: Int -> Viewport -> Viewport

scrollRight :: Int -> Viewport -> Viewport
scrollRight = scrollRightImpl
foreign import scrollRightImpl :: Int -> Viewport -> Viewport

pageUp :: Viewport -> Viewport
pageUp = pageUpImpl
foreign import pageUpImpl :: Viewport -> Viewport

pageDown :: Viewport -> Viewport
pageDown = pageDownImpl
foreign import pageDownImpl :: Viewport -> Viewport

halfPageUp :: Viewport -> Viewport
halfPageUp = halfPageUpImpl
foreign import halfPageUpImpl :: Viewport -> Viewport

halfPageDown :: Viewport -> Viewport
halfPageDown = halfPageDownImpl
foreign import halfPageDownImpl :: Viewport -> Viewport

gotoTop :: Viewport -> Viewport
gotoTop = gotoTopImpl
foreign import gotoTopImpl :: Viewport -> Viewport

gotoBottom :: Viewport -> Viewport
gotoBottom = gotoBottomImpl
foreign import gotoBottomImpl :: Viewport -> Viewport

atTop :: Viewport -> Boolean
atTop = atTopImpl
foreign import atTopImpl :: Viewport -> Boolean

atBottom :: Viewport -> Boolean
atBottom = atBottomImpl
foreign import atBottomImpl :: Viewport -> Boolean

-- | How far down it's scrolled, from `0.0` to `1.0`.
scrollPercent :: Viewport -> Number
scrollPercent = scrollPercentImpl
foreign import scrollPercentImpl :: Viewport -> Number

totalLineCount :: Viewport -> Int
totalLineCount = totalLineCountImpl
foreign import totalLineCountImpl :: Viewport -> Int

visibleLineCount :: Viewport -> Int
visibleLineCount = visibleLineCountImpl
foreign import visibleLineCountImpl :: Viewport -> Int
