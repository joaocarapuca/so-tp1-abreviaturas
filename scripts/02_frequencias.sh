#!/bin/bash
# 02_frequencias.sh - Conta a frequencia de cada palavra do TREINO.
# Saida: resultados/freq_treino.txt (formato: frequencia palavra)
# Uso: ./scripts/02_frequencias.sh

export LC_ALL=C.UTF-8
TREINO="dados/treino.txt"
SAIDA="resultados/freq_treino.txt"

if [ ! -f "$TREINO" ]
then
echo "Erro: execute primeiro 01_dividir.sh"
exit 1
fi

gawk '
{
$0 = tolower($0)
gsub(/[^[:alpha:]]+/, " ")
for (i = 1; i <= NF; i++) {
    cont[$i]++
}
}
END {
for (p in cont) {
    print cont[p], p
}
}
' "$TREINO" | sort -gr > "$SAIDA"

echo "Palavras distintas no treino: $(wc -l < "$SAIDA")"
