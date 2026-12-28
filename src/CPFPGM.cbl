       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPFPGM.
      *===============================================================*
      * BELLACOSA MAINFRAME                                            *
      * LABORATORIO BM-CICS-LAB-001                                    *
      * TRANSACAO : CPF1                                               *
      * PROGRAMA  : CPFPGM                                             *
      * OBJETIVO  : RECEBER E VALIDAR UM CPF VIA CICS                   
      *===============================================================*
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.

       01  WS-ENTRADA.
           05 WS-TRANSID         PIC X(04).
           05 WS-SEPARADOR       PIC X.
           05 WS-CPF             PIC X(11).
           05 WS-COMPLEMENTO     PIC X(64).

       01  WS-CPF-TABELA REDEFINES WS-ENTRADA.
           05 FILLER             PIC X(05).
           05 WS-DIGITO          PIC 9 OCCURS 11 TIMES.
           05 FILLER             PIC X(64).

       01  WS-TAMANHO            PIC S9(4) COMP VALUE 80.
       01  WS-MAXIMO             PIC S9(4) COMP VALUE 80.
       01  WS-TAM-MSG            PIC S9(4) COMP VALUE 0.

       01  WS-RESP               PIC S9(8) COMP VALUE 0.
       01  WS-RESP2              PIC S9(8) COMP VALUE 0.

       01  WS-MENSAGEM           PIC X(80).
       01  WS-INDICE             PIC S9(4) COMP.
       01  WS-PESO               PIC S9(4) COMP.
       01  WS-SOMA               PIC S9(8) COMP.
       01  WS-RESTO              PIC S9(4) COMP.
       01  WS-DV1                PIC 9.
       01  WS-DV2                PIC 9.

       01  WS-REPETIDO           PIC X.
           88 CPF-REPETIDO       VALUE 'S'.

       01  WS-VALIDACAO          PIC X.
           88 CPF-VALIDO         VALUE 'S'.
           88 CPF-INVALIDO       VALUE 'N'.

       PROCEDURE DIVISION.

       0000-PRINCIPAL.

           PERFORM 1000-INICIALIZAR
           PERFORM 2000-RECEBER

           IF WS-RESP = DFHRESP(NORMAL)
               PERFORM 3000-VALIDAR-ENTRADA

               IF CPF-VALIDO
                   PERFORM 4000-VALIDAR-CPF
               END-IF

               IF CPF-VALIDO
                   MOVE 'CPF OK' TO WS-MENSAGEM
               END-IF
           END-IF

           PERFORM 5000-ENVIAR

           EXEC CICS RETURN
           END-EXEC.

       1000-INICIALIZAR.

           MOVE SPACES TO WS-ENTRADA
                          WS-MENSAGEM

           MOVE 80 TO WS-TAMANHO
                      WS-MAXIMO

           MOVE ZERO TO WS-RESP
                        WS-RESP2
                        WS-SOMA
                        WS-RESTO
                        WS-DV1
                        WS-DV2

           MOVE 'N' TO WS-REPETIDO
           SET CPF-INVALIDO TO TRUE.

       2000-RECEBER.

           EXEC CICS RECEIVE
                INTO(WS-ENTRADA)
                LENGTH(WS-TAMANHO)
                MAXLENGTH(WS-MAXIMO)
                RESP(WS-RESP)
                RESP2(WS-RESP2)
           END-EXEC

           IF WS-RESP NOT = DFHRESP(NORMAL)
               MOVE 'ERRO NA RECEPCAO DOS DADOS'
                 TO WS-MENSAGEM
           END-IF.

       3000-VALIDAR-ENTRADA.

           SET CPF-INVALIDO TO TRUE

           EVALUATE TRUE

               WHEN WS-TAMANHO NOT = 16
                   MOVE 'USO: CPF1 99999999999'
                     TO WS-MENSAGEM

               WHEN WS-TRANSID NOT = 'CPF1'
                   MOVE 'TRANSACAO INVALIDA'
                     TO WS-MENSAGEM

               WHEN WS-SEPARADOR NOT = SPACE
                   MOVE 'INFORME UM ESPACO APOS CPF1'
                     TO WS-MENSAGEM

               WHEN WS-CPF IS NOT NUMERIC
                   MOVE 'CPF DEVE CONTER 11 DIGITOS'
                     TO WS-MENSAGEM

               WHEN OTHER
                   SET CPF-VALIDO TO TRUE

           END-EVALUATE.

       4000-VALIDAR-CPF.

           PERFORM 4100-VERIFICAR-REPETICAO

           IF CPF-REPETIDO
               SET CPF-INVALIDO TO TRUE
               MOVE 'CPF INVALIDO' TO WS-MENSAGEM
           ELSE
               PERFORM 4200-CALCULAR-DV1
               PERFORM 4300-CALCULAR-DV2

               IF WS-DV1 NOT = WS-DIGITO(10)
                   OR WS-DV2 NOT = WS-DIGITO(11)

                   SET CPF-INVALIDO TO TRUE
                   MOVE 'CPF INVALIDO' TO WS-MENSAGEM

               ELSE
                   SET CPF-VALIDO TO TRUE
               END-IF
           END-IF.

       4100-VERIFICAR-REPETICAO.

           MOVE 'S' TO WS-REPETIDO

           PERFORM VARYING WS-INDICE FROM 2 BY 1
               UNTIL WS-INDICE > 11

               IF WS-DIGITO(WS-INDICE)
                   NOT = WS-DIGITO(1)

                   MOVE 'N' TO WS-REPETIDO
               END-IF

           END-PERFORM.

       4200-CALCULAR-DV1.

           MOVE ZERO TO WS-SOMA
           MOVE 10 TO WS-PESO

           PERFORM VARYING WS-INDICE FROM 1 BY 1
               UNTIL WS-INDICE > 9

               COMPUTE WS-SOMA = WS-SOMA +
                   (WS-DIGITO(WS-INDICE) * WS-PESO)

               SUBTRACT 1 FROM WS-PESO

           END-PERFORM

           COMPUTE WS-RESTO =
               FUNCTION MOD(WS-SOMA, 11)

           IF WS-RESTO < 2
               MOVE ZERO TO WS-DV1
           ELSE
               COMPUTE WS-DV1 = 11 - WS-RESTO
           END-IF.

       4300-CALCULAR-DV2.

           MOVE ZERO TO WS-SOMA
           MOVE 11 TO WS-PESO

           PERFORM VARYING WS-INDICE FROM 1 BY 1
               UNTIL WS-INDICE > 9

               COMPUTE WS-SOMA = WS-SOMA +
                   (WS-DIGITO(WS-INDICE) * WS-PESO)

               SUBTRACT 1 FROM WS-PESO

           END-PERFORM

           COMPUTE WS-SOMA = WS-SOMA + (WS-DV1 * 2)

           COMPUTE WS-RESTO =
               FUNCTION MOD(WS-SOMA, 11)

           IF WS-RESTO < 2
               MOVE ZERO TO WS-DV2
           ELSE
               COMPUTE WS-DV2 = 11 - WS-RESTO
           END-IF.

       5000-ENVIAR.

           COMPUTE WS-TAM-MSG =
               FUNCTION LENGTH(
                   FUNCTION TRIM(WS-MENSAGEM TRAILING))

           EXEC CICS SEND TEXT
                FROM(WS-MENSAGEM)
                LENGTH(WS-TAM-MSG)
                ERASE
                FREEKB
                RESP(WS-RESP)
                RESP2(WS-RESP2)
           END-EXEC

           IF WS-RESP NOT = DFHRESP(NORMAL)
               EXEC CICS RETURN
               END-EXEC
           END-IF.
