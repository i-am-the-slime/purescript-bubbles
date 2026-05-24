module Bubbles.Table
  ( Table
  , Msg
  , Column
  , Row
  , Options
  , new
  , update
  , handleSystem
  , view
  , helpView
  , focused
  , focus
  , blur
  , width
  , height
  , cursor
  , selectedRow
  , rows
  , columns
  , setRows
  , setColumns
  , setWidth
  , setHeight
  , setCursor
  , moveUp
  , moveDown
  , gotoTop
  , gotoBottom
  , fromValues
  ) where

import Bubbletea (Cmd, SystemMsg)
import Data.Function.Uncurried (Fn2, runFn2)
import Data.Maybe (Maybe(..))
import Data.Tuple.Nested (type (/\))
import Effect (Effect)
import Effect.Uncurried (EffectFn1, EffectFn2, EffectFn3, runEffectFn1, runEffectFn2, runEffectFn3)
import Prim.Row (class Union)

foreign import data Table :: Type

foreign import data Msg :: Type

type Column = { title :: String, width :: Int }

type Row = Array String

type Options =
  ( width :: Int
  , height :: Int
  , focus :: Boolean
  , columns :: Array Column
  , rows :: Array Row
  )

foreign import newImpl :: forall r. EffectFn1 { | r } Table

new :: forall r r_. Union r r_ Options => { | r } -> Effect Table
new = runEffectFn1 newImpl

foreign import updateImpl :: Fn2 Msg Table (Table /\ Cmd Msg)

update :: Msg -> Table -> Table /\ Cmd Msg
update = runFn2 updateImpl

foreign import handleSystemImpl :: Fn2 SystemMsg Table (Table /\ Cmd Msg)

handleSystem :: SystemMsg -> Table -> Table /\ Cmd Msg
handleSystem = runFn2 handleSystemImpl

foreign import view :: Table -> String

foreign import helpView :: Table -> String

foreign import focused :: Table -> Boolean

foreign import focusImpl :: EffectFn1 Table Table

focus :: Table -> Effect Table
focus = runEffectFn1 focusImpl

foreign import blurImpl :: EffectFn1 Table Table

blur :: Table -> Effect Table
blur = runEffectFn1 blurImpl

foreign import width :: Table -> Int

foreign import height :: Table -> Int

foreign import cursor :: Table -> Int

foreign import selectedRowImpl :: Table -> { hasRow :: Boolean, row :: Row }

selectedRow :: Table -> Maybe Row
selectedRow t = case selectedRowImpl t of
  { hasRow: true, row } -> Just row
  _ -> Nothing

foreign import rows :: Table -> Array Row

foreign import columns :: Table -> Array Column

foreign import setRowsImpl :: EffectFn2 (Array Row) Table Table

setRows :: Array Row -> Table -> Effect Table
setRows = runEffectFn2 setRowsImpl

foreign import setColumnsImpl :: EffectFn2 (Array Column) Table Table

setColumns :: Array Column -> Table -> Effect Table
setColumns = runEffectFn2 setColumnsImpl

foreign import setWidthImpl :: EffectFn2 Int Table Table

setWidth :: Int -> Table -> Effect Table
setWidth = runEffectFn2 setWidthImpl

foreign import setHeightImpl :: EffectFn2 Int Table Table

setHeight :: Int -> Table -> Effect Table
setHeight = runEffectFn2 setHeightImpl

foreign import setCursorImpl :: EffectFn2 Int Table Table

setCursor :: Int -> Table -> Effect Table
setCursor = runEffectFn2 setCursorImpl

foreign import moveUpImpl :: EffectFn2 Int Table Table

moveUp :: Int -> Table -> Effect Table
moveUp = runEffectFn2 moveUpImpl

foreign import moveDownImpl :: EffectFn2 Int Table Table

moveDown :: Int -> Table -> Effect Table
moveDown = runEffectFn2 moveDownImpl

foreign import gotoTopImpl :: EffectFn1 Table Table

gotoTop :: Table -> Effect Table
gotoTop = runEffectFn1 gotoTopImpl

foreign import gotoBottomImpl :: EffectFn1 Table Table

gotoBottom :: Table -> Effect Table
gotoBottom = runEffectFn1 gotoBottomImpl

foreign import fromValuesImpl :: EffectFn3 String String Table Table

fromValues :: String -> String -> Table -> Effect Table
fromValues = runEffectFn3 fromValuesImpl
