#!/bin/sh
# ============================================================
#  meucoracao.sh - Gestor de Ficheiros em Shell
#  Autor  : Edvanio Tuzolana
#  GitHub : https://github.com/EdvanioTuzolana
#  Versao : 3.0
#  Licenca: MIT
# ============================================================

# --- VARIAVEIS GLOBAIS --------------------------------------
RELATORIO="$HOME/relatorio_sessao.txt"
DONO="Edvanio Tuzolana"
VERSAO="3.0"
SCRIPT_PATH="$0"
user="Edvanio"

# --- CORES (codigos ANSI) -----------------------------------
VERDE="\033[0;32m"
VERMELHO="\033[0;31m"
AMARELO="\033[1;33m"
AZUL="\033[0;34m"
RESET="\033[0m"

# --- FUNCOES DE APOIO ---------------------------------------

registar() {
    printf '[ %s ] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$1" >> "$RELATORIO"
}

erro() {
    printf "${VERMELHO}[ERRO] %s${RESET}\n" "$1"
    registar "ERRO: $1"
}

sucesso() {
    printf "${VERDE}[OK] %s${RESET}\n" "$1"
    registar "OK: $1"
}

# Confere se $F foi escrito e se e um ficheiro normal
verificar() {
    if [ -z "$F" ]; then
        erro "Nenhum ficheiro especificado."
        return 1
    fi
    if [ ! -f "$F" ]; then
        erro "Ficheiro '$F' nao existe."
        return 1
    fi
    return 0
}

# Confere se $F existe (ficheiro OU pasta)
verificar_existe() {
    if [ -z "$F" ]; then
        erro "Nada especificado."
        return 1
    fi
    if [ ! -e "$F" ]; then
        erro "'$F' nao existe."
        return 1
    fi
    return 0
}

pausar() {
    printf "\nPrima ENTER para continuar..."
    read -r _
}

# Mostra o cabecalho UMA vez (sem ciclo infinito)
Autor() {
    clear
    printf "${AZUL}============================================================${RESET}\n"
    printf "${VERDE}        == Gestor de Ficheiros - meucoracao.sh ==${RESET}\n"
    printf "        Eu adoro brincar com codigos\n"
    printf "${AZUL}============================================================${RESET}\n"
    printf " Utilizador : ${AMARELO}%s${RESET}\n" "$user"
    printf " Data/Hora  : %s\n" "$(date)"
    printf " Versao     : %s  |  Desenvolvido por: %s\n" "$VERSAO" "$DONO"
    printf "${AZUL}============================================================${RESET}\n\n"
}

_aplicar_permissoes_script() {
    chmod 755 "$SCRIPT_PATH" 2>/dev/null
    registar "Permissoes do script aplicadas: 755"
}

# --- FUNCOES PRINCIPAIS -------------------------------------

Listar() {
    printf "${AMARELO}--- Listar Ficheiros ---${RESET}\n"
    printf " Pasta actual: %s\n\n" "$(pwd)"
    ls -l
    registar "Listou: $(pwd)"
    pausar
}

Entrar() {
    printf "${AMARELO}--- Entrar numa Pasta ---${RESET}\n"
    ls -d */ 2>/dev/null
    printf "\n Nome da pasta: "
    read -r P
    if [ -d "$P" ]; then
        cd "$P" && sucesso "Entrou em '$P'." || erro "Nao foi possivel entrar."
    else
        erro "Pasta '$P' nao existe."
    fi
    pausar
}

voltar() {
    cd .. && sucesso "Subiu para: $(pwd)"
    pausar
}

Criar() {
    printf "${AMARELO}--- Criar Ficheiro ou Pasta ---${RESET}\n"
    printf " 1. Ficheiro\n"
    printf " 2. Pasta\n"
    printf " Escolha: "
    read -r R
    case "$R" in
        1|ficheiro)
            printf " Nome do ficheiro: "
            read -r F
            if [ -z "$F" ]; then
                erro "Nome nao pode estar vazio."
            else
                printf " Vazio ou com conteudo? (vazio/conteudo): "
                read -r OP
                if [ "$OP" = "vazio" ]; then
                    touch "$F" && sucesso "Ficheiro '$F' criado vazio."
                elif [ "$OP" = "conteudo" ]; then
                    printf " Escreva o conteudo: "
                    read -r c
                    echo "$c" > "$F" && sucesso "Ficheiro '$F' criado com conteudo."
                else
                    erro "Opcao invalida."
                fi
            fi
            ;;
        2|pasta)
            printf " Nome da pasta: "
            read -r P
            if [ -z "$P" ]; then
                erro "Nome nao pode estar vazio."
            else
                mkdir -p "$P" && sucesso "Pasta '$P' criada." || erro "Falha ao criar pasta."
            fi
            ;;
        *)
            erro "Opcao invalida."
            ;;
    esac
    pausar
}

Exibir() {
    printf "${AMARELO}--- Exibir Ficheiro ---${RESET}\n"
    printf " Nome do ficheiro: "
    read -r F
    verificar || { pausar; return; }
    printf "\n${AZUL}--- Conteudo de '%s' ---${RESET}\n" "$F"
    cat "$F"
    printf "\n Total de linhas: %s\n" "$(wc -l < "$F")"
    registar "Exibiu: $F"
    pausar
}

Renomear() {
    printf "${AMARELO}--- Renomear Ficheiro ---${RESET}\n"
    ls -1
    printf "\n Nome actual: "
    read -r F
    verificar_existe || { pausar; return; }
    printf " Novo nome: "
    read -r NV
    if [ -z "$NV" ]; then
        erro "Nome novo nao pode estar vazio."
    else
        mv "$F" "$NV" && sucesso "Renomeado '$F' para '$NV'" || erro "Falha ao renomear."
    fi
    pausar
}

Copiar() {
    printf "${AMARELO}--- Copiar Ficheiro ---${RESET}\n"
    ls -1
    printf "\n Ficheiro a copiar: "
    read -r F
    verificar || { pausar; return; }
    printf " Copiar para (nome ou pasta): "
    read -r DEST
    if [ -z "$DEST" ]; then
        erro "Destino vazio."
    else
        cp "$F" "$DEST" && sucesso "Copiado '$F' para '$DEST'" || erro "Falha ao copiar."
    fi
    pausar
}

Mover() {
    printf "${AMARELO}--- Mover Ficheiro ---${RESET}\n"
    ls -1
    printf "\n Ficheiro a mover: "
    read -r F
    verificar_existe || { pausar; return; }
    printf " Mover para (pasta): "
    read -r DEST
    if [ -d "$DEST" ]; then
        mv "$F" "$DEST" && sucesso "Movido '$F' para '$DEST'" || erro "Falha ao mover."
    else
        erro "A pasta '$DEST' nao existe."
    fi
    pausar
}

Remover() {
    printf "${VERMELHO}--- Eliminar Ficheiro ou Pasta ---${RESET}\n"
    ls -1
    printf "\n Nome a eliminar: "
    read -r F
    verificar_existe || { pausar; return; }
    printf " Tem a certeza? (sim/nao): "
    read -r R
    if [ "$R" = "sim" ]; then
        if [ -d "$F" ]; then
            rm -r "$F" && sucesso "Pasta '$F' eliminada." || erro "Falha ao eliminar."
        else
            rm "$F" && sucesso "Ficheiro '$F' eliminado." || erro "Falha ao eliminar."
        fi
    else
        printf " Operacao cancelada.\n"
    fi
    pausar
}

Pesquisar() {
    printf "${AMARELO}--- Pesquisar Ficheiro ---${RESET}\n"
    printf " Nome (ou parte do nome): "
    read -r F
    if [ -z "$F" ]; then
        erro "Escreva algo para pesquisar."
        pausar
        return
    fi
    printf " A pesquisar...\n"
    RESULTADO=$(find . -name "*$F*" 2>/dev/null)
    if [ -z "$RESULTADO" ]; then
        erro "Nenhum ficheiro encontrado com '$F'."
    else
        sucesso "Encontrado(s):"
        echo "$RESULTADO"
    fi
    pausar
}

Comparar() {
    printf "${AMARELO}--- Comparar Ficheiros ---${RESET}\n"
    printf " Ficheiro 1: "
    read -r A
    if [ ! -f "$A" ]; then
        erro "Ficheiro '$A' nao existe."
        pausar
        return
    fi
    printf " Ficheiro 2: "
    read -r B
    if [ ! -f "$B" ]; then
        erro "Ficheiro '$B' nao existe."
        pausar
        return
    fi
    if diff "$A" "$B" > diff_resultado.txt; then
        sucesso "Os ficheiros sao identicos."
        rm -f diff_resultado.txt
    else
        printf "${AMARELO} Diferencas encontradas:${RESET}\n"
        cat diff_resultado.txt
        sucesso "Resultado guardado em: diff_resultado.txt"
        registar "Comparou: $A vs $B"
    fi
    pausar
}

Executar() {
    printf "${AMARELO}--- Executar Ficheiro ---${RESET}\n"
    printf " Nome do ficheiro: "
    read -r F
    verificar || { pausar; return; }
    printf " Tipo (shell/c/python): "
    read -r T
    case "$T" in
        shell)
            sh "$F" || erro "Falha ao executar."
            registar "Executou shell: $F"
            ;;
        c)
            if gcc "$F" -o saida_temp; then
                ./saida_temp
                registar "Compilou e executou C: $F"
            else
                erro "Falha ao compilar."
            fi
            rm -f saida_temp
            ;;
        python)
            python3 "$F" || erro "Falha ao executar Python."
            registar "Executou Python: $F"
            ;;
        *)
            erro "Tipo invalido. Use: shell, c ou python"
            ;;
    esac
    pausar
}

Alterar_data() {
    printf "${AMARELO}--- Modificar Data do Ficheiro ---${RESET}\n"
    printf " Nome do ficheiro: "
    read -r F
    verificar || { pausar; return; }
    printf " Formato: AAAAMMDDHHMM (ex: 202506121430)\n"
    printf " Data e hora: "
    read -r datahora
    if touch -t "$datahora" "$F"; then
        sucesso "Data modificada."
        ls -l "$F"
        registar "Modificou data: $F -> $datahora"
    else
        erro "Formato invalido."
    fi
    pausar
}

Permissao() {
    printf "${AMARELO}--- Permissoes ---${RESET}\n"
    printf " Nome do ficheiro: "
    read -r F
    verificar || { pausar; return; }
    printf "\n 1. Ver permissao actual\n"
    printf " 2. Dar permissao\n"
    printf " 3. Mudar permissao (modo avancado)\n"
    printf " Escolha: "
    read -r N
    case "$N" in
        1)
            ls -l "$F"
            registar "Viu permissao: $F"
            ;;
        2)
            printf " 1. Executar (+x)\n"
            printf " 2. Escrever (+w)\n"
            printf " 3. Ler (+r)\n"
            printf " 4. Todas (777)\n"
            printf " Escolha: "
            read -r p
            case "$p" in
                1) chmod +x "$F" && sucesso "+x aplicado." ;;
                2) chmod +w "$F" && sucesso "+w aplicado." ;;
                3) chmod +r "$F" && sucesso "+r aplicado." ;;
                4) chmod 777 "$F" && sucesso "777 aplicado." ;;
                *) erro "Opcao invalida." ;;
            esac
            ;;
        3)
            printf " Formato: 3 digitos (ex: 755 = dono:7 grupo:5 outros:5)\n"
            printf " Permissao: "
            read -r perm
            chmod "$perm" "$F" && sucesso "Permissao $perm aplicada." || erro "Falha."
            ;;
        *)
            erro "Opcao invalida."
            ;;
    esac
    pausar
}

sair() {
    printf "${VERDE} Ate logo, %s!${RESET}\n" "$user"
    registar "Utilizador saiu: $user"
    registar "=== Sessao terminada: $(date) ==="
    if [ -f "$RELATORIO" ]; then
        TAR_FILE="$HOME/relatorio_$(date +%Y%m%d_%H%M%S).tar.gz"
        if tar -czf "$TAR_FILE" -C "$HOME" relatorio_sessao.txt 2>/dev/null; then
            printf "${VERDE}[OK] Relatorio guardado em: %s${RESET}\n" "$TAR_FILE"
        else
            printf "${AMARELO} Aviso: nao foi possivel guardar o relatorio.${RESET}\n"
        fi
        printf "\n${AZUL}======================================${RESET}\n"
        printf "${AMARELO}  RELATORIO DA SESSAO${RESET}\n"
        printf "${AZUL}======================================${RESET}\n"
        cat "$RELATORIO"
        printf "${AZUL}======================================${RESET}\n"
    fi
    exit 0
}

# --- MENU PRINCIPAL -----------------------------------------

menu() {
    while true; do
        Autor
        printf " Pasta actual: %s\n\n" "$(pwd)"
        printf "  1. Listar ficheiros\n"
        printf "  2. Entrar numa pasta\n"
        printf "  3. Voltar (pasta de cima)\n"
        printf "  4. Criar ficheiro/pasta\n"
        printf "  5. Exibir ficheiro\n"
        printf "  6. Renomear\n"
        printf "  7. Copiar\n"
        printf "  8. Mover\n"
        printf "  9. Eliminar\n"
        printf " 10. Pesquisar\n"
        printf " 11. Comparar dois ficheiros\n"
        printf " 12. Executar (shell/c/python)\n"
        printf " 13. Modificar data\n"
        printf " 14. Permissoes\n"
        printf "  0. Sair\n\n"
        printf " Escolha: "
        read -r op
        case "$op" in
            1)  Listar ;;
            2)  Entrar ;;
            3)  voltar ;;
            4)  Criar ;;
            5)  Exibir ;;
            6)  Renomear ;;
            7)  Copiar ;;
            8)  Mover ;;
            9)  Remover ;;
            10) Pesquisar ;;
            11) Comparar ;;
            12) Executar ;;
            13) Alterar_data ;;
            14) Permissao ;;
            0|sair) sair ;;
            *)  erro "Opcao invalida."; pausar ;;
        esac
    done
}

# --- ARRANQUE -----------------------------------------------
_aplicar_permissoes_script
registar "=== Sessao iniciada: $(date) ==="
menu
