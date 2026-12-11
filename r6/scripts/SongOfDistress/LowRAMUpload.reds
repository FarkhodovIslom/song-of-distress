module SongOfDistress

private func HasLowRAMUploadBoost(player: wref<PlayerPuppet>) -> Bool {
  if !IsDefined(player) {
    return false;
  };

  let pools = GameInstance.GetStatPoolsSystem(player.GetGame());
  let owner = Cast<StatsObjectID>(player.GetEntityID());
  if !pools.HasActiveStatPool(owner, gamedataStatPoolType.Memory)
    || pools.GetStatPoolValue(owner, gamedataStatPoolType.Memory, false) >= 5.0 {
    return false;
  };

  let equipment = EquipmentSystem.GetData(player);
  if !IsDefined(equipment) {
    return false;
  };

  let area = gamedataEquipmentArea.SystemReplacementCW;
  let slots = equipment.GetNumberOfSlots(area, true);
  let index = 0;
  while index < slots {
    let item = equipment.GetItemInEquipSlot(area, index);
    if ItemID.IsValid(item) && ItemID.GetTDBID(item) == t"Items.SongOfDistress" {
      return true;
    };
    index += 1;
  };
  return false;
}

@wrapMethod(BaseScriptableAction)
public func GetActivationTime() -> Float {
  let duration = wrappedMethod();
  let action = this as ScriptableDeviceAction;
  if duration > 0.0 && IsDefined(action) && action.IsQuickHack()
    && HasLowRAMUploadBoost(action.GetExecutor() as PlayerPuppet) {
    return duration / 3.7;
  };
  return duration;
}
