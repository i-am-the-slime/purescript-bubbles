package ffi

import (
	"charm.land/bubbles/v2/spinner"
	tea "charm.land/bubbletea/v2"
	"charm.land/lipgloss/v2"
)

type Spinner = spinner.Model

type Frames = spinner.Spinner

var (
	Line      = spinner.Line
	Dot       = spinner.Dot
	MiniDot   = spinner.MiniDot
	Jump      = spinner.Jump
	Pulse     = spinner.Pulse
	Points    = spinner.Points
	Globe     = spinner.Globe
	Moon      = spinner.Moon
	Monkey    = spinner.Monkey
	Meter     = spinner.Meter
	Hamburger = spinner.Hamburger
	Ellipsis  = spinner.Ellipsis
)

func NewImpl(frames spinner.Spinner, style lipgloss.Style) spinner.Model {
	return spinner.New(spinner.WithSpinner(frames), spinner.WithStyle(style))
}

func TickImpl(s spinner.Model) tea.Cmd { return s.Tick }

type Stepped struct {
	Model spinner.Model
	Cmd   tea.Cmd
}

func UpdateImpl(msg tea.Msg, s spinner.Model) Stepped {
	if msg == nil {
		return Stepped{Model: s}
	}
	next, cmd := s.Update(msg)
	return Stepped{Model: next, Cmd: cmd}
}

func ViewImpl(s spinner.Model) string { return s.View() }
