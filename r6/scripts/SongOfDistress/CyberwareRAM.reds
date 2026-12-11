module SongOfDistress

private func CollectBaseRAM(itemID: ItemID, out countedPackages: array<TweakDBID>) -> Float {
  let packages: array<wref<GameplayLogicPackage_Record>>;
  let bonus: Float = 0.0;
  let item = TweakDBInterface.GetItemRecord(ItemID.GetTDBID(itemID));
  if !IsDefined(item) {
    return bonus;
  };

  item.OnEquip(packages);
  for package in packages {
    if IsDefined(package) {
      let prerequisite = package.Prereq();
      if !IsNameValid(prerequisite) || Equals(prerequisite, n"None") {
        let packageID = package.GetID();
        if package.Stackable() || !ArrayContains(countedPackages, packageID) {
          bonus += ReadBaseRAM(package);
          if !package.Stackable() {
            ArrayPush(countedPackages, packageID);
          };
        };
      };
    };
  };
  return bonus;
}

private func ReadBaseRAM(package: wref<GameplayLogicPackage_Record>) -> Float {
  let modifiers: array<wref<StatModifier_Record>>;
  let bonus: Float = 0.0;
  package.Stats(modifiers);
  for modifier in modifiers {
    let constant = modifier as ConstantStatModifier_Record;
    if IsDefined(constant) && constant.Value() > 0.0 && Equals(constant.ModifierType(), n"Additive") {
      let stat = constant.StatType();
      if IsDefined(stat) && Equals(stat.StatType(), gamedataStatType.Memory) {
        bonus += constant.Value();
      };
    };
  };
  return bonus;
}

private func CalculateCyberwareRAM(equipment: ref<EquipmentSystemPlayerData>) -> Float {
  let countedPackages: array<TweakDBID>;
  let bonus: Float = 0.0;
  let hasSong = false;
  let loadout = equipment.GetEquipment();
  let cyberwareAreas = equipment.GetAllCyberwareEquipmentAreas();

  for area in loadout.equipAreas {
    if Equals(area.areaType, gamedataEquipmentArea.SystemReplacementCW) {
      for slot in area.equipSlots {
        if ItemID.IsValid(slot.itemID) && ItemID.GetTDBID(slot.itemID) == t"Items.SongOfDistress" {
          hasSong = true;
        };
      };
    } else {
      if ArrayContains(cyberwareAreas, area.areaType) {
        for slot in area.equipSlots {
          if ItemID.IsValid(slot.itemID) {
            bonus += CollectBaseRAM(slot.itemID, countedPackages);
          };
        };
      };
    };
  };
  return hasSong ? bonus : 0.0;
}

public class RefreshCyberwareRAM extends Event {}

@addField(PlayerPuppet)
private let m_songOfDistressRAM: ref<gameConstantStatModifierData>;

@addField(PlayerPuppet)
private let m_songOfDistressRAMRefreshQueued: Bool;

@addMethod(PlayerPuppet)
private final func SetSongOfDistressRAM(bonus: Float) -> Void {
  if IsDefined(this.m_songOfDistressRAM) && this.m_songOfDistressRAM.value == bonus {
    return;
  };

  let stats = GameInstance.GetStatsSystem(this.GetGame());
  let ownerID = Cast<StatsObjectID>(this.GetEntityID());
  if IsDefined(this.m_songOfDistressRAM) {
    stats.RemoveModifier(ownerID, this.m_songOfDistressRAM);
    this.m_songOfDistressRAM = null;
  };
  if bonus > 0.0 {
    let modifier = RPGManager.CreateStatModifier(gamedataStatType.Memory, gameStatModifierType.Additive, bonus) as gameConstantStatModifierData;
    if stats.AddModifier(ownerID, modifier) {
      this.m_songOfDistressRAM = modifier;
    };
  };
}

@addMethod(PlayerPuppet)
protected cb func OnSongOfDistressRefreshCyberwareRAM(event: ref<RefreshCyberwareRAM>) -> Bool {
  if !this.m_songOfDistressRAMRefreshQueued {
    return false;
  };

  this.m_songOfDistressRAMRefreshQueued = false;
  let equipment = EquipmentSystem.GetData(this);
  if IsDefined(equipment) {
    this.SetSongOfDistressRAM(CalculateCyberwareRAM(equipment));
  };
  return true;
}

@addMethod(EquipmentSystemPlayerData)
private final func QueueSongOfDistressRAMRefresh() -> Void {
  let player = this.m_owner as PlayerPuppet;
  if IsDefined(player) && !player.m_songOfDistressRAMRefreshQueued {
    // A replacement can unequip and equip several items in one operation.
    player.m_songOfDistressRAMRefreshQueued = true;
    player.QueueEvent(new RefreshCyberwareRAM());
  };
}

@wrapMethod(EquipmentSystemPlayerData)
public final func OnAttach() -> Void {
  wrappedMethod();
  this.QueueSongOfDistressRAMRefresh();
}

@wrapMethod(EquipmentSystemPlayerData)
public final func OnRestored() -> Void {
  wrappedMethod();
  this.QueueSongOfDistressRAMRefresh();
}

@wrapMethod(EquipmentSystemPlayerData)
public final func OnDetach() -> Void {
  let player = this.m_owner as PlayerPuppet;
  if IsDefined(player) {
    player.m_songOfDistressRAMRefreshQueued = false;
    player.SetSongOfDistressRAM(0.0);
  };
  wrappedMethod();
}

@wrapMethod(EquipmentSystemPlayerData)
private final func SendPaperdollUpdate(const area: script_ref<SEquipArea>, equipped: Bool, slot: TweakDBID, opt slotindex: Int32, opt ignoreSlot: Bool, opt force: Bool) -> Void {
  wrappedMethod(area, equipped, slot, slotindex, ignoreSlot, force);
  let cyberwareAreas = this.GetAllCyberwareEquipmentAreas();
  if ArrayContains(cyberwareAreas, Deref(area).areaType) {
    this.QueueSongOfDistressRAMRefresh();
  };
}
