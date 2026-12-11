module SongOfDistress

private func IsHauntedCyberdeck(item: ItemID) -> Bool {
  if !ItemID.IsValid(item) {
    return false;
  };
  let record = TweakDBInterface.GetItemRecord(ItemID.GetTDBID(item));
  return IsDefined(record) && record.TagsContains(n"Haunted_Deck");
}

private func IsCantoSpeaker(name: String) -> Bool {
  if !IsStringValid(name) {
    return false;
  };

  let key = "LocKey#91178";
  if Equals(name, key) || Equals(name, "Story-ep1-journal-codex-glossary-Militech_canto_mk_6_title") {
    return true;
  };

  // The HUD localizes the name parameter even when the scene supplies a key.
  let localizedName = StrBeginsWith(name, "LocKey#") ? GetLocalizedText(name) : name;
  if !IsStringValid(localizedName) {
    return false;
  };

  let canto = TweakDBInterface.GetItemRecord(t"Items.HauntedCyberdeck_LegendaryPlusPlus");
  return Equals(localizedName, GetLocalizedText(key))
    || (IsDefined(canto) && Equals(localizedName, GetLocalizedItemNameByCName(canto.DisplayName())))
    || Equals(localizedName, "Милитех «Песнь» (вер. 6)")
    || Equals(localizedName, "Militech Canto Mk.6");
}

private func ResolveNytheraSpeaker(player: wref<GameObject>, speaker: wref<GameObject>) -> Bool {
  let song = t"Items.SongOfDistress";
  let sourceItem = speaker as ItemObject;
  if IsDefined(sourceItem) && IsHauntedCyberdeck(sourceItem.GetItemID()) {
    return ItemID.GetTDBID(sourceItem.GetItemID()) == song;
  };
  if !IsDefined(player) {
    return false;
  };

  let equipment = EquipmentSystem.GetData(player);
  if !IsDefined(equipment) {
    return false;
  };

  let area = gamedataEquipmentArea.SystemReplacementCW;
  let active = equipment.GetActiveItem(area);
  if IsHauntedCyberdeck(active) {
    return ItemID.GetTDBID(active) == song;
  };

  // Cyberware-EX can equip a second deck while reporting a different OS as active.
  let hasSong = false;
  let slot = 0;
  let slotCount = equipment.GetNumberOfSlots(area, true);
  while slot < slotCount {
    let item = equipment.GetItemInEquipSlot(area, slot);
    if ItemID.GetTDBID(item) == song {
      hasSong = true;
    } else {
      if IsHauntedCyberdeck(item) {
        return false;
      };
    };
    slot += 1;
  };
  return hasSong;
}

@wrapMethod(BaseSubtitlesGameController)
private final func SpawnDialogLine(const lineData: script_ref<scnDialogLineData>) -> Void {
  let speaker = Deref(lineData).speaker;
  let name = Deref(lineData).speakerName;
  if !IsStringValid(name) && IsDefined(speaker) {
    name = speaker.GetDisplayName();
  };
  if IsCantoSpeaker(name) {
    let player = this.GetPlayerControlledObject();
    let playerSystem = GameInstance.GetPlayerSystem(this.GetGame());
    if IsDefined(playerSystem) && IsDefined(playerSystem.GetLocalPlayerMainGameObject()) {
      player = playerSystem.GetLocalPlayerMainGameObject();
    };
    if ResolveNytheraSpeaker(player, speaker) {
      let nytheraLine = Deref(lineData);
      nytheraLine.speakerName = "Nythera \"Song of Distress\"";
      wrappedMethod(nytheraLine);
      return;
    };
  };
  wrappedMethod(lineData);
}
