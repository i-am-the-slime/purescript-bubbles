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

update :: forall msg. Event msg -> Viewport -> Viewport /\ Cmd msg
update event viewport = updateImpl (\next cmd -> next /\ fromNative cmd) (toNative event) viewport

view :: Viewport -> String
view = viewImpl

-- | A viewport as a hook. It gets every event.
useViewport :: (Options -> Options) -> Hooks (State Viewport)
useViewport configure = useModel (new configure) update

content :: Viewport -> String
content = contentImpl

-- | Replace the text. It stays scrolled where it was, unless that's past the end.
setContent :: String -> Viewport -> Viewport
setContent = setContentImpl

width :: Viewport -> Int
width = widthImpl

height :: Viewport -> Int
height = heightImpl

setWidth :: Int -> Viewport -> Viewport
setWidth = setWidthImpl

setHeight :: Int -> Viewport -> Viewport
setHeight = setHeightImpl

-- | How many lines it's scrolled down.
yOffset :: Viewport -> Int
yOffset = yOffsetImpl

setYOffset :: Int -> Viewport -> Viewport
setYOffset = setYOffsetImpl

-- | How many columns it's scrolled right.
xOffset :: Viewport -> Int
xOffset = xOffsetImpl

setXOffset :: Int -> Viewport -> Viewport
setXOffset = setXOffsetImpl

-- | `scrollDown 3` moves the text up by three lines.
scrollUp :: Int -> Viewport -> Viewport
scrollUp = scrollUpImpl

scrollDown :: Int -> Viewport -> Viewport
scrollDown = scrollDownImpl

scrollLeft :: Int -> Viewport -> Viewport
scrollLeft = scrollLeftImpl

scrollRight :: Int -> Viewport -> Viewport
scrollRight = scrollRightImpl

pageUp :: Viewport -> Viewport
pageUp = pageUpImpl

pageDown :: Viewport -> Viewport
pageDown = pageDownImpl

halfPageUp :: Viewport -> Viewport
halfPageUp = halfPageUpImpl

halfPageDown :: Viewport -> Viewport
halfPageDown = halfPageDownImpl

gotoTop :: Viewport -> Viewport
gotoTop = gotoTopImpl

gotoBottom :: Viewport -> Viewport
gotoBottom = gotoBottomImpl

atTop :: Viewport -> Boolean
atTop = atTopImpl

atBottom :: Viewport -> Boolean
atBottom = atBottomImpl

-- | How far down it's scrolled, from `0.0` to `1.0`.
scrollPercent :: Viewport -> Number
scrollPercent = scrollPercentImpl

totalLineCount :: Viewport -> Int
totalLineCount = totalLineCountImpl

visibleLineCount :: Viewport -> Int
visibleLineCount = visibleLineCountImpl

foreign import newImpl :: Int -> Int -> String -> Boolean -> Boolean -> Viewport
foreign import updateImpl :: forall r. (Viewport -> NativeCmd -> r) -> NativeMsg -> Viewport -> r
foreign import viewImpl :: Viewport -> String
foreign import contentImpl :: Viewport -> String
foreign import setContentImpl :: String -> Viewport -> Viewport
foreign import widthImpl :: Viewport -> Int
foreign import heightImpl :: Viewport -> Int
foreign import setWidthImpl :: Int -> Viewport -> Viewport
foreign import setHeightImpl :: Int -> Viewport -> Viewport
foreign import yOffsetImpl :: Viewport -> Int
foreign import setYOffsetImpl :: Int -> Viewport -> Viewport
foreign import xOffsetImpl :: Viewport -> Int
foreign import setXOffsetImpl :: Int -> Viewport -> Viewport
foreign import scrollUpImpl :: Int -> Viewport -> Viewport
foreign import scrollDownImpl :: Int -> Viewport -> Viewport
foreign import scrollLeftImpl :: Int -> Viewport -> Viewport
foreign import scrollRightImpl :: Int -> Viewport -> Viewport
foreign import pageUpImpl :: Viewport -> Viewport
foreign import pageDownImpl :: Viewport -> Viewport
foreign import halfPageUpImpl :: Viewport -> Viewport
foreign import halfPageDownImpl :: Viewport -> Viewport
foreign import gotoTopImpl :: Viewport -> Viewport
foreign import gotoBottomImpl :: Viewport -> Viewport
foreign import atTopImpl :: Viewport -> Boolean
foreign import atBottomImpl :: Viewport -> Boolean
foreign import scrollPercentImpl :: Viewport -> Number
foreign import totalLineCountImpl :: Viewport -> Int
foreign import visibleLineCountImpl :: Viewport -> Int
