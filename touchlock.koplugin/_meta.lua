local _ = require("gettext")
return {
    name = "touchlock",
    fullname = _("Touch lock"),
    version = "0.1.0",
    description = _([[Swipe-only lock: bind the "Touch lock: toggle" Dispatcher action to any gesture (default: one down-up stroke); while locked, only left/right swipes turn pages.]]),
}