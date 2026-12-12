module SongOfDistress

public class DeadManSwitchEvent extends Event {}

@addField(PlayerPuppet)
private let m_songOfDistressDeadManSwitchArmed: Bool;

private func IsDeadManSwitchReady(player: wref<PlayerPuppet>) -> Bool {
  if !IsDefined(player) || !HasSongOfDistressEquipped(player) {
    return false;
  };

  let stats = GameInstance.GetStatsSystem(player.GetGame());
  let playerID = Cast<StatsObjectID>(player.GetEntityID());
  return stats.GetStatValue(playerID, gamedataStatType.HasKerenzikov) > 0.0
    && !StatusEffectSystem.ObjectHasStatusEffect(player, t"BaseStatusEffect.KerenzikovCooldown")
    && !StatusEffectSystem.ObjectHasStatusEffect(player, t"BaseStatusEffect.KerenzikovPlayerBuff")
    && !StatusEffectSystem.ObjectHasStatusEffect(player, t"SongOfDistress.DeadManSwitchCooldown");
}

@wrapMethod(ResurrectEvents)
protected func OnEnter(stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
  let player = scriptInterface.executionOwner as PlayerPuppet;
  // Entering this state means the game has already accepted Second Heart.
  // Its readiness is consumed by the resurrection and does not gate this chain.
  if IsDefined(player) {
    player.m_songOfDistressDeadManSwitchArmed = IsDeadManSwitchReady(player);
    if player.m_songOfDistressDeadManSwitchArmed {
      StatusEffectHelper.ApplyStatusEffect(player, t"SongOfDistress.DeadManSwitchCooldown", player.GetEntityID());
    };
  };
  wrappedMethod(stateContext, scriptInterface);
}

@wrapMethod(ResurrectEvents)
protected func OnExit(stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
  let player = scriptInterface.executionOwner as PlayerPuppet;
  wrappedMethod(stateContext, scriptInterface);
  if IsDefined(player) && player.m_songOfDistressDeadManSwitchArmed {
    player.m_songOfDistressDeadManSwitchArmed = false;
    let evt = new DeadManSwitchEvent();
    GameInstance.GetDelaySystem(player.GetGame()).DelayEvent(player, evt, 0.5, false);
  };
}

private func ActivateDeadManSwitchKerenzikov(player: wref<PlayerPuppet>) -> Bool {
  let game = player.GetGame();
  let stats = GameInstance.GetStatsSystem(game);
  let playerID = Cast<StatsObjectID>(player.GetEntityID());
  let duration = stats.GetStatValue(playerID, gamedataStatType.TimeDilationKerenzikovDuration);
  let worldScale = stats.GetStatValue(playerID, gamedataStatType.TimeDilationKerenzikovTimeScale);
  let playerScale = stats.GetStatValue(playerID, gamedataStatType.TimeDilationKerenzikovPlayerTimeScale);
  let timeSystem = GameInstance.GetTimeSystem(game);
  if duration <= 0.0 || !IsDefined(timeSystem) {
    return false;
  };

  TimeDilationHelper.SetIgnoreTimeDilationOnLocalPlayerZero(player, false);
  timeSystem.SetTimeDilation(n"SongOfDistressDeadManSwitch", worldScale, duration, n"KereznikovDodgeEaseIn", n"KerenzikovEaseOut");
  timeSystem.SetTimeDilationOnLocalPlayerZero(n"SongOfDistressDeadManSwitch", playerScale, duration, n"KereznikovDodgeEaseIn", n"KerenzikovEaseOut");
  StatusEffectHelper.ApplyStatusEffect(player, t"BaseStatusEffect.KerenzikovPlayerBuff", player.GetEntityID());
  return true;
}

private func SupportsDeadManSwitchGateway(target: wref<NPCPuppet>, gateway: wref<ObjectAction_Record>) -> Bool {
  let records: array<wref<ObjectAction_Record>>;
  target.GetRecord().ObjectActions(records);
  for record in records {
    if record.ObjectActionUI() == gateway.ObjectActionUI() {
      return true;
    };
  };
  return false;
}

private func IsDeadManSwitchTarget(target: wref<NPCPuppet>, player: wref<PlayerPuppet>, gateway: wref<ObjectAction_Record>) -> Bool {
  if !IsDefined(target) || !ScriptedPuppet.IsActive(target) || !ScriptedPuppet.IsAlive(target)
    || ScriptedPuppet.IsDefeated(target) || ScriptedPuppet.IsUnconscious(target)
    || target.IsCrowd() || target.IsCharacterCivilian() || !target.IsQuickHackAble()
    || !NPCPuppet.IsInCombatWithTarget(target, player)
    || !Equals(GameObject.GetAttitudeTowards(target, player), EAIAttitude.AIA_Hostile)
    || !SupportsDeadManSwitchGateway(target, gateway) {
    return false;
  };

  let stats = GameInstance.GetStatsSystem(target.GetGame());
  return stats.GetStatValue(Cast<StatsObjectID>(target.GetEntityID()), gamedataStatType.PreventQuickhacking) <= 0.0;
}

private func CastDeadManSwitchGateway(target: wref<NPCPuppet>, player: wref<PlayerPuppet>, gateway: wref<ObjectAction_Record>) -> Void {
  if !IsDeadManSwitchTarget(target, player, gateway) {
    return;
  };

  let quickhack = RPGManager.CreateSimpleQuickhackData(player, target, gateway);
  if !IsDefined(quickhack) {
    return;
  };

  let action = quickhack.m_action as ScriptableDeviceAction;
  if !IsDefined(action) || action.IsInactive() || !CanApplyInstantQuickhack(action, player, target) {
    return;
  };

  action.SetProxyExecutor(player.TryGetControlledProxy());
  action.SetDisableSpread(true);
  action.StartAction(player.GetGame());
  action.CompleteAction(player.GetGame());
}

@addMethod(PlayerPuppet)
protected cb func OnSongOfDistressDeadManSwitch(evt: ref<DeadManSwitchEvent>) -> Bool {
  if !HasSongOfDistressEquipped(this) || !ScriptedPuppet.IsAlive(this)
    || StatusEffectSystem.ObjectHasStatusEffect(this, t"BaseStatusEffect.SmasherICE_DisableCyberdeck") {
    return false;
  };

  ActivateDeadManSwitchKerenzikov(this);

  let gateway = TweakDBInterface.GetObjectActionRecord(t"SongOfDistress.DeadManSwitchGateway");
  if !IsDefined(gateway) {
    return false;
  };

  let query: TargetSearchQuery;
  let parts: array<TS_TargetPartInfo>;
  query.testedSet = TargetingSet.Complete;
  query.searchFilter = TSF_EnemyNPC();
  query.includeSecondaryTargets = false;
  query.ignoreInstigator = true;
  query.maxDistance = 75.0;
  query.filterObjectByDistance = true;
  GameInstance.GetTargetingSystem(this.GetGame()).GetTargetParts(this, query, parts);

  let targets: array<wref<NPCPuppet>>;
  let i = 0;
  while i < ArraySize(parts) {
    let component = TS_TargetPartInfo.GetComponent(parts[i]);
    if IsDefined(component) {
      let target = component.GetEntity() as NPCPuppet;
      if IsDefined(target) && !ArrayContains(targets, target)
        && Vector4.Distance(this.GetWorldPosition(), target.GetWorldPosition()) <= 75.0 {
        ArrayPush(targets, target);
      };
    };
    i += 1;
  };

  i = 0;
  while i < ArraySize(targets) {
    CastDeadManSwitchGateway(targets[i], this, gateway);
    i += 1;
  };
  return true;
}
