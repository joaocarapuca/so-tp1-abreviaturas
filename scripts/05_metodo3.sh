#!/bin/bash
# prefixo e consoantes

export LC_ALL=C.UTF-8
MIN_FREQ=3
MIN_LEN=4

# se passar argumentos na linha de comando muda os valores.
if [ $# -ge 1 ]
then
    MIN_FREQ=$1
fi
if [ $# -ge 2 ]
then
    MIN_LEN=$2
fi

FREQ="resultados/freq_treino.txt"
SAIDA="resultados/abreviaturas_metodo3.txt"

if [ ! -f "$FREQ" ]
then
    echo "Erro: corre primeiro o 02_frequencias.sh"
    exit 1
fi

# ordenar do maior para o menor
gawk -v minf="$MIN_FREQ" '$1 >= minf { print $1 * length($2), $1, $2 }' "$FREQ" \
    | sort -gr > resultados/ganho_treino.txt

gawk -v minf="$MIN_FREQ" -v minl="$MIN_LEN" '
# ler o vocabulario valido do primeiro ficheiro
NR == FNR {
    if ($1 >= minf) vocab[$2] = 1
    next
}
# processar as palavras ja ordenadas
{
    pal = $3
    if (length(pal) < minl)
        next

    # tirar as vogais depois da primeira letra
    cons = substr(pal, 2)
    gsub(/[aeiouáàâãäéèêëíìîïóòôõöúùûü]/, "", cons)
    ult = substr(pal, length(pal), 1)

    # testar  abreviatura  1 ate ao tamanho da palavra - 1 |||prefixo normal||1a letra + consoantes||inicio + ultima letra

    for (L = 1; L < length(pal); L++) {
        c[1] = substr(pal, 1, L)                         
        c[2] = substr(pal, 1, 1) substr(cons, 1, L - 1)  
        c[3] = substr(pal, 1, L - 1) ult                 

        feito = 0
        for (j = 1; j <= 3; j++) {
            abr = c[j]
            if (length(abr) != L) continue
            if ((abr in vocab) || (abr in usada)) continue

            usada[abr] = pal
            print abr "\t" pal
            feito = 1
            break
        }
        if (feito) break
    }
}
' "$FREQ" resultados/ganho_treino.txt > "$SAIDA"

echo "Metodo 3: $(wc -l < "$SAIDA") abreviaturas geradas"
