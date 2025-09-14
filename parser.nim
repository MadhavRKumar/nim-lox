import token
import error
import expression as e
import statement

type 
    ParseError* = object of CatchableError 
    ParseFn* = proc (tl: TokenList): seq[Stmt]  

var 
    tokenList: TokenList
    current = 0

proc raiseParseError(message: string) = 
    raise newException(ParseError, message)

proc expression(): Expr
proc varDeclaration(): Stmt 
proc declaration(): Stmt
proc statement(): Stmt 

proc peek(): Token =
    return tokenList[current]

proc isAtEnd(): bool =
    return peek().tokenType == EOF

proc previous(): Token =
    return tokenList[current-1]

proc advance(): Token = 
    if not isAtEnd():
        inc(current)

    return previous()


proc check(t: TokenType): bool = 
    if isAtEnd():
        return false

    return peek().tokenType == t

proc consume(t: TokenType, message: string): Token =
    if check(t): return advance()
    raiseParseError(message)


proc match(tokens: varargs[TokenType]): bool = 
    for t in items(tokens):
        if check(t):
            discard advance()
            return true

    return false

proc primary(): Expr =
    let t = peek()
    case t.tokenType
    of FALSE:
        discard advance()
        return BoolLiteral(boolValue: false)
    of TRUE:
        discard advance()
        return BoolLiteral(boolValue: true)
    of NIL:
        discard advance()
        return NilLiteral()
    of NUMBER:
        discard advance()
        return NumLiteral(floatValue: t.floatVal)
    of STRING:
        discard advance()
        return StringLiteral(stringValue: t.stringVal)
    of SUPER:
        discard advance()
        discard consume(DOT, "Expect '.' after 'super'.")
        let methodName  = consume(IDENTIFIER, "Expect superclass method name")
        return newSuper(t, methodName)
    of THIS:
        discard advance()
        return newThis(t)
    of IDENTIFIER:
        discard advance()
        return newVariable(t)
    of LEFT_PAREN:
        discard advance()
        let expr = expression()
        discard consume(RIGHT_PAREN, "Expect ')' after expression")
        return Grouping(expression: expr) 
    else:
        raiseParseError("Expect expression.")

proc finishCall(callee: Expr): Expr =
    var arguments: seq[Expr]

    if not check(TokenType.RIGHT_PAREN):
        while true:
            arguments.add(expression())
            if not match(TokenType.COMMA): break

    let paren = consume(TokenType.RIGHT_PAREN, "Expect ')' after arguments")
    return newCall(callee, paren, arguments)
        
proc call(): Expr =
    var expr = primary()
    while true:
        if match(TokenType.LEFT_PAREN):
            expr = finishCall(expr)
        elif match(TokenType.DOT):
            let name = consume(TokenType.IDENTIFIER, "Expect property name after '.'.")
            expr = newGet(expr, name)
        else: break

    return expr


proc unary(): Expr =
    if match(BANG, MINUS):
        let 
            operator = previous()
            operand = unary()
        return Unary(operator: operator, operand: operand) 
    return call()

proc factor(): Expr =
    var expr = unary()

    while match(SLASH, STAR):
       let 
        operator = previous()
        right = unary()

       expr = Binary(left: expr, binOperator: operator, right: right) 

    return expr



proc term(): Expr =
    var expr = factor()

    while match(MINUS, PLUS):
       let 
        operator = previous()
        right = factor()

       expr = Binary(left: expr, binOperator: operator, right: right) 

    return expr
    

proc comparison(): Expr =
    var expr = term()

    while match(GREATER, GREATER_EQUAL, LESS, LESS_EQUAL):
       let 
        operator = previous()
        right = term()

       expr = Binary(left: expr, binOperator: operator, right: right) 

    return expr

proc equality(): Expr = 
    var expr = comparison()

    while match(BANG_EQUAL, EQUAL_EQUAL):
       let 
        operator = previous()
        right = comparison()

       expr = Binary(left: expr, binOperator: operator, right: right) 

    return expr

proc logicAnd(): Expr =
    var expr = equality()

    while match(TokenType.AND):
       let 
        operator = previous()
        right = equality()

       expr = newLogical(expr, operator, right) 

    return expr

proc logicOr(): Expr =
    var expr = logicAnd()
    while match(TokenType.OR):
        let 
            operator = previous()
            right = logicAnd()

        expr = newLogical(expr, operator, right) 

    return expr

proc assignment(): Expr =
    var expr = logicOr()
    if match(EQUAL):
        let
            equals = previous()
            value = assignment()

        if expr of Variable: 
            return newAssign(Variable(expr).name, value)
        elif expr of Get:
            let g = Get(expr)
            return newSet(g.obj, g.name, value)

        err(equals, "Invalid assignment target.")

    return expr


proc expression(): Expr = assignment() 

proc expressionStmt(): Stmt =
    let expr = expression()
    discard consume(SEMICOLON, "Expect ';' after expression.")
    return newExpressionStmt(expr)

proc varDeclaration(): Stmt = 
    let name = consume(IDENTIFIER, "Expect variable name")
    var initializer: Expr

    if(match(EQUAL)): initializer = expression()

    discard consume(SEMICOLON, "Expect ';' after value.")

    return newVarStmt(name, initializer)
    
    
proc ifStmt(): Stmt =
    discard consume(TokenType.LEFT_PAREN, "Expect '(' after if")
    let condition = expression()
    discard consume(TokenType.RIGHT_PAREN, "Expect ')' after if condition")
    let thenBranch = statement()

    var elseBranch: Stmt;

    if (match(TokenType.ELSE)):
        elseBranch = statement()

    return newIfStmt(condition, thenBranch, elseBranch)

proc printStmt(): Stmt =
    let expr = expression()
    discard consume(TokenType.SEMICOLON, "Expect ';' after value.")
    return newPrintStmt(expr)

proc returnStmt(): Stmt =
    let keyword = previous()
    var value: Expr

    if not check(SEMICOLON):
        value = expression()

    discard consume(TokenType.SEMICOLON, "Expect ';' after value.")

    return newReturnStmt(keyword, value)


proc blck(): seq[Stmt] =
    var statements: seq[Stmt]

    while(not check(TokenType.RIGHT_BRACE) and not isAtEnd()):
       statements.add(declaration()) 

    discard consume(RIGHT_BRACE, "Expect '}' after block.")

    return statements

proc whileStmt(): Stmt = 
    discard consume(TokenType.LEFT_PAREN, "Expect '(' after while")
    let condition = expression()
    discard consume(TokenType.RIGHT_PAREN, "Expect ')' after while condition")

    let body = statement()
    return newWhileStmt(condition, body)

##[ Desugars a for loop into a while statment
    for(var a = 0; a < 10; a = a + 1) { ... }

    becomes

    {
        var a = 0;
        while(a < 10) {
            ...
            a = a + 1;
        }
    }
]##
proc forStmt(): Stmt = 
    discard consume(TokenType.LEFT_PAREN, "Expect '(' after for")

    var initializer: Stmt
    if match(TokenType.SEMICOLON):
        initializer = nil
    elif match(TokenType.VAR):
        initializer = varDeclaration()
    else:
        initializer = expressionStmt()

    var condition: Expr 

    # if no condition, we assume an infinite loop
    condition = newBoolLiteral(true) 

    if not check(TokenType.SEMICOLON):
        condition = expression()

    discard consume(TokenType.SEMICOLON, "Expect ';' after loop condition")

    var increment: Expr

    if not check(TokenType.RIGHT_PAREN):
        increment = expression()

    discard consume(TokenType.RIGHT_PAREN, "Expect ')' after for clause")

    var body = statement()

    if increment != nil:
        body = newBlockStmt(@[body, newExpressionStmt(increment)])

    body = newWhileStmt(condition, body)

    if initializer != nil:
        body =  newBlockStmt(@[initializer, body])

    return body

proc breakStmt(): Stmt =
    discard consume(SEMICOLON, "Expect ';' after value.")
    return newBreakStmt()

proc statement(): Stmt =
    if (match(TokenType.BREAK)): return breakStmt()
    if (match(TokenType.FOR)): return forStmt()
    if (match(TokenType.IF)): return ifStmt()
    if (match(TokenType.PRINT)): return printStmt()
    if (match(TokenType.RETURN)): return returnStmt()
    if (match(TokenType.WHILE)): return whileStmt()
    if (match(TokenType.LEFT_BRACE)): return newBlockStmt(blck())

    return expressionStmt()

proc synchronize() = 
    discard advance()

    while not isAtEnd():
        if previous().tokenType == SEMICOLON: return

        case peek().tokenType:
            of CLASS, FUN, VAR, FOR, IF, WHILE, PRINT, RETURN: return
            else: discard
        
        discard advance()

proc function(kind: string): Stmt =
    let name = consume(TokenType.IDENTIFIER, "Expect " & kind & " name.")
    discard consume(TokenType.LEFT_PAREN, "Expect '(' after "  & kind & " name.")
    
    var parameters = newTokenList();

    if not check(TokenType.RIGHT_PAREN):
        while true:
            parameters.add(consume(TokenType.IDENTIFIER, "Expect parameter name"))

            if not match(TokenType.COMMA): break

    discard consume(TokenType.RIGHT_PAREN, "Expect ')' after parameters." )
    discard consume(TokenType.LEFT_BRACE, "Expect '{' before " & kind & " body." )

    return newFunctionStmt(name, parameters, blck())

proc classDeclaration(): Stmt = 
    let name = consume(TokenType.IDENTIFIER, "Expect class name.")

    var superClass: Variable

    if match(LESS):
        discard consume(TokenType.IDENTIFIER, "Expect super class name.")
        superClass = newVariable(previous())
    
    discard consume(TokenType.LEFT_BRACE, "Expect '{' before class body.")

    var methods: seq[Stmt]

    while not check(TokenType.RIGHT_BRACE) and not isAtEnd():
        methods.add(function("method"))


    discard consume(TokenType.RIGHT_BRACE, "Expect '}' after class body.")
    
    return newClassStmt(name, superClass, methods)


proc declaration(): Stmt =
    try:
        if match(TokenType.CLASS): return classDeclaration()
        if match(TokenType.FUN): return function("function")
        if (match(TokenType.VAR)):return varDeclaration()

        return statement()
    except ParseError:
        synchronize()
        raise getCurrentException()

proc parse*(tl: TokenList): seq[Stmt] = 
    current = 0
    tokenList = tl
    var statements: seq[Stmt]

    while(not isAtEnd()):
        try: statements.add(declaration())
        except ParseError:
            err(peek(), getCurrentExceptionMsg())
            raise getCurrentException()

    return statements

proc parseREPL*(tl: TokenList): seq[Stmt]  =
    current = 0
    tokenList = tl
    var statements: seq[Stmt]

    while(not isAtEnd()):
        try: 
            statements.add(declaration())
        except ParseError as pe:
            current = 0
            try: 
                return @[newPrintStmt(expression())]
            except ParseError:
                # raise original exception if expression fails
                err(peek(), pe.msg)
                raise pe


    return statements
