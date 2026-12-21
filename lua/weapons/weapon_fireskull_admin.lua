AddCSLuaFile()

SWEP.PrintName = "Fireskull Admin"
SWEP.Author = "YmirVoid"
SWEP.Instructions = "ЛКМ: Бесконечная стрельба огненными черепами."
SWEP.Category = "Fireskull"

SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.Primary.ClipSize = 9999
SWEP.Primary.DefaultClip = 9999
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.Weight = 5
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false

SWEP.Slot = 2
SWEP.SlotPos = 2
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.ViewModel = "models/weapons/c_smg1.mdl"
SWEP.WorldModel = "models/weapons/w_smg1.mdl"
SWEP.UseHands = true

function SWEP:Initialize()
    self:SetHoldType("smg")
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.1)
    self:EmitSound("Weapon_SMG1.Single")
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    self:GetOwner():SetAnimation(PLAYER_ATTACK1)

    if SERVER then
        local owner = self:GetOwner()
        if not IsValid(owner) then return end

        local ent = ents.Create("ent_fireskull_proj")
        if not IsValid(ent) then return end

        local aimVec = owner:GetAimVector()
        local spawnPos = owner:GetShootPos() + aimVec * 30 + owner:GetRight() * 8 - owner:GetUp() * 5

        ent:SetPos(spawnPos)
        ent:SetAngles(aimVec:Angle())
        ent:SetOwner(owner)
        ent:Spawn()

        local phys = ent:GetPhysicsObject()
        if IsValid(phys) then
            phys:SetVelocity(aimVec * 1800)
        end
    end
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end
if CLIENT then
    local selectIcon = Material("vgui/hud/weapon_fireskull_admin.png", "noclamp smooth")

    function SWEP:DrawWeaponSelection(x, y, wide, tall, alpha)
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(selectIcon)

        local size = math.min(wide, tall) * 0.85
        surface.DrawTexturedRect(x + (wide - size) / 2, y + (tall - size) / 2, size, size)
    end
end
