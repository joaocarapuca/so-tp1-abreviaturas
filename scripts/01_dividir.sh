#!/bin/bash
ENTRADA="dados/frasesPublico10000.txt"
TREINO="dados/treino.txt"
TESTE="dados/teste.txt"

if [ ! -f "$ENTRADA" ]
then
echo "Erro: ficheiro $ENTRADA nao existe"
exit 1
fi

gawk -v treino="$TREINO" -v teste="$TESTE" '
NR%5==0 { print > teste }
NR%5!=0 { print > treino }
' "$ENTRADA"

echo "Linhas no corpus: $(wc -l < "$ENTRADA")"
echo "Linhas no treino: $(wc -l < "$TREINO")"
echo "Linhas no teste : $(wc -l < "$TESTE")"
