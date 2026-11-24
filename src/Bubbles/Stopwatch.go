package ffi

import (
	"time"

	"charm.land/bubbles/v2/stopwatch"
	tea "charm.land/bubbletea/v2"
)

type Stopwatch = stopwatch.Model

func NewImpl(interval float64) stopwatch.Model {
	return stopwatch.New(stopwatch.WithInterval(milliseconds(interval)))
}

type Stepped struct {
	Model stopwatch.Model
	Cmd   tea.Cmd
}

func UpdateImpl(msg tea.Msg, s stopwatch.Model) Stepped {
	if msg == nil {
		return Stepped{Model: s}
	}
	next, cmd := s.Update(msg)
	return Stepped{Model: next, Cmd: cmd}
}

func ViewImpl(s stopwatch.Model) string { return s.View() }

func StartImpl(s stopwatch.Model) tea.Cmd  { return s.Start() }
func StopImpl(s stopwatch.Model) tea.Cmd   { return s.Stop() }
func ToggleImpl(s stopwatch.Model) tea.Cmd { return s.Toggle() }
func ResetImpl(s stopwatch.Model) tea.Cmd  { return s.Reset() }

func RunningImpl(s stopwatch.Model) bool { return s.Running() }

func ElapsedImpl(s stopwatch.Model) float64 {
	return float64(s.Elapsed()) / float64(time.Millisecond)
}

func milliseconds(ms float64) time.Duration { return time.Duration(ms * float64(time.Millisecond)) }
