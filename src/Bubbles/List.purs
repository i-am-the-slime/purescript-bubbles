-- | A list to pick from, with paging, fuzzy filtering, a status bar and help.
-- |
-- |     groceries = List.new _
-- |       { items = [ { title: "Pocky", description: "Munchy sticks" }, { title: "Tofu", description: "Soybean curd" } ]
-- |       , title = "Groceries"
-- |       , width = 40
-- |       , height = 14
-- |       }
-- |
-- | Hand it every event: it moves with `↑`/`↓`, `j`/`k`, pages with `←`/`→`,
-- | filters on `/` and shows all its keys on `?`. Filtering runs as a command,
-- | so its results arrive as `Native` events. `q` and `esc` quit unless you
-- | turn off `quitKeys`; while `List.settingFilter` is on, leave the keys to it.
module Bubbles.List
  ( List
  , Item
  , Options
  , new
  , update
  , view
  , useList
  , selectedItem
  , index
  , select
  , cursorUp
  , cursorDown
  , nextPage
  , prevPage
  , items
  , visibleItems
  , setItems
  , insertItem
  , removeItem
  , title
  , setTitle
  , settingFilter
  , isFiltered
  , filterValue
  , resetFilter
  , newStatusMessage
  , startSpinner
  , stopSpinner
  , width
  , height
  , setSize
  ) where

import Prelude

import Bubbletea (Cmd, Event, NativeCmd, NativeMsg, fromNative, toNative)
import Bubbletea.Hooks (Hooks, State, useModel)
import Data.Array (zipWith)
import Data.Maybe (Maybe(..))
import Data.Tuple.Nested (type (/\), (/\))

foreign import data List :: Type

-- | Filtering matches the title.
type Item = { title :: String, description :: String }

type Options =
  { items :: Array Item
  , title :: String
  , width :: Int
  , height :: Int
  -- | A second line under every title.
  , showDescription :: Boolean
  -- | Filter with `/`.
  , filtering :: Boolean
  , showTitle :: Boolean
  , showStatusBar :: Boolean
  , showPagination :: Boolean
  , showHelp :: Boolean
  -- | Quit on `q`, `esc` and `ctrl+c`.
  , quitKeys :: Boolean
  }

defaults :: Options
defaults =
  { items: []
  , title: "List"
  , width: 80
  , height: 24
  , showDescription: true
  , filtering: true
  , showTitle: true
  , showStatusBar: true
  , showPagination: true
  , showHelp: true
  , quitKeys: true
  }

new :: (Options -> Options) -> List
new configure = do
  let o = configure defaults
  newImpl (map _.title o.items) (map _.description o.items) o.title o.width o.height o.showDescription o.filtering o.showTitle o.showStatusBar o.showPagination o.showHelp o.quitKeys

update :: forall msg. Event msg -> List -> List /\ Cmd msg
update event list = updateImpl answer (toNative event) list

view :: List -> String
view = viewImpl

-- | A list as a hook. It gets every event.
useList :: (Options -> Options) -> Hooks (State List)
useList configure = useModel (new configure) update

-- | `Nothing` when nothing's left after filtering.
selectedItem :: List -> Maybe Item
selectedItem = selectedItemImpl Nothing \t d -> Just { title: t, description: d }

-- | Where the selected item is in `items`, filtered or not.
index :: List -> Int
index = indexImpl

-- | Select the item at this index of the visible items.
select :: Int -> List -> List
select = selectImpl

cursorUp :: List -> List
cursorUp = cursorUpImpl

cursorDown :: List -> List
cursorDown = cursorDownImpl

nextPage :: List -> List
nextPage = nextPageImpl

prevPage :: List -> List
prevPage = prevPageImpl

-- | All of them.
items :: List -> Array Item
items list = zipWith { title: _, description: _ } (itemTitlesImpl list) (itemDescriptionsImpl list)

-- | What's left after filtering.
visibleItems :: List -> Array Item
visibleItems list = zipWith { title: _, description: _ } (visibleTitlesImpl list) (visibleDescriptionsImpl list)

-- | Replace the items. If a filter is on, the command filters them again.
setItems :: forall msg. Array Item -> List -> List /\ Cmd msg
setItems replacement list = setItemsImpl answer (map _.title replacement) (map _.description replacement) list

insertItem :: forall msg. Int -> Item -> List -> List /\ Cmd msg
insertItem at item list = insertItemImpl answer at item.title item.description list

removeItem :: Int -> List -> List
removeItem = removeItemImpl

title :: List -> String
title = titleImpl

setTitle :: String -> List -> List
setTitle = setTitleImpl

-- | Whether the user is typing a filter.
settingFilter :: List -> Boolean
settingFilter = settingFilterImpl

-- | Whether a filter is applied.
isFiltered :: List -> Boolean
isFiltered = isFilteredImpl

filterValue :: List -> String
filterValue = filterValueImpl

resetFilter :: List -> List
resetFilter = resetFilterImpl

-- | Show a message in the status bar for a second.
newStatusMessage :: forall msg. String -> List -> List /\ Cmd msg
newStatusMessage message list = newStatusMessageImpl answer message list

-- | Spin next to the title, like while loading more items.
startSpinner :: forall msg. List -> List /\ Cmd msg
startSpinner list = startSpinnerImpl answer list

stopSpinner :: List -> List
stopSpinner = stopSpinnerImpl

width :: List -> Int
width = widthImpl

height :: List -> Int
height = heightImpl

setSize :: Int -> Int -> List -> List
setSize = setSizeImpl

answer :: forall msg. List -> NativeCmd -> List /\ Cmd msg
answer next cmd = next /\ fromNative cmd

foreign import newImpl :: Array String -> Array String -> String -> Int -> Int -> Boolean -> Boolean -> Boolean -> Boolean -> Boolean -> Boolean -> Boolean -> List
foreign import updateImpl :: forall r. (List -> NativeCmd -> r) -> NativeMsg -> List -> r
foreign import viewImpl :: List -> String
foreign import selectedItemImpl :: forall r. r -> (String -> String -> r) -> List -> r
foreign import indexImpl :: List -> Int
foreign import selectImpl :: Int -> List -> List
foreign import cursorUpImpl :: List -> List
foreign import cursorDownImpl :: List -> List
foreign import nextPageImpl :: List -> List
foreign import prevPageImpl :: List -> List
foreign import itemTitlesImpl :: List -> Array String
foreign import itemDescriptionsImpl :: List -> Array String
foreign import visibleTitlesImpl :: List -> Array String
foreign import visibleDescriptionsImpl :: List -> Array String
foreign import setItemsImpl :: forall r. (List -> NativeCmd -> r) -> Array String -> Array String -> List -> r
foreign import insertItemImpl :: forall r. (List -> NativeCmd -> r) -> Int -> String -> String -> List -> r
foreign import removeItemImpl :: Int -> List -> List
foreign import titleImpl :: List -> String
foreign import setTitleImpl :: String -> List -> List
foreign import settingFilterImpl :: List -> Boolean
foreign import isFilteredImpl :: List -> Boolean
foreign import filterValueImpl :: List -> String
foreign import resetFilterImpl :: List -> List
foreign import newStatusMessageImpl :: forall r. (List -> NativeCmd -> r) -> String -> List -> r
foreign import startSpinnerImpl :: forall r. (List -> NativeCmd -> r) -> List -> r
foreign import stopSpinnerImpl :: List -> List
foreign import widthImpl :: List -> Int
foreign import heightImpl :: List -> Int
foreign import setSizeImpl :: Int -> Int -> List -> List
