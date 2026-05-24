module Bubbles.Help
  ( Help
  , Options
  , new
  , update
  , handleSystem
  , shortHelpView
  , fullHelpView
  , width
  , showAll
  , setWidth
  , setShowAll
  ) where

import Bubbletea (Cmd, SystemMsg)
import Bubbletea.Key (Binding)
import Data.Function.Uncurried (Fn2, runFn2)
import Data.Tuple.Nested (type (/\))
import Effect (Effect)
import Effect.Uncurried (EffectFn1, EffectFn2, runEffectFn1, runEffectFn2)
import Prim.Row (class Union)

foreign import data Help :: Type

type Options =
  ( width :: Int
  , showAll :: Boolean
  , shortSeparator :: String
  , fullSeparator :: String
  , ellipsis :: String
  )

foreign import newImpl :: forall r. EffectFn1 { | r } Help

new :: forall r r_. Union r r_ Options => { | r } -> Effect Help
new = runEffectFn1 newImpl

-- | Help has no internal msg; this is a no-op pass-through useful when you
-- | want a uniform pipeline shape.
foreign import updateImpl :: forall msg. Fn2 msg Help (Help /\ Cmd msg)

update :: forall msg. msg -> Help -> Help /\ Cmd msg
update = runFn2 updateImpl

foreign import handleSystemImpl :: forall msg. Fn2 SystemMsg Help (Help /\ Cmd msg)

handleSystem :: forall msg. SystemMsg -> Help -> Help /\ Cmd msg
handleSystem = runFn2 handleSystemImpl

foreign import shortHelpViewImpl :: Fn2 (Array Binding) Help String

shortHelpView :: Array Binding -> Help -> String
shortHelpView = runFn2 shortHelpViewImpl

foreign import fullHelpViewImpl :: Fn2 (Array (Array Binding)) Help String

fullHelpView :: Array (Array Binding) -> Help -> String
fullHelpView = runFn2 fullHelpViewImpl

foreign import width :: Help -> Int

foreign import showAll :: Help -> Boolean

foreign import setWidthImpl :: EffectFn2 Int Help Help

setWidth :: Int -> Help -> Effect Help
setWidth = runEffectFn2 setWidthImpl

foreign import setShowAllImpl :: EffectFn2 Boolean Help Help

setShowAll :: Boolean -> Help -> Effect Help
setShowAll = runEffectFn2 setShowAllImpl
