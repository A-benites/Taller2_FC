%{
#include <stdio.h>
#include <stdlib.h>
#include "ast.h"
extern int yylex();
%}

%code requires { #include "ast.h" }

%union { char* sval; Node* node; }

%token <sval> IDENTIFIER NUMBER STRING_LIT
%token SELECT FROM WHERE AND OR INSERT UPDATE DELETE SET VALUES INTO COMMA SEMICOLON STAR EQ GT LT GTE LTE

%type <node> query stmt select_stmt insert_stmt update_stmt delete_stmt col_list value_list where_clause condition expr term

%%

input: /* vacío */ | input query ;

query:
    stmt SEMICOLON {
        printf("\n  --- Analisis Completado ---\n");
        if ($1 != NULL && $1->type == NODE_SELECT) {
             validateSemantics($1->right, $1->left);
        }
        printf("\n  --- Visualizacion AST ---\n");
        printAST($1, 0);
        printf("\nSQL> ");
    }
    | error SEMICOLON { yyerrok; printf("\nSQL> "); }
    ;

stmt: select_stmt | insert_stmt | update_stmt | delete_stmt ;

select_stmt:
    SELECT col_list FROM IDENTIFIER where_clause {
        Node* tableNode = createNode(NODE_TABLE, $4, $5, NULL);
        $$ = createNode(NODE_SELECT, "SELECT", $2, tableNode);
    }
    ;

insert_stmt:
    INSERT INTO IDENTIFIER VALUES value_list {
        Node* tableNode = createNode(NODE_TABLE, $3, NULL, NULL);
        $$ = createNode(NODE_OP, "INSERT", tableNode, $5);
    }
    ;

update_stmt:
    UPDATE IDENTIFIER SET condition where_clause {
         Node* tableNode = createNode(NODE_TABLE, $2, $5, NULL);
         $$ = createNode(NODE_OP, "UPDATE", tableNode, $4);
    }
    ;

delete_stmt:
    DELETE FROM IDENTIFIER where_clause {
        Node* tableNode = createNode(NODE_TABLE, $3, $4, NULL);
        $$ = createNode(NODE_OP, "DELETE", tableNode, NULL);
    }
    ;

col_list:
    STAR { $$ = createNode(NODE_COL, "*", NULL, NULL); }
    | term { $$ = createNode(NODE_COL, "LIST", $1, NULL); }
    | term COMMA col_list { $$ = createNode(NODE_COL, "LIST", $1, $3); }
    ;

value_list:
    term { $$ = createNode(NODE_COL, "VAL", $1, NULL); }
    | term COMMA value_list { $$ = createNode(NODE_COL, "VAL_LIST", $1, $3); }
    ;

term: IDENTIFIER { $$ = createNode(NODE_TERM, $1, NULL, NULL); } ;

where_clause:
    /* vacío */ { $$ = NULL; }
    | WHERE condition { $$ = createNode(NODE_WHERE, "WHERE", $2, NULL); }
    ;

condition:
    expr EQ expr { $$ = createNode(NODE_OP, "=", $1, $3); }
    | expr GT expr { $$ = createNode(NODE_OP, ">", $1, $3); }
    | expr LT expr { $$ = createNode(NODE_OP, "<", $1, $3); }
    | expr GTE expr { $$ = createNode(NODE_OP, ">=", $1, $3); }
    | expr LTE expr { $$ = createNode(NODE_OP, "<=", $1, $3); }
    ;

expr:
    IDENTIFIER { $$ = createNode(NODE_TERM, $1, NULL, NULL); }
    | NUMBER { $$ = createNode(NODE_TERM, $1, NULL, NULL); }
    | STRING_LIT { $$ = createNode(NODE_TERM, $1, NULL, NULL); }
    ;
%%