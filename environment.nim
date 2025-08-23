import std/tables

import error
import token
import types

type
    Environment* = ref object 
        values: Table[string, BaseType]
        enclosing: Environment

proc newEnvironment*(): Environment = Environment(values: initTable[string, BaseType]())

proc define*(env: var Environment, name: Token, value: BaseType) =
    env.values[name.lexeme] = value

proc assign*(env: var Environment, name: Token, value: BaseType ) =
    if not env.values.hasKey(name.lexeme): raiseRuntimeError(name, "Undefined variable '" & name.lexeme & "'.") 

    if env.enclosing != nil: 
        env.enclosing.assign(name, value) 
        return

    env.values[name.lexeme] = value

proc get*(env: Environment, name: Token): BaseType = 
    try: return env.values[name.lexeme]
    except KeyError: raiseRuntimeError(name, "Undefined variable '" & name.lexeme & "'.") 

    if env.enclosing != nil: return env.enclosing.get(name) 
