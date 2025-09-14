import callable
import error
import environment
import expression
import statement
import token
import types
import resolver

import std/times
import std/tables

type 
    Return = ref object of CatchableError
        value: BaseType 

var 
    globals = newEnvironment() 
    env = globals
    locals: Locals

###### Define Globals #####
globals.define("clock", newClockFunctionType())

###### End Define Globals #####

method evaluate*(e: Expr): BaseType {.base.} =  
    raiseMethoNotImplementedError("Unsupported expression type for evaluate")

method evaluate*(e: Assign): BaseType = 
    let value = evaluate(e.value)
    if locals.hasKey(e):
        let distance = locals[e]
        env.assignAt(distance, e.name, value)
    else:
        globals.assign(e.name, value)
    return value

proc lookupVariable(name: Token, expr: Expr): BaseType =
    if locals.hasKey(expr):
        let distance = locals[expr]
        return env.getAt(distance, name)

    return globals.get(name)

method evaluate*(e: Variable): BaseType = lookupVariable(e.name, e)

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


proc executeBlockStmt(statements: seq[Stmt], curEnv: Environment)


method evaluateFunction(function: CallableType, arguments: seq[BaseType]): BaseType {.base.} =  raiseMethoNotImplementedError("Unsupported callable type")

method evaluateFunction(function: FunctionType, arguments: seq[BaseType]): BaseType =
    var declaration = function.declaration

    var callEnv = newEnvironment(function.closure)

    for i in 0..<declaration.params.len:
        callEnv.define(declaration.params[i], arguments[i])

    try: executeBlockStmt(declaration.functionBody, callEnv)
    except Return as returnValue:
        if function.isInitializer:
           return function.closure.getAt(0, "this") 
        return returnValue.value 

    if function.isInitializer:
       return function.closure.getAt(0, "this") 

    return newNilType()

method evaluateFunction(function: ClockFunctionType, arguments: seq[BaseType]): BaseType =
    return newNumericType(epochTime() / 1000.0)

method evaluateFunction(function: ClassType, arguments: seq[BaseType]): BaseType =
    let 
        instance = newClassInstanceType(function)
        initializer = function.findMethod("init")

    if initializer != nil:
        discard initializer.bindMethod(instance).evaluateFunction(arguments)
        
    return instance


proc callFunction(callable: CallableType, arguments: seq[BaseType]): BaseType = 
    if arguments.len != callable.arity():
        raise newException(RuntimeError, 
            "Expected " & $callable.declaration.params.len & " arguments but got " &
            $arguments.len & ".")

    return evaluateFunction(callable, arguments)

method evaluate*(super: Super): BaseType = 
    let distance = locals.get(super)
    let superClass = toClassType(env.getAt(distance, "super"))
    let instance = toClassInstanceType(env.getAt(distance-1, "this"))

    let mthod = superClass.findMethod(super.methodName.lexeme)

    if mthod == nil:
        raiseRuntimeError(super.methodName, "Undefined property '" & $super.methodName & "'.")

    return mthod.bindMethod(instance) 


method evaluate*(this: This): BaseType = lookupVariable(this.keyword, this)
    
method evaluate*(s: Set): BaseType =
    let obj = evaluate(s.obj)

    if not isInstance(obj):
        raiseRuntimeError(s.name, "Only instances have fields")

    let value = evaluate(s.value)
    ClassInstanceType(obj).set(s.name, value)
    return value


method evaluate*(g: Get): BaseType =
    let obj = evaluate(g.obj)

    if isInstance(obj):
       return ClassInstanceType(obj).get(g.name)

    raiseRuntimeError(g.name, "Only instances have properties")

method evaluate*(call: Call): BaseType =
    let callee =  evaluate(call.callee)

    var arguments: seq[BaseType]
    for argument in items(call.arguments):
        arguments.add(evaluate(argument))

    let function = toCallableType(callee)
    try: return callFunction(function, arguments)
    except MethodNotImplementedError:
        raiseRuntimeError(call.paren, "Can only call functions and classes")
    except RuntimeError:
        raiseRuntimeError(call.paren, getCurrentExceptionMsg())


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

proc executeFunctionStmt(declaration: Stmt) =
    let function = newFunctionType(declaration, env)
    env.define(declaration.functionName, function)

proc executeReturnStmt(returnStmt: Stmt) =
    var value: BaseType
    value = newNilType()

    if returnStmt.value != nil:
        value = evaluate(returnStmt.value)

    raise Return(value: value)

proc executeClassStmt(classStmt: Stmt) =

    var superClass: BaseType

    if classStmt.superClass != nil:
        superClass = evaluate(classStmt.superClass)
        if not isClass(superClass):
            raiseRuntimeError(classStmt.superClass.name, "Superclass must be a class.")
            
    env.define(classStmt.className, newNilType())

    if classStmt.superClass != nil:
        env = newEnvironment(env)
        env.define("super", superClass)
        

    var methods: Table[string, FunctionType]

    for m in items(classStmt.methods):
        if m.stmtType == StmtType.FUNCTION:
            let fun = newFunctionType(m, env, m.functionName.lexeme == "init")
            methods[m.functionName.lexeme] = fun
        else:
            raiseRuntimeError(classStmt.className, "Unexpected statement type in class body")

    let class = newClassType(classStmt.className.lexeme, toClassType(superClass), methods)

    if classStmt.superClass != nil:
        env = env.enclosing 

    env.assign(classStmt.className, class)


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
    of StmtType.FUNCTION: executeFunctionStmt(stmt)
    of StmtType.RETURN: executeReturnStmt(stmt)
    of StmtType.CLASS: executeClassStmt(stmt)
    of StmtType.BREAK: executeBreak()

proc interpret*(statements: seq[Stmt], l: Locals) =
    locals = l
    for stmt in items(statements):
        execute(stmt)
