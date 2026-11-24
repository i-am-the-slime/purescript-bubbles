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

type Stepped struct {
	Model progress.Model
	Cmd   tea.Cmd
}

func UpdateImpl(msg tea.Msg, p progress.Model) Stepped {
	if msg == nil {
		return Stepped{Model: p}
	}
	next, cmd := p.Update(msg)
	return Stepped{Model: next, Cmd: cmd}
}

func ViewImpl(p progress.Model) string { return p.View() }

func ViewAsImpl(percent float64, p progress.Model) string { return p.ViewAs(percent) }

func PercentImpl(p progress.Model) float64 { return p.Percent() }

func SetPercentImpl(percent float64, p progress.Model) Stepped {
	cmd := p.SetPercent(percent)
	return Stepped{Model: p, Cmd: cmd}
}

func AnimatingImpl(p progress.Model) bool { return p.IsAnimating() }

func WidthImpl(p progress.Model) int32 { return int32(p.Width()) }

func SetWidthImpl(width int32, p progress.Model) progress.Model {
	p.SetWidth(int(width))
	return p
}
