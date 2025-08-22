import token
import strutils
import error

type

    Expr* = ref object of RootObj

    Unary* = ref object of Expr
        operator*: Token
        operand*: Expr

    Binary* = ref object of Expr
        left*: Expr
        binOperator*: Token
        right*: Expr

    Grouping* = ref object of Expr
        expression*: Expr

    Literal* = ref object of Expr

    BoolLiteral* = ref object of Literal 
        boolValue*: bool
    
    NumLiteral* = ref object of Literal
        floatValue*: float

    StringLiteral* = ref object of Literal
        stringValue*: string

    Variable* = ref object of Expr
        name: Token

    BaseType* = ref object of RootObj

    NilType* = ref object of BaseType

    NumericType* = ref object of BaseType
        value: float

    StringType* = ref object of BaseType
        value: string

    BoolType* = ref object of BaseType
        value: bool

    RuntimeError* = object of CatchableError

    MethodNotImplementedError = object of CatchableError


proc newVariable*(name: Token): Variable = Variable(name: name)

proc raiseRuntimeError(token: Token, message: string) =
    err(token, message)
    raise newException(RuntimeError, message)

proc raiseMethoNotImplementedError(message: string) =
    raise newException(MethodNotImplementedError, message)

method `$`*(e: Expr): string {.base.} = 
    raiseMethoNotImplementedError("Unsupported expression type for `$`")

method `$`*(e: Binary): string =  
    return "(\n\tleft:\n\t" & $e.left & ",\n\tbinOperator:\n\t" & $e.binOperator & ",\n\tright:\n\t" & $e.right & ")"

method `$`*(e: Unary): string =
    return "(\n\toperator:\n\t" & $e.operator & ",\n\toperand:\n\t" & $e.operand & ")"

method `$`*(e: Grouping): string =
    return "(\n\texpression:\n\t" & $e.expression & ")"

method `$`*(e: BoolLiteral): string =
    return "(boolValue: " & $e.boolValue  & ")"

method `$`*(e: NumLiteral): string =
    return "(floatValue: " & $e.floatValue & ")"

method `$`*(e: StringLiteral): string =
    return "(stringValue: " & $e.stringValue  & ")"


method `$`*(b: BaseType): string {.base.} =
    raiseMethoNotImplementedError("Unsupported type for `$`")

method `$`*(b: NumericType): string = 
    if ($b.value).endsWith(".0"):
        return $int(b.value)
    return $b.value

method `$`*(b: StringType): string = b.value

method `$`*(b: BoolType): string = $b.value

method negate(b: BaseType): BaseType {.base.} = 
    raiseMethoNotImplementedError("Unsupported type for `-`")

method negate(b: NumericType): BaseType = NumericType(value: -b.value)   

method notTruthy(b: BaseType): BoolType {.base.} = 
    return BoolType(value: true)

method notTruthy(b: NilType): BoolType = 
    return BoolType(value: false)

method notTruthy(b: BoolType): BoolType = 
    return BoolType(value: not b.value)

proc subtract(l, r: BaseType): BaseType  = 
    if l of NumericType and r of NumericType:
        return NumericType(value: NumericType(l).value - NumericType(r).value)
    else:
        raiseMethoNotImplementedError("Operands must be numbers")

proc checkDivideByZero(r: NumericType) =
    if r.value == 0: raise newException(RuntimeError, "Cannot divide by 0")
    
proc divide(l, r: BaseType): BaseType  = 
    if l of NumericType and r of NumericType:
        checkDivideByZero(NumericType(r))
        return NumericType(value: NumericType(l).value / NumericType(r).value)
    else:
        raiseMethoNotImplementedError("Operands must be numbers")

proc multiply(l, r: BaseType): BaseType  = 
    if l of NumericType and r of NumericType:
        return NumericType(value: NumericType(l).value * NumericType(r).value)
    else:
        raiseMethoNotImplementedError("Operands must be numbers")

proc add(l, r: BaseType): BaseType  = 
    if l of NumericType and r of NumericType:
        return NumericType(value: NumericType(l).value + NumericType(r).value)
    else:
        return StringType(value: $l & $r)

proc greater(l, r: BaseType): BoolType =
    if l of NumericType and r of NumericType:
        return BoolType(value: NumericType(l).value > NumericType(r).value)
    else:
        raiseMethoNotImplementedError("Both operands must be numbers")

proc greaterOrEqual(l, r: BaseType): BoolType =
    if l of NumericType and r of NumericType:
        return BoolType(value: NumericType(l).value >= NumericType(r).value)
    else:
        raiseMethoNotImplementedError("Both operands must be numbers")

proc equal(l, r: BaseType): BoolType = 
    if l of NumericType and r of NumericType:
        return BoolType(value: NumericType(l).value == NumericType(r).value)
    elif l of StringType and r of StringType:
        return BoolType(value: StringType(l).value == StringType(r).value)
    elif l of BoolType and r of BoolType:
        return BoolType(value: BoolType(l).value == BoolType(r).value)
    else:
        return BoolType(value: false) # different types are never equal 
    
    
method evaluate*(e: Expr): BaseType {.base.} =  
    raiseMethoNotImplementedError("Unsupported expression type for evaluate")

method evaluate*(e: BoolLiteral): BaseType = BoolType(value: e.boolValue)

method evaluate*(e: NumLiteral): BaseType = NumericType(value: e.floatValue)

method evaluate*(e: StringLiteral): BaseType = StringType(value: e.stringValue)

method evaluate*(e: Grouping): BaseType = evaluate(e.expression)

method evaluate*(e: Binary): BaseType =  
    let
        left = evaluate(e.left)
        right = evaluate(e.right)

    try:
        case e.binOperator.tokenType:
        of GREATER:
            return greater(left, right)
        of GREATER_EQUAL:
            return greaterOrEqual(left, right)
        of LESS:
            return greater(right, right)
        of LESS_EQUAL:
            return greaterOrEqual(right, left)
        of EQUAL_EQUAL:
            return equal(left, right)
        of BANG_EQUAL:
            return notTruthy(equal(left, right))
        of MINUS:
            return subtract(left, right)
        of SLASH:
            return divide(left, right)
        of STAR:
            return multiply(left, right)
        of PLUS:
            return add(left, right)
        else:
            return nil
    except CatchableError: 
        raiseRuntimeError(e.binOperator, getCurrentExceptionMsg())

method evaluate*(e: Unary): BaseType =
    let operand = evaluate(e.operand)
    case e.operator.tokenType:
    of MINUS:
        return negate(operand) 
    of BANG:
        return notTruthy(operand) 
    else:
        return nil

