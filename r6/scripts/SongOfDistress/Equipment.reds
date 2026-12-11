module SongOfDistress

public func HasSongOfDistressEquipped(player: wref<PlayerPuppet>) -> Bool {
  if !IsDefined(player) {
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
