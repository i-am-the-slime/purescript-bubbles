module Test.Bubbles.TextareaSpec (spec) where

import Prelude

import Bubbles.Textarea (Textarea)
import Bubbles.Textarea as Textarea
import Bubbletea (Event(..))
import Bubbletea as Tea
import Bubbletea.Hooks (get, render)
import Bubbletea.Key (Key, KeyCode(..), key)
import Bubbletea.Testing (Step(..))
import Bubbletea.Testing as Testing
import Data.Array (foldl)
import Data.String (Pattern(..), contains)
import Data.String.CodeUnits (toCharArray)
import Data.Tuple (fst)
import Data.Tuple.Nested (type (/\))
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual, shouldSatisfy)

spec :: Spec Unit
spec = describe "Bubbles.Textarea" do
  it "types lines into a focused text area" do
    let typed = pressing [ key Enter ] (typing "hello" (Textarea.new _ { focused = true }))
    Textarea.value (typing "world" typed) `shouldEqual` "hello\nworld"
    Textarea.lineCount (typing "world" typed) `shouldEqual` 2

  it "ignores keys while blurred" do
    Textarea.value (typing "hello" (Textarea.new identity)) `shouldEqual` ""

  it "knows where the cursor is" do
    let typed = typing "ab" (pressing [ key Enter ] (typing "hello" (Textarea.new _ { focused = true })))
    Textarea.line typed `shouldEqual` 1
    Textarea.column typed `shouldEqual` 2
    Textarea.length typed `shouldEqual` 8
    Textarea.column (Textarea.cursorStart typed) `shouldEqual` 0
    Textarea.line (Textarea.cursorUp typed) `shouldEqual` 0
    Textarea.line (Textarea.moveToBegin typed) `shouldEqual` 0

  it "edits by hand" do
    let edited = Textarea.insertString "!" (Textarea.setValue "hi\nthere" (Textarea.new identity))
    Textarea.value edited `shouldEqual` "hi\nthere!"
    Textarea.value (Textarea.reset edited) `shouldEqual` ""

  it "respects the character limit" do
    Textarea.value (typing "abcdef" (Textarea.new _ { focused = true, charLimit = 4 })) `shouldEqual` "abcd"

  it "shows the placeholder while empty" do
    Tea.stripAnsi (Textarea.view (Textarea.new _ { placeholder = "Dear diary" })) `shouldSatisfy` contains (Pattern "ear diary")

  it "focuses and blurs" do
    let focused = fst (Textarea.focus (Textarea.new identity) :: Textarea /\ Tea.Cmd Unit)
    Textarea.focused focused `shouldEqual` true
    Textarea.focused (Textarea.blur focused) `shouldEqual` false

  it "works as a hook" do
    result <- Testing.runComponent [ Type "roses", Press (key Enter), Type "violets" ] do
      textarea <- Textarea.useTextarea _ { focused = true }
      render do
        current <- get textarea
        pure (Tea.view ("lines " <> show (Textarea.lineCount current) <> ": " <> show (Textarea.value current)))
    result.frame `shouldSatisfy` contains (Pattern "lines 2: \"roses\\nviolets\"")
  where
  typing text textarea = foldl (\t c -> press t (key (Char c))) textarea (toCharArray text)
  pressing keys textarea = foldl press textarea keys
  press :: Textarea -> Key -> Textarea
  press textarea pressed = fst (Textarea.update (KeyPress pressed :: Event Unit) textarea)
