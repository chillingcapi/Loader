-- public

local Evenesce2 = {
    [12851171] = true,
    [15564363] = true,
    [17347863] = true,
    [35566755] = true,
}

local Evenesce3 = {
    [7523287] = true,
    [8407093] = true,
    [35845070] = true,
    [991905923] = true,
    [708463589] = true,
}

if (Evenesce2[game.CreatorId]) then
    loadstring(game:HttpGet("https://api.luarmor.net/files/v4/loaders/cc60cfe2aea52425a64c77e36e611e6d.lua"))()
    return
end

if (Evenesce3[game.CreatorId]) then
    loadstring(game:HttpGet("https://api.luarmor.net/files/v4/loaders/8c61850aeb29d0f011522329cfb15b77.lua"))()
    return
end

loadstring(game:HttpGet("https://api.luarmor.net/files/v4/loaders/bbb9e167f6d5801e97294a2b01dd1fa6.lua"))()
