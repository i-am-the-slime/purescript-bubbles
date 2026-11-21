module Timer (main, app, Model) where

import Prelude

import Bubbles.Timer as Countdown
import Bubbletea (App, Cmd, Event(..))
import Bubbletea as Tea
import Bubbletea.Key (KeyCode(..))
import Data.Time.Duration (Milliseconds(..))
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)

type Model = { timer :: Countdown.Timer }

main :: Effect Unit
main = Tea.run (app (Milliseconds 10000.0))

-- The timer quits the program when it runs out.
app :: Milliseconds -> App Model Unit
app timeout = do
  let timer = Countdown.new _ { timeout = timeout, interval = Milliseconds 100.0 }
  { init: { timer } /\ Countdown.init timer, update, view }

update :: Event Unit -> Model -> Model /\ Cmd Unit
update event model = case event of
  KeyPress { code: Char 'q' } -> model /\ Tea.quit
  KeyPress { code: Esc } -> model /\ Tea.quit
  KeyPress { code: Char 's' } -> model /\ Countdown.toggle model.timer
  _ -> do
    let timer /\ cmd = Countdown.update event model.timer
    model { timer = timer } /\ if Countdown.timedout timer then Tea.quit else cmd

view :: Model -> Tea.View
view model = Tea.view ("\n  " <> status <> "\n  s: pause/resume • q: quit\n")
  where
  status
    | Countdown.timedout model.timer = "All done!"
    | Countdown.running model.timer = "Time left: " <> Countdown.view model.timer
    | otherwise = "Paused at " <> Countdown.view model.timer
