AddCSLuaFile()

SWEP.PrintName = "Fireskull Test"
SWEP.Author = "YmirVoid"
SWEP.Instructions = "LMB: Spawn frozen skull to inspect hat. RMB: Remove all test skulls."
SWEP.Category = "Fireskull"

SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.Weight = 5
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false

SWEP.Slot = 2
SWEP.SlotPos = 3
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.ViewModel = "models/weapons/c_smg1.mdl"
SWEP.WorldModel = "models/weapons/w_smg1.mdl"
SWEP.UseHands = true

function SWEP:Initialize()
    self:SetHoldType("smg")
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.3)
    self:EmitSound("Weapon_SMG1.Single")
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    self:GetOwner():SetAnimation(PLAYER_ATTACK1)

    if SERVER then
        local owner = self:GetOwner()
        if not IsValid(owner) then return end

        local ent = ents.Create("ent_fireskull_proj")
        if not IsValid(ent) then return end

        ent.IsTestSkull = true

        local aimVec = owner:GetAimVector()
        local spawnPos = owner:GetShootPos() + aimVec * 45

        ent:SetPos(spawnPos)
        ent:SetAngles(aimVec:Angle())
        ent:SetOwner(owner)
        ent:Spawn()
    end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.3)

    if SERVER then
        for _, ent in ipairs(ents.FindByClass("ent_fireskull_proj")) do
            if ent.IsTestSkull then
                ent:Remove()
            end
        end
    end
end
