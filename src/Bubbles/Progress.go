package ffi

import (
	"image/color"

	"charm.land/bubbles/v2/progress"
	tea "charm.land/bubbletea/v2"
)

type Progress = progress.Model

func NewImpl(width int32, colors []color.Color, scaled, showPercentage bool, full, empty string, frequency, damping float64) progress.Model {
	options := []progress.Option{
		progress.WithWidth(int(width)),
		progress.WithColors(colors...),
		progress.WithScaled(scaled),
		progress.WithFillCharacters(firstRune(full, progress.DefaultFullCharHalfBlock), firstRune(empty, progress.DefaultEmptyCharBlock)),
		progress.WithSpringOptions(frequency, damping),
	}
	if !showPercentage {
		options = append(options, progress.WithoutPercentage())
	}
	return progress.New(options...)
}

func firstRune(s string, fallback rune) rune {
	for _, r := range s {
		return r
	}
	return fallback
}

func UpdateImpl[R any](answer func(progress.Model) func(tea.Cmd) R, msg tea.Msg, p progress.Model) R {
	if msg == nil {
		return answer(p)(nil)
	}
	next, cmd := p.Update(msg)
	return answer(next)(cmd)
}

func ViewImpl(p progress.Model) string { return p.View() }

func ViewAsImpl(percent float64, p progress.Model) string { return p.ViewAs(percent) }

func PercentImpl(p progress.Model) float64 { return p.Percent() }

func SetPercentImpl[R any](answer func(progress.Model) func(tea.Cmd) R, percent float64, p progress.Model) R {
	cmd := p.SetPercent(percent)
	return answer(p)(cmd)
}

func AnimatingImpl(p progress.Model) bool { return p.IsAnimating() }

func WidthImpl(p progress.Model) int32 { return int32(p.Width()) }

func SetWidthImpl(width int32, p progress.Model) progress.Model {
	p.SetWidth(int(width))
	return p
}
