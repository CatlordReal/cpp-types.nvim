local root=vim.fn.tempname(); vim.fn.mkdir(root,'p'); assert(vim.system({'git','init','-q',root}):wait().code==0)
for _,name in ipairs({'a.cpp','b.cpp'}) do vim.fn.writefile({'struct P {int x;};','int '..name:sub(1,1)..'(P p) {return p.x;}'},root..'/'..name) end
vim.cmd.edit(root..'/a.cpp'); require('cpp_types').setup(); assert(vim.fn.exists(':CppTypes')==2); assert(vim.fn.exists(':CppTypeMove')==2)
vim.cmd('CppTypes'); local b=vim.api.nvim_get_current_buf(); assert(vim.bo[b].filetype=='diff'); assert(vim.fn.filereadable(root..'/Types.h')==0)
vim.ui.select=function(items,opts,cb) cb(items[1]) end
for _,map in ipairs(vim.api.nvim_buf_get_keymap(b,'n')) do if map.lhs=='a' then assert(map.callback); map.callback(); break end end
assert(vim.fn.filereadable(root..'/Types.h')==1); assert(vim.system({'g++','-fsyntax-only',root..'/a.cpp',root..'/b.cpp'}):wait().code==0); vim.fn.delete(root,'rf'); print('USER COMMAND / PREVIEW / CONFIRM PASS')
