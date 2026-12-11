module SongOfDistress

public class EmergencyMemoryWipeEvent extends Event {
  public let detector: wref<NPCPuppet>;
}

@addField(PlayerPuppet)
private let m_songOfDistressMemoryWipePendingUntil: Float;

@wrapMethod(NPCPuppet)
protected cb func OnPlayerDetectionChangedEvent(evt: ref<PlayerDetectionChangedEvent>) -> Bool {
  let result = wrappedMethod(evt);
  if evt.oldDetectionValue <= 50.0 && evt.newDetectionValue > 50.0 {
    let player = GetPlayer(this.GetGame());
    if HasSongOfDistressEquipped(player) {
      let alert = new EmergencyMemoryWipeEvent();
      alert.detector = this;
      player.QueueEvent(alert);
    };
  };
  return result;
}

@addMethod(PlayerPuppet)
protected cb func OnSongOfDistressEmergencyMemoryWipe(evt: ref<EmergencyMemoryWipeEvent>) -> Bool {
  let game = this.GetGame();
  let now = EngineTime.ToFloat(GameInstance.GetSimTime(game));
  if !HasSongOfDistressEquipped(this) || !ScriptedPuppet.IsAlive(this)
    || this.m_songOfDistressMemoryWipePendingUntil > now
    || StatusEffectSystem.ObjectHasStatusEffect(this, t"SongOfDistress.EmergencyMemoryWipeCooldown")
    || StatusEffectSystem.ObjectHasStatusEffect(this, t"BaseStatusEffect.SmasherICE_DisableCyberdeck")
    || QuickhackModule.IsQuickhackBlockedByScene(this) {
    return false;
  };

  let target = evt.detector;
  if !IsDefined(target) || !ScriptedPuppet.IsActive(target) || !target.IsQuickHackAble()
    || Equals(GameObject.GetAttitudeTowards(target, this), EAIAttitude.AIA_Friendly) {
    return false;
  };

  let senses = target.GetSensesComponent();
  let stats = GameInstance.GetStatsSystem(game);
  if !IsDefined(senses) || senses.GetDetection(this.GetEntityID()) <= 50.0
    || stats.GetStatValue(Cast<StatsObjectID>(target.GetEntityID()), gamedataStatType.PreventQuickhacking) > 0.0 {
    return false;
  };

  let record = TweakDBInterface.GetObjectActionRecord(t"SongOfDistress.EmergencyMemoryWipe");
  if !IsDefined(record) {
    return false;
  };

  let quickhack = RPGManager.CreateSimpleQuickhackData(this, target, record);
  if !IsDefined(quickhack) {
    return false;
  };

  let action = quickhack.m_action as ScriptableDeviceAction;
  if !IsDefined(action) || action.IsInactive() || !CanApplyInstantQuickhack(action, this, target) {
    return false;
  };

  // All detectors dispatch to the player. The guard also covers the cooldown request in flight.
  this.m_songOfDistressMemoryWipePendingUntil = now + 0.25;
  action.SetProxyExecutor(this.TryGetControlledProxy());
  action.SetDisableSpread(true);
  action.StartAction(game);
  action.CompleteAction(game);
  StatusEffectHelper.ApplyStatusEffect(this, t"SongOfDistress.EmergencyMemoryWipeCooldown", this.GetEntityID());
  return true;
}
