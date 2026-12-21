-- Run from repository root: lua tests/test_pre_render_metadata.lua
local f=assert(io.open('Batch Render/POLY Smart Batch Render IMGUI sruthin - Auto Cover Art.lua','rb'))
local source=f:read('*a');f:close()
local a=assert(source:find('local function get_render_metadata',1,true))
local b=assert(source:find('local function snapshot_cover_metadata',a,true))
local values={['IXML:USER:Microphone']='$marker(Microphone)[;]', ['IXML:USER:RecType']='original'}
local env=setmetatable({Q={},r={}}, {__index=_G})
env.r.GetSetProjectInfo_String=function(project,key,text,write)
 assert(key=='RENDER_METADATA')
 if write then local field,value=text:match('^([^|]+)|(.*)$'); assert(field);values[field]=value;return true,value end
 return true,values[text] or ''
end
assert(load(source:sub(a,b-1),'pre-render metadata','t',env))()
local snapshot=env.Q.snapshot_pre_render_metadata()
local function verify(meta)
 assert(env.Q.apply_pre_render_metadata(meta))
 for key,field in pairs(env.Q.PRE_RENDER_METADATA_FIELDS) do assert(values[key]==(meta[field] or '')) end
end
verify({miclist='MKH8060,CMIT5U',rectype='ENG,EXH',ixml_layout='ENG,EXH',channel_layout='ENG/EXH'})
verify({miclist='DPA4061',rectype='OMNI',ixml_layout='C',channel_layout='C'})
verify({ixml_layout='M',channel_layout='M'}) -- no values leak from previous item
local ok=pcall(function() verify({miclist='cancelled item'});error('cancel/error fixture') end)
assert(not ok)
env.Q.restore_pre_render_metadata(snapshot)
for key,value in pairs(snapshot)do assert(values[key]==value)end
local start=assert(source:find('        local metadata_ok, metadata_err = Q.apply_pre_render_metadata(child_meta)',1,true))
local render=assert(source:find('        r.Main_OnCommand(RENDER_ACTION_ID, 0)',start,true))
assert(start<render)
assert(source:find('Q.restore_pre_render_metadata(pre_render_metadata_snap)',render,true))
print('PASS: per-item pre-render fields, empty values, original metadata restored after simulated cancellation/error, render-call ordering')
