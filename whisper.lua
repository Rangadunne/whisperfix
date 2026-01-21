script_name('WhisperFix')
script_author('Ranga')

require 'moonloader'
local sampev = require 'lib.samp.events'

local whisperTarget = nil
local whisperTargetName = nil
local scriptEnabled = false

function main()
    if not isSampLoaded() or not isSampfuncsLoaded() then return end
    while not isSampAvailable() do wait(100) end
    
    sampAddChatMessage('[WhisperFix] {FFFFFF}Script loaded. Use {00FF00}/setw <id/name>{FFFFFF} to lock whisper target.', 0x00FF00)
    sampRegisterChatCommand('setw', cmd_setWhisper)
    sampRegisterChatCommand('offw', cmd_offWhisper)
    
    while true do
        wait(1000)
        
        if scriptEnabled and whisperTarget ~= nil then
            if not sampIsPlayerConnected(whisperTarget) then
                sampAddChatMessage('[WhisperFix] {FF0000}Your locked whisper target disconnected. Target cleared.', 0xFF0000)
                whisperTarget = nil
                whisperTargetName = nil
                scriptEnabled = false
            end
        end
    end
end

function cmd_setWhisper(param)
    if param == nil or param == '' then
        sampAddChatMessage('[WhisperFix] {FFFFFF}Usage: /setw <playerID | playerName>', 0xFF6600)
        return
    end
    
    local targetId = tonumber(param)
    
    if targetId == nil then
        targetId = getPlayerIdByNickname(param)
        if targetId == nil then
            sampAddChatMessage('[WhisperFix] {FF0000}Player not found.', 0xFF0000)
            return
        end
    end
    
    if targetId < 0 or targetId > 1004 then
        sampAddChatMessage('[WhisperFix] {FF0000}Invalid player ID.', 0xFF0000)
        return
    end
    
    if not sampIsPlayerConnected(targetId) then
        sampAddChatMessage('[WhisperFix] {FF0000}Player is not connected.', 0xFF0000)
        return
    end
    
    whisperTarget = targetId
    whisperTargetName = sampGetPlayerNickname(targetId)
    scriptEnabled = true
    
    sampAddChatMessage(string.format('[WhisperFix] {00FF00}Whisper target locked to: %s [ID: %d]', whisperTargetName, whisperTarget), 0x00FF00)
    sampAddChatMessage('[WhisperFix] {FFFFFF}Use {FF6600}/offw{FFFFFF} to disable whisper lock and use /lw normally.', 0x00FF00)
end

function cmd_offWhisper()
    if not scriptEnabled then
        sampAddChatMessage('[WhisperFix] {FF6600}Whisper lock is already disabled.', 0xFF6600)
        return
    end
    
    scriptEnabled = false
    local previousTarget = whisperTargetName or 'Unknown'
    whisperTarget = nil
    whisperTargetName = nil
    
    sampAddChatMessage(string.format('[WhisperFix] {00FF00}Whisper lock disabled. You can now use /lw normally.'), 0x00FF00)
end

function sampev.onSendCommand(command)
    if command:match('^/lw%s+(.+)') or command == '/lw' then
        if not scriptEnabled then
            return true
        end
        
        local message = command:match('^/lw%s+(.+)')
        
        if message == nil or message == '' then
            sampAddChatMessage('[WhisperFix] {FF0000}Message cannot be empty.', 0xFF0000)
            return false
        end
        
        if whisperTarget == nil then
            sampAddChatMessage('[WhisperFix] {FF6600}Whisper target was cleared. Use /setw <id/name> again.', 0xFF6600)
            scriptEnabled = false
            return false
        end
        
        if not sampIsPlayerConnected(whisperTarget) then
            sampAddChatMessage('[WhisperFix] {FF0000}Your locked target is no longer connected.', 0xFF0000)
            whisperTarget = nil
            whisperTargetName = nil
            scriptEnabled = false
            return false
        end
        
        sampSendChat(string.format('/w %d %s', whisperTarget, message))
        return false
    end
    
    return true
end

function getPlayerIdByNickname(name)
    local name = string.lower(name)
    local matches = {}
    
    for i = 0, sampGetMaxPlayerId(false) do
        if sampIsPlayerConnected(i) then
            local nickname = sampGetPlayerNickname(i)
            if nickname then
                local nickLower = string.lower(nickname)
                if nickLower == name then
                    return i
                end
                if nickLower:find(name, 1, true) then
                    table.insert(matches, i)
                end
            end
        end
    end
    
    if #matches == 1 then
        return matches[1]
    elseif #matches > 1 then
        sampAddChatMessage('[WhisperFix] {FF6600}Multiple players found. Please be more specific or use ID.', 0xFF6600)
        return nil
    end
    
    return nil
end