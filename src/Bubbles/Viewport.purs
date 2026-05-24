module Bubbles.Viewport
  ( Viewport
  , Msg
  , Options
  , new
  , update
  , handleSystem
  , view
  , width
  , height
  , yOffset
  , atTop
  , atBottom
  , scrollPercent
  , horizontalScrollPercent
  , totalLineCount
  , visibleLineCount
  , setContent
  , setWidth
  , setHeight
  , setYOffset
  , setXOffset
  , gotoTop
  , gotoBottom
  , lineUp
  , lineDown
  , halfViewUp
  , halfViewDown
  , viewUp
  , viewDown
  , moveLeft
  , moveRight
  ) where

import Bubbletea (Cmd, SystemMsg)
import Data.Function.Uncurried (Fn2, runFn2)
import Data.Tuple.Nested (type (/\))
import Effect (Effect)
import Effect.Uncurried (EffectFn1, EffectFn2, runEffectFn1, runEffectFn2)
import Prim.Row (class Union)

foreign import data Viewport :: Type

-- | Viewport's own message type. Opaque; parents wrap in their own variant.
foreign import data Msg :: Type

type Options =
  ( width :: Int
  , height :: Int
  , softWrap :: Boolean
  , fillHeight :: Boolean
  , mouseWheelEnabled :: Boolean
  , mouseWheelDelta :: Int
  , content :: String
  )

foreign import newImpl :: forall r. EffectFn1 { | r } Viewport

new :: forall r r_. Union r r_ Options => { | r } -> Effect Viewport
new = runEffectFn1 newImpl

foreign import updateImpl :: Fn2 Msg Viewport (Viewport /\ Cmd Msg)

update :: Msg -> Viewport -> Viewport /\ Cmd Msg
update = runFn2 updateImpl

-- | Forward a `SystemMsg` (KeyPress, MouseWheel) into the viewport's own
-- | Update. Use this from your parent `update` for events you don't intercept
-- | so the viewport responds to arrow/PgUp/PgDown/j/k/h/l.
foreign import handleSystemImpl :: Fn2 SystemMsg Viewport (Viewport /\ Cmd Msg)

handleSystem :: SystemMsg -> Viewport -> Viewport /\ Cmd Msg
handleSystem = runFn2 handleSystemImpl

foreign import view :: Viewport -> String

foreign import width :: Viewport -> Int

foreign import height :: Viewport -> Int

foreign import yOffset :: Viewport -> Int

foreign import atTop :: Viewport -> Boolean

foreign import atBottom :: Viewport -> Boolean

foreign import scrollPercent :: Viewport -> Number

foreign import horizontalScrollPercent :: Viewport -> Number

foreign import totalLineCount :: Viewport -> Int

foreign import visibleLineCount :: Viewport -> Int

foreign import setContentImpl :: EffectFn2 String Viewport Viewport

setContent :: String -> Viewport -> Effect Viewport
setContent = runEffectFn2 setContentImpl

foreign import setWidthImpl :: EffectFn2 Int Viewport Viewport

setWidth :: Int -> Viewport -> Effect Viewport
setWidth = runEffectFn2 setWidthImpl

foreign import setHeightImpl :: EffectFn2 Int Viewport Viewport

setHeight :: Int -> Viewport -> Effect Viewport
setHeight = runEffectFn2 setHeightImpl

foreign import setYOffsetImpl :: EffectFn2 Int Viewport Viewport

setYOffset :: Int -> Viewport -> Effect Viewport
setYOffset = runEffectFn2 setYOffsetImpl

foreign import setXOffsetImpl :: EffectFn2 Int Viewport Viewport

setXOffset :: Int -> Viewport -> Effect Viewport
setXOffset = runEffectFn2 setXOffsetImpl

foreign import gotoTopImpl :: EffectFn1 Viewport Viewport

gotoTop :: Viewport -> Effect Viewport
gotoTop = runEffectFn1 gotoTopImpl

foreign import gotoBottomImpl :: EffectFn1 Viewport Viewport

gotoBottom :: Viewport -> Effect Viewport
gotoBottom = runEffectFn1 gotoBottomImpl

foreign import lineUpImpl :: EffectFn2 Int Viewport Viewport

lineUp :: Int -> Viewport -> Effect Viewport
lineUp = runEffectFn2 lineUpImpl

foreign import lineDownImpl :: EffectFn2 Int Viewport Viewport

lineDown :: Int -> Viewport -> Effect Viewport
lineDown = runEffectFn2 lineDownImpl

foreign import halfViewUpImpl :: EffectFn1 Viewport Viewport

halfViewUp :: Viewport -> Effect Viewport
halfViewUp = runEffectFn1 halfViewUpImpl

foreign import halfViewDownImpl :: EffectFn1 Viewport Viewport

halfViewDown :: Viewport -> Effect Viewport
halfViewDown = runEffectFn1 halfViewDownImpl

foreign import viewUpImpl :: EffectFn1 Viewport Viewport

viewUp :: Viewport -> Effect Viewport
viewUp = runEffectFn1 viewUpImpl

foreign import viewDownImpl :: EffectFn1 Viewport Viewport

viewDown :: Viewport -> Effect Viewport
viewDown = runEffectFn1 viewDownImpl

foreign import moveLeftImpl :: EffectFn2 Int Viewport Viewport

moveLeft :: Int -> Viewport -> Effect Viewport
moveLeft = runEffectFn2 moveLeftImpl

foreign import moveRightImpl :: EffectFn2 Int Viewport Viewport

moveRight :: Int -> Viewport -> Effect Viewport
moveRight = runEffectFn2 moveRightImpl
