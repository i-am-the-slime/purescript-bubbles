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

update :: forall msg. Event msg -> Table -> Table /\ Cmd msg
update event table = updateImpl (\next cmd -> next /\ fromNative cmd) (toNative event) table

view :: Table -> String
view = viewImpl

-- | A table as a hook. It gets every event.
useTable :: (Options -> Options) -> Hooks (State Table)
useTable configure = useModel (new configure) update

-- | `Nothing` when there are no rows.
selectedRow :: Table -> Maybe Row
selectedRow = selectedRowImpl Nothing Just

-- | The selected row's index.
cursor :: Table -> Int
cursor = cursorImpl

setCursor :: Int -> Table -> Table
setCursor = setCursorImpl

rows :: Table -> Array Row
rows = rowsImpl

setRows :: Array Row -> Table -> Table
setRows = setRowsImpl

columns :: Table -> Array Column
columns table = zipWith { title: _, width: _ } (columnTitlesImpl table) (columnWidthsImpl table)

setColumns :: Array Column -> Table -> Table
setColumns cs = setColumnsImpl (map _.title cs) (map _.width cs)

focused :: Table -> Boolean
focused = focusedImpl

focus :: Table -> Table
focus = focusImpl

blur :: Table -> Table
blur = blurImpl

-- | Move the selection up this many rows.
moveUp :: Int -> Table -> Table
moveUp = moveUpImpl

moveDown :: Int -> Table -> Table
moveDown = moveDownImpl

gotoTop :: Table -> Table
gotoTop = gotoTopImpl

gotoBottom :: Table -> Table
gotoBottom = gotoBottomImpl

width :: Table -> Int
width = widthImpl

setWidth :: Int -> Table -> Table
setWidth = setWidthImpl

height :: Table -> Int
height = heightImpl

setHeight :: Int -> Table -> Table
setHeight = setHeightImpl

-- | Bold, with a space either side.
foreign import defaultHeaderStyle :: Style
-- | A space either side.
foreign import defaultCellStyle :: Style
-- | Bold and pink.
foreign import defaultSelectedStyle :: Style

foreign import newImpl :: Array String -> Array Int -> Array Row -> Int -> Int -> Boolean -> Style -> Style -> Style -> Table
foreign import updateImpl :: forall r. (Table -> NativeCmd -> r) -> NativeMsg -> Table -> r
foreign import viewImpl :: Table -> String
foreign import selectedRowImpl :: forall r. r -> (Row -> r) -> Table -> r
foreign import cursorImpl :: Table -> Int
foreign import setCursorImpl :: Int -> Table -> Table
foreign import rowsImpl :: Table -> Array Row
foreign import setRowsImpl :: Array Row -> Table -> Table
foreign import columnTitlesImpl :: Table -> Array String
foreign import columnWidthsImpl :: Table -> Array Int
foreign import setColumnsImpl :: Array String -> Array Int -> Table -> Table
foreign import focusedImpl :: Table -> Boolean
foreign import focusImpl :: Table -> Table
foreign import blurImpl :: Table -> Table
foreign import moveUpImpl :: Int -> Table -> Table
foreign import moveDownImpl :: Int -> Table -> Table
foreign import gotoTopImpl :: Table -> Table
foreign import gotoBottomImpl :: Table -> Table
foreign import widthImpl :: Table -> Int
foreign import setWidthImpl :: Int -> Table -> Table
foreign import heightImpl :: Table -> Int
foreign import setHeightImpl :: Int -> Table -> Table
