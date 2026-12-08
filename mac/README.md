# premiere-c2pa-fix (macOS)

Versão para **Mac** da ferramenta de arrastar e soltar para remover metadados **Content Credentials (C2PA)** de vídeos gerados por IA, destravando exportações do **Premiere Pro** e **Media Encoder** paradas em **"Validating ingredients" 100%**.

## 1. Pré-requisito (instalar o FFmpeg uma única vez)

Abra o **Terminal** do Mac e rode:

```bash
brew install ffmpeg
```

> Não tem o Homebrew (`brew`) instalado? Instale primeiro com o comando oficial em [brew.sh](https://brew.sh):
> ```bash
> /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
> ```

---

## 2. Como criar o aplicativo no Mac

1. Dê dois cliques no arquivo **`instalar-limpar-c2pa.command`**.
2. Ele vai criar automaticamente o aplicativo **`Limpar C2PA.app`** na sua **Mesa (Desktop)**.
3. Depois disso, basta **arrastar um ou mais vídeos em cima do `Limpar C2PA.app`** (você pode até fixá-lo no Dock).
4. Para cada vídeo, será criada uma cópia com `_limpo` no nome, na mesma pasta, sem recomprimir e sem perder qualidade.

---

## 3. E se o Mac impedir o `.command` de iniciar?

Como esse arquivo foi criado fora da App Store (ou copiado do Windows/nuvem), o macOS pode bloquear a abertura por segurança ou falta de permissão de execução. Veja como resolver cada caso:

### Caso A: "Não pode ser aberto porque é de um desenvolvedor não identificado" (ou aviso de segurança)
1. **Não** dê dois cliques direto.
2. Segure a tecla **Control** (`Ctrl`) e clique em cima de `instalar-limpar-c2pa.command` (ou clique com o botão direito) → escolha **Abrir**.
3. Se ainda bloquear, vá em **Ajustes do Sistema** → **Privacidade e Segurança**, role até o final e clique em **Abrir Mesmo Assim** ao lado do aviso do arquivo.

### Caso B: "O arquivo não pôde ser executado porque você não tem privilégios de acesso suficientes"
Isso acontece quando o arquivo foi copiado do Windows ou de um pendrive e perdeu a permissão de execução do Mac. Para liberar:
1. Abra o **Terminal** no Mac.
2. Digite `chmod +x ` (com um espaço no final, **sem apertar Enter**).
3. Arraste o arquivo `instalar-limpar-c2pa.command` para dentro da janela do Terminal e aperte **Enter**.
4. (Opcional, se o Mac ainda acusar bloqueio de quarentena): digite `xattr -cr ` (com espaço), arraste o arquivo para o Terminal e aperte **Enter**.
5. Agora dê dois cliques normalmente no `instalar-limpar-c2pa.command` (ou rode ele direto no Terminal arrastando o arquivo para lá e apertando Enter).

---

## 4. Como usar no dia a dia

- Arraste um ou mais vídeos (`.mp4`, `.mov`) em cima do **`Limpar C2PA.app`** na Mesa.
- Quando terminar, aparece uma notificação do macOS no canto da tela com o resumo (`OK`, `PULADO`, `FALHA`).
- O arquivo original **não é alterado**.

## Comando usado por baixo

```bash
ffmpeg -i entrada.mp4 -map 0:v? -map 0:a? -c copy -map_metadata -1 -movflags +faststart saida_limpo.mp4
```
