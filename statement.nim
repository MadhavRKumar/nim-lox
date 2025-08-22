import error
import expression

type
    StmtType = enum
        PRINT,
        EXPRESSION

    Stmt* = ref object
        case stmtType*: StmtType
        of PRINT:
            printExpr*: Expr
        of EXPRESSION:
            expression*: Expr

proc newPrintStmt*(e: Expr): Stmt = Stmt(stmtType: PRINT, printExpr: e) 

proc newExpressionStmt*(e: Expr): Stmt = Stmt(stmtType: EXPRESSION, expression: e) 

proc execute*(stmt: Stmt) = 
    case stmt.stmtType:
    of PRINT:
       echo evaluate(stmt.printExpr) 
    of EXPRESSION:
        discard evaluate(stmt.expression)

proc interpret*(statements: seq[Stmt]) =
    for stmt in items(statements):
        execute(stmt)
        
            

