module SongOfDistress

@if(ModuleExists("CyberwareEx"))
private func AbsorbedDeckStat(record: wref<Item_Record>, statType: gamedataStatType) -> Float {
  let result = 0.0;
  if IsDefined(record) {
    let packages: array<wref<GameplayLogicPackage_Record>>;
    record.OnEquip(packages);
    for package in packages {
      if IsDefined(package) {
        let modifiers: array<wref<StatModifier_Record>>;
        package.Stats(modifiers);
        for modifier in modifiers {
          let constant = modifier as ConstantStatModifier_Record;
          if IsDefined(constant) && IsDefined(constant.StatType()) && Equals(constant.StatType().StatType(), statType) {
            result = constant.Value();
          };
        };
      };
    };
  };
  return result;
}

@if(ModuleExists("CyberwareEx"))
@addMethod(CyberdeckTooltip)
private func ShowAbsorbedDeckStats(item: ItemID) -> Void {
  if !ItemID.IsValid(item) || item != GetEquippedSongOfDistress(this.m_player) {
    return;
  };

  let donor = GetAbsorbedOS(this.m_player);
  if !ItemID.IsValid(donor) || !EquipmentSystem.IsItemCyberdeck(donor) {
    return;
  };

  let songRecord = RPGManager.GetItemRecord(item);
  let donorRecord = RPGManager.GetItemRecord(donor);
  let memory = AbsorbedDeckStat(songRecord, gamedataStatType.Memory) + AbsorbedDeckStat(donorRecord, gamedataStatType.Memory);
  let buffer = AbsorbedDeckStat(songRecord, gamedataStatType.BufferSize) + AbsorbedDeckStat(donorRecord, gamedataStatType.BufferSize);
  inkTextRef.SetText(this.m_cybderdeckBaseMemoryValue, FloatToStringPrec(memory, 0));
  inkTextRef.SetText(this.m_cybderdeckBufferValue, FloatToStringPrec(buffer, 0));
}

@if(ModuleExists("CyberwareEx"))
@wrapMethod(CyberdeckTooltip)
protected final func UpdateCyberdeckStats() -> Void {
  wrappedMethod();
  this.ShowAbsorbedDeckStats(InventoryItemData.GetID(this.m_data.inventoryItemData));
}

@if(ModuleExists("CyberwareEx"))
@wrapMethod(CyberdeckTooltip)
protected final func NEW_UpdateCyberdeckStats() -> Void {
  wrappedMethod();
  this.ShowAbsorbedDeckStats(this.m_itemData.GetID());
}

@if(ModuleExists("CyberwareEx"))
@wrapMethod(CyberdeckTooltip)
protected final func GetAbilities(itemData: ref<gameItemData>, itemRecord: wref<Item_Record>) -> array<InventoryItemAbility> {
  let abilities = wrappedMethod(itemData, itemRecord);
  if IsDefined(itemData) && itemData.GetID() == GetEquippedSongOfDistress(this.m_player) {
    let donor = GetAbsorbedOS(this.m_player);
    if ItemID.IsValid(donor) {
      let data = RPGManager.GetItemData(this.m_player.GetGame(), this.m_player, donor);
      let record = RPGManager.GetItemRecord(donor);
      if IsDefined(data) && IsDefined(record) {
        for ability in wrappedMethod(data, record) {
          let duplicate = false;
          for existing in abilities {
            if Equals(existing.Description, ability.Description) {
              duplicate = true;
              break;
            };
          };
          if !duplicate {
            ArrayPush(abilities, ability);
          };
        };
      };
    };
  };
  return abilities;
}
