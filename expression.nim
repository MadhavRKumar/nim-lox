import error
import token
import types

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

    RuntimeError* = object of CatchableError


proc newVariable*(name: Token): Variable = Variable(name: name)

proc raiseRuntimeError(token: Token, message: string) =
    err(token, message)
    raise newException(RuntimeError, message)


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

method evaluate*(e: Expr): BaseType {.base.} =  
    raiseMethoNotImplementedError("Unsupported expression type for evaluate")

method evaluate*(e: Variable): BaseType = newBoolType(true)

method evaluate*(e: BoolLiteral): BaseType = newBoolType(e.boolValue)

method evaluate*(e: NumLiteral): BaseType = newNumericType(e.floatValue)

method evaluate*(e: StringLiteral): BaseType = newStringType(e.stringValue)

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

