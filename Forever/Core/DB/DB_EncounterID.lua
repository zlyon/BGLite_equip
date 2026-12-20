local _, ns = ...

local LibBG = ns.LibBG
local L = ns.L

local pt = print

BG.Loot.encounterID = {}

-- 深穴征服者（64020）、荒野征服者（62034）的客户端全名，行号对应账本而非击杀顺序
-- 无 encounterID 的 BOSS 靠这张表按名字匹配
BG.Loot.encounterNames = {
    BDforever = {
        { "寒嚎", "寒嘯", "Chillhowl" },
        { "长者纠爪", "纏爪長者", "Elder Tangleclaw" },
        { "恐网者卡利斯", "『驚懼紡織者』卡利斯", "Khalith the Dreadspinner" },
        { "悲伤之井", "悲傷之井", "Well of Sorrow" },
        { "阿梅斯拉克斯", "紫晶雷克斯", "Amethrax" },
        { "德利纳尔·歌木", "德萊納·歌木", "Del'lynar Songwood" },
        { "拉弗斯与达莉莎", "拉弗斯和妲莉莎", "Ravus and Darlissa" },
        { "索尼娅·暗影之谷", "宋雅·暗聖", "Sonya Darkhallow" },
        { "翁布里诺斯", "翁布里諾斯", "Umbrinoth" },
    },
    HSforever = {
        { "班达拉尔", "邦達拉爾", "Bandalar" },
        { "腐朽古树", "腐朽古樹", "Ancient of Decay" },
        { "迷时军团", "時光流逝軍團", "Time-Lost Battalion" },
        { "希尔维斯翠丝·暮歌", "席兒維絲翠·暮歌", "Sylvestris Dusksong" },
        { "老暮暗潜伏者", "老幽潛者", "Old Gloomlurker" },
        { "深渊者加拉里斯", "『深淵』嘉拉利斯", "Gharalis the Abyssal" },
        { "鬼影缠身的卡斯里斯", "陰森的卡思莉絲", "Kathris the Haunted" },
        { "阿娜拉·寒风", "安娜拉·冰風", "Anara Chillwind" },
        { "长者敏德雷尔", "明德瑞", "Elder Minderel" },
        { "追踪者静风", "追蹤者靜風", "Tracker Stillwind" },
        { "荆棘议会", "荊棘議會", "Council of Thorns" },
        { "缚梦者尼苏斯", "『夢縛者』奈瑟斯", "Nythus the Dreambound" },
        { "荒野之王", "荒野之王", "The Wild King" },
    },
}


-- Sod

-- 60

-- Forever
BG.Loot.encounterID.UBRSforever = {
    { 3062, }, -- 烈焰卫士艾博希尔
    { 3063, }, -- 雷德·黑手
    { 3068, }, -- 比斯巨兽
    { 3069, }, -- 达基萨斯将军
    { 3070, }, -- 瓦塔拉克公爵
}
BG.Loot.encounterID.BDforever = {
    { 3491, },
    { 3486, },
    { 3489, },
    { 3483, },
    { 3484, },
    { 3487, },
    { 3485, },
    { 3490, },
    { 3488, },
}
BG.Loot.encounterID.HSforever = {
    { 3337, }, -- 班达拉尔
    { 3344, }, -- 腐朽古树
    { 3339, }, -- 迷时军团
    { 3340, }, -- 希尔维斯翠丝·暮歌
    { 3338, }, -- 老暮暗潜伏者
    { 3345, }, -- 深渊者加拉里斯
    { 3346, }, -- 鬼影缠身的卡斯里斯
    { 3341, }, -- 阿娜拉·寒风
    { 3342, }, -- 长者敏德雷尔
    { 3343, }, -- 追踪者静风
    { 3347, }, -- 荆棘议会
    { 3348, }, -- 缚梦者尼苏斯
    { 3349, }, -- 荒野之王
}
BG.Loot.encounterID.OLforever = {
    { 1084, },
}

-- TBC
do
    BG.Loot.encounterID.KZ = {
        { 652, },
        { 653, },
        { 654, },
        { 655, },
        { 656, },
        { 657, },
        { 658, },
        { 659, },
        { 660, },
        { 661, },
        { 662, },
    }
    BG.Loot.encounterID.GL = {
        { 649, },
        { 650, },
        { 651, },
    }
    BG.Loot.encounterID.SSC = {
        { 623, },
        { 624, },
        { 625, },
        { 626, },
        { 627, },
        { 628, },
        { 730, },
        { 731, },
        { 732, },
        { 733, },
    }
    BG.Loot.encounterID.BT = {
        { 618, },
        { 619, },
        { 620, },
        { 621, },
        { 622, },

        { 601, },
        { 602, },
        { 603, },
        { 604, },
        { 605, },
        { 606, },
        { 607, },
        { 608, },
        { 609, },
    }
    BG.Loot.encounterID.ZA = {
        { 1189, 2482, },
        { 1190, 2483, },
        { 1191, 2484, },
        { 1192, 2485, },
        { 1193, 2486, },
        { 1194, 2487, },
    }
    BG.Loot.encounterID.SW = {
        { 724, 2488, },
        { 725, 2489, },
        { 726, 2490, },
        { 727, 2491, },
        { 728, 2492, },
        { 729, 2493, },
    }
end

-- WLK


-- CTM

-- MOP

-- Retail
