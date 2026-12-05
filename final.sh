#!/bin/sh

echo " Digite o número da tarefa a ser executada"
echo "1 - Organizar diretorio, 2 - Criar diretorio Backup, 3 - Ver consumo de recursos por usuário"
read opcao

is_1_done=0

if [ "$opcao" -eq 1 ]; then
	echo "Digite o caminho absoluto do diretorio"
	read dir

	if [ -z "$dir" ]; then
		echo "nenhum diretório selecionado"
		exit 1
	fi

	if [ ! -d "$dir" ];then
       		echo "caminho informado não é um diretório"
		exit 1
	fi

	for arquivo in "$dir"/*; do

		[ -f "$arquivo" ] || continue

		extension="${arquivo##*.}"
	
		case "$extension" in
			'pdf')
				mkdir -p "$dir/PDF"
				mv "$arquivo" "$dir/PDF/"
			;;
			'jpg' | 'png')
				mkdir -p  "$dir/Imagens"
				mv "$arquivo" "$dir/Imagens"
			;;
			'txt')
				mkdir -p  "$dir/Textos"
				mv "$arquivo" "$dir/Textos/"				
			;;
			*)
				mkdir -p "$dir/Outros"
				mv "$arquivo" "$dir/Outros/"
			;;
		esac
	done
	is_1_done=1
fi

if [ "$is_1_done" -eq 1 ]; then
	echo "Deseja contar quantos elementos estão nas pastas?(s/n)"
	read resposta
	if [ "$resposta" =  "s" ]; then
		for pasta in PDF Imagens Textos Outros; do
			if [ -d "$dir/$pasta" ]; then
				quantidade=$(ls "$dir/$pasta" | wc -l)
				echo "$pasta : $quantidade arquivos"
			else
				echo "$pasta : 0 arquivos"
			fi
		done
	fi

	echo "Deseja ver o tamanho dos arquivos em ordem decrescente de tamanho?(s/n)"
	read resposta

	if [ "$resposta" = "s" ];then
		for pasta in PDF Imagens Textos Outros;do
			if [ -d "$dir/$pasta" ]; then
				echo "===$pasta==="
			       	ls -lhS "$dir/$pasta"
			fi
		done
	fi
fi


if [ "$opcao" -eq "2" ]; then
	echo "Informe o diretório origem"
	read origem

	echo "informe o diretório destino"
	read destino
	
	echo "informe o nome do relatório"
	read relatorio

	if [ ! -d "$origem" ];then
		echo "Diretório origem inválido"
		exit 1
	elif [ ! -d "$destino" ];then
		echo "Diretório destino inválido"
	       exit 1
       elif [ -z "$relatorio" ];then
       		echo "informe um nome para o relatorio"
		exit 1
	fi
	
	echo "===== Relatorio de mudanças =====" > "$destino/$relatorio"
	
	for elements in "$origem"/*; do
		[ -e "$elements" ] || continue

		nome=$(basename "$elements")
		dono=$(stat -c "%U" "$elements")
		data=$(stat -c "%w" "$elements")

		if [ -d "$elements" ];then
			motivo="não da pra copiar, pois é um diretório"
			echo "$nome | $data | $dono | $motivo" >> "$destino/$relatorio"
		elif [ ! -r "$elements" ]; then
			motivo="sem permissão de leitura para copiar"
 			echo "$nome | $data | $dono | $motivo" >> "$destino/$relatorio"
		else
			cp "$elements" "$destino"
			motivo="Copiado com sucesso"
			echo "$nome | $data | $dono | $motivo" >> "$destino/$relatorio"
		fi
	done

	echo "Relatório criado em $destino/$relatorio"
fi

if [ "$opcao" -eq "3" ];then
	
	echo "==== Consumo por Usuário =====" > log_usuario
	for usuario in $(cut -d: -f1 /etc/passwd);do
		home=$(getent passwd "$usuario" | cut -d: -f6)
		grupo=$(id -gn "$usuario")
		ram=$(ps -u "$usuario" -o rss= 2>/dev/null | awk '{sum += $1} END {printf "%d KB", sum + 0}')
		if [ -d "$home" ];then
			disco=$(du -sh "$home" 2>/dev/null | cut -f1)
		fi
		processos=$(ps -u "$usuario" -o pid= 2>/dev/null | wc -l)
		echo "$usuario | $grupo | $ram | $disco | $processos" >> log_usuario
	done
	
	echo "Informações salvas em log_usuario"
fi

exit 0
