package ffi

import (
	"charm.land/bubbles/v2/paginator"
	tea "charm.land/bubbletea/v2"
)

type Paginator = paginator.Model

func NewImpl(perPage, totalPages, itemCount int32, dots bool, activeDot, inactiveDot string) paginator.Model {
	p := paginator.New(paginator.WithPerPage(int(perPage)), paginator.WithTotalPages(int(totalPages)))
	if itemCount > 0 {
		p.SetTotalPages(int(itemCount))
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

func ViewImpl(p paginator.Model) string { return p.View() }

func PageImpl(p paginator.Model) int32 { return int32(p.Page) }

func SetPageImpl(page int32, p paginator.Model) paginator.Model {
	p.Page = max(0, min(int(page), p.TotalPages-1))
	return p
}

func PerPageImpl(p paginator.Model) int32    { return int32(p.PerPage) }
func TotalPagesImpl(p paginator.Model) int32 { return int32(p.TotalPages) }

func SetTotalPagesImpl(pages int32, p paginator.Model) paginator.Model {
	p.TotalPages = int(pages)
	return p
}

func SetItemCountImpl(items int32, p paginator.Model) paginator.Model {
	p.SetTotalPages(int(items))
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

func OnFirstPageImpl(p paginator.Model) bool { return p.OnFirstPage() }
func OnLastPageImpl(p paginator.Model) bool  { return p.OnLastPage() }

func ItemsOnPageImpl(items int32, p paginator.Model) int32 { return int32(p.ItemsOnPage(int(items))) }

func SliceBoundsImpl[R any](answer func(int32) func(int32) R, length int32, p paginator.Model) R {
	start, end := p.GetSliceBounds(int(length))
	return answer(int32(start))(int32(end))
}
