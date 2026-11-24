-- | Rows and columns, one row selected.
-- |
-- |     cities = Table.new _
-- |       { columns = [ { title: "City", width: 12 }, { title: "Country", width: 10 } ]
-- |       , rows = [ [ "Tokyo", "Japan" ], [ "Delhi", "India" ] ]
-- |       , height = 10
-- |       , focused = true
-- |       }
-- |
-- | Hand it the events you don't handle yourself: while focused it moves with
-- | `↑`/`↓`, `j`/`k`, page up and down, `g`/`G`. Ask `Table.selectedRow` which
-- | row is selected.
module Bubbles.Table
  ( Table
  , Options
  , Column
  , Row
  , new
  , update
  , view
  , useTable
  , selectedRow
  , cursor
  , setCursor
  , rows
  , setRows
  , columns
  , setColumns
  , focused
  , focus
  , blur
  , moveUp
  , moveDown
  , gotoTop
  , gotoBottom
  , width
  , setWidth
  , height
  , setHeight
  , defaultHeaderStyle
  , defaultCellStyle
  , defaultSelectedStyle
  ) where

import Prelude

import Bubbletea (Cmd, Event, NativeCmd, NativeMsg, fromNative, toNative)
import Bubbletea.Hooks (Hooks, State, useModel)
import Data.Array (zipWith)
import Data.Maybe (Maybe(..))
import Data.Tuple.Nested (type (/\), (/\))
import Lipgloss (Style)

foreign import data Table :: Type

type Column = { title :: String, width :: Int }

type Row = Array String

type Options =
  { columns :: Array Column
  , rows :: Array Row
  -- | `0` to fit the columns.
  , width :: Int
  -- | Including the header.
  , height :: Int
  -- | Only a focused table moves with the keys.
  , focused :: Boolean
  , headerStyle :: Style
  , cellStyle :: Style
  , selectedStyle :: Style
  }

defaults :: Options
defaults =
  { columns: []
  , rows: []
  , width: 0
  , height: 20
  , focused: false
  , headerStyle: defaultHeaderStyle
  , cellStyle: defaultCellStyle
  , selectedStyle: defaultSelectedStyle
  }

new :: (Options -> Options) -> Table
new configure = do
  let o = configure defaults
  newImpl (map _.title o.columns) (map _.width o.columns) o.rows o.width o.height o.focused o.headerStyle o.cellStyle o.selectedStyle
foreign import newImpl :: Array String -> Array Int -> Array Row -> Int -> Int -> Boolean -> Style -> Style -> Style -> Table

update :: forall msg. Event msg -> Table -> Table /\ Cmd msg
update event table = updateImpl (toNative event) table # fromStepped
foreign import updateImpl :: NativeMsg -> Table -> Stepped

-- | The table after a step, and the command the step asks for.
type Stepped = { model :: Table, cmd :: NativeCmd }

fromStepped :: forall msg. Stepped -> Table /\ Cmd msg
fromStepped { model, cmd } = model /\ fromNative cmd

view :: Table -> String
view = viewImpl
foreign import viewImpl :: Table -> String

-- | A table as a hook. It gets every event.
useTable :: (Options -> Options) -> Hooks (State Table)
useTable configure = useModel (new configure) update

-- | `Nothing` when there are no rows.
selectedRow :: Table -> Maybe Row
selectedRow = selectedRowImpl Nothing Just
foreign import selectedRowImpl :: forall r. r -> (Row -> r) -> Table -> r

-- | The selected row's index.
cursor :: Table -> Int
cursor = cursorImpl
foreign import cursorImpl :: Table -> Int

setCursor :: Int -> Table -> Table
setCursor = setCursorImpl
foreign import setCursorImpl :: Int -> Table -> Table

rows :: Table -> Array Row
rows = rowsImpl
foreign import rowsImpl :: Table -> Array Row

setRows :: Array Row -> Table -> Table
setRows = setRowsImpl
foreign import setRowsImpl :: Array Row -> Table -> Table

columns :: Table -> Array Column
columns table = zipWith { title: _, width: _ } (columnTitlesImpl table) (columnWidthsImpl table)
foreign import columnTitlesImpl :: Table -> Array String
foreign import columnWidthsImpl :: Table -> Array Int

setColumns :: Array Column -> Table -> Table
setColumns cs = setColumnsImpl (map _.title cs) (map _.width cs)
foreign import setColumnsImpl :: Array String -> Array Int -> Table -> Table

focused :: Table -> Boolean
focused = focusedImpl
foreign import focusedImpl :: Table -> Boolean

focus :: Table -> Table
focus = focusImpl
foreign import focusImpl :: Table -> Table

blur :: Table -> Table
blur = blurImpl
foreign import blurImpl :: Table -> Table

-- | Move the selection up this many rows.
moveUp :: Int -> Table -> Table
moveUp = moveUpImpl
foreign import moveUpImpl :: Int -> Table -> Table

moveDown :: Int -> Table -> Table
moveDown = moveDownImpl
foreign import moveDownImpl :: Int -> Table -> Table

gotoTop :: Table -> Table
gotoTop = gotoTopImpl
foreign import gotoTopImpl :: Table -> Table

gotoBottom :: Table -> Table
gotoBottom = gotoBottomImpl
foreign import gotoBottomImpl :: Table -> Table

width :: Table -> Int
width = widthImpl
foreign import widthImpl :: Table -> Int

setWidth :: Int -> Table -> Table
setWidth = setWidthImpl
foreign import setWidthImpl :: Int -> Table -> Table

height :: Table -> Int
height = heightImpl
foreign import heightImpl :: Table -> Int

setHeight :: Int -> Table -> Table
setHeight = setHeightImpl
foreign import setHeightImpl :: Int -> Table -> Table

-- | Bold, with a space either side.
foreign import defaultHeaderStyle :: Style
-- | A space either side.
foreign import defaultCellStyle :: Style
-- | Bold and pink.
foreign import defaultSelectedStyle :: Style
