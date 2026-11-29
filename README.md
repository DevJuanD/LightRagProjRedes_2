# LightRAG Local — projeto acadêmico

Ambiente de IA local reproduzível com LightRAG, Ollama, Qwen 2.5 3B e Nomic Embed Text. Desenvolvido originalmente em uma VM NixOS e posteriormente instalado e consultado com sucesso no Windows via Docker Desktop. Não exige VMware ou NixOS para uso no Windows.

A distribuição inclui uma base de demonstração **já indexada** com cinco receitas fictícias de teste. A instalação inicial baixa imagens e modelos; após isso as consultas não precisam de API externa.

## Requisitos

- Windows: Docker Desktop iniciado, com backend WSL 2 e containers Linux; ou Linux/NixOS: Docker Engine e plugin Docker Compose.
- Git (se usar clone), ou extração do ZIP.
- Recomendado: 6–8 GB de RAM disponíveis para Docker, 4 ou mais CPUs lógicas, pelo menos 15 GB livres. A VM de 3 GB funcionou, com lentidão. A máquina Windows precisa de memória adicional para o sistema.
- Internet na instalação inicial. Não são necessárias chaves de API. As imagens estão fixadas por digest; os modelos usam tags (verifique os IDs em caso de mudanças).

## Windows — instalação

Abra o Docker Desktop e aguarde o motor iniciar. Abra PowerShell na pasta que contém `compose.yaml` e `install.ps1` (se o ZIP criou duas pastas com o mesmo nome, entre na interna).

```powershell
docker info
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

O script copia `.env.example` para `.env` somente se ainda não existir, baixa as imagens e modelos, restaura a base de demonstração em uma pasta vazia e inicia os serviços. Não sobrescreve uma base existente. A política de execução vale só para o processo criado; revise os scripts antes de usar.

## Linux / NixOS — instalação

```bash
bash install.sh
```

Caso o acesso ao daemon exija sudo, use `sudo bash install.sh` e também sudo nos demais comandos Docker; arquivos criados poderão pertencer ao root. O fragmento opcional `nixos/configuration.nix.example` deve ser mesclado à configuração existente, não substituí-la.

## Abrir e consultar

Abra http://127.0.0.1:9621/webui/ no computador que executa Docker. Na aba Documents deverá aparecer `5_Receitas_Simples_LightRAG.txt` como concluído. Não reimporte o documento se já estiver indexado. O TXT original fica em `documentos/`; ele não é automaticamente enviado à pasta de inputs, evitando uma nova indexação. Algumas funções de gerenciamento que exigem o original podem precisar de uma importação em outra base.

Na aba Retrieval, ajuste os parâmetros no navegador:

| Parâmetro | Valor |
|---|---|
| Query Mode | Naive |
| KG Top K | 5 |
| Chunk Top K | 3 |
| Max Entity Tokens | 500 |
| Max Relation Tokens | 500 |
| Max Total Tokens | 3000 |
| Additional Output Prompt | vazio |
| Ignore Global Prompt | desmarcado |
| Enable Rerank | desmarcado |
| Only Need Context / Prompt | desmarcados |
| Stream Response | desmarcado |

O servidor conserva `MAX_TOTAL_TOKENS=1800` conforme o ambiente original; o ajuste de 3000 foi usado no navegador durante os testes. A janela de contexto do Ollama é 4096 tokens, compartilhada com instruções e geração. O modo Mix usa o grafo, que pode conter relações imprecisas.

Perguntas sugeridas:

- Quantos ovos são utilizados no bolo de cenoura? 3 ovos.
- Qual a quantidade de cenoura? 250 g na receita 41.
- Qual a quantidade de suco de maracujá no mousse? 150 ml.
- Como preparar brigadeiro tradicional? Compare com o TXT.
- Quem foi o primeiro presidente do Brasil? No RAG, o esperado é reconhecer que não consta no material, sem inventar. Não há garantia absoluta contra alucinações.

## Iniciar / parar sem baixar novamente

Windows:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\start.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\stop.ps1
```

Linux:

```bash
bash start.sh
bash stop.sh
```

Não use `docker compose down -v` se quiser preservar os modelos. Dados indexados persistem em `data/rag_storage`, e os modelos em um volume Docker.

## Base de demonstração e restauração

O diretório `base-demo/rag_storage` contém o snapshot revisado do NixOS: 1 documento processado, 4 chunks (256 tokens, overlap 32), 25 entidades, 16 relações e vetores de dimensão 768. Foram retirados 7 registros de cache de consultas/keywords anteriores e arquivos de bloqueio; os 6 registros de extração vinculados aos chunks foram preservados. A base contém erros de extração conhecidos; por isso o modo recomendado é Naive. Não inclui os 257 MB de arquivos antigos de inputs nem credenciais ou modelos binários.

A restauração automática acontece antes de iniciar o LightRAG e somente se `data/rag_storage` estiver vazia ou contiver apenas `.gitkeep`. Se já existir base (inclusive uma base inicializada sem documentos), o instalador a preserva. Para restaurar manualmente, pare primeiro o LightRAG, renomeie a pasta atual para backup e execute o script correspondente:

```powershell
docker compose stop lightrag
Rename-Item .\data\rag_storage ("rag_storage_backup_" + (Get-Date -Format "yyyyMMdd_HHmmss"))
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\restaurar-base.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\start.ps1
```

```bash
docker compose stop lightrag
mv data/rag_storage "data/rag_storage_backup_$(date +%Y%m%d_%H%M%S)"
bash scripts/restaurar-base.sh
bash start.sh
```

Não mescle snapshots nem restaure com o servidor em execução. Para exportar outra base da VM original, use `scripts/exportar-base-vm.sh`; revise o conteúdo antes de compartilhar.

## Rede e segurança

Ollama executa apenas na rede interna `offline`, sem porta publicada, com cloud desativada. LightRAG utiliza `offline` para alcançar Ollama e `local-access` para permitir acesso pelo host, contornando o problema observado no Docker Desktop. A porta 9621 é publicada somente em `127.0.0.1`. **LightRAG pode realizar conexões externas pela rede local-access**; a arquitetura não garante isolamento completo de saída. Não há autenticação configurada; não publique a porta em `0.0.0.0` no host. Não compartilhe documentos confidenciais.

O serviço temporário `ollama-download` tem acesso à internet para baixar os modelos e é removido antes de iniciar o Ollama normal. Não execute os dois simultaneamente (volume compartilhado). Para comprovar funcionamento offline, desconecte a internet do host após a instalação e faça uma consulta nova; esse teste físico ainda não foi registrado.

## Diagnóstico

```bash
docker compose ps
docker compose logs --tail=50 lightrag
docker compose exec -T ollama ollama list
docker compose exec -T ollama ollama ps
docker stats --no-stream
docker port lightrag-academico-lightrag-1
```

Windows: se `docker info` falhar, abra Docker Desktop ou use `docker desktop start`. Verifique `docker desktop status`, WSL 2 e virtualização. Se a interface não abrir, confira `Test-NetConnection 127.0.0.1 -Port 9621` e se um túnel SSH anterior ocupa a porta. Não use `HOST=127.0.0.1` dentro do container; o servidor deve escutar `0.0.0.0` internamente, com publicação restrita no host.

## Resultados observados

| Consulta de bolo de cenoura | NixOS/VM | Windows/Docker Desktop |
|---|---:|---:|
| Tempo de resposta observado | 79,3 s | 49,5 s |
| Ingredientes e quantidades | 6/6 | 6/6 |
| Preparo | adicionou etapa de cozinhar cenoura | correto |
| Limitação | alucinação no preparo | numeração da receita incorreta |

Redução observada de 37,6% no tempo. Não se trata de benchmark controlado: perguntas e condições de execução diferem. O procedimento manual de restauração foi validado no Windows; a versão automatizada deste pacote foi verificada estaticamente, mas ainda precisa de uma instalação limpa real. Linux fora da VM e outras arquiteturas não foram testados.

## Publicar no GitHub

Crie um repositório vazio (privado inicialmente). Dentro da pasta do projeto, execute:

```bash
git init
git add .
git status
git commit -m "LightRAG local com base de demonstracao"
git branch -M main
git remote add origin URL_DO_REPOSITORIO
git push -u origin main
```

Confirme que `base-demo/rag_storage` e `documentos` estão entre os arquivos rastreados. O `.gitignore` exclui `.env`, dados de execução, backups, logs e arquivos grandes. O relatório acadêmico não está incluído, pois contém capturas do ambiente original que precisam ser revisadas antes de compartilhamento. As imagens Docker e modelos são baixados de seus respectivos distribuidores, não redistribuídos neste repositório.

Referências: [LightRAG](https://github.com/HKUDS/LightRAG), [Ollama](https://github.com/ollama/ollama), [Docker Compose](https://docs.docker.com/compose/).
