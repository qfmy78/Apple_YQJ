--[[
RobloxDrawImport.lua
把 image_to_roblox.py 生成的像素数据画到 Roblox 世界里。

使用方法：
  1. 把生成的 pixel_data.lua 放进 ServerScriptService，重命名为 PixelData
  2. 把本脚本作为 Script（普通脚本）放进 ServerScriptService
  3. 按需修改下面的 CONFIG，启动游戏即可看到画好的像素画

支持两种画板形态：
  - "wall" : 竖直墙面（像挂在墙上的画）
  - "floor": 水平地面

重要：请仅在你自己开发或已获授权的 Roblox 体验中使用。
      不要用它对第三方游戏做自动化作弊或绕过机制。
]]

local PixelData = require(script.Parent:WaitForChild("PixelData"))

local CONFIG = {
	cellSize = 0.6,                    -- 每个像素方块的边长（studs）
	thickness = 0.2,                   -- 方块厚度
	gap = 0.05,                        -- 方块间距
	orientation = "wall",              -- "wall" 或 "floor"
	startPosition = Vector3.new(0, 8, 0), -- 画板左上角位置
	parentName = "ImportedArt",        -- 画板容器名（workspace 下）
}

local function hexToColor3(hex)
	return Color3.fromRGB(
		tonumber(hex:sub(1, 2), 16),
		tonumber(hex:sub(3, 4), 16),
		tonumber(hex:sub(5, 6), 16)
	)
end

local function clearOld()
	local old = workspace:FindFirstChild(CONFIG.parentName)
	if old then
		old:Destroy()
	end
end

local function draw()
	clearOld()

	local folder = Instance.new("Folder")
	folder.Name = CONFIG.parentName
	folder.Parent = workspace

	local w = PixelData.width
	local h = PixelData.height
	local step = CONFIG.cellSize + CONFIG.gap

	for y = 1, h do
		for x = 1, w do
			local idx = (y - 1) * w + x
			local hex = PixelData.pixels[idx]
			if hex then
				local part = Instance.new("Part")
				part.Name = string.format("Px_%d_%d", x, y)
				part.Anchored = true

				if CONFIG.orientation == "wall" then
					-- 竖直画板：厚度沿 Z 轴
					part.Size = Vector3.new(CONFIG.cellSize, CONFIG.cellSize, CONFIG.thickness)
					part.Position = CONFIG.startPosition
						+ Vector3.new((x - 1) * step, -(y - 1) * step, 0)
				else
					-- 水平画板：厚度沿 Y 轴
					part.Size = Vector3.new(CONFIG.cellSize, CONFIG.thickness, CONFIG.cellSize)
					part.Position = CONFIG.startPosition
						+ Vector3.new((x - 1) * step, 0, (y - 1) * step)
				end

				part.Color = hexToColor3(hex)
				part.Parent = folder
			end
		end
	end

	print(("[RobloxDrawImport] 已绘制 %dx%d 像素画"):format(w, h))
end

draw()

return {
	draw = draw,
	clear = clearOld,
}
