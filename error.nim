import token

type
    MethodNotImplementedError* = object of CatchableError
    RuntimeError* = object of CatchableError


proc raiseMethoNotImplementedError*(message: string) =
    raise newException(MethodNotImplementedError, message)

proc err*(line: int, where: string, message: string) = 
    let errMessage = "[line " & $line & "] Error" & where & ": " & message
    writeLine(stderr, errMessage)

proc err*(line: int, message: string) = 
    err(line, "", message)
    
proc err*(token: Token, message: string) = 
    case token.tokenType:
    of EOF:
        err(token.line, " at end", message)
    else:
        err(token.line, " at '" & token.lexeme & "'", message) 

proc raiseRuntimeError*(token: Token, message: string) =
    err(token, message)
    raise newException(RuntimeError, message)
