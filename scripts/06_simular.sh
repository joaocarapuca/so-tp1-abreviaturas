#!/bin/bash
# simula e compara as abordagens nos dados de teste

export LC_ALL=C.UTF-8
TESTE="dados/teste.txt"

if [ ! -f "$TESTE" ]
then
    echo "Erro: falta o dados/teste.txt, corre primeiro o 01_dividir.sh"
    exit 1
fi

# conta quantas palavras e caracteres tem o original	
gawk '
{
    $0 = tolower($0)
    gsub(/[^[:alpha:]]+/, " ")
    for (i = 1; i <= NF; i++) {
        if ($i != "") {
            n_pal++
            n_car_orig += length($i)
        }
    }
}
END {
    print "Palavras no teste:", n_pal
    print "Caracteres originais (sem espacos):", n_car_orig
}
' "$TESTE"

echo ""
echo "Metodo | Abreviaturas | Caract. pos-simulacao | Poupanca (%) | Colisoes"
echo "-------|--------------|----------------------|--------------|---------"

# correr simulacao para cada ficheiro de abreviaturas
for nome in "Contracao:resultados/abreviaturas_contracao.txt" \
            "Truncagem:resultados/abreviaturas_truncagem.txt" \
            "Metodo 3:resultados/abreviaturas_metodo3.txt"
do
    etiqueta="${nome%%:*}"
    dic="${nome#*:}"

    if [ ! -f "$dic" ]
    then
        echo "$etiqueta | falta dicionario ($dic)"
        continue
    fi

    gawk -v etiqueta="$etiqueta" '
    # ler dicionario: abreviatura <TAB> palavra
    NR == FNR {
        if ($0 != "") {
            split($0, partes, "\t")
            abr = partes[1]
            pal = partes[2]
            if (abr != "" && pal != "") {
                pal_para_abr[pal] = abr
                if (abr in abr_para_pal) {
                    colisoes++
                }
                abr_para_pal[abr] = pal
                n_dic++
            }
        }
        next
    }
    # simular no texto de teste
    {
        $0 = tolower($0)
        gsub(/[^[:alpha:]]+/, " ")
        for (i = 1; i <= NF; i++) {
            p = $i
            if (p == "") continue
            total_pal++
            car_orig += length(p)
            if (p in pal_para_abr) {
                cod = pal_para_abr[p]
                car_sim += length(cod)
                substituidas++
            } else {
                car_sim += length(p)
            }
        }
    }
    END {
        poup = (car_orig > 0) ? ((car_orig - car_sim) / car_orig) * 100 : 0
        printf "%-6s | %-12d | %-20d | %11.2f%% | %-8d\n",
               etiqueta, n_dic, car_sim, poup, colisoes + 0
    }
    ' "$dic" "$TESTE"
done
