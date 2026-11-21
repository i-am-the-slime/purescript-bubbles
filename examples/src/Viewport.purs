module Viewport (main, app, Model) where

import Prelude

import Bubbles.Viewport (Viewport)
import Bubbles.Viewport as Viewport
import Bubbletea (App, Cmd, Event(..))
import Bubbletea as Tea
import Bubbletea.Key (KeyCode(..))
import Data.Array (range)
import Data.Int (round)
import Data.String (joinWith)
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)

type Model = { pager :: Viewport }

main :: Effect Unit
main = Tea.run app

app :: App Model Unit
app = { init: { pager: Viewport.new _ { width = 80, height = 20, content = text } } /\ mempty, update, view }

update :: Event Unit -> Model -> Model /\ Cmd Unit
update event model = case event of
  KeyPress { code: Char 'q' } -> model /\ Tea.quit
  KeyPress { code: Esc } -> model /\ Tea.quit
  KeyPress { code: Char 'c', ctrl: true } -> model /\ Tea.quit
  Resize size -> model { pager = Viewport.setHeight (size.height - 4) (Viewport.setWidth size.width model.pager) } /\ mempty
  _ -> do
    let pager /\ cmd = Viewport.update event model.pager
    model { pager = pager } /\ cmd

view :: Model -> Tea.View
view model = Tea.view (header <> "\n" <> Viewport.view model.pager <> "\n" <> footer)
  where
  header = "  Mr. Pager (j/k, ↑/↓, PgUp/PgDn • q to quit)"
  footer = "  " <> show (round (Viewport.scrollPercent model.pager * 100.0)) <> "% • line "
    <> show (Viewport.yOffset model.pager + 1) <> " of " <> show (Viewport.totalLineCount model.pager)

text :: String
text = joinWith "\n" (sections <> map (\i -> "Line " <> show i) (range 1 40) <> [ "", "-- end --" ])
  where
  sections =
    [ "Lorem ipsum dolor sit amet, consectetur adipiscing elit."
    , "Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua."
    , ""
    , "The quick brown fox jumps over the lazy dog."
    , "Pack my box with five dozen liquor jugs."
    , "Sphinx of black quartz, judge my vow."
    , ""
    ]
