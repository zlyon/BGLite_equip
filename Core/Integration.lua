local AddonName, ns = ...

local IsAddOnLoaded = IsAddOnLoaded or C_AddOns.IsAddOnLoaded

local function IsLoadBiaoGe()
    return IsAddOnLoaded("BiaoGe") or IsAddOnLoaded("BiaoGeX") or IsAddOnLoaded(AddonName)
end

local function HookTuanJian()
    if type(TJ) == "table" and type(TJ.IsLoadBiaoGe) == "function" then
        TJ.IsLoadBiaoGe = IsLoadBiaoGe
    end
    local t = _G.TuanJian
    if type(t) == "table" and t.LibBG ~= nil and t.BiaoGeName ~= nil then
        t.BiaoGeName = ns.equipTitle or "BGLite_equip补充包"
    end
end

-- ===== 喵影 BIS 配装（MYGear）心愿单适配 =====
-- 2026-12-10 玩家报：喵影「添加心愿单」聊天框提示成功，但 BGLite 心愿单 / 装备库
-- 里一件都没有；手动加进去的，在喵影里又取消不掉。
-- 根因在喵影自己的 DB/SourcesDB.lua：MapId2RaidName 只映射了 MC / SSC / NAXX /
-- TOC / SW / ULD 六张表，P7 三本的 3457（卡拉赞）、3923（格鲁尔）、3836（玛瑟里顿）
-- 全都没有 → GetItemSourceRaidName 返回 nil → 装备被静默跳过（失败列表为空，
-- 所以照样打印「添加成功」），BG.SetHope 一次都没被调用过。
-- 这里不动喵影任何文件，只包一层它的函数：原函数返回 nil 时，直接问 BGLite
-- 「这件装备在哪张表的掉落里」，命中就返回那张表的键（P7 即 P7titan）。
-- 好处：不写死表键，官方以后加副本也能自动兜住；喵影更新覆盖不到我们。
local function ListHasID(t, itemID)
    for i = 1, #t do
        if t[i] == itemID then return true end
    end
    return false
end

local function FindFBByItem(itemID)
    if type(itemID) ~= "number" then return nil end
    if type(BG) ~= "table" or type(BG.Loot) ~= "table" then return nil end
    for _, FB in ipairs(BG.FBtable or {}) do
        local loot = BG.Loot[FB]
        if type(loot) == "table" then
            -- loot[难度]["bossN"] / "bossNother" 是纯数字数组；
            -- ExchangeItems[兑换物ID] 是「可兑换装备」数组，兑换出来的装备也算这张表。
            -- Currency 里存的是货币/数量字段，数字会和物品 ID 撞车，跳过。
            for k, v in pairs(loot) do
                if k ~= "Currency" and type(v) == "table" then
                    if ListHasID(v, itemID) then return FB end
                    for _, list in pairs(v) do
                        if type(list) == "table" and ListHasID(list, itemID) then
                            return FB
                        end
                    end
                end
            end
        end
    end
    return nil
end

local function HookMyGear()
    if BG.equipMyGearHooked then return end
    local MY = _G["_MY"]                    -- 喵影 Init.lua: _G['_MY'] = private
    if type(MY) ~= "table" then return end
    local orig = MY.GetItemSourceRaidName
    if type(orig) ~= "function" then return end
    BG.equipMyGearHooked = true
    -- _MY 的元表 __newindex 会拒绝覆盖已存在的键（Can't overwrite exist key），
    -- 只能用 rawset 绕过去
    rawset(MY, "GetItemSourceRaidName", function(itemID)
        local ok, raidName, tokenID = pcall(orig, itemID)
        if not ok then return nil end
        if raidName then return raidName, tokenID end
        local FB = FindFBByItem(itemID)
        if FB then return FB, tokenID end
        return nil, tokenID
    end)
end

do
    local f = CreateFrame("Frame")
    f:RegisterEvent("ADDON_LOADED")
    f:SetScript("OnEvent", function(self, _, name)
        if name == "TuanJian" then
            HookTuanJian()
        elseif name == "MYGear" then
            HookMyGear()
        end
    end)
    -- 本插件按字母序先于 MYGear 加载，正常靠事件触发；万一 MYGear 已在，立即补挂
    if IsAddOnLoaded("MYGear") then
        HookMyGear()
    end
end

BGE.Init3(HookTuanJian)

BGE.Init(function()
    if not BG.MainFrame then return end

    do
        if BG.HopeUI then
            for k, FB in pairs(BG.FBtable) do
                local ok, err = pcall(BG.HopeUI, FB)
                if not ok then
                    print("|cffff5555[BGLite_equip] HopeUI(" .. tostring(FB) .. ") 错误:|r " .. tostring(err))
                end
            end
        end
        -- BGLite 构建主界面时已经调用过 BG.CreateBossModel，这里只在完全缺失时补建。
        -- 无条件再建一次会生成第二套全新的模型：新建的 PlayerModel 默认是显示的，
        -- 而选项页里的隐藏只对当时已存在的那套生效，于是重载后“显示BOSS模型”明明没勾，
        -- 模型照样出现（那是后建的重复模型）。同时两套模型重叠，渲染开销也翻倍。
        if BG.CreateBossModel and (not BG.bossModels or #BG.bossModels == 0) then
            pcall(BG.CreateBossModel)
        end
        if not BG.IsRetail and BG.HopeDaoChuUI then
            pcall(BG.HopeDaoChuUI)
        end
        if BG.HistoryUI then
            pcall(BG.HistoryUI)
        end
        if BG.FilterClassItemUI then
            pcall(BG.FilterClassItemUI)
        end
        if BG.ItemLibUI then
            pcall(BG.ItemLibUI)
        end
    end

    -- 副本标签切换：BGLite 精简版的 BG.ClickFBbutton 只切了「表格」和「对账」两页，
    -- 心愿清单那一支被砍掉了（BiaoGeX 原版 Core/BiaoGe.lua 里是
    -- `elseif BG.HopeMainFrame:IsVisible() then ... HopeFrame:Show()`）。
    -- 后果：在心愿清单页点副本标签，BG.FB1 变了、心愿数据也刷新了，但显示的还是
    -- 上一个副本的格子，必须关窗重开（OnShow 里才用新的 BG.FB1 去 Show）才切换。
    -- BGLite 是纯净版不能改，这里用 hooksecurefunc 把缺的一支补上。
    if BG.HopeMainFrame and BG.ClickFBbutton and not BG.equipHopeSwitchHooked then
        BG.equipHopeSwitchHooked = true
        hooksecurefunc(BG, "ClickFBbutton", function(FB)
            if type(FB) ~= "string" then return end
            if not (BG.HopeMainFrame and BG.HopeMainFrame:IsVisible()) then return end
            local target = BG["HopeFrame" .. FB]
            if not target then return end
            for _, _FB in ipairs(BG.FBtable) do
                local f = BG["HopeFrame" .. _FB]
                if f and f ~= target then
                    f:Hide()
                end
            end
            -- 目标页已经是显示状态就别再 Show，免得白白重跑一次 OnShow 里的整理
            if not target:IsShown() then
                target:Show()
            end
        end)
    end

    -- 兜底：按存档里的“显示BOSS模型”再同步一次。BGLite 的隐藏只发生在选项页构建那一刻，
    -- 之后任何新建的模型都不会自动遵守这个开关，这里统一收口，避免再出现“没勾却显示”。
    if BG.bossModels then
        local show = BiaoGe and BiaoGe.options and BiaoGe.options.model == 1
        for _, model in ipairs(BG.bossModels) do
            if show then
                model:Show()
            else
                model:Hide()
            end
        end
    end
end)
