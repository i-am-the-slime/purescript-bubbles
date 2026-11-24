package ffi

import (
	"time"

	"charm.land/bubbles/v2/timer"
	tea "charm.land/bubbletea/v2"
)

type Timer = timer.Model

func NewImpl(timeout, interval float64) timer.Model {
	return timer.New(milliseconds(timeout), timer.WithInterval(milliseconds(interval)))
}

func InitImpl(t timer.Model) tea.Cmd { return t.Init() }

type Stepped struct {
	Model timer.Model
	Cmd   tea.Cmd
}

func UpdateImpl(msg tea.Msg, t timer.Model) Stepped {
	if msg == nil {
		return Stepped{Model: t}
	}
	next, cmd := t.Update(msg)
	return Stepped{Model: next, Cmd: cmd}
}

func ViewImpl(t timer.Model) string { return t.View() }

func StartImpl(t timer.Model) tea.Cmd  { return t.Start() }
func StopImpl(t timer.Model) tea.Cmd   { return t.Stop() }
func ToggleImpl(t timer.Model) tea.Cmd { return t.Toggle() }

func RunningImpl(t timer.Model) bool  { return t.Running() }
func TimedoutImpl(t timer.Model) bool { return t.Timedout() }

func RemainingImpl(t timer.Model) float64 {
	return float64(t.Timeout) / float64(time.Millisecond)
}

func milliseconds(ms float64) time.Duration { return time.Duration(ms * float64(time.Millisecond)) }
