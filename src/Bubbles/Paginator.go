package ffi

import (
	"charm.land/bubbles/v2/paginator"
	tea "charm.land/bubbletea/v2"
)

type Paginator = paginator.Model

func NewImpl(perPage, totalPages, itemCount int, dots bool, activeDot, inactiveDot string) paginator.Model {
	p := paginator.New(paginator.WithPerPage(perPage), paginator.WithTotalPages(totalPages))
	if itemCount > 0 {
		p.SetTotalPages(itemCount)
	}
	if dots {
		p.Type = paginator.Dots
	}
	p.ActiveDot = activeDot
	p.InactiveDot = inactiveDot
	return p
}

type Stepped struct {
	Model paginator.Model
	Cmd   tea.Cmd
}

func UpdateImpl(msg tea.Msg, p paginator.Model) Stepped {
	if msg == nil {
		return Stepped{Model: p}
	}
	next, cmd := p.Update(msg)
	return Stepped{Model: next, Cmd: cmd}
}

var ViewImpl = Paginator.View

func PageImpl(p paginator.Model) int { return p.Page }

func SetPageImpl(page int, p paginator.Model) paginator.Model {
	p.Page = max(0, min(page, p.TotalPages-1))
	return p
}

func PerPageImpl(p paginator.Model) int    { return p.PerPage }
func TotalPagesImpl(p paginator.Model) int { return p.TotalPages }

func SetTotalPagesImpl(pages int, p paginator.Model) paginator.Model {
	p.TotalPages = pages
	return p
}

func SetItemCountImpl(items int, p paginator.Model) paginator.Model {
	p.SetTotalPages(items)
	return p
}

func NextPageImpl(p paginator.Model) paginator.Model {
	p.NextPage()
	return p
}

func PrevPageImpl(p paginator.Model) paginator.Model {
	p.PrevPage()
	return p
}

var OnFirstPageImpl = Paginator.OnFirstPage

var OnLastPageImpl = Paginator.OnLastPage

func ItemsOnPageImpl(items int, p paginator.Model) int { return p.ItemsOnPage(items) }

func SliceBoundsImpl[R any](answer func(int) func(int) R, length int, p paginator.Model) R {
	start, end := p.GetSliceBounds(length)
	return answer(start)(end)
}
