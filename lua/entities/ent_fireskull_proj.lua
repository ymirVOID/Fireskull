AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Fireskull Projectile"
ENT.Spawnable = false

local HAT_MODEL = "models/cloud/kn_santahat.mdl"
local trailToggle = false

function ENT:Initialize()
    if SERVER then
        self:SetModel("models/Gibs/HGIBS.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetCollisionGroup(COLLISION_GROUP_PROJECTILE)

        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:Wake()
            phys:EnableGravity(false)
            phys:EnableDrag(false)
            phys:SetBuoyancyRatio(0)
            phys:AddGameFlag(FVPHYSICS_NO_PLAYER_PICKUP)

            if self.IsTestSkull then
                phys:EnableMotion(false)
            end
        end

        if util.IsValidModel(HAT_MODEL) then
            local hat = ents.Create("prop_dynamic")
            if IsValid(hat) then
                hat:SetModel(HAT_MODEL)
                hat:Spawn()
                hat:SetParent(self)
                hat:SetLocalPos(Vector(0.3, -1.4, -3.1))
                hat:SetLocalAngles(Angle(-19.43, 14.12, 68.97))
            end
        end

        if not self.IsTestSkull then
            trailToggle = not trailToggle
            local trailColor = trailToggle and Color(255, 40, 40, 230) or Color(40, 255, 80, 230)
            util.SpriteTrail(self, 0, trailColor, false, 10, 1, 0.45, 1 / 11 * 0.5, "trails/laser.vmt")

            self:Ignite(10)
            SafeRemoveEntityDelayed(self, 5)
        end
    end
end

function ENT:PhysicsUpdate(phys)
    if IsValid(phys) and not self.IsTestSkull then
        phys:SetAngleVelocityInstantaneous(Vector(0, 0, 0))
    end
end

function ENT:PhysicsCollide(data, phys)
    if self.IsTestSkull then return end
    if self.Hit then return end
    self.Hit = true

    local hitEnt = data.HitEntity
    local owner = self:GetOwner()
    if not IsValid(owner) then owner = self end

    if IsValid(hitEnt) then
        local dmg = DamageInfo()
        dmg:SetDamage(35) 
        dmg:SetAttacker(owner)
        dmg:SetInflictor(self)
        dmg:SetDamageType(DMG_BURN)
        hitEnt:TakeDamageInfo(dmg)

        if hitEnt:IsPlayer() or hitEnt:IsNPC() or hitEnt:GetClass() == "prop_physics" then
            hitEnt:Ignite(5)
        end
    end

    local effectdata = EffectData()
    effectdata:SetOrigin(self:GetPos())
    util.Effect("HelicopterMegaBomb", effectdata)
    self:EmitSound("ambient/fire/gascan_ignite1.wav", 75, 120)

    self:Remove()
end
