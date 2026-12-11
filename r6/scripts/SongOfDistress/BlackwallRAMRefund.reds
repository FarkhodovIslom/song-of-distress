module SongOfDistress

@addField(BaseScriptableAction)
private let m_songOfDistressRAMSpent: Float;

@addField(NPCPuppet)
public let m_songOfDistressPendingRefund: Int32;

@addField(NPCPuppet)
public let m_songOfDistressRefundExpiresAt: Float;

@addField(NPCPuppet)
public let m_songOfDistressPreparingRefund: Int32;

@addField(NPCPuppet)
public let m_songOfDistressFatalRefund: Int32;

@addField(NPCPuppet)
public let m_songOfDistressRefundPlayer: wref<PlayerPuppet>;

@addField(TriggerAttackOnOwnerEffect)
private let m_songOfDistressGatewayEffector: Bool;

@addField(Attack_GameEffect)
public let m_songOfDistressRefund: Int32;

@addField(Attack_GameEffect)
public let m_songOfDistressRefundTarget: wref<NPCPuppet>;

private func IsBlackwallGatewayAction(actionID: TweakDBID) -> Bool {
  return actionID == t"QuickHack.BlackWallHack"
    || actionID == t"QuickHack.BossBlackWallHack"
    || actionID == t"QuickHack.ChimeraBlackWallHack"
    || actionID == t"QuickHack.BlackwallHackBounce2"
    || actionID == t"QuickHack.BlackwallHackBounce3"
    || actionID == t"QuickHack.BlackwallHackBounce4"
    || actionID == t"QuickHack.BlackwallHackBounce5"
    || actionID == t"QuickHack.BlackwallHackBounce6";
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
  if spentRAM > 0.0 {
    let target = GameInstance.FindEntityByID(gameInstance, this.GetRequesterID()) as NPCPuppet;
    if IsDefined(target) && !target.IsDead() {
      target.m_songOfDistressPendingRefund = FloorF(spentRAM * 9.0 / 10.0);
      // The vanilla status effects can dispatch the attack after CompleteAction returns.
      target.m_songOfDistressRefundExpiresAt = EngineTime.ToFloat(GameInstance.GetSimTime(gameInstance)) + 5.0;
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
  if !this.m_songOfDistressGatewayEffector || !IsDefined(target) || target.m_songOfDistressPendingRefund <= 0 {
    wrappedMethod(owner);
    return;
  };

  let refund = target.m_songOfDistressPendingRefund;
  target.m_songOfDistressPendingRefund = 0;
  if EngineTime.ToFloat(GameInstance.GetSimTime(owner.GetGame())) <= target.m_songOfDistressRefundExpiresAt {
    target.m_songOfDistressPreparingRefund = refund;
  };
  wrappedMethod(owner);
  target.m_songOfDistressPreparingRefund = 0;
}

@wrapMethod(RPGManager)
public final static func PrepareGameEffectAttack(gi: GameInstance, instigator: ref<GameObject>, source: ref<GameObject>, attackName: TweakDBID, opt position: Vector4, opt hitFlags: array<SHitFlag>, opt target: ref<GameObject>, opt tickRateOverride: Float) -> ref<Attack_GameEffect> {
  let attack = wrappedMethod(gi, instigator, source, attackName, position, hitFlags, target, tickRateOverride);
  if attackName == t"Attacks.BlackwallHackAttack" && IsDefined(attack) {
    let npc = target as NPCPuppet;
    if IsDefined(npc) && npc.m_songOfDistressPreparingRefund > 0 {
      attack.m_songOfDistressRefund = npc.m_songOfDistressPreparingRefund;
      attack.m_songOfDistressRefundTarget = npc;
    };
  };
  return attack;
}

@wrapMethod(StatPoolsManager)
public final static func ApplyDamage(hitEvent: ref<gameHitEvent>, forReal: Bool, out valuesLost: array<SDamageDealt>) -> Void {
  let target = hitEvent.target as NPCPuppet;
  let canConfirmFatalHit = forReal && IsDefined(target) && !target.IsDead() && !target.IsAboutToDieOrDefeated();
  wrappedMethod(hitEvent, forReal, valuesLost);
  if !canConfirmFatalHit || !hitEvent.attackData.HasFlag(hitFlag.WasKillingBlow) {
    return;
  };

  let attack = hitEvent.attackData.GetAttackDefinition() as Attack_GameEffect;
  let player = hitEvent.attackData.GetInstigator() as PlayerPuppet;
  if IsDefined(attack) && attack.m_songOfDistressRefundTarget == target && attack.m_songOfDistressRefund > 0
    && IsDefined(player) && !hitEvent.attackData.HasFlag(hitFlag.Nonlethal) {
    target.m_songOfDistressFatalRefund = attack.m_songOfDistressRefund;
    target.m_songOfDistressRefundPlayer = player;
    attack.m_songOfDistressRefund = 0;
    attack.m_songOfDistressRefundTarget = null;
  } else {
    target.m_songOfDistressFatalRefund = 0;
    target.m_songOfDistressRefundPlayer = null;
  };
}

@wrapMethod(NPCPuppet)
protected cb func OnPotentialDeath(evt: ref<gamePotentialDeathEvent>) -> Bool {
  if this.IsDefeatMechanicActive() && !this.IsAboutToDie() {
    this.m_songOfDistressFatalRefund = 0;
    this.m_songOfDistressRefundPlayer = null;
  };
  return wrappedMethod(evt);
}

@wrapMethod(NPCPuppet)
protected cb func OnDeath(evt: ref<gameDeathEvent>) -> Bool {
  let refund = this.m_songOfDistressFatalRefund;
  let player = this.m_songOfDistressRefundPlayer;
  this.m_songOfDistressFatalRefund = 0;
  this.m_songOfDistressRefundPlayer = null;
  if refund > 0 && IsDefined(player) && (!IsDefined(evt.instigator) || evt.instigator == player) {
    GameInstance.GetStatPoolsSystem(player.GetGame()).RequestChangingStatPoolValue(
      Cast<StatsObjectID>(player.GetEntityID()), gamedataStatPoolType.Memory, Cast<Float>(refund), player, false, false
    );
  };
  return wrappedMethod(evt);
}
