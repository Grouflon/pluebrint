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
- proper global var removal
- know when text field is edited and handle various things like selection & copy paste
- proper log routing
- undo/redo
- node filter
- several tabs
- project file
- alt clicking on spline remove it
- pin move move all connections at once

## GRAPH
- several graphs per script ? (functions, events, macros ?)
- Event/Statement/Expression split ?
- Statement return values ? (push into a variable named after pin_id?)

## COMPILER/VM
- global variables
- while / do while
- for
- functions
- variables
- coroutines
- jump to execution nodes already emitted instead of generating new bytecode and producing stack overflow (ex: While body plugged to While entry)

# What I need for variable node definitions
- stable identifier, even when the name change, or it should be easy to migrate automatically
- variable order can an will change too, so we cant use index id
- that means we have to generate uid at variable creation, that sucks a bit

- split display and identifier name in NodeDefinition

let's imagine NodeDefinition stays the same. When I rename the variable I have to
generate new definitions based on new name
replace old definitions in existing nodes
update pins
remove old definitions