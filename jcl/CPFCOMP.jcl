//CPFJOB   JOB (ACCT),'BELLACOSA LAB',
//             CLASS=A,MSGCLASS=H,
//             MSGLEVEL=(1,1),NOTIFY=&SYSUID
//*===============================================================*
//* BELLACOSA MAINFRAME - LABORATORIO COBOL CICS                    *
//* PROGRAMA: CPFPGM                                               *
//* TRANSACAO: CPF1                                                *
//* TRADUTOR CICS INTEGRADO AO ENTERPRISE COBOL                     *
//*===============================================================*
//         SET USR=PADAWAN
//         SET COBHLQ=IGY.V6R4M0
//         SET CICSHLQ=CICS.TS
//         SET LEHLQ=CEE
//*===============================================================*
//* STEP 1 - TRADUCAO CICS E COMPILACAO COBOL                       *
//*===============================================================*
//COBOL    EXEC PGM=IGYCRCTL,REGION=0M,
//         PARM='CICS,NODYNAM,RENT,OBJECT,MAP,XREF,OFFSET,SSRANGE'
//STEPLIB  DD DSN=&COBHLQ..SIGYCOMP,DISP=SHR
//         DD DSN=&CICSHLQ..SDFHLOAD,DISP=SHR
//         DD DSN=&LEHLQ..SCEERUN,DISP=SHR
//SYSIN    DD DSN=&USR..CICS.COBOL(CPFPGM),DISP=SHR
//SYSLIB   DD DSN=&USR..CICS.COPY,DISP=SHR
//         DD DSN=&CICSHLQ..SDFHCOB,DISP=SHR
//SYSPRINT DD SYSOUT=*
//SYSLIN   DD DSN=&&OBJSET,DISP=(MOD,PASS),
//            UNIT=SYSDA,SPACE=(TRK,(5,5)),
//            DCB=(RECFM=FB,LRECL=80,BLKSIZE=0)
//SYSUT1   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT2   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT3   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT4   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT5   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT6   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT7   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT8   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT9   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT10  DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT11  DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT12  DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT13  DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT14  DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT15  DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSMDECK DD UNIT=SYSDA,SPACE=(TRK,(1,1))
//*===============================================================*
//* STEP 2 - LINK-EDICAO                                           *
//* EXECUTA SOMENTE SE O COMPILADOR RETORNAR RC 0 OU 4               *
//*===============================================================*
//IFOK     IF (COBOL.RC LE 4) THEN
//LKED     EXEC PGM=IEWL,REGION=0M,
//         PARM='LIST,MAP,XREF,RENT,AMODE=31,RMODE=ANY'
//SYSPRINT DD SYSOUT=*
//SYSUT1   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSLMOD  DD DSN=&USR..CICS.LOAD,DISP=SHR
//SYSLIB   DD DSN=&LEHLQ..SCEELKED,DISP=SHR
//         DD DSN=&CICSHLQ..SDFHLOAD,DISP=SHR
//SYSLIN   DD *
  INCLUDE SYSLIB(DFHELII)
/*
//         DD DSN=&&OBJSET,DISP=(OLD,DELETE)
//         DD *
  NAME CPFPGM(R)
/*
//ENDIFOK  ENDIF
//
