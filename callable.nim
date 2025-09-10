import std/tables

import environment
import error
import statement
import token
import types

type
    CallableType* = ref object of BaseType
        declaration* = Stmt(stmtType: StmtType.FUNCTION)

    ClockFunctionType* = ref object of CallableType

    FunctionType* = ref object of CallableType
        closure*: Environment 
        isInitializer* = false

    ClassType* = ref object of CallableType
        name*: string
        methods*: Table[string, FunctionType]

    ClassInstanceType* = ref object of CallableType
        class*: ClassType
        fields: Table[string, BaseType]

method `$`*(b: ClassInstanceType): string = $b.class.name & " instance"

method `$`*(b: ClassType): string = $b.name

method `$`*(b: FunctionType): string = "function"

proc newFunctionType*(declaration: Stmt, closure: Environment, isInitializer = false): FunctionType = 
    if declaration.stmtType == StmtType.FUNCTION:
        return FunctionType(declaration: declaration, closure: closure, isInitializer: isInitializer)
    else:
        raise newException(CatchableError, "not a function")

proc newClockFunctionType*(): ClockFunctionType = ClockFunctionType()

proc newClassType*(name: string, methods: Table[string, FunctionType]): ClassType = 
    ClassType(name: name, methods: methods) 

proc newClassInstanceType*(class: ClassType): ClassInstanceType = ClassInstanceType(class: class) 


proc toCallableType*(function: BaseType): CallableType =
    if function of FunctionType:
        return FunctionType(function)
    elif function of ClockFunctionType:
        return ClockFunctionType(function)
    elif function of ClassType:
        return ClassType(function)
    else:
        raiseMethoNotImplementedError("Not callable")

proc isInstance*(t: BaseType): bool = return t of ClassInstanceType

proc findMethod*(class: ClassType, name: string): FunctionType =
    if class.methods.hasKey(name):
        return class.methods[name]

    return nil

proc arity*(function: CallableType): int = 
    if function of FunctionType:
        return function.declaration.params.len
    elif function of ClockFunctionType:
        return 0
    elif function of ClassType:
        let initializer = ClassType(function).findMethod("init")
        if initializer == nil: return 0
        return initializer.arity()

proc bindMethod*(function: FunctionType, instance: ClassInstanceType): FunctionType =
   var env = newEnvironment(function.closure)
   env.define("this", instance)
   return newFunctionType(function.declaration, env, function.isInitializer)

proc get*(instance: ClassInstanceType, name: Token): BaseType =
    if instance.fields.hasKey(name.lexeme):
        return instance.fields[name.lexeme]

    let m = instance.class.findMethod(name.lexeme)
    if m != nil: return m.bindMethod(instance)

    raiseRuntimeError(name, "Undefined property '" & name.lexeme & "'")

proc set*(instance: ClassInstanceType, name: Token, value: BaseType) =
    instance.fields[name.lexeme] = value

