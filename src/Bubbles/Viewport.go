package ffi

import (
	"charm.land/bubbles/v2/viewport"
	tea "charm.land/bubbletea/v2"
)

type Viewport = viewport.Model

func NewImpl(width, height int32, content string, softWrap, mouseWheel bool) viewport.Model {
	v := viewport.New(viewport.WithWidth(int(width)), viewport.WithHeight(int(height)))
	v.SoftWrap = softWrap
	v.MouseWheelEnabled = mouseWheel
	v.SetContent(content)
	return v
}

type Stepped struct {
	Model viewport.Model
	Cmd   tea.Cmd
}

func UpdateImpl(msg tea.Msg, v viewport.Model) Stepped {
	if msg == nil {
		return Stepped{Model: v}
	}
	next, cmd := v.Update(msg)
	return Stepped{Model: next, Cmd: cmd}
}

func ViewImpl(v viewport.Model) string { return v.View() }

func ContentImpl(v viewport.Model) string { return v.GetContent() }

func SetContentImpl(content string, v viewport.Model) viewport.Model {
	v.SetContent(content)
	return v
}

func WidthImpl(v viewport.Model) int32  { return int32(v.Width()) }
func HeightImpl(v viewport.Model) int32 { return int32(v.Height()) }

func SetWidthImpl(width int32, v viewport.Model) viewport.Model {
	v.SetWidth(int(width))
	return v
}

func SetHeightImpl(height int32, v viewport.Model) viewport.Model {
	v.SetHeight(int(height))
	return v
}

func YOffsetImpl(v viewport.Model) int32 { return int32(v.YOffset()) }

func SetYOffsetImpl(offset int32, v viewport.Model) viewport.Model {
	v.SetYOffset(int(offset))
	return v
}

func XOffsetImpl(v viewport.Model) int32 { return int32(v.XOffset()) }

func SetXOffsetImpl(offset int32, v viewport.Model) viewport.Model {
	v.SetXOffset(int(offset))
	return v
}

func ScrollUpImpl(n int32, v viewport.Model) viewport.Model {
	v.ScrollUp(int(n))
	return v
}

func ScrollDownImpl(n int32, v viewport.Model) viewport.Model {
	v.ScrollDown(int(n))
	return v
}

func ScrollLeftImpl(n int32, v viewport.Model) viewport.Model {
	v.ScrollLeft(int(n))
	return v
}

func ScrollRightImpl(n int32, v viewport.Model) viewport.Model {
	v.ScrollRight(int(n))
	return v
}

func PageUpImpl(v viewport.Model) viewport.Model {
	v.PageUp()
	return v
}

func PageDownImpl(v viewport.Model) viewport.Model {
	v.PageDown()
	return v
}

func HalfPageUpImpl(v viewport.Model) viewport.Model {
	v.HalfPageUp()
	return v
}

func HalfPageDownImpl(v viewport.Model) viewport.Model {
	v.HalfPageDown()
	return v
}

func GotoTopImpl(v viewport.Model) viewport.Model {
	v.GotoTop()
	return v
}

func GotoBottomImpl(v viewport.Model) viewport.Model {
	v.GotoBottom()
	return v
}

func AtTopImpl(v viewport.Model) bool             { return v.AtTop() }
func AtBottomImpl(v viewport.Model) bool          { return v.AtBottom() }
func ScrollPercentImpl(v viewport.Model) float64  { return v.ScrollPercent() }
func TotalLineCountImpl(v viewport.Model) int32   { return int32(v.TotalLineCount()) }
func VisibleLineCountImpl(v viewport.Model) int32 { return int32(v.VisibleLineCount()) }
