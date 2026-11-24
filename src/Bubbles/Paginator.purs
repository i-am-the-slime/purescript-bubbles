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
foreign import newImpl :: Int -> Int -> Int -> Boolean -> String -> String -> Paginator

update :: forall msg. Event msg -> Paginator -> Paginator /\ Cmd msg
update event paginator = updateImpl (toNative event) paginator # fromStepped
foreign import updateImpl :: NativeMsg -> Paginator -> Stepped

-- | The paginator after a step, and the command the step asks for.
type Stepped = { model :: Paginator, cmd :: NativeCmd }

fromStepped :: forall msg. Stepped -> Paginator /\ Cmd msg
fromStepped { model, cmd } = model /\ fromNative cmd

view :: Paginator -> String
view = viewImpl
foreign import viewImpl :: Paginator -> String

-- | A paginator as a hook. It gets every event.
usePaginator :: (Options -> Options) -> Hooks (State Paginator)
usePaginator configure = useModel (new configure) update

-- | The current page, from `0`.
page :: Paginator -> Int
page = pageImpl
foreign import pageImpl :: Paginator -> Int

setPage :: Int -> Paginator -> Paginator
setPage = setPageImpl
foreign import setPageImpl :: Int -> Paginator -> Paginator

perPage :: Paginator -> Int
perPage = perPageImpl
foreign import perPageImpl :: Paginator -> Int

totalPages :: Paginator -> Int
totalPages = totalPagesImpl
foreign import totalPagesImpl :: Paginator -> Int

setTotalPages :: Int -> Paginator -> Paginator
setTotalPages = setTotalPagesImpl
foreign import setTotalPagesImpl :: Int -> Paginator -> Paginator

-- | Work out the number of pages from the number of items.
setItemCount :: Int -> Paginator -> Paginator
setItemCount = setItemCountImpl
foreign import setItemCountImpl :: Int -> Paginator -> Paginator

-- | Stays on the last page.
nextPage :: Paginator -> Paginator
nextPage = nextPageImpl
foreign import nextPageImpl :: Paginator -> Paginator

-- | Stays on the first page.
prevPage :: Paginator -> Paginator
prevPage = prevPageImpl
foreign import prevPageImpl :: Paginator -> Paginator

onFirstPage :: Paginator -> Boolean
onFirstPage = onFirstPageImpl
foreign import onFirstPageImpl :: Paginator -> Boolean

onLastPage :: Paginator -> Boolean
onLastPage = onLastPageImpl
foreign import onLastPageImpl :: Paginator -> Boolean

-- | How many of this many items are on the current page.
itemsOnPage :: Int -> Paginator -> Int
itemsOnPage = itemsOnPageImpl
foreign import itemsOnPageImpl :: Int -> Paginator -> Int

-- | Where the current page starts and ends in a list this long; `end` is exclusive.
sliceBounds :: Int -> Paginator -> { start :: Int, end :: Int }
sliceBounds = sliceBoundsImpl { start: _, end: _ }
foreign import sliceBoundsImpl :: forall r. (Int -> Int -> r) -> Int -> Paginator -> r

-- | The items on the current page.
slice :: forall a. Array a -> Paginator -> Array a
slice items paginator = do
  let { start, end } = sliceBounds (Array.length items) paginator
  Array.slice start end items
