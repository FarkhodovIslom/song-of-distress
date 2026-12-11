module SongOfDistress

private func HasLowRAMUploadBoost(player: wref<PlayerPuppet>) -> Bool {
  if !IsDefined(player) {
    return false;
  };

  let pools = GameInstance.GetStatPoolsSystem(player.GetGame());
  let owner = Cast<StatsObjectID>(player.GetEntityID());
  return pools.HasActiveStatPool(owner, gamedataStatPoolType.Memory)
    && pools.GetStatPoolValue(owner, gamedataStatPoolType.Memory, false) < 5.0
    && HasSongOfDistressEquipped(player);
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
