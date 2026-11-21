-- | Pages through a long list: `2/10`, or dots.
-- |
-- |     pages = Paginator.new _ { perPage = 10, itemCount = Array.length items, kind = Paginator.Dots }
-- |     Paginator.slice items pages  -- the items on the current page
-- |
-- | Hand it the events you don't handle yourself: it turns pages with
-- | `←`/`→`, `h`/`l` and page up and down.
module Bubbles.Paginator
  ( Paginator
  , Options
  , Kind(..)
  , new
  , update
  , view
  , usePaginator
  , page
  , setPage
  , perPage
  , totalPages
  , setTotalPages
  , setItemCount
  , nextPage
  , prevPage
  , onFirstPage
  , onLastPage
  , itemsOnPage
  , sliceBounds
  , slice
  ) where

import Prelude

import Bubbletea (Cmd, Event, NativeCmd, NativeMsg, fromNative, toNative)
import Bubbletea.Hooks (Hooks, State, useModel)
import Data.Array as Array
import Data.Tuple.Nested (type (/\), (/\))

foreign import data Paginator :: Type

-- | `Arabic` shows `2/10`, `Dots` a dot for every page.
data Kind = Arabic | Dots

derive instance Eq Kind

type Options =
  { perPage :: Int
  , totalPages :: Int
  -- | How many items there are, to work out `totalPages`. `0` to use `totalPages` as it is.
  , itemCount :: Int
  , kind :: Kind
  , activeDot :: String
  , inactiveDot :: String
  }

defaults :: Options
defaults = { perPage: 1, totalPages: 1, itemCount: 0, kind: Arabic, activeDot: "•", inactiveDot: "○" }

new :: (Options -> Options) -> Paginator
new configure = do
  let options = configure defaults
  newImpl options.perPage options.totalPages options.itemCount (options.kind == Dots) options.activeDot options.inactiveDot

update :: forall msg. Event msg -> Paginator -> Paginator /\ Cmd msg
update event paginator = updateImpl (\next cmd -> next /\ fromNative cmd) (toNative event) paginator

view :: Paginator -> String
view = viewImpl

-- | A paginator as a hook. It gets every event.
usePaginator :: (Options -> Options) -> Hooks (State Paginator)
usePaginator configure = useModel (new configure) update

-- | The current page, from `0`.
page :: Paginator -> Int
page = pageImpl

setPage :: Int -> Paginator -> Paginator
setPage = setPageImpl

perPage :: Paginator -> Int
perPage = perPageImpl

totalPages :: Paginator -> Int
totalPages = totalPagesImpl

setTotalPages :: Int -> Paginator -> Paginator
setTotalPages = setTotalPagesImpl

-- | Work out the number of pages from the number of items.
setItemCount :: Int -> Paginator -> Paginator
setItemCount = setItemCountImpl

-- | Stays on the last page.
nextPage :: Paginator -> Paginator
nextPage = nextPageImpl

-- | Stays on the first page.
prevPage :: Paginator -> Paginator
prevPage = prevPageImpl

onFirstPage :: Paginator -> Boolean
onFirstPage = onFirstPageImpl

onLastPage :: Paginator -> Boolean
onLastPage = onLastPageImpl

-- | How many of this many items are on the current page.
itemsOnPage :: Int -> Paginator -> Int
itemsOnPage = itemsOnPageImpl

-- | Where the current page starts and ends in a list this long; `end` is exclusive.
sliceBounds :: Int -> Paginator -> { start :: Int, end :: Int }
sliceBounds = sliceBoundsImpl { start: _, end: _ }

-- | The items on the current page.
slice :: forall a. Array a -> Paginator -> Array a
slice items paginator = do
  let { start, end } = sliceBounds (Array.length items) paginator
  Array.slice start end items

foreign import newImpl :: Int -> Int -> Int -> Boolean -> String -> String -> Paginator
foreign import updateImpl :: forall r. (Paginator -> NativeCmd -> r) -> NativeMsg -> Paginator -> r
foreign import viewImpl :: Paginator -> String
foreign import pageImpl :: Paginator -> Int
foreign import setPageImpl :: Int -> Paginator -> Paginator
foreign import perPageImpl :: Paginator -> Int
foreign import totalPagesImpl :: Paginator -> Int
foreign import setTotalPagesImpl :: Int -> Paginator -> Paginator
foreign import setItemCountImpl :: Int -> Paginator -> Paginator
foreign import nextPageImpl :: Paginator -> Paginator
foreign import prevPageImpl :: Paginator -> Paginator
foreign import onFirstPageImpl :: Paginator -> Boolean
foreign import onLastPageImpl :: Paginator -> Boolean
foreign import itemsOnPageImpl :: Int -> Paginator -> Int
foreign import sliceBoundsImpl :: forall r. (Int -> Int -> r) -> Int -> Paginator -> r
