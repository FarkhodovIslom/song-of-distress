module SongOfDistress

public struct EmergencySynapseHit {
  public let attacker: wref<NPCPuppet>;
  public let drainPercent: Float;
  public let minimumPercent: Float;
  public let expiresAt: Float;
}

public class EmergencySynapseBurnoutEvent extends Event {
  public let attacker: wref<NPCPuppet>;
}

@addField(PlayerPuppet)
public let m_songOfDistressEmergencyHits: array<EmergencySynapseHit>;

@addField(PlayerPuppet)
public let m_songOfDistressEmergencyHitLock: RWLock;

@addField(PlayerPuppet)
private let m_songOfDistressEmergencySynapsePendingUntil: Float;

private func DiscardExpiredEmergencyHits(player: wref<PlayerPuppet>, now: Float) -> Void {
  while ArraySize(player.m_songOfDistressEmergencyHits) > 0
    && player.m_songOfDistressEmergencyHits[0].expiresAt < now {
    ArrayErase(player.m_songOfDistressEmergencyHits, 0);
  };
}

private func RecordEmergencySynapseHit(player: wref<PlayerPuppet>, hitEvent: ref<gameHitEvent>, damage: Float) -> Void {
  let game = player.GetGame();
  let pools = GameInstance.GetStatPoolsSystem(game);
  let id = Cast<StatsObjectID>(player.GetEntityID());
  let healthPercent = pools.GetStatPoolValue(id, gamedataStatPoolType.Health, true);
  let healthPoints = pools.ToPoints(id, gamedataStatPoolType.Health, healthPercent);
  if healthPoints <= 0.0 {
    return;
  };

  let data = hitEvent.attackData;
  let minimum = data.GetMinimumHealthPercent();
  if GameInstance.GetGodModeSystem(game).HasGodMode(player.GetEntityID(), gameGodModeType.Immortal) {
    minimum = MaxF(minimum, 1.0);
  };

  // Match the size of the stock health request, including its minimum-health clamp.
  let drain = MinF(damage * healthPercent / healthPoints, MaxF(0.0, healthPercent - minimum));
  if drain <= 0.0 {
    return;
  };

  let hit: EmergencySynapseHit;
  hit.attacker = data.GetInstigator() as NPCPuppet;
  hit.drainPercent = drain;
  if !data.HasFlag(hitFlag.IgnoreStatPoolCustomLimit) {
    hit.minimumPercent = pools.GetStatPoolValueCustomLimit(id, gamedataStatPoolType.Health, true);
  };

  RWLock.Acquire(player.m_songOfDistressEmergencyHitLock);
  let now = EngineTime.ToFloat(GameInstance.GetEngineTime(game));
  hit.expiresAt = now + 0.5;
  DiscardExpiredEmergencyHits(player, now);
  ArrayPush(player.m_songOfDistressEmergencyHits, hit);
  RWLock.Release(player.m_songOfDistressEmergencyHitLock);
}

private func TakeEmergencySynapseAttacker(player: wref<PlayerPuppet>, oldHealth: Float, newHealth: Float) -> wref<NPCPuppet> {
  let attacker: wref<NPCPuppet>;
  let index = 0;
  RWLock.Acquire(player.m_songOfDistressEmergencyHitLock);
  DiscardExpiredEmergencyHits(player, EngineTime.ToFloat(GameInstance.GetEngineTime(player.GetGame())));
  while index < ArraySize(player.m_songOfDistressEmergencyHits) {
    let hit = player.m_songOfDistressEmergencyHits[index];
    let expected = MaxF(oldHealth - hit.drainPercent, hit.minimumPercent);
    if AbsF(expected - newHealth) <= 0.01 {
      attacker = hit.attacker;
      ArrayErase(player.m_songOfDistressEmergencyHits, index);
      break;
    };
    index += 1;
  };
  RWLock.Release(player.m_songOfDistressEmergencyHitLock);
  return attacker;
}

@wrapMethod(StatPoolsManager)
public final static func DrainStatPool(hitEvent: ref<gameHitEvent>, statPoolType: gamedataStatPoolType, value: Float) -> Void {
  if Equals(statPoolType, gamedataStatPoolType.Health) && value > 0.0 {
    let player = hitEvent.target as PlayerPuppet;
    if HasSongOfDistressEquipped(player) {
      RecordEmergencySynapseHit(player, hitEvent, value);
    };
  };
  wrappedMethod(hitEvent, statPoolType, value);
}

@wrapMethod(HealthStatListener)
public func OnStatPoolValueChanged(oldValue: Float, newValue: Float, percToPoints: Float) -> Void {
  wrappedMethod(oldValue, newValue, percToPoints);
  let player = this.m_ownerPuppet;
  if !IsDefined(player) || newValue >= oldValue {
    return;
  };

  // Consume each confirmed damage request, including hits that do not cross the threshold.
  let attacker = TakeEmergencySynapseAttacker(player, oldValue, newValue);
  if oldValue >= 25.0 && newValue < 25.0 && newValue > 0.0 && IsDefined(attacker) {
    let evt = new EmergencySynapseBurnoutEvent();
    evt.attacker = attacker;
    player.QueueEvent(evt);
  };
}

@addMethod(PlayerPuppet)
protected cb func OnSongOfDistressEmergencySynapseBurnout(evt: ref<EmergencySynapseBurnoutEvent>) -> Bool {
  let now = EngineTime.ToFloat(GameInstance.GetSimTime(this.GetGame()));
  if !HasSongOfDistressEquipped(this) || !ScriptedPuppet.IsAlive(this)
    || this.m_songOfDistressEmergencySynapsePendingUntil > now
    || StatusEffectSystem.ObjectHasStatusEffect(this, t"SongOfDistress.EmergencySynapseCooldown")
    || StatusEffectSystem.ObjectHasStatusEffect(this, t"BaseStatusEffect.SmasherICE_DisableCyberdeck")
    || QuickhackModule.IsQuickhackBlockedByScene(this) {
    return false;
  };

  let target = evt.attacker;
  if !IsDefined(target) || !ScriptedPuppet.IsActive(target) || !target.IsQuickHackAble()
    || Equals(GameObject.GetAttitudeTowards(target, this), EAIAttitude.AIA_Friendly) {
    return false;
  };

  let game = this.GetGame();
  let stats = GameInstance.GetStatsSystem(game);
  if stats.GetStatValue(Cast<StatsObjectID>(target.GetEntityID()), gamedataStatType.PreventQuickhacking) > 0.0 {
    return false;
  };

  let record = TweakDBInterface.GetObjectActionRecord(t"QuickHack.BrainMeltLvl4Hack");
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

  // Guard against a second cast in the same update while the cooldown status is being applied.
  this.m_songOfDistressEmergencySynapsePendingUntil = now + 0.25;
  action.SetProxyExecutor(this.TryGetControlledProxy());
  action.StartAction(game);
  action.CompleteAction(game);
  StatusEffectHelper.ApplyStatusEffect(this, t"SongOfDistress.EmergencySynapseCooldown", this.GetEntityID());
  return true;
}
