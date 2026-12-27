local ES=EasySell
EasyVendorSuite:Register("sell",{
    enabled=function() return ES:GetDB().vendorSuite==true end,
    setEnabled=function(v) ES:GetDB().vendorSuite=v end,
    external=function()
        local db=ES:GetDB()
        if db.enabled and db.provider~=ES.PROVIDER_EASYSELL then return true end
        return (ES:IsElvUIAvailable() and ES:GetElvUIAutoSell()~=false)
            or (ES:IsZygorAvailable() and ES:GetZygorAutoSell()~=false) or false
    end,
    stats=function() return ES.sessionTotal or 0 end,
    start=function(done)
        local db=ES:GetDB()
        if ES:IsSaleRunning() then done(false,0);return end
        if not db.enabled then done(true,0);return end
        if ES:MaybePromptForProviderSelection() then done(false,0);return end
        ES:SellMatchingItems(nil,done)
    end,
    cancel=function() ES:CancelSale() end,
})
