import expression
import token

type
    StmtType* = enum
        PRINT,
        EXPRESSION,
        VAR,
        BLOCK

    Stmt* = ref object
        case stmtType*: StmtType
        of PRINT:
            printExpr*: Expr
        of EXPRESSION:
            expression*: Expr
        of VAR:
            name*: Token
            initializer*: Expr
        of BLOCK:
            statements*: seq[Stmt]

proc newPrintStmt*(e: Expr): Stmt = Stmt(stmtType: PRINT, printExpr: e) 

proc newExpressionStmt*(e: Expr): Stmt = 
    Stmt(stmtType: EXPRESSION, expression: e) 

proc newVarStmt*(name: Token, e: Expr): Stmt = 
    Stmt(stmtType: VAR, name: name, initializer: e) 

proc newBlockStmt*(statements: seq[Stmt]): Stmt = 
    Stmt(stmtType: BLOCK, statements: statements) 

