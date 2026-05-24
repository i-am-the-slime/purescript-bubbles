module Bubbles.FilePicker
  ( FilePicker
  , Msg
  , Options
  , new
  , init
  , update
  , handleSystem
  , view
  , height
  , currentDirectory
  , path
  , didSelectFile
  , didSelectDisabledFile
  , setHeight
  ) where

import Bubbletea (Cmd, SystemMsg)
import Data.Function.Uncurried (Fn2, runFn2)
import Data.Maybe (Maybe(..))
import Data.Tuple.Nested (type (/\))
import Effect (Effect)
import Effect.Uncurried (EffectFn1, EffectFn2, runEffectFn1, runEffectFn2)
import Prim.Row (class Union)

foreign import data FilePicker :: Type

foreign import data Msg :: Type

type Options =
  ( currentDirectory :: String
  , allowedTypes :: Array String
  , showPermissions :: Boolean
  , showSize :: Boolean
  , showHidden :: Boolean
  , dirAllowed :: Boolean
  , fileAllowed :: Boolean
  , autoHeight :: Boolean
  , height :: Int
  , cursor :: String
  )

foreign import newImpl :: forall r. EffectFn1 { | r } FilePicker

new :: forall r r_. Union r r_ Options => { | r } -> Effect FilePicker
new = runEffectFn1 newImpl

-- | Initial command — reads the starting directory. Send from your `init`.
foreign import init :: FilePicker -> Cmd Msg

foreign import updateImpl :: Fn2 Msg FilePicker (FilePicker /\ Cmd Msg)

update :: Msg -> FilePicker -> FilePicker /\ Cmd Msg
update = runFn2 updateImpl

foreign import handleSystemImpl :: Fn2 SystemMsg FilePicker (FilePicker /\ Cmd Msg)

handleSystem :: SystemMsg -> FilePicker -> FilePicker /\ Cmd Msg
handleSystem = runFn2 handleSystemImpl

foreign import view :: FilePicker -> String

foreign import height :: FilePicker -> Int

foreign import currentDirectory :: FilePicker -> String

foreign import path :: FilePicker -> String

foreign import didSelectFileImpl :: Fn2 SystemMsg FilePicker { picked :: Boolean, path :: String }

didSelectFile :: SystemMsg -> FilePicker -> Maybe String
didSelectFile sys fp = case runFn2 didSelectFileImpl sys fp of
  { picked: true, path: p } -> Just p
  _ -> Nothing

foreign import didSelectDisabledFileImpl :: Fn2 SystemMsg FilePicker { picked :: Boolean, path :: String }

didSelectDisabledFile :: SystemMsg -> FilePicker -> Maybe String
didSelectDisabledFile sys fp = case runFn2 didSelectDisabledFileImpl sys fp of
  { picked: true, path: p } -> Just p
  _ -> Nothing

foreign import setHeightImpl :: EffectFn2 Int FilePicker FilePicker

setHeight :: Int -> FilePicker -> Effect FilePicker
setHeight = runEffectFn2 setHeightImpl
