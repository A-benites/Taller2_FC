#ifndef AST_H
#define AST_H

typedef enum { NODE_SELECT, NODE_COL, NODE_TABLE, NODE_WHERE, NODE_OP, NODE_TERM } NodeType;

typedef struct Node {
    NodeType type;
    char* val;
    struct Node* left;
    struct Node* right;
} Node;

Node* createNode(NodeType type, char* val, Node* left, Node* right);
void printAST(Node* node, int level);
void validateSemantics(Node* tableNode, Node* colListNode);
void yyerror(const char *s);
int yylex();
int yyparse();

#endif