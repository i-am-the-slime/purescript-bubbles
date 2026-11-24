# purescript-bubbles

The [Bubbles](https://github.com/charmbracelet/bubbles) components for
[purescript-bubbletea](../purescript-bubbletea): text fields, lists, tables, spinners and more. For
PureScript compiled to Go with [Iris](https://github.com/i-am-the-slime/purescript-analyzer/tree/iris-go).

```purescript
type Model = { input :: TextInput, submitted :: String }

main :: Effect Unit
main = Tea.run app

app :: App Model Unit
app =
  { init: { input: TextInput.new _ { placeholder = "Pikachu", charLimit = 64, width = 32, focused = true }, submitted: "" } /\ TextInput.blink
  , update
  , view
  }

update :: Event Unit -> Model -> Model /\ Cmd Unit
update event model = case event of
  KeyPress { code: Esc } -> model /\ Tea.quit
  KeyPress { code: Char 'c', ctrl: true } -> model /\ Tea.quit
  KeyPress { code: Enter } -> model { submitted = TextInput.value model.input } /\ mempty
  _ -> do
    let input /\ cmd = TextInput.update event model.input
    model { input = input } /\ cmd

view :: Model -> Tea.View
view model = Tea.view $
  "\n  What is your favourite Pokémon?\n\n  "
    <> TextInput.view model.input
    <> "\n\n  "
    <> footer
    <> "\n"
  where
  footer
    | model.submitted == "" = "(enter to submit, esc to quit)"
    | otherwise = "You picked: " <> model.submitted
```

Every component works like this. `new` takes a function that changes the defaults, so you only say
what's different. In `update`, hand the component the events you don't handle yourself and pass on
the command it gives you back. Its own messages, like a cursor's blink, come back as `Native` events,
and it picks them out itself.

## As hooks

Every component has a hook that does that for you:

```purescript
app :: Component Unit Void
app = component \_ -> do
  stopwatch <- Stopwatch.useStopwatch _ { interval = Milliseconds 100.0 }
  useKey [ Char 's' ] (get stopwatch >>= Stopwatch.toggle >>> command)
  useKey [ Char 'r' ] (get stopwatch >>= Stopwatch.reset >>> command)
  useKey [ Char 'q', Esc ] quit
  render do
    current <- get stopwatch
    pure (Tea.view ("\n  Elapsed: " <> Stopwatch.view current <> "\n\n  " <> Help.shortView (keys current) help <> "\n"))
  where
  help = Help.new identity
  keys current =
    [ binding [ "s" ] { key: "s", desc: if Stopwatch.running current then "stop" else "start" }
    , binding [ "r" ] { key: "r", desc: "reset" }
    , binding [ "q" ] { key: "q", desc: "quit" }
    ]
```

## What's in it

| Module | | Hook |
| --- | --- | --- |
| `Bubbles.TextInput` | one line of text, with suggestions and password mode | `useTextInput` |
| `Bubbles.Textarea` | several lines, with line numbers | `useTextarea` |
| `Bubbles.Viewport` | scroll through text that doesn't fit | `useViewport` |
| `Bubbles.List` | items with descriptions, filtering, pages | `useList` |
| `Bubbles.Table` | rows and columns you can move through | `useTable` |
| `Bubbles.FilePicker` | browse directories and pick a file | `useFilePicker` |
| `Bubbles.Spinner` | something to look at while you wait | `useSpinner` |
| `Bubbles.Progress` | a progress bar, static or animated | `useProgress` |
| `Bubbles.Stopwatch`, `Bubbles.Timer` | count up, count down | `useStopwatch`, `useTimer` |
| `Bubbles.Paginator` | page numbers or dots | `usePaginator` |
| `Bubbles.Help` | the key help line, from `Bubbletea.Key` bindings | `useHelp` |

Components that start something, like a stopwatch or a spinner, give you the command to start it
(`Stopwatch.start`, `Spinner.tick`); their hooks start them for you. Getters return `Maybe` where
there might be nothing, like `List.selectedItem` or `FilePicker.path`.

## Examples

```bash
cd examples
./run.sh TextInput     # also: Textarea, Viewport, List, Table, FilePicker, Spinner,
                       #       Progress, Stopwatch, Timer, Paginator, Help
./test.sh              # drives every example headless
```

## Changes from the old bindings

- Components are values: `new` is pure and takes `_ { … }` instead of a row of options in `Effect`,
  and setters like `setValue` are pure.
- `update` takes the `Event` from Bubble Tea directly; there's no `handleSystem`, no `Msg` type per
  component and no `map MyMsg` on their commands.
- Every component comes with a hook; the `Hookable` class is gone.
- Bubbles v2.2 from `charm.land`.

## Go only

There are no `.js` files: this package only works with Iris's Go backend. Run `./test.sh` for the
specs.
