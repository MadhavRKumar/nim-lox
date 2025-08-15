import std/parseutils

type 
    TokenType = enum
        LEFT_PAREN
        RIGHT_PAREN
        LEFT_BRACE
        RIGHT_BRACE
        COMMA
        DOT
        MINUS
        PLUS
        SEMICOLON
        SLASH
        STAR
        BANG
        BANG_EQUAL
        EQUAL
        EQUAL_EQUAL
        GREATER
        GREATER_EQUAL
        LESS
        LESS_EQUAL
        IDENTIFIER
        STRING
        NUMBER
        AND
        CLASS
        ELSE
        FALSE
        FUN
        FOR
        IF
        NIL
        OR
        PRINT
        RETURN
        SUPER
        THIS
        TRUE
        VAR
        WHILE
        EOF
    Token = object
        case tokenType: TokenType:
        of NUMBER:
            floatVal: float
        else:
            stringVal: string
        lexeme: string
        line: int
    TokenList = seq[Token]

    ExprType = enum
        BINARY
        GROUPING
        NUM_LITERAL
        STRING_LITERAL
        UNARY

    Expr = ref object
        case exprType: ExprType
        of BINARY:
            left: Expr
            binOperator: Token
            right: Expr
        of GROUPING:
            expression: Expr
        of NUM_LITERAL:
            floatValue: float
        of STRING_LITERAL:
            stringValue: string
        of UNARY:
            operator: Token
            operand: Expr

proc `$`(e: Expr): string = 
    case e.exprType:
    of BINARY:
        return "(\n\tleft:\n\t" & $e.left & ",\n\tbinOperator:\n\t" & $e.binOperator & ",\n\tright:\n\t" & $e.right & ")"
    of GROUPING:
        return "(\n\texpression:\n\t" & $e.expression & ")"
    of NUM_LITERAL:
        return "(floatValue: " & $e.floatValue & ")"
    of STRING_LITERAL:
        return "(stringValue: " & $e.stringValue  & ")"
    of UNARY:
        return "(\n\toperator:\n\t" & $e.operator & ",\n\toperand:\n\t" & $e.operand & ")"

var 
    tokens: TokenList
    source: string
    start = 0
    current = 0
    line = 1


proc advance(): char =
    let ret = source[current]
    inc(current)
    return ret

proc isAtEnd(): bool =
    return current >= source.len

proc peek(): char =
    if isAtEnd(): 
        return '\0' 
    return source[current]

proc peekNext(): char =
    if current + 1 >= source.len: 
        return '\0' 
    return source[current+1]
    

proc match(character: char): bool =
    if isAtEnd():
        return false

    if peek() != character:
        return false

    inc(current)
    return true


proc addNumber() =
    let lexeme = source[start..<current] 
    var floatVal: float
    discard parseFloat(lexeme, floatVal)
    tokens.add(Token(tokenType: NUMBER, lexeme: lexeme, floatVal: floatVal, line: line))

proc addToken(literalVal: string) =
    let lexeme = source[start..<current] 
    tokens.add(Token(tokenType: STRING, lexeme: lexeme, stringVal: literalVal, line: line))

proc addToken(tokenType: TokenType) = 
    let lexeme = source[start..<current] 
    tokens.add(Token(tokenType: tokenType, lexeme: lexeme, line: line))

proc addIdentifier() =
    let lexeme = source[start..<current] 
    case lexeme:
    of "and": addToken(AND)
    of "class": addToken(CLASS)
    of "else": addToken(ELSE)
    of "false": addToken(FALSE)
    of "fun": addToken(FUN)
    of "for": addToken(FOR)
    of "if": addToken(IF)
    of "nil": addToken(NIL)
    of "or": addToken(OR)
    of "print": addToken(PRINT)
    of "return": addToken(RETURN)
    of "super": addToken(SUPER)
    of "this": addToken(THIS)
    of "true": addToken(TRUE)
    of "var": addToken(VAR)
    of "while": addToken(WHILE)
    else: addToken(IDENTIFIER)

proc string() =
    while (peek() != '"' and not isAtEnd()):
        if peek() == '\n':
            inc(line)
        discard advance()

    if isAtEnd(): return 

    discard advance()

    let val = source[start+1..<current-1]
    addToken(val)

proc isDigit(character: char): bool =
    return character >= '0' and character <= '9'  
    
proc number() =
    while isDigit(peek()): discard advance()

    if peek() == '.' and isDigit(peekNext()):
        discard advance()
        while isDigit(peek()): discard advance()

    addNumber()

proc isAlpha(character: char): bool =
    return (character >= 'a' and character <= 'z') or (character >= 'A' and character <= 'Z') or character == '_'

proc isAlphaNumeric(character: char): bool =
    return isDigit(character) or isAlpha(character)

proc identifier() =
    while isAlphaNumeric(peek()): discard advance()
    addIdentifier()
    

proc scanToken() =
    let character = advance()
    case character 
    of '(':
        addToken(LEFT_PAREN)
    of ')':
        addToken(RIGHT_PAREN)
    of '{':
        addToken(LEFT_BRACE)
    of '}':
        addToken(RIGHT_BRACE)
    of ',':
        addToken(COMMA)
    of '.':
        addToken(DOT)
    of '-':
        addToken(MINUS)
    of '+':
        addToken(PLUS)
    of ';':
        addToken(SEMICOLON)
    of '*':
        addToken(STAR)
    of '!':
        addToken(if match('='): BANG_EQUAL else: BANG)
    of '=':
        addToken(if match('='): EQUAL_EQUAL else: EQUAL)
    of '<':
        addToken(if match('='): LESS_EQUAL else: LESS)
    of '>':
        addToken(if match('='): GREATER_EQUAL else: GREATER)
    of '/':
        if match('/'):
            while (peek() != '\n' and not isAtEnd()): discard advance()
        else:
            addToken(SLASH)
    of ' ','\r','\t':
        return
    of '\n':
        inc(line)
    of '"':
        string()
    else:
        if isDigit(character):
            number()
        if isAlpha(character):
            identifier() 
        else:
            return


proc scan*(s: string): TokenList =
    start = 0
    current = 0
    line = 1
    tokens = TokenList(@[])  

    source = s

    let expression = Expr(exprType: BINARY, left: Expr(exprType: UNARY, operator: Token(tokenType: MINUS, lexeme:"-"), operand: Expr(exprType: NUM_LITERAL, floatValue: 123)), binOperator: Token(tokenType: STAR, lexeme: "*"), right: Expr(exprType: GROUPING, expression: Expr(exprType: NUM_LITERAL, floatValue: 45.67))) 

    echo expression

    while not isAtEnd():
        start = current
        scanToken()

        
    return tokens
