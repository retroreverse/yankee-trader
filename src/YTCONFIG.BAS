' ============================================================================
' YTCONFIG.BAS - Yankee Trader Configuration Utility (v1.8)
'
' Sysop configuration editor for YTDATA.DAT settings, player names/aliases,
' starport names, planet names, Xannor HQ sector, and maintenance status.
' ============================================================================
     COLOR 14
     VERSIONS$="Version 1.8 -=- 03/13/94"
     CLOSE #1
     OPEN "R",#1,"YTDATA.DAT",137
     IF LOF(1)=0 THEN
       BEEP
       PRINT "MAIN DATA FILE NOT FOUND. PLEASE RUN YT-INIT FIRST!"
       CLOSE
       KILL "ytdata.dat"
       END
     END IF
     FIELD #1,41 AS F1$,4 AS F2$,4 AS F3$,4 AS F4$,4 AS F5$,4 AS F6$,4 AS F7$,4 AS F08$,4 AS F09$,4 AS F10$,4 AS F11$,4 AS F12$,4 AS F13$,4 AS F14$,4 AS F15$,4 AS F16$,4 AS F17$,4 AS F18$,4 AS F19$, _
       4 AS F20$,4 AS F21$,4 AS F22$,4 AS F23$,4 AS F24$
     GET #1,1
     SCR$=LEFT$(F1$,CVS(F2$))
     SYR=CVS(F3$)
     TPD=CVS(F4$)
     PND=CVS(F5$)
     SND=CVS(F6$)
     PTN=CVS(F7$)
     LSC=CVS(F13$)
     PLN=CVS(F15$)
     LOT=CVS(F17$)
     GEN=CVS(F18$)
     MXH=CVS(F22$)
     IF GEN<20 THEN GEN=200
     IF SCR$="" THEN SCR$="NUL"
     IF LSC<-1 OR LSC>0 THEN LSC=-1
     IF LOT<1 THEN LOT=1
     IF MXH<5 OR MXH>1000 THEN MXH=1000
     DIM SHARED NAMES$(50,3)
     DIM SHARED PLANET$(75)
     GOSUB 65000
' -- Main configuration menu loop
100  CLS
     GOSUB 65000
     PRINT "Yankee Trader Configuration Program"
     PRINT "By Alan Davenport"
     PRINT
     PRINT VERSIONS$
     GET #1,1
     PRINT
     PRINT "<A> Maximum Number of Holds:"+STR$(CVS(F22$))
     PRINT "<B> Turns per day:";CVS(F4$)
     PRINT "<C> Initial fighters:";CVS(F08$)
     PRINT "<D> Initial credits:";CVS(F09$)
     HLD=CVS(F10$)
     IF HLD>MXH THEN
       HLD=MXH
       LSET F10$=MKS$(HLD)
       PUT #1,1
       GET #1,1
     END IF
     PRINT "<E> Initial cargo holds:";HLD
     PRINT "<F> Days until a dead player is deleted:";CVS(F11$)
     PRINT "<G> OK to run Maintenance?:";
     GOSUB 65000
     NUM=CVS(F12$)
     IF TDY=NUM THEN
       PRINT " No, Ran Today Already"
     ELSE
       PRINT " Yes"
     END IF
     PRINT "<H> Xannor Headquarters is in:";CVS(F21$)
     XHQ=CVS(F21$)
     PRINT "<I> Scoreboard File Path\Name: "+LEFT$(F1$,CVS(F2$))
     PRINT "<J> Local Screen With Remote Callers: ";
     IF CVS(F13$)=0 THEN
       PRINT "Off"
     ELSE
       PRINT "On"
     END IF
     PRINT "<K> Maximum Lottery Plays Per Day :";CVS(F17$)
     IF CVS(F21$)=0 THEN
       LSET F21$=MKS$(85)
       PUT #1,1
       GET #1,1
     END IF
     IF GEN>300 THEN
       A$=" DISABLED"
     ELSE
       A$=STR$(GEN)
     END IF
     PRINT "<L> Ports needed to initiate Genesis:";A$
     PRINT "<N> Player NAME/ALIAS editor."
     PRINT "<O> pOrt name editor."
     PRINT "<P> Planet name editor."
     PRINT
     PRINT "<X> Exit Program"
     PRINT
     PRINT "Command: ";
     A$=""
     WHILE A$=""
       A$=INKEY$
     WEND
     A$=CHR$(ASC(A$) AND 223)
     PRINT A$
     PRINT
     IF A$="P" THEN
       CNT=0
       PRINT "Loading planet names..."
       PRINT
       CNT=0
       FOR ITR=1 TO 75
         GET #1,PTN+ITR
         IF CVS(F13$)<>0 THEN
           PLANET$(ITR)=F1$
           CNT=CNT+1
         END IF
       NEXT ITR
       PRINT "There are";CNT;" planets in your game."
       IF CNT=0 THEN
         PRINT
         PRINT "YOUR GAME HAS NO PLANETS!"
         BEEP
         GOTO 100
       END IF
PLANETEDITORMENU:
     PRINT "Press enter to quit. Please Select:"
       PRINT
       PRINT "[L] List planets"
       PRINT "[C] Choose a planet to edit"
       PRINT
       PRINT "-+> ";
       A$=""
       WHILE A$=""
         A$=INKEY$
       WEND
       A$=CHR$(ASC(A$) AND 223)
       PRINT A$
       PRINT
       IF CHR$(13)=A$ THEN 100
       IF A$<>"C" AND A$<>"L" THEN GOTO PLANETEDITORMENU
       IF A$="L" THEN
         PRINT "  #   Name";
         PRINT STRING$(79,"=")
         FOR ITR=1 TO 75
           IF PLANET$(ITR)<>"" THEN
             IF ITR<10 THEN PRINT " ";
             PRINT ITR;": ";
             PRINT PLANET$(ITR)
             IF ITR MOD 20=0 OR ITR=CNT THEN
               PRINT "[ Pause ]";
               WHILE INKEY$=""
               WEND
               PRINT
             END IF
           END IF
         NEXT ITR
         PRINT
         GOTO PLANETEDITORMENU
       END IF
       IF A$="C" THEN
         INPUT "Edit which planet number";NUM
         IF NUM=0 THEN GOTO PLANETEDITORMENU
         PRINT
         IF NUM<1 OR NUM>75 THEN
           PRINT "INVALID PLANET NUMBER!!"
           PRINT
           BEEP
           GOTO PLANETEDITORMENU
         END IF
         IF PLANET$(NUM)="" THEN
           PRINT "INVALID PLANET NUMBER!!"
           PRINT
           BEEP
           GOTO PLANETEDITORMENU
         END IF
         IF NUM=1 OR NUM=75 THEN
           PRINT "The planets ";CHR$(34);"The Wanderer";CHR$(34);" and ";CHR$(34);"Xannoron";CHR$(34);" cannot be re-named!"
           PRINT
           BEEP
           GOTO PLANETEDITORMENU
         END IF
EDITPLANETNAMEINPUT:
     PRINT "Editing: ";PLANET$(NUM)
         PRINT
         PRINT "Press enter to quit."
         PRINT
         LINE INPUT "Please enter new name. -=> ";NEWNAMESTR$
         NEWNAMESTR$=LEFT$(NEWNAMESTR$,41)
         CALL TITLECASE(NEWNAMESTR$)
         IF NEWNAMESTR$="" THEN
           PRINT
           GOTO PLANETEDITORMENU
         END IF
CFMPLANET:
     PRINT
         PRINT "Change name to ";NEWNAMESTR$;"? [Y/N] -=> ";
         A$=""
         WHILE A$=""
           A$=INKEY$
         WEND
         A$=CHR$(ASC(A$) AND 223)
         PRINT A$
         IF A$<>"Y" AND A$<>"N" THEN GOTO CFMPLANET
         PRINT
         IF A$="N" THEN
           PRINT "Canceled!"
           PRINT
           GOTO EDITPLANETNAMEINPUT
         END IF
         IF A$="Y" THEN
           GET #1,NUM+PTN
           LSET F1$=NEWNAMESTR$
           LSET F13$=MKS$(LEN(NEWNAMESTR$))
           PUT #1,NUM+PTN
           PLANET$(NUM)=NEWNAMESTR$
           PRINT "New name saved! Press any key."
           WHILE INKEY$=""
           WEND
           GOTO 100
         END IF
       END IF
     END IF
     IF A$="O" THEN
       KI$=""
       HIT=0
       PRINT "Press enter to quit."
       PRINT
       PRINT "Enter port name to change (Search String) -+> ";
       INPUT A$
       PRINT
       IF A$="" THEN 100
       CALL UPC(A$)
       FOR ITR=SND+2 TO SND+300
         GET #1,ITR
         TMP$=LEFT$(F1$,CVS(F13$))
         CALL UPC(TMP$)
         IF INSTR(TMP$,A$) THEN
           HIT=1
           PRINT "Change "+CHR$(34)+TMP$+CHR$(34)+" [Y/N]? ";
           KI$=""
           WHILE KI$<>"Y" AND KI$<>"N"
             KI$=INKEY$
             CALL UPC(KI$)
           WEND
           PRINT KI$
           PRINT
           IF KI$="Y" THEN 140
         END IF
       NEXT ITR
140  IF HIT=0 THEN PRINT "Not Found"
       IF KI$<>"Y" THEN
         PRINT "-= End of List =-"
         LINE INPUT "Press Enter";B$
         GOTO 100
       END IF
       PRINT
       PRINT "Please enter a new name for this port."
       INPUT "-=> ";A$
       CALL TITLECASE(A$)
       A$=LEFT$(A$,41)
       IF A$="" THEN 100
       PRINT CHR$(34)+A$+CHR$(34)+" Is this OK? [Y/N]? ";
       KI$=""
       WHILE KI$<>"Y" AND KI$<>"N"
         KI$=INKEY$
         CALL UPC(KI$)
       WEND
       PRINT KI$
       PRINT
       IF KI$="N" THEN
         PRINT "CANCELED!"
         LINE INPUT "Press Enter";B$
         GOTO 100
       END IF
       LSET F1$=A$
       LSET F13$=MKS$(LEN(A$))
       PUT #1,ITR
       PRINT "Name change successful!!!"
       LINE INPUT "Press Enter";B$
       GOTO 100
     END IF
     IF A$="N" THEN
       PRINT "Loading names..."
       CLOSE #2
       OPEN "ytname.dat" FOR INPUT AS #2
       CNT=-1
       WHILE NOT EOF(2)
         CNT=CNT+1
         INPUT #2,NAMES$(CNT,0)
         INPUT #2,NAMES$(CNT,1)
         INPUT #2,NAMES$(CNT,2)
         INPUT #2,NAMES$(CNT,3)
       WEND
       CLOSE #2
       PRINT
       PRINT "There are";CNT;" players in your game."
       IF CNT=0 THEN
         PRINT
         PRINT "YOUR GAME HAS NO PLAYERS!"
         BEEP
         GOTO 100
       END IF
ALSMN:
     PRINT "Press enter to quit. Please Select:"
       PRINT
       PRINT "[L] List players/alias's"
       PRINT "[C] Choose player to edit"
       PRINT
       PRINT "-+> ";
       A$=""
       WHILE A$=""
         A$=INKEY$
       WEND
       A$=CHR$(ASC(A$) AND 223)
       PRINT A$
       PRINT
       IF CHR$(13)=A$ THEN 100
       IF A$<>"C" AND A$<>"L" THEN GOTO ALSMN
       IF A$="L" THEN
         PRINT "  #   Real Name";
         LOCATE ,40
         PRINT "Alias"
         PRINT STRING$(79,"=")
         FOR ITR=1 TO CNT
           IF ITR<10 THEN PRINT " ";
           PRINT ITR;": ";
           PRINT NAMES$(ITR,0);" ";NAMES$(ITR,1);
           LOCATE ,40
           PRINT NAMES$(ITR,2);" ";NAMES$(ITR,3)
           IF ITR MOD 20=0 OR ITR=CNT THEN
             PRINT "[ Pause ]";
             WHILE INKEY$=""
             WEND
             PRINT
           END IF
         NEXT ITR
         PRINT
         GOTO ALSMN
       END IF
       IF A$="C" THEN
         INPUT "Edit which player number";NUM
         IF NUM=0 THEN GOTO ALSMN
         PRINT
         IF NUM<1 OR NUM>CNT THEN
           PRINT "INVALID PLAYER NUMBER!!"
           PRINT
           BEEP
           GOTO ALSMN
         END IF
ALINP:
     PRINT "Editing: ";NAMES$(NUM,0);" ";NAMES$(NUM,1);" a.k.a. ";NAMES$(NUM,2);" ";NAMES$(NUM,3)
         PRINT
         PRINT "Press enter to quit."
         PRINT
         LINE INPUT "Please enter new Alias. -=> ";NEWNAMESTR$
         NEWNAMESTR$=LEFT$(NEWNAMESTR$,41)
         WHILE INSTR(NEWNAMESTR$,",")
           MID$(NEWNAMESTR$,INSTR(NEWNAMESTR$,","),1)=" "
         WEND
         CALL TITLECASE(NEWNAMESTR$)
         IF NEWNAMESTR$="" THEN
           PRINT
           GOTO ALSMN
         END IF
ALCFM:
     PRINT
         PRINT "Change player Alias to ";CHR$(34);NEWNAMESTR$;CHR$(34);"? [Y/N] -=> ";
         A$=""
         WHILE A$=""
           A$=INKEY$
         WEND
         A$=CHR$(ASC(A$) AND 223)
         PRINT A$
         IF A$<>"Y" AND A$<>"N" THEN GOTO ALCFM
         PRINT
         IF A$="N" THEN
           PRINT "Canceled!"
           PRINT
           GOTO ALINP
         END IF
         IF A$="Y" THEN
           IF INSTR(NEWNAMESTR$," ")=0 THEN
             FIRST$=NEWNAMESTR$
             LASTNM$=""
           ELSE
             FIRST$=LEFT$(NEWNAMESTR$,INSTR(NEWNAMESTR$," ")-1)
             LASTNM$=RIGHT$(NEWNAMESTR$,LEN(NEWNAMESTR$)-LEN(FIRST$)-1)
           END IF
           OLDALS$=NAMES$(NUM,2)+" "+NAMES$(NUM,3)
           CALL TITLECASE(OLDALS$)
           NAMES$(NUM,2)=FIRST$
           NAMES$(NUM,3)=LASTNM$
           CLOSE #2
           OPEN "ytname.dat" FOR OUTPUT AS #2
           FOR ITR=0 TO CNT
             PRINT #2,NAMES$(ITR,0);",";NAMES$(ITR,1);",";NAMES$(ITR,2);",";NAMES$(ITR,3)
           NEXT ITR
           CLOSE #2
           FOR ITR=2 TO 51
             GET #1,ITR
             IF INSTR(F1$,OLDALS$) THEN
               LSET F1$=NEWNAMESTR$
               LSET F13$=MKS$(LEN(NEWNAMESTR$))
               PUT #1,ITR
             END IF
           NEXT ITR
           PRINT "New alias saved! Press any key."
           WHILE INKEY$=""
           WEND
           GOTO 100
         END IF
       END IF
     END IF
GENOPT:
     IF A$="L" THEN
       PRINT "There are 1000 ports in the game, enter a number"
       PRINT "greater than 1000 to TURN OFF the Genesis Function."
       PRINT
       PRINT "How many ports will a player need to initiate Genesis? [50 - 1000] ";
       INPUT A$
       IF A$="" THEN 100
       NUM=VAL(A$)
       IF NUM<50 THEN
         BEEP
         GOTO 100
       END IF
       GEN=NUM
       GET #1,1
       LSET F18$=MKS$(NUM)
       PUT #1,1
       GOTO 100
     END IF
     IF A$="H" THEN
       PRINT "The Xannor Headquarters is currently in sector:";XHQ
       PRINT "Location? [ 8 to ";SND-PND;"] -=> ";
       LINE INPUT A$
       IF A$="" THEN 100
       NUM=VAL(A$)
       IF NUM<8 OR SND-PND<NUM THEN
         PRINT "Invalid Range!"
         GOTO 100
       END IF
       OLDX=XHQ
       XHQ=NUM
       GET #1,PND+NUM
       XFTR=CVS(F12$)
       IF CVS(F15$) OR CVS(F12$) AND CVS(F13$)<>-1 THEN
         PRINT "That sector is already occupied!"
         GOTO 100
       END IF
       GET #1,PND+OLDX
       XFTR=CVS(F12$)+XFTR
       LSET F15$=MKS$(0)
       LSET F13$=MKS$(0)
       LSET F12$=MKS$(0)
       PUT #1,PND+OLDX
       GET #1,PND+NUM
       LSET F13$=MKS$(-1)
       LSET F12$=MKS$(XFTR)
       LSET F15$=MKS$(PLN-PTN)
       PUT #1,PND+NUM
       GET #1,PND+1
       LSET F18$=MKS$(XHQ)
       PUT #1,PND+1
       GET #1,1
       LSET F21$=MKS$(XHQ)
       PUT #1,1
       GOTO 100
     END IF
     IF A$="I" THEN
       PRINT "Enter new scoreboard and path or hit ENTER for 'YTSCORE.ASC'."
       LINE INPUT "-=> ";A$
       IF LEN(A$)>41 THEN
         PRINT "Too long! 41 chars max!!"
         GOTO 100
       END IF
       IF A$="" THEN A$="YTSCORE.ASC"
       GET #1,1
       LSET F1$=A$
       LSET F2$=MKS$(LEN(A$))
       PUT #1,1
       GOTO 100
     END IF
     IF A$="J" THEN
       GET #1,1
       LSC=CVS(F13$)
       LSC=NOT LSC
       LSET F13$=MKS$(LSC)
       PUT #1,1
       GOTO 100
     END IF
     IF A$="K" THEN
       GET #1,1
       LOT=CVS(F17$)
       PRINT "How many times per day may a user play the lottery? (0 - 9) -=> ";
       LINE INPUT A$
       NUM=VAL(A$)
       IF NUM>=0 AND NUM<=9 THEN
         LOT=NUM
         LSET F17$=MKS$(NUM)
         PUT #1,1
       ELSE
         PRINT "Range is 1 to 10!"
       END IF
       GOTO 100
     END IF
     IF A$="A" THEN
       GET #1,1
       MXH=CVS(F22$)
       PRINT "What is the Maximum amount of Cargo Holds allowed? (5 - 1000) -=> ";
       LINE INPUT A$
       NUM=VAL(A$)
       IF NUM<5 OR NUM>1000 THEN 100
       MXH=NUM
       LSET F22$=MKS$(NUM)
       PUT #1,1
       GOTO 100
     END IF
     IF A$="X" THEN
       PRINT "-=* End of Run *=-"
       CLOSE
       END
     END IF
     IF A$="B" THEN
       PRINT "Turns allowed per day? (100 - 1000) ";
       LINE INPUT A$
       IF A$="" THEN 100
       NUM=VAL(A$)
       IF NUM<100 OR NUM>1000 THEN
         PRINT
         PRINT " Invalid Range!"
         GOTO 100
       END IF
       LSET F4$=MKS$(NUM)
       PUT #1,1
     END IF
     IF A$="C" THEN
       PRINT "Starting Number of Fighters? (1 to 10,000) -=> ";
       LINE INPUT A$
       IF A$="" THEN 100
       NUM=VAL(A$)
       IF NUM<0 OR NUM>10000 THEN
         PRINT
         PRINT "Invalid Range!"
         GOTO 100
       END IF
       LSET F08$=MKS$(NUM)
       PUT #1,1
     END IF
     IF A$="D" THEN
       PRINT "Starting credits? (25 to 10,000) -=> ";
       LINE INPUT A$
       IF A$="" THEN 100
       NUM=VAL(A$)
       IF NUM<25 OR NUM>10000 THEN 100
       LSET F09$=MKS$(NUM)
       PUT #1,1
     END IF
     IF A$="E" THEN
       PRINT "Starting Amount of Holds? (1 to ";MXH;") -=> ";
       LINE INPUT A$
       IF A$="" THEN 100
       NUM=VAL(A$)
       IF NUM<0 OR NUM>1000 THEN
         PRINT
         PRINT " Invalid Range!"
         GOTO 100
       END IF
       LSET F10$=MKS$(NUM)
       PUT #1,1
       GOTO 100
     END IF
     IF A$="F" THEN
       PRINT "Days until deleted? ";
       LINE INPUT A$
       IF A$="" THEN 100
       NUM=VAL(A$)
       IF NUM<1 THEN 100
       LSET F11$=MKS$(NUM)
       PUT #1,1
       GOTO 100
     END IF
     IF A$="G" THEN
       DO
         PRINT "OK to Run Maintenence [Y/N] -=> ";
         LINE INPUT A$
         IF A$="" THEN 100
         A$=CHR$(ASC(A$) AND 223)
       LOOP WHILE A$<>"Y" AND A$<>"N"
       GOSUB 65000
       IF A$="N" THEN
         NUM=TDY
       ELSE
         NUM=0
       END IF
       LSET F12$=MKS$(NUM)
       LSET F3$=MKS$(CURRENTYEARNUMBERVA)
       SYR=CURRENTYEARNUMBERVA
       PUT #1,1
       GOTO 100
     END IF
     GOTO 100
' -- Compute current game day number since start year
65000 TMP$=DATE$
     CURRENTYEARNUMBERVA=VAL(RIGHT$(TMP$,2))
     CURRENTMONTHNUMBVAL=VAL(LEFT$(TMP$,2))
     TDY=VAL(MID$(TMP$,4,2))
     IF CURRENTYEARNUMBERVA*.25=INT(CURRENTYEARNUMBERVA*.25) AND CURRENTMONTHNUMBVAL>2 THEN TDY=TDY+1
     IF CURRENTMONTHNUMBVAL=2 THEN
       TDY=TDY+31
     ELSE
       IF CURRENTMONTHNUMBVAL=3 THEN
         TDY=TDY+59
       ELSE
         IF CURRENTMONTHNUMBVAL=4 THEN
           TDY=TDY+90
         ELSE
           IF CURRENTMONTHNUMBVAL=5 THEN
             TDY=TDY+120
           ELSE
             IF CURRENTMONTHNUMBVAL=6 THEN
               TDY=TDY+151
             ELSE
               IF CURRENTMONTHNUMBVAL=7 THEN
                 TDY=TDY+181
               ELSE
                 IF CURRENTMONTHNUMBVAL=8 THEN
                   TDY=TDY+212
                 ELSE
                   IF CURRENTMONTHNUMBVAL=9 THEN
                     TDY=TDY+243
                   ELSE
                     IF CURRENTMONTHNUMBVAL=10 THEN
                       TDY=TDY+273
                     ELSE
                       IF CURRENTMONTHNUMBVAL=11 THEN
                         TDY=TDY+304
                       ELSE
                         IF CURRENTMONTHNUMBVAL=12 THEN TDY=TDY+334
                       END IF
                     END IF
                   END IF
                 END IF
               END IF
             END IF
           END IF
         END IF
       END IF
     END IF
     IF CURRENTYEARNUMBERVA<SYR THEN CURRENTYEARNUMBERVA=CURRENTYEARNUMBERVA+100
     IF CURRENTYEARNUMBERVA<>SYR THEN
       FOR NUM=SYR TO CURRENTYEARNUMBERVA-1
         TDY=TDY+365
         IF NUM*.25=INT(NUM*.25) THEN TDY=TDY+1
         IF CURRENTYEARNUMBERVA<>SYR THEN GOTO DAYNUMBERSUBRETURN
       NEXT NUM
     END IF
DAYNUMBERSUBRETURN:
     RETURN
' ----------------------------------------------------------------------------
' TITLECASE - Trim extra spaces and capitalize the first letter of each word
' ----------------------------------------------------------------------------
     SUB TITLECASE(TITLECASESTRINGARG$) STATIC
       INWORDCAPITALFLAGV=0
       IF TITLECASESTRINGARG$<>"" THEN
         WHILE LEFT$(TITLECASESTRINGARG$,1)=" "
           TITLECASESTRINGARG$=RIGHT$(TITLECASESTRINGARG$,LEN(TITLECASESTRINGARG$)-1)
         WEND
         WHILE RIGHT$(TITLECASESTRINGARG$,1)=" "
           TITLECASESTRINGARG$=LEFT$(TITLECASESTRINGARG$,LEN(TITLECASESTRINGARG$)-1)
         WEND
         WHILE INSTR(TITLECASESTRINGARG$,"  ")>0
           TITLECASESTRINGARG$=LEFT$(TITLECASESTRINGARG$,INSTR(TITLECASESTRINGARG$,"  "))+RIGHT$(TITLECASESTRINGARG$,LEN(TITLECASESTRINGARG$)-INSTR(TITLECASESTRINGARG$,"  ")-1)
         WEND
         FOR CHARINDEXPOSITIONV=1 TO LEN(TITLECASESTRINGARG$)
           CURRENTCHARASCIICD=ASC(MID$(TITLECASESTRINGARG$,CHARINDEXPOSITIONV,1))
           IF INWORDCAPITALFLAGV=0 AND CURRENTCHARASCIICD>96 AND CURRENTCHARASCIICD<123 THEN
             MID$(TITLECASESTRINGARG$,CHARINDEXPOSITIONV,1)=CHR$(CURRENTCHARASCIICD-32)
           ELSE
             IF INWORDCAPITALFLAGV=1 AND CURRENTCHARASCIICD>64 AND CURRENTCHARASCIICD<91 THEN MID$(TITLECASESTRINGARG$,CHARINDEXPOSITIONV,1)=CHR$(CURRENTCHARASCIICD+32)
           END IF
           INWORDCAPITALFLAGV=1
           IF (CURRENTCHARASCIICD<65 OR CURRENTCHARASCIICD>90 AND CURRENTCHARASCIICD<96 OR CURRENTCHARASCIICD>123) AND CURRENTCHARASCIICD<>39 THEN INWORDCAPITALFLAGV=0
         NEXT CHARINDEXPOSITIONV
       END IF
     END SUB
' ----------------------------------------------------------------------------
' UPC - Convert string to uppercase in place
' ----------------------------------------------------------------------------
     SUB UPC(UPPERCASESTRINGARG$) STATIC
       IF UPPERCASESTRINGARG$<>"" THEN
         FOR UPCASECHARLOOPINDX=1 TO LEN(UPPERCASESTRINGARG$)
           UPCASECURRENTCHARV$=MID$(UPPERCASESTRINGARG$,UPCASECHARLOOPINDX,1)
           IF UPCASECURRENTCHARV$>="a" AND UPCASECURRENTCHARV$<="z" THEN MID$(UPPERCASESTRINGARG$,UPCASECHARLOOPINDX,1)=CHR$(ASC(UPCASECURRENTCHARV$) AND 223)
         NEXT UPCASECHARLOOPINDX
       END IF
     END SUB
