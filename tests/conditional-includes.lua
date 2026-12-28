local m=require('cpp_types')
local root=vim.fn.tempname(); vim.fn.mkdir(root,'p'); assert(vim.system({'git','init','-q',root}):wait().code==0)
local function put(name,s) vim.fn.writefile(vim.split(s,'\n',{plain=true}),root..'/'..name) end
put('Types.h','#pragma once\n#ifdef FEATURE\n#include <vector>\n#endif')
put('a.cpp','#ifdef FEATURE\n#include "Types.h"\n#endif\n#include <vector>\nstruct Point { int x; };\nusing namespace std;\nstruct Route { vector<Point> points; };\nint f(Route r){return r.points[0].x;}')
local cmd={'g++','-fsyntax-only',root..'/a.cpp'}; assert(vim.system(cmd):wait().code==0)
local p=m.plan(root,{'Point','Route'});assert(p.after[root..'/a.cpp']:find('#include "Types.h"',1,true)==1);assert(p.after[root..'/Types.h']:find('#include <vector>',1,true)<p.after[root..'/Types.h']:find('#ifdef FEATURE',1,true));m.apply(p)
assert(vim.system(cmd):wait().code==0); table.insert(cmd,2,'-DFEATURE');assert(vim.system(cmd):wait().code==0);vim.fn.delete(root,'rf');print('conditional includes with feature on/off PASS')
