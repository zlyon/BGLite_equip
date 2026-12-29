if ZL.IsBlackListPlayer then return end
local AddonName, nsAll = ...
local ns = nsAll.ZL
if not ns then
    ns = {}
    nsAll.ZL = ns
    setmetatable(ns, {
        __index = function(_, k)
            if k == "Menu" or k == "Maxb" or k == "HopeMaxi" or k == "HopeMaxb" or k == "HopeMaxn" then
                return nsAll[k]
            end
        end,
    })
end

local LibBG = ns.LibBG
local L = ns.L
local GetClassColor = ns.GetClassColor

local RR = ns.RR
local NN = ns.NN
local RN = ns.RN
local Size = ns.Size
local RGB = ns.RGB
local RGB_16 = ns.RGB_16
local GetClassRGB = ns.GetClassRGB
local SetClassCFF = ns.SetClassCFF
local GetText_T = ns.GetText_T
local AddTexture = ns.AddTexture
local GetItemID = ns.GetItemID
local Round = ns.Round

local pt = print

local realmID = BG.GetRealmID()

local FBCD = "RaidCD"
local MONEY = "MONEY"

ZL.Init(function()
    BGLite_equip.ZL[FBCD] = BGLite_equip.ZL[FBCD] or {}
    BGLite_equip.ZL[FBCD][realmID] = BGLite_equip.ZL[FBCD][realmID] or {}

    BGLite_equip.ZL[MONEY] = BGLite_equip.ZL[MONEY] or {}
    BGLite_equip.ZL[MONEY][realmID] = BGLite_equip.ZL[MONEY][realmID] or {}
    BGLite_equip.ZL[MONEY][realmID][ZL.myName] = BGLite_equip.ZL[MONEY][realmID][ZL.myName] or {}

    BGLite_equip.ZL.roleOverviewNote = BGLite_equip.ZL.roleOverviewNote or {}
    BGLite_equip.ZL.roleOverviewNote[realmID] = BGLite_equip.ZL.roleOverviewNote[realmID] or {}

    -- 选择初始化
    if not BGLite_equip.ZL.FBCDchoice then
        BGLite_equip.ZL.FBCDchoice = {}
        ZL.Once("FBCDchoice", 260918, function()
            BGLite_equip.ZL.FBCDchoice.OLforever = 1
            BGLite_equip.ZL.FBCDchoice.HSforever = 1
            BGLite_equip.ZL.FBCDchoice.BDforever = 1
            for i, id in ipairs({ 2586, 2587, 2740, }) do
                BGLite_equip.ZL.FBCDchoice["faction" .. id] = 1
            end
        end)
    end
    if not BGLite_equip.ZL.MONEYchoice then
        BGLite_equip.ZL.MONEYchoice = {}
        BGLite_equip.ZL.MONEYchoice["money"] = 1
    end
    if not BGLite_equip.ZL.SKILLchoice then
        BGLite_equip.ZL.SKILLchoice = {}
        BGLite_equip.ZL.SKILLchoice[0] = true
    end

    -- 更新
    do
        ZL.Once("MONEYchoice", 260918, function()
            for i, id in ipairs({ 3469, 3402, 1792, }) do
                BGLite_equip.ZL.MONEYchoice[id] = 1
            end
        end)

        ZL.Once("MONEYchoice", 261127, function()
            BGLite_equip.ZL.MONEYchoice["battlegroundMarks"] = 1
        end)

        -- 默认勾选军衔
        ZL.Once("MONEYchoice", 261204, function()
            BGLite_equip.ZL.MONEYchoice.pvpRank = 1
        end)
        -- 默认勾选等级点数（3468，取值见 Core.lua）
        ZL.Once("MONEYchoice", 261210, function()
            BGLite_equip.ZL.MONEYchoice[3468] = 1
        end)

        -- 默认勾选周常
        ZL.Once("FBCDchoice", 261129, function()
            BGLite_equip.ZL.FBCDchoice.week1 = 1
        end)

        -- 默认勾选专业CD
        ZL.Once("FBCDchoice", 261127, function()
            BGLite_equip.ZL.FBCDchoice.professionCD = 1
        end)

        -- 默认勾选饰品和武器
        ZL.Once("MONEYchoice", 260731, function()
            BGLite_equip.ZL.MONEYchoice.trinkets = 1
        end)
        ZL.Once("MONEYchoice", 260818, function()
            BGLite_equip.ZL.MONEYchoice.weapons = 1
        end)
    end

    -- 时光服橙武
    local ids, ids_updateItem

    -- 基础数据初始化
    do
        ZL.factionTbl = {}
        ZL.FBCDall_table = {
            { name = 'OLforever', name2 = L['奥妮克希亚'], color = "00BFFF", fbId = 249, type = "fb" },
            { name = 'HSforever', name2 = L['海加尔峰'], color = "00BFFF", fbId = 2981, type = "fb" },
            { name = 'BDforever', name2 = L['深穴'], color = "00BFFF", fbId = 3052, type = "fb" },
        }
        ZL.FBCount = #ZL.FBCDall_table
        -- 周常（藏宝海湾副本）
        tinsert(ZL.FBCDall_table, { name = "week1", name2 = L["周常"], color = "FF8C00", type = "quest" })
        ZL.dayQuestCount = #ZL.FBCDall_table - ZL.FBCount
        -- 专业CD（炼金转化 / 制皮筛盐 / 裁缝洗布 / 潜心研究）
        tinsert(ZL.FBCDall_table, { name = "professionCD", name2 = L["专业技能CD"], color = "ADFF2F", type = "profession" })
        tinsert(ZL.FBCDall_table, { name = "ignore_alchemy", name2 = L["忽略炼金转化（需重载）"], color = "ADFF2F", type = "profession" })
        tinsert(ZL.FBCDall_table, { name = "ignore_leatherworking", name2 = L["忽略制皮筛盐（需重载）"], color = "ADFF2F", type = "profession" })
        tinsert(ZL.FBCDall_table, { name = "ignore_tailor", name2 = L["忽略裁缝洗布（需重载）"], color = "ADFF2F", type = "profession" })
        tinsert(ZL.FBCDall_table, { name = "ignore_focusedResearch", name2 = L["忽略潜心研究（需重载）"], color = "ADFF2F", type = "profession" })
        ZL.skillCount = #ZL.FBCDall_table - ZL.FBCount - ZL.dayQuestCount

        ZL.MONEYall_table = {
            { name = L["军衔"], color = "FF9793", type = "pvpRank", id = "pvpRank", tex = "PVP_RANK", width = 70 },
            -- 战场牌子：奥特兰克山谷 / 战歌峡谷 / 阿拉希盆地 / 暗矛群岛
            {
                name = L["战场牌子"], color = "ffff00", type = "items", id = "battlegroundMarks",
                ids = { 20560, 20558, 20559, 274895 },
                tex = C_Item.GetItemIconByID(20560) or "Interface\\Icons\\INV_Jewelry_TrinketPVP_01",
                minWidth = 70, width = 70,
            },
            { color = "ffffff", id = 3469, width = 70 }, -- 褪色的安德麦雷亚尔
            { color = "ffffff", id = 3402, width = 70 }, -- 商人青睐
            { color = "ffffff", id = 1792, width = 70 }, -- 荣誉点数
            { color = "ffffff", id = 3468, width = 70 }, -- 等级点数（取值见 Core.lua 的 3468 特判）
            { color = "ffffff", id = 515, width = 70 }, -- 暗月奖券
            { name = L["金币"], color = "FFD700", type = "money", id = "money", tex = 237618, minWidth = 70, width = 80 }, -- 金币
        }

        -- 声望（对齐 ZongLan v1.1.6 无限服全表，21 项）
        ZL.factionTbl = {
            2765,                           -- 海加尔守护者
            2819,                           -- 守望者
            ZL.IsAlliance and 2586 or 2587, -- 贸易局
            529,                            -- 银色黎明
            609,                            -- 塞纳里奥议会
            59,                             -- 瑟银兄弟会
            2747,                           -- 树皮地洞
            576,                            -- 木喉要塞
            21,                             -- 藏宝海湾
            369,                            -- 加基森
            470,                            -- 棘齿城
            577,                            -- 永望镇
            2827,                           -- 爆破引线港
            92,                             -- 吉尔吉斯半人马
            93,                             -- 玛格拉姆半人马
            2758,                           -- 夜爪德鲁伊

            ZL.IsAlliance and 2740 or 2787, -- 肯瑞托 / 大地之环
            ZL.IsAlliance and 2799 or 2798, -- 暗矛群岛：塞拉摩远征军 / 暗矛突袭者
            ZL.IsAlliance and 890 or 889,   -- 战歌峡谷：银翼要塞 / 战歌氏族
            ZL.IsAlliance and 509 or 510,   -- 阿拉希盆地：阿拉索联军 / 污染者
            ZL.IsAlliance and 730 or 729,   -- 奥特兰克山谷：雷矛卫队 / 霜狼氏族
        }
        for _, id in ipairs(ZL.factionTbl) do
            local info = C_Reputation.GetFactionDataByID(id)
            tinsert(ZL.FBCDall_table, {
                name = "faction" .. id,
                name2 = info and info.name or "",
                id = id,
                color = "FFFF00",
                type = "faction"
            })
        end

        -- 首次升级到 20 项声望时，默认全部勾选，避免用户以为没生效
        ZL.Once("FBCDchoice", 261211, function()
            for _, id in ipairs(ZL.factionTbl) do
                BGLite_equip.ZL.FBCDchoice["faction" .. id] = 1
            end
        end)
        -- ZongLan v1.1.6：存量玩家补勾选守望者（2819）与海加尔守护者（2765）
        ZL.Once("FBCDchoice", 261213, function()
            if BGLite_equip.ZL.FBCDchoice.faction2819 == nil then
                BGLite_equip.ZL.FBCDchoice.faction2819 = 1
            end
        end)
        ZL.Once("FBCDchoice", 261228, function()
            if BGLite_equip.ZL.FBCDchoice.faction2765 == nil then
                BGLite_equip.ZL.FBCDchoice.faction2765 = 1
            end
        end)

        local trinkets = {
            name = L["饰品"],
            color = "C084FC",
            type = "equip",
            id = "trinkets",
            tex = 136115,
            -- tex = 237274,
            width = 55,
        }
        local weapons = {
            name = L["武器"],
            color = "C084FC",
            type = "equip",
            id = "weapons",
            tex = 132402,
            width = 55,
        }
        tinsert(ZL.MONEYall_table, 1, { name = L["双倍经验"], color = "99ff99", type = "xp", id = "xp", tex = 1080931, width = 70 })
        tinsert(ZL.MONEYall_table, 3, trinkets)
        tinsert(ZL.MONEYall_table, 3, weapons)

        for i, v in ipairs(ZL.MONEYall_table) do
            if not v.type and type(v.id) == "number" then
                local info = C_CurrencyInfo.GetCurrencyInfo(v.id)
                if info then
                    ZL.MONEYall_table[i].name = info.name
                    ZL.MONEYall_table[i].tex = info.iconFileID
                    ZL.MONEYall_table[i].type = "currency"
                end
            end
        end

        local fuc = C_TradeSkillUI.GetTradeSkillDisplayName
        local color = "ADFF2F"
        -- local color = "FF99FF"
        -- local color = "F48CBA"

        ZL.SKILLall_table = {
            { name = "main", id = 0, name2 = L["主专业"], color = color, type = "skill", tex = "", width = 110 }, -- 主专业
            { name = "fish", id = 356, name2 = fuc(356), color = color, type = "skill", tex = 136245, width = 60 }, -- 钓鱼
            { name = "cook", id = 185, name2 = fuc(185), color = color, type = "skill", tex = 133971, width = 60 }, -- 烹饪
            { name = "heal", id = 129, name2 = fuc(129), color = color, type = "skill", tex = 135966, width = 60 }, -- 急救
        }
    end

    -- 爆发药水与合剂
    do
        local presetPotionIDs, presetFlaskIDs
        presetFlaskIDs = {
            13510, -- 泰坦合剂
            13511, -- 精炼智慧合剂
            13512, -- 超级能量合剂
            13513, -- 多重抗性合剂
        }
        ns.presetPotionIDs = presetPotionIDs
        ns.presetFlaskIDs = presetFlaskIDs
    end
end)
