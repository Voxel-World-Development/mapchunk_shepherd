--[[
    This is a part of "Mapchunk Shepherd".
    Copyright (C) 2024 Jan Wielkiewicz <tona_kosmicznego_smiecia@interia.pl>

    This program is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 3 of the License, or
    (at your option) any later version.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program.  If not, see <https://www.gnu.org/licenses/>.
--]]

-- Globals
local ms = mapchunk_shepherd

-- Allows functions to accept both normal tables and multiple unpacked arguments.
function ms.unpack_args(...)
    local args = {...}
    if type(args[1]) == "table" then
        return args[1]
    end
    return args
end


-- scan env_meta.txt to get gametime during startup, when core func won't work
local startup_time
local wpath = minetest.get_worldpath()
local env = io.open(wpath.."/env_meta.txt", "r")

while true do
    if not env then break end
    local line = env:read()
    if not line then break end
    if string.match(line, "game_time") then
        local time = string.gsub(line, "game_time = ", "")
        startup_time = tonumber(time) -- done in two steps for luanti reasons
        break
    end
end
env:close()

function ms.get_gametime()
    if startup_time then return startup_time
    else return core.get_gametime()
    end
end

-- Clear the variable after startup is done, as core.get_gametime() works now

if core.after then -- core.after is nil if we don't check it?! What the heck?
    core.after(1, function() startup_time = nil end)
end
-- core.after(1, function() startup_time = nil end) -- Errors out here
