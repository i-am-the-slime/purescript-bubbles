module Test.Bubbles.TextInputSpec (spec) where

import Prelude

import Bubbles.TextInput as TextInput
import Bubbletea (Event(..))
import Bubbletea as Tea
import Bubbletea.Hooks (get, render)
import Bubbletea.Key (KeyCode(..), key)
import Bubbletea.Testing (Step(..))
import Bubbletea.Testing as Testing
import Data.Array (foldl)
import Data.String (Pattern(..), contains)
import Data.String.CodeUnits (toCharArray)
import Data.Tuple (fst)
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual, shouldSatisfy)

spec :: Spec Unit
spec = describe "Bubbles.TextInput" do
  it "types characters into a focused input" do
    TextInput.value (typing "hello" (TextInput.new _ { focused = true })) `shouldEqual` "hello"

  it "ignores keys while blurred" do
    TextInput.value (typing "hello" (TextInput.new identity)) `shouldEqual` ""

  it "edits with backspace and cursor keys" do
    let input = typing "helo" (TextInput.new _ { focused = true })
    let edited = foldl press input [ key Left, key Backspace ]
    TextInput.value (typing "ll" edited) `shouldEqual` "hello"

  it "respects the character limit" do
    TextInput.value (typing "abcdef" (TextInput.new _ { focused = true, charLimit = 3 })) `shouldEqual` "abc"

  it "shows the placeholder while empty" do
    TextInput.view (TextInput.new _ { placeholder = "Pikachu" }) `shouldSatisfy` contains (Pattern "ikachu")

  it "works as a hook" do
    result <- Testing.runComponent [ Type "Bulbasaur" ] do
      input <- TextInput.useTextInput _ { focused = true }
      render do
        current <- get input
        pure (Tea.view ("You typed: " <> TextInput.value current))
    result.frame `shouldSatisfy` contains (Pattern "You typed: Bulbasaur")
  where
  typing text input = foldl (\i c -> press i (key (Char c))) input (toCharArray text)
  press input pressed = fst (TextInput.update (KeyPress pressed :: Event Unit) input)
