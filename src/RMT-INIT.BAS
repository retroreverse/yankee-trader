' ============================================================================
' RMT-INIT.BAS - Yankee Trader Remote Initialization Program (v2.2)
'
' Re-initializes the universe while preserving existing sysop settings from
' YTDATA.DAT. Triggered remotely when a player fulfills the Genesis prophecy
' (writing progress to both console and COM port) or run standalone by sysop.
' ============================================================================
     DIM PLRSECS(51)
     RANDOMIZE -TIMER
     OPEN "rmtinit.tmp" AS #1 LEN=1
     IF LOF(1)=0 THEN
       LCL=1
       PRINT
       PRINT
       PRINT "Running stand alone... re-initializing using old sysop defined defaults."
       PRINT
       LINE INPUT "Do you wish to re-init Y.T. using your old default values?";OUTS$
       IF OUTS$<>"y" AND OUTS$<>"Y" THEN END
       PRINT
       WINNR$="The Sysop"
     ELSE
       CLOSE #1
       OPEN "rmtinit.tmp" FOR INPUT AS #1
       LINE INPUT #1,DROPF$
     END IF
     CLOSE #1
     KILL "rmtinit.tmp"
     IF LCL=0 THEN
       OPEN DROPF$ FOR INPUT AS #2
       LINE INPUT #2,OUTS$
       LINE INPUT #2,OUTS$
       LINE INPUT #2,OUTS$
       LINE INPUT #2,CPORT$
       LINE INPUT #2,PARMS$
       LINE INPUT #2,OUTS$
       LINE INPUT #2,FIRST$
       LINE INPUT #2,LASTNM$
       CLOSE #2
       BAUDRT=0
       IF RIGHT$(CPORT$,1)=":" THEN CPORT$=LEFT$(CPORT$,LEN(CPORT$)-1)
       COMNUM=VAL(RIGHT$(CPORT$,1))
       IF COMNUM>0 AND COMNUM<5 THEN
         DEF SEG=0
         CPORT$="COM2"
         IF COMNUM=1 OR COMNUM=3 THEN CPORT$="COM1"
         IF COMNUM=3 THEN
           POKE 1024,232
           POKE 1025,3
         END IF
         IF COMNUM=4 THEN
           POKE 1026,232
           POKE 1027,2
         END IF
         IF COMNUM=1 OR COMNUM=3 THEN
           UARTBAS=0
         ELSE
           UARTBAS=256
         END IF
         IF COMNUM=3 OR COMNUM=4 THEN UARTBAS=UARTBAS+16
         MODSTAT=1022-UARTBAS
         COMPORT=1016-UARTBAS-0
         LINECTL=COMPORT+3
         DIVLOW=COMPORT
         DIVHI1=COMPORT+1
         SAVELC=INP(LINECTL)
         OUT LINECTL,SAVELC AND 127
         SAVEIE=INP(DIVHI1)
         OUT DIVHI1,0
         OUT LINECTL,SAVELC OR 128
         BAUDRT=115200/(INP(DIVHI1)*2^8+INP(DIVLOW))
         OUT LINECTL,SAVELC AND 127
         OUT DIVHI1,SAVEIE
         OUT LINECTL,SAVELC
         IF INSTR(PARMS$,"7") THEN
           PARMS$=",E,7,1"
           IF INSTR(PARMS$,"N") THEN PARMS$=",N,7,1"
           IF INSTR(PARMS$,"O") THEN PARMS$=",O,7,1"
         ELSE
           PARMS$=",N,8,1"
         END IF
         COMOPENS$=CPORT$+":1200"+PARMS$+",CS65535,DS,CD"
       END IF
       LOCSCRN=-1
       IF COMNUM=0 OR BAUDRT=0 THEN LCL=1
       IF LOCSCRN THEN
         IF COMNUM>0 AND COMNUM<5 THEN
           PRINT "Opening COM port";COMNUM;"at";BAUDRT;"baud"
         ELSE
           PRINT "Local Console Mode"
         END IF
       END IF
       IF LCL<>1 THEN
         OPEN COMOPENS$ AS #3
         BAUDDIV=115200/BAUDRT
         OLDLCRV=INP(LINECTL)
         OLDIERV=INP(DIVHI1)
         OUT DIVHI1,0
         OUT LINECTL,OLDLCRV OR 128
         DIVHIGH=FIX(BAUDDIV*.00390625)
         DIVLOWB=BAUDDIV-DIVHIGH*256
         OUT DIVLOW,DIVLOWB
         OUT DIVHI1,DIVHIGH
         OUT LINECTL,OLDLCRV
         OUT DIVHI1,OLDIERV
       END IF
       FULLNAM$=FIRST$+" "+LASTNM$
       GOSUB CASEADJ
       CLOSE #5
       OPEN "ytNAME.DAT" FOR INPUT AS #5
       WHILE NOT EOF(5)
         INPUT #5,REALFST$,REALLST$,ALSFST$,ALSLST$
         IF REALFST$+" "+REALLST$=FULLNAM$ THEN
           FIRST$=ALSFST$
           LASTNM$=ALSLST$
           WINNR$=ALSFST$+" "+ALSLST$
         END IF
       WEND
       CLOSE #5
     END IF
     GOSUB 180
     GOSUB LOADHD
     DEF FNA=INT(RND*RNDLIM)+1
     NUMPRT=PRTEND-SECEND
     NUMSEC=SECEND-PLREND
     DIM WARPMP%(NUMSEC,6)
     NUMPLN=PLNEND-PRTEND
     GOSUB 160
     OUTS$="          Yankee Trader Remote Initialization Program v2.2"
     GOSUB 150
     OUTS$="                         By Alan Davenport"
     GOSUB 150
     GOSUB 160
     GOSUB 160
     CLOSE #1
     OUTS$="Re-creating main data file: YTDATA.DAT"
     GOSUB 150
     OPEN "O",#1,"ytdata.dat"
     CLOSE #1
     GOSUB 180
     GET #1,1
     LSET FLD23S$=MKS$(6324)
     STRTYR=VAL(MID$(DATE$,9,2))
     LSET FLD03S$=MKS$(STRTYR)
     GOSUB 160
     OUTS$="Starting player info:"
     GOSUB 150
     OUTS$="  # of fighters at start:"+STR$(STFTRS)
     GOSUB 150
     LSET FLD08S$=MKS$(STFTRS)
     OUTS$="  # of credits at start:"+STR$(STCRED)
     LSET FLD09S$=MKS$(STCRED)
     GOSUB 150
     OUTS$="  # of cargo holds at start:"+STR$(STHLDS)
     LSET FLD10S$=MKS$(STHLDS)
     GOSUB 150
     OUTS$="  # of days inactivity until an dead player is deleted:"+STR$(DELAGE)
     LSET FLD11S$=MKS$(DELAGE)
     GOSUB 150
     GOSUB 130
     DAYTMP=CURDAY-1
     OUTS$="  Last day maintenance run: Yesterday"
     LSET MNTDBL$=MKS$(DAYTMP)
     GOSUB 150
     OUTS$="  # of turns per day:"+STR$(STTRNS)
     LSET FLD04S$=MKS$(STTRNS)
     GOSUB 150
     OUTS$="  # of times per day a user may play the lottery:"+STR$(LOTDAY)
     LSET FLD17S$=MKS$(LOTDAY)
     GOSUB 150
     XHQSEC=INT(RND*(NUMSEC-7)+1)
     OUTS$="  Xannor Headquarters placed in sector:"+STR$(XHQSEC)
     LSET XHQRAW$=MKS$(XHQSEC)
     GOSUB 150
     OUTS$="  Ports needed to initiate Genesis:"+STR$(GENQTY)
     GOSUB 150
     LSET FLD18S$=MKS$(GENQTY)
     OUTS$="  Maximum Cargo holds set to:"+STR$(MXHLDS)
     LSET FLD22S$=MKS$(MXHLDS)
     GOSUB 150
     LSET FLD13S$=MKS$(LOCSCRN)
     OUTS$="  Scoreboard bulletin name and path is: "+SCRFIL$
     GOSUB 150
     LSET FLD01S$=SCRFIL$
     LSET FLD02S$=MKS$(LEN(SCRFIL$))
     GOSUB 160
     LSET FLD05S$=MKS$(PLREND)
     PUT #1,1
     GOSUB 160
     OUTS$="Generating Player Records for"+STR$(PLREND-1)+" Players."
     GOSUB 150
     FOR SECTORIDX=2 TO PLREND
       LSET FLD01S$=SPACE$(41)
       LSET FLD02S$=MKS$(0)
       LSET FLD03S$=MKS$(0)
       LSET FLD04S$=MKS$(0)
       LSET FLD05S$=MKS$(0)
       LSET RECFLD006$=MKS$(0)
       LSET RECFLD007$=MKS$(0)
       LSET FLD08S$=MKS$(0)
       LSET FLD09S$=MKS$(0)
       LSET FLD10S$=MKS$(0)
       LSET FLD11S$=MKS$(0)
       LSET MNTDBL$=MKS$(0)
       LSET FLD13S$=MKS$(0)
       LSET RECFLD014$=MKS$(0)
       LSET RECFLD015$=MKS$(0)
       LSET RECFLD016$=MKS$(0)
       LSET FLD17S$=MKS$(0)
       LSET FLD18S$=MKS$(0)
       LSET RECFL019$=MKS$(0)
       LSET RECFL020$=MKS$(0)
       LSET XHQRAW$=MKS$(0)
       LSET FLD22S$=MKS$(0)
       LSET FLD23S$=MKS$(0)
       LSET RECFL024$=MKS$(0)
       PUT #1,SECTORIDX
     NEXT SECTORIDX
     GOSUB 160
     OUTS$="Initializing sectors..."
     GOSUB 150
     GET #1,1
     LSET RECFLD006$=MKS$(SECEND)
     PUT #1,1
     GOSUB 160
     OUTS$="Generating Randomized Universe... Please be patient..."
     GOSUB 150
     FOR SECTORIDX=1 TO 6
       WARPMP%(1,SECTORIDX)=SECTORIDX+1
       WARPMP%(SECTORIDX+1,SECTORIDX)=1
     NEXT SECTORIDX
     GOSUB 160
     OUTS$="Wormholes (Long Warps).."
     GOSUB 150
     GOSUB 160
     FOR SECTORIDX=1 TO NUMSEC
       FOR WARPSLOT=1 TO 6
         IF RND<=.4 THEN
           IF WARPSLOT<6 THEN
             RNDLIM=10
             RNDLIM=FNA
             IF NUMSEC-10<SECTORIDX THEN RNDLIM=-RNDLIM
             IF WARPMP%(SECTORIDX+RNDLIM,WARPSLOT)>0 OR WARPMP%(SECTORIDX,WARPSLOT)>0 THEN 110
             FOR DUPCHECK=1 TO 6
               IF WARPMP%(SECTORIDX+RNDLIM,DUPCHECK)=SECTORIDX OR WARPMP%(SECTORIDX,DUPCHECK)=SECTORIDX+RNDLIM THEN 110
             NEXT DUPCHECK
             WARPMP%(SECTORIDX+RNDLIM,WARPSLOT)=SECTORIDX
             WARPMP%(SECTORIDX,WARPSLOT)=SECTORIDX+RNDLIM
           END IF
         END IF
100      IF WARPSLOT=6 AND WARPMP%(SECTORIDX,6)=0 THEN
24190       IF RND>=.985 THEN
             RNDLIM=NUMSEC
             RNDLIM=FNA
             IF RNDLIM=SECTORIDX THEN 100
             IF WARPMP%(RNDLIM,6)>0 THEN 110
             OUTS$=STR$(SECTORIDX)+" -"+STR$(RNDLIM)
             IF LCL=0 THEN
               PRINT #3,OUTS$,
               IF POS(0)>50 THEN PRINT #3,CHR$(10)
             END IF
             PRINT OUTS$,
             WARPMP%(RNDLIM,6)=SECTORIDX
             WARPMP%(SECTORIDX,6)=RNDLIM
           END IF
         END IF
110    NEXT WARPSLOT
       HASWARPS=0
       FOR WARPSLOT=1 TO 6
         IF WARPMP%(SECTORIDX,WARPSLOT)>0 THEN HASWARPS=1
       NEXT WARPSLOT
       IF HASWARPS=0 AND SECTORIDX>1 THEN SECTORIDX=SECTORIDX-1
     NEXT SECTORIDX
     DIM REACHFLG%(NUMSEC+1)
     GOSUB 160
     GOSUB 160
     OUTS$="Verifying warps.. linking isolated sectors."
     GOSUB 150
     GOSUB 160
     DAYTMP=1
     FOR CHKSECTR=2 TO NUMSEC
       DSTSECTR=CHKSECTR
       IF NOT REACHFLG%(CHKSECTR) THEN GOSUB 210
     NEXT CHKSECTR
     GOSUB 160
     OUTS$=" ** Warp verification complete!! **"
     GOSUB 150
     GOSUB 160
     OUTS$=" ** Building shortcuts back to sector 1"
     GOSUB 150
     SECTORIDX=RND*400+8
     WHILE SECTORIDX<NUMSEC
       IF WARPMP%(SECTORIDX,6)=0 THEN WARPMP%(SECTORIDX,6)=1
       SECTORIDX=RND*400+SECTORIDX
     WEND
     GOSUB 160
     OUTS$="Random sector data generated and verified. Writing..."
     GOSUB OUTNOBRF
     FOR SECTORIDX=1 TO NUMSEC
       GET #1,PLREND+SECTORIDX
       IF SECTORIDX MOD 50=0 THEN
         PRINT ".";
         IF LCL=0 THEN PRINT #3,".";
       END IF
       LSET FLD01S$=SPACE$(41)
       LSET FLD02S$=MKS$(WARPMP%(SECTORIDX,1))
       LSET FLD03S$=MKS$(WARPMP%(SECTORIDX,2))
       LSET FLD04S$=MKS$(WARPMP%(SECTORIDX,3))
       LSET FLD05S$=MKS$(WARPMP%(SECTORIDX,4))
       LSET RECFLD006$=MKS$(WARPMP%(SECTORIDX,5))
       LSET RECFLD007$=MKS$(WARPMP%(SECTORIDX,6))
       LSET FLD08S$=MKS$(0)
       LSET FLD09S$=MKS$(0)
       LSET FLD10S$=MKS$(0)
       LSET FLD11S$=MKS$(0)
       LSET MNTDBL$=MKS$(0)
       LSET FLD13S$=MKS$(0)
       LSET RECFLD014$=MKS$(0)
       LSET RECFLD015$=MKS$(0)
       LSET RECFLD016$=MKS$(0)
       LSET FLD17S$=MKS$(0)
       LSET FLD18S$=MKS$(0)
       LSET RECFL019$=MKS$(0)
       LSET RECFL020$=MKS$(0)
       LSET XHQRAW$=MKS$(0)
       LSET FLD22S$=MKS$(0)
       LSET FLD23S$=MKS$(0)
       LSET RECFL024$=MKS$(0)
       PUT #1,PLREND+SECTORIDX
     NEXT SECTORIDX
     GOSUB 160
     GOSUB 160
     OUTS$="Initializing ports... (Be patient)"
     GOSUB 150
     REDIM WARPMP%(NUMSEC,6)
     WARPMP%(1,1)=1
     WARPMP%(1,2)=1
     WARPMP%(2,1)=3
     WARPMP%(2,2)=1
     WARPMP%(3,1)=5
     WARPMP%(3,2)=1
     WARPMP%(4,1)=7
     WARPMP%(4,2)=1
     FOR SECTORIDX=5 TO NUMPRT
120    RNDLIM=NUMSEC-1
       RNDLIM=FNA+1
       IF WARPMP%(RNDLIM,2)>0 THEN 120
       WARPMP%(SECTORIDX,1)=RNDLIM
       WARPMP%(RNDLIM,2)=1
     NEXT SECTORIDX
     GOSUB 130
     STARTDAY=CURDAY
     GOSUB 160
     OUTS$="   They started producing 10 days ago..."
     GOSUB OUTNOBRF
     GET #1,1
     LSET RECFLD007$=MKS$(PRTEND)
     PUT #1,1
     FOR SECTORIDX=1 TO NUMPRT
       FOR PRODINDX=1 TO 3
         WARPMP%(PRODINDX,3)=INT(RND*31767)+1000
       NEXT PRODINDX
       FOR PRODINDX=4 TO 6
         WARPMP%(PRODINDX,3)=-INT(RND*100)-1
       NEXT PRODINDX
       IF SECTORIDX=1 THEN
         OUTS$="Earth"
       ELSE
         GOSUB 250
       END IF
       PORTTYPE=INT(RND*3)+1
       WARPMP%(7-PORTTYPE,3)=-WARPMP%(7-PORTTYPE,3)
       LSET FLD01S$=OUTS$
       LSET FLD02S$=MKS$(PORTTYPE)
       LSET FLD03S$=MKS$(STARTDAY-10)
       LSET FLD04S$=MKS$(0)
       LSET FLD05S$=MKS$(0)
       LSET RECFLD006$=MKS$(0)
       LSET RECFLD007$=MKS$(WARPMP%(1,3))
       LSET FLD08S$=MKS$(WARPMP%(2,3))
       LSET FLD09S$=MKS$(WARPMP%(3,3))
       LSET FLD10S$=MKS$(WARPMP%(4,3))
       LSET FLD11S$=MKS$(WARPMP%(5,3))
       LSET MNTDBL$=MKS$(WARPMP%(6,3))
       LSET FLD13S$=MKS$(LEN(OUTS$))
       LSET RECFLD015$=MKS$(WARPMP%(SECTORIDX,1))
       LSET RECFLD016$=MKS$(0)
       LSET FLD17S$=MKS$(0)
       LSET RECFLD014$=MKS$(0)
       LSET FLD18S$=MKS$(0)
       LSET RECFL019$=MKS$(0)
       LSET RECFL024$=MKS$(0)
       PUT #1,SECEND+SECTORIDX
       GET #1,WARPMP%(SECTORIDX,1)+PLREND
       LSET FLD08S$=MKS$(SECTORIDX)
       PUT #1,WARPMP%(SECTORIDX,1)+PLREND
       IF 0=SECTORIDX MOD 15 THEN
         PRINT ".";
         IF LCL=0 THEN PRINT #3,".";
       END IF
     NEXT SECTORIDX
     GOSUB 160
     GOSUB 160
     OUTS$="Initializing planets..."
     GOSUB 150
     OUTS$="   Maximum number of planets:"+STR$(NUMPLN)
     GOSUB 150
     GET #1,1
     LSET RECFLD015$=MKS$(PLNEND)
     PUT #1,1
     FOR SECTORIDX=1 TO NUMPLN
       LSET FLD13S$=MKS$(0)
       PUT #1,SECTORIDX+PRTEND
     NEXT SECTORIDX
     GOSUB 160
     OUTS$="Initializing the Xannor..."
     GOSUB 150
     GET #1,PLREND+XHQSEC
     LSET MNTDBL$=MKS$(10000)
     LSET FLD13S$=MKS$(-1)
     PUT #1,PLREND+XHQSEC
     GET #1,PLREND+1
     LSET FLD18S$=MKS$(XHQSEC)
     PUT #1,PLREND+1
     GOSUB 160
     OUTS$="Setting up newspaper file."
     GOSUB 150
     CLOSE #1
     OPEN "O",#1,"YTNEWS.dat"
     OUTS$="** The Prophesy has been fulfilled by "+WINNR$+"!! **"
     PROPHMSG$=OUTS$
     PRINT #1,OUTS$
     PRINT #1,OUTS$
     PRINT #1,OUTS$
     PRINT #1,TIME$+" "+DATE$+" **********************"
     PRINT #1,TIME$+" "+DATE$+" **********************"
     PRINT #1,TIME$+" "+DATE$+" **                  **"
     PRINT #1,TIME$+" "+DATE$+" ** Game Initialized **"
     PRINT #1,TIME$+" "+DATE$+" **                  **"
     PRINT #1,TIME$+" "+DATE$+" **********************"
     PRINT #1,TIME$+" "+DATE$+" **********************"
     CLOSE #1
     GOSUB 160
     OUTS$="Setting up yesterday's newspaper file."
     GOSUB 150
     OPEN "ytynews.dat" FOR OUTPUT AS #1
     PRINT #1,"NO YESTERDAY'S NEWS TO READ!"
     PRINT #1,"NO YESTERDAY'S NEWS TO READ!"
     PRINT #1,"NO YESTERDAY'S NEWS TO READ!"
     PRINT #1,"NO YESTERDAY'S NEWS TO READ!"
     PRINT #1,"NO YESTERDAY'S NEWS TO READ!"
     CLOSE #1
     GOSUB 160
     OUTS$="Initializing the alias file (Matches real name to alias.)"
     GOSUB 150
     CLOSE #1
     OPEN "YTNAME.DAT" FOR OUTPUT AS #1
     PRINT #1,"Dummy,Dummy,Dummy,Dummy"
     CLOSE #1
     GOSUB 160
     OUTS$="Clearing YTRMSG.DAT  (Radio message file)"
     GOSUB 150
     OPEN "YTrmsg.dat" FOR OUTPUT AS #1
     CLOSE #1
     OPEN "ytRMSG.DAT" AS #1 LEN=86
     FIELD #1,4 AS RADIOTORECID$,4 AS RADIOFROMPID$,4 AS RADIODAYNUMB$,72 AS RADIOTEXTMSG$
     LSET RADIOTORECID$=MKS$(50)
     LSET RADIOFROMPID$=MKS$(-2)
     LSET RADIODAYNUMB$=MKS$(-2)
     LSET RADIOTEXTMSG$=PROPHMSG$
     PUT #1,LOF(1)/86+1
     PUT #1,LOF(1)/86+1
     PUT #1,LOF(1)/86+1
     PUT #1,LOF(1)/86+1
     PUT #1,LOF(1)/86+1
     CLOSE #1
     GOSUB 160
     OUTS$=CHR$(7)+"Initialization completed sucessfully!"+CHR$(7)
     GOSUB 150
     IF WINNR$<>"The Sysop" THEN
       GOSUB 160
       OUTS$="Congratulations "+WINNR$+"! You have fulfilled the prophesy!!"
       GOSUB 150
       GOSUB 150
       GOSUB 150
     END IF
     IF LCL=0 THEN
       GOSUB 160
       OUTS$="Returning you to the BBS..."
       GOSUB 150
       FOR PRODINDX=1 TO 2222
       NEXT PRODINDX
     END IF
     CLOSE
     END
' -- Compute current game day number since start year
130  TODAYDATEST$=DATE$
     CURRENTYEAR=VAL(RIGHT$(TODAYDATEST$,2))
     CURRENTMNTH=VAL(LEFT$(TODAYDATEST$,2))
     CURDAY=VAL(MID$(TODAYDATEST$,4,2))
     IF CURRENTYEAR*.25=INT(CURRENTYEAR*.25) AND CURRENTMNTH>2 THEN CURDAY=CURDAY+1
     IF CURRENTMNTH=2 THEN
       CURDAY=CURDAY+31
     ELSE
       IF CURRENTMNTH=3 THEN
         CURDAY=CURDAY+59
       ELSE
         IF CURRENTMNTH=4 THEN
           CURDAY=CURDAY+90
         ELSE
           IF CURRENTMNTH=5 THEN
             CURDAY=CURDAY+120
           ELSE
             IF CURRENTMNTH=6 THEN
               CURDAY=CURDAY+151
             ELSE
               IF CURRENTMNTH=7 THEN
                 CURDAY=CURDAY+181
               ELSE
                 IF CURRENTMNTH=8 THEN
                   CURDAY=CURDAY+212
                 ELSE
                   IF CURRENTMNTH=9 THEN
                     CURDAY=CURDAY+243
                   ELSE
                     IF CURRENTMNTH=10 THEN
                       CURDAY=CURDAY+273
                     ELSE
                       IF CURRENTMNTH=11 THEN
                         CURDAY=CURDAY+304
                       ELSE
                         IF CURRENTMNTH=12 THEN CURDAY=CURDAY+334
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
     IF CURRENTYEAR<STRTYR THEN CURRENTYEAR=CURRENTYEAR+100
     IF CURRENTYEAR<>STRTYR THEN
       FOR DAYTMP=STRTYR TO CURRENTYEAR-1
         CURDAY=CURDAY+365
         IF DAYTMP*.25=INT(DAYTMP*.25) THEN CURDAY=CURDAY+1
         IF CURRENTYEAR<>STRTYR THEN 140
       NEXT DAYTMP
     END IF
140  RETURN
' -- Output line to console and remote COM port
150  IF LCL=0 THEN PRINT #3,OUTS$+CHR$(10)
     PRINT OUTS$
     RETURN
' -- Output blank line to console and remote COM port
160  OUTS$=""
     GOSUB 150
     RETURN
' -- Output text without trailing newline
OUTNOBRF:
     PRINT OUTS$;
     IF LCL=0 THEN PRINT #3,OUTS$;
     RETURN
' -- Open YTDATA.DAT and map the 137-byte record fields
180  CLOSE #1
     OPEN "ytdata.dat" AS #1 LEN=137
     FIELD #1,41 AS FLD01S$,4 AS FLD02S$,4 AS FLD03S$,4 AS FLD04S$,4 AS FLD05S$,4 AS RECFLD006$,4 AS RECFLD007$,4 AS FLD08S$,4 AS FLD09S$,4 AS FLD10S$,4 AS FLD11S$,4 AS MNTDBL$,4 AS FLD13S$, _
       4 AS RECFLD014$,4 AS RECFLD015$,4 AS RECFLD016$,4 AS FLD17S$,4 AS FLD18S$,4 AS RECFL019$,4 AS RECFL020$,4 AS XHQRAW$,4 AS FLD22S$,4 AS FLD23S$,4 AS RECFL024$
     RETURN
' -- Load existing game configuration and player sectors from YTDATA.DAT
LOADHD:
     IF LOF(1)=0 THEN
       PRINT
       PRINT
       OUTS$=CHR$(7)+"ERROR! OLD DATA FILES NOT FOUND!!!!!!!!!!!!!!!!!!!!!!!!"+CHR$(7)
       GOSUB 150
       CLOSE
       KILL "YTDATA.DAT"
       END
     END IF
     GET #1,1
     SCRFIL$=LEFT$(FLD01S$,CVS(FLD02S$))
     STRTYR=CVS(FLD03S$)
     STTRNS=CVS(FLD04S$)
     PLREND=CVS(FLD05S$)
     SECEND=CVS(RECFLD006$)
     PRTEND=CVS(RECFLD007$)
     PLNEND=CVS(RECFLD015$)
     STFTRS=CVS(FLD08S$)
     STCRED=CVS(FLD09S$)
     STHLDS=CVS(FLD10S$)
     DELAGE=CVS(FLD11S$)
     LOCSCRN=CVS(FLD13S$)
     LOTDAY=CVS(FLD17S$)
     GENQTY=CVS(FLD18S$)
     XHQSEC=CVS(XHQRAW$)
     MXHLDS=CVS(FLD22S$)
     IF XHQSEC=0 THEN
       LSET XHQRAW$=MKS$(85)
       PUT #1,1
       XHQSEC=85
     END IF
     IF GENQTY<20 OR GENQTY>300 THEN GENQTY=200
     IF SCRFIL$="" THEN SCRFIL$="NUL"
     IF LOCSCRN<-1 OR LOCSCRN>0 OR LCL THEN LOCSCRN=-1
     IF LOTDAY<1 THEN LOTDAY=1
     IF MXHLDS<5 OR MXHLDS>1000 THEN MXHLDS=50
     IF PLRSECS(1)=0 THEN
       FOR SECTORIDX=2 TO PLREND
         GET #1,SECTORIDX
         PLRSECS(SECTORIDX)=CVS(RECFLD006$)
         IF CVS(FLD23S$)>0 THEN
           LSET FLD23S$=MKS$(-CVS(FLD23S$))
           PUT #1,SECTORIDX
         END IF
         IF CVS(FLD23S$)<0 THEN PLRSECS(SECTORIDX)=-PLRSECS(SECTORIDX)
       NEXT SECTORIDX
       PLRSECS(1)=1
     END IF
     RETURN
' -- Trim spaces and title-case FULLNAM$
CASEADJ:
     INWORDFLAGV=0
     IF FULLNAM$="" THEN RETURN
     WHILE LEFT$(FULLNAM$,1)=" "
       FULLNAM$=RIGHT$(FULLNAM$,LEN(FULLNAM$)-1)
     WEND
     WHILE RIGHT$(FULLNAM$,1)=" "
       FULLNAM$=LEFT$(FULLNAM$,LEN(FULLNAM$)-1)
     WEND
     WHILE INSTR(FULLNAM$,"  ")>0
       FULLNAM$=LEFT$(FULLNAM$,INSTR(FULLNAM$,"  "))+RIGHT$(FULLNAM$,LEN(FULLNAM$)-INSTR(FULLNAM$,"  ")-1)
     WEND
     FOR CHARPOSINDX=1 TO LEN(FULLNAM$)
       CHARASCIICD=ASC(MID$(FULLNAM$,CHARPOSINDX,1))
       IF INWORDFLAGV=0 AND CHARASCIICD>96 AND CHARASCIICD<123 THEN
         MID$(FULLNAM$,CHARPOSINDX,1)=CHR$(CHARASCIICD-32)
       ELSE
         IF INWORDFLAGV=1 AND CHARASCIICD>64 AND CHARASCIICD<91 THEN MID$(FULLNAM$,CHARPOSINDX,1)=CHR$(CHARASCIICD+32)
       END IF
       INWORDFLAGV=1
       IF (CHARASCIICD<65 OR CHARASCIICD>90 AND CHARASCIICD<96 OR CHARASCIICD>123) AND CHARASCIICD<>39 THEN INWORDFLAGV=0
     NEXT CHARPOSINDX
     RETURN
' -- Breadth-first search to verify sector connectivity from Sector 1
210  BFSCURNODEV%=1
     BFSHEADINDX%=1
     BFSTAILINDX%=1
     REDIM BFSQUEUETBL%(NUMSEC+1,1)
     BFSQUEUETBL%(1,1)=DAYTMP
     BFSQUEUETBL%(DAYTMP,0)=-1
220  BFSCURNODEV%=BFSQUEUETBL%(BFSHEADINDX%,1)
     BFSNEXTNODE%=WARPMP%(BFSCURNODEV%,1)
     GOSUB 240
     BFSNEXTNODE%=WARPMP%(BFSCURNODEV%,2)
     GOSUB 240
     BFSNEXTNODE%=WARPMP%(BFSCURNODEV%,3)
     GOSUB 240
     BFSNEXTNODE%=WARPMP%(BFSCURNODEV%,4)
     GOSUB 240
     BFSNEXTNODE%=WARPMP%(BFSCURNODEV%,5)
     GOSUB 240
     BFSNEXTNODE%=WARPMP%(BFSCURNODEV%,6)
     GOSUB 240
     BFSHEADINDX%=BFSHEADINDX%+1
     IF NOT (BFSQUEUETBL%(DSTSECTR,0)<>0 OR BFSHEADINDX%>BFSTAILINDX%) THEN 220
     IF BFSHEADINDX%>BFSTAILINDX% THEN
       LOCATE ,1
       OUTS$="*** Error - No Path to sector"+STR$(CHKSECTR)+"!!"
       GOSUB 150
       BFSQUEUETBL%(DAYTMP,1)=0
230    RNDLIM=INT((CHKSECTR-1)*RND)+1
       IF WARPMP%(RNDLIM,6)<>0 THEN 230
       WARPMP%(RNDLIM,6)=CHKSECTR
       WARPMP%(CHKSECTR,6)=RNDLIM
       OUTS$="Sector"+STR$(CHKSECTR)+" has been linked to sector"+STR$(RNDLIM)
       GOSUB 150
       RETURN
     END IF
     RETURN
' -- Enqueue unvisited neighbor sector in BFS
240  IF BFSQUEUETBL%(BFSNEXTNODE%,0)<>0 THEN RETURN
     BFSQUEUETBL%(BFSNEXTNODE%,0)=BFSCURNODEV%
     BFSTAILINDX%=BFSTAILINDX%+1
     BFSQUEUETBL%(BFSTAILINDX%,1)=BFSNEXTNODE%
     REACHFLG%(BFSNEXTNODE%)=-1
     RETURN
' -- Random syllable-based starport name generator
250  IF LOADED=0 THEN
       FOR SYLCNT=1 TO 99999
         READ OUTS$
         IF OUTS$="***" THEN 260
       NEXT SYLCNT
260    SYLCNT=SYLCNT-1
       RESTORE
       LOADED=1
       REDIM SYLLAB$(SYLCNT)
       FOR SYLIDX=1 TO SYLCNT
         READ OUTS$
         IF LEN(OUTS$)>4 THEN
           MID$(OUTS$,1,1)=CHR$(ASC(LEFT$(OUTS$,1)) AND 223)
           OUTS$=" "+OUTS$
         END IF
         SYLLAB$(SYLIDX)=OUTS$
       NEXT SYLIDX
     END IF
     OUTS$=""
     FOR SYLIDX=1 TO INT(RND*RND*3)+2
       OUTS$=OUTS$+SYLLAB$(INT(RND*SYLCNT)+1)
     NEXT SYLIDX
     IF LEFT$(OUTS$,1)=" " THEN OUTS$=RIGHT$(OUTS$,LEN(OUTS$)-1)
     MID$(OUTS$,1,1)=CHR$(ASC(LEFT$(OUTS$,1)) AND 223)
     RETURN
     DATA ing,bat,ton,son,tha,cut,ed,stro,a,e,i,o,u,y,ook,eek,unt,or,ar,er,ma,ba
     DATA ra,oi,wer,war,cut,rut,mud,cad,cud,cod,er,wo,ang,ong,thro,thru,thra,ou
     DATA ca,ba,ra,ta,org,orp,ick,ock,ack,dow,dog,ann,al,ind,moo,boo,zoo,too,who
     DATA town,ville,burg,uck,aan,ton,tan,tor,og,den,dan,don,in,on,an,ly,jo,do,flat
     DATA ban,ash,ent,bol,ish,bom,tion,ound,ace,ode,bra,ive,rid,upt,ant,ted,flam
     DATA dul,ism,ture,ock,uzzy,asm,liv,gog,sau,au,ness,oot,scro,the,erm,ium,tri
     DATA out,oint,nom,mer,erk,our,fem,ale,dis,dix,cem,cha,zy,vis,oast,oad,pred,pes
     DATA non,met,tin,hop,gy,gam,xan,ex,croo,clea,bro,crim,nud,mas,hy,her,him,ex
     DATA won,for,maar,tun,nut,mad,dam,god,rod,wag,hut,mat,sum,mus,tor,rot,bug,dell
     DATA bag,fag,gag,rag,sum,rat,tar,umb,mix,max,der,red,mur,rum,hot,cut,ute,man
     DATA bot,star,port,net,pla,ship,ore,equ,org,oat,ote,oll,all,ill,ear,bro,rom
     DATA bre,bri,xig,sox,six,sex,sax,sux,pi,qui,quo,qua,que,pop,bop,flo,fla,fle
     DATA ele,tron,ic,mon,tor,spea,ker,raid,ship,box,ette,lan,der,cal,car,pet,org
     DATA flop,flap,flip,ink,wow,mis,sile,plas,ma,bolt,gun,bang,shield,cloak,anti
     DATA glen,ade,fern,wood,tree,pond,lake,river,sky,red,blue,white,green,pink,bi
     DATA orange,yellow,slow,fast,half,big,small,tiny,purple,main,sub,trac,mini
     DATA wiz,ard,demon,rock,metal,hull,full,stic,stat,ic,fere,inter,space,dock
     DATA ice,one,two,three,four,five,six,seven,eight,nine,ten,eleven,twelve,new
     DATA thirteen,teen,boat,end,good,cove,hole,reef,bad,light,dark,little,old
     DATA mono,stereo,quad,triple,single,worm,snake,le,sion,ion,cannon,if,she,he
     DATA double,reactor,turbo,lift,proton,torpedo,warp,drive,hope,fear,happy,cat
     DATA unit,computer,central,serial,parallel,door,hatch,shoot,fire,pan,tube
     DATA display,key,board,mouse,trak,ball,trade,sell,buy,lost,last,word,work,up
     DATA down,out,throu,under,over,left,right,dead,live,forsaken,place,lonely,yes
     DATA silver,gold,credit,rich,poor,king,prince,princess,darth,vader,walker
     DATA toad,frog,turtle,lion,moose,breath,body,soul,cry,love,smile,klick,black
     DATA suck,sock,sick,sack,coal,nuclear,oil,water,oxygen,less,void,empty,vacume
     DATA moon,asteroid,planet,ring,nova,super,event,horizon,broken,fix,repair,no
     DATA dino,saur,rex,park,jeep,truck,robot,droid,castle,wolf,lamb,chop,burger
     DATA roll,bun,pickle,radiation,danger,safe,bar,drink,farm,factory,food,eat
     DATA kill,kiss,kick,push,pull,button,lever,awful,wonderful,many,few,men,women
     DATA boy,girl,kid,son,wife,daughter,husband,tire,rim,cap,hub,trunk,hood,wind
     DATA rain,snow,thunder,twist,earth,volcano,ocean,sea,world,marine,lick,bite
     DATA ping,pong,joy,stick,crew,worth,thing,life,death,shot,run,away,sleep,wake
     DATA shore,leave,land,piss,beer,wine,whiskey,card,house,pool,table,pin,screw
     DATA pay,mega,kilo,micro,brain,giga,tetra,radio,beam,tune,antenna,dish,luck
     DATA alien,xannor,merc,sale,price,quarter,maxi,top,bottom,center,fail,try,smell
     DATA virus,trojan,horse,modem,game,room,boss,captain,mutiny,officer,science
     DATA vid,mine,boom,able,great,blood,nose,eyes,hand,foot,feet,mouth,teeth,bone
     DATA cave,elec,finger,open,close,stuck,hate,sink,pipe,drain,watt,circuit,queen
     DATA chip,wire,power,torus,rotate,binary,crap,puke,spit,look,that,this,short
     DATA cheap,free,bird,chicken,ranch,clear,wave,ride,bow,stern,aft,fore,more
     DATA data,bit,byte,disk,mother,father,brother,sister,wall,floor,window,shut
     DATA gram,ounce,pound,ton,mile,inch,yard,meter,centi,milli,fusion,fission,sniff
     DATA ugly,pretty,nice,rotten,muddy,sandy,flower,pot,thorn,leaf,sexy,talk,trans
     DATA nude,naked,lick,strip,strap,bare,bear,deer,dear,holo,deck,bridge,butt,hip
     DATA plant,sword,knife,armor,murder,rape,pilliage,burn,rob,give,take,show,extra
     DATA buck,proof,shake,fries,illegal,widow,maker,ass,quick,sand,some,laser,freak
     DATA tooth,nail,hook,crook,pirate,hyper,grass,sun,fish,breed,dick,slit,bush
     DATA greed,insect,beast,cook,arm,leg,knee,elbow,ceti,alpha,beta,omega,burbon
     DATA vodka,scotch,corn,wheat,grain,alcohol,drunk,stoned,joint,bong,smoke,year
     DATA day,week,time,century,millenium,hour,minute,second,first,third,engine
     DATA impulse,thrust,money,platinum,iron,lead,titanium,uranium,steel,plastic
     DATA glass,meteor,comet,card,dice,poker,gamble,slot,machine,cool,cold,hot
     DATA warm,frozen,liquid,gas,matter,crimsom,blush,scarlet,dwarf,monster,burning
     DATA giant,puppy,puss,kitten,dragon,lizard,snag,snatch,grab,grub,fly,crash
     DATA disease,plague,revolt,civil,rest,fuel,energy,motor,servo,control,panel
     DATA fever,neutron,electron,storm,acid,base,melt,freeze,thaw,glad,wreck,apple
     DATA birth,death,kong,blank,draw,burp,fart,belch,itch,scratch,jump,hop,wiggle
     DATA angry,lash,large,huge,egg,couch,potatoe,boron,misty,stupid,smart,genious
     DATA baron,lord,mess,baggage,plane,air,hammer,wrench,dream,saw,drill,dill,pad
     DATA shirt,shoes,pants,dress,blouse,hat,panties,shorts,sad,jock,rub,code
     DATA cube,square,pyramid,rectangle,circle,cover,bull,cow,udder,whip,chain
     DATA kinky,pie,cake,aqua,island,doctor,nurse,ruin,heal,heel,toe,slave,destiny
     DATA breast,limb,equal,penny,share,shore,sure,tour,stare,fare,ware,hair,skin
     DATA monkey,gorilla,camel,kangeroo,alligator,crocodile,tear,swamp,mire,bog
     DATA tractor,lightning
     DATA "***"
