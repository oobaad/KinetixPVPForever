local _, ns = ...
if not ns.NAME then return end

-- How the pages write dates and times.

local Dates = {}
ns.Dates = Dates
local W, Game = ns.W, ns.Game

local CALENDAR, MINUTE, HOUR, DAY = "%Y %m %d", 60, 3600, 86400

-- A date, "December 19", by the day's number (Game.DayOf): its noon in no time zone at all ("!"), and in short, "Dec 19";
-- and with its day of the week before it, as "Saturday, December 19", "Saturday, Dec 19" and "Sat, Dec 19".
local function In(words, day)
    local at = day * DAY + 43200
    return date(words, at) .. tonumber(date("!%d", at))
end
function Dates.Date(day) return In("!%B ", day) end
function Dates.DateShort(day) return In("!%b ", day) end
function Dates.DayName(day) return In("!%A, %B ", day) end
function Dates.DayLine(day) return In("!%A, %b ", day) end
function Dates.DayShort(day) return In("!%a, %b ", day) end

-- A time of day: "9:35 PM".
function Dates.Clock(at) return (date("%I:%M %p", at):gsub("^0", "")) end

-- How long ago something was: "12 min ago", "2 hours ago", "Yesterday", "3 days ago"; and when, by the calendar: "Today,
-- 9:40 PM", "Monday, December 21". nil for no time.
function Dates.Ago(at)
    if not at then return nil end
    local now = Game.Time()
    local past = math.max(0, now - at)
    if past < HOUR then return W.MINUTES_AGO:format(math.max(1, math.floor(past / MINUTE))) end
    if past < DAY / 2 or date(CALENDAR, at) == date(CALENDAR, now) then
        local hours = math.floor(past / HOUR)
        return hours == 1 and W.HOUR_AGO or W.HOURS_AGO:format(hours)
    end
    if date(CALENDAR, at) == date(CALENDAR, now - DAY) then return W.YESTERDAY end
    return W.DAYS_AGO:format(math.max(2, math.floor(past / DAY + 0.5)))
end
-- The day alone: "Today", "Yesterday", "Monday, December 21".
function Dates.On(at)
    local day, now = date(CALENDAR, at), Game.Time()
    if day == date(CALENDAR, now) then return W.TODAY end
    if day == date(CALENDAR, now - DAY) then return W.YESTERDAY end
    return date("%A, %B ", at) .. tonumber(date("%d", at))
end
function Dates.When(at)
    if not at then return nil end
    local day, now = date(CALENDAR, at), Game.Time()
    if day == date(CALENDAR, now) then return W.TODAY_AT:format(Dates.Clock(at)) end
    if day == date(CALENDAR, now - DAY) then return W.YESTERDAY_AT:format(Dates.Clock(at)) end
    return Dates.On(at)
end
