# ☕ Bellacosa Mainframe — Meu primeiro COBOL CICS

**BM-CICS-LAB-001 | Academia de Padawans | IBM Z · z/OS · TSO/ISPF · SDSF · Enterprise COBOL · CICS TS**

> A extraordinária aventura do pequeno CPF que atravessou as entranhas de um mainframe.

**Autor:** Vagner Renato Bellacosa — [Bellacosa Mainframe](https://github.com/VagnerBellacosa)

## A missão Jedi

Criar uma transação online de quatro caracteres (`CPF1`) que recebe onze dígitos de um CPF, executa sua validação matemática em COBOL e devolve uma resposta ao terminal 3270.

Não utilizaremos Db2, VSAM nem mapsets BMS. Para enviar texto legível, a versão deste repositório utiliza o comando `SEND TEXT`, que requer suporte BMS padrão disposto na região.

```text
CPF1 52998224725
CPF OK
```

Um CPF com dígitos verificadores incorretos retorna:

```text
CPF1 12345678900
CPF INVALIDO
```

**Nível:** iniciante | **Duração estimada:** 90–120 minutos.

## Índice

- [Arquitetura](#arquitetura)
- [Estrutura do repositório](#estrutura-do-repositório)
- [Pré-requisitos](#pré-requisitos)
- [Laboratório passo a passo](#laboratório-passo-a-passo)
- [Testes](#testes)
- [Depuração e atualização](#depuração-e-atualização)
- [Diagnóstico](#diagnóstico)
- [Notas de versão](#notas-de-versão)
- [Referências](#referências)

## Arquitetura

```mermaid
flowchart TD
    A["Terminal 3270: CPF1 + CPF"] --> B["CICS: transação CPF1"]
    B --> C["Programa CPFPGM — RECEIVE"]
    C --> D["COBOL: formato, repetição e módulo 11"]
    D --> E["SEND TEXT — mensagem"]
    E --> F["RETURN — controle ao CICS"]
    E --> G["Terminal: CPF OK ou CPF INVALIDO"]
```

| Recurso | Nome | Finalidade |
|---|---|---|
| TRANSACTION | CPF1 | Aciona o programa inicial |
| PROGRAM | CPFPGM | Executa a validação |
| GROUP | BELLALAB | Agrupa recursos do laboratório |
| LIBRARY | BELLALIB | Alternativa dinâmica à DFHRPL |
| Fonte | CPFPGM | Programa Enterprise COBOL |
| JCL | CPFCOMP | Tradução integrada, compilação e Binder |

## Estrutura do repositório

```text
.
├── README.md
├── .gitattributes
├── .gitignore
├── src/
│   └── CPFPGM.cbl
├── jcl/
│   └── CPFCOMP.jcl
├── cics/
│   └── INSTALAR.txt
└── tests/
    ├── casos.csv
    └── test_cpf.py
```

- [CPFPGM.cbl](src/CPFPGM.cbl): programa fonte em formato fixo, ASCII e LF.
- [CPFCOMP.jcl](jcl/CPFCOMP.jcl): job de compilação e link-edição.
- [INSTALAR.txt](cics/INSTALAR.txt): roteiro de instalação interativa.
- [casos.csv](tests/casos.csv): casos de teste para homologação.
- [test_cpf.py](tests/test_cpf.py): modelo Python independente para verificar a regra matemática localmente.

## Pré-requisitos

- Acesso autorizado a uma região **CICS de desenvolvimento** já ativa, com terminal 3270 e BMS padrão ou completo.
- TSO/ISPF para editar e alocar datasets e SDSF para examinar os jobs.
- IBM Enterprise COBOL compatível com tradução CICS integrada, Language Environment e Binder.
- Permissões para compilar, gravar na LOAD e instalar recursos CICS; caso não possua acesso a CEDA/CEMT/CEDF, solicite auxílio ao administrador.
- Biblioteca de programas visível à região, por DFHRPL ou LIBRARY dinâmica.
- Opcional: Python 3 para executar o modelo de testes em seu computador.

Antes de criar recursos, confirme que os nomes dos exemplos estão disponíveis, sobretudo nas regiões compartilhadas com outros alunos. Este projeto não depende de um repositório GitHub específico nem de uma IDE.

## Laboratório passo a passo

### 1. Crie os datasets pelo ISPF 3.2

Substitua `PADAWAN` pelo seu HLQ autorizado.

| Dataset | DSNTYPE | RECFM | LRECL | BLKSIZE |
|---|---|---|---:|---:|
| PADAWAN.CICS.COBOL | LIBRARY | FB | 80 | 0 |
| PADAWAN.CICS.JCL | LIBRARY | FB | 80 | 0 |
| PADAWAN.CICS.COPY | LIBRARY | FB | 80 | 0 |
| PADAWAN.CICS.LOAD | LIBRARY | U | 0 | 32760 |

Use, por exemplo, 5 trilhas primárias e 5 secundárias para bibliotecas de texto e 10/5 para a LOAD, sujeito ao SMS local. Se houver padrões corporativos, utilize-os.

### 2. Carregue os fontes

| Arquivo local | Membro de destino |
|---|---|
| `src/CPFPGM.cbl` | `PADAWAN.CICS.COBOL(CPFPGM)` |
| `jcl/CPFCOMP.jcl` | `PADAWAN.CICS.JCL(CPFCOMP)` |

Transfira com o mecanismo de upload de texto aprovado pelo seu ambiente, convertendo ASCII/UTF-8 para o EBCDIC da instalação. Não transfira um arquivo de texto em modo binário direto para um membro MVS sem conversão. Preserve espaços à esquerda do COBOL (colunas 7 a 72), evite tabs e confirme o RECFM FB 80. No editor, utilize `NUM OFF`.

### 3. Ajuste o JCL antes de submeter

Edite o JOB statement, conta, classes JES e parâmetros de acordo com a instalação.

```jcl
//         SET USR=PADAWAN
//         SET COBHLQ=IGY.V6R4M0
//         SET CICSHLQ=CICS.TS
//         SET LEHLQ=CEE
```

Os nomes acima são exemplos; o CICS pode usar, por exemplo, um HLQ do tipo `CICSTSnn.CICS`. Consulte o catálogo local ou o programador de sistemas. Prefira a PROC corporativa aprovada, se disponível.

A etapa COBOL chama IGYCRCTL com a tradução integrada (`CICS,NODYNAM,RENT`), produzindo objeto na `&&OBJSET`. O Binder (IEWL) inclui primeiro a interface DFHELII, resolve referências nas bibliotecas CICS/LE e grava `CPFPGM` na LOAD. O Binder só é executado se a compilação terminar com RC até 4; investigue todo RC 4 antes da instalação.

### 4. Submeta e confira no SDSF

No editor ISPF, digite `SUB`. Em SDSF `ST`, identifique o job CPFJOB. O resultado desejado é:

```text
COBOL  RC=0000
LKED   RC=0000
```

Confira COBOL.SYSPRINT, LKED.SYSPRINT e JESYSMSG; verifique o membro CPFPGM na biblioteca LOAD por ISPF 3.4. Não prossiga com falha de compilação ou Binder.

### 5. Disponibilize a LOAD para o CICS

Se a biblioteca já estiver na DFHRPL, prossiga. Caso contrário, em ambiente autorizado, o administrador pode usar uma LIBRARY dinâmica:

```text
CEDA DEFINE LIBRARY(BELLALIB) GROUP(BELLALAB)
CEDA INSTALL LIBRARY(BELLALIB) GROUP(BELLALAB)
CEMT INQUIRE LIBRARY(BELLALIB)
```

Entre DEFINE e INSTALL, informe `DSNAME01=PADAWAN.CICS.LOAD` (adapte o HLQ). Não altere o JCL de inicialização de uma região compartilhada nem reinicie a região por conta própria.

### 6. Defina e instale os recursos

No terminal CICS:

```text
CEDA DEFINE PROGRAM(CPFPGM) GROUP(BELLALAB)
CEDA DEFINE TRANSACTION(CPF1) GROUP(BELLALAB)
```

Antes de instalar, complete as telas de definição: programa COBOL habilitado, CONCURRENCY=QUASIRENT, e transação com atributo PROGRAM=CPFPGM. Consulte o [roteiro completo](cics/INSTALAR.txt).

```text
CEDA INSTALL PROGRAM(CPFPGM) GROUP(BELLALAB)
CEDA INSTALL TRANSACTION(CPF1) GROUP(BELLALAB)
CEMT INQUIRE PROGRAM(CPFPGM)
CEMT INQUIRE TRANSACTION(CPF1)
```

O grupo permanece definido no CSD, mas a instalação automática em futuras inicializações depende do procedimento administrativo da região.

### 7. Execute a primeira transação

Pressione CLEAR, digite `CPF1 52998224725` e ENTER. O resultado esperado é `CPF OK`.

A entrada prevista é uma linha não formatada de 16 caracteres, incluindo o TRANSID e um espaço. Confirme no CEDF que o primeiro RECEIVE entrega essa representação no ambiente utilizado. Caso o terminal ou configuração entregue dados diferentes, adapte o parser à entrada realmente recebida.

## Testes

### Regra de negócio

1. Exigir a estrutura `CPF1␠99999999999`, em que o CPF contém somente 11 dígitos.
2. Rejeitar sequências com todos os dígitos iguais.
3. Para o primeiro verificador, multiplicar os nove dígitos por pesos de 10 a 2 e calcular o resto módulo 11.
4. Se o resto for 0 ou 1, o verificador é 0; nos demais casos, é 11 menos o resto.
5. Para o segundo, utilizar pesos de 11 a 2, incluindo o primeiro verificador calculado.
6. Comparar ambos com os últimos dois dígitos informados.

### Homologação manual no 3270

| Entrada | Saída esperada |
|---|---|
| CPF1 52998224725 | CPF OK |
| CPF1 11144477735 | CPF OK |
| CPF1 12345678900 | CPF INVALIDO |
| CPF1 52998224726 | CPF INVALIDO |
| CPF1 00000000000 | CPF INVALIDO |
| CPF1 ABCDEFGHIJK | CPF DEVE CONTER 11 DIGITOS |
| CPF1 123 | USO: CPF1 99999999999 |
| CPF1 | USO: CPF1 99999999999 |
| CPF1 529.982.247-25 | USO: CPF1 99999999999 |

O arquivo [casos.csv](tests/casos.csv) possui os 12 cenários do laboratório.

### Teste independente no computador

Da raiz do repositório:

```bash
python tests/test_cpf.py
```

O script usa somente a biblioteca padrão do Python. É um modelo de referência da regra, **não** um emulador de CICS nem teste do binário COBOL. Os cenários locais foram executados com sucesso durante a preparação do pacote.

> Use somente dados de teste. A validação aritmética não comprova cadastro, titularidade ou regularidade de um CPF e não deve ser usada como autenticação.

## Depuração e atualização

### CEDF

Em uma sessão de desenvolvimento autorizada, ative `CEDF`, pressione CLEAR e execute CPF1. Verifique antes/depois do RECEIVE e antes do SEND TEXT:

| Variável | Valor esperado para 52998224725 |
|---|---|
| WS-TAMANHO | 16 |
| WS-RESP | DFHRESP(NORMAL), após RECEIVE |
| WS-DV1 | 2 |
| WS-DV2 | 5 |
| WS-SOMA | 347, após o segundo cálculo |
| WS-RESTO | 6 |
| WS-MENSAGEM | CPF OK |

Finalize a execução e desative com `CEDF OFF`. CEDF acompanha comandos CICS, não todas as instruções COBOL.

### NEWCOPY

Altere a mensagem de sucesso, recompile e confira o Binder. Em seguida, se autorizado:

```text
CEMT SET PROGRAM(CPFPGM) NEWCOPY
```

Se houver utilização em andamento, observe o estado do programa e a política da instalação. PHASEIN pode ser alternativa quando aplicável.

## Diagnóstico

| Sintoma | Verificação inicial |
|---|---|
| JCL ERROR | JOB statement, nomes de datasets, JESJCL |
| RC 8 COBOL | Mensagens IGY/DFH em SYSPRINT |
| RC 8 Binder | Símbolos externos e bibliotecas LE/CICS |
| Transação desconhecida | Definição e instalação de CPF1 |
| APCT | PROGRAM CPFPGM, estado e biblioteca LOAD |
| ASRA | Exceção de execução, dump e CEDF |
| NOTAUTH | Permissões da instalação; não contorne controles |
| Entrada rejeitada | Examine comprimento, separador e dados no RECEIVE |
| Sem texto no terminal | Confirme BMS padrão, resultado RESP/RESP2 do SEND TEXT |
| Mensagem anterior | Verifique compilação, LOAD e NEWCOPY |

## Notas de versão

O pacote parte do código do laboratório publicado em nossa conversa, com ajustes técnicos para uso didático no GitHub:

- O envio passou de `EXEC CICS SEND` para `EXEC CICS SEND TEXT`, que formatará texto para o terminal sem criar mapset. Requer BMS padrão ou completo.
- O JCL explicita `NODYNAM` e `OBJECT`. Mantém `OFFSET` para diagnóstico e remove `LIST`, pois as duas opções são mutuamente exclusivas. `RENT` e `CICS` permanecem.
- A área de comentário do COBOL foi limitada à coluna 72.
- Foram adicionados casos de teste em CSV, um modelo Python e o roteiro separado de instalação.

**Limitação:** o pacote foi submetido a verificações estáticas de formato e a testes do modelo Python. Não houve acesso a uma região CICS nem compilação COBOL/Binder real. A execução no mainframe, o JCL local e as autorizações devem ser homologados pelo instrutor.

O repositório é material de estudo. Nenhuma licença de distribuição foi presumida; o autor poderá definir a licença antes de tornar o projeto público.

## Referências

- [IBM CICS TS — Integrated CICS translator](https://www.ibm.com/docs/en/cics-ts/6.x?topic=translator-using-integrated-cics)
- [IBM CICS TS — RECEIVE (3270 logical)](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-receive-3270-logical)
- [IBM CICS TS — The SEND TEXT command](https://www.ibm.com/docs/en/cics-ts/6.x?topic=output-send-text-command)
- [IBM Enterprise COBOL — OFFSET](https://www.ibm.com/docs/en/cobol-zos/6.4.0?topic=ecco-offset)
- [IBM CICS TS — Sample installation JCL](https://www.ibm.com/docs/en/cics-ts/6.x?topic=programs-sample-jcl-install-cobol-application)

---

☕ **Bellacosa Mainframe — Formando a próxima geração de mestres Jedi do Mainframe.**

O cachimbo ainda não caiu. Que a Força do Mainframe esteja com você!
