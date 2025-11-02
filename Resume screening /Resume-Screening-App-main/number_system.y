%{
    #include <stdio.h>
    #include <stdlib.h>
    #include <string.h>
    
    void convert(char *input, int base);
    int yylex();
    int yyerror(const char *s);
    %}
    
    %union {
        char *str;
    }
    
    %token <str> BINARY OCTAL DECIMAL HEXADECIMAL
    %token EOL
    
    %%
    input:
        number EOL { /* done */ }
        ;
    
    number:
        BINARY      { convert($1, 2); free($1); }
      | OCTAL       { convert($1, 8); free($1); }
      | DECIMAL     { convert($1, 10); free($1); }
      | HEXADECIMAL { convert($1, 16); free($1); }
      ;
    %%
    
    void convert(char *input, int base) {
        int value;
    
        if (base == 2)
            value = (int)strtol(input + 2, NULL, 2); // skip "0b"
        else if (base == 8)
            value = (int)strtol(input, NULL, 8);
        else if (base == 10)
            value = atoi(input);
        else if (base == 16)
            value = (int)strtol(input + 2, NULL, 16); // skip "0x"
    
        printf("\n=== Converted ===\n");
        printf("Decimal     : %d\n", value);
        printf("Binary      : 0b");
    
        for (int i = sizeof(int) * 8 - 1, started = 0; i >= 0; i--) {
            int bit = (value >> i) & 1;
            if (bit || started || i == 0) {
                printf("%d", bit);
                started = 1;
            }
        }
        printf("\nOctal       : 0%o\n", value);
        printf("Hexadecimal : 0x%X\n", value);
    }
    
    int main() {
        printf("Enter a number (e.g., 0b1010, 075, 255, 0xFF), then press Enter:\n> ");
        return yyparse();
    }
    
    int yyerror(const char *s) {
        fprintf(stderr, "Error: %s\n", s);
        return 0;
    }
    