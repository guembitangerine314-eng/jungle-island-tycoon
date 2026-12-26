-- VIP in the chat: a small tag before the name of everyone who has it.
local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
TextChatService.OnIncomingMessage = function(message: TextChatMessage)
	local source = message.TextSource
	local player = source and Players:GetPlayerByUserId(source.UserId)
	if player and player:GetAttribute("VIP") then
		local look = Instance.new("TextChatMessageProperties")
		look.PrefixText = '<font color="#ff9a3c">[VIP]</font> ' .. message.PrefixText
		return look
	end
	return nil
end
