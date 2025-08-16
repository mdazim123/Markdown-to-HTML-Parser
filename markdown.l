%{
#include "markdown.tab.h"
#include <string.h>
%}

%%

"**"                { return BOLD_MARK; }
"*"                 { return ITALIC_MARK; }
"#"                 { return HEADER_MARK; }
"-"                 { return LIST_MARK; }
\n                  { return NEWLINE; }

[ \t]+              ;   /* ignore spaces */
[^*\n#-]+           { yylval.str = strdup(yytext); return TEXT; }

%%

int yywrap(void) { return 1; }
