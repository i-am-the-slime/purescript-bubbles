-- | Browse the file system and pick a file.
-- |
-- |     picker = FilePicker.new _ { currentDirectory = "/home/me", allowedTypes = [ ".md" ] }
-- |
-- | Put `FilePicker.init picker` in your `init` to read the directory, and
-- | hand it every event: the listings arrive as `Native` events. It moves
-- | with `↑`/`↓`, `j`/`k`, opens directories with `→`, `l` or enter, goes back
-- | with `←`, `h`, backspace or esc, and picks with enter. After an update,
-- | `FilePicker.didSelectFile event picker` tells you whether that event
-- | picked a file; `FilePicker.path` keeps the last one.
module Bubbles.FilePicker
  ( FilePicker
  , Options
  , new
  , init
  , update
  , view
  , useFilePicker
  , didSelectFile
  , didSelectDisabledFile
  , path
  , currentDirectory
  , highlightedPath
  , height
  , setHeight
  ) where

import Prelude

import Bubbletea (Cmd, Event, NativeCmd, NativeMsg, fromNative, toNative)
import Bubbletea.Hooks (Hooks, State, useCommand, useModel)
import Data.Maybe (Maybe(..))
import Data.Tuple.Nested (type (/\), (/\))

foreign import data FilePicker :: Type

type Options =
  { currentDirectory :: String
  -- | Extensions you can pick, like `".md"`. Empty for any.
  , allowedTypes :: Array String
  , fileAllowed :: Boolean
  , dirAllowed :: Boolean
  , showHidden :: Boolean
  , showPermissions :: Boolean
  , showSize :: Boolean
  -- | Rows to show. `0` to fill the terminal, from `Resize` events.
  , height :: Int
  , cursor :: String
  }

defaults :: Options
defaults =
  { currentDirectory: "."
  , allowedTypes: []
  , fileAllowed: true
  , dirAllowed: false
  , showHidden: false
  , showPermissions: true
  , showSize: true
  , height: 0
  , cursor: ">"
  }

new :: (Options -> Options) -> FilePicker
new configure = do
  let o = configure defaults
  newImpl o.currentDirectory o.allowedTypes o.fileAllowed o.dirAllowed o.showHidden o.showPermissions o.showSize o.height o.cursor
foreign import newImpl :: String -> Array String -> Boolean -> Boolean -> Boolean -> Boolean -> Boolean -> Int -> String -> FilePicker

-- | Read the directory.
init :: forall msg. FilePicker -> Cmd msg
init picker = fromNative (initImpl picker)
foreign import initImpl :: FilePicker -> NativeCmd

update :: forall msg. Event msg -> FilePicker -> FilePicker /\ Cmd msg
update event picker = updateImpl (toNative event) picker # fromStepped
foreign import updateImpl :: NativeMsg -> FilePicker -> Stepped

-- | The picker after a step, and the command the step asks for.
type Stepped = { model :: FilePicker, cmd :: NativeCmd }

fromStepped :: forall msg. Stepped -> FilePicker /\ Cmd msg
fromStepped { model, cmd } = model /\ fromNative cmd

view :: FilePicker -> String
view = viewImpl
foreign import viewImpl :: FilePicker -> String

-- | A file picker as a hook; it reads the directory when it starts. Watch
-- | `FilePicker.path` to see what's picked.
useFilePicker :: (Options -> Options) -> Hooks (State FilePicker)
useFilePicker configure = do
  let picker = new configure
  useCommand (init picker)
  useModel picker update

-- | The file this event picked, if it picked one you allow. Ask the picker
-- | you got back from `update` with that event.
didSelectFile :: forall msg. Event msg -> FilePicker -> Maybe String
didSelectFile event = didSelectFileImpl Nothing Just (toNative event)
foreign import didSelectFileImpl :: forall r. r -> (String -> r) -> NativeMsg -> FilePicker -> r

-- | The file this event tried to pick, if it's one you don't allow.
didSelectDisabledFile :: forall msg. Event msg -> FilePicker -> Maybe String
didSelectDisabledFile event = didSelectDisabledFileImpl Nothing Just (toNative event)
foreign import didSelectDisabledFileImpl :: forall r. r -> (String -> r) -> NativeMsg -> FilePicker -> r

-- | The last file picked.
path :: FilePicker -> Maybe String
path = pathImpl Nothing Just
foreign import pathImpl :: forall r. r -> (String -> r) -> FilePicker -> r

currentDirectory :: FilePicker -> String
currentDirectory = currentDirectoryImpl
foreign import currentDirectoryImpl :: FilePicker -> String

-- | The path under the cursor.
highlightedPath :: FilePicker -> String
highlightedPath = highlightedPathImpl
foreign import highlightedPathImpl :: FilePicker -> String

height :: FilePicker -> Int
height = heightImpl
foreign import heightImpl :: FilePicker -> Int

-- | Show this many rows from now on, whatever size the terminal is.
setHeight :: Int -> FilePicker -> FilePicker
setHeight = setHeightImpl
foreign import setHeightImpl :: Int -> FilePicker -> FilePicker
