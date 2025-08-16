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

    ExprType* = enum
        BINARY
        GROUPING
        BOOL_LITERAL
        NUM_LITERAL
        STRING_LITERAL
        UNARY

    Expr* = ref object
        case exprType*: ExprType
        of BINARY:
            left*: Expr
            binOperator*: Token
            right*: Expr
        of GROUPING:
            expression*: Expr
        of BOOL_LITERAL:
            boolValue*: bool
        of NUM_LITERAL:
            floatValue*: float
        of STRING_LITERAL:
            stringValue*: string
        of UNARY:
            operator*: Token
            operand*: Expr

proc `$`*(e: Expr): string = 
    case e.exprType:
    of BINARY:
        return "(\n\tleft:\n\t" & $e.left & ",\n\tbinOperator:\n\t" & $e.binOperator & ",\n\tright:\n\t" & $e.right & ")"
    of GROUPING:
        return "(\n\texpression:\n\t" & $e.expression & ")"
    of NUM_LITERAL:
        return "(floatValue: " & $e.floatValue & ")"
    of STRING_LITERAL:
        return "(stringValue: " & $e.stringValue  & ")"
    of BOOL_LITERAL:
        return "(boolValue: " & $e.boolValue  & ")"
    of UNARY:
        return "(\n\toperator:\n\t" & $e.operator & ",\n\toperand:\n\t" & $e.operand & ")"


