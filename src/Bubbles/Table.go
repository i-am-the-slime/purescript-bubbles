package ffi

import (
	"charm.land/bubbles/v2/table"
	tea "charm.land/bubbletea/v2"
	"charm.land/lipgloss/v2"
)

type Table = table.Model

var (
	DefaultHeaderStyle   = table.DefaultStyles().Header
	DefaultCellStyle     = table.DefaultStyles().Cell
	DefaultSelectedStyle = table.DefaultStyles().Selected
)

func NewImpl(titles []string, widths []int, rows [][]string, width, height int, focused bool, header, cell, selected lipgloss.Style) table.Model {
	cols := toColumns(titles, widths)
	t := table.New(
		table.WithColumns(cols),
		table.WithRows(toRows(rows)),
		table.WithHeight(height),
		table.WithFocused(focused),
		table.WithStyles(table.Styles{Header: header, Cell: cell, Selected: selected}),
	)
	if width > 0 {
		t.SetWidth(width)
	} else {
		t.SetWidth(fittingWidth(cols, cell))
	}
	return t
}

func fittingWidth(cols []table.Column, cell lipgloss.Style) int {
	total := 0
	for _, c := range cols {
		total += c.Width + cell.GetHorizontalFrameSize()
	}
	return total
}

func toColumns(titles []string, widths []int) []table.Column {
	cols := make([]table.Column, len(titles))
	for i := range titles {
		cols[i] = table.Column{Title: titles[i], Width: widths[i]}
	}
	return cols
}

func toRows(rows [][]string) []table.Row {
	out := make([]table.Row, len(rows))
	for i, r := range rows {
		out[i] = table.Row(r)
	}
	return out
}

type Stepped struct {
	Model table.Model
	Cmd   tea.Cmd
}

func UpdateImpl(msg tea.Msg, t table.Model) Stepped {
	if msg == nil {
		return Stepped{Model: t}
	}
	next, cmd := t.Update(msg)
	return Stepped{Model: next, Cmd: cmd}
}

var ViewImpl = Table.View

func SelectedRowImpl[R any](nothing R, just func([]string) R, t table.Model) R {
	row := t.SelectedRow()
	if row == nil {
		return nothing
	}
	return just([]string(row))
}

func CursorImpl(t table.Model) int { return t.Cursor() }

func SetCursorImpl(n int, t table.Model) table.Model {
	t.SetCursor(n)
	return t
}

func RowsImpl(t table.Model) [][]string {
	rows := t.Rows()
	out := make([][]string, len(rows))
	for i, r := range rows {
		out[i] = []string(r)
	}
	return out
}

func SetRowsImpl(rows [][]string, t table.Model) table.Model {
	t.SetRows(toRows(rows))
	return t
}

func ColumnTitlesImpl(t table.Model) []string {
	cols := t.Columns()
	out := make([]string, len(cols))
	for i, c := range cols {
		out[i] = c.Title
	}
	return out
}

func ColumnWidthsImpl(t table.Model) []int {
	cols := t.Columns()
	out := make([]int, len(cols))
	for i, c := range cols {
		out[i] = c.Width
	}
	return out
}

func SetColumnsImpl(titles []string, widths []int, t table.Model) table.Model {
	t.SetColumns(toColumns(titles, widths))
	return t
}

var FocusedImpl = Table.Focused

func FocusImpl(t table.Model) table.Model {
	t.Focus()
	return t
}

func BlurImpl(t table.Model) table.Model {
	t.Blur()
	return t
}

func MoveUpImpl(n int, t table.Model) table.Model {
	t.MoveUp(n)
	return t
}

func MoveDownImpl(n int, t table.Model) table.Model {
	t.MoveDown(n)
	return t
}

func GotoTopImpl(t table.Model) table.Model {
	t.GotoTop()
	return t
}

func GotoBottomImpl(t table.Model) table.Model {
	t.GotoBottom()
	return t
}

func WidthImpl(t table.Model) int { return t.Width() }

func SetWidthImpl(width int, t table.Model) table.Model {
	t.SetWidth(width)
	return t
}

func HeightImpl(t table.Model) int { return t.Height() }

func SetHeightImpl(height int, t table.Model) table.Model {
	t.SetHeight(height)
	return t
}
