module SongOfDistress

public func HasSongOfDistressEquipped(player: wref<PlayerPuppet>) -> Bool {
  return ItemID.IsValid(GetEquippedSongOfDistress(player));
}

public func GetEquippedSongOfDistress(player: wref<PlayerPuppet>) -> ItemID {
  if !IsDefined(player) {
    return ItemID.None();
  };

  let equipment = EquipmentSystem.GetData(player);
  if !IsDefined(equipment) {
    return ItemID.None();
  };

  let area = gamedataEquipmentArea.SystemReplacementCW;
  let slots = equipment.GetNumberOfSlots(area, true);
  let index = 0;
  while index < slots {
    let item = equipment.GetItemInEquipSlot(area, index);
    if ItemID.IsValid(item) && ItemID.GetTDBID(item) == t"Items.SongOfDistress" {
      return item;
    };
    index += 1;
  };
  return ItemID.None();
}
