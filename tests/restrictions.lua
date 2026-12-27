TEST_BAGS={100,101,102,103}
local ES = EasySell
local db = ES:GetDB()
db.enabled=true;ES:SetProvider(ES.PROVIDER_EASYSELL)
db.maxQuality, db.protectSoulbound, db.sellUnboundEquipment = 2, false, true
db.whitelist = {}

-- Retail must never render a tooltip just to determine binding.
local scans = TEST_TOOLTIP_SCANS or 0
assert(ES:IsBagItemSoulbound(0, 2))
assert(not ES:IsBagItemSoulbound(0, 3))
if TEST_CLIENT ~= "classic" then
    assert((TEST_TOOLTIP_SCANS or 0) == scans)
    assert(EasySellTooltip == nil)
end

-- A marked opaque stand-in exercises guard ordering, not real WoW secrets.
if TEST_CLIENT == "classic" then
    TEST_SECRET = {}
    assert(not ES:IsBagItemSoulbound(0, 2))
    db.protectSoulbound = true
    assert(#ES:GetMatchingItems() == 1, "Unknown binding must protect non-junk equipment")
    db.protectSoulbound = false
    TEST_SECRET = nil
end

local sold = #TEST_SOLD
MerchantFrame:Hide()
ES:SellMatchingItems()
assert(not ES:UseBagItem(0, 1) and #TEST_SOLD == sold)
MerchantFrame:Show()
TEST_COMBAT = true
ES:SellMatchingItems()
assert(not ES:UseBagItem(0, 1) and #TEST_SOLD == sold)
TEST_COMBAT = false

local function resetVisit()
    for _,frame in ipairs(TEST_FRAMES) do if frame.events.MERCHANT_CLOSED then frame.scripts.OnEvent(frame,"MERCHANT_CLOSED") end end
    TEST_BAGS={100,101,102,103};MerchantFrame:Show()
end
resetVisit()
local timers={}
C_Timer.After=function(_,cb) timers[#timers+1]=cb end
local function nextTimer() local cb=table.remove(timers,1);if cb then cb() end end
local function drain() local n=0;while #timers>0 do n=n+1;assert(n<100);nextTimer() end end
-- Single in-flight stack. Confirm stock AND money, then dispatch next.
sold=#TEST_SOLD
local total=ES.sessionTotal
ES:SellMatchingItems()
assert(#TEST_SOLD==sold+1 and ES.sessionTotal==total)
nextTimer()
assert(#TEST_SOLD==sold+2 and ES.sessionTotal==total+24)
drain()
assert(ES.sessionTotal==total+224)
resetVisit()
-- A failed or unconfirmed call never retries this visit.
TEST_USE_ERROR=true;sold=#TEST_SOLD
ES:SellMatchingItems();drain()
TEST_USE_ERROR=false
assert(not ES:IsSaleRunning())
ES:SellMatchingItems();drain();assert(#TEST_SOLD==sold)
resetVisit()
TEST_NO_CONFIRM=true
ES:SellMatchingItems();drain()
assert(#TEST_SOLD==sold+1 and ES.sessionTotal==total+224)
ES:SellMatchingItems();drain();assert(#TEST_SOLD==sold+1)
TEST_NO_CONFIRM=false
resetVisit()
-- Changed slot/whitelist stops the queue before another sale.
sold=#TEST_SOLD
ES:SellMatchingItems()
ES:SetWhitelisted(101,true)
nextTimer();drain()
assert(#TEST_SOLD==sold+1 and ES.sessionTotal==total+248)
ES:SetWhitelisted(101,false)
resetVisit()
-- Graphical preview is non-destructive until an explicit, selected sale.
ES:OpenSalePreview()
assert(ES.previewPanel:IsShown() and #TEST_SOLD==sold+1)
assert(not ES.previewPanel.rows[1]:GetChecked())
ES.previewPanel.rows[1]:SetChecked(true)
ES.previewPanel.rows[1].scripts.OnClick(ES.previewPanel.rows[1])
assert(ES.previewPanel.selected[1])