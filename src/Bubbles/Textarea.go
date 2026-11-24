package ffi

import (
	"charm.land/bubbles/v2/textarea"
	tea "charm.land/bubbletea/v2"
)

type Textarea = textarea.Model

func NewImpl(placeholder, prompt string, width, height, charLimit int32, showLineNumbers, focused bool) textarea.Model {
	t := textarea.New()
	t.Placeholder = placeholder
	t.Prompt = prompt
	t.CharLimit = int(charLimit)
	t.ShowLineNumbers = showLineNumbers
	t.SetWidth(int(width))
	t.SetHeight(int(height))
	if focused {
		t.Focus()
	}
	return t
}

type Stepped struct {
	Model textarea.Model
	Cmd   tea.Cmd
}

func UpdateImpl(msg tea.Msg, t textarea.Model) Stepped {
	if msg == nil {
		return Stepped{Model: t}
	}
	next, cmd := t.Update(msg)
	return Stepped{Model: next, Cmd: cmd}
}

func ViewImpl(t textarea.Model) string { return t.View() }

var BlinkImpl tea.Cmd = textarea.Blink

func ValueImpl(t textarea.Model) string { return t.Value() }

func SetValueImpl(text string, t textarea.Model) textarea.Model {
	t.SetValue(text)
	return t
}

func InsertStringImpl(text string, t textarea.Model) textarea.Model {
	t.InsertString(text)
	return t
}

func FocusedImpl(t textarea.Model) bool { return t.Focused() }

func FocusImpl(t textarea.Model) Stepped {
	cmd := t.Focus()
	return Stepped{Model: t, Cmd: cmd}
}

func LineImpl(t textarea.Model) int32      { return int32(t.Line()) }
func ColumnImpl(t textarea.Model) int32    { return int32(t.Column()) }
func LineCountImpl(t textarea.Model) int32 { return int32(t.LineCount()) }
func LengthImpl(t textarea.Model) int32    { return int32(t.Length()) }
func WidthImpl(t textarea.Model) int32     { return int32(t.Width()) }
func HeightImpl(t textarea.Model) int32    { return int32(t.Height()) }

func SetCursorColumnImpl(column int32, t textarea.Model) textarea.Model {
	t.SetCursorColumn(int(column))
	return t
}

func SetWidthImpl(width int32, t textarea.Model) textarea.Model {
	t.SetWidth(int(width))
	return t
}

func SetHeightImpl(height int32, t textarea.Model) textarea.Model {
	t.SetHeight(int(height))
	return t
}

func BlurImpl(t textarea.Model) textarea.Model {
	t.Blur()
	return t
}

func ResetImpl(t textarea.Model) textarea.Model {
	t.Reset()
	return t
}

func CursorStartImpl(t textarea.Model) textarea.Model {
	t.CursorStart()
	return t
}

func CursorEndImpl(t textarea.Model) textarea.Model {
	t.CursorEnd()
	return t
}

func CursorUpImpl(t textarea.Model) textarea.Model {
	t.CursorUp()
	return t
}

func CursorDownImpl(t textarea.Model) textarea.Model {
	t.CursorDown()
	return t
}

func MoveToBeginImpl(t textarea.Model) textarea.Model {
	t.MoveToBegin()
	return t
}

func MoveToEndImpl(t textarea.Model) textarea.Model {
	t.MoveToEnd()
	return t
}
