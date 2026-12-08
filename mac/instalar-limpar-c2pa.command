#!/bin/bash
set -u

echo ""
echo "==================================================="
echo " Instalador: Limpar Content Credentials (C2PA) Mac"
echo "==================================================="
echo ""

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "[AVISO] FFmpeg ainda nao foi encontrado neste Mac."
  echo "O aplicativo sera criado mesmo assim, mas antes de usar"
  echo "voce precisa rodar no Terminal:"
  echo "    brew install ffmpeg"
  echo ""
fi

APP_PATH="$HOME/Desktop/Limpar C2PA.app"
TMP_SCRIPT="$(mktemp /tmp/limpar_c2pa.XXXXXX.applescript)"

cat <<'EOF' > "$TMP_SCRIPT"
on run
	display dialog "Como usar: arraste um ou mais vídeos (.mp4, .mov) em cima deste aplicativo." & return & return & "Para cada vídeo será criada uma cópia com \"_limpo\" no nome, na mesma pasta, sem recomprimir e sem perder qualidade." buttons {"OK"} default button "OK" with title "Limpar C2PA"
end run

on open droppedItems
	set argsList to ""
	repeat with itemRef in droppedItems
		set argsList to argsList & " " & quoted form of (POSIX path of itemRef)
	end repeat

	set shellScript to "
export PATH=\"/opt/homebrew/bin:/usr/local/bin:$PATH\"
if ! command -v ffmpeg >/dev/null 2>&1; then
  exit 2
fi
ok=0
pulado=0
falha=0
for entrada in" & argsList & "; do
  if [ -d \"$entrada\" ]; then
    pulado=$((pulado + 1))
    continue
  fi
  dir=\"$(dirname \"$entrada\")\"
  nome=\"$(basename \"$entrada\")\"
  base=\"${nome%.*}\"
  ext=\"${nome##*.}\"
  if [ \"$base\" = \"$nome\" ]; then
    pulado=$((pulado + 1))
    continue
  fi
  case \"$base\" in
    *_limpo)
      pulado=$((pulado + 1))
      continue
      ;;
  esac
  saida=\"${dir}/${base}_limpo.${ext}\"
  if [ -e \"$saida\" ]; then
    pulado=$((pulado + 1))
    continue
  fi
  if ffmpeg -hide_banner -loglevel error -n -i \"$entrada\" -map 0:v? -map 0:a? -c copy -map_metadata -1 -movflags +faststart \"$saida\"; then
    ok=$((ok + 1))
  else
    rm -f \"$saida\"
    falha=$((falha + 1))
  fi
done
echo \"${ok} limpo(s), ${pulado} pulado(s), ${falha} com falha.\"
"
	try
		set resultado to do shell script shellScript
		display notification resultado with title "Limpar C2PA"
	on error errMsg number errNum
		if errNum is 2 then
			display alert "FFmpeg não encontrado" message "Instale o FFmpeg uma única vez abrindo o Terminal e rodando:" & return & return & "brew install ffmpeg" as critical
		else
			display alert "Erro ao limpar vídeo" message errMsg as critical
		end if
	end try
end open
EOF

rm -rf "$APP_PATH"
if osacompile -o "$APP_PATH" "$TMP_SCRIPT"; then
  rm -f "$TMP_SCRIPT"
  echo "[OK] Aplicativo criado em:"
  echo "     $APP_PATH"
  echo ""
  echo "Agora e so arrastar seus videos em cima do 'Limpar C2PA.app' na Mesa!"
  echo ""
else
  rm -f "$TMP_SCRIPT"
  echo "[ERRO] Nao foi possivel criar o aplicativo."
  echo ""
fi

read -r -p "Pressione Enter para fechar..."
