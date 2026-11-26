package ffi

import (
	"charm.land/bubbles/v2/viewport"
	tea "charm.land/bubbletea/v2"
)

type Viewport = viewport.Model

func NewImpl(width, height int, content string, softWrap, mouseWheel bool) viewport.Model {
	v := viewport.New(viewport.WithWidth(width), viewport.WithHeight(height))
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

var ViewImpl = Viewport.View

var ContentImpl = Viewport.GetContent

func SetContentImpl(content string, v viewport.Model) viewport.Model {
	v.SetContent(content)
	return v
}

func WidthImpl(v viewport.Model) int  { return v.Width() }
func HeightImpl(v viewport.Model) int { return v.Height() }

func SetWidthImpl(width int, v viewport.Model) viewport.Model {
	v.SetWidth(width)
	return v
}

func SetHeightImpl(height int, v viewport.Model) viewport.Model {
	v.SetHeight(height)
	return v
}

func YOffsetImpl(v viewport.Model) int { return v.YOffset() }

func SetYOffsetImpl(offset int, v viewport.Model) viewport.Model {
	v.SetYOffset(offset)
	return v
}

func XOffsetImpl(v viewport.Model) int { return v.XOffset() }

func SetXOffsetImpl(offset int, v viewport.Model) viewport.Model {
	v.SetXOffset(offset)
	return v
}

func ScrollUpImpl(n int, v viewport.Model) viewport.Model {
	v.ScrollUp(n)
	return v
}

func ScrollDownImpl(n int, v viewport.Model) viewport.Model {
	v.ScrollDown(n)
	return v
}

func ScrollLeftImpl(n int, v viewport.Model) viewport.Model {
	v.ScrollLeft(n)
	return v
}

func ScrollRightImpl(n int, v viewport.Model) viewport.Model {
	v.ScrollRight(n)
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

var AtTopImpl = Viewport.AtTop

var AtBottomImpl = Viewport.AtBottom

var ScrollPercentImpl = Viewport.ScrollPercent

func TotalLineCountImpl(v viewport.Model) int   { return v.TotalLineCount() }
func VisibleLineCountImpl(v viewport.Model) int { return v.VisibleLineCount() }
