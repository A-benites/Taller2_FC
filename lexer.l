%{
#include <stdio.h>
#include <string.h>
#include "ast.h"
#include "parser.tab.h"
%}

%option case-insensitive
%option yylineno

%%
[ \t\r\n]+  { /* Ignorar espacios */ }
"--".* { /* Ignorar comentarios */ }

"SELECT"    { return SELECT; }
"FROM"      { return FROM; }
"WHERE"     { return WHERE; }
"AND"       { return AND; }
"OR"        { return OR; }
"INSERT"    { return INSERT; }
"UPDATE"    { return UPDATE; }
"DELETE"    { return DELETE; }
"SET"       { return SET; }
"VALUES"    { return VALUES; }
"INTO"      { return INTO; }

[0-9]+      { yylval.sval = strdup(yytext); return NUMBER; }
\'[^\']*\'  { yylval.sval = strdup(yytext); return STRING_LIT; }
[a-zA-Z_][a-zA-Z0-9_]* { yylval.sval = strdup(yytext); return IDENTIFIER; }

","         { return COMMA; }
";"         { return SEMICOLON; }
"*"         { return STAR; }
"="         { return EQ; }
">"         { return GT; }
"<"         { return LT; }
">="        { return GTE; }
"<="        { return LTE; }

.           { printf("Error lexico: %s\n", yytext); }
%%

int yywrap(void) {
    return 1;
}
