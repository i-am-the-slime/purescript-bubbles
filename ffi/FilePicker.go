package bubbles

import (
	"github.com/charmbracelet/bubbles/v2/filepicker"
	tea "github.com/charmbracelet/bubbletea/v2"
	bt "github.com/i-am-the-slime/purescript-bubbletea/ffi"
	. "github.com/purescript-native/go-runtime"
)

func init() {
	exports := Foreign("Bubbles.FilePicker")

	exports["newImpl"] = func(opts_ Any) Any {
		opts := opts_.(Dict)
		fp := filepicker.New()
		if v := opts["currentDirectory"]; v != nil {
			fp.CurrentDirectory = v.(string)
		}
		if v := opts["allowedTypes"]; v != nil {
			raw := v.([]Any)
			out := make([]string, len(raw))
			for i, s := range raw {
				out[i] = s.(string)
			}
			fp.AllowedTypes = out
		}
		if v := opts["showPermissions"]; v != nil {
			fp.ShowPermissions = v.(bool)
		}
		if v := opts["showSize"]; v != nil {
			fp.ShowSize = v.(bool)
		}
		if v := opts["showHidden"]; v != nil {
			fp.ShowHidden = v.(bool)
		}
		if v := opts["dirAllowed"]; v != nil {
			fp.DirAllowed = v.(bool)
		}
		if v := opts["fileAllowed"]; v != nil {
			fp.FileAllowed = v.(bool)
		}
		if v := opts["autoHeight"]; v != nil {
			fp.AutoHeight = v.(bool)
		}
		if v := opts["height"]; v != nil {
			fp.SetHeight(v.(int))
		}
		if v := opts["cursor"]; v != nil {
			fp.Cursor = v.(string)
		}
		return fp
	}

	exports["init"] = func(fp_ Any) Any {
		return wrap(fp_.(filepicker.Model).Init())
	}

	exports["updateImpl"] = func(msg_, fp_ Any) Any {
		fp := fp_.(filepicker.Model)
		newFp, cmd := fp.Update(msg_.(tea.Msg))
		return Dict{"Tuple": true, "value0": newFp, "value1": wrap(cmd)}
	}

	exports["handleSystemImpl"] = func(sys_, fp_ Any) Any {
		fp := fp_.(filepicker.Model)
		raw := bt.SysMsgRaw(sys_)
		if raw == nil {
			return Dict{"Tuple": true, "value0": fp, "value1": tea.Cmd(nil)}
		}
		newFp, cmd := fp.Update(raw)
		return Dict{"Tuple": true, "value0": newFp, "value1": wrap(cmd)}
	}

	exports["view"] = func(fp_ Any) Any {
		return fp_.(filepicker.Model).View()
	}

	exports["height"] = func(fp_ Any) Any {
		return fp_.(filepicker.Model).Height()
	}

	exports["currentDirectory"] = func(fp_ Any) Any {
		return fp_.(filepicker.Model).CurrentDirectory
	}

	exports["path"] = func(fp_ Any) Any {
		return fp_.(filepicker.Model).Path
	}

	exports["didSelectFileImpl"] = func(sys_, fp_ Any) Any {
		fp := fp_.(filepicker.Model)
		raw := bt.SysMsgRaw(sys_)
		if raw == nil {
			return Dict{"picked": false, "path": ""}
		}
		ok, p := fp.DidSelectFile(raw)
		return Dict{"picked": ok, "path": p}
	}

	exports["didSelectDisabledFileImpl"] = func(sys_, fp_ Any) Any {
		fp := fp_.(filepicker.Model)
		raw := bt.SysMsgRaw(sys_)
		if raw == nil {
			return Dict{"picked": false, "path": ""}
		}
		ok, p := fp.DidSelectDisabledFile(raw)
		return Dict{"picked": ok, "path": p}
	}

	exports["setHeightImpl"] = func(h_, fp_ Any) Any {
		fp := fp_.(filepicker.Model)
		fp.SetHeight(h_.(int))
		return fp
	}
}
