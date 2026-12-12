module SongOfDistress

@wrapMethod(Vendor)
public final func GetCyberwareForSale(checkPlayerCanBuy: Bool) -> array<SItemStack> {
  // Initialize and regenerate the saved vendor stock before making changes.
  let result = wrappedMethod(checkPlayerCanBuy);
  if this.GetVendorTweakID() != t"Vendors.wat_lch_ripperdoc_01" {
    return result;
  };

  let vendor = this.GetVendorObject();
  let player = GetPlayer(this.m_gameInstance);
  let record = TweakDBInterface.GetItemRecord(t"Items.SongOfDistress");
  if !IsDefined(vendor) || !IsDefined(player) || !IsDefined(record) {
    return result;
  };

  let transactions = GameInstance.GetTransactionSystem(this.m_gameInstance);
  let itemID = ItemID.FromTDBID(record.GetID());
  let index = 0;
  while index < ArraySize(this.m_stock) {
    if ItemID.GetTDBID(this.m_stock[index].itemID) == record.GetID() && this.m_stock[index].quantity > 0 {
      this.m_stock[index].isAvailable = true;
      itemID = this.m_stock[index].itemID;
      if !transactions.HasItem(vendor, itemID) {
        transactions.GiveItem(vendor, itemID, this.m_stock[index].quantity, record.Tags());
      };
      return wrappedMethod(checkPlayerCanBuy);
    };
    index += 1;
  };

  let stock: SItemStack;
  stock.itemID = itemID;
  stock.quantity = 1;
  stock.isAvailable = true;
  transactions.GiveItem(vendor, itemID, 1, record.Tags());
  if !transactions.HasItem(vendor, itemID) {
    return result;
  };

  this.AddItemsToStock(stock);
  return wrappedMethod(checkPlayerCanBuy);
}
