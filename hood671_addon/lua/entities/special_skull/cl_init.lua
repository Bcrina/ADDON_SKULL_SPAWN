include("shared.lua")

function ENT:Draw()
    self:DrawModel()
end

net.Receive("SkullLogNet", function()
    local data = net.ReadTable()
    chat.AddText(Color(255, 50, 50), "ИСТОРИЯ ЧЕРЕПА")
    for _, v in ipairs(data) do
        chat.AddText(Color(255, 255, 255), v)
    end
end)

hook.Add("PostPlayerDraw", "SkullEffectDraw", function(ply)
    if ply:GetNWBool("SkullActive") and ply:Alive() then        local pos = ply:GetPos() + Vector(0, 0, 70)
        local sin = math.sin(CurTime() * 3) * 10
        
        render.SetMaterial(Material("sprites/glow04_noz"))
        render.DrawSprite(pos + Vector(0, 0, sin), 30, 30, Color(255, 0, 0))
    end
end)