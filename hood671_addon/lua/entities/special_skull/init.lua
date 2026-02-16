AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

util.AddNetworkString("SkullLogNet")

function ENT:Initialize()
    self:SetModel("models/gibs/hgibs.mdl")
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetUseType(SIMPLE_USE)
    self.History = self.History or {}
end

function ENT:Think()
    local ang = self:GetAngles()
    ang:RotateAroundAxis(Vector(0, 0, 1), 2)
    self:SetAngles(ang)
    self:NextThink(CurTime())
    return true
end

function ENT:Use(ply)
    if IsValid(ply) and ply:IsPlayer() and not ply.HasSpecialSkull then
        local t = os.date("%H:%M:%S")
        local str = "[" .. t .. "] " .. ply:Nick() .. " подобрал в " .. tostring(self:GetPos())
        
        table.insert(self.History, str)
        print(str)

        ply.HasSpecialSkull = true
        ply.SkullHistory = table.Copy(self.History)
        ply:SetNWBool("SkullActive", true)        net.Start("SkullLogNet")
        net.WriteTable(ply.SkullHistory)
        net.Broadcast()

        self:Remove()
    end
end

hook.Add("PlayerDeath", "SkullDeathDrop", function(ply)
    if ply.HasSpecialSkull then
        local t = os.date("%H:%M:%S")
        table.insert(ply.SkullHistory, "[" .. t .. "] Владелец " .. ply:Nick() .. " умер")
        
        local ent = ents.Create("special_skull")
        if IsValid(ent) then
            ent:SetPos(ply:GetPos() + Vector(0, 0, 40))
            ent.History = ply.SkullHistory
            ent:Spawn()
        end

        ply.HasSpecialSkull = false
        ply:SetNWBool("SkullActive", false)
    end
end)

concommand.Add("spawn_skull", function(ply)
    if not ply:IsAdmin() then return end
    local tr = ply:GetEyeTrace()    local ent = ents.Create("special_skull")
    if IsValid(ent) then
        ent:SetPos(tr.HitPos + Vector(0, 0, 20))
        ent:Spawn()    end
end)