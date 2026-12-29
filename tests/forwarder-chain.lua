local m=require('cpp_types')
local root=vim.fn.tempname(); vim.fn.mkdir(root,'p'); assert(vim.system({'git','init','-q',root}):wait().code==0)
local function put(name,lines) vim.fn.writefile(lines,root..'/'..name) end
put('Color.h',{'#pragma once','struct Color { int red, green, blue; };'})
put('Palette.h',{'#pragma once','#include "Color.h"','struct Palette { Color background, foreground; };'})
put('main.cpp',{'#include "Color.h"','#include "Palette.h"','int main(){Color c{}; Palette p{c,c}; return p.foreground.red;}'})
local p=m.plan(root,{'Color','Palette'})
for _,name in ipairs({'Color.h','Palette.h','main.cpp'}) do
  local s=p.after[root..'/'..name]
  local _,count=s:gsub('#include "Types.h"',''); assert(count==1,s)
  assert(not s:find('#include "Color.h"',1,true)); assert(not s:find('#include "Palette.h"',1,true))
end
m.apply(p); assert(vim.system({'g++','-fsyntax-only',root..'/main.cpp'}):wait().code==0)
vim.fn.delete(root,'rf'); print('Forwarder chain removes duplicate Types.h includes PASS')
