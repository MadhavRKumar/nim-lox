type 
    TokenType* = enum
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
        BREAK
        EOF

    Token* = object
        lexeme*: string
        line*: int
        case tokenType*: TokenType:
        of NUMBER:
            floatVal*: float
        of STRING:
            stringVal*: string
        else: discard

    TokenList* = seq[Token]

proc newTokenList*(): TokenList = TokenList(@[])
