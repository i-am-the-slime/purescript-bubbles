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

func UpdateImpl[R any](answer func(stopwatch.Model) func(tea.Cmd) R, msg tea.Msg, s stopwatch.Model) R {
	if msg == nil {
		return answer(s)(nil)
	}
	next, cmd := s.Update(msg)
	return answer(next)(cmd)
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
