module SongOfDistress

@if(ModuleExists("CyberwareEx"))
private func MergeAbsorbedQuickhacks(out hacks: array<PlayerQuickhackData>, item: ItemID, installedProgram: Bool) -> Void {
  let record = RPGManager.GetItemRecord(item);
  if !IsDefined(record) || !IsDefined(record.Quality()) {
    return;
  };

  let actions: array<wref<ObjectAction_Record>>;
  record.ObjectActions(actions);
  for action in actions {
    if IsDefined(action) && IsDefined(action.ObjectActionType()) {
      let type = action.ObjectActionType().Type();
      if Equals(type, gamedataObjectActionType.DeviceQuickHack) || Equals(type, gamedataObjectActionType.PuppetQuickHack)
        || Equals(type, gamedataObjectActionType.VehicleQuickHack) {
        let incoming: PlayerQuickhackData;
        incoming.actionRecord = action;
        incoming.quality = record.Quality().Value();
        if installedProgram {
          incoming.itemID = ItemID.FromTDBID(record.GetID());
        };
        MergeAbsorbedQuickhack(hacks, incoming);
      };
    };
  };
}

@if(ModuleExists("CyberwareEx"))
private func MergeAbsorbedQuickhack(out hacks: array<PlayerQuickhackData>, incoming: PlayerQuickhackData) -> Void {
  let action = incoming.actionRecord;
  let i = 0;
  while i < ArraySize(hacks) {
    let existing = hacks[i].actionRecord;
    if IsDefined(existing) && IsDefined(existing.ObjectActionType())
      && Equals(existing.ActionName(), action.ActionName())
      && Equals(existing.ObjectActionType().Type(), action.ObjectActionType().Type()) {
      if action.Priority() > existing.Priority() {
        hacks[i] = incoming;
      };
      return;
    };
    i += 1;
  };
  ArrayPush(hacks, incoming);
}

@if(ModuleExists("CyberwareEx"))
@wrapMethod(RPGManager)
public final static func GetPlayerQuickHackListWithQuality(player: wref<PlayerPuppet>) -> array<PlayerQuickhackData> {
  let hacks = wrappedMethod(player);
  let donor = GetAbsorbedOS(player);
  if ItemID.IsValid(donor) && EquipmentSystem.IsItemCyberdeck(donor) {
    // The stock cache belongs to the active deck. Add the current donor after reading it.
    MergeAbsorbedQuickhacks(hacks, donor, false);
    for part in ItemModificationSystem.GetAllSlots(player, donor) {
      if ItemID.IsValid(part.installedPart) && InventoryDataManagerV2.IsProgramSlot(part.slotID) {
        MergeAbsorbedQuickhacks(hacks, part.installedPart, true);
      };
    };
  };
  return hacks;
}

@if(ModuleExists("CyberwareEx"))
@wrapMethod(PlayerPuppet)
public final static func GetPlayerQuickHackInCyberDeck(player: wref<PlayerPuppet>) -> array<ItemID> {
  let programs = wrappedMethod(player);
  let donor = GetAbsorbedOS(player);
  if ItemID.IsValid(donor) && EquipmentSystem.IsItemCyberdeck(donor) {
    for part in ItemModificationSystem.GetAllSlots(player, donor) {
      if ItemID.IsValid(part.installedPart) && InventoryDataManagerV2.IsProgramSlot(part.slotID)
        && !ArrayContains(programs, part.installedPart) {
        ArrayPush(programs, part.installedPart);
      };
    };
  };
  return programs;
}
