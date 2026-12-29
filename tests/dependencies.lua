local m=require('cpp_types')
local root=vim.fn.tempname(); vim.fn.mkdir(root,'p'); assert(vim.system({'git','init','-q',root}):wait().code==0)
local function put(name,lines) vim.fn.writefile(lines,root..'/'..name) end
local function get(name) return table.concat(vim.fn.readfile(root..'/'..name),'\n') end
put('A.hpp',{'#pragma once','// Forward compatibility header','struct Point {int x;};'})
put('B.hpp',{'#ifndef B_HPP','#define B_HPP','#include "A.hpp"','struct Route {Point p;};','#endif // B_HPP'})
put('C.hpp',{'#pragma once','#include "A.hpp"','struct Machine {int n;};','inline int other(){return 4;}'})
put('D.hpp',{'#pragma once','struct Sensor {};','#define SENSOR 1'})
put('U.hpp',{'struct Single {};'});
put('E.hpp',{'#pragma once','#include "F.hpp"','struct CycleE {};'})
put('F.hpp',{'#pragma once','#include "E.hpp"','struct CycleF {};'})
put('conditional.cpp',{'#ifdef FEATURE','#include "A.hpp"','#endif','int unrelated(){return 0;}'})
put('comment.cpp',{'#include "A.hpp" // preserve this note','int unrelated2(){return 0;}'})
put('main.cpp',{'#include "A.hpp"','#include "B.hpp"','#include "C.hpp"','#include "D.hpp"','#include "E.hpp"','#include "U.hpp"','int main(){Route r; Machine m; Sensor s; Single t; return r.p.x+m.n+other()+SENSOR;}'})
local audit=m.suggest(root); local items={}; for _,i in ipairs(audit.suggestions) do items[i.name]=i end
assert(not items.CycleE and items.Point and items.Route and items.Machine and items.Sensor)
assert(vim.deep_equal(items.Route.names,{'Point','Route'})); assert(#items.Point.links==1,vim.inspect(items.Point)); assert(#audit.cycles==1)
assert(vim.system({'g++','-fsyntax-only',root..'/main.cpp'}):wait().code==0)
vim.cmd.edit(root..'/main.cpp'); m.setup()
vim.cmd('CppTypesSuggest'); local b=vim.api.nvim_get_current_buf(); local rows=vim.api.nvim_buf_get_lines(b,0,-1,false)
local marker={Machine=true,Route=true,Sensor=true,Single=true}; local maps={}; for _,map in ipairs(vim.api.nvim_buf_get_keymap(b,'n')) do maps[map.lhs]=map.callback end
assert(maps.A and maps.N); maps.A(); assert(vim.api.nvim_buf_get_lines(b,2,3,false)[1]:match('Selected: '..#audit.suggestions..' / '..#audit.suggestions)); maps.N(); assert(vim.api.nvim_buf_get_lines(b,2,3,false)[1]:match('Selected: 0 /'))
for row,line in ipairs(rows) do
  local n=line:match('^%[ %] (%w+)')
  if marker[n] then vim.api.nvim_win_set_cursor(0,{row,0}); maps['<CR>']() end
end
maps.a(); local diff=vim.api.nvim_get_current_buf(); assert(vim.bo[diff].filetype=='diff')
assert(vim.fn.filereadable(root..'/Types.h')==0)
local d=table.concat(vim.api.nvim_buf_get_lines(diff,0,-1,false),'\n'); assert(d:find('Cleanup:',1,true))
vim.ui.select=function(items,opts,cb) cb(items[1]) end
for _,map in ipairs(vim.api.nvim_buf_get_keymap(diff,'n')) do if map.lhs=='a' then map.callback() end end
assert(get('U.hpp'):find('#pragma once',1,true)); assert(get('A.hpp'):find('#pragma once',1,true)); assert(get('A.hpp'):find('// Forward compatibility header',1,true))
assert(not get('main.cpp'):find('#include "A.hpp"',1,true)); assert(not get('main.cpp'):find('#pragma once',1,true))
assert(get('main.cpp'):find('#include "B.hpp"',1,true)); assert(get('main.cpp'):find('#include "C.hpp"',1,true)); assert(get('main.cpp'):find('#include "D.hpp"',1,true))
assert(get('C.hpp'):find('inline int other',1,true)); assert(get('D.hpp'):find('#define SENSOR',1,true))
assert(get('conditional.cpp'):find('#include "A.hpp"',1,true)); assert(get('comment.cpp'):find('#include "A.hpp" // preserve this note',1,true));
local _,count=get('main.cpp'):gsub('#include "Types.h"',''); assert(count==1);
assert(get('B.hpp'):find('#ifndef B_HPP',1,true)); assert(not get('B.hpp'):find('#pragma once',1,true))
assert(vim.system({'g++','-fsyntax-only',root..'/main.cpp'}):wait().code==0)
vim.fn.delete(root,'rf'); print('dependency suggestions, selection, guarded forwarding cleanup and compiler PASS')
