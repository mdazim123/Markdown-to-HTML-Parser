%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void yyerror(const char *s);
int yylex(void);
%}

%union {
    char* str;
}

%token <str> TEXT
%token BOLD_MARK ITALIC_MARK HEADER_MARK LIST_MARK NEWLINE

/* All non-terminals that return strings */
%type <str> expression expressions paragraph list list_items list_item line header

%%

input:
    /* empty */
    | input line
;

line:
    header
    | paragraph
    | list
;

header:
    HEADER_MARK TEXT NEWLINE {
        printf("<h1>%s</h1>\n", $2);
        free($2);
    }
;

paragraph:
    expressions NEWLINE {
        printf("<p>%s</p>\n", $1);
        free($1);
    }
;

expressions:
    expression { $$ = $1; }
    | expressions expression {
        int len = strlen($1) + strlen($2) + 1;
        char *tmp = malloc(len);
        snprintf(tmp, len, "%s%s", $1, $2);
        free($1); free($2);
        $$ = tmp;
    }
;

list:
    list_items {
        printf("<ul>\n%s</ul>\n", $1);
        free($1);
    }
;

list_items:
    list_item
    | list_items list_item {
        int len = strlen($1) + strlen($2) + 1;
        char *tmp = malloc(len);
        snprintf(tmp, len, "%s%s", $1, $2);
        free($1); free($2);
        $$ = tmp;
    }
;

list_item:
    LIST_MARK TEXT NEWLINE {
        int len = strlen($2) + 20;
        $$ = malloc(len);
        snprintf($$, len, "<li>%s</li>\n", $2);
        free($2);
    }
;

expression:
    TEXT {
        $$ = strdup($1);
        free($1);
    }
    | BOLD_MARK expression BOLD_MARK {
        int len = strlen($2)+10;
        $$ = malloc(len);
        snprintf($$, len, "<b>%s</b>", $2);
        free($2);
    }
    | ITALIC_MARK expression ITALIC_MARK {
        int len = strlen($2)+10;
        $$ = malloc(len);
        snprintf($$, len, "<i>%s</i>", $2);
        free($2);
    }
;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Error: %s\n", s);
}

/* Add main() for Windows */
int main(void) {
    return yyparse();
}
