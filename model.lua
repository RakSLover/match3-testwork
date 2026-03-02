-- model.lua

local GameModel = {}
GameModel.__index = GameModel

function GameModel.new()
    local self = setmetatable({}, GameModel)
    self:init()
    return self
end

function GameModel:init()
    self.width = 10
    self.height = 10
    self.grid = {}

    math.randomseed(os.time())

    for y = 0, self.height - 1 do
        self.grid[y] = {}
        for x = 0, self.width - 1 do
            self.grid[y][x] = string.char(65 + math.random(0, 5))
        end
    end
end

function GameModel:dump()
    io.write("    ")
    for x = 0, self.width - 1 do io.write(x%10 .. " ") end
    io.write("\n   ")
    for _ = 0, self.width - 1 do io.write("--") end
    io.write("\n")

    for y = 0, self.height - 1 do
        io.write(string.format("%2d |", y))
        for x = 0, self.width - 1 do
            local c = self.grid[y][x] or "."
            io.write(" " .. c .. " ")
        end
        io.write("\n")
    end
    io.write("\n")
end

--  цикл обработки: удаление падение заполнение
-- возвращает true если что-то изменилось
function GameModel:tick()
    local removed = self:removeMatches()
    if not removed then return false end

    self:drop()
    self:fill()
    return true
end

-- находит и удаляет все комбинации 3+ в ряд
function GameModel:removeMatches()
    local to_remove = {}

    -- горизонталь
    for y = 0, self.height - 1 do
        local count = 1
        local prev = self.grid[y][0]
        local start = 0

        for x = 1, self.width - 1 do
            local curr = self.grid[y][x]
            if curr == prev and curr then
                count = count + 1
            else
                if count >= 3 then
                    for i = start, x-1 do to_remove[i..","..y] = true end
                end
                count = 1
                prev = curr
                start = x
            end
        end
        if count >= 3 then
            for i = start, self.width-1 do to_remove[i..","..y] = true end
        end
    end

    -- вертикаль
    for x = 0, self.width - 1 do
        local count = 1
        local prev = self.grid[0][x]
        local start = 0

        for y = 1, self.height - 1 do
            local curr = self.grid[y][x]
            if curr == prev and curr then
                count = count + 1
            else
                if count >= 3 then
                    for i = start, y-1 do to_remove[x..","..i] = true end
                end
                count = 1
                prev = curr
                start = y
            end
        end
        if count >= 3 then
            for i = start, self.height-1 do to_remove[x..","..i] = true end
        end
    end

    if next(to_remove) == nil then return false end

    for key in pairs(to_remove) do
        local x, y = key:match("(%d+),(%d+)")
        self.grid[tonumber(y)][tonumber(x)] = nil
    end

    return true
end

-- падение вниз
function GameModel:drop()
    for x = 0, self.width - 1 do
        local write = self.height - 1
        for read = self.height - 1, 0, -1 do
            local c = self.grid[read][x]
            if c then
                self.grid[write][x] = c
                if write ~= read then self.grid[read][x] = nil end
                write = write - 1
            end
        end
    end
end

-- заполнение верха новыми камнями
function GameModel:fill()
    for x = 0, self.width - 1 do
        for y = 0, self.height - 1 do
            if not self.grid[y][x] then
                self.grid[y][x] = string.char(65 + math.random(0, 5))
            else
                break
            end
        end
    end
end

-- свап двух соседних клеток
function GameModel:move(fromX, fromY, dir)
    fromX = tonumber(fromX)
    fromY = tonumber(fromY)

    if not fromX or not fromY or fromX < 0 or fromX >= self.width or fromY < 0 or fromY >= self.height then
        print("Error: coordinates out of bounds (0-9)")
        return false
    end

    local dx, dy = 0, 0
    if dir == "l" then dx = -1
    elseif dir == "r" then dx = 1
    elseif dir == "u" then dy = -1
    elseif dir == "d" then dy = 1
    else
        print("Error: direction must be l r u d")
        return false
    end

    local tx = fromX + dx
    local ty = fromY + dy

    if tx < 0 or tx >= self.width or ty < 0 or ty >= self.height then
        print("Error: target out of bounds")
        return false
    end

    local temp = self.grid[fromY][fromX]
    self.grid[fromY][fromX] = self.grid[ty][tx]
    self.grid[ty][tx] = temp

    print(string.format("Move: (%d,%d) %s → (%d,%d)", fromX, fromY, dir, tx, ty))
    return true
end

--  перемешивание (без сложной проверки наличия ходов)
function GameModel:mix()
    print("[mix] reshuffling board")
    self:init()
    -- убираем начальные комбинации
    while self:tick() do end
    print("[mix] done")
end

return GameModel