-- Run from the repository root: lua tests/test_native_ixml.lua
local file = assert(io.open('Batch Render/POLY Smart Batch Render IMGUI sruthin - Auto Cover Art.lua', 'rb'))
local source = file:read('*a'); file:close()
assert(source:find("state.post_write_ixml_layout = true", 1, true))
assert(not source:find('get_ext_bool("post_write_ixml_layout"', 1, true))
assert(not source:find('set_ext_bool("post_write_ixml_layout"', 1, true))
local function extract(first, last)
  local a = assert(source:find(first, 1, true))
  local b = assert(source:find(last, a + #first, true))
  return source:sub(a, b - 1)
end
local env = setmetatable({ Q = {} }, { __index = _G })
env.trim = function(s) return (s:gsub('^%s+', ''):gsub('%s+$', '')) end
env.path_exists = function(p) local f = io.open(p,'rb'); if f then f:close(); return true end; return false end
local code = extract('local function xml_escape', 'local function get_render_targets') ..
  extract('-- Read chunk headers only;', 'local function patch_render_targets_ixml_layout') ..
  '\nreturn patch_file_ixml_layout'
local patch = assert(load(code, 'native iXML test', 't', env))()
local function chunk(id, data) return id .. string.pack('<I4', #data) .. data .. (#data%2==1 and '\0' or '') end
local audio = string.rep('\1\2\3\4', 1024*1024)
local fmt = string.pack('<I2I2I4I4I2I2',1,5,48000,480000,10,16)
local function wave(xml, rf64)
 local chunks = chunk('fmt ',fmt) .. chunk('bext','unchanged metadata') .. chunk('JUNK','odd')
 if xml then chunks=chunks..chunk('iXML',xml) end
 chunks=chunks..(rf64 and 'data'..string.pack('<I4',0xffffffff)..audio or chunk('data',audio))..chunk('LIST','after audio')
 if rf64 then
  local size=12+36+#chunks
  return 'RF64'..string.pack('<I4',0xffffffff)..'WAVE'..chunk('ds64',string.pack('<I8I8I8I4',size-8,#audio,#audio//10,0))..chunks
 end
 return 'RIFF'..string.pack('<I4',4+#chunks)..'WAVE'..chunks
end
local path=os.tmpname()..'.wav'
local function put(data) local f=assert(io.open(path,'wb'));assert(f:write(data));f:close() end
local function read() local f=assert(io.open(path,'rb')); local s=f:read('*a');f:close();return s end
local function payloads(info)
 local f=assert(io.open(path,'rb'));local result={}
 for _,c in ipairs(info.chunks) do
  if c.id~='iXML' and c.id~='ds64' then f:seek('set',c.pos);result[c.id]=f:read(c.total) end
 end
 f:close();return result
end
for _,rf64 in ipairs({false,true}) do
 for _,oldxml in ipairs({'','<BWFXML><PROJECT>Keep me</PROJECT><USER><CUSTOM>keep</CUSTOM></USER><TRACK_LIST><TRACK><NAME>old</NAME><FUNCTION>Engine</FUNCTION></TRACK></TRACK_LIST></BWFXML>'}) do
  put(wave(oldxml~='' and oldxml or nil,rf64))
  local before=payloads(assert(env.Q.read_wave_chunks(path)))
  for repeat_write=1,2 do
   local ok, reason = patch(path,'ENG,EXH,ENG-L,ENG-R,C','ENG/EXH/ENG-L/ENG-R/C',{miclist='MKH8060,CMIT5U',rectype='ENG,EXH'})
   assert(ok, reason)
   if repeat_write == 2 then assert(reason == 'metadata already embedded during render') end
   local info=assert(env.Q.read_wave_chunks(path));local after=payloads(info)
   for id,bytes in pairs(before) do assert(after[id]==bytes,'changed chunk '..id) end
   assert(info.xml:find('<NAME>ENG%-L</NAME>'))
   assert(info.xml:find('<Microphone>MKH8060,CMIT5U</Microphone>',1,true))
   assert(info.xml:find('<RecType>ENG,EXH</RecType>',1,true))
   assert(info.xml:find('<TRACK_COUNT>5</TRACK_COUNT>',1,true))
   if oldxml~='' then
    assert(info.xml:find('<PROJECT>Keep me</PROJECT>',1,true))
    assert(info.xml:find('<CUSTOM>keep</CUSTOM>',1,true))
    assert(info.xml:find('<FUNCTION>Engine</FUNCTION>',1,true))
   end
  end
 end
end
for _,bad in ipairs({'not WAV',wave(nil,false):sub(1,-3),wave('<OTHER/>',false)}) do
 put(bad);assert(not patch(path,'ENG','ENG'));assert(read()==bad)
end
put(wave(nil,false))
local original=read()
local blocker=assert(io.open(path..'.poly-ixml.tmp','wb'));blocker:close()
assert(not patch(path,'ENG','ENG'));assert(read()==original);os.remove(path..'.poly-ixml.tmp')
-- Simulate failed replacement: the original must be restored.
local rename=os.rename
os.rename=function(a,b) if a==path..'.poly-ixml.tmp' then return nil,'simulated failure' end;return rename(a,b) end
assert(not patch(path,'ENG','ENG'));os.rename=rename;assert(read()==original)
os.remove(path)
print('PASS: RIFF/RF64 insert/replace/repeat, audio and unrelated chunks unchanged, track metadata preserved, malformed input, temp collision and rename rollback')
