import error
import environment
import expression
import statement
import token
import types

var env = newEnvironment() 

method evaluate*(e: Expr): BaseType {.base.} =  
    raiseMethoNotImplementedError("Unsupported expression type for evaluate")

method evaluate*(e: Assign): BaseType = 
    let value = evaluate(e.value)
    env.assign(e.name, value)
    return value

method evaluate*(e: Variable): BaseType = env.get(e.name)

method evaluate*(e: NilLiteral): BaseType = newNilType()

method evaluate*(e: BoolLiteral): BaseType = newBoolType(e.boolValue)

method evaluate*(e: NumLiteral): BaseType = newNumericType(e.floatValue)

method evaluate*(e: StringLiteral): BaseType = newStringType(e.stringValue)

method evaluate*(e: Grouping): BaseType = evaluate(e.expression)

method evaluate*(e: Logical): BaseType =  
    let left = evaluate(e.left)

    if e.logicOperator.tokenType == OR:
        if isTruthy(left): return left
    elif not isTruthy(left): return left

    return evaluate(e.right)            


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
            return greater(right, left)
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

proc executeVarStmt(name: Token, initializer: Expr) =
    var value: BaseType
    value = newNilType()

    if initializer != nil: value = evaluate(initializer)

    env.define(name, value)

proc execute*(stmt: Stmt) 

proc executeBlockStmt(statements: seq[Stmt], curEnv: Environment) =
    var previousEnv = env
    try:
        env = curEnv
        for stmt in items(statements):
            execute(stmt)
    finally: 
        env = previousEnv

proc executeIfStmt(condition: Expr, thenBranch: Stmt, elseBranch: Stmt) =
    if isTruthy(evaluate(condition)):
        execute(thenBranch)
    elif elseBranch != nil:
        execute(elseBranch)

proc executeWhileStmt(condition: Expr, body: Stmt) =
    while isTruthy(evaluate(condition)):
        try: execute(body)
        except BreakError: break
    
proc executeBreak() =
    raise newException(BreakError, "")

proc execute*(stmt: Stmt) = 
    case stmt.stmtType:
    of StmtType.PRINT:
        echo evaluate(stmt.printExpr) 
    of StmtType.EXPRESSION:
        discard evaluate(stmt.expression)
    of StmtType.VAR: executeVarStmt(stmt.name, stmt.initializer)
    of StmtType.BLOCK: executeBlockStmt(stmt.statements, newEnvironment(env))
    of StmtType.IF: executeIfStmt(stmt.condition, stmt.thenBranch, stmt.elseBranch)
    of StmtType.WHILE: executeWhileStmt(stmt.whileCondition, stmt.body)
    of StmtType.BREAK: executeBreak()

proc interpret*(statements: seq[Stmt]) =
    for stmt in items(statements):
        execute(stmt)
