#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "ast.h"
#include "parser.tab.h"

// --- Base de Datos Simulada ---
typedef struct {
    char* tableName;
    char* columns[10];
} TableDef;

TableDef db[] = {
    {"alumnus", {"nombre", "edad", "promedio", "rut", NULL}},
    {"curso", {"sigla", "nombre", "creditos", NULL}},
    {"profesor", {"id", "nombre", "depto", NULL}},
    {NULL, {NULL}}
};

// --- Función Principal ---
int main(int argc, char** argv) {
    printf("\n");
    printf("  ==========================================\n");
    printf("   ANALIZADOR SQL (Taller 2)                \n");
    printf("  ==========================================\n");
    printf("  Tablas: alumnus, curso, profesor          \n");
    printf("  Escribe 'EXIT;' para salir o una consulta.\n");
    printf("  ------------------------------------------\n");
    printf("SQL> ");

    yyparse();

    return 0;
}

// --- Funciones del AST ---

Node* createNode(NodeType type, char* val, Node* left, Node* right) {
    Node* n = (Node*)malloc(sizeof(Node));
    n->type = type;
    n->val = val ? strdup(val) : NULL;
    n->left = left;
    n->right = right;
    return n;
}

// Nueva versión MEJORADA visualmente
void printAST(Node* node, int level) {
    if (!node) return;

    // Dibujar indentación tipo árbol
    for (int i = 0; i < level; i++) {
        if (i == level - 1) printf("  |-- ");
        else printf("  |   ");
    }

    // Mostrar nodo con formato limpio
    switch(node->type) {
        case NODE_SELECT: printf("[ QUERY  ] SELECT\n"); break;
        case NODE_TABLE:  printf("[ TABLA  ] %s\n", node->val); break;
        case NODE_WHERE:  printf("[ CLAUSULA ] WHERE\n"); break;
        case NODE_COL:
            if(strcmp(node->val, "*") == 0) printf("[ COLUMNA ] *\n");
            else printf("[ LISTA  ]\n");
            break;
        case NODE_OP:     printf("[ OPERADOR ] %s\n", node->val); break;
        case NODE_TERM:   printf("[ VALOR  ] %s\n", node->val); break;
        default:          printf("[ NODO   ] %s\n", node->val ? node->val : "Root");
    }

    printAST(node->left, level + 1);
    printAST(node->right, level + 1);
}

// --- Validación Semántica ---
void validateSemantics(Node* tableNode, Node* colListNode) {
    if (!tableNode) return;
    char* tableName = tableNode->val;

    // 1. Verificar Tabla
    int tableIndex = -1;
    for (int i = 0; db[i].tableName != NULL; i++) {
        if (strcasecmp(db[i].tableName, tableName) == 0) {
            tableIndex = i;
            break;
        }
    }

    if (tableIndex == -1) {
        printf("\n  [!] ERROR SEMANTICO: La tabla '%s' no existe.\n", tableName);
        return;
    }

    // 2. Verificar Columnas
    Node* current = colListNode;
    int errors = 0;

    // Caso especial SELECT *
    if (current && strcmp(current->val, "*") == 0) {
        printf("\n  [OK] SEMANTICA CORRECTA: Tabla '%s' validada con '*'.\n", tableName);
        return;
    }

    while (current) {
        Node* termNode = current->left;
        if (termNode && termNode->val) {
            char* colName = termNode->val;
            int found = 0;
            for (int j = 0; db[tableIndex].columns[j] != NULL; j++) {
                if (strcasecmp(db[tableIndex].columns[j], colName) == 0) {
                    found = 1;
                    break;
                }
            }
            if (!found) {
                printf("\n  [!] ERROR SEMANTICO: Columna '%s' no encontrada en tabla '%s'.\n", colName, tableName);
                errors++;
            }
        }
        current = current->right;
    }

    if (errors == 0) {
        printf("\n  [OK] SEMANTICA CORRECTA: Consulta valida sobre tabla '%s'.\n", tableName);
    }
}

void yyerror(const char *s) {
    fprintf(stderr, "\n  >>> ERROR SINTACTICO: %s\n", s);
    printf("SQL> ");
}