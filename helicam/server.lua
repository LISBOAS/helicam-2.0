local O,E={},"flir:setOperator"
RegisterNetEvent("flir:syncOperator",function(n,on)local s=source if not n then return end
if on then if not O[n]or O[n]==s then O[n]=s TriggerClientEvent(E,-1,n,s)else TriggerClientEvent(E,s,n,O[n])end
elseif O[n]==s then O[n]=nil TriggerClientEvent(E,-1,n,nil)end end)
AddEventHandler("playerDropped",function()local s=source for n,o in pairs(O)do if o==s then O[n]=nil TriggerClientEvent(E,-1,n,nil)end end end)
