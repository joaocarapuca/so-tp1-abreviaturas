#!/bin/bash
export LC_ALL=C.UTF-8
MIN_FREQ=3
MIN_LEN=4

if [ $# -ge 1 ]
then
    MIN_FREQ=$1
fi
if [ $# -ge 2 ]
then
    MIN_LEN=$2
fi

FREQ="resultados/freq_treino.txt"
SAIDA="resultados/abreviaturas_contracao.txt"

if [ ! -f "$FREQ" ]
then
    echo "Erro: execute primeiro 02_frequencias.sh"
    exit 1
fi

gawk -v minf="$MIN_FREQ" -v minl="$MIN_LEN" '
{
    if ($1 >= minf) {
        ordem[++n] = $2
        vocab[$2] = 1
    }
}
END {
    for (i = 1; i <= n; i++) {
        pal = ordem[i]
        if (length(pal) < minl)
            continue
        resto = substr(pal, 2)
        gsub(/[aeiouáàâãäéèêëíìîïóòôõöúùûü]/, "", resto)
        abr = substr(pal, 1, 1) resto
        if (length(abr) >= length(pal))
            continue
        if (abr in vocab)
            continue
        if (abr in usada)
            continue
        usada[abr] = pal
        print abr "\t" pal
    }
}
' "$FREQ" > "$SAIDA"

echo "Contracao: $(wc -l < "$SAIDA") abreviaturas geradas"
