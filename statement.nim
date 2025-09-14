import expression
import token

type
    StmtType* = enum
        PRINT,
        EXPRESSION,
        VAR,
        BLOCK
        IF,
        WHILE,
        BREAK,
        FUNCTION,
        RETURN,
        CLASS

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
        of IF:
            condition*: Expr
            thenBranch*: Stmt
            elseBranch*: Stmt
        of WHILE:
            whileCondition*: Expr
            body*: Stmt
        of FUNCTION:
            functionName*: Token
            params*: TokenList
            functionBody*: seq[Stmt]
        of RETURN:
            keyword*: Token
            value*: Expr
        of CLASS:
            className*: Token
            superClass*: Variable
            methods*: seq[Stmt]
        of BREAK: discard
            

    BreakError* = object of CatchableError

proc newPrintStmt*(e: Expr): Stmt = Stmt(stmtType: PRINT, printExpr: e) 

proc newExpressionStmt*(e: Expr): Stmt = 
    Stmt(stmtType: EXPRESSION, expression: e) 

proc newVarStmt*(name: Token, e: Expr): Stmt = 
    Stmt(stmtType: VAR, name: name, initializer: e) 

proc newBlockStmt*(statements: seq[Stmt]): Stmt = 
    Stmt(stmtType: BLOCK, statements: statements) 

proc newIfStmt*(condition: Expr, thenBranch: Stmt, elseBranch: Stmt): Stmt = 
    Stmt(stmtType: IF, condition: condition, thenBranch: thenBranch, elseBranch: elseBranch) 

proc newWhileStmt*(condition: Expr, body: Stmt): Stmt = 
    Stmt(stmtType: WHILE, whileCondition: condition, body: body) 

proc newFunctionStmt*( name: Token, params: TokenList, body: seq[Stmt]): Stmt = 
    Stmt(stmtType: FUNCTION,  functionName: name, params: params, functionBody: body) 

proc newReturnStmt*(keyword: Token, value: Expr): Stmt = 
    Stmt(stmtType: RETURN, keyword: keyword, value: value) 

proc newClassStmt*(className: Token, superClass: Variable,  methods: seq[Stmt]): Stmt = 
    Stmt(stmtType: CLASS, className: className, superClass: superClass, methods: methods) 

proc newBreakStmt*(): Stmt = 
    Stmt(stmtType: BREAK) 
