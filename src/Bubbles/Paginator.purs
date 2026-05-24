module Bubbles.Paginator
  ( Paginator
  , Msg
  , Options
  , PaginatorType(..)
  , new
  , update
  , handleSystem
  , view
  , page
  , perPage
  , totalPages
  , onFirstPage
  , onLastPage
  , setType
  , setTotalPages
  , itemsOnPage
  , getSliceBounds
  , nextPage
  , prevPage
  , setPage
  ) where

import Bubbletea (Cmd, SystemMsg)
import Data.Function.Uncurried (Fn2, runFn2)
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)
import Effect.Uncurried (EffectFn1, EffectFn2, runEffectFn1, runEffectFn2)
import Prim.Row (class Union)

foreign import data Paginator :: Type

foreign import data Msg :: Type

data PaginatorType = Arabic | Dots

paginatorTypeImpl :: PaginatorType -> Int
paginatorTypeImpl = case _ of
  Arabic -> 0
  Dots -> 1

type Options =
  ( perPage :: Int
  , totalPages :: Int
  , page :: Int
  , activeDot :: String
  , inactiveDot :: String
  , arabicFormat :: String
  )

foreign import newImpl :: forall r. EffectFn1 { | r } Paginator

new :: forall r r_. Union r r_ Options => { | r } -> Effect Paginator
new = runEffectFn1 newImpl

foreign import setTypeImpl :: EffectFn2 Int Paginator Paginator

setType :: PaginatorType -> Paginator -> Effect Paginator
setType t = runEffectFn2 setTypeImpl (paginatorTypeImpl t)

foreign import updateImpl :: Fn2 Msg Paginator (Paginator /\ Cmd Msg)

update :: Msg -> Paginator -> Paginator /\ Cmd Msg
update = runFn2 updateImpl

foreign import handleSystemImpl :: Fn2 SystemMsg Paginator (Paginator /\ Cmd Msg)

handleSystem :: SystemMsg -> Paginator -> Paginator /\ Cmd Msg
handleSystem = runFn2 handleSystemImpl

foreign import view :: Paginator -> String

foreign import page :: Paginator -> Int

foreign import perPage :: Paginator -> Int

foreign import totalPages :: Paginator -> Int

foreign import onFirstPage :: Paginator -> Boolean

foreign import onLastPage :: Paginator -> Boolean

foreign import setTotalPagesImpl :: EffectFn2 Int Paginator Paginator

setTotalPages :: Int -> Paginator -> Effect Paginator
setTotalPages = runEffectFn2 setTotalPagesImpl

foreign import itemsOnPageImpl :: Fn2 Int Paginator Int

itemsOnPage :: Int -> Paginator -> Int
itemsOnPage = runFn2 itemsOnPageImpl

foreign import getSliceBoundsImpl :: Fn2 Int Paginator { start :: Int, end :: Int }

getSliceBounds :: Int -> Paginator -> Int /\ Int
getSliceBounds n p = bounds.start /\ bounds.end
  where
  bounds = runFn2 getSliceBoundsImpl n p

foreign import nextPageImpl :: EffectFn1 Paginator Paginator

nextPage :: Paginator -> Effect Paginator
nextPage = runEffectFn1 nextPageImpl

foreign import prevPageImpl :: EffectFn1 Paginator Paginator

prevPage :: Paginator -> Effect Paginator
prevPage = runEffectFn1 prevPageImpl

foreign import setPageImpl :: EffectFn2 Int Paginator Paginator

setPage :: Int -> Paginator -> Effect Paginator
setPage = runEffectFn2 setPageImpl
