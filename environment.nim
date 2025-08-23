import std/tables

import error
import token
import types

type
    Environment* = Table[string, BaseType]

proc newEnvironment*(): Environment = Environment(initTable[string, BaseType]())

proc define*(env: var Environment, name: Token, value: BaseType) =
    env[name.lexeme] = value

proc assign*(env: var Environment, name: Token, value: BaseType ) =
    if not env.hasKey(name.lexeme): raiseRuntimeError(name, "Undefined variable '" & name.lexeme & "'.") 

    env[name.lexeme] = value

proc get*(env: Environment, name: Token): BaseType = 
    try: return env[name.lexeme]
    except KeyError: raiseRuntimeError(name, "Undefined variable '" & name.lexeme & "'.") 
