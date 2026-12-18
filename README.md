# pluebrint
an embeddable visual scripting language

## References
- https://www.lua.org/doc/jucs05.pdf
- https://thesephist.com/posts/lua/#register-machine
- https://github.com/lua/lua 
- http://lua-users.org/wiki/BuildingLuaInWindowsForNewbies
- https://the-ravi-programming-language.readthedocs.io/en/latest/lua_bytecode_reference.html

## Names
- Nodal
- Nodle
- Noodle

# TODO
https://craftinginterpreters.com/jumping-back-and-forth.html
## EDITOR
- node filter, context sensitive list, categories
- know when text field is edited and handle various things like selection & copy paste
- proper log routing
- undo/redo
- several tabs
- project file
- alt clicking on spline remove it
- pin move move all connections at once
- memorize most used nodes and push them on top of the filtered list

## GRAPH
- several graphs per script ? (functions, events, macros ?)
- Event/Statement/Expression split ?
- Statement return values ? (push into a variable named after pin_id?)

## COMPILER/VM
- for
- functions
- coroutines
- jump to execution nodes already emitted instead of generating new bytecode and producing stack overflow (ex: While body plugged to While entry)
