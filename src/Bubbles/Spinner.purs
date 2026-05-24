module Bubbles.Spinner
  ( Spinner
  , Msg
  , Definition
  , line
  , dot
  , miniDot
  , jump
  , pulse
  , points
  , globe
  , moon
  , monkey
  , meter
  , hamburger
  , ellipsis
  , Options
  , new
  , tick
  , update
  , view
  ) where

import Bubbletea (Cmd)
import Data.Function.Uncurried (Fn2, runFn2)
import Data.Tuple.Nested (type (/\))
import Effect (Effect)
import Effect.Uncurried (EffectFn1, runEffectFn1)
import Lipgloss (Style)
import Prim.Row (class Union)

foreign import data Spinner :: Type

-- | Spinner's own message type. Opaque from PureScript; parents wrap it in
-- | their own variant (e.g. `data AppMsg = SpinnerMsg Spinner.Msg | …`) and
-- | use `map SpinnerMsg` on the returned `Cmd` to glue everything together.
foreign import data Msg :: Type

foreign import data Definition :: Type

foreign import line :: Definition
foreign import dot :: Definition
foreign import miniDot :: Definition
foreign import jump :: Definition
foreign import pulse :: Definition
foreign import points :: Definition
foreign import globe :: Definition
foreign import moon :: Definition
foreign import monkey :: Definition
foreign import meter :: Definition
foreign import hamburger :: Definition
foreign import ellipsis :: Definition

type Options = (spinner :: Definition, style :: Style)

foreign import newImpl :: forall r. EffectFn1 { | r } Spinner

new :: forall r r_. Union r r_ Options => { | r } -> Effect Spinner
new = runEffectFn1 newImpl

foreign import tick :: Spinner -> Cmd Msg

foreign import updateImpl :: Fn2 Msg Spinner (Spinner /\ Cmd Msg)

update :: Msg -> Spinner -> Spinner /\ Cmd Msg
update = runFn2 updateImpl

foreign import view :: Spinner -> String
