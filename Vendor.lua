local ES = EasySell
local coin=(C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString) or GetCoinTextureString
local queue, pending, serial, completion, runTotal, autoRun, visitUncertain
local preview
serial=0
local function readable(v) return not issecretvalue or not issecretvalue(v) end
local function number(v) return readable(v) and type(v)=="number" and v>=0 and v==v and v or nil end
local function funds() return type(GetMoney)=="function" and number(GetMoney()) end
local function visible()
    return MerchantFrame and MerchantFrame:IsShown() and not (InCombatLockdown and InCombatLockdown())
end
local function suiteBusy() return EasyVendorSuite and EasyVendorSuite.active end
local function finished(ok, message)
    local total, cb = runTotal or 0, completion
    serial=serial+1
    if pending and not ok then visitUncertain=true end
    queue,pending,completion=nil,nil,nil
    if total>0 or not ok then ES.Print("Confirmed sales: "..coin(total)..". "..(message or "")) end
    if ES.RefreshOptions then pcall(ES.RefreshOptions,ES) end
    if cb then cb(ok,total) end
end
function ES:CancelSale()
    if queue then finished(false,"Stopped. Check bags and buyback if a sale was unconfirmed.") end
end
function ES:IsSaleRunning() return queue~=nil end
function ES:PrintPreview()
    local matches, totalMoney, totalItems=self:GetMatchingItems()
    if #matches==0 then self.Print("Preview: nothing to sell."); return end
    self.Print("Preview: "..totalItems.." item(s) for "..coin(totalMoney)..".")
end
local function same(a,b)
    return a.bag==b.bag and a.slot==b.slot and a.link==b.link and
        a.count==b.count and a.value==b.value and a.quality==b.quality
end
local function currentItem(item)
    for _,v in ipairs(ES:GetMatchingItems()) do if same(item,v) then return true end end
    return false
end
local function valid()
    local db=ES:GetDB()
    return visible() and db.provider==ES.PROVIDER_EASYSELL and
        (not autoRun or db.enabled) and not ES:IsProviderConfigurationOutOfSync()
end
local function step(token)
    if token~=serial or not queue then return end
    if not valid() or (completion and EasyVendorSuite and EasyVendorSuite:ExternalRisk()) then finished(false,"Merchant or provider changed."); return end
    local nextDelay=0.2
    if pending then
        local remaining=ES:CountExactLink(pending.item.link)
        local cash=funds()
        if remaining and cash and remaining==pending.count-pending.item.count and
            cash==pending.money+pending.item.value then
            runTotal=runTotal+pending.item.value
            ES.sessionTotal=(ES.sessionTotal or 0)+pending.item.value
            pending=nil
            table.remove(queue,1)
        else
            pending.ticks=pending.ticks+1
            if pending.ticks>=30 then finished(false,"Sale not confirmed; no retry this visit."); return end
            C_Timer.After(nextDelay,function() step(token) end); return
        end
    end
    local item=queue[1]
    if not item then finished(true,""); return end
    if not currentItem(item) then finished(false,"Bag contents or protections changed; refresh preview."); return end
    local cash,count=funds(),ES:CountExactLink(item.link)
    if not cash or not count or count<item.count then finished(false,"Bag or money data unavailable."); return end
    -- Establish the baseline before issuing exactly one sale request.
    pending={item=item,money=cash,count=count,ticks=0}
    local ok,sent=pcall(ES.UseBagItem,ES,item.bag,item.slot)
    if not ok or sent~=true then finished(false,"Sale request unconfirmed; stopped."); return end
    C_Timer.After(nextDelay,function() step(token) end)
end
function ES:SellMatchingItems(selected, callback)
    if queue or visitUncertain or not visible() or not C_Timer or type(C_Timer.After)~="function" then
        if callback then callback(false,0) end
        return false
    end
    autoRun=selected==nil
    if not valid() then if callback then callback(false,0) end; return false end
    queue=selected or self:GetMatchingItems()
    runTotal=0; completion=callback; serial=serial+1
    step(serial)
    return true
end
local function button(parent,text,x,y,w,click)
    local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate")
    b:SetSize(w,25); b:SetPoint("TOPLEFT",parent,"TOPLEFT",x,y); b:SetText(text)
    b:SetScript("OnClick",click); return b
end
local function refreshPreview()
    if not preview then return end
    local rows=preview.items or {}
    local pages=math.max(1,math.ceil(#rows/8))
    preview.page=math.max(1,math.min(pages,preview.page or 1))
    local sum,n=0,0
    for i,item in ipairs(rows) do if preview.selected[i] then sum=sum+item.value;n=n+1 end end
    preview.summary:SetText(n.." selected / "..coin(sum).."   Page "..preview.page.."/"..pages)
    for i,row in ipairs(preview.rows) do
        local index=(preview.page-1)*8+i
        local item=rows[index]
        row.index=index
        row:SetShown(item~=nil)
        row.caption:SetShown(item~=nil)
        if item then
            row:SetChecked(preview.selected[index]==true)
            row.caption:SetText(item.link.." x"..item.count.."  "..coin(item.value))
        end
    end
end
function ES:OpenSalePreview()
    if not preview then
        preview=CreateFrame("Frame","EasySellSalePreview",UIParent,BackdropTemplateMixin and "BackdropTemplate" or nil)
        preview:SetSize(455,340);preview:SetPoint("CENTER");preview:SetFrameStrata("DIALOG");preview:EnableMouse(true)
        local bg=preview:CreateTexture(nil,"BACKGROUND");bg:SetAllPoints();bg:SetColorTexture(0.06,0.07,0.08,0.98)
        local title=preview:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
        title:SetPoint("TOPLEFT",preview,"TOPLEFT",12,-12);title:SetText("EasySell - sale preview")
        preview.summary=preview:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        preview.summary:SetPoint("TOPLEFT",preview,"TOPLEFT",12,-39)
        preview.rows={}
        for i=1,8 do
            local row=CreateFrame("CheckButton",nil,preview,"UICheckButtonTemplate")
            row:SetSize(24,24);row:SetPoint("TOPLEFT",preview,"TOPLEFT",12,-59-(i-1)*26)
            row.caption=preview:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
            row.caption:SetPoint("LEFT",row,"RIGHT",3,0);row.caption:SetWidth(390);row.caption:SetJustifyH("LEFT")
            row:SetScript("OnClick",function(self) preview.selected[self.index]=self:GetChecked() and true or nil;refreshPreview() end)
            preview.rows[i]=row
        end
        button(preview,"Previous",12,-273,85,function() preview.page=preview.page-1;refreshPreview() end)
        button(preview,"Next",101,-273,85,function() preview.page=preview.page+1;refreshPreview() end)
        button(preview,"None",190,-273,75,function() preview.selected={};refreshPreview() end)
        button(preview,"Select all",269,-273,85,function() for i in ipairs(preview.items) do preview.selected[i]=true end;refreshPreview() end)
        button(preview,"Close",359,-273,85,function() preview:Hide() end)
        button(preview,"Refresh",12,-305,85,function() ES:OpenSalePreview() end)
        button(preview,"Sell selected",101,-305,135,function()
            if suiteBusy() then ES.Print("Wait for the coordinated vendor visit to finish."); return end
            if not visible() then ES.Print("Open a vendor first."); return end
            local selected={}
            for i,item in ipairs(preview.items) do if preview.selected[i] then selected[#selected+1]=item end end
            if #selected==0 then return end
            for _,item in ipairs(selected) do if not currentItem(item) then ES.Print("Preview changed; refresh and review again.");return end end
            if ES:SellMatchingItems(selected) then preview:Hide() end
        end)
        button(preview,"Stop",240,-305,85,function() ES:CancelSale() end)
        ES.previewPanel=preview
    end
    preview.items=self:GetMatchingItems();preview.selected={};preview.page=1
    -- Explicit manual selection. No stack gets sold from preview by default.
    refreshPreview();preview:Show()
end
local frame=CreateFrame("Frame")
frame:RegisterEvent("MERCHANT_SHOW");frame:RegisterEvent("MERCHANT_CLOSED");frame:RegisterEvent("PLAYER_REGEN_DISABLED")
frame:SetScript("OnEvent",function(_,event)
    if event=="MERCHANT_CLOSED" then ES:CancelSale(); visitUncertain=nil;return end
    if event=="PLAYER_REGEN_DISABLED" then ES:CancelSale();return end
    if EasyVendorSuite and EasyVendorSuite:Enabled() then return end
    if ES.MaybePromptForProviderSelection and ES:MaybePromptForProviderSelection() then return end
    local db=ES:GetDB()
    if db.enabled and db.provider==ES.PROVIDER_EASYSELL then ES:SellMatchingItems() end
end)
