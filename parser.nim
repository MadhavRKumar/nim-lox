import token
import error
import expression as e

type ParseError* = object of CatchableError 

var 
    tokenList: TokenList
    current = 0

proc raiseParseError(token: Token, message: string) = 
    err(token, message)
    raise newException(ParseError, message)

proc expression(): Expr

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
    raiseParseError(peek(), message)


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
        return Expr(exprType: BOOL_LITERAL, boolValue: false)
    of TRUE:
        discard advance()
        return Expr(exprType: BOOL_LITERAL, boolValue: true)
    of NUMBER:
        discard advance()
        return Expr(exprType: NUM_LITERAL, floatValue: t.floatVal)
    of STRING:
        discard advance()
        return Expr(exprType: STRING_LITERAL, stringValue: t.stringVal)
    of LEFT_PAREN:
        discard advance()
        let expr = expression()
        discard consume(RIGHT_PAREN, "Expect ')' after expression")
        return Expr(exprType: GROUPING, expression: expr) 
    else:
        raiseParseError(t, "Expect expression.")
        

proc unary(): Expr =
    if match(BANG, MINUS):
        let 
            operator = previous()
            operand = unary()
        return Expr(exprType: Unary, operator: operator, operand: operand) 
    return primary()

proc factor(): Expr =
    var expr = unary()

    while match(SLASH, STAR):
       let 
        operator = previous()
        right = unary()

       expr = Expr(exprType: BINARY,  left: expr, binOperator: operator, right: right) 

    return expr



proc term(): Expr =
    var expr = factor()

    while match(MINUS, PLUS):
       let 
        operator = previous()
        right = factor()

       expr = Expr(exprType: BINARY,  left: expr, binOperator: operator, right: right) 

    return expr
    

proc comparison(): Expr =
    var expr = term()

    while match(GREATER, GREATER_EQUAL, LESS, LESS_EQUAL):
       let 
        operator = previous()
        right = term()

       expr = Expr(exprType: BINARY,  left: expr, binOperator: operator, right: right) 

    return expr


proc expression(): Expr = 
    var expr = comparison()

    while match(BANG_EQUAL, EQUAL_EQUAL):
       let 
        operator = previous()
        right = comparison()

       expr = Expr(exprType: BINARY,  left: expr, binOperator: operator, right: right) 

    return expr

proc parse*(tl: TokenList): Expr = 
    current = 0
    tokenList = tl
    expression()
 
