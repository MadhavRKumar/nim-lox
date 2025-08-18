import expression
from scanner import nil 
from parser import nil

proc run(input: string) =
    let tokens =  scanner.scan(input)
    var expr: Expr

    try: expr = parser.parse(tokens)
    except parser.ParseError: return

    echo evaluate(expr)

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
            run(input)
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
  main()
