for i=1,#arg do assert(loadfile(arg[i]),arg[i]) end; print('PASS: '..#arg..' Lua files compile')
