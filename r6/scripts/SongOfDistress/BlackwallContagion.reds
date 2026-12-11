module SongOfDistress

public class BlackwallContagionJump extends Event {
  public let origin: wref<NPCPuppet>;
  public let position: Vector4;
  public let actionID: TweakDBID;
}

@addField(PlayerPuppet)
public let m_songOfDistressContagionPendingUntil: Float;

@addField(EffectExecutor_Spread)
private let m_songOfDistressContagionHandled: Bool;

public func NextBlackwallContagionJump(actionID: TweakDBID) -> TweakDBID {
  switch actionID {
    case t"QuickHack.BlackWallHack":
    case t"QuickHack.BossBlackWallHack":
    case t"QuickHack.ChimeraBlackWallHack":
      return t"QuickHack.BlackwallHackBounce2";
    case t"QuickHack.BlackwallHackBounce2":
      return t"QuickHack.BlackwallHackBounce3";
    case t"QuickHack.BlackwallHackBounce3":
      return t"QuickHack.BlackwallHackBounce4";
    case t"QuickHack.BlackwallHackBounce4":
      return t"QuickHack.BlackwallHackBounce5";
    case t"QuickHack.BlackwallHackBounce5":
      return t"QuickHack.BlackwallHackBounce6";
  };
  return TDBID.None();
}

private func IsContagionCoolingDown(player: wref<PlayerPuppet>) -> Bool {
  return player.m_songOfDistressContagionPendingUntil > EngineTime.ToFloat(GameInstance.GetSimTime(player.GetGame()))
    || StatusEffectSystem.ObjectHasStatusEffect(player, t"SongOfDistress.BlackwallContagionCooldown");
}

private func BlackwallContagionRadius() -> Float {
  return 15.0;
}

public func QueueBlackwallContagion(player: wref<PlayerPuppet>, victim: wref<NPCPuppet>, completedActionID: TweakDBID) -> Void {
  let nextActionID = NextBlackwallContagionJump(completedActionID);
  if !TDBID.IsValid(nextActionID) || !HasSongOfDistressEquipped(player)
    || (nextActionID == t"QuickHack.BlackwallHackBounce2" && IsContagionCoolingDown(player)) {
    return;
  };

  let jump = new BlackwallContagionJump();
  jump.origin = victim;
  jump.position = victim.GetWorldPosition();
  jump.actionID = nextActionID;
  // Allow the killing upload's RAM refund to reach the stat pool before trying to pay for the jump.
  GameInstance.GetDelaySystem(player.GetGame()).DelayEventNextFrame(player, jump);
}

@addMethod(PlayerPuppet)
protected cb func OnSongOfDistressBlackwallContagion(evt: ref<BlackwallContagionJump>) -> Bool {
  if !HasSongOfDistressEquipped(this) || !IsDefined(evt.origin) {
    return false;
  };

  let action = TweakDBInterface.GetObjectActionRecord(evt.actionID);
  let spread = TweakDBInterface.GetSpreadEffectorRecord(t"QuickHack.BlackWallHack_inline4");
  if !IsDefined(action) || !IsDefined(spread)
    || (evt.actionID == t"QuickHack.BlackwallHackBounce2" && IsContagionCoolingDown(this)) {
    return false;
  };

  let effect = GameInstance.GetGameEffectSystem(this.GetGame()).CreateEffectStatic(
    n"forceVisionAppearanceOnNPC", spread.EffectTag(), this
  );
  if !IsDefined(effect) {
    return false;
  };

  let data = effect.GetSharedData();
  let keys = GetAllBlackboardDefs().EffectSharedData;
  let radius = BlackwallContagionRadius();
  EffectData.SetVector(data, keys.position, evt.position);
  EffectData.SetFloat(data, keys.radius, radius);
  EffectData.SetFloat(data, keys.maxPathLength, radius * 2.0);
  EffectData.SetEntity(data, keys.entity, evt.origin);
  EffectData.SetVariant(data, keys.statusEffect, ToVariant(action));
  EffectData.SetInt(data, keys.attackNumber, 1);
  EffectData.SetBool(data, keys.debugBool, false);
  EffectData.SetName(data, keys.slotName, n"SongOfDistressBlackwallContagion");
  return effect.Run();
}

@wrapMethod(SpreadInitEffector)
protected func ActionOn(owner: ref<GameObject>) -> Void {
  if IsDefined(this.m_objectActionRecord) && IsBlackwallGatewayAction(this.m_objectActionRecord.GetID())
    && HasSongOfDistressEquipped(this.m_player) {
    return;
  };
  wrappedMethod(owner);
}

@wrapMethod(SpreadEffector)
protected func ActionOn(owner: ref<GameObject>) -> Void {
  if IsDefined(this.m_objectActionRecord) && IsBlackwallGatewayAction(this.m_objectActionRecord.GetID())
    && HasSongOfDistressEquipped(this.m_player) {
    return;
  };
  wrappedMethod(owner);
}

private func IsValidContagionTarget(target: wref<NPCPuppet>, player: wref<PlayerPuppet>, action: wref<ObjectAction_Record>) -> Bool {
  if !IsDefined(target) || !target.IsQuickHackAble() || !ScriptedPuppet.IsActive(target)
    || Equals(GameObject.GetAttitudeTowards(target, player), EAIAttitude.AIA_Friendly) {
    return false;
  };

  let records: array<wref<ObjectAction_Record>>;
  let supportsGateway = false;
  target.GetRecord().ObjectActions(records);
  for record in records {
    if record.ObjectActionUI() == action.ObjectActionUI() {
      supportsGateway = true;
      break;
    };
  };
  if !supportsGateway {
    return false;
  };

  let stats = GameInstance.GetStatsSystem(target.GetGame());
  if stats.GetStatValue(Cast<StatsObjectID>(target.GetEntityID()), gamedataStatType.PreventQuickhacking) > 0.0 {
    return false;
  };

  let prereqs: array<wref<ObjectActionPrereq_Record>>;
  action.TargetActivePrereqs(prereqs);
  for prereq in prereqs {
    let conditions: array<wref<IPrereq_Record>>;
    prereq.FailureConditionPrereq(conditions);
    if !RPGManager.CheckPrereqs(conditions, target) {
      return false;
    };
  };
  return true;
}

@wrapMethod(EffectExecutor_Spread)
public final func Process(ctx: EffectScriptContext, applierCtx: EffectExecutionScriptContext) -> Bool {
  let data = EffectScriptContext.GetSharedData(ctx);
  let keys = GetAllBlackboardDefs().EffectSharedData;
  let marker: CName;
  if !EffectData.GetName(data, keys.slotName, marker) || NotEquals(marker, n"SongOfDistressBlackwallContagion") {
    return wrappedMethod(ctx, applierCtx);
  };

  let player = this.m_player;
  let record = this.m_objectActionRecord;
  if this.m_songOfDistressContagionHandled || !HasSongOfDistressEquipped(player)
    || !IsDefined(record) || StatusEffectSystem.ObjectHasStatusEffect(player, t"BaseStatusEffect.SmasherICE_DisableCyberdeck") {
    return false;
  };

  let firstJump = record.GetID() == t"QuickHack.BlackwallHackBounce2";
  if firstJump && IsContagionCoolingDown(player) {
    return false;
  };

  let target = EffectExecutionScriptContext.GetTarget(applierCtx) as NPCPuppet;
  let position: Vector4;
  if !EffectData.GetVector(data, keys.position, position) {
    return false;
  };
  if !IsValidContagionTarget(target, player, record)
    || Vector4.Distance(position, target.GetWorldPosition()) > BlackwallContagionRadius() {
    return true;
  };

  let action = new AIQuickHackAction();
  action.RegisterAsRequester(target.GetEntityID());
  action.SetExecutor(player);
  action.SetObjectActionID(record.GetID());
  action.SetUp(target.GetPuppetPS());
  action.SetProxyExecutor(player.TryGetControlledProxy());
  if !action.IsPossible(target) {
    return true;
  };

  this.m_songOfDistressContagionHandled = true;
  if !action.PayCost(false) {
    return false;
  };

  if firstJump {
    player.m_songOfDistressContagionPendingUntil = EngineTime.ToFloat(GameInstance.GetSimTime(player.GetGame())) + 0.25;
    StatusEffectHelper.ApplyStatusEffect(player, t"SongOfDistress.BlackwallContagionCooldown", player.GetEntityID());
  };

  // The jump has already paid strictly in RAM. Let the normal upload run without a second charge.
  action.SetCanSkipPayCost(true);
  action.ProcessRPGAction(player.GetGame());
  return false;
}
