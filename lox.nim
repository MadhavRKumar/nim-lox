import os

import error
import interpreter
import resolver
import statement

from scanner import nil 
from parser import nil

proc run(input: string) =
    let tokens =  scanner.scan(input)
    var statements: seq[Stmt]
    var locals: Locals

    try: statements = parser.parse(tokens)
    except parser.ParseError: return
    
    locals = resolve(statements)

    try: interpret(statements, locals)
    except RuntimeError: return 

proc runREPL(input: string) =
    let tokens =  scanner.scan(input)
    var statements: seq[Stmt]
    var locals: Locals

    try: statements = parser.parseREPL(tokens)
    except parser.ParseError: return

    locals = resolve(statements)
    
    try: interpret(statements, locals)
    except RuntimeError: return 

proc runFile(filename: string) =
    let script = readFile(filename)
    run(script)

proc runPrompt() = 
    while true:
        write(stdout, "> ")
        try:
            let input = readLine(stdin)
            if input == "exit":
                break
            runREPL(input)
        except EOFError:
            # if EOFError, we hit ctrl+D so exit
            break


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
