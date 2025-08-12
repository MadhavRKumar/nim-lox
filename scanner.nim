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

proc addToken(literalVal: float) =
    let lexeme = source[start..<current] 
    tokens.add(Token(tokenType: NUMBER, lexeme: lexeme, floatVal: literalVal, line: line))

proc addToken(literalVal: string) =
    let lexeme = source[start..<current] 
    tokens.add(Token(tokenType: STRING, lexeme: lexeme, stringVal: literalVal, line: line))

proc addToken(tokenType: TokenType) = 
    let lexeme = source[start..<current] 
    tokens.add(Token(tokenType: tokenType, lexeme: lexeme, line: line))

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
    else:
        return


proc scan*(s: string): TokenList =
    start = 0
    current = 0
    line = 1
    tokens = TokenList(@[])  

    source = s

    while not (current >= source.len):
        start = current
        scanToken()
        

    return tokens
