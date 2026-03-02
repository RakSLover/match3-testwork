-- main.lua

local GameModel = require("model")
local model = GameModel.new()
model:dump()

print("Enter: m x y d   (x y from 0-9, d = l r u d)   or q to quit")

while true do
    io.write("> ")
    local line = io.read("*line") or ""
    local input = line:match("^%s*(.-)%s*$"):lower()

    if input == "" then goto continue end

    if input == "q" or input == "quit" then
        print("Goodbye!")
        break
    end

    local sx, sy, d = input:match("^m%s+(%d+)%s+(%d+)%s*([lrud])%s*$")

    if sx and sy and d then
        local x = tonumber(sx)
        local y = tonumber(sy)

        if model:move(x, y, d) then
            model:dump()

            local tick_count = 0
            while model:tick() do
                tick_count = tick_count + 1
                print("  tick " .. tick_count)
                model:dump()
            end

            if tick_count == 0 then
                print("  (no matches)")
            end

            -- если после всего этого ничего не происходит — перемешиваем
            if not model:tick() then   -- простой тест: если следующий тик ничего не меняет
                model:mix()
                model:dump()
            end
        end
    else
        print("Format: m x y d    example: m 4 5 r")
        print("Exit: q")
    end

    ::continue::
end