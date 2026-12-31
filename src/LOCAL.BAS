' ============================================================================
' LOCAL.BAS - Yankee Trader Local Logon Program (v2.1)
'
' Prompts for a player name (or selects an existing player from YTNAME.DAT),
' writes a local-mode DORINFO1.DEF drop file, and launches YT.EXE.
' ============================================================================
     DIM USR$(500)
     COLOR 14
     CLS
     CMDLINE$=COMMAND$
     PRINT
     PRINT "Yankee Trader Local Logon Program v2.1"
     PRINT "Copyright (c) 1990,1991 by Alan Davenport"
     ' Load existing player roster from YTNAME.DAT if present
     OPEN "ytname.dat" AS #1 LEN=1
     IF LOF(1)=0 THEN
       CLOSE #1
       KILL "ytname.dat"
     ELSE
       CLOSE #1
       OPEN "ytname.dat" FOR INPUT AS #1
       NUMPLAYERS=0
       WHILE NOT EOF(1)
         INPUT #1,F$,L$,IN$,IN$
         USR$(NUMPLAYERS)=F$+" "+L$
         NUMPLAYERS=NUMPLAYERS+1
       WEND
     END IF
LP:
     CLOSE #1
     NM$=""
     ' Prompt for user number or real name (or accept command-line argument)
     WHILE NM$=""
       PRINT
       IF VAL(CMDLINE$)=0 AND CMDLINE$="" THEN
         FOR IX=1 TO NUMPLAYERS
           IF USR$(IX)="" THEN 100
           PRINT STR$(IX);"]",USR$(IX)
           IF IX MOD 15=0 THEN
             PRINT "[Pause]";
             WHILE INKEY$=""
             WEND
             CLS
             PRINT
           END IF
         NEXT IX
100      PRINT
         PRINT "Enter ";
         IF NUMPLAYERS>1 THEN PRINT "user number, LIST, or ";
         PRINT "Your REAL name. -=> ";
         LINE INPUT IN$
         IF IN$="" THEN
           PRINT
           PRINT "Aborted!"
           END
         END IF
         IF VAL(IN$)=0 AND IN$>"" AND IN$<>"list" AND IN$<>"LIST" THEN NM$=IN$
         UN=VAL(IN$)
       ELSE
         IF CMDLINE$>"" AND VAL(CMDLINE$)=0 THEN
           NM$=CMDLINE$
         ELSE
           UN=VAL(CMDLINE$)
         END IF
         CMDLINE$=""
       END IF
       IF UN>0 AND UN<=NUMPLAYERS THEN NM$=USR$(UN)
     WEND
     ' Trim leading, trailing, and duplicate spaces, then uppercase name
     WHILE LEFT$(NM$,1)=" "
       NM$=RIGHT$(NM$,LEN(NM$)-1)
     WEND
     WHILE RIGHT$(NM$,1)=" "
       NM$=LEFT$(NM$,LEN(NM$)-1)
     WEND
     WHILE INSTR(NM$,"  ")
       SP=INSTR(NM$,"  ")
       NM$=LEFT$(NM$,SP-1)+RIGHT$(NM$,LEN(NM$)-SP)
     WEND
     FOR IX=1 TO LEN(NM$)
       IN$=MID$(NM$,IX,1)
       IF IN$>="a" AND IN$<="z" THEN MID$(NM$,IX,1)=CHR$(ASC(IN$) AND 223)
     NEXT IX
     F$=LEFT$(NM$,INSTR(NM$+" "," ")-1)
     IF LEN(F$)<>LEN(NM$) THEN
       L$=RIGHT$(NM$,LEN(NM$)-LEN(F$)-1)
     ELSE
       L$=""
     END IF
     PRINT
     PRINT "Loading..."
     ' Write local-mode DORINFO1.DEF and shell out to YT.EXE
     OPEN "DORINFO1.DEF" FOR OUTPUT AS #1
     PRINT #1,"Yankee Trader Local Logon Program"
     PRINT #1,"Alan"
     PRINT #1,"Davenport"
     PRINT #1,"COM0"
     PRINT #1,"0 BAUD,N,8,1"
     PRINT #1,0
     PRINT #1,F$
     PRINT #1,L$
     PRINT #1,"Anytown, USA"
     PRINT #1,1
     PRINT #1,100
     PRINT #1,180
     PRINT #1,0
     CLOSE
     SHELL "YT.EXE DORINFO1.DEF"
     LOCATE 25,1
     END
