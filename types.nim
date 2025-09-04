import std/strutils
import std/tables

import error
import statement
import token

type
    Environment* = ref object 
        values*: Table[string, BaseType]
        enclosing*: Environment

    BaseType* = ref object of RootObj

    NilType* = ref object of BaseType

    NumericType* = ref object of BaseType
        value: float

    StringType* = ref object of BaseType
        value: string

    BoolType* = ref object of BaseType
        value: bool

    CallableType* = ref object of BaseType
        declaration* = Stmt(stmtType: StmtType.FUNCTION)

    ClockFunctionType* = ref object of CallableType

    FunctionType* = ref object of CallableType
        closure*: Environment 

    ClassType* = ref object of CallableType
        name*: string
        methods*: Table[string, FunctionType]

    ClassInstanceType* = ref object of CallableType
        class*: ClassType
        fields: Table[string, BaseType]


proc newNilType*(): NilType = NilType()
proc newNumericType*(value: float): NumericType = NumericType(value: value)
proc newStringType*(value: string): StringType = StringType(value: value)
proc newBoolType*(value: bool): BoolType = BoolType(value: value)

proc newFunctionType*(declaration: Stmt, closure: Environment): FunctionType = 
    if declaration.stmtType == StmtType.FUNCTION:
        return FunctionType(declaration: declaration, closure: closure)
    else:
        raise newException(CatchableError, "not a function")

proc newClockFunctionType*(): ClockFunctionType = ClockFunctionType()

proc newClassType*(name: string, methods: Table[string, FunctionType]): ClassType = 
    ClassType(name: name, methods: methods) 

proc newClassInstanceType*(class: ClassType): ClassInstanceType = ClassInstanceType(class: class) 

method `$`*(b: BaseType): string {.base.} =
    raiseMethoNotImplementedError("Unsupported type for `$`")

method `$`*(b: NilType): string = "nil"

method `$`*(b: NumericType): string = 
    if ($b.value).endsWith(".0"):
        return $int(b.value)
    return $b.value

method `$`*(b: StringType): string = b.value

method `$`*(b: BoolType): string = $b.value

method `$`*(b: ClassInstanceType): string = $b.class.name & " instance"

method `$`*(b: ClassType): string = $b.name

method `$`*(b: FunctionType): string = "function"

method negate*(b: BaseType): BaseType {.base.} = 
    raiseMethoNotImplementedError("Unsupported type for `-`")

method negate*(b: NumericType): BaseType = NumericType(value: -b.value)   

method toBoolType*(b: BaseType): BoolType {.base.} = 
    return BoolType(value: true)

method toBoolType*(b: NilType): BoolType = 
    return BoolType(value: false)

method toBoolType*(b: BoolType): BoolType = b

method notTruthy*(b: BaseType): BoolType {.base.} = 
    return BoolType(value: true)

method notTruthy*(b: NilType): BoolType = 
    return BoolType(value: true)

method notTruthy*(b: BoolType): BoolType = 
    return BoolType(value: not b.value)

method isTruthy*(b: BaseType): bool {.base} = true

method isTruthy*(b: NilType): bool = false

method isTruthy*(b: BoolType): bool = b.value

proc subtract*(l, r: BaseType): BaseType  = 
    if l of NumericType and r of NumericType:
        return NumericType(value: NumericType(l).value - NumericType(r).value)
    else:
        raiseMethoNotImplementedError("Operands must be numbers")

proc checkDivideByZero(r: NumericType) =
    if r.value == 0: raise newException(CatchableError, "Cannot divide by 0")
    
proc divide*(l, r: BaseType): BaseType  = 
    if l of NumericType and r of NumericType:
        checkDivideByZero(NumericType(r))
        return NumericType(value: NumericType(l).value / NumericType(r).value)
    else:
        raiseMethoNotImplementedError("Operands must be numbers")

proc multiply*(l, r: BaseType): BaseType  = 
    if l of NumericType and r of NumericType:
        return NumericType(value: NumericType(l).value * NumericType(r).value)
    else:
        raiseMethoNotImplementedError("Operands must be numbers")

proc add*(l, r: BaseType): BaseType  = 
    if l of NumericType and r of NumericType:
        return NumericType(value: NumericType(l).value + NumericType(r).value)
    else:
        return StringType(value: $l & $r)

proc greater*(l, r: BaseType): BoolType =
    if l of NumericType and r of NumericType:
        return BoolType(value: NumericType(l).value > NumericType(r).value)
    else:
        raiseMethoNotImplementedError("Both operands must be numbers")

proc greaterOrEqual*(l, r: BaseType): BoolType =
    if l of NumericType and r of NumericType:
        return BoolType(value: NumericType(l).value >= NumericType(r).value)
    else:
        raiseMethoNotImplementedError("Both operands must be numbers")

proc equal*(l, r: BaseType): BoolType = 
    if l of NumericType and r of NumericType:
        return BoolType(value: NumericType(l).value == NumericType(r).value)
    elif l of StringType and r of StringType:
        return BoolType(value: StringType(l).value == StringType(r).value)
    elif l of BoolType and r of BoolType:
        return BoolType(value: BoolType(l).value == BoolType(r).value)
    else:
        return BoolType(value: false) # different types are never equal 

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

proc arity*(function: CallableType): int = 
    if function of FunctionType:
        return function.declaration.params.len
    elif function of ClockFunctionType or function of ClassType:
        return 0


proc findMethod(class: ClassType, name: string): BaseType =
    if class.methods.hasKey(name):
        return class.methods[name]

    return nil

proc get*(instance: ClassInstanceType, name: Token): BaseType =
    if instance.fields.hasKey(name.lexeme):
        return instance.fields[name.lexeme]

    let m = instance.class.findMethod(name.lexeme)
    if m != nil: return m

    raiseRuntimeError(name, "Undefined property '" & name.lexeme & "'")

proc set*(instance: ClassInstanceType, name: Token, value: BaseType) =
    instance.fields[name.lexeme] = value

