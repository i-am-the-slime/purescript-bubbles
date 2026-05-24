module Main where

import Prelude

import Bubbletea as Tea
import Bubbletea.Key as Key
import Bubbles.Viewport (Viewport)
import Bubbles.Viewport as Viewport
import Data.Either (Either(..))
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)

type Model = { vp :: Viewport }

data Msg = ViewportMsg Viewport.Msg

update :: Model -> Either Tea.SystemMsg Msg -> Model /\ Tea.Cmd Msg
update model = case _ of
  Right (ViewportMsg vm) ->
    let newVp /\ cmd = Viewport.update vm model.vp
    in model { vp = newVp } /\ map ViewportMsg cmd
  Left sys -> case sys of
    Tea.KeyPress key
      | Key.matches quit key -> model /\ Tea.quit
    _ ->
      let newVp /\ cmd = Viewport.handleSystem sys model.vp
      in model { vp = newVp } /\ map ViewportMsg cmd
  where
  quit = Key.binding { runes: [ Tea.keyEsc ], texts: [ "ctrl+c", "q" ] }

view :: Model -> Tea.ViewSpec
view model = Tea.defaultView $
  header <> "\n" <> Viewport.view model.vp <> "\n  " <> footer
  where
  header = "  Mr. Pager (j/k arrows • PgUp/PgDn • q to quit)"
  footer = show (Viewport.yOffset model.vp) <> "/"
    <> show (Viewport.totalLineCount model.vp) <> " lines"

main :: Effect Unit
main = do
  vp <- Viewport.new
    { width: 80
    , height: 20
    , content: sampleContent
    }
  program <- Tea.newProgram
    { init: { vp } /\ Tea.none
    , update
    , view
    , options: Tea.defaultOptions
    }
  _ <- Tea.runProgram program
  pure unit

sampleContent :: String
sampleContent =
  "Lorem ipsum dolor sit amet, consectetur adipiscing elit.\n\
  \Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.\n\
  \Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.\n\
  \Duis aute irure dolor in reprehenderit in voluptate velit esse.\n\
  \Excepteur sint occaecat cupidatat non proident, sunt in culpa qui.\n\
  \\n\
  \Section 2\n\
  \---------\n\
  \The quick brown fox jumps over the lazy dog.\n\
  \Pack my box with five dozen liquor jugs.\n\
  \How vexingly quick daft zebras jump!\n\
  \Sphinx of black quartz, judge my vow.\n\
  \\n\
  \Section 3\n\
  \---------\n\
  \Line A\n\
  \Line B\n\
  \Line C\n\
  \Line D\n\
  \Line E\n\
  \Line F\n\
  \Line G\n\
  \Line H\n\
  \Line I\n\
  \Line J\n\
  \\n\
  \-- end --"
