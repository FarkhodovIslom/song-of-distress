module SongOfDistress

@addField(BaseScriptableAction)
public let m_songOfDistressManualQuickhack: Bool;

@addField(PlayerPuppet)
public let m_songOfDistressDoubleScriptPendingUntil: Float;

private func IsGatewayQuickhack(record: wref<ObjectAction_Record>) -> Bool {
  let gateway = TweakDBInterface.GetObjectActionRecord(t"QuickHack.BlackWallHack");
  return IsDefined(gateway) && record.ObjectActionUI() == gateway.ObjectActionUI();
}

private func GetInstalledQuickhacks(player: wref<PlayerPuppet>, deck: ItemID) -> array<wref<ObjectAction_Record>> {
  let installed: array<wref<ObjectAction_Record>>;
  CollectInstalledQuickhacks(player, deck, installed);
  let donor = GetAbsorbedOS(player);
  if ItemID.IsValid(donor) && EquipmentSystem.IsItemCyberdeck(donor) {
    CollectInstalledQuickhacks(player, donor, installed);
  };
  return installed;
}

private func CollectInstalledQuickhacks(player: wref<PlayerPuppet>, deck: ItemID, out installed: array<wref<ObjectAction_Record>>) -> Void {
  for slot in ItemModificationSystem.GetAllSlots(player, deck) {
    if ItemID.IsValid(slot.installedPart) && InventoryDataManagerV2.IsProgramSlot(slot.slotID) {
      let item = RPGManager.GetItemRecord(slot.installedPart);
      if IsDefined(item) {
        let records: array<wref<ObjectAction_Record>>;
        item.ObjectActions(records);
        for record in records {
          if IsDefined(record) && !IsGatewayQuickhack(record) && !ArrayContains(installed, record) {
            ArrayPush(installed, record);
          };
        };
      };
    };
  };
}

private func GetTargetQuickhacks(player: wref<PlayerPuppet>, target: wref<GameObject>) -> array<ref<ScriptableDeviceAction>> {
  let result: array<ref<ScriptableDeviceAction>>;
  let puppet = target as ScriptedPuppet;
  if IsDefined(puppet) {
    let ps = puppet.GetPuppetPS();
    let stats = GameInstance.GetStatsSystem(target.GetGame());
    let targetID = Cast<StatsObjectID>(target.GetEntityID());
    if IsDefined(ps) && ScriptedPuppet.IsActive(puppet)
      && stats.GetStatValue(targetID, gamedataStatType.PreventQuickhacking) <= 0.0 {
      let records: array<wref<ObjectAction_Record>>;
      let actions: array<ref<PuppetAction>>;
      let context = ps.GenerateContext(gamedeviceRequestType.Remote, Device.GetInteractionClearance(), player, target.GetEntityID());
      puppet.GetRecord().ObjectActions(records);
      ps.GetAllChoices(records, context, actions);
      for action in actions {
        ArrayPush(result, action);
      };
    };
    return result;
  };

  let ps: ref<ScriptableDeviceComponentPS>;
  let device = target as Device;
  let vehicle = target as VehicleObject;
  if IsDefined(device) {
    ps = device.GetDevicePS();
  } else {
    if IsDefined(vehicle) {
      ps = vehicle.GetVehiclePS();
    };
  };
  if IsDefined(ps) {
    let actions: array<ref<DeviceAction>>;
    let context = ps.GenerateContext(gamedeviceRequestType.Remote, Device.GetInteractionClearance(), player, target.GetEntityID());
    ps.GetRemoteActions(actions, context);
    for action in actions {
      let quickhack = action as ScriptableDeviceAction;
      if IsDefined(quickhack) {
        quickhack.RegisterAsRequester(target.GetEntityID());
        quickhack.SetExecutor(player);
        ArrayPush(result, quickhack);
      };
    };
  };
  return result;
}

public func CanApplyInstantQuickhack(action: ref<ScriptableDeviceAction>, player: wref<PlayerPuppet>, target: wref<GameObject>) -> Bool {
  if !action.IsPossible(target) || !action.IsVisible(player) {
    return false;
  };

  let record = action.GetObjectActionRecord();
  if IsDefined(target as ScriptedPuppet)
    && Equals(record.HackCategory().Type(), gamedataHackCategory.UltimateHack)
    && VehicleComponent.IsMountedToVehicle(target.GetGame(), target) {
    return false;
  };

  let targetPrereqs: array<wref<ObjectActionPrereq_Record>>;
  record.TargetActivePrereqs(targetPrereqs);
  for prereq in targetPrereqs {
    // Instant uploads share the target with any ongoing upload. Keep the other target requirements.
    if IsDefined(prereq) && prereq.GetID() != t"Prereqs.QuickHackUploadingPrereq" {
      let conditions: array<wref<IPrereq_Record>>;
      prereq.FailureConditionPrereq(conditions);
      if !RPGManager.CheckPrereqs(conditions, target) {
        return false;
      };
    };
  };

  let startEffects: array<wref<ObjectActionEffect_Record>>;
  record.StartEffects(startEffects);
  for effect in startEffects {
    let status = effect.StatusEffect();
    if IsDefined(status) && Equals(status.StatusEffectType().Type(), gamedataStatusEffectType.PlayerCooldown)
      && StatusEffectSystem.ObjectHasStatusEffect(player, status.GetID()) {
      return false;
    };
  };
  return true;
}

private func SelectDoubleScript(player: wref<PlayerPuppet>, deck: ItemID, target: wref<GameObject>) -> ref<ScriptableDeviceAction> {
  if !IsDefined(target) || !target.IsQuickHackAble()
    || StatusEffectSystem.ObjectHasStatusEffect(player, t"BaseStatusEffect.SmasherICE_DisableCyberdeck") {
    return null;
  };

  let installed = GetInstalledQuickhacks(player, deck);
  if ArraySize(installed) == 0 {
    return null;
  };

  let actions = GetTargetQuickhacks(player, target);
  let candidates: array<ref<ScriptableDeviceAction>>;
  let seen: array<CName>;
  for action in actions {
    let targetRecord = action.GetObjectActionRecord();
    if IsDefined(targetRecord) && action.IsQuickHack() && !action.IsInactive() && !IsGatewayQuickhack(targetRecord) {
      let name = targetRecord.ActionName();
      if !ArrayContains(seen, name) {
        let installedRecord: wref<ObjectAction_Record>;
        for record in installed {
          if Equals(record.ActionName(), name) && Equals(record.ObjectActionType().Type(), targetRecord.ObjectActionType().Type())
            && (!IsDefined(installedRecord) || record.Priority() > installedRecord.Priority()) {
            installedRecord = record;
          };
        };
        if IsDefined(installedRecord) {
          if installedRecord.Priority() >= targetRecord.Priority() {
            action.SetObjectActionID(installedRecord.GetID());
          };
          if CanApplyInstantQuickhack(action, player, target) {
            ArrayPush(candidates, action);
            ArrayPush(seen, name);
          };
        };
      };
    };
  };

  let count = ArraySize(candidates);
  if count == 0 {
    return null;
  };
  return candidates[RandRange(0, count)];
}

@wrapMethod(QuickhacksListGameController)
private final func ApplyQuickHack(shouldUseUI: Bool) -> Bool {
  if shouldUseUI && IsDefined(this.m_selectedData) && !this.m_selectedData.m_isLocked
    && IsDefined(this.m_selectedData.m_action) {
    this.m_selectedData.m_action.m_songOfDistressManualQuickhack = true;
  };
  return wrappedMethod(shouldUseUI);
}

@wrapMethod(QuickSlotsManager)
private final func ApplyQuickHack(const command: script_ref<QuickSlotCommand>) -> Void {
  let action = Deref(command).interactiveAction as BaseScriptableAction;
  if IsDefined(action) {
    action.m_songOfDistressManualQuickhack = true;
  };
  wrappedMethod(command);
}

@wrapMethod(BaseScriptableAction)
public func CompleteAction(gameInstance: GameInstance) -> Void {
  let manual = this.m_songOfDistressManualQuickhack;
  this.m_songOfDistressManualQuickhack = false;
  wrappedMethod(gameInstance);
  if !manual {
    return;
  };

  let primary = this as ScriptableDeviceAction;
  let record = this.GetObjectActionRecord();
  if !IsDefined(primary) || !primary.IsQuickHack() || !IsDefined(record) || IsGatewayQuickhack(record) {
    return;
  };

  let player = this.GetExecutor() as PlayerPuppet;
  let deck = GetEquippedSongOfDistress(player);
  if !ItemID.IsValid(deck) {
    return;
  };

  let now = EngineTime.ToFloat(GameInstance.GetSimTime(gameInstance));
  if player.m_songOfDistressDoubleScriptPendingUntil > now
    || StatusEffectSystem.ObjectHasStatusEffect(player, t"SongOfDistress.DoubleScriptCooldown") || RandF() >= 0.25 {
    return;
  };

  let target = GameInstance.FindEntityByID(gameInstance, this.GetRequesterID()) as GameObject;
  let extra = SelectDoubleScript(player, deck, target);
  if !IsDefined(extra) {
    return;
  };

  // The status is saved with the player. The short guard covers casts in the same update.
  player.m_songOfDistressDoubleScriptPendingUntil = now + 0.25;
  StatusEffectHelper.ApplyStatusEffect(player, t"SongOfDistress.DoubleScriptCooldown", player.GetEntityID());
  extra.SetProxyExecutor(this.GetProxyExecutor());
  extra.StartAction(gameInstance);
  extra.CompleteAction(gameInstance);
}
