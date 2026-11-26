package ffi

import (
	"charm.land/bubbles/v2/textinput"
	tea "charm.land/bubbletea/v2"
)

type TextInput = textinput.Model

func NewImpl(placeholder, prompt string, charLimit, width int, focused, password bool, suggestions []string) textinput.Model {
	input := textinput.New()
	input.Placeholder = placeholder
	input.Prompt = prompt
	input.CharLimit = charLimit
	if width > 0 {
		input.SetWidth(width)
	}
	if password {
		input.EchoMode = textinput.EchoPassword
	}
	if len(suggestions) > 0 {
		input.ShowSuggestions = true
		input.SetSuggestions(suggestions)
	}
	if focused {
		input.Focus()
	}
	return input
}

type Stepped struct {
	Model textinput.Model
	Cmd   tea.Cmd
}

func UpdateImpl(msg tea.Msg, input textinput.Model) Stepped {
	if msg == nil {
		return Stepped{Model: input}
	}
	next, cmd := input.Update(msg)
	return Stepped{Model: next, Cmd: cmd}
}

var ViewImpl = TextInput.View

var BlinkImpl tea.Cmd = textinput.Blink

var ValueImpl = TextInput.Value

func SetValueImpl(text string, input textinput.Model) textinput.Model {
	input.SetValue(text)
	return input
}

var FocusedImpl = TextInput.Focused

func FocusImpl(input textinput.Model) Stepped {
	cmd := input.Focus()
	return Stepped{Model: input, Cmd: cmd}
}

func BlurImpl(input textinput.Model) textinput.Model {
	input.Blur()
	return input
}

func ResetImpl(input textinput.Model) textinput.Model {
	input.Reset()
	return input
}

func PositionImpl(input textinput.Model) int { return input.Position() }

func SetCursorImpl(position int, input textinput.Model) textinput.Model {
	input.SetCursor(position)
	return input
}

func CurrentSuggestionImpl(input textinput.Model) string { return input.CurrentSuggestion() }
