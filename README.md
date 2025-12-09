# Taller 2: Analizador Sintáctico y Semántico SQL (Flex + Bison)

**Asignatura:** Fundamentos de la Computación  
**Estudiantes:** Amir Benites, Rodrigo Tapia, Fabrisio Huayllas  
**Fecha:** 14 Diciembre 2025

## 📋 Descripción
Este proyecto implementa un compilador para un subconjunto del lenguaje SQL. Utiliza **Flex** para el análisis léxico y **Bison** para el análisis sintáctico. Además, incluye una **extensión semántica** escrita en C que simula una base de datos en memoria para validar la existencia de tablas y columnas antes de procesar la consulta.

### Características Principales
* **Soporte SQL:** `SELECT`, `INSERT`, `UPDATE`, `DELETE`.
* **Validación Semántica:** Verifica si las tablas existen y si las columnas pertenecen a dichas tablas.
* **Árbol AST:** Genera y visualiza el Árbol de Sintaxis Abstracta en consola.
* **Case Insensitive:** Reconoce `SeLeCt` igual que `SELECT`.
* **Modo Interactivo y por Archivos.**

---

## 🛠️ Requisitos del Sistema
Para compilar y ejecutar este proyecto se requiere:
* **GCC** (Compilador de C).
* **Flex** (o `win_flex` en Windows).
* **Bison** (o `win_bison` en Windows).
* Entorno sugerido: Windows (MinGW/WinLibs) o Linux (WSL/Ubuntu).

---

## 🚀 Instrucciones de Compilación

Siga estos pasos exactos en su terminal (PowerShell, CMD o Terminal de Linux).

```bash
# Generar parser
win_bison -d parser.y

# Generar lexer
win_flex lexer.l

# Compilar todo
gcc main.c parser.tab.c lex.yy.c -o Taller2_FC

# Ejecutar el taller (modo interactivo)
.\Taller2_FC.exe
```

---

## 🗄️ Base de Datos Simulada

El analizador utiliza una base de datos en memoria con las siguientes **3 tablas** predefinidas:

### Tabla `alumnus`
| Columna    | Descripción                  |
|------------|------------------------------|
| `nombre`   | Nombre del alumno            |
| `edad`     | Edad del alumno              |
| `promedio` | Promedio de calificaciones   |
| `rut`      | RUT del alumno               |

### Tabla `curso`
| Columna    | Descripción                  |
|------------|------------------------------|
| `sigla`    | Sigla del curso (ej: INF-101)|
| `nombre`   | Nombre del curso             |
| `creditos` | Cantidad de créditos         |

### Tabla `profesor`
| Columna    | Descripción                  |
|------------|------------------------------|
| `id`       | Identificador único          |
| `nombre`   | Nombre del profesor          |
| `depto`    | Departamento al que pertenece|

---

## 🧪 Ejecución de Pruebas

El proyecto incluye **5 archivos de prueba** que demuestran diferentes escenarios:

### Ejecutar pruebas desde archivo

Para ejecutar una prueba específica, use redirección de entrada:

```bash
# Windows PowerShell
Get-Content test1_valido.txt | .\Taller2_FC.exe

# Windows CMD
.\Taller2_FC.exe < test1_valido.txt

```

### Descripción de Archivos de Prueba

#### ✅ `test1_valido.txt` - SELECT con columnas específicas
```sql
SELECT nombre, edad FROM alumnus;
```
**Resultado esperado:** Análisis exitoso. Valida que las columnas `nombre` y `edad` existen en la tabla `alumnus`.

---

#### ✅ `test2_valido.txt` - SELECT con comodín y mayúsculas/minúsculas
```sql
SeLeCt * fRoM curso;
```
**Resultado esperado:** Análisis exitoso. Demuestra que el parser es **case-insensitive**.

---

#### ✅ `test3_valido.txt` - INSERT y DELETE con WHERE
```sql
INSERT INTO alumnus VALUES 'Juan', 21;
DELETE FROM curso WHERE creditos < 5;
```
**Resultado esperado:** Ambas consultas se procesan correctamente.

---

#### ❌ `test4_error_semantico.txt` - Error semántico (columnas inexistentes)
```sql
SELECT nota, asistencia FROM alumnus;
```
**Resultado esperado:** Error semántico. Las columnas `nota` y `asistencia` **no existen** en la tabla `alumnus`.

---

#### ❌ `test5_error_sintactico.txt` - Error sintáctico (falta FROM)
```sql
SELECT nombre WHERE edad > 10;
```
**Resultado esperado:** Error sintáctico. Falta la cláusula `FROM` obligatoria.

---

## 📊 Ejemplo de Salida

Al ejecutar `test1_valido.txt`, la salida será similar a:

```
  ==========================================
   ANALIZADOR SQL (Taller 2)                
  ==========================================
  Tablas: alumnus, curso, profesor          
  Escribe 'EXIT;' para salir o una consulta.
  ------------------------------------------
SQL> 
  --- Analisis Completado ---

  [OK] SEMANTICA CORRECTA: Consulta valida sobre tabla 'alumnus'.

  --- Visualizacion AST ---
[ QUERY  ] SELECT
  |-- [ LISTA  ]
  |   |-- [ VALOR  ] nombre
  |   |-- [ LISTA  ]
  |   |   |-- [ VALOR  ] edad
  |-- [ TABLA  ] alumnus

SQL> 
```

---

## 📁 Estructura del Proyecto

```
Taller2_FC/
├── ast.h                      # Definiciones del AST
├── lexer.l                    # Analizador léxico (Flex)
├── parser.y                   # Analizador sintáctico (Bison)
├── main.c                     # Programa principal y validación semántica
├── lex.yy.c                   # Generado por Flex
├── parser.tab.c               # Generado por Bison
├── parser.tab.h               # Generado por Bison
├── CMakeLists.txt             # Configuración CMake
├── test1_valido.txt           # Prueba: SELECT válido
├── test2_valido.txt           # Prueba: Case insensitive
├── test3_valido.txt           # Prueba: INSERT y DELETE
├── test4_error_semantico.txt  # Prueba: Error semántico
├── test5_error_sintactico.txt # Prueba: Error sintáctico
└── README.md                  # Este archivo
```

---

## 👥 Autores

- Amir Benites
- Rodrigo Tapia
- Fabrisio Huayllas
