module Paginator (main, app, Model) where

import Prelude

import Bubbles.Paginator (Kind(..))
import Bubbles.Paginator as Pages
import Bubbletea (App, Cmd, Event(..))
import Bubbletea as Tea
import Bubbletea.Key (KeyCode(..))
import Data.Array (length, range)
import Data.String (joinWith)
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)

type Model = { pages :: Pages.Paginator }

main :: Effect Unit
main = Tea.run app

app :: App Model Unit
app = { init: { pages: Pages.new _ { perPage = 10, itemCount = length items, kind = Dots } } /\ mempty, update, view }

update :: Event Unit -> Model -> Model /\ Cmd Unit
update event model = case event of
  KeyPress { code: Char 'q' } -> model /\ Tea.quit
  KeyPress { code: Esc } -> model /\ Tea.quit
  _ -> do
    let pages /\ cmd = Pages.update event model.pages
    model { pages = pages } /\ cmd

view :: Model -> Tea.View
view model = Tea.view $
  "\n  Paginator\n\n"
    <> joinWith "\n" (map ("  • " <> _) (Pages.slice items model.pages))
    <> "\n\n  " <> Pages.view model.pages
    <> "\n\n  h/l ←/→ page • q quit\n"

items :: Array String
items = map (\i -> "Item " <> show i) (range 1 100)
