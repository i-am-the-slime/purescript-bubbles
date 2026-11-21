package ffi

import (
	"charm.land/bubbles/v2/textinput"
	tea "charm.land/bubbletea/v2"
)

type TextInput = textinput.Model

func NewImpl(placeholder, prompt string, charLimit, width int32, focused, password bool, suggestions []string) textinput.Model {
	input := textinput.New()
	input.Placeholder = placeholder
	input.Prompt = prompt
	input.CharLimit = int(charLimit)
	if width > 0 {
		input.SetWidth(int(width))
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

func UpdateImpl[R any](answer func(textinput.Model) func(tea.Cmd) R, msg tea.Msg, input textinput.Model) R {
	if msg == nil {
		return answer(input)(nil)
	}
	next, cmd := input.Update(msg)
	return answer(next)(cmd)
}

func ViewImpl(input textinput.Model) string { return input.View() }

var BlinkImpl tea.Cmd = textinput.Blink

func ValueImpl(input textinput.Model) string { return input.Value() }

func SetValueImpl(text string, input textinput.Model) textinput.Model {
	input.SetValue(text)
	return input
}

func FocusedImpl(input textinput.Model) bool { return input.Focused() }

func FocusImpl[R any](answer func(textinput.Model) func(tea.Cmd) R, input textinput.Model) R {
	cmd := input.Focus()
	return answer(input)(cmd)
}

func BlurImpl(input textinput.Model) textinput.Model {
	input.Blur()
	return input
}

func ResetImpl(input textinput.Model) textinput.Model {
	input.Reset()
	return input
}

func PositionImpl(input textinput.Model) int32 { return int32(input.Position()) }

func SetCursorImpl(position int32, input textinput.Model) textinput.Model {
	input.SetCursor(int(position))
	return input
}

func CurrentSuggestionImpl(input textinput.Model) string { return input.CurrentSuggestion() }
