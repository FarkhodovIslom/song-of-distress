module SongOfDistress

public class BlackwallGatewayCast extends IScriptable {
  public let actionID: TweakDBID;
  public let player: wref<PlayerPuppet>;
  public let target: wref<NPCPuppet>;
  public let refund: Int32;
}

@addField(BaseScriptableAction)
private let m_songOfDistressRAMSpent: Float;

@addField(NPCPuppet)
public let m_songOfDistressPendingGateway: ref<BlackwallGatewayCast>;

@addField(NPCPuppet)
public let m_songOfDistressGatewayExpiresAt: Float;

@addField(NPCPuppet)
public let m_songOfDistressPreparingGateway: ref<BlackwallGatewayCast>;

@addField(NPCPuppet)
public let m_songOfDistressFatalGateway: ref<BlackwallGatewayCast>;

@addField(TriggerAttackOnOwnerEffect)
private let m_songOfDistressGatewayEffector: Bool;

@addField(Attack_GameEffect)
public let m_songOfDistressGatewayCast: ref<BlackwallGatewayCast>;

public func IsBlackwallGatewayAction(actionID: TweakDBID) -> Bool {
  return actionID == t"QuickHack.BlackwallHackBounce6" || TDBID.IsValid(NextBlackwallContagionJump(actionID));
}

@wrapMethod(BaseScriptableAction)
public func PayCost(opt checkForOverclockedState: Bool) -> Bool {
  if !IsBlackwallGatewayAction(this.GetObjectActionID()) {
    return wrappedMethod(checkForOverclockedState);
  };

  let player = this.GetExecutor() as PlayerPuppet;
  if !HasSongOfDistressEquipped(player) {
    return wrappedMethod(checkForOverclockedState);
  };

  let record = this.GetObjectActionRecord();
  if !IsDefined(record) || record.GetCostsCount() == 0 {
    return wrappedMethod(checkForOverclockedState);
  };
  let cost = record.GetCostsItem(0) as StatPoolCost_Record;
  if !IsDefined(cost) || !Equals(cost.StatPool().StatPoolType(), gamedataStatPoolType.Memory) {
    return wrappedMethod(checkForOverclockedState);
  };

  // The pool updates asynchronously. Overclock spends the available RAM and pays the rest in health.
  let pools = GameInstance.GetStatPoolsSystem(player.GetGame());
  let ownerID = Cast<StatsObjectID>(player.GetEntityID());
  let availableRAM = pools.GetStatPoolValue(ownerID, gamedataStatPoolType.Memory, false);
  let paid = wrappedMethod(checkForOverclockedState);
  if paid {
    this.m_songOfDistressRAMSpent += MaxF(0.0, MinF(availableRAM, Cast<Float>(this.paymentQuantity)));
  };
  return paid;
}

@wrapMethod(BaseScriptableAction)
public func CompleteAction(gameInstance: GameInstance) -> Void {
  let spentRAM = this.m_songOfDistressRAMSpent;
  this.m_songOfDistressRAMSpent = 0.0;
  let actionID = this.GetObjectActionID();
  if IsBlackwallGatewayAction(actionID) {
    let player = this.GetExecutor() as PlayerPuppet;
    if IsDefined(player) && (spentRAM > 0.0 || HasSongOfDistressEquipped(player)) {
      let target = GameInstance.FindEntityByID(gameInstance, this.GetRequesterID()) as NPCPuppet;
      if IsDefined(target) && !target.IsDead() {
        let cast = new BlackwallGatewayCast();
        cast.actionID = actionID;
        cast.player = player;
        cast.target = target;
        cast.refund = FloorF(spentRAM * 9.0 / 10.0);
        target.m_songOfDistressPendingGateway = cast;
        // The vanilla status effects can dispatch the attack after CompleteAction returns.
        target.m_songOfDistressGatewayExpiresAt = EngineTime.ToFloat(GameInstance.GetSimTime(gameInstance)) + 5.0;
      };
    };
  };
  wrappedMethod(gameInstance);
}

@wrapMethod(TriggerAttackOnOwnerEffect)
protected func Initialize(record: TweakDBID, game: GameInstance, parentRecord: TweakDBID) -> Void {
  wrappedMethod(record, game, parentRecord);
  // Erebus and a quest use the same attack record through different effectors.
  this.m_songOfDistressGatewayEffector = record == t"BaseStatusEffect.HauntedBlackwallForceKill_inline7";
}

@wrapMethod(TriggerAttackOnOwnerEffect)
protected func RepeatedAction(owner: ref<GameObject>) -> Void {
  let target = owner as NPCPuppet;
  if !this.m_songOfDistressGatewayEffector || !IsDefined(target) || !IsDefined(target.m_songOfDistressPendingGateway) {
    wrappedMethod(owner);
    return;
  };

  let cast = target.m_songOfDistressPendingGateway;
  target.m_songOfDistressPendingGateway = null;
  if EngineTime.ToFloat(GameInstance.GetSimTime(owner.GetGame())) <= target.m_songOfDistressGatewayExpiresAt {
    target.m_songOfDistressPreparingGateway = cast;
  };
  wrappedMethod(owner);
  target.m_songOfDistressPreparingGateway = null;
}

@wrapMethod(RPGManager)
public final static func PrepareGameEffectAttack(gi: GameInstance, instigator: ref<GameObject>, source: ref<GameObject>, attackName: TweakDBID, opt position: Vector4, opt hitFlags: array<SHitFlag>, opt target: ref<GameObject>, opt tickRateOverride: Float) -> ref<Attack_GameEffect> {
  let attack = wrappedMethod(gi, instigator, source, attackName, position, hitFlags, target, tickRateOverride);
  if attackName == t"Attacks.BlackwallHackAttack" && IsDefined(attack) {
    let npc = target as NPCPuppet;
    if IsDefined(npc) && IsDefined(npc.m_songOfDistressPreparingGateway)
      && npc.m_songOfDistressPreparingGateway.player == instigator {
      attack.m_songOfDistressGatewayCast = npc.m_songOfDistressPreparingGateway;
    };
  };
  return attack;
}

@wrapMethod(DamageSystem)
private final func ProcessInstantKill(hitEvent: ref<gameHitEvent>) -> Void {
  let data = hitEvent.attackData;
  if !hitEvent.projectionPipeline && data.HasFlag(hitFlag.Kill) {
    let target = hitEvent.target as NPCPuppet;
    if IsDefined(target) && !target.IsDead() && !target.IsAboutToDieOrDefeated() {
      target.m_songOfDistressFatalGateway = null;
      let attack = data.GetAttackDefinition() as Attack_GameEffect;
      if IsDefined(attack) {
        let cast = attack.m_songOfDistressGatewayCast;
        if IsDefined(cast) && cast.target == target && cast.player == data.GetInstigator() {
          // The gateway drains health through the instant-kill path, before ordinary damage is applied.
          target.m_songOfDistressFatalGateway = cast;
          target.m_songOfDistressGatewayExpiresAt = EngineTime.ToFloat(GameInstance.GetSimTime(target.GetGame())) + 5.0;
          attack.m_songOfDistressGatewayCast = null;
        };
      };
    };
  };
  wrappedMethod(hitEvent);
}

@wrapMethod(NPCPuppet)
protected cb func OnPotentialDeath(evt: ref<gamePotentialDeathEvent>) -> Bool {
  if this.IsDefeatMechanicActive() && !this.IsAboutToDie() && !this.IsDead() {
    this.m_songOfDistressFatalGateway = null;
  };
  return wrappedMethod(evt);
}

@wrapMethod(NPCPuppet)
protected cb func OnDeath(evt: ref<gameDeathEvent>) -> Bool {
  let cast = this.m_songOfDistressFatalGateway;
  this.m_songOfDistressFatalGateway = null;
  if IsDefined(cast) && IsDefined(cast.player) && (!IsDefined(evt.instigator) || evt.instigator == cast.player)
    && EngineTime.ToFloat(GameInstance.GetSimTime(this.GetGame())) <= this.m_songOfDistressGatewayExpiresAt {
    let player = cast.player;
    if cast.refund > 0 {
      GameInstance.GetStatPoolsSystem(player.GetGame()).RequestChangingStatPoolValue(
        Cast<StatsObjectID>(player.GetEntityID()), gamedataStatPoolType.Memory, Cast<Float>(cast.refund), player, false, false
      );
    };
    QueueBlackwallContagion(player, this, cast.actionID);
  };
  return wrappedMethod(evt);
}
