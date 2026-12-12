module SongOfDistress

// Cyberware-EX chooses the first cyberdeck it finds. Keep Song of Distress
// as the active deck even when the donor occupies an earlier OS slot.
@if(ModuleExists("CyberwareEx"))
@wrapMethod(EquipmentSystemPlayerData)
public func GetTaggedItem(equipArea: gamedataEquipmentArea, requiredTag: CName) -> ItemID {
  if Equals(equipArea, gamedataEquipmentArea.SystemReplacementCW) && Equals(requiredTag, n"Cyberdeck") {
    let song = GetEquippedSongOfDistress(this.m_owner as PlayerPuppet);
    if ItemID.IsValid(song) {
      return song;
    };
  };
  return wrappedMethod(equipArea, requiredTag);
}
