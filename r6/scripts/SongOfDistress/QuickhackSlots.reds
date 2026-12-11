module SongOfDistress

public func ExtraQuickhackSlots() -> array<TweakDBID> {
  return [
    t"AttachmentSlots.SongOfDistressProgram9",
    t"AttachmentSlots.SongOfDistressProgram10",
    t"AttachmentSlots.SongOfDistressProgram11"
  ];
}

private func IsExtraQuickhackSlot(slotID: TweakDBID) -> Bool {
  let slots = ExtraQuickhackSlots();
  return ArrayContains(slots, slotID);
}
@wrapMethod(InventoryDataManagerV2)
public final static func GetAttachmentSlotsForInventory() -> array<TweakDBID> {
  let slots = wrappedMethod();
  for slot in ExtraQuickhackSlots() {
    ArrayPush(slots, slot);
  };
  return slots;
}

@wrapMethod(UIInventoryItemModsStaticData)
public final static func GetAttachmentSlots(itemType: gamedataItemType) -> array<TweakDBID> {
  let slots = wrappedMethod(itemType);
  if ArrayContains(slots, t"AttachmentSlots.CyberdeckProgram8") {
    for slot in ExtraQuickhackSlots() {
      ArrayPush(slots, slot);
    };
  };
  return slots;
}

@wrapMethod(InventoryDataManagerV2)
public final static func IsProgramSlot(slotID: TweakDBID) -> Bool {
  return IsExtraQuickhackSlot(slotID) || wrappedMethod(slotID);
}

@wrapMethod(UIItemsHelper)
public final static func GetSlotShadowIcon(slotID: TweakDBID, itemType: gamedataItemType, equipmentArea: gamedataEquipmentArea) -> CName {
  if IsExtraQuickhackSlot(slotID) {
    return n"UIIcon.ItemShadow_Program";
  };
  return wrappedMethod(slotID, itemType, equipmentArea);
}

@wrapMethod(UIItemsHelper)
public final static func GetLootingShadowIcon(slotID: TweakDBID, itemType: gamedataItemType, equipmentArea: gamedataEquipmentArea) -> CName {
  if IsExtraQuickhackSlot(slotID) {
    return n"UIIcon.LootingShadow_Program";
  };
  return wrappedMethod(slotID, itemType, equipmentArea);
}

@wrapMethod(UIItemsHelper)
public final static func GetSlotName(slotID: TweakDBID, itemType: gamedataItemType, equipmentArea: gamedataEquipmentArea) -> String {
  if IsExtraQuickhackSlot(slotID) {
    return "Gameplay-Items-Item Type-Prt_Program";
  };
  return wrappedMethod(slotID, itemType, equipmentArea);
}

@wrapMethod(UIItemsHelper)
public final static func GetEmptySlotName(slotId: TweakDBID) -> String {
  if IsExtraQuickhackSlot(slotId) {
    return "UI-Labels-EmptyProgramSlot";
  };
  return wrappedMethod(slotId);
}

// Programs that fit standard slot 8 also fit the three slots on this deck.
public class RegisterQuickhackPlacement extends ScriptableTweak {
  protected cb func OnApply() -> Void {
    let extraSlots = ExtraQuickhackSlots();
    let batch = TweakDBManager.StartBatch();
    for record in TweakDBInterface.GetRecords(n"Item_Record") {
      let item = record as Item_Record;
      if IsDefined(item) && IsDefined(item.ItemType()) && Equals(item.ItemType().Type(), gamedataItemType.Prt_Program) {
        this.AddPlacementSlots(batch, item.GetID(), extraSlots);
      };
    };
    batch.Commit();
  }

  private func AddPlacementSlots(batch: ref<TweakDBBatch>, itemID: TweakDBID, extraSlots: array<TweakDBID>) -> Void {
    let placement = itemID + t".placementSlots";
    let slots = FromVariant<array<TweakDBID>>(TweakDBInterface.GetFlat(placement));
    if !ArrayContains(slots, t"AttachmentSlots.CyberdeckProgram8") {
      return;
    };

    let changed = false;
    for slot in extraSlots {
      if !ArrayContains(slots, slot) {
        ArrayPush(slots, slot);
        changed = true;
      };
    };
    if changed && batch.SetFlat(placement, ToVariant(slots)) {
      batch.UpdateRecord(itemID);
    };
  }
}
