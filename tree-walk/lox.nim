import os

import error
import interpreter
import resolver
import statement

from scanner import nil 
from parser import nil

proc run(input: string, parseFn: parser.ParseFn) =
    let tokens =  scanner.scan(input)
    var statements: seq[Stmt]
    var locals: Locals

    try: statements = parseFn(tokens)
    except parser.ParseError: return
    
    locals = resolve(statements)

    if hadError(): raiseResolutionError("Error during resolution")

    try: interpret(statements, locals)
    except RuntimeError: return 

proc runFile(filename: string) =
    let script = readFile(filename)
    run(script, parser.parse)

proc runPrompt() = 
    while true:
        write(stdout, "> ")
        try:
            let input = readLine(stdin)
            if input == "exit":
                break
            run(input, parser.parseREPL)
        except EOFError:
            # if EOFError, we hit ctrl+D so exit
            break
        except ResolutionError: discard


proc main(args: varargs[string, `$`]) =
    case args.len 
    of 1:
        runFile(args[0])
    of 0:
        runPrompt()
    else:
        echo "Usage: lox [script]"
            
when isMainModule:
    main(commandLineParams())
