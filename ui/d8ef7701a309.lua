return (function(...)
return function(C,failure)
local queue,head,tail={},1,0
local worker
local function invoke(fn,args)
local get=getthreadidentity or getidentity or get_thread_identity
local set=setthreadidentity or setidentity or set_thread_identity
local old
if type(get)=="function"then local ok,value=pcall(get);if ok and type(value)=="number"then old=value end end
if type(set)=="function"then pcall(set,8)end
local result=table.pack(pcall(fn,table.unpack(args,1,args.n)))
if old~=nil and type(set)=="function"then pcall(set,old)end
if not result[1]then failure("UI",result[2])
elseif type(C.LastError)=="string"and C.LastError:sub(1,3)=="UI:"then C.LastError=nil end
return result
end
C.UIWorker=task.spawn(function()
worker=coroutine.running()
while C.Alive do
if head<=tail then
local request=queue[head];queue[head]=nil;head=head+1
if not request.Cancelled then
request.Started=true;request.Result=invoke(request.Fn,request.Args)
end
else queue={};head,tail=1,0;task.wait(.03)end
end
for _,request in pairs(queue)do request.Result={n=2,false,"Dashboard closed"}end
end)
function C.UI(fn,...)
if not C.Alive then return false,"Dashboard closed"end
if coroutine.running()==worker then
local result=invoke(fn,table.pack(...));return table.unpack(result,1,result.n)
end
if tail-head>=63 then failure("UI","Dashboard queue busy");return false,"Dashboard queue busy"end
local request={Fn=fn,Args=table.pack(...),At=os.clock()};tail=tail+1;queue[tail]=request
repeat
if request.Result then return table.unpack(request.Result,1,request.Result.n)end
if not C.Alive then request.Cancelled=true;return false,"Dashboard closed"end
if not request.Started and os.clock()-request.At>8 then
request.Cancelled=true;failure("UI","Dashboard worker unavailable");return false,"Dashboard worker unavailable"
end
task.wait(.01)
until false
end
return C.UI
end
end)()