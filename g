--============ MoneX Smoky Glass Theme (paste at the very END of your script) ============
task.delay(0.8, function() -- wait for the intro fade to finish
	local app = env.UgcAnimStudio
	if not app then return end
	local g, mf = app.gui, app.main
	local Lighting = game:GetService("Lighting")
	local WHITE_ = Color3.new(1, 1, 1)

	-- 1) charcoal palette
	local new_ = {
		bg = Color3.fromRGB(14, 15, 18), panel = Color3.fromRGB(22, 23, 28),
		surface = Color3.fromRGB(38, 40, 47), surfaceHi = Color3.fromRGB(72, 75, 85),
		overlay = Color3.fromRGB(10, 11, 14), stroke = WHITE_,
	}
	local swaps = {}
	for key, col in pairs(new_) do
		swaps[#swaps + 1] = {C[key], col}
		C[key] = col
	end
	local function swap(col)
		for _, p in ipairs(swaps) do
			if col == p[1] then return p[2] end
		end
		return col
	end

	-- 2) glass style for every element, including ones created later
	local done = setmetatable({}, {__mode = "k"})
	local function keepAbove(o, prop, minValue, allow)
		local function fix()
			if o[prop] < minValue and (not allow or allow()) then o[prop] = minValue end
		end
		o:GetPropertyChangedSignal(prop):Connect(fix)
		fix()
	end

	local function style(o)
		if done[o] or o.Name == "Gloss" then return end
		done[o] = true

		if o:IsA("UIStroke") then
			o.Color = swap(o.Color)
			keepAbove(o, "Transparency", 0.72, function() return o.Thickness <= 1 end)
			return
		end
		if not o:IsA("GuiObject") then return end
		if o.Parent and o.Parent.Name == "TypeFX" then return end -- typing cursor

		o.BackgroundColor3 = swap(o.BackgroundColor3)
		local st = btnState[o]
		if st then st.bg = swap(st.bg) end

		local visibleBg = o.BackgroundTransparency < 1
		keepAbove(o, "BackgroundTransparency", o == mf and 0.42 or 0.34, function()
			return o.BackgroundTransparency ~= 1
		end)

		-- round floating buttons
		local sz = o.Size
		if o:IsA("TextButton") and sz.X.Scale == 0 and sz.X.Offset > 0 and sz.X.Offset == sz.Y.Offset then
			local c = o:FindFirstChildOfClass("UICorner") or Instance.new("UICorner", o)
			c.CornerRadius = UDim.new(1, 0)
			o.TextColor3 = (o.TextColor3 == C.gold) and C.gold or WHITE_
		end

		local rounded = o:FindFirstChildOfClass("UICorner")
		if not (visibleBg and rounded) then return end

		-- thin white glass border
		if not o:FindFirstChildOfClass("UIStroke") then
			local s_ = Instance.new("UIStroke")
			s_.Color, s_.Thickness, s_.Transparency = WHITE_, 1, 0.82
			s_.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			s_.Parent = o
		end
		-- soft top-to-bottom reflection
		if not o:IsA("ViewportFrame") and not o:FindFirstChildOfClass("UIGradient") then
			local gr = Instance.new("UIGradient")
			gr.Rotation = 90
			gr.Color = ColorSequence.new(WHITE_, Color3.fromRGB(188, 190, 200))
			gr.Parent = o
		end
	end

	-- 3) glossy shine on the main window
	local gloss = Instance.new("Frame")
	gloss.Name = "Gloss"
	gloss.Size = UDim2.fromScale(1, 0.4)
	gloss.BackgroundColor3 = WHITE_
	gloss.BackgroundTransparency = 0
	gloss.BorderSizePixel = 0
	gloss.ZIndex = 0
	local gg = Instance.new("UIGradient")
	gg.Rotation = 90
	gg.Transparency = NumberSequence.new(0.9, 1)
	gg.Parent = gloss
	Instance.new("UICorner", gloss).CornerRadius = UDim.new(0, s(16))
	gloss.Parent = mf

	style(mf)
	for _, o in ipairs(g:GetDescendants()) do style(o) end
	g.DescendantAdded:Connect(function(o)
		task.defer(function()
			if o.Parent then style(o) end
		end)
	end)

	-- 4) MoneX name and clean icons
	g.Name = "MoneX"
	for _, o in ipairs(g:GetDescendants()) do
		if o:IsA("TextLabel") then
			if o.Text == "Animation Studio" then o.Text = "MoneX"
			elseif o.Text == "FE UGC bundles" then o.Text = "Animation Studio"
			elseif o.Text == "A" then o.Text = "M" end
		elseif o:IsA("TextButton") and o.Text == "UGC" then
			o.Text = "MX"
		end
	end
	local top = mf:FindFirstChild("Top")
	if top then
		local round_ = {}
		for _, o in ipairs(top:GetChildren()) do
			if o:IsA("TextButton") then round_[#round_ + 1] = o end
		end
		table.sort(round_, function(a, b) return a.Position.X.Offset > b.Position.X.Offset end)
		if round_[1] then round_[1].Text = utf8.char(215) end   -- close
		if round_[2] then round_[2].Text = utf8.char(8211) end  -- minimize
	end

	-- 5) frosted background blur (only while the window is open)
	local old = Lighting:FindFirstChild("MoneXBlur")
	if old then old:Destroy() end
	local blur = Instance.new("BlurEffect")
	blur.Name = "MoneXBlur"
	blur.Size = mf.Visible and 18 or 0
	blur.Parent = Lighting
	mf:GetPropertyChangedSignal("Visible"):Connect(function()
		tw(blur, 0.3, {Size = mf.Visible and 18 or 0})
	end)
	g.Destroying:Connect(function() blur:Destroy() end)
end)
