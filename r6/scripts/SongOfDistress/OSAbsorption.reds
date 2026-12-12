module SongOfDistress

@if(ModuleExists("CyberwareEx"))
public func GetAbsorbedOS(player: wref<PlayerPuppet>) -> ItemID {
  if !IsDefined(player) {
    return ItemID.None();
  };

  let equipment = EquipmentSystem.GetData(player);
  if !IsDefined(equipment) {
    return ItemID.None();
  };

  let donor: ItemID;
  for area in equipment.GetEquipment().equipAreas {
    if Equals(area.areaType, gamedataEquipmentArea.SystemReplacementCW) {
      let hasSong = false;
      for slot in area.equipSlots {
        if ItemID.IsValid(slot.itemID) {
          if ItemID.GetTDBID(slot.itemID) == t"Items.SongOfDistress" {
            hasSong = true;
          } else {
            if !ItemID.IsValid(donor) {
              donor = slot.itemID;
            };
          };
        };
      };
      return hasSong ? donor : ItemID.None();
    };
  };
  return ItemID.None();
}

@if(!ModuleExists("CyberwareEx"))
public func GetAbsorbedOS(player: wref<PlayerPuppet>) -> ItemID {
  return ItemID.None();
}

@if(ModuleExists("CyberwareEx"))
public class RegisterSongOfDistressOSSlot extends ScriptableTweak {
  protected cb func OnApply() -> Void {
    let slot = t"CyberwareSlots.SongOfDistress";
    if !IsDefined(TweakDBInterface.GetRecord(slot))
      && !TweakDBManager.CreateRecord(slot, n"AttachmentSlot_Record") {
      return;
    };

    TweakDBManager.RegisterName(n"CyberwareSlots.SongOfDistress");
    let batch = TweakDBManager.StartBatch();
    for record in TweakDBInterface.GetRecords(n"Character_Record") {
      let slotsFlat = record.GetID() + t".attachmentSlots";
      let slots = TweakDBInterface.GetForeignKeyArray(slotsFlat);
      if ArrayContains(slots, t"AttachmentSlots.SystemReplacementCW") && !ArrayContains(slots, slot) {
        ArrayPush(slots, slot);
        if batch.SetFlat(slotsFlat, ToVariant(slots)) {
          batch.UpdateRecord(record.GetID());
        };
      };
    };

    let song = t"Items.SongOfDistress";
    if !batch.SetFlat(song + t".cyberwareType", ToVariant(n"SongOfDistress"))
      || !batch.SetFlat(song + t".placementSlots", ToVariant([slot])) {
      return;
    };
    batch.UpdateRecord(song);
    batch.Commit();
  }
}

@if(ModuleExists("CyberwareEx"))
@wrapMethod(gameuiInventoryGameController)
private final func IsItemACyberdeck(displayData: InventoryItemDisplayData) -> Bool {
  return ItemID.GetTDBID(displayData.m_itemID) == t"Items.SongOfDistress" || wrappedMethod(displayData);
}

@if(ModuleExists("CyberwareEx"))
@wrapMethod(ChargedHotkeyItemBaseController)
protected final func GetItemType(itemID: ItemID, defaultValue: CName) -> CName {
  return ItemID.GetTDBID(itemID) == t"Items.SongOfDistress" ? n"Cyberdeck" : wrappedMethod(itemID, defaultValue);
}

@if(ModuleExists("CyberwareEx"))
@wrapMethod(EquipmentSystemPlayerData)
private final func ApplyEquipGLPs(itemID: ItemID) -> Void {
  let player = this.m_owner as PlayerPuppet;
  if !ItemID.IsValid(itemID) || NotEquals(EquipmentSystem.GetEquipAreaType(itemID), gamedataEquipmentArea.SystemReplacementCW)
    || itemID != GetAbsorbedOS(player) {
    wrappedMethod(itemID);
    return;
  };

  // The engine owns GLPs on the player. Use the original package IDs so the
  // regular removal path can unregister them after the donor leaves its slot.
  let game = player.GetGame();
  let packages = this.GetItemGLPs(ItemID.GetTDBID(itemID));
  let data = RPGManager.GetItemData(game, player, itemID);
  if IsDefined(data) {
    let parts: array<InnerItemData>;
    data.GetItemParts(parts);
    for part in parts {
      let record = RPGManager.GetItemRecord(InnerItemData.GetItemID(part));
      if IsDefined(record) {
        let partPackages: array<wref<GameplayLogicPackage_Record>>;
        record.OnEquip(partPackages);
        for package in partPackages {
          ArrayPush(packages, package);
        };
      };
    };
  };

  let system = GameInstance.GetGameplayLogicPackageSystem(game);
  for package in packages {
    if IsDefined(package) {
      system.ApplyPackage(player, player, package.GetID());
    };
  };
}

@if(ModuleExists("CyberwareEx"))
@wrapMethod(ItemActionsHelper)
public final static func SetupItemAction(gi: GameInstance, executor: wref<GameObject>, itemData: wref<gameItemData>, actionID: TweakDBID, fromInventory: Bool) -> ref<BaseItemAction> {
  let player = executor as PlayerPuppet;
  if IsDefined(itemData) && Equals(EquipmentSystem.GetEquipAreaType(itemData.GetID()), gamedataEquipmentArea.SystemReplacementCW)
    && itemData.GetID() == GetAbsorbedOS(player) {
    let action = TweakDBInterface.GetObjectActionRecord(actionID);
    if IsDefined(action) {
      switch action.ActionName() {
        case n"UseSandevistan":
        case n"DisableSandevistan":
        case n"UseCorruptedSandevistan":
        case n"DisableCorruptedSandevistan":
        case n"UseBerserk":
        case n"DisableBerserk":
        case n"Use":
          let song = RPGManager.GetItemData(gi, player, GetEquippedSongOfDistress(player));
          if IsDefined(song) {
            return wrappedMethod(gi, executor, song, actionID, false);
          };
          break;
      };
    };
  };
  return wrappedMethod(gi, executor, itemData, actionID, fromInventory);
}
