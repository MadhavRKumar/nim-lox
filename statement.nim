import expression
import token

type
    StmtType = enum
        PRINT,
        EXPRESSION,
        VAR

    Stmt* = ref object
        case stmtType*: StmtType
        of PRINT:
            printExpr*: Expr
        of EXPRESSION:
            expression*: Expr
        of VAR:
            name*: Token
            initializer*: Expr

            

proc newPrintStmt*(e: Expr): Stmt = Stmt(stmtType: PRINT, printExpr: e) 

proc newExpressionStmt*(e: Expr): Stmt = Stmt(stmtType: EXPRESSION, expression: e) 

proc newVarStmt*(name: Token, e: Expr): Stmt = Stmt(stmtType: VAR, name: name, initializer: e) 

proc execute*(stmt: Stmt) = 
    case stmt.stmtType:
    of PRINT:
       echo evaluate(stmt.printExpr) 
    of EXPRESSION:
        discard evaluate(stmt.expression)
    of VAR: discard

proc interpret*(statements: seq[Stmt]) =
    for stmt in items(statements):
        execute(stmt)
        
            

