import statement
import token
import expression
import error

import std/tables

type
    Scope = Table[string, bool]
    Locals* = Table[Expr, int]
    FunctionType = enum
        NONE,
        FUNCTION,
        METHOD,
        INITIALIZER
    ClassType = enum
        NONE,
        CLASS,
        SUBCLASS

var 
    scopes: seq[Scope]
    locals: Locals
    currentFunction = FunctionType.NONE
    currentClass = ClassType.NONE


proc resolveStmt(stmt: Stmt)

proc resolve*(statements: seq[Stmt]): Locals =
    for stmt in items(statements):
        resolveStmt(stmt)

    return locals

proc resolve(expr: Expr, distance: int) = locals[expr] = distance

proc beginScope() = scopes.add(initTable[string,bool]())
proc endScope() = discard scopes.pop()

proc resolveBlock(stmt: Stmt) = 
    beginScope()
    discard resolve(stmt.statements)
    endScope()

proc peek(): var Table[string, bool] = scopes[^1]

proc declare(name: Token) = 
    if scopes.len == 0: return
    let scope = peek()
    if scope.hasKey(name.lexeme):
        err(name, "Already a variable with this name in this scope.")

    peek()[name.lexeme] = false 

proc define(name: Token) = 
    if scopes.len == 0: return
    peek()[name.lexeme] = true 

proc resolveLocal(expr: Expr, name: Token) =
    for i in countdown(scopes.len-1, 0):
        if scopes[i].hasKey(name.lexeme):
            resolve(expr, scopes.len - 1 - i)

method resolveExpr(expr: Expr) {.base.} = raiseMethoNotImplementedError("Unsupported expression type")

method resolveExpr(expr: Binary) =
    resolveExpr(expr.left)
    resolveExpr(expr.right)

method resolveExpr(expr: Call) =
    resolveExpr(expr.callee)
    for e in items(expr.arguments):
        resolveExpr(e)

method resolveExpr(expr: Grouping) =
    resolveExpr(expr.expression)

method resolveExpr(expr: Literal) = discard

method resolveExpr(expr: Logical) = 
    resolveExpr(expr.left)
    resolveExpr(expr.right)

method resolveExpr(expr: Unary) = 
    resolveExpr(expr.operand)

method resolveExpr(expr: Get) = 
    resolveExpr(expr.obj)

method resolveExpr(expr: Set) = 
    resolveExpr(expr.value)
    resolveExpr(expr.obj)

method resolveExpr(expr: This) =
    if currentClass == ClassType.NONE:
        err(expr.keyword, "Can't use 'this' outside of a class.") 
        
    resolveLocal(expr, expr.keyword)

method resolveExpr(expr: Super) =
    if currentClass == ClassType.NONE:
        err(expr.keyword, "Can't use 'super' outside of a class.") 
    elif currentClass != ClassType.SUBCLASS:
        err(expr.keyword, "Can't use 'super' in a class with no superclass.") 

    resolveLocal(expr, expr.keyword)

method resolveExpr(expr: Variable) = 
    if scopes.len == 0 or not peek().hasKey(expr.name.lexeme):
        resolveLocal(expr, expr.name)
        return
    
    if scopes.len != 0 and peek()[expr.name.lexeme] == false:
        err(expr.name, "Can't read local variable in its own initializer")

    resolveLocal(expr, expr.name)

method resolveExpr(expr: Assign) = 
    resolveExpr(expr.value)
    resolveLocal(expr, expr.name)
 
proc resolveVar(stmt: Stmt) =
    declare(stmt.name)
    if stmt.initializer != nil:
        resolveExpr(stmt.initializer)
    define(stmt.name)

proc resolveFunction(stmt: Stmt, functionType: FunctionType) =
    beginScope()
    let enclosingFunction = currentFunction 
    currentFunction = functionType
    for param in items(stmt.params):
        declare(param)
        define(param)
    discard resolve(stmt.functionBody)
    endScope()
    currentFunction = enclosingFunction

proc resolveFunctionStmt(stmt: Stmt) =
    declare(stmt.functionName)
    define(stmt.functionName)

    resolveFunction(stmt, FunctionType.FUNCTION)

proc resolveExpressionStmt(stmt: Stmt) =
    resolveExpr(stmt.expression)

proc resolveIfStmt(stmt: Stmt) =
    resolveExpr(stmt.condition)
    resolveStmt(stmt.thenBranch)
    if stmt.elseBranch != nil:
        resolveStmt(stmt.elseBranch)

proc resolvePrintStmt(stmt: Stmt) =
    resolveExpr(stmt.printExpr)

proc resolveReturnStmt(stmt: Stmt) =
    if currentFunction == FunctionType.NONE:
        err(stmt.keyword, "Can't return from top-level code.") 

    if currentFunction == FunctionType.INITIALIZER:
        err(stmt.keyword, "Can't return a value from an initializer.") 

    if stmt.value != nil:
        resolveExpr(stmt.value)

proc resolveWhileStmt(stmt: Stmt) =
    resolveExpr(stmt.whileCondition)
    resolveStmt(stmt.body)

proc resolveClassStmt(stmt: Stmt) =
    let enclosingClass = currentClass
    currentClass = ClassType.CLASS
    declare(stmt.className)
    define(stmt.className)

    if stmt.superClass != nil: 
        if stmt.superClass.name.lexeme == stmt.className.lexeme: 
            err(stmt.superClass.name, "A class cannot inherit from itself")
        currentClass = ClassType.SUBCLASS
        resolveExpr(stmt.superClass)

    if stmt.superClass != nil: 
        beginScope()
        peek()["super"] = true 

    beginScope()
    peek()["this"] = true

    for m in items(stmt.methods):
        var declaration = FunctionType.METHOD

        if m.functionName.lexeme == "init":
            declaration = FunctionType.INITIALIZER

        resolveFunction(m, declaration)

    endScope()

    if stmt.superClass != nil: 
        endScope()

    currentClass = enclosingClass

proc resolveStmt(stmt: Stmt) =
    case stmt.stmtType:
    of statement.BLOCK:
        resolveBlock(stmt)
    of statement.VAR:
        resolveVar(stmt)
    of statement.FUNCTION:
        resolveFunctionStmt(stmt)
    of statement.EXPRESSION:
        resolveExpressionStmt(stmt)
    of statement.IF:
        resolveIfStmt(stmt)
    of statement.PRINT:
        resolvePrintStmt(stmt)
    of statement.RETURN:
        resolveReturnStmt(stmt)
    of statement.WHILE:
        resolveWhileStmt(stmt)
    of statement.CLASS:
        resolveClassStmt(stmt)
    of statement.BREAK: discard


