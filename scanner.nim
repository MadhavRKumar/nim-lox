type 
    Token = char 
    TokenList = seq[Token]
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


proc scan*(source: string): TokenList =
    var 
        tokens: TokenList
        start = 0
        current = 0
        line = 1

    while not (current >= source.len):
        let c = source[current]
        inc(current)
        tokens.add(Token(c))

    return tokens
