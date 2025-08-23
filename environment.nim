import std/tables

import token
import types

type
    Environment* = Table[string, BaseType]

proc newEnvironment*(): Environment = Environment(initTable[string, BaseType]())

proc define*(env: var Environment, name: Token, value: BaseType) =
    env[name.lexeme] = value

proc get*(env: Environment, name: Token): BaseType = env[name.lexeme]
