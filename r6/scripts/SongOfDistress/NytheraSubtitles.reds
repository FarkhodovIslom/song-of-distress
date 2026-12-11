module SongOfDistress

@wrapMethod(BaseSubtitlesGameController)
private final func SpawnDialogLine(const lineData: script_ref<scnDialogLineData>) -> Void {
  let speakerName = Deref(lineData).speakerName;
  let speaker = Deref(lineData).speaker;
  if !IsStringValid(speakerName) && IsDefined(speaker) {
    speakerName = speaker.GetDisplayName();
  };

  // Canto's shared display name and subtitle speaker label.
  let cantoNameKey = "LocKey#91178";
  if IsStringValid(speakerName) && (Equals(speakerName, cantoNameKey) || Equals(speakerName, GetLocalizedText(cantoNameKey))) {
    let playerSystem = GameInstance.GetPlayerSystem(this.GetGame());
    let player = IsDefined(playerSystem) ? playerSystem.GetLocalPlayerMainGameObject() : null;
    if IsDefined(player) {
      let equipment = EquipmentSystem.GetData(player);
      if IsDefined(equipment) && ItemID.GetTDBID(equipment.GetActiveItem(gamedataEquipmentArea.SystemReplacementCW)) == t"Items.SongOfDistress" {
        let nytheraLine = Deref(lineData);
        nytheraLine.speakerName = "Nythera \"Song of Distress\"";
        wrappedMethod(nytheraLine);
        return;
      };
    };
  };

  wrappedMethod(lineData);
}
