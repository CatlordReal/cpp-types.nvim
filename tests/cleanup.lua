local m=require('cpp_types')
local root=vim.fn.tempname(); vim.fn.mkdir(root,'p'); assert(vim.system({'git','init','-q',root}):wait().code==0)
local function put(name,lines) vim.fn.writefile(lines,root..'/'..name) end
local function get(name) return table.concat(vim.fn.readfile(root..'/'..name),'\n') end
put('Types.h',{'#pragma once','struct Point {int x;};'})
put('FloorPlan.h',{'#pragma once','#include "Types.h"'})
put('CoveragePlanner.h',{'#pragma once','struct Planner {};'})
put('Required.h',{'#pragma once','inline int calculate(){return 3;}'})
put('Macro.h',{'#pragma once','#define OTHER_MACRO 1','struct Other {};'})
put('.clangd',{'Diagnostics:','  UnusedIncludes: Strict','  MissingIncludes: Strict'})
put('compile_flags.txt',{'-std=c++20'})
put('main.cpp',{'#include "FloorPlan.h"','#include "CoveragePlanner.h"','#include "Types.h"','#include "Required.h"','#include "Macro.h"','int main(){Point p{2};return p.x+calculate();}'})
assert(vim.system({'g++','-fsyntax-only',root..'/main.cpp'}):wait().code==0)
local config={cmd={'clangd'},root_dir=root}
local plan=m.cleanup_plan(root,root..'/main.cpp',config)
assert(plan.count==1,vim.inspect(plan.skipped)); local after=plan.after[root..'/main.cpp']
assert(not after:find('CoveragePlanner.h',1,true),after); assert(not after:find('FloorPlan.h',1,true),after)
assert(after:find('Required.h',1,true)); assert(after:find('Types.h',1,true)); assert(after:find('Macro.h',1,true)); assert(after:find('Point p',1,true))
-- Entry point: a real attached clangd client, not a mocked diagnostic.
vim.cmd.edit(root..'/main.cpp'); vim.bo.filetype='cpp'; m.setup()
local id=vim.lsp.start({name='clangd',cmd={'clangd','--background-index=false','-j=1'},root_dir=root})
assert(id); assert(vim.wait(3000,function() local c=vim.lsp.get_client_by_id(id); return c and c.initialized end,20))
vim.cmd('CppTypesCleanIncludes')
local b=vim.api.nvim_get_current_buf(); assert(vim.bo[b].filetype=='diff'); assert(get('main.cpp'):find('CoveragePlanner.h',1,true))
local rows=table.concat(vim.api.nvim_buf_get_lines(b,0,-1,false),'\n')
assert(rows:find('clangd unused-includes: CoveragePlanner.h',1,true)); assert(rows:find('clangd unused-includes: FloorPlan.h',1,true))
vim.ui.select=function(items,opts,cb) cb(items[1]) end
for _,map in ipairs(vim.api.nvim_buf_get_keymap(b,'n')) do if map.lhs=='a' then map.callback() end end
assert(not get('main.cpp'):find('CoveragePlanner.h',1,true))
local client=vim.lsp.get_client_by_id(id); if client then client:stop(true) end
assert(vim.system({'g++','-fsyntax-only',root..'/main.cpp'}):wait().code==0)
put('conditional.cpp',{'#include "CoveragePlanner.h"','#ifdef OTHER','Planner p;','#endif','int main(){return 0;}'})
assert(not pcall(m.cleanup_plan,root,root..'/conditional.cpp',config))
put('broken.cpp',{'#include "CoveragePlanner.h"','int f(){return undefined;}'})
assert(not pcall(m.cleanup_plan,root,root..'/broken.cpp',config))
vim.fn.delete(root,'rf'); print('Fresh clangd include cleanup and compile guard PASS')
