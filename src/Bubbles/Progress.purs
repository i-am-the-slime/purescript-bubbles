module Bubbles.Progress
  ( Progress
  , Msg
  , Options
  , new
  , update
  , handleSystem
  , view
  , viewAs
  , percent
  , width
  , isAnimating
  , setPercent
  , incrPercent
  , decrPercent
  , setWidth
  , setSpringOptions
  ) where

import Bubbletea (Cmd, SystemMsg)
import Data.Function.Uncurried (Fn2, runFn2)
import Data.Tuple.Nested (type (/\))
import Effect (Effect)
import Effect.Uncurried (EffectFn1, EffectFn2, EffectFn3, runEffectFn1, runEffectFn2, runEffectFn3)
import Prim.Row (class Union)

foreign import data Progress :: Type

foreign import data Msg :: Type

-- | Options. `width` sets fixed width. `gradientA`/`gradientB` set a 2-color
-- | gradient (use empty strings to skip). `solidFill` sets a single fill color
-- | (overrides gradient). `withoutPercentage` hides the trailing percentage.
-- | `scaledGradient` makes the gradient scale to the current percentage.
type Options =
  ( width :: Int
  , gradientA :: String
  , gradientB :: String
  , scaledGradient :: Boolean
  , solidFill :: String
  , withoutPercentage :: Boolean
  , fullChar :: String
  , emptyChar :: String
  )

foreign import newImpl :: forall r. EffectFn1 { | r } Progress

new :: forall r r_. Union r r_ Options => { | r } -> Effect Progress
new = runEffectFn1 newImpl

foreign import updateImpl :: Fn2 Msg Progress (Progress /\ Cmd Msg)

update :: Msg -> Progress -> Progress /\ Cmd Msg
update = runFn2 updateImpl

foreign import handleSystemImpl :: Fn2 SystemMsg Progress (Progress /\ Cmd Msg)

handleSystem :: SystemMsg -> Progress -> Progress /\ Cmd Msg
handleSystem = runFn2 handleSystemImpl

foreign import view :: Progress -> String

foreign import viewAsImpl :: Fn2 Number Progress String

viewAs :: Number -> Progress -> String
viewAs = runFn2 viewAsImpl

foreign import percent :: Progress -> Number

foreign import width :: Progress -> Int

foreign import isAnimating :: Progress -> Boolean

foreign import setPercentImpl :: EffectFn2 Number Progress (Progress /\ Cmd Msg)

setPercent :: Number -> Progress -> Effect (Progress /\ Cmd Msg)
setPercent = runEffectFn2 setPercentImpl

foreign import incrPercentImpl :: EffectFn2 Number Progress (Progress /\ Cmd Msg)

incrPercent :: Number -> Progress -> Effect (Progress /\ Cmd Msg)
incrPercent = runEffectFn2 incrPercentImpl

foreign import decrPercentImpl :: EffectFn2 Number Progress (Progress /\ Cmd Msg)

decrPercent :: Number -> Progress -> Effect (Progress /\ Cmd Msg)
decrPercent = runEffectFn2 decrPercentImpl

foreign import setWidthImpl :: EffectFn2 Int Progress Progress

setWidth :: Int -> Progress -> Effect Progress
setWidth = runEffectFn2 setWidthImpl

foreign import setSpringOptionsImpl :: EffectFn3 Number Number Progress Progress

-- | `setSpringOptions frequency damping`. Higher frequency = faster motion.
-- | Damping below 1 oscillates; 1 is critically damped; above 1 is slow.
setSpringOptions :: Number -> Number -> Progress -> Effect Progress
setSpringOptions = runEffectFn3 setSpringOptionsImpl
