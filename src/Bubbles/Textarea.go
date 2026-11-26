package ffi

import (
	"charm.land/bubbles/v2/textarea"
	tea "charm.land/bubbletea/v2"
)

type Textarea = textarea.Model

func NewImpl(placeholder, prompt string, width, height, charLimit int, showLineNumbers, focused bool) textarea.Model {
	t := textarea.New()
	t.Placeholder = placeholder
	t.Prompt = prompt
	t.CharLimit = charLimit
	t.ShowLineNumbers = showLineNumbers
	t.SetWidth(width)
	t.SetHeight(height)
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

var ViewImpl = Textarea.View

var BlinkImpl tea.Cmd = textarea.Blink

var ValueImpl = Textarea.Value

func SetValueImpl(text string, t textarea.Model) textarea.Model {
	t.SetValue(text)
	return t
}

func InsertStringImpl(text string, t textarea.Model) textarea.Model {
	t.InsertString(text)
	return t
}

var FocusedImpl = Textarea.Focused

func FocusImpl(t textarea.Model) Stepped {
	cmd := t.Focus()
	return Stepped{Model: t, Cmd: cmd}
}

func LineImpl(t textarea.Model) int      { return t.Line() }
func ColumnImpl(t textarea.Model) int    { return t.Column() }
func LineCountImpl(t textarea.Model) int { return t.LineCount() }
func LengthImpl(t textarea.Model) int    { return t.Length() }
func WidthImpl(t textarea.Model) int     { return t.Width() }
func HeightImpl(t textarea.Model) int    { return t.Height() }

func SetCursorColumnImpl(column int, t textarea.Model) textarea.Model {
	t.SetCursorColumn(column)
	return t
}

func SetWidthImpl(width int, t textarea.Model) textarea.Model {
	t.SetWidth(width)
	return t
}

func SetHeightImpl(height int, t textarea.Model) textarea.Model {
	t.SetHeight(height)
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
