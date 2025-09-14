import std/tables

import error
import token
import types

type 
    Environment* = ref object 
        values*: Table[string, BaseType]
        enclosing*: Environment

proc newEnvironment*(): Environment = Environment(values: initTable[string, BaseType]())

proc newEnvironment*(enclosing: Environment): Environment = 
    Environment(values: initTable[string, BaseType](), enclosing: enclosing)

proc `$`*(env: Environment): string = 
    let str = $env.values
    if env.enclosing != nil:
        return $env.enclosing & "\n\t" & str

    return str

proc define*(env: var Environment, name: string, value: BaseType) =
    env.values[name] = value

proc define*(env: var Environment, name: Token, value: BaseType) =
    env.define(name.lexeme, value)

proc assign*(env: var Environment, name: Token, value: BaseType) =
    if env.values.hasKey(name.lexeme):     
        env.values[name.lexeme] = value
        return

    if env.enclosing != nil: 
        env.enclosing.assign(name, value) 
        return

    raiseRuntimeError(name, "Cannot assign to undefined variable '" & name.lexeme & "'.") 

proc ancestor(env: Environment, distance: int): Environment =
    var anc = env

    for i in 0..<distance:
        anc = anc.enclosing

    return anc

proc assignAt*(env: var Environment, distance: int,  name: Token, value: BaseType) = env.ancestor(distance).values[name.lexeme] = value

proc get*(env: Environment, name: Token): BaseType = 
    if env.values.hasKey(name.lexeme):
        return env.values[name.lexeme]

    if env.enclosing != nil: return env.enclosing.get(name) 
    raiseRuntimeError(name, "Undefined variable '" & name.lexeme & "'.") 

proc getAt*(env: Environment, distance: int, name: string): BaseType = 
    env.ancestor(distance).values[name]

proc getAt*(env: Environment, distance: int, name: Token): BaseType = 
    env.getAt(distance, name.lexeme)


when isMainModule:
    var e1 = newEnvironment()
    e1.define(Token(lexeme: "a"), newNumericType(5))
    var e2 = newEnvironment(e1)
    e2.define(Token(lexeme: "b"), newNumericType(10))

    var previousEnv = e1
    e1 = e2

    echo e1.get(Token(lexeme: "b"))
    e1 = previousEnv
    echo e1.get(Token(lexeme: "a"))

