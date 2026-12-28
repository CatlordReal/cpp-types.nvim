local m=require('cpp_types')
local root=vim.fn.tempname(); vim.fn.mkdir(root,'p'); assert(vim.system({'git','init','-q',root}):wait().code==0)
local function put(name,s) local f=assert(io.open(root..'/'..name,'w')); f:write(s); f:close() end
local function get(name) local f=assert(io.open(root..'/'..name)); local s=f:read('*a'); f:close(); return s end
put('Types.h','#ifndef TYPES_H\n#define TYPES_H\nstruct Old {int n;};\n#endif\n')
put('a.cpp','struct Point { int x; int y; };\nstruct Bad { int n; };\nint a(Point p) {return p.x;}\n')
put('b.cpp','struct Point{int x;int y;};\nstruct Bad {float n;};\nint b(Point p) {return p.y;}\n')
local p=m.plan(root,{}); assert(p.count==3 and #p.names==1 and p.names[1]=='Point',vim.inspect(p)); assert(#p.skipped==1 and p.skipped[1]:find('Bad')); assert(p.after[root..'/Types.h']:find('struct Old',1,true)); assert(p.after[root..'/Types.h']:find('struct Point',1,true)<p.after[root..'/Types.h']:find('#endif',1,true))
assert(m.apply(p)); assert(get('a.cpp'):find('#include "Types.h"',1,true)); assert(m.plan(root,{}).count==0)
assert(vim.system({'g++','-fsyntax-only',root..'/a.cpp',root..'/b.cpp'}):wait().code==0)
put('c.cpp','#include <vector>\nusing namespace std;\nstruct Route { vector<Point> pts; };\n')
local q=m.plan(root,{'Route'}); assert(q.after[root..'/Types.h']:find('std::vector<Point>',1,true)); assert(q.after[root..'/Types.h']:find('#include <vector>',1,true));
put('c.cpp',get('c.cpp')..'// updated\n'); assert(not pcall(m.apply,q)); q=m.plan(root,{'Route'}); assert(m.apply(q)); assert(vim.system({'g++','-fsyntax-only',root..'/a.cpp',root..'/b.cpp',root..'/c.cpp'}):wait().code==0)
assert(not pcall(m.plan,root,{'Bad'})); vim.fn.delete(root,'rf'); print('FIXTURES PASS')
