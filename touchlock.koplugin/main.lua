--[[
touchlock.koplugin: minimal swipe-only lock mode for the KOReader reader view.

The plugin has no menu. It registers the Dispatcher action "Touch lock: toggle";
bind it to any gesture in KOReader's gestures menu
(Taps and gestures → Gestures in reader), or to
a key / other Dispatcher trigger, and that gesture toggles the lock. If no
gesture is bound to that action, the default single down-up stroke is used.

While locked, in the reader only horizontal swipes (left/right page turns) and
the bound toggle gesture get through. Everything else is ignored: taps, holds,
pans, pinches, vertical and diagonal swipes (menu, light, refresh...). The
toggle gesture works in every state, even if it is a kind of gesture that is
normally blocked (e.g. a tap in a corner). Menus, dialogs and popups are never
filtered.

The mode starts unlocked after every restart but stays as it was across wake
from sleep.
]]

local Blitbuffer = require("ffi/blitbuffer")
local Dispatcher = require("dispatcher")
local Font = require("ui/font")
local Geom = require("ui/geometry")
local HorizontalGroup = require("ui/widget/horizontalgroup")
local IconWidget = require("ui/widget/iconwidget")
local InputContainer = require("ui/widget/container/inputcontainer")
local Screen = require("device").screen
local Size = require("ui/size")
local TextWidget = require("ui/widget/textwidget")
local UIManager = require("ui/uimanager")
local Widget = require("ui/widget/widget")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local CenterContainer = require("ui/widget/container/centercontainer")
local FrameContainer = require("ui/widget/container/framecontainer")
local VerticalGroup = require("ui/widget/verticalgroup")
local _ = require("gettext")

-- Dispatcher action toggling the lock; the user binds it to a gesture in
-- KOReader's gesture manager. The plugin has no menu of its own.
local ACTION_ID = "touchlock_toggle"
local ACTION_EVENT = "TouchLockToggle"
-- Used when no gesture is bound to the action in KOReader's gesture manager.
local DEFAULT_MULTISWIPE = "south north"

local function normalizeMultiswipe(dirs)
    if type(dirs) == "table" then dirs = table.concat(dirs, " ") end
    return type(dirs) == "string" and dirs or ""
end

local function isDefaultToggleGesture(ges)
    return ges.ges == "multiswipe"
        and normalizeMultiswipe(ges.multiswipe_directions) == DEFAULT_MULTISWIPE
end

-- Whether a KOReader gesture binding (an action list) contains our action.
local function actionListHasToggle(actions)
    if type(actions) ~= "table" then return false end
    if actions[ACTION_ID] ~= nil then return true end
    local order = actions.settings and actions.settings.order
    if type(order) == "table" then
        for _i, name in ipairs(order) do
            if name == ACTION_ID then return true end
        end
    end
    return false
end

-- Small toast at the top of the screen showing a text-sized icon and a short text.
local IconToast = InputContainer:extend{
    file = nil,
    text = nil,
    timeout = 1.5,
    toast = true,
    margin = Size.margin.default,
    padding = Size.padding.default,
    on_close = nil,
}

function IconToast:init()
    local icon_widget = IconWidget:new{
        file = self.file,
        width = Screen:scaleBySize(16),
        height = Screen:scaleBySize(16),
    }
    local text_widget = TextWidget:new{
        text = self.text,
        face = Font:getFace("x_smallinfofont"),
    }
    local content = HorizontalGroup:new{
        align = "center",
        icon_widget,
        Widget:new{ dimen = Geom:new{ w = Screen:scaleBySize(6), h = 1 } },
        text_widget,
    }
    local size = content:getSize()
    self.frame = FrameContainer:new{
        background = Blitbuffer.COLOR_WHITE,
        radius = 0,
        margin = self.margin,
        padding = self.padding,
        CenterContainer:new{
            dimen = Geom:new{ w = size.w, h = size.h },
            content,
        },
    }
    self[1] = VerticalGroup:new{
        align = "center",
        Widget:new{
            dimen = Geom:new{ w = Screen:getWidth(), h = self.margin },
        },
        self.frame,
    }
end

function IconToast:onShow()
    UIManager:setDirty(self, function()
        return "ui", self.frame.dimen
    end)
    if self.timeout then
        self._timeout_cb = function()
            self._timeout_cb = nil
            UIManager:close(self)
        end
        UIManager:scheduleIn(self.timeout, self._timeout_cb)
    end
    return true
end

function IconToast:onCloseWidget()
    UIManager:setDirty(nil, function()
        return "ui", self.frame.dimen
    end)
    if self._timeout_cb then
        UIManager:unschedule(self._timeout_cb)
        self._timeout_cb = nil
    end
    if self.on_close then
        local cb = self.on_close
        self.on_close = nil
        cb()
    end
end

-- Toasts close on user input without swallowing the event.
function IconToast:onKeyPress(key)
    UIManager:close(self)
    return false
end
IconToast.onKeyRepeat = IconToast.onKeyPress

function IconToast:onGesture()
    UIManager:close(self)
    return false
end

-- Let other InputContainer events (resume, input, ...) pass through.
function IconToast:onIgnoreTouchInput()
    return true
end
IconToast.onResume = IconToast.onIgnoreTouchInput
IconToast.onPhysicalKeyboardDisconnected = IconToast.onIgnoreTouchInput
IconToast.onInput = IconToast.onIgnoreTouchInput

local function installHook()
    if UIManager._touchlock_hooked then return end
    UIManager._touchlock_hooked = true
    local orig_sendEvent = UIManager.sendEvent
    UIManager.sendEvent = function(um, event, ...)
        local inst = UIManager._touchlock_instance
        if inst and inst:filter(event) then
            return
        end
        return orig_sendEvent(um, event, ...)
    end
end

local TouchLock = WidgetContainer:extend{
    name = "touchlock",
    is_doc_only = true,
}

function TouchLock:init()
    self.enabled = false
    UIManager._touchlock_instance = self
    installHook()
    self:onDispatcherRegisterActions()
end

function TouchLock:onDispatcherRegisterActions()
    Dispatcher:registerAction(ACTION_ID, {
        category = "none",
        event = ACTION_EVENT,
        title = _("Touch lock: toggle"),
        reader = true,
    })
end

function TouchLock:onTouchLockToggle()
    self:setEnabled(not self.enabled)
    return true
end

function TouchLock:onCloseWidget()
    self:closeToast()
    if UIManager._touchlock_instance == self then
        UIManager._touchlock_instance = nil
    end
end

function TouchLock:closeToast()
    local toast = self._toast
    self._toast = nil
    if toast then
        UIManager:close(toast)
    end
end

function TouchLock:showIconToast(icon, text)
    self:closeToast()
    local toast
    toast = IconToast:new{
        file = self.path .. "/icons/" .. icon .. ".svg",
        text = text,
        on_close = function()
            if self._toast == toast then self._toast = nil end
        end,
    }
    self._toast = toast
    UIManager:show(toast)
end

function TouchLock:setEnabled(on, silent)
    self.enabled = on
    if not silent then
        self:showIconToast(on and "lock" or "lock-open",
            on and _("Touch: locked") or _("Touch: unlocked"))
    end
end

-- True when the reader itself is the topmost real widget (ignores toasts).
function TouchLock:isReaderOnTop()
    local stack = UIManager._window_stack
    if not stack then return false end
    for i = #stack, 1, -1 do
        local w = stack[i].widget
        if w and not w.toast then
            return w == self.ui
        end
    end
    return false
end

-- Whether the raw gesture matches a gesture that KOReader's gesture manager
-- has bound to our toggle action.
function TouchLock:matchesGestureId(ges, id)
    if type(id) ~= "string" then return false end

    local multi = id:match("^multiswipe_(.+)$")
    if multi then
        return ges.ges == "multiswipe"
            and multi == normalizeMultiswipe(ges.multiswipe_directions):gsub(" ", "_")
    end
    if id == "multiswipe" then return false end

    local two_dir = id:match("^two_finger_swipe_(.+)$")
    if two_dir and ges.direction ~= two_dir then return false end

    if id:match("^one_finger_swipe_") then
        local dirs = { _down = "south", _up = "north", _right = "east", _left = "west" }
        local suffix = id:match("(_[a-z]+)$")
        if not suffix or ges.direction ~= dirs[suffix] then return false end
    end

    if id == "short_diagonal_swipe" then
        local d = ges.direction
        if not (d == "northeast" or d == "northwest"
                or d == "southeast" or d == "southwest") then
            return false
        end
        if not ges.distance or ges.distance > Screen:scaleBySize(300) then
            return false
        end
    end

    local rot = id:match("^rotate_(.+)$")
    if rot and ges.direction ~= rot then return false end

    -- Gesture type and screen zone are matched by the touch zone KOReader
    -- registered for this gesture, so custom corner/edge sizes are honored.
    local zone = self.ui and self.ui._zones and self.ui._zones[id]
    if not zone or not zone.gs_range or not zone.gs_range:match(ges) then
        return false
    end

    -- KOReader ignores hold corners while that option is on; the binding
    -- would not run then, so don't treat it as the toggle gesture either.
    if ges.ges == "hold" then
        local gestures = self.ui and self.ui.gestures
        if (gestures and gestures.ignore_hold_corners)
                or G_reader_settings:isTrue("ignore_hold_corners") then
            return false
        end
    end
    return true
end

function TouchLock:hasToggleBinding()
    local gestures = self.ui and self.ui.gestures
    local bindings = gestures and gestures.gestures
    if type(bindings) ~= "table" then return false end
    for _id, actions in pairs(bindings) do
        if actionListHasToggle(actions) then
            return true
        end
    end
    return false
end

function TouchLock:isToggleGesture(ges)
    local gestures = self.ui and self.ui.gestures
    local bindings = gestures and gestures.gestures
    if type(bindings) ~= "table" then return false end
    for id, actions in pairs(bindings) do
        if actionListHasToggle(actions) and self:matchesGestureId(ges, id) then
            return true
        end
    end
    return false
end

-- Returns true if the event must NOT reach the rest of KOReader.
function TouchLock:filter(event)
    if event.handler ~= "onGesture" then return false end
    local ges = event.args and event.args[1]
    if type(ges) ~= "table" then return false end
    if not self:isReaderOnTop() then return false end

    local has_binding = self:hasToggleBinding()

    -- No gesture bound to the Dispatcher action: fall back to the old fixed
    -- single down-up stroke, handled here in every state.
    if not has_binding and isDefaultToggleGesture(ges) then
        self:setEnabled(not self.enabled)
        return true
    end

    if not self.enabled then return false end

    -- Let the gesture bound to the toggle action reach KOReader, which runs the
    -- Dispatcher action (onTouchLockToggle). This works even when the gesture is
    -- a tap or another kind that would normally be blocked while locked.
    if has_binding and self:isToggleGesture(ges) then return false end

    if ges.ges == "swipe" and (ges.direction == "east" or ges.direction == "west") then
        return false
    end
    return true
end

return TouchLock
