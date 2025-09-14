import error
import token

import std/hashes

type
    Expr* = ref object of RootObj

    This* = ref object of Expr
        keyword*: Token

    Super* = ref object of Expr
        keyword*: Token
        methodName*: Token
    
    Set* = ref object of Expr
        obj*: Expr
        name*: Token
        value*: Expr

    Get* = ref object of Expr
        obj*: Expr
        name*: Token

    Unary* = ref object of Expr
        operator*: Token
        operand*: Expr

    Call* = ref object of Expr
        callee*: Expr
        paren*: Token
        arguments*: seq[Expr]

    Assign* = ref object of Expr
        name*: Token
        value*: Expr

    Variable* = ref object of Expr
        name*: Token

    Logical* = ref object of Expr
        left*: Expr
        logicOperator*: Token
        right*: Expr

    Binary* = ref object of Expr
        left*: Expr
        binOperator*: Token
        right*: Expr

    Grouping* = ref object of Expr
        expression*: Expr

    Literal* = ref object of Expr

    NilLiteral* = ref object of Literal 

    BoolLiteral* = ref object of Literal 
        boolValue*: bool
    
    NumLiteral* = ref object of Literal
        floatValue*: float

    StringLiteral* = ref object of Literal
        stringValue*: string


proc newSuper*(keyword: Token, methodName: Token): Super = 
    Super(keyword: keyword, methodName: methodName)

proc newThis*(keyword: Token): This = This(keyword: keyword)

proc newSet*(obj: Expr, name: Token, value: Expr): Set =
    Set(obj: obj, name: name, value: value)

proc newGet*(obj: Expr, name: Token): Get =
    Get(obj: obj, name: name)

proc newCall*( callee: Expr, paren: Token, arguments: seq[Expr]): Call = 
    Call(callee: callee, paren: paren, arguments: arguments)

proc newAssign*(name: Token, value: Expr): Assign = Assign(name: name, value: value)

proc newVariable*(name: Token): Variable = Variable(name: name)

proc newLogical*(left: Expr, logicOperator: Token, right: Expr): Logical =
    Logical(left: left, logicOperator: logicOperator, right: right)

proc newBinary*(left: Expr, binOperator: Token, right: Expr): Binary =
    Binary(left: left, binOperator: binOperator, right: right)

proc newBoolLiteral*(value: bool): BoolLiteral = BoolLiteral(boolValue: value)

method `$`*(e: Expr): string {.base.} = 
    raiseMethoNotImplementedError("Unsupported expression type for `$`")

method `$`*(s: Super): string = 
    return $t.keyword & $t.methodName

method `$`*(t: This): string = 
    return $t.keyword

method `$`*(v: Variable): string = 
    return $v.name
    
method `$`*(a: Assign): string = 
    return $a.value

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

proc hash*(e: Expr): Hash = !$($e).hash
