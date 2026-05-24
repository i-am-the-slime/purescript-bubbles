module Bubbles.List
  ( List
  , Msg
  , Item
  , Options
  , new
  , update
  , handleSystem
  , view
  , items
  , selectedItem
  , index
  , cursor
  , filterValue
  , isFiltered
  , settingFilter
  , width
  , height
  , setItems
  , insertItem
  , removeItem
  , select
  , resetSelected
  , resetFilter
  , cursorUp
  , cursorDown
  , prevPage
  , nextPage
  , setWidth
  , setHeight
  , setSize
  , setShowTitle
  , setShowFilter
  , setShowStatusBar
  , setShowPagination
  , setShowHelp
  , setFilteringEnabled
  , setTitle
  , newStatusMessage
  , startSpinner
  , stopSpinner
  , toggleSpinner
  ) where

import Bubbletea (Cmd, SystemMsg)
import Data.Function.Uncurried (Fn2, runFn2)
import Data.Maybe (Maybe(..))
import Data.Tuple.Nested (type (/\))
import Effect (Effect)
import Effect.Uncurried (EffectFn1, EffectFn2, EffectFn3, runEffectFn1, runEffectFn2, runEffectFn3)

foreign import data List :: Type

foreign import data Msg :: Type

-- | A list item. `filterValue` is what user input is matched against; pass
-- | `title` again if you have nothing better.
type Item =
  { title :: String
  , description :: String
  , filterValue :: String
  }

type Options =
  ( title :: String
  , showTitle :: Boolean
  , showFilter :: Boolean
  , showStatusBar :: Boolean
  , showPagination :: Boolean
  , showHelp :: Boolean
  , filteringEnabled :: Boolean
  )

foreign import newImpl :: EffectFn3 (Array Item) Int Int List

-- | `new items width height`. Mutate with the setters below after creation
-- | to apply Options.
new :: Array Item -> Int -> Int -> Effect List
new = runEffectFn3 newImpl

foreign import updateImpl :: Fn2 Msg List (List /\ Cmd Msg)

update :: Msg -> List -> List /\ Cmd Msg
update = runFn2 updateImpl

foreign import handleSystemImpl :: Fn2 SystemMsg List (List /\ Cmd Msg)

handleSystem :: SystemMsg -> List -> List /\ Cmd Msg
handleSystem = runFn2 handleSystemImpl

foreign import view :: List -> String

foreign import items :: List -> Array Item

foreign import selectedItemImpl :: List -> { hasItem :: Boolean, item :: Item }

selectedItem :: List -> Maybe Item
selectedItem l = case selectedItemImpl l of
  { hasItem: true, item } -> Just item
  _ -> Nothing

foreign import index :: List -> Int

foreign import cursor :: List -> Int

foreign import filterValue :: List -> String

foreign import isFiltered :: List -> Boolean

foreign import settingFilter :: List -> Boolean

foreign import width :: List -> Int

foreign import height :: List -> Int

foreign import setItemsImpl :: EffectFn2 (Array Item) List (List /\ Cmd Msg)

setItems :: Array Item -> List -> Effect (List /\ Cmd Msg)
setItems = runEffectFn2 setItemsImpl

foreign import insertItemImpl :: EffectFn3 Int Item List (List /\ Cmd Msg)

insertItem :: Int -> Item -> List -> Effect (List /\ Cmd Msg)
insertItem = runEffectFn3 insertItemImpl

foreign import removeItemImpl :: EffectFn2 Int List List

removeItem :: Int -> List -> Effect List
removeItem = runEffectFn2 removeItemImpl

foreign import selectImpl :: EffectFn2 Int List List

select :: Int -> List -> Effect List
select = runEffectFn2 selectImpl

foreign import resetSelectedImpl :: EffectFn1 List List

resetSelected :: List -> Effect List
resetSelected = runEffectFn1 resetSelectedImpl

foreign import resetFilterImpl :: EffectFn1 List List

resetFilter :: List -> Effect List
resetFilter = runEffectFn1 resetFilterImpl

foreign import cursorUpImpl :: EffectFn1 List List

cursorUp :: List -> Effect List
cursorUp = runEffectFn1 cursorUpImpl

foreign import cursorDownImpl :: EffectFn1 List List

cursorDown :: List -> Effect List
cursorDown = runEffectFn1 cursorDownImpl

foreign import prevPageImpl :: EffectFn1 List List

prevPage :: List -> Effect List
prevPage = runEffectFn1 prevPageImpl

foreign import nextPageImpl :: EffectFn1 List List

nextPage :: List -> Effect List
nextPage = runEffectFn1 nextPageImpl

foreign import setWidthImpl :: EffectFn2 Int List List

setWidth :: Int -> List -> Effect List
setWidth = runEffectFn2 setWidthImpl

foreign import setHeightImpl :: EffectFn2 Int List List

setHeight :: Int -> List -> Effect List
setHeight = runEffectFn2 setHeightImpl

foreign import setSizeImpl :: EffectFn3 Int Int List List

setSize :: Int -> Int -> List -> Effect List
setSize = runEffectFn3 setSizeImpl

foreign import setShowTitleImpl :: EffectFn2 Boolean List List

setShowTitle :: Boolean -> List -> Effect List
setShowTitle = runEffectFn2 setShowTitleImpl

foreign import setShowFilterImpl :: EffectFn2 Boolean List List

setShowFilter :: Boolean -> List -> Effect List
setShowFilter = runEffectFn2 setShowFilterImpl

foreign import setShowStatusBarImpl :: EffectFn2 Boolean List List

setShowStatusBar :: Boolean -> List -> Effect List
setShowStatusBar = runEffectFn2 setShowStatusBarImpl

foreign import setShowPaginationImpl :: EffectFn2 Boolean List List

setShowPagination :: Boolean -> List -> Effect List
setShowPagination = runEffectFn2 setShowPaginationImpl

foreign import setShowHelpImpl :: EffectFn2 Boolean List List

setShowHelp :: Boolean -> List -> Effect List
setShowHelp = runEffectFn2 setShowHelpImpl

foreign import setFilteringEnabledImpl :: EffectFn2 Boolean List List

setFilteringEnabled :: Boolean -> List -> Effect List
setFilteringEnabled = runEffectFn2 setFilteringEnabledImpl

foreign import setTitleImpl :: EffectFn2 String List List

setTitle :: String -> List -> Effect List
setTitle = runEffectFn2 setTitleImpl

foreign import newStatusMessageImpl :: EffectFn2 String List (List /\ Cmd Msg)

newStatusMessage :: String -> List -> Effect (List /\ Cmd Msg)
newStatusMessage = runEffectFn2 newStatusMessageImpl

foreign import startSpinnerImpl :: EffectFn1 List (List /\ Cmd Msg)

startSpinner :: List -> Effect (List /\ Cmd Msg)
startSpinner = runEffectFn1 startSpinnerImpl

foreign import stopSpinnerImpl :: EffectFn1 List List

stopSpinner :: List -> Effect List
stopSpinner = runEffectFn1 stopSpinnerImpl

foreign import toggleSpinnerImpl :: EffectFn1 List (List /\ Cmd Msg)

toggleSpinner :: List -> Effect (List /\ Cmd Msg)
toggleSpinner = runEffectFn1 toggleSpinnerImpl
