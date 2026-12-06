local ADDON, ns = ...

-- Addons that do the same job. Folder names (case does not matter); a complete UI pack is in
-- every group it covers. Two loaded addons in one group = a possible overlap, shown to the player
-- as a hint (some packs let you turn the overlapping part off instead).
ns.GROUPS = {
  { "Bags", { "Bagnon", "AdiBags", "ArkInventory", "Baganator", "BetterBags", "OneBag3", "Combuctor", "Inventorian", "LiteBag", "cargBags_Nivaya", "ElvUI", "Tukui", "NDui", "GW2_UI" } },
  { "Action bars", { "Bartender4", "Dominos", "Neuron", "ElvUI", "Tukui", "NDui", "GW2_UI" } },
  { "Unit frames", { "ShadowedUnitFrames", "PitBull4", "EasyFrames", "XPerl", "UnhaltedUnitFrames", "ElvUI", "Tukui", "NDui", "GW2_UI" } },
  { "Raid and party frames", { "Grid2", "VuhDo", "Cell", "HealBot", "ElvUI", "Tukui", "NDui", "GW2_UI" } },
  { "Nameplates", { "Plater", "Kui_Nameplates", "TidyPlates_ThreatPlates", "TidyPlates", "NeatPlates", "Platynator", "ElvUI", "NDui", "GW2_UI" } },
  { "Damage meters", { "Details", "Recount", "Skada", "TinyDPS" } },
  { "Threat meters", { "Omen", "ThreatClassic2" } },
  { "Cooldown numbers", { "OmniCC", "tullaCC", "ElvUI", "Tukui", "NDui" } },
  { "Tooltips", { "TipTac", "TinyTooltip", "ElvUI", "Tukui", "NDui", "GW2_UI" } },
  { "Chat", { "Prat-3.0", "Chatter", "Glass", "ElvUI", "Tukui", "NDui" } },
  { "Minimap", { "SexyMap", "BasicMinimap", "ElvUI", "Tukui", "NDui", "GW2_UI" } },
  { "World map", { "Leatrix_Maps", "Mapster", "Magnify" } },
  { "Quest guides", { "RXPGuides", "ZygorGuidesViewer", "WoWPro", "Guidelime", "TourGuide" } },
  { "Auction house", { "Auctionator", "TradeSkillMaster", "Auc-Advanced", "aux-addon" } },
  { "Mail", { "Postal", "TradeSkillMaster", "Postmaster" } },
  { "Selling junk", { "Scrap", "Vendor", "Peddler", "AutoVendor" } },
  { "Error capture", { "BugSack", "Swatter", "ImprovedErrorFrame" } },
  { "Loot tables", { "AtlasLoot", "AtlasLootClassic" } },
  { "Aura trackers", { "WeakAuras", "TellMeWhen", "ForeverAuras" } },
  { "Complete UI packs", { "ElvUI", "Tukui", "NDui", "GW2_UI", "SpartanUI", "LUI", "KkthnxUI", "SuperVillain" } },
}
