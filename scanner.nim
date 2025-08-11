import std/strutils

type 
    Token = char 
    TokenList = object
        list*: seq[Token]

proc addToken(tokenList: TokenList, token: Token): TokenList =
    var l = tokenList.list
    l.add(token)
    return TokenList(list: l)
    

proc scan*(source: string): TokenList =
    var 
        tokens: TokenList
        start = 0
        current = 0
        line = 1

    while not (current >= source.len):
        let c = source[current]
        inc(current)
        tokens = tokens.addToken(Token(c))

    return tokens
