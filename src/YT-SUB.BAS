' ============================================================================
' YT-SUB.BAS - Yankee Trader Primary Subroutines Module
'
' Linked with YT.BAS and YT-SUB2.BAS into YT.EXE. Implements ANSI/COM terminal
' I/O, sector display, BFS pathfinding, combat, planetary warfare, starport
' gambling/lottery, radio messaging, scoreboard, and Xannor HQ encounters.
' ============================================================================
     DIM SHARED BASEPRC(3),WARPTBL(6),SHIPTBL(30),PLNSTOK#(9),PLNPROD(9),PLRDATA(51,1),PLNBONP(9),PATHQUE%(3000,1),SPYLIST%(3,1),TEAMMBR(4)
     COMMON SHARED STARTYR,SHRSV01,DROPFLN$,BASEPRC(),SHRSV03,BGCOLOR,SHRSV04,WORMHD1,WORMHD2,BLINKFG,SHRSV05,SHRSV06$,CURDAYN,CMDARGS,SHRSV08,WARPTBL(),SHRSV09,SHIPTBL(),FGCOLOR,REALFST$,ALSFSTN$, _
       SHRSV12,RECFL01$,RECFL02$,RECFL03$,RECFL04$,RECFL05$,RECFL06$,RECFL07$,RECFL08$,RECFL09$,RECFL10$,RECFL11$,RECFL12$,RECFL13$,RECFL14$,RECFL15$,RECFL16$,RECFL17$,SHRSV13$,SHRSV14,RECFL20$, _
       RECFL21$,RECFL22$,RECFL23$,RECFL24$,RECFL25$,SHRSV16,SHRSV17$,SHRSV18$,SHRSV19$,SHRSV20$,BOLDFG1,NXTTICK,PLNRECN,LOCALMD,ALSLSTN$,SCOREFL$,PLNENDR,SHRSV26,PLRENDR,SECENDR,PRTENDR,GENPRTS, _
       SHRSV28,PLNSTOK#(),CURPORT,PLNPROD(),SHRSV29,PLRDATA(),MAXHLDS,PLNBONP(),PLRRECN,PLRNAME$,CURSECT,TURNSPD,SHRSV33,BBSNAME$,SHRSV35$,SHRST36$,SHRSV37$,LOTPLAY,PLRCRED#,PATHQUE%(),SECRECN, _
       SHRSV41,SHRSV42,SHRSV43,SHRSV44,SHRS45D#,LOCSCRN,SHRSV48,SPYLIST%(),SHRST49$,SHRSV50$,SHRSV51,TEAMMBR(),TURNSLF,SHRSV53,SHRSV54,SHRSV55,ENDTIME,SHRSV57,SHRSV58,TIMLFT$,SAMETM,SHRS59$,SHRS60$,SHRS61,SHRS62,SHRS63,SHRS64,TYPAHD$
     BASEPRC(1)=20-RND*5+RND*5
     BASEPRC(2)=30-RND*7+RND*7
     BASEPRC(3)=40-RND*10+RND*10
' ----------------------------------------------------------------------------
' DISPLAYSTARSYSTEM - Display current sector details, warps, starport, planet, ships, and fighters
' ----------------------------------------------------------------------------
     SUB DISPLAYSTARSYSTEM(SEC,SECMSG$) STATIC
       CALL PRINTLINE("")
       FGCOLOR=3
       CALL CPRINT("Scanning Starmap Database...")
       CALL PRINTLINE("")
       FGCOLOR=7
       CALL CPRINT("Owned ports show the name of the owner preceeded by a "+CHR$(34)+">"+CHR$(34)+".")
       CALL PRINTLINE("")
       ERASE PATHQUE%
       GET #1,PLRRECN
       DS01=CVS(RECFL14$)
       DS02=CVS(RECFL06$)
       PATHQUE%(DS02,0)=0
       PATHQUE%(DS02,1)=-1
       DS03=0
       DS04=0
       DS05=0
       DSV01=4
       DSV02=0
LDS01:
       IF DS02<>0 THEN
         GET #1,DS02+PLRENDR
         REDIM DSV03%(5)
         DSV03%(0)=CVS(RECFL02$)
         DSV03%(1)=CVS(RECFL03$)
         DSV03%(2)=CVS(RECFL04$)
         DSV03%(3)=CVS(RECFL05$)
         DSV03%(4)=CVS(RECFL06$)
         DSV03%(5)=CVS(RECFL07$)
         DSV04=DSV03%(0)
         GOSUB LDS02
         DSV04=DSV03%(1)
         GOSUB LDS02
         DSV04=DSV03%(2)
         GOSUB LDS02
         DSV04=DSV03%(3)
         GOSUB LDS02
         DSV04=DSV03%(4)
         GOSUB LDS02
         DSV04=DSV03%(5)
         GOSUB LDS02
         DSV05=0
         DSV06=0
         IF CVS(RECFL08$) THEN
           CALL DAYNUMBER(CURDAYN,STARTYR)
           GET #1,CVS(RECFL08$)+SECENDR
           DSV05=CVS(RECFL02$)
           DSV06=CVS(RECFL16$)
           DSV07=0
           IF DS01<>0 THEN
             FOR DSV08=1 TO 4
               IF TEAMMBR(DSV08)=DSV06 THEN DSV07=-1
             NEXT DSV08
           END IF
           IF (SEC=DSV05 AND SEC<4 AND SECMSG$="S" OR SEC<4 AND SEC<>DSV05 AND SECMSG$="B" OR SEC=4 OR SEC=5 AND DSV06<>PLRRECN AND DSV06>0 AND DSV07 OR SEC=6 AND DSV06=PLRRECN OR SEC=7 AND (DS01>0 _
        AND NOT DSV07 OR DS01=0) AND DSV06<>PLRRECN AND DSV06>0 OR SEC=8 AND DSV06=0) AND DSV05<>0 THEN
             REDIM A(3),B(3),C(3),D(3)
             A(1)=CVS(RECFL04$)
             A(2)=CVS(RECFL05$)
             A(3)=CVS(RECFL06$)
             B(1)=CVS(RECFL07$)
             B(2)=CVS(RECFL08$)
             B(3)=CVS(RECFL09$)
             C(1)=CVS(RECFL10$)
             C(2)=CVS(RECFL11$)
             C(3)=CVS(RECFL12$)
             DSV06=CVS(RECFL16$)
             E=CURDAYN
             DS=TIMER/60
             CURDAYN=CURDAYN-CVS(RECFL03$)+(DS-CVS(RECFL17$))/1440
             IF CURDAYN>10 OR CURDAYN<0 THEN CURDAYN=10
             FOR D1=1 TO 3
               A(D1)=A(D1)+B(D1)*CURDAYN
               IF A(D1)/10>B(D1) THEN B(D1)=A(D1)/10
               D(D1)=INT(BASEPRC(D1)*(1-C(D1)*A(D1)/(B(D1)*1000))+.5)
               IF D(D1)<1 THEN D(D1)=1
             NEXT D1
             IF NOT DS05 THEN
               FGCOLOR=1
               CALL CPRINT("Distance:"+STR$(DS04))
               DSV01=DSV01+1
             END IF
             D2$=" Ore @"
             D3$=" Org @"
             D4$=" Equ @"
             IF CVS(RECFL02$)=3 THEN D2$="S"+D2$ ELSE D2$="B"+D2$
             IF CVS(RECFL02$)=2 THEN D3$="S"+D3$ ELSE D3$="B"+D3$
             IF CVS(RECFL02$)=1 THEN D4$="S"+D4$ ELSE D4$="B"+D4$
             D2$=D2$+RIGHT$(" "+STR$(D(1)),3)+"  "
             D3$=D3$+RIGHT$(" "+STR$(D(2)),3)+"  "
             D4$=D4$+RIGHT$(" "+STR$(D(3)),3)
             DS1#=INT((B(1)+B(2)+B(3))/10000+.5)
             DS2$=RIGHT$("      "+STR$(DS1#)+"K  ",7)
             FGCOLOR=2
             DS06$=LEFT$(RECFL01$,CVS(RECFL13$))
             IF DSV06 THEN BOLDFG1=1
             CALL SHOW("Sector:"+LEFT$(STR$(DS02)+"      ",6))
             IF DS02=1 THEN
               D2$=""
               D3$=""
               D4$=""
               DS2$=""
               DS06$="** Earth **"
             END IF
             IF DSV05=3 THEN FGCOLOR=7 ELSE FGCOLOR=6
             CALL CSHOW(D2$)
             IF DSV05=2 THEN FGCOLOR=7 ELSE FGCOLOR=6
             CALL CSHOW(D3$)
             IF DSV05=1 THEN FGCOLOR=7 ELSE FGCOLOR=6
             CALL CSHOW(D4$)
             FGCOLOR=2
             CALL SHOW(DS2$)
             FGCOLOR=3
             IF DS02<>1 AND DSV06 THEN
               FGCOLOR=1
               GET #1,DSV06
               DS06$="> "+RECFL01$
               CALL CAPIT(DS06$)
             END IF
             IF DSV06=PLRRECN THEN FGCOLOR=5
             IF DS02=1 THEN
               FGCOLOR=3
               BLINKFG=1
             END IF
             CALL CPRINT(LEFT$(DS06$,26))
             DS05=-1
             DSV01=DSV01+1
           END IF
         END IF
         IF DSV02 THEN DSV01=0
         DS02=PATHQUE%(DS02,0)
         IF DSV01>22 THEN
           DSV01=0
           FGCOLOR=3
           CALL CSHOW("More? [Y]es [N]o [+] Continuous [Y] ")
           DS07$=""
           WHILE DS07$<>"Y" AND DS07$<>"N" AND DS07$<>"+"
             CALL CARRIER
             DS07$=INKEY$
             IF LOCALMD=0 THEN IF NOT EOF(3) THEN DS07$=INPUT$(1,#3)
             IF CHR$(13)=DS07$ THEN DS07$="Y"
             CALL TOUPPER(DS07$)
           WEND
           CALL PRINTLINE(DS07$)
           IF DS07$="+" THEN DSV02=1
           IF DS07$="N" THEN GOTO D5
         END IF
       END IF
       IF DS02<>0 THEN GOTO LDS01
       DS02=DS03
       DS03=0
       DS05=0
       DS04=DS04+1
       IF DS02<>0 THEN GOTO LDS01
D5:
       CALL PRINTLINE("")
       EXIT SUB
LDS02:
       IF DSV04=0 OR PATHQUE%(DSV04,1)<>0 THEN RETURN
       PATHQUE%(DSV04,1)=-1
       IF DS03=0 THEN
         DS03=DSV04
         RETURN
       END IF
       IF DS03>DSV04 THEN
         PATHQUE%(DSV04,0)=DS03
         DS03=DSV04
         RETURN
       END IF
       D6=DS03
       WHILE PATHQUE%(D6,0)<DSV04 AND PATHQUE%(D6,0)>0
         D6=PATHQUE%(D6,0)
       WEND
       PATHQUE%(DSV04,0)=PATHQUE%(D6,0)
       PATHQUE%(D6,0)=DSV04
       RETURN
     END SUB
' ----------------------------------------------------------------------------
' TUNE - Play PC speaker sound effect if sound is enabled
' ----------------------------------------------------------------------------
     SUB TUNE(SND) STATIC
       IF SND=0 THEN EXIT SUB
       IF SHRSV16=0 THEN
         IF SND=2 OR SND=4 THEN EXIT SUB
         IF LOCALMD=0 AND SHRS62 THEN PRINT #3,CHR$(7);
         IF LOCSCRN AND SHRSV48 THEN PLAY "T255L63o4be"
         EXIT SUB
       END IF
       IF SND=1 THEN TN1$="MBO4L32P32CP64CP64CP64L16EP64L32CP64L12E"
       IF SND=2 THEN TN1$="MBO1L64P32CEDFEGFAGBAO5BAGFEDC"
       IF SND=3 THEN TN1$="MBO2L2P32CL3CL8CP32L3CP6E-L8DL3DL8CL3CO1L8BO2L1C"
       IF SND=4 THEN TN1$="MBT128O5L48P64CP64C"
       IF SND=5 THEN TN1$="MBO1L64P8CdGCdGCdGCDGCGD"
       IF SND=6 THEN TN1$="MBO2T200L64FBEAP8FBEAP8FBEAP4FBEAP8FBEAP8FBEAP4T128"
       IF SND=7 THEN TN1$="MBO6L64T128GADO3BAGFEDCO2BAGFEDCO1BAGFEDCP16"
       IF SND=8 THEN TN1$="MBO4T128L64CGCGCGP16CGCGCGP16CGCGCGP16"
       IF SND=9 THEN TN1$="MBT64L64O3CEFADFGL16B"
       IF LOCALMD=0 AND SHRS62 THEN PRINT #3,CHR$(27);"[";TN1$;CHR$(14);
       IF LOCSCRN AND SHRSV48 THEN PLAY TN1$
       TN1$=""
     END SUB
' ----------------------------------------------------------------------------
' FINDPATH - Breadth-first search shortest warp path between two sectors
' ----------------------------------------------------------------------------
     SUB FINDPATH(STARTSECTR,TARGETSECT,PATHLENGTH) STATIC
       FPVAR00001%=1
       FPVAR0001%=1
       ERASE PATHQUE%
       IF STARTSECTR=TARGETSECT THEN
         PATHQUE%(0,0)=STARTSECTR
         PATHQUE%(0,1)=0
         PATHQUE%(STARTSECTR,1)=0
         EXIT SUB
       END IF
       PATHQUE%(1,1)=STARTSECTR
       PATHQUE%(STARTSECTR,0)=-1
       IF PATHLENGTH THEN
         FOR FPVAR0002=1 TO 30
           PATHQUE%(SHIPTBL(FPVAR0002),0)=SHIPTBL(FPVAR0002)
           IF SHIPTBL(FPVAR0002)=STARTSECTR OR SHIPTBL(FPVAR0002)=TARGETSECT THEN FPVAR00001%=2
         NEXT FPVAR0002
       END IF
       WHILE PATHQUE%(TARGETSECT,0)=0 AND FPVAR00001%<=FPVAR0001%
         FPVAR0003%=PATHQUE%(FPVAR00001%,1)
         GET #1,FPVAR0003%+PLRENDR
         FPVAR0004%=CVS(RECFL02$)
         FPVAR0005%=CVS(RECFL03$)
         FPVAR0006%=CVS(RECFL04$)
         FPVAR0007%=CVS(RECFL05$)
         FPVAR0008%=CVS(RECFL06$)
         FPVAR0009%=CVS(RECFL07$)
         IF PATHQUE%(FPVAR0004%,0)=0 THEN
           PATHQUE%(FPVAR0004%,0)=FPVAR0003%
           FPVAR0001%=FPVAR0001%+1
           PATHQUE%(FPVAR0001%,1)=FPVAR0004%
         END IF
         IF PATHQUE%(FPVAR0005%,0)=0 THEN
           PATHQUE%(FPVAR0005%,0)=FPVAR0003%
           FPVAR0001%=FPVAR0001%+1
           PATHQUE%(FPVAR0001%,1)=FPVAR0005%
         END IF
         IF PATHQUE%(FPVAR0006%,0)=0 THEN
           PATHQUE%(FPVAR0006%,0)=FPVAR0003%
           FPVAR0001%=FPVAR0001%+1
           PATHQUE%(FPVAR0001%,1)=FPVAR0006%
         END IF
         IF PATHQUE%(FPVAR0007%,0)=0 THEN
           PATHQUE%(FPVAR0007%,0)=FPVAR0003%
           FPVAR0001%=FPVAR0001%+1
           PATHQUE%(FPVAR0001%,1)=FPVAR0007%
         END IF
         IF PATHQUE%(FPVAR0008%,0)=0 THEN
           PATHQUE%(FPVAR0008%,0)=FPVAR0003%
           FPVAR0001%=FPVAR0001%+1
           PATHQUE%(FPVAR0001%,1)=FPVAR0008%
         END IF
         IF PATHQUE%(FPVAR0009%,0)=0 THEN
           PATHQUE%(FPVAR0009%,0)=FPVAR0003%
           FPVAR0001%=FPVAR0001%+1
           PATHQUE%(FPVAR0001%,1)=FPVAR0009%
         END IF
         FPVAR00001%=FPVAR00001%+1
       WEND
       IF FPVAR00001%>FPVAR0001% THEN
         CALL PRINTLINE("")
         CALL PRINTLINE("")
         BLINKFG=1
         CALL CPRINT("*** You can't get there without going someplace you dont want to!")
         PATHQUE%(STARTSECTR,1)=0
         PATHLENGTH=1
         EXIT SUB
       END IF
       FPVAR00001%=TARGETSECT
       WHILE PATHQUE%(FPVAR00001%,0)<>-1
         PATHQUE%(PATHQUE%(FPVAR00001%,0),1)=FPVAR00001%
         FPVAR00001%=PATHQUE%(FPVAR00001%,0)
       WEND
       PATHQUE%(TARGETSECT,1)=0
       PATHLENGTH=0
     END SUB
' ----------------------------------------------------------------------------
' TITLEPAGE - Display the Yankee Trader title banner and version header
' ----------------------------------------------------------------------------
     SUB TITLEPAGE(VERSTRING$) STATIC
       CALL PRINTLINE("")
       CALL PRINTLINE("")
       CALL PRINTLINE("")
       CALL CENTERLINE("Yankee Trader")
       CALL CENTERLINE("By Alan Davenport")
       CALL CENTERLINE("Copyright (c) 1989,1990,1991,1992,1993,1994 Alan Davenport")
       CALL PRINTLINE("")
       CALL CENTERLINE("BBS Number 1-717-686-3037 -=- Fidonet 1:13/75")
       CALL PRINTLINE("")
       CALL CENTERLINE(VERSTRING$)
       CALL PRINTLINE("")
       CALL CHECKREG
       CALL CENTERLINE(SHRSV35$)
       CALL PRINTLINE("")
       CALL CENTERLINE(SHRSV37$)
       CALL PRINTLINE("")
       IF NOT LOTPLAY THEN CALL DELAY(10!) ELSE CALL DELAY(2!)
     END SUB
' ----------------------------------------------------------------------------
' LOGONMSG - Display logon/welcome notices and game status messages
' ----------------------------------------------------------------------------
     SUB LOGONMSG(MSGCHOICE) STATIC
       GET #1,PLRRECN
       LGVAR0001=CVS(RECFL02$)
       PLRNAME$=LEFT$(RECFL01$,CVS(RECFL13$))
       IF MSGCHOICE=LGVAR0001 THEN CALL PRINTLINE("You have been on today.")
       LGVAR0002=CVS(RECFL03$)
       LGVAR0003=CVS(RECFL04$)
       LSET RECFL02$=MKS$(MSGCHOICE)
       IF MSGCHOICE<>LGVAR0001 THEN
         IF LGVAR0003<SHRS61 THEN
           LGVAR0003=SHRS61
           LSET RECFL04$=MKS$(LGVAR0003)
         END IF
         LSET SHRSV13$=MKS$(0)
       END IF
       PUT #1,PLRRECN
       CALL ADDNEWS("-=*=- "+TIME$+" "+PLRNAME$+" Logged on -=*=-")
       IF LGVAR0002=0 THEN EXIT SUB
       CALL PRINTLINE("")
       LGVAR0004$="You have been killed by "
       BLINKFG=1
       IF LGVAR0002=-1 THEN CALL CPRINT(LGVAR0004$+"The Xannor!")
       IF LGVAR0002=-2 THEN CALL CPRINT(LGVAR0004$+"mercenaries!")
       IF LGVAR0002=-98 THEN CALL CPRINT(LGVAR0004$+"a deleted player.")
       IF LGVAR0002=PLRRECN THEN
         CALL PRINTLINE("You managed to kill yourself on your last time on.")
         IF MSGCHOICE=LGVAR0001 THEN
           CALL PRINTLINE("")
           BLINKFG=1
           FGCOLOR=7
           CALL CPRINT("You will be allowed to play again tomorrow!")
           CLOSE
           END
         END IF
       END IF
       IF LGVAR0002>1 AND LGVAR0002<=PLRENDR AND LGVAR0002<>PLRRECN THEN
         GET #1,LGVAR0002
         BLINKFG=1
         IF CVS(RECFL13$)<>0 THEN CALL CPRINT(LEFT$(RECFL01$,CVS(RECFL13$))+" destroyed your ship!")
       END IF
       CALL NEWSHIP(MSGCHOICE,PLRRECN)
       CALL DELAY(5!)
     END SUB
' ----------------------------------------------------------------------------
' CAPIT - Trim extra spaces and capitalize the first letter of each word
' ----------------------------------------------------------------------------
     SUB CAPIT(CAPTEXTIN$) STATIC
       CPVAR0001=0
       IF CAPTEXTIN$="" THEN EXIT SUB
       WHILE LEFT$(CAPTEXTIN$,1)=" "
         CAPTEXTIN$=RIGHT$(CAPTEXTIN$,LEN(CAPTEXTIN$)-1)
       WEND
       WHILE RIGHT$(CAPTEXTIN$,1)=" "
         CAPTEXTIN$=LEFT$(CAPTEXTIN$,LEN(CAPTEXTIN$)-1)
       WEND
       WHILE INSTR(CAPTEXTIN$,"  ")>0
         CAPTEXTIN$=LEFT$(CAPTEXTIN$,INSTR(CAPTEXTIN$,"  "))+RIGHT$(CAPTEXTIN$,LEN(CAPTEXTIN$)-INSTR(CAPTEXTIN$,"  ")-1)
       WEND
       FOR CPVAR0002=1 TO LEN(CAPTEXTIN$)
         CPVAR0003=ASC(MID$(CAPTEXTIN$,CPVAR0002,1))
         IF CPVAR0001=0 AND CPVAR0003>96 AND CPVAR0003<123 THEN
           MID$(CAPTEXTIN$,CPVAR0002,1)=CHR$(CPVAR0003-32)
         ELSEIF CPVAR0001=1 AND CPVAR0003>64 AND CPVAR0003<91 THEN
             MID$(CAPTEXTIN$,CPVAR0002,1)=CHR$(CPVAR0003+32)
         END IF
         CPVAR0001=1
         IF (CPVAR0003<65 OR CPVAR0003>90 AND CPVAR0003<96 OR CPVAR0003>123) AND CPVAR0003<>39 THEN CPVAR0001=0
       NEXT CPVAR0002
     END SUB
' ----------------------------------------------------------------------------
' ADDNEWS - Append a timestamped event line to YTNEWS.DAT
' ----------------------------------------------------------------------------
     SUB ADDNEWS(NEWSENTRY$) STATIC
       ON ERROR GOTO 64010
       CLOSE #5
610    OPEN "ytnews.DAT" FOR APPEND AS #5
       PRINT #5,NEWSENTRY$
       CLOSE #5
     END SUB
' ----------------------------------------------------------------------------
' RANDNUM - Return a random integer from 1 to RANDLIMIT
' ----------------------------------------------------------------------------
     SUB RANDNUM(RANDRESLT,RANDLIMIT) STATIC
       RANDRESLT=INT(RND*RANDLIMIT)+1
     END SUB
' ----------------------------------------------------------------------------
' RIGHTJUST - Output right-justified text padded to RJUSTWDTH columns
' ----------------------------------------------------------------------------
     SUB RIGHTJUST(RJUSTTEXT$,RJUSTWDTH) STATIC
       IF LEN(RJUSTTEXT$)<RJUSTWDTH THEN
         CALL SHOW(SPACE$(RJUSTWDTH-LEN(RJUSTTEXT$))+RJUSTTEXT$)
       ELSE
         CALL SHOW(RIGHT$(RJUSTTEXT$,RJUSTWDTH))
       END IF
     END SUB
' ----------------------------------------------------------------------------
' CPRINT - Print a colored line of text to console and remote COM port
' ----------------------------------------------------------------------------
     SUB CPRINT(COLORLINE$) STATIC
       BOLDFG1=1
       CALL PRINTLINE(COLORLINE$)
     END SUB
' ----------------------------------------------------------------------------
' PRINTLINE - Print a line of text with CR/LF to console and remote COM port
' ----------------------------------------------------------------------------
     SUB PRINTLINE(OUTLINETX$) STATIC
       IF SHRSV16 THEN CALL SETCOLOR
       IF LOCSCRN THEN PRINT OUTLINETX$
       IF LOCALMD<>1 THEN
         PRINT #3,OUTLINETX$
         PRINT #3,SCOREFL$;
       END IF
     END SUB
' ----------------------------------------------------------------------------
' LEFTJUSTIFY - Output left-justified text padded to LJUSTWDTH columns
' ----------------------------------------------------------------------------
     SUB LEFTJUSTIFY(LJUSTTEXT$,LJUSTWDTH) STATIC
       IF SHRSV16 THEN CALL SETCOLOR
       LJUSTTEXT$=LJUSTTEXT$+SPACE$(LJUSTWDTH)
       LJUSTTEXT$=LEFT$(LJUSTTEXT$,LJUSTWDTH)
       IF LOCSCRN THEN PRINT LJUSTTEXT$;
       IF LOCALMD<>1 THEN PRINT #3,LJUSTTEXT$;
     END SUB
' ----------------------------------------------------------------------------
' SHOW - Output text without trailing newline to console and COM port
' ----------------------------------------------------------------------------
     SUB SHOW(SHOWTEXTS$) STATIC
       IF SHRSV16 THEN CALL SETCOLOR
       IF LOCSCRN THEN PRINT SHOWTEXTS$;
       IF LOCALMD<>1 THEN PRINT #3,SHOWTEXTS$;
     END SUB
' ----------------------------------------------------------------------------
' CSHOW - Output colored text without trailing newline
' ----------------------------------------------------------------------------
     SUB CSHOW(CSHOWTEXT$) STATIC
       IF SHRSV16 THEN
         BOLDFG1=1
         CALL SETCOLOR
       END IF
       IF LOCSCRN THEN PRINT CSHOWTEXT$;
       IF LOCALMD<>1 THEN PRINT #3,CSHOWTEXT$;
     END SUB
' ----------------------------------------------------------------------------
' CARRIER - Check modem carrier detect (DCD) and terminate on disconnect
' ----------------------------------------------------------------------------
     SUB CARRIER STATIC
       IF INP(SHRSV28)<128 AND LOCALMD=0 THEN
         IF LOCSCRN THEN PRINT "(**CARRIER DROPPED**) Returning to bbs!"
         CLOSE
         END
       END IF
     END SUB
' ----------------------------------------------------------------------------
' TOUPPER - Convert a string to uppercase in place
' ----------------------------------------------------------------------------
     SUB TOUPPER(UPPERTEXT$) STATIC
       FOR UPVAR0001=1 TO LEN(UPPERTEXT$)
         IF MID$(UPPERTEXT$,UPVAR0001,1)>"@" THEN
           MID$(UPPERTEXT$,UPVAR0001,1)=CHR$(ASC(MID$(UPPERTEXT$,UPVAR0001,1)) AND 223)
         END IF
       NEXT UPVAR0001
     END SUB
' ----------------------------------------------------------------------------
' STATUSBAR - Draw the bottom-row sysop status bar on local console
' ----------------------------------------------------------------------------
     SUB STATUSBAR STATIC
       IF LOCSCRN=0 THEN EXIT SUB
       LOCATE 25,1
       COLOR 11,1
       PRINT SPACE$(79);
       LOCATE 25,1
       COLOR 14,3
       PRINT " Yankee Trader ";
       COLOR 11,1
       PRINT " ";LEFT$(" | "+BBSNAME$+" | "+PLRNAME$,63);
       COLOR 7,0
     END SUB
' ----------------------------------------------------------------------------
' UPDATETIME - Update the countdown session timer on row 25
' ----------------------------------------------------------------------------
     SUB UPDATETIME STATIC
       IF ENDTIME-TIMER>70000 THEN
         ENDTIME=ENDTIME-86400
         NXTTICK=TIMER+1
       END IF
       IF TIMER<NXTTICK THEN EXIT SUB
       NXTTICK=TIMER+1
       UTV01=CSRLIN
       UTV02=POS(0)
       LOCATE 25,71,0
       COLOR 11,1
       IF VAL(TIMLFT$)<5 THEN COLOR 12,1
       UTV03=ENDTIME/60-TIMER/60
       TIMLFT$=STR$(INT(UTV03))+":"
       UTV04$=STR$(INT((UTV03-INT(UTV03))*60))
       UTV04$=RIGHT$(UTV04$,LEN(UTV04$)-1)
       IF LEN(UTV04$)=1 THEN UTV04$="0"+UTV04$
       TIMLFT$=TIMLFT$+UTV04$+"  "
       IF LOCSCRN THEN PRINT TIMLFT$;
       LOCATE UTV01,UTV02,1,1,16
       COLOR 7,0
     END SUB
' ----------------------------------------------------------------------------
' OPENRADIO - Open YTRMSG.DAT (86-byte radio message records) on file #5
' ----------------------------------------------------------------------------
     SUB OPENRADIO STATIC
633    CLOSE #5
       OPEN "ytRMSG.DAT" AS #5 LEN=86
       FIELD #5,4 AS SHRSV17$,4 AS SHRSV18$,4 AS SHRSV19$,74 AS SHRSV20$
     END SUB
' ----------------------------------------------------------------------------
' SETLIMIT - Sysop hotkey: adjust the caller's remaining session time
' ----------------------------------------------------------------------------
     SUB SETLIMIT(LMTIM) STATIC
       PRINT
       PRINT "SysOp, how many minutes till user is forced off [";INT((LMTIM-INT(TIMER))/60);"] ";
       INPUT SL$
       IF SL$="" THEN EXIT SUB
       SHRSV12=VAL(SL$)
       IF SHRSV12>90 THEN SHRSV12=90
       LMTIM=INT(TIMER)+SHRSV12*60
     END SUB
' ----------------------------------------------------------------------------
' DAYNUMBER - Compute current game day number since start year
' ----------------------------------------------------------------------------
     SUB DAYNUMBER(DY,YR) STATIC
       DN$=DATE$
       D7=VAL(RIGHT$(DN$,2))
       D8=VAL(LEFT$(DN$,2))
       DY=VAL(MID$(DN$,4,2))
       IF D7*.25=INT(D7*.25) AND D8>2 THEN DY=DY+1
       IF D8=2 THEN
         DY=DY+31
       ELSEIF D8=3 THEN
           DY=DY+59
       ELSEIF D8=4 THEN
             DY=DY+90
       ELSEIF D8=5 THEN
               DY=DY+120
       ELSEIF D8=6 THEN
                 DY=DY+151
       ELSEIF D8=7 THEN
                   DY=DY+181
       ELSEIF D8=8 THEN
                     DY=DY+212
       ELSEIF D8=9 THEN
                       DY=DY+243
       ELSEIF D8=10 THEN
                         DY=DY+273
       ELSEIF D8=11 THEN
                           DY=DY+304
       ELSEIF D8=12 THEN
                             DY=DY+334
       END IF
       IF YR>D7 THEN D7=D7+100
       IF YR<>D7 THEN
         FOR D9=YR TO D7-1
           DY=DY+365
           IF D9*.25=INT(D9*.25) THEN DY=DY+1
           IF YR<>D7 THEN EXIT FOR
         NEXT D9
       END IF
     END SUB
' ----------------------------------------------------------------------------
' SENDANSI - Apply current ANSI foreground/background/bold/blink attributes
' ----------------------------------------------------------------------------
     SUB SENDANSI STATIC
       ON ERROR GOTO 64010
2710   OPEN "YTOPEN.ANS" FOR INPUT AS #4
       OPEN "CON" FOR OUTPUT AS #5
       WHILE NOT EOF(4)
         LINE INPUT #4,SA$
         IF LOCSCRN THEN PRINT #5,SA$
         IF INKEY$>"" THEN GOTO S3
         IF LOCALMD<>1 THEN
           PRINT #3,SA$;SCOREFL$
           IF LOC(3)>0 THEN GOTO S3
         END IF
       WEND
       CALL DELAY(3!)
S3:
       IF LOCALMD=0 THEN PRINT #3,CHR$(27);"[0m";
       IF LOCSCRN THEN PRINT #5,CHR$(27);"[0m";
       CLOSE #4,#5
     END SUB
' ----------------------------------------------------------------------------
' LOSTFTRS - Notify a player via radio when their deployed fighters are lost
' ----------------------------------------------------------------------------
     SUB LOSTFTRS(P1,P2,LF) STATIC
       ON ERROR GOTO 64010
       L1$=PLRNAME$+" destroyed"+STR$(P1)+" of your fighters!"
       L2=-2
       CALL SENDRADIO(P2,L2,L1$)
     END SUB
' ----------------------------------------------------------------------------
' SENDRADIO - Append a radio message record to YTRMSG.DAT
' ----------------------------------------------------------------------------
     SUB SENDRADIO(RT,FR,MS$) STATIC
       ON ERROR GOTO 64010
6100   CALL OPENRADIO
       GET #5,LOF(5)/86+1
       IF RT=-2 THEN SR=30 ELSE SR=1
       LSET SHRSV17$=MKS$(SR)
       LSET SHRSV18$=MKS$(RT)
       LSET SHRSV19$=MKS$(FR)
       LSET SHRSV20$=MS$
       PUT #5,LOF(5)/86+1
       CLOSE #5
     END SUB
' ----------------------------------------------------------------------------
' READRADIO - Read and display incoming radio messages for the current player
' ----------------------------------------------------------------------------
6200  SUB READRADIO(R1,R2) STATIC
       ON ERROR GOTO 64010
       RR=0
       R3=0
       RR1=0
       CALL PRINTLINE("")
       IF R2 THEN
         CALL PRINTLINE("Log of messages sent/recieved.")
       ELSE
         CALL PRINTLINE("Checking for Radio Messages.")
       END IF
       CALL OPENRADIO
       RR2=0
       FOR RR3=1 TO LOF(5)/86+1
         GET #5,RR3
         IF (CVS(SHRSV17$)=1 OR R2) AND (CVS(SHRSV18$)=R1 OR R2 AND CVS(SHRSV19$)=R1) OR CVS(SHRSV17$)>1 THEN
           RR=1
           IF CVS(SHRSV18$)>0 THEN GET #1,CVS(SHRSV18$)
           RR4$="Message to: "
           IF CVS(SHRSV18$)>0 THEN
             RR4$=RR4$+LEFT$(RECFL01$,CVS(RECFL13$))
           ELSE
             RR4$=RR4$+"All"
           END IF
           RR4$=RR4$+" * From: "
           IF CVS(SHRSV19$)>0 THEN
             GET #1,CVS(SHRSV19$)
             RR4$=RR4$+LEFT$(RECFL01$,CVS(RECFL13$))
           ELSEIF CVS(SHRSV19$)=-1 THEN
               RR4$=RR4$+"The Xannor"
           ELSE
               RR4$=RR4$+"The Mercenaries"
           END IF
           IF CVS(SHRSV19$)<>R3 OR CVS(SHRSV18$)<>RR1 THEN
             CALL PRINTLINE("")
             CALL PRINTLINE(RR4$)
             RR2=RR2+2
           END IF
           R3=CVS(SHRSV19$)
           RR1=CVS(SHRSV18$)
           RR4$=SHRSV20$
           CALL PRINTLINE(RR4$)
           RR2=RR2+1
           IF RR2>22 THEN
             CALL SHOW("[Pause]")
             CALL DELAY(99!)
             CALL PRINTLINE("")
             RR2=0
           END IF
           IF R2=0 THEN
             IF CVS(SHRSV17$)>1 THEN RR5=CVS(SHRSV17$)-2 ELSE RR5=0
             LSET SHRSV17$=MKS$(RR5)
             PUT #5,RR3
           END IF
         END IF
       NEXT RR3
       IF RR=0 THEN CALL PRINTLINE("None Found.")
       CLOSE #5
     END SUB
' ----------------------------------------------------------------------------
' TAKEPORTS - Transfer or release starport ownership when a player is defeated
' ----------------------------------------------------------------------------
     SUB TAKEPORTS(PK1,PK2) STATIC
       ON ERROR GOTO 64010
       PLRDATA(PK1,0)=0
       GET #1,PK1
       TK1$=LEFT$(RECFL01$,CVS(RECFL13$))
       LSET RECFL03$=MKS$(PK2)
       LSET RECFL06$=MKS$(0)
       TK2=CVS(RECFL22$)
       LSET RECFL22$=MKS$(0)
       PUT #1,PK1
       FOR TK3=PLRENDR+1 TO SECENDR
         GET #1,TK3
         IF CVS(RECFL13$)=PK1 THEN
           LSET RECFL13$=MKS$(-2)
           PUT #1,TK3
         END IF
       NEXT TK3
       GET #1,PK1
       IF CVS(RECFL14$) THEN
         TK4=CVS(RECFL14$)
         CALL GETTEAM(TK4)
         FOR TK5=1 TO 4
           IF TEAMMBR(TK5)=PK1 THEN TEAMMBR(TK5)=0
         NEXT TK5
         GET #1,PLRENDR+TK4
         LSET RECFL21$=MKS$(TEAMMBR(1))
         LSET RECFL22$=MKS$(TEAMMBR(2))
         LSET RECFL23$=MKS$(TEAMMBR(3))
         LSET RECFL24$=MKS$(TEAMMBR(4))
         PUT #1,PLRENDR+TK4
         GET #1,PK1
         LSET RECFL14$=MKS$(0)
         PUT #1,PK1
       END IF
       TK6=0
       IF TK2 THEN
         FOR TK3=1 TO PRTENDR-SECENDR
           GET #1,TK3+SECENDR
           IF CVS(RECFL16$)=PK1 THEN
             TK6=TK6+1
             IF PK1<>PK2 AND PK2>1 AND PK2<=PLRENDR THEN
               LSET RECFL16$=MKS$(PK2)
               LSET RECFL17$=MKS$(PK2)
             ELSE
               LSET RECFL16$=MKS$(0)
               LSET RECFL14$=MKS$(0)
             END IF
             PUT #1,TK3+SECENDR
           END IF
         NEXT TK3
       END IF
       IF PK1<>PK2 AND PK2>1 AND PK2<=PLRENDR AND TK6 THEN
         CALL PRINTLINE("The titles to"+STR$(TK6)+" ports of "+TK1$+"'s are now yours!")
         GET #1,PK2
         LSET RECFL22$=MKS$(CVS(RECFL22$)+TK6)
         PUT #1,PK2
       END IF
       IF PK1=PK2 THEN
         CALL ADDNEWS("  -  "+PLRNAME$+" was killed!")
         EXIT SUB
       END IF
       GET #1,PK1
       CALL ADDNEWS("  -  "+PLRNAME$+" killed "+TK1$)
       IF TK6 THEN CALL ADDNEWS("  -  Took"+STR$(TK6)+" ports from "+TK1$)
     END SUB
' ----------------------------------------------------------------------------
' SALVAGE - Resolve wreckage salvage after ship-to-ship combat
' ----------------------------------------------------------------------------
     SUB SALVAGE(S1,S2) STATIC
       ON ERROR GOTO 64010
15600   GET #1,S1
       IF S2<2 OR S2>PLRENDR THEN EXIT SUB
       SV1=0
       CALL PRINTLINE("")
       CALL CPRINT("You destroyed the ship and salvaged the following:")
       CALL ADDNEWS(" *** "+PLRNAME$+" salvaged the following from "+LEFT$(RECFL01$,CVS(RECFL13$))+"'s ship:")
       CALL PRINTLINE("")
       SVVAR001=INT(CVS(RECFL08$)*RND)
       SVVAR002=INT(RND*CVS(RECFL12$))
       CURDAYN=INT(RND*CVS(RECFL16$))
       SVVAR003=INT(RND*CVS(RECFL20$))
       SVVAR004=INT(RND*CVS(RECFL23$))
       SVVAR005=INT(RND*CVS(RECFL25$))
       CALL DELAY(1!)
       GET #1,S2
       IF SVVAR002 THEN
         CALL DELAY(.5)
         SV1=1
         SVVAR006$="  -  Credits:"+STR$(SVVAR002)
         CALL ADDNEWS(SVVAR006$)
         CALL PRINTLINE(SVVAR006$)
         LSET RECFL12$=MKS$(CVS(RECFL12$)+SVVAR002)
       END IF
       IF CURDAYN THEN
         CALL DELAY(.5)
         SV1=1
         SVVAR006$="  -  Cruise Missiles:"+STR$(CURDAYN)
         CALL ADDNEWS(SVVAR006$)
         CALL PRINTLINE(SVVAR006$)
         LSET RECFL16$=MKS$(CVS(RECFL16$)+CURDAYN)
       END IF
       IF SVVAR003 THEN
         CALL DELAY(.5)
         SV1=1
         SVVAR006$="  -  Plasma Bolts:"+STR$(SVVAR003)
         CALL ADDNEWS(SVVAR006$)
         CALL PRINTLINE(SVVAR006$)
         LSET RECFL20$=MKS$(CVS(RECFL20$)+SVVAR003)
       END IF
       IF SVVAR004 THEN
         CALL DELAY(.5)
         SV1=1
         SVVAR006$="  -  Ground Forces:"+STR$(SVVAR004)
         CALL ADDNEWS(SVVAR006$)
         CALL PRINTLINE(SVVAR006$)
         LSET RECFL23$=MKS$(CVS(RECFL23$)+SVVAR004)
       END IF
       IF SVVAR005 THEN
         CALL DELAY(.5)
         SV1=1
         SVVAR006$="  -  Sector Mines:"+STR$(SVVAR005)
         CALL ADDNEWS(SVVAR006$)
         CALL PRINTLINE(SVVAR006$)
         LSET RECFL25$=MKS$(CVS(RECFL25$)+SVVAR005)
       END IF
       PUT #1,S2
       IF CVS(RECFL08$)+SVVAR001>GENPRTS THEN SVVAR001=GENPRTS-CVS(RECFL08$)
       IF SVVAR001>0 THEN
         SV1=1
         SVVAR002=0
         SVVAR007=0
         CURDAYN=0
         SVVAR003=0
         GET #1,S1
         SVVAR004=CVS(RECFL09$)
         SVVAR005=CVS(RECFL10$)
         SVVAR008=CVS(RECFL11$)
         SVVAR009=CVS(RECFL08$)
         FOR SVVAR010=1 TO SVVAR001
           SVVAR001=SVVAR009
           CALL RANDNUM(SVVAR011,SVVAR001)
           SVVAR011=SVVAR011-1
           IF SVVAR011<SVVAR004 THEN
             SVVAR002=SVVAR002+1
             SVVAR004=SVVAR004-1
           ELSEIF SVVAR004+SVVAR005>SVVAR011 THEN
               SVVAR007=SVVAR007+1
               SVVAR005=SVVAR005-1
           ELSEIF SVVAR004+SVVAR005+SVVAR008>SVVAR011 THEN
                 CURDAYN=CURDAYN+1
                 SVVAR008=SVVAR008-1
           ELSE
                 SVVAR003=SVVAR003+1
           END IF
           SVVAR009=SVVAR009-1
         NEXT SVVAR010
         GET #1,S2
         LSET RECFL08$=MKS$(CVS(RECFL08$)+SVVAR002+SVVAR007+CURDAYN+SVVAR003)
         LSET RECFL09$=MKS$(CVS(RECFL09$)+SVVAR002)
         LSET RECFL10$=MKS$(CVS(RECFL10$)+SVVAR007)
         LSET RECFL11$=MKS$(CVS(RECFL11$)+CURDAYN)
         PUT #1,S2
         CALL DELAY(.5)
         IF SVVAR003>0 THEN
           CALL DELAY(.5)
           SVVAR006$="  - "+STR$(SVVAR003)+" empty holds"
           CALL ADDNEWS(SVVAR006$)
           CALL PRINTLINE(SVVAR006$)
         END IF
         IF SVVAR002<>0 THEN
           CALL DELAY(.5)
           SVVAR006$="  - "+STR$(SVVAR002)+" holds of ore"
           CALL ADDNEWS(SVVAR006$)
           CALL PRINTLINE(SVVAR006$)
         END IF
         IF SVVAR007<>0 THEN
           CALL DELAY(.5)
           SVVAR006$="  - "+STR$(SVVAR007)+" holds of organics"
           CALL ADDNEWS(SVVAR006$)
           CALL PRINTLINE(SVVAR006$)
         END IF
         IF CURDAYN<>0 THEN
           CALL DELAY(.5)
           SVVAR006$="  - "+STR$(CURDAYN)+" holds of equipment"
           CALL ADDNEWS(SVVAR006$)
           CALL PRINTLINE(SVVAR006$)
         END IF
       END IF
       IF SV1=0 THEN
         CALL DELAY(.5)
         SVVAR006$="  -  NOTHING!"
         CALL ADDNEWS(SVVAR006$)
         CALL PRINTLINE(SVVAR006$)
       END IF
       CALL DELAY(4!)
     END SUB
' ----------------------------------------------------------------------------
' NEWSHIP - Handle player death, ship replacement, and escape pod respawn
' ----------------------------------------------------------------------------
     SUB NEWSHIP(KILLERID,VICTIMID) STATIC
       ON ERROR GOTO 64010
35450   CALL PRINTLINE("")
       CALL PRINTLINE("Your ship has been built.")
       GET #1,1
       NSVAR001=CVS(RECFL08$)
       NSVAR002=CVS(RECFL09$)
       NSVAR003=CVS(RECFL10$)
       GET #1,VICTIMID
       LSET RECFL02$=MKS$(KILLERID)
       LSET RECFL03$=MKS$(0)
       LSET RECFL04$=MKS$(SHRS61)
       LSET RECFL05$=MKS$(100)
       LSET RECFL06$=MKS$(1)
       LSET RECFL07$=MKS$(NSVAR001)
       LSET RECFL08$=MKS$(NSVAR003)
       LSET RECFL09$=MKS$(0)
       LSET RECFL10$=MKS$(0)
       LSET RECFL11$=MKS$(0)
       LSET RECFL12$=MKS$(NSVAR002)
       LSET RECFL15$=MKS$(0)
       LSET RECFL16$=MKS$(1)
       LSET RECFL17$=MKS$(0)
       LSET RECFL14$=MKS$(0)
       LSET SHRSV13$=MKS$(0)
       LSET RECFL20$=MKS$(0)
       LSET RECFL24$=MKS$(1)
       LSET RECFL22$=MKS$(0)
       LSET RECFL23$=MKS$(0)
       LSET RECFL25$=MKS$(0)
       PUT #1,VICTIMID
     END SUB
' ----------------------------------------------------------------------------
' SCOREBOARD - Calculate player net worth rankings and display/write scoreboard
' ----------------------------------------------------------------------------
     SUB SCOREBOARD(SCORFILE$) STATIC
       ON ERROR GOTO 64010
       REDIM SCVAR001#(51),SCVAR002(51),SCVAR003(PLRENDR+1),SCVAR004#(PLRENDR)
       CALL SHOW(".")
       SCVAR005=50
       SCVAR006#=0
       SCVAR007#=0
       FOR SCVAR008=1 TO SCVAR005
         SCVAR002(SCVAR008)=SCVAR008
       NEXT SCVAR008
       SCVAR003(PLRENDR+1)=-1
2500   FOR SCVAR009=2 TO PLRENDR
         SCVAR003(SCVAR009)=SCVAR009
         GET #1,SCVAR009
         IF CVS(RECFL13$)=0 THEN
           SCVAR004#(SCVAR009)=-1
           SCVAR003(SCVAR009)=-1
           GOTO 2530
         END IF
         IF CVS(RECFL03$)<>0 THEN 2530
         SCVAR004#(SCVAR009)=CVS(RECFL05$)*50+CVS(RECFL07$)*100+CVS(RECFL08$)*2500+CVS(RECFL09$)*20+CVS(RECFL10$)*30+CVS(RECFL11$)*40+CVS(RECFL22$)*50000+CVS(RECFL16$)*1000+CVS(RECFL23$)*750+CVS(RECFL25$)*2500+CVS(RECFL12$)
         SCVAR004#(SCVAR009)=SCVAR004#(SCVAR009)+CVS(RECFL20$)*1000000
         IF CVS(RECFL15$) THEN SCVAR004#(SCVAR009)=SCVAR004#(SCVAR009)+250000
2530   NEXT SCVAR009
       CALL SHOW(".")
       SCVAR010=0
       SCVAR011=0
       FOR SCVAR009=PLRENDR+1 TO SECENDR
         GET #1,SCVAR009
         SCVAR012=CVS(RECFL12$)*100
         CURPORT=CVS(RECFL13$)
         IF SCVAR012=0 THEN 2560
         IF CURPORT=-1 THEN SCVAR010=SCVAR010+SCVAR012
         IF CURPORT=-2 THEN SCVAR011=SCVAR011+SCVAR012
         IF CURPORT>1 THEN SCVAR004#(CURPORT)=SCVAR004#(CURPORT)+SCVAR012
2560   NEXT SCVAR009
       FOR SCVAR009=2 TO PLRENDR
         GET #1,SCVAR009
         LSET RECFL21$=MKS$(SCVAR004#(SCVAR009))
         SHRSV51=CVS(RECFL14$)
         IF SHRSV51 THEN SCVAR001#(SHRSV51)=SCVAR001#(SHRSV51)+SCVAR004#(SCVAR009)
         PUT #1,SCVAR009
       NEXT SCVAR009
       CALL SHOW(".")
       FOR SCVAR009=2 TO PLRENDR-1
2565     IF SCVAR004#(SCVAR009)<SCVAR004#(SCVAR009+1) THEN
           SWAP SCVAR004#(SCVAR009),SCVAR004#(SCVAR009+1)
           SWAP SCVAR003(SCVAR009),SCVAR003(SCVAR009+1)
           IF SCVAR009>2 THEN
             SCVAR009=SCVAR009-1
             GOTO 2565
           END IF
         END IF
         IF SCVAR004#(SCVAR009)>SCVAR007# THEN SCVAR007#=SCVAR004#(SCVAR009)
       NEXT SCVAR009
       CALL SHOW(".")
2700   FOR SCVAR013=1 TO SCVAR005
         FOR SCVAR014=1 TO SCVAR005
           IF SCVAR001#(SCVAR014)<SCVAR001#(SCVAR013) THEN
             SWAP SCVAR001#(SCVAR014),SCVAR001#(SCVAR013)
             SWAP SCVAR002(SCVAR014),SCVAR002(SCVAR013)
           END IF
           IF SCVAR001#(SCVAR014)>SCVAR006# THEN SCVAR006#=SCVAR001#(SCVAR014)
         NEXT SCVAR014
       NEXT SCVAR013
       IF SCORFILE$="NUL" THEN SCRLINEP$="yttemp" ELSE SCRLINEP$=SCORFILE$
       IF SCVAR007#=0 THEN IF SCVAR011>SCVAR010 THEN SCVAR007#=SCVAR011 ELSE SCVAR007#=SCVAR010
64001   OPEN SCRLINEP$ FOR OUTPUT AS #4
       PRINT #4,
       PRINT #4,"Y a n k e e   T r a d e r   S c o r e b o a r d"
       PRINT #4,
       PRINT #4,"Last updated at: "+DATE$+" "+TIME$
       PRINT #4,
       PRINT #4,"Rank  Rank%        Score        Team   Ports   Player"
       PRINT #4,"==== ======= ================= ====== ======= ================================"
       FOR SCVAR009=2 TO PLRENDR+1
         IF SCVAR003(SCVAR009)=-1 THEN EXIT FOR
         GET #1,SCVAR003(SCVAR009)
         SCVAR015=CVS(RECFL22$)
         IF CVS(RECFL14$) THEN SCVAR016$=" "+STR$(CVS(RECFL14$)) ELSE SCVAR016$="None"
         PRINT #4,USING "###  ###.##%  ###,###,###,###   \    \ ####    &";SCVAR009-1;SCVAR004#(SCVAR009)/SCVAR007#*100;SCVAR004#(SCVAR009);SCVAR016$;SCVAR015;LEFT$(RECFL01$,30)
       NEXT SCVAR009
       PRINT #4,
       PRINT #4,"T e a m   R a n k i n g s"
       PRINT #4,
       PRINT #4,"Rank  Rank%        Score        Team   Team Name"
       PRINT #4,"==== ======= ================= ====== ========================================"
       FOR SCVAR013=1 TO SCVAR005
         IF SCVAR001#(SCVAR013)>0 THEN
           GET #1,SCVAR002(SCVAR013)+PLRENDR
           PRINT #4,USING "###  ###.##%  ###,###,###,###   ###    &";SCVAR013;SCVAR001#(SCVAR013)/SCVAR006#*100;SCVAR001#(SCVAR013);SCVAR002(SCVAR013);LEFT$(RECFL01$,36)
         END IF
       NEXT SCVAR013
       PRINT #4,
       PRINT #4,"N o n  -  H u m a n   P l a y e r s"
       PRINT #4,
       PRINT #4,"    The Xannor       Rank%     The Mercenaries   Rank%"
       PRINT #4,"================== =========  ================= ======="
       PRINT #4,USING "  ###,###,###,###  ####.##%    ###,###,###,###  ###.##%";SCVAR010;SCVAR010/SCVAR007#*100;SCVAR011;SCVAR011/SCVAR007#*100
       PRINT #4,
       CLOSE #4
     END SUB
' ----------------------------------------------------------------------------
' GETNAME - Look up a player's alias from real name in YTNAME.DAT
' ----------------------------------------------------------------------------
     SUB GETNAME(FIRSTNAM$,LASTNAME$,FOUNDFLG) STATIC
       ON ERROR GOTO 64010
64003   GNVAR001$=FIRSTNAM$+" "+LASTNAME$
       FOUNDFLG=0
       OPEN "ytNAME.DAT" FOR INPUT AS #5
       WHILE NOT EOF(5)
         INPUT #5,GNVAR002$,GNVAR003$,GNVAR004$,GNVAR005$
         IF GNVAR002$+" "+GNVAR003$=GNVAR001$ THEN
           FIRSTNAM$=GNVAR004$
           LASTNAME$=GNVAR005$
           FOUNDFLG=1
         END IF
       WEND
       CLOSE #5
       GNVAR002$=""
       GNVAR003$=""
       GNVAR004$=""
       GNVAR005$=""
     END SUB
' ----------------------------------------------------------------------------
' FINDNAME - Check whether an alias already exists in YTNAME.DAT
' ----------------------------------------------------------------------------
64004 SUB FINDNAME(SRCHNAME$,NAMEEXST) STATIC
       ON ERROR GOTO 64010
       NAMEEXST=0
       OPEN "ytNAME.DAT" FOR INPUT AS #5
       WHILE NOT EOF(5)
         INPUT #5,FDVAR001$,FDVAR002$,FDVAR003$,FDVAR004$
         IF FDVAR003$+" "+FDVAR004$=SRCHNAME$ THEN NAMEEXST=1
       WEND
       CLOSE #5
       FDVAR001$=""
       FDVAR002$=""
       FDVAR003$=""
       FDVAR004$=""
     END SUB
' ----------------------------------------------------------------------------
' PUTNAME - Append a new real-name to alias mapping to YTNAME.DAT
' ----------------------------------------------------------------------------
     SUB PUTNAME(REALFRST$,REALLAST$,ALSFIRS$,ALSLAST$) STATIC
       ON ERROR GOTO 64010
64005   OPEN "ytNAME.DAT" FOR APPEND AS #5
       PNVAR01$=REALFRST$+","+REALLAST$+","+ALSFIRS$+","+ALSLAST$
       PRINT #5,PNVAR01$
       CLOSE #5
     END SUB
' ----------------------------------------------------------------------------
' SETCOLOR - Set local console COLOR and transmit ANSI SGR codes to COM port
' ----------------------------------------------------------------------------
     SUB SETCOLOR STATIC
       IF CLVAR01=0 THEN
         DIM CLVAR02(8)
         CLVAR01=1
         CLVAR02(0)=0
         CLVAR02(1)=4
         CLVAR02(2)=2
         CLVAR02(3)=6
         CLVAR02(4)=1
         CLVAR02(5)=5
         CLVAR02(6)=3
         CLVAR02(7)=7
       END IF
       IF FGCOLOR=BGCOLOR THEN
         FGCOLOR=3
         BGCOLOR=0
       END IF
       CLVAR03=0
       IF BOLDFG1=1 THEN CLVAR03=8
       IF BLINKFG=1 THEN CLVAR03=CLVAR03+16
       COLOR CLVAR02(FGCOLOR)+CLVAR03,CLVAR02(BGCOLOR)
       IF LOCALMD=0 THEN
         CLVAR04$=CHR$(27)+"[0;3"
         CLVAR05$=CLVAR04$+MID$(STR$(FGCOLOR),2,1)+";4"+MID$(STR$(BGCOLOR),2,1)
         IF BLINKFG=1 THEN CLVAR05$=CLVAR05$+";5"
         IF BOLDFG1=1 THEN CLVAR05$=CLVAR05$+";1"
         CLVAR05$=CLVAR05$+"m"
         IF BOLDFG1 OR BLINKFG THEN
           PRINT #3,CLVAR05$;
           CLVAR06=0
           CLVAR07=0
         ELSE
           IF CLVAR06<>FGCOLOR OR CLVAR07<>BGCOLOR THEN PRINT #3,CLVAR05$;
           CLVAR07=BGCOLOR
           CLVAR06=FGCOLOR
         END IF
       END IF
       BOLDFG1=0
       BLINKFG=0
       CLVAR05$=""
     END SUB
64010
     IF ERR=24 THEN RESUME
     IF LOCSCRN THEN PRINT "YT-SUB DEBUG Error Trap Entry ERL= ";STR$(ERL);" ERR=";ERR
     IF ERL=38100 THEN
       CL01$=" *** Not Enough System Memory for Autopilot Function! ***"
       CALL PRINTLINE(CL01$)
       CALL ADDNEWS(CL01$)
       RESUME 64100
     END IF
     IF ERL=630 THEN
       IF LOCSCRN THEN PRINT "Error opening ytDATA.DAT"
       RESUME 64100
     END IF
     IF ERL=2710 THEN
       IF LOCSCRN THEN PRINT "Please Create YTOPEN.ANS for ANSI graphics users!"
       RESUME 64100
     END IF
     IF ERL=64001 THEN
       IF LOCSCRN THEN PRINT "Error with Player Rankings filespec"
       RESUME 64100
     END IF
     IF ERL=64006 THEN
       IF LOCSCRN THEN PRINT "Error with DORINFO file!"
       IF ERR=53 AND LOCSCRN<>0 THEN PRINT "DORINFO not found!"
       IF ERR=64 AND LOCSCRN<>0 THEN PRINT "Error opening the COM Port!"
       RESUME 64100
     END IF
     IF ERL>64003 AND ERL<64006 THEN
       IF LOCSCRN THEN PRINT "Error with YTNAME.DAT file!"
       RESUME 64100
     END IF
     RESUME 64050
64050
     CALL ADDNEWS("Untrapped YT-SUB Error> "+STR$(ERR)+" Line> "+STR$(ERL))
     CALL ADDNEWS("Please record error and circumstances. Also, if the error")
     CALL ADDNEWS("is Severe, Please inform Alan Davenport!")
64100 END
' ----------------------------------------------------------------------------
' SPECIALS - Handle special sector encounters and random space events
' ----------------------------------------------------------------------------
     SUB SPECIALS(SPNO) STATIC
       RANDOMIZE -TIMER
       SP01=0
       CALL PRINTLINE("")
       IF RND>.79 AND SHRSV41=0 AND SPNO=0 THEN SHRSV41=RND
       IF SHRSV41<.1 OR SHRSV41>.951 THEN
         SHRSV41=0
         GOTO SP02
       END IF
       SP03=SHRSV41
       SP04$="Holds"
       GOSUB SP05
SP02:
       IF RND>.79 AND SHRSV42=0 AND SPNO=0 THEN SHRSV42=RND
       IF SHRSV42<.1 OR SHRSV42>.98 THEN
         SHRSV42=0
         GOTO SP06
       END IF
       SP03=SHRSV42
       SP04$="Fighters"
       GOSUB SP05
SP06:
       IF RND>.84 AND SHRSV44=0 AND SPNO=0 THEN SHRSV44=RND
       IF SHRSV44<.1 OR SHRSV44>.8 THEN
         SHRSV44=0
         GOTO SP07
       END IF
       SP03=SHRSV44
       SP04$="Shields"
       GOSUB SP05
SP07:
       IF RND>.89 AND SHRSV43=0 AND SPNO=0 THEN SHRSV43=RND
       IF SHRSV43<.1 OR SHRSV43>.9 THEN
         SHRSV43=0
         GOTO SP08
       END IF
       SP03=SHRSV43
       SP04$="Ground Forces"
       GOSUB SP05
SP08:
       IF SP01 THEN
         CALL TUNE(1!)
         CALL PRINTLINE("")
       END IF
       EXIT SUB
SP05:
       CALL PRINTLINE("Special clearance sale! The Trader's Guild is selling "+SP04$+" for"+STR$(INT(SP03*100))+"% off!")
       SP01=1
       RETURN
     END SUB
' ----------------------------------------------------------------------------
' SHUFFLE - Shuffle or randomize array order for mini-games
' ----------------------------------------------------------------------------
     SUB SHUFFLE(SHF1,SHF2,SHF3) STATIC
       IF SHF3=0 OR SHF2=0 THEN EXIT SUB
       FOR SF01=1 TO SHF3
         RANDOMIZE -TIMER
         SHF1=INT(RND*SHF2)+1
         SHF2=SHF1
       NEXT SF01
     END SUB
' ----------------------------------------------------------------------------
' ADDFTRS - Add fighters to a player's ship or sector defense
' ----------------------------------------------------------------------------
     SUB ADDFTRS(AFTR) STATIC
       GET #1,PLRRECN
       AFTR=INT(CVS(RECFL12$)+AFTR)
       LSET RECFL12$=MKS$(AFTR)
       PUT #1,PLRRECN
     END SUB
' ----------------------------------------------------------------------------
' GAMBLE - Starport gambling mini-game
' ----------------------------------------------------------------------------
36000 SUB GAMBLE(GMBET) STATIC
       GMBET=0
       CALL PRINTLINE("")
       IF SHRSV57=0 THEN
         GMBET=1
         CALL CPRINT("Sorry, The supreme ruler has banned all gambling!")
         EXIT SUB
       END IF
       CALL PRINTLINE("You may play"+STR$(SHRSV57)+" times daily.")
       GET #1,PLRRECN
       GMV01=CVS(SHRSV13$)+1
       IF GMV01>SHRSV57 THEN
         CALL CPRINT("You will be allowed to play again tomorrow.")
         GMBET=1
         GMV01=SHRSV57+1
         TYPAHD$=""
       ELSE
         LSET SHRSV13$=MKS$(GMV01)
         PUT #1,PLRRECN
       END IF
       CALL PRINTLINE("You've played"+STR$(GMV01-1)+" times already.")
     END SUB
' ----------------------------------------------------------------------------
' LOTTERY - Daily Super Planet Lottery ticket purchase and status
' ----------------------------------------------------------------------------
     SUB LOTTERY(LOTNM$,LOTCT,LOTID) STATIC
       LOTID=0
       IF LEN(LOTNM$)<>6 THEN
         LOTNM$="That's not 6 digits!"
         CALL PRINTLINE(LOTNM$)
         LOTID=1
         EXIT SUB
       END IF
       FOR LTV01=1 TO 6
         IF VAL(MID$(LOTNM$,LTV01,1))=0 AND MID$(LOTNM$,LTV01,1)<>"0" THEN LOTID=1
       NEXT LTV01
       IF LOTID THEN
         LOTNM$="Please enter NUMBERS only!"
         CALL PRINTLINE(LOTNM$)
         EXIT SUB
       END IF
       REDIM LTV02(6)
       REDIM LTV03(6)
       REDIM LTV04(6)
       LTV05=0
       LTV06=FGCOLOR
       LTV07$=""
       FOR LTV08=1 TO 6
         LTV07$=LTV07$+RIGHT$(STR$(INT(RND*10)),1)
       NEXT LTV08
       FOR LTV08=1 TO 6
         LTV02(LTV08)=VAL(MID$(LTV07$,LTV08,1))
         LTV03(LTV08)=VAL(MID$(LOTNM$,LTV08,1))
       NEXT LTV08
       FOR LTV09=1 TO 6
         LTV10=0
         FOR LTV08=1 TO 6
           IF LTV02(LTV09)=LTV03(LTV08) AND LTV03(LTV08)<>-1 AND LTV02(LTV09)<>-1 THEN
             LTV05=LTV05+1
             LTV10=-1
             LTV02(LTV09)=-1
             LTV03(LTV08)=-1
           END IF
         NEXT LTV08
         IF LTV10 THEN LTV04(LTV09)=-1
       NEXT LTV09
       CALL PRINTLINE("")
       CALL SHOW("The Galactic Lottery Computer picked: ")
       FOR LTV08=1 TO 6
         CALL DELAY(.4)
         LTV11=POS(0)
         FGCOLOR=6
         FOR LTV01=.01 TO .1 STEP .005
           CALL SHOW(RIGHT$(STR$(INT(RND*10)),1))
           LTV12=LTV01
           CALL DELAY(LTV12)
           IF LOCALMD=0 THEN PRINT #3,CHR$(8);
           LOCATE ,LTV11
         NEXT LTV01
         IF LTV04(LTV08)=-1 THEN
           FGCOLOR=3
           BOLDFG1=1
         ELSE
           FGCOLOR=7
         END IF
         CALL SHOW(MID$(LTV07$,LTV08,1))
       NEXT LTV08
       CALL DELAY(.4)
       FGCOLOR=LTV06
       CALL PRINTLINE("")
       CALL PRINTLINE("")
       IF LTV05=0 THEN
         CALL PRINTLINE("Sorry, you didn't win this time.")
         EXIT SUB
       END IF
       LTV13=10^LTV05*10
       IF LTV05=6 THEN LTV13=LTV13*10
       LTV14#=LTV13
       CALL SHOW("You matched")
       FGCOLOR=3
       CALL CSHOW(STR$(LTV05))
       FGCOLOR=LTV06
       CALL SHOW(" digits and won")
       FGCOLOR=3
       CALL CSHOW(STR$(LTV14#))
       FGCOLOR=LTV06
       CALL PRINTLINE(" credits!")
       GET #1,LOTCT
       FOR LTV01=1 TO LTV05
         CALL TUNE(1!)
       NEXT LTV01
       IF LTV05>3 THEN CALL ADDNEWS(PLRNAME$+" won"+STR$(LTV14#)+" credits in the lottery!")
       CALL ADDFTRS(LTV13)
       LOTID=0
       CALL DELAY(3!)
     END SUB
' ----------------------------------------------------------------------------
' STARTUP - Parse drop file, open COM port, and initialize player session
' ----------------------------------------------------------------------------
64006 SUB STARTUP STATIC
       ON ERROR GOTO 64010
       IF LEN(COMMAND$)=0 THEN
         PRINT
         PRINT "Command line missing! Aborting!"
         PRINT
         PRINT "BBS usage: YT.EXE C:\BBS\DORINFO1.DEF"
         END
       END IF
       STV01$=COMMAND$
       IF INSTR(STV01$," ")>0 THEN
         STV02$=RIGHT$(STV01$,LEN(STV01$)-INSTR(STV01$," "))
         STV01$=LEFT$(STV01$,LEN(STV01$)-LEN(STV02$))
       END IF
       CLOSE #2
       OPEN STV01$ FOR INPUT AS #2
       LINE INPUT #2,DROPFLN$
       LINE INPUT #2,SHRST49$
       LINE INPUT #2,SHRSV50$
       LINE INPUT #2,SHRSV06$
       LINE INPUT #2,STV03$
       LINE INPUT #2,STV04$
       LINE INPUT #2,ALSFSTN$
       LINE INPUT #2,ALSLSTN$
       LINE INPUT #2,STV05$
       LINE INPUT #2,STV06$
       LINE INPUT #2,STV07$
       LINE INPUT #2,TIMLFT$
       CLOSE #2
       STV08=0
       IF RIGHT$(SHRSV06$,1)=":" THEN SHRSV06$=LEFT$(SHRSV06$,LEN(SHRSV06$)-1)
       STV09=VAL(RIGHT$(SHRSV06$,1))
       BBSNAME$=ALSFSTN$+" "+ALSLSTN$
       CALL CAPIT(BBSNAME$)
       IF STV09>0 AND STV09<5 THEN
         DEF SEG=0
         SHRSV06$="COM2"
         IF STV09=1 OR STV09=3 THEN SHRSV06$="COM1"
         IF STV09=3 THEN
           POKE 1024,232
           POKE 1025,3
         END IF
         IF STV09=4 THEN
           POKE 1026,232
           POKE 1027,2
         END IF
         IF STV09=1 OR STV09=3 THEN STV10=0 ELSE STV10=256
         IF STV09=3 OR STV09=4 THEN STV10=STV10+16
         SHRSV28=1022-STV10
         STV11=1016-STV10
         STVA01=STV11+3
         STVA02=STV11
         STVA03=STV11+1
         STVA04=INP(STVA01)
         OUT STVA01,STVA04 AND 127
         STVA05=INP(STVA03)
         OUT STVA03,0
         OUT STVA01,STVA04 OR 128
         STV08=115200/(INP(STVA03)*2^8+INP(STVA02))
         OUT STVA01,STVA04 AND 127
         OUT STVA03,STVA05
         OUT STVA01,STVA04
         CALL TOUPPER(STV03$)
         IF INSTR(STV03$,"7") THEN
           STV03$=",E,7,1"
           IF INSTR(STV03$,"N") THEN STV03$=",N,7,1"
           IF INSTR(STV03$,"O") THEN STV03$=",O,7,1"
         ELSE
           STV03$=",N,8,1"
         END IF
         STVAR001$=SHRSV06$+":1200"+STV03$+",CS65535,DS,CD"
       END IF
       SHRSV16=VAL(STV06$)
       ENDTIME=INT(TIMER)+VAL(TIMLFT$)*60-3
       IF INT(TIMER)+10800<ENDTIME THEN ENDTIME=INT(TIMER)+10800
       LOCSCRN=-1
       IF STV09=0 OR STV08=0 THEN LOCALMD=1
       IF LOCSCRN THEN
         IF STV09>0 AND STV09<5 THEN
           PRINT "Opening COM port";STV09;"at";STV08;"baud"
         ELSE
           PRINT "Local Console Mode"
         END IF
       END IF
       IF LOCALMD<>1 THEN
         OPEN STVAR001$ AS #3
         SHRSV48=0
         CALL DELAY(1!)
         CALL CARRIER
         STVAR002=115200/STV08
         STVAR003=INP(STVA01)
         STVAR004=INP(STVA03)
         OUT STVA03,0
         OUT STVA01,STVAR003 OR 128
         STVAR01=FIX(STVAR002*.00390625)
         STVAR02=STVAR002-STVAR01*256
         OUT STVA02,STVAR02
         OUT STVA03,STVAR01
         OUT STVA01,STVAR003
         OUT STVA03,STVAR004
       ELSE
         SHRSV48=-1
       END IF
       SHRS62=-1
       SHRSV06$=""
       STV03$=""
       STV05$=""
       STV06$=""
       STV07$=""
     END SUB
' ----------------------------------------------------------------------------
' SENSORS - Long-range density and adjacent-sector sensor scan
' ----------------------------------------------------------------------------
     SUB SENSORS(SNSWARP(1),SNSCNT1,SNSSTR1$) STATIC
       ON ERROR GOTO 64010
       SNVAR01=FGCOLOR
       REDIM SNVAR02(6)
       FOR SNVAR03=1 TO 6
         SNVAR02(SNVAR03)=SNSWARP(SNVAR03)
       NEXT SNVAR03
       SNVAR04=0
       SNVAR05=3
       IF SNSCNT1 THEN
         CALL PRINTLINE("")
         FGCOLOR=7
         CALL CPRINT("[ Sensors Activated ]")
         CALL TUNE(4!)
       END IF
       FGCOLOR=1
LSNLB01:
       SNVAR04=SNVAR04+1
       IF SNSWARP(SNVAR04)=0 AND SNSCNT1 THEN
       ELSE
         IF SNSCNT1 THEN
           CURSECT=SNSWARP(SNVAR04)
         ELSE
           GET #1,PLRRECN
           CURSECT=CVS(RECFL06$)
         END IF
         SECRECN=CURSECT+PLRENDR
         GET #1,SECRECN
         SNVAR02(1)=CVS(RECFL02$)
         SNVAR02(2)=CVS(RECFL03$)
         SNVAR02(3)=CVS(RECFL04$)
         SNVAR02(4)=CVS(RECFL05$)
         SNVAR02(5)=CVS(RECFL06$)
         SNVAR02(6)=CVS(RECFL07$)
         CALL PRINTLINE("")
         CALL PRINTLINE("Sector:"+STR$(CURSECT))
         SNVAR05=SNVAR05+1
         IF CURSECT=WORMHD1 OR CURSECT=WORMHD2 THEN
           SNVAR05=SNVAR05+1
           CALL WARNLINE("** Space-time disruption detected! **")
         END IF
         IF CVS(RECFL25$) THEN
           CALL WARNLINE("** WARNING! SECTOR HAS"+STR$(CVS(RECFL25$))+" MINES! **")
           SNVAR05=SNVAR05+1
           CALL TUNE(4!)
           CALL TUNE(4!)
           CALL TUNE(4!)
         END IF
         SNVAR06=CVS(RECFL08$)
         IF SNVAR06>0 THEN
           SNVAR05=SNVAR05+1
           GET #1,SNVAR06+SECENDR
           IF CVS(RECFL02$)=1 THEN SNVAR07$="Equ" ELSE IF CVS(RECFL02$)=2 THEN SNVAR07$="Org" ELSE SNVAR07$="Ore"
           CALL PRINTLINE("Port: "+LEFT$(RECFL01$,CVS(RECFL13$))+", Selling: "+SNVAR07$)
           LSET RECFL15$=MKS$(CURSECT)
           PUT #1,SNVAR06+SECENDR
         END IF
         GET #1,SECRECN
         SNVAR08=CVS(RECFL15$)
         IF SNVAR08>0 THEN
           CALL PRODUCE(SNVAR08)
           GET #1,SNVAR08+PRTENDR
           SNVAR09=FGCOLOR
           FGCOLOR=3
           SNVAR05=SNVAR05+1
           CALL CPRINT("Planet: "+LEFT$(RECFL01$,CVS(RECFL13$))+" * "+"Forces:"+STR$(INT(CVS(RECFL11$))))
           FGCOLOR=SNVAR09
           GET #1,SECRECN
         END IF
         SNVAR001=1
LSNLBL01:
         FOR SNVAR002=2 TO PLRENDR
           IF SNVAR002<>PLRRECN AND PLRDATA(SNVAR002,0)=CURSECT THEN
             SNVAR003=0
             IF PLRDATA(SNVAR002,1)<RND AND PLRDATA(SNVAR002,1)<>0 THEN
               CALL CPRINT("You detect the shimmering of a cloaking device!")
               PLRDATA(SNVAR002,1)=0
               SNVAR05=SNVAR05+1
               SNVAR003=1
               CALL TUNE(4!)
             END IF
             IF PLRDATA(SNVAR002,1)=0 OR SNVAR003 THEN
               SNVAR05=SNVAR05+1
               IF SNVAR001 THEN CALL CPRINT("Other Ships: ")
               SNVAR001=0
               GET #1,SNVAR002
               SNVAR05=SNVAR05+1
               SNVAR07$="    "+LEFT$(RECFL01$,CVS(RECFL13$))
               IF CVS(RECFL14$)>0 THEN SNVAR07$=SNVAR07$+" - Team:"+STR$(CVS(RECFL14$))
               SNVAR004#=CVS(RECFL07$)
               SNVAR07$=SNVAR07$+" - Fighters:"+STR$(SNVAR004#)+" - Shields:"+STR$(CVS(RECFL05$))
               BOLDFG1=1
               CALL PRINTLINE(SNVAR07$)
             END IF
           END IF
         NEXT SNVAR002
LSNLBL02:
         GET #1,SECRECN
         IF CVS(RECFL12$)=0 THEN
         ELSE
           CALL CSHOW("Fighters in sector:")
           SNVAR05=SNVAR05+2
           SNVAR004#=CVS(RECFL12$)
           SNVAR07$=STR$(SNVAR004#)+" (Belong to "
           BOLDFG1=1
           IF CVS(RECFL13$)=-1 THEN
             SNSSTR1$="The Xannor"
             CALL PRINTLINE(SNVAR07$+SNSSTR1$+")")
           ELSEIF CVS(RECFL13$)=-2 THEN
               SNSSTR1$="Mercenaries"
               CALL PRINTLINE(SNVAR07$+SNSSTR1$+")")
           ELSEIF CVS(RECFL13$)=PLRRECN THEN
                 CALL PRINTLINE(SNVAR07$+"YOU)")
           ELSE
                 GET #1,CVS(RECFL13$)
                 SNSSTR1$=LEFT$(RECFL01$,CVS(RECFL13$))
                 IF CVS(RECFL14$) THEN
                   SNVAR10=CVS(RECFL14$)
                   SNVAR05=SNVAR05+1
                   SNSSTR1$=SNSSTR1$+" Team ["+RIGHT$(STR$(SNVAR10),LEN(STR$(SNVAR10))-1)+"]"
                   GET #1,PLRENDR+SNVAR10
                   IF CVS(RECFL10$)>0 THEN SNSSTR1$=SNSSTR1$+" ["+LEFT$(RECFL01$,CVS(RECFL10$))+"]"
                 END IF
                 CALL PRINTLINE(SNVAR07$+SNSSTR1$+")")
           END IF
         END IF
         CALL SHOW("Warps lead to:")
         SN$=""
         SNVAR05=SNVAR05+1
         FOR SNVAR03=1 TO 6
           IF SNVAR02(SNVAR03)<>0 THEN
             CALL SHOW(SN$+STR$(SNVAR02(SNVAR03)))
             SN$=","
           END IF
         NEXT SNVAR03
         CALL PRINTLINE("")
       END IF
       IF SNVAR05>15 THEN
         CALL PRINTLINE("")
         FGCOLOR=7
         CALL CPRINT("[ Pause ]")
         CALL DELAY(15!)
         SNVAR05=0
         FGCOLOR=1
       END IF
       IF SNVAR04<6 AND SNSCNT1 THEN GOTO LSNLB01
       IF SNSCNT1 THEN
         CALL PRINTLINE("")
         FGCOLOR=7
         CALL CPRINT("[ End Sensor Scan ]")
       END IF
       GET #1,PLRRECN
       SNSCNT1=0
       FGCOLOR=SNVAR01
     END SUB
' ----------------------------------------------------------------------------
' MINEFIELD - Trigger sector minefield detonation check on sector entry
' ----------------------------------------------------------------------------
     SUB MINEFIELD STATIC
       CALL PRINTLINE("")
       BLINKFG=1
       CALL PRINTLINE("** Sector is Mined!! **")
       CALL TUNE(5!)
       TYPAHD$=""
       GET #1,PLRRECN
       MF1$=PLRNAME$+" hit sector mines in sector"+STR$(CVS(RECFL06$))+"!"
       CALL ADDNEWS(MF1$)
       MFVAR01=0
       MFVAR02=0
       MFVAR03=0
LMFLB01:
       GET #1,SECRECN
       MFVAR04=CVS(RECFL25$)
       IF MFVAR04>19 THEN MFVAR05=INT(MFVAR04/10) ELSE MFVAR05=1
       LSET RECFL25$=MKS$(MFVAR04-MFVAR05)
       PUT #1,SECRECN
       MFVAR06=FGCOLOR
       FGCOLOR=3
       BGCOLOR=1
       BLINKFG=1
       CALL CSHOW("There are"+STR$(MFVAR04)+" mines here!"+STR$(MFVAR05)+" EXPLODE!")
       BGCOLOR=0
       CALL PRINTLINE("")
       GET #1,PLRRECN
       MF=CVS(RECFL05$)
       SHRSV14=CVS(RECFL07$)
       M1=CVS(RECFL25$)
       M2=CVS(RECFL08$)
       M3=CVS(RECFL09$)
       MF2=CVS(RECFL10$)
       MF3=CVS(RECFL11$)
       MF4=CVS(RECFL16$)
       MF5=CVS(RECFL15$)
       MF6=CVS(RECFL24$)
       IF MF>0 THEN
         MF=MF-INT(RND*1001)*MFVAR05
         IF MF<1 AND MFVAR03=0 THEN
           MF=0
           MFVAR03=1
           BLINKFG=1
           FGCOLOR=7
           CALL CPRINT("Shields disintegrated!")
           FGCOLOR=3
         ELSE
           CALL CPRINT("Shields down to"+STR$(MF)+" units!")
           IF MF5<>0 AND RND>.95 THEN
             MF5=0
             BLINKFG=1
             FGCOLOR=7
             CALL CPRINT("Danger scanner destroyed!")
             FGCOLOR=3
           END IF
         END IF
       ELSE
         MF01=3
         IF SHRSV14 THEN
           MF02=MFVAR05*40000
           CALL SHUFFLE(MF03,MF02,MF01)
           IF MF03>SHRSV14 THEN MF03=SHRSV14
           CALL PRINTLINE("Lost"+STR$(MF03)+" fighters!")
           MFVAR01=MFVAR01+MF03
           SHRSV14=SHRSV14-MF03
         END IF
         IF MF6 THEN
           MF03=INT(RND*MFVAR05*100)/100
           IF MF03>MF6 THEN MF03=MF6
           CALL PRINTLINE("Lost"+STR$(MF03*100)+"% cloak!")
           MF6=MF6-MF03
         END IF
         IF MF4 THEN
           MF02=MF4*MFVAR05
           CALL RANDNUM(MF03,MF02)
           IF MF03>MF4 THEN MF03=MF4
           CALL PRINTLINE("Lost"+STR$(MF03)+" Missiles!")
           MF4=MF4-MF03
         END IF
         IF MF5 THEN
           MF5=0
           BLINKFG=1
           FGCOLOR=7
           CALL CPRINT("Danger scanner destroyed!")
           FGCOLOR=3
         END IF
         MF01=3
         IF M1 THEN
           MF02=M1*MFVAR05
           CALL SHUFFLE(MF03,MF02,MF01)
           IF MF03>M1 THEN MF03=M1
           CALL PRINTLINE("Lost"+STR$(MF03)+" mines!")
           M1=M1-MF03
         END IF
         IF M3 THEN
           MF02=M3*MFVAR05
           CALL SHUFFLE(MF03,MF02,MF01)
           IF MF03>M3 THEN MF03=M3
           CALL PRINTLINE("Lost"+STR$(MF03)+" holds of ore!")
           M3=M3-MF03
         END IF
         IF MF2 THEN
           MF02=MF2*MFVAR05
           CALL SHUFFLE(MF03,MF02,MF01)
           IF MF03>MF2 THEN MF03=MF2
           CALL PRINTLINE("Lost"+STR$(MF03)+" holds of organics!")
           MF2=MF2-MF03
         END IF
         IF MF3 THEN
           MF02=MF3*MFVAR05
           CALL SHUFFLE(MF03,MF02,MF01)
           IF MF03>MF3 THEN MF03=MF3
           CALL PRINTLINE("Lost"+STR$(MF03)+" holds of equipment!")
           MF3=MF3-MF03
         END IF
         MF02=M2-MF3-MF2-M3
         IF MF02>0 THEN
           CALL SHUFFLE(MF03,MF02,MF01)
           MF03=MF03*MFVAR05
           IF MF03>MF02 THEN MF03=MF02
           MFVAR02=MFVAR02+MF03
           M2=M2-MF03
           IF M2<1 THEN
             SHRSV09=1
             M2=0
           END IF
           CALL PRINTLINE("Lost"+STR$(MF03)+" empty holds!")
         END IF
       END IF
       GET #1,PLRRECN
       LSET RECFL05$=MKS$(MF)
       LSET RECFL07$=MKS$(SHRSV14)
       LSET RECFL25$=MKS$(M1)
       LSET RECFL08$=MKS$(M2)
       LSET RECFL09$=MKS$(M3)
       LSET RECFL10$=MKS$(MF2)
       LSET RECFL11$=MKS$(MF3)
       LSET RECFL15$=MKS$(MF5)
       LSET RECFL16$=MKS$(MF4)
       LSET RECFL24$=MKS$(MF6)
       PUT #1,PLRRECN
       CALL TUNE(2!)
       IF RND>.8 AND M2<10 THEN
         CALL ESCAPEWARP
         EXIT SUB
       END IF
       IF MFVAR04-MFVAR05>0 AND SHRSV09=0 THEN GOTO LMFLB01
       CALL ADDNEWS("Shields reduced to"+STR$(MF)+" units!")
       GET #1,SECRECN
     END SUB
' ----------------------------------------------------------------------------
' MISSILES - Fire photon missiles / torpedoes at targets in adjacent sectors
' ----------------------------------------------------------------------------
     SUB MISSILES(MSLT,MSLD1,MSLD2) STATIC
       CALL TUNE(4!)
       CALL PRINTLINE("")
       CALL SHOW("Loading course into misile targeting computer.")
       CALL PRINTLINE("")
       MSV01=0
       CALL PRINTLINE("*** Tracking Report ***")
LMS01:
       IF MAXHLDS<>0 OR PLRRECN=-1 THEN MSV02=0 ELSE MSV02=1
       CALL FINDPATH(MSLT,MSLD1,MSV02)
       IF MSV02 THEN
         CALL PRINTLINE("")
         BLINKFG=1
         CALL CPRINT("Missles self destructed!")
         EXIT SUB
       END IF
       MSV03=MSLT
       MSV04=0
       IF PLRRECN>2 AND PLRRECN<=PLRENDR THEN
         GET #1,PLRRECN
         MSV04=CVS(RECFL14$)
       END IF
       IF MSV04<1 THEN MSV04=-99999
LMS02:
       MSV03=PATHQUE%(MSV03,1)
       IF MSV03=0 THEN
       ELSE
         IF MSV03=WORMHD1 OR MSV03=WORMHD2 THEN
           CALL PRINTLINE("")
           CALL WARNLINE("The missiles are deflected by a black hole in sector"+STR$(MSV03)+"!")
           MSLT=MSV03
           MSLD1=INT(RND*(SECENDR-PLRENDR))+1
           GOTO LMS01
         END IF
         IF MSV03<8 AND MSLD1<8 AND MAXHLDS=0 AND SHRS64=0 THEN
           CALL PRINTLINE("The Union Police have destroyed the Missiles!")
           EXIT SUB
         END IF
         MSV05=MSV03+PLRENDR
         GET #1,MSV05
         MSV02=0
         MSV06=0
         IF CVS(RECFL25$)>0 OR CVS(RECFL12$)>0 OR CVS(RECFL15$)>0 OR CVS(RECFL08$)>0 THEN MSV02=1
         FOR MSV07=2 TO PLRENDR
           IF PLRDATA(MSV07,0)=MSV03 AND PLRDATA(MSV07,1)=0 OR PLRDATA(MSV07,0)=MSV03 AND MSV07=SHRS64 THEN
             MSV02=1
             MSV06=MSV07
             EXIT FOR
           END IF
         NEXT MSV07
         IF MSV02=0 THEN GOTO LMS02
         IF CVS(RECFL12$)>0 THEN
           MSV08#=CVS(RECFL12$)
           MSV09=CVS(RECFL13$)
           MSV10$="The Xannor"
           IF MSV09=-2 THEN MSV10$="Mercenaries"
           IF MSV09>1 THEN
             GET #1,MSV09
             MSV10$=LEFT$(RECFL01$,CVS(RECFL13$))
             CALL ONTEAM(MSV09)
           ELSE
             SAMETM=0
           END IF
           IF MSV09=PLRRECN THEN
             MSV10$="YOU"
             IF PLRRECN=-1 THEN MSV10$="THEM"
           END IF
           CALL CPRINT("Sector:"+STR$(MSV03)+" defended by "+MSV10$+" with"+STR$(MSV08#)+" fighters.")
           IF MSV09=PLRRECN OR SAMETM THEN GOTO MS01
           BOLDFG1=1
           CALL TUNE(2!)
           MS02=0
           IF MSLD2>0 THEN
             FOR MS03=1 TO MSLD2
               MS02=INT(RND*5000+MS02)
               MSLD2=MSLD2-1
               IF MS02>=MSV08# THEN
                 MS02=MSV08#
                 EXIT FOR
               END IF
             NEXT MS03
             CALL PRINTLINE("The Missiles destroyed"+STR$(MS02)+" fighters!")
             MSV08#=MSV08#-MS02
             IF MS02>9 THEN
               MS04$=PLRNAME$+"'s Missiles destroyed"+STR$(MS02)+" fighters in sector"+STR$(MSV03)+"!"
               CALL ADDNEWS(MS04$)
             END IF
             GET #1,MSV05
             LSET RECFL12$=MKS$(MSV08#)
             IF MSV08#=0 THEN
               LSET RECFL12$=MKS$(0)
               LSET RECFL13$=MKS$(0)
             ELSE
               IF MSV09=-1 THEN SHRS64=PLRRECN
             END IF
             PUT #1,MSV05
             IF MSV08#=0 AND MSV03=SHRS63 AND MSV09=-1 THEN CALL XANNORHQ
             IF MSLD2<1 THEN EXIT SUB
           END IF
         END IF
MS01:
         GET #1,MSV05
         MSV08#=CVS(RECFL25$)
         MS05=CVS(RECFL15$)
         MSV11=CVS(RECFL08$)
         MSV02=0
         IF MSV08#>0 THEN
           CALL CPRINT("The missiles hit"+STR$(MSV08#)+" SECTOR MINES in sector"+STR$(MSV03)+"!")
           CALL TUNE(5!)
           IF MSV01<>MSV03 THEN
             MS04$=PLRNAME$+"'s Missiles hit sector mines in sector"+STR$(MSV03)+"!"
             CALL ADDNEWS(MS04$)
             MSV01=MSV03
           END IF
           IF MSLD2<MSV08# THEN MSV12=MSLD2 ELSE MSV12=MSV08#
           IF MSV12>1 THEN MSV13$="s" ELSE MSV13$=""
           CALL CPRINT("The missile"+MSV13$+" destroyed"+STR$(MSV12)+" mine"+MSV13$+"!")
           GET #1,MSV05
           LSET RECFL25$=MKS$(MSV08#-MSV12)
           PUT #1,MSV05
           MSLD2=MSLD2-MSV12
           IF MSLD2<1 THEN EXIT SUB
           GOTO MS01
         END IF
M4:
         FOR MSV07=2 TO PLRENDR
           IF PLRDATA(MSV07,0)=MSV03 AND MSLD2>0 AND MSV07<>PLRRECN THEN
             CALL ONTEAM(MSV07)
             GET #1,MSV07
             MSV08#=CVS(RECFL07$)
             M5=CVS(RECFL05$)
             M6=CVS(RECFL15$)
             IF PLRDATA(MSV07,1)=0 OR MSV07=SHRS64 THEN
               IF SHRS64<>0 AND MSV07<>SHRS64 THEN
               ELSE
                 CALL TUNE(2!)
                 M7#=0
                 M8=0
                 FOR MS03=1 TO MSLD2
                   MSLD2=MSLD2-1
                   IF RND*MSLD2>100 AND M6 THEN M6=0
                   M7#=INT(RND*4001+M7#)
                   IF RND*MSV08#<M7# THEN M8=INT(RND*1001)+M8
                   IF M7#>=MSV08# AND M8>=M5 THEN EXIT FOR
                 NEXT MS03
                 IF M7#>MSV08# THEN M7#=MSV08#
                 IF M8>M5 THEN M8=M5
                 FGCOLOR=5
                 GET #1,MSV07
                 MS04$=" missiles attacked "+LEFT$(RECFL01$,CVS(RECFL13$))+" in"+STR$(MSV03)+" reducing"
                 CALL ADDNEWS(PLRNAME$+"'s"+MS04$)
                 CALL CPRINT("The"+MS04$)
                 MS04$="shields to"+STR$(M5-M8)+" units and destroying"+STR$(M7#)+" fighters!"
                 CALL ADDNEWS(MS04$)
                 CALL CPRINT(MS04$)
                 FGCOLOR=M9
                 MSV08#=MSV08#-M7#
                 M5=M5-M8
                 IF M5<1 THEN
                   CURPORT=MSV07
                   GET #1,CURPORT
                   MS04$=LEFT$(RECFL01$,CVS(RECFL13$))+" was destroyed!"
                   M9=CVS(RECFL25$)
                   LSET RECFL25$=MKS$(0)
                   PUT #1,CURPORT
                   BLINKFG=1
                   CALL CPRINT(MS04$)
                   IF M9 THEN
                     BLINKFG=1
                     CALL CPRINT("*** WARNING, "+LEFT$(RECFL01$,CVS(RECFL13$))+" had sector mines!")
                     GET #1,MSV05
                     LSET RECFL25$=MKS$(CVS(RECFL25$)+M9)
                     PUT #1,MSV05
                   END IF
                   CALL TAKEPORTS(CURPORT,PLRRECN)
                   IF MAXHLDS=0 AND SHRS64=0 THEN
                     CALL TUNE(3!)
                     CALL SALVAGE(CURPORT,PLRRECN)
                   END IF
                   IF MSLD2>0 AND M9>0 THEN GOTO MS01
                 ELSE
                   GET #1,MSV07
                   LSET RECFL05$=MKS$(M5)
                   LSET RECFL07$=MKS$(MSV08#)
                   LSET RECFL15$=MKS$(M6)
                   PUT #1,MSV07
                   IF PLRRECN<>-1 THEN MAXHLDS=MSV07
                 END IF
                 IF MSLD2<1 THEN EXIT SUB
               END IF
             END IF
           END IF
         NEXT MSV07
         IF MSLD2>0 AND MS05 THEN
           CALL PRODUCE(MS05)
           REDIM MS06(3),MS07(3)
           GET #1,MS05+PRTENDR
           MS06(1)=CVS(RECFL03$)
           MS06(2)=CVS(RECFL04$)
           MS06(3)=CVS(RECFL05$)
           MS07(1)=CVS(RECFL06$)
           MS07(2)=CVS(RECFL07$)
           MS07(3)=CVS(RECFL08$)
           MS08$=LEFT$(RECFL01$,CVS(RECFL13$))
           MS09=CVS(RECFL11$)
           MS10=CVS(RECFL10$)
           MSV02=0
           IF MS10=PLRRECN THEN MSV02=1
           IF MS10>1 AND MS10<=PLRENDR THEN
             CALL ONTEAM(MS10)
             IF SAMETM THEN MSV02=1
           END IF
           IF MSV02 THEN
             CALL PRINTLINE("NOT attacking friendly planet "+CHR$(34)+MS08$+CHR$(34)+"!")
             GOTO MS11
           END IF
           MS04$=" Missiles attacked planet "+MS08$+" in sector"+STR$(MSV03)+"!"
           CALL PRINTLINE("The"+MS04$)
           CALL ADDNEWS(PLRNAME$+"'s"+MS04$)
           CALL TUNE(2!)
           IF MS09 THEN
             WHILE MS09>0 AND MSLD2>0
               MS09=MS09-RND*25
               MSLD2=MSLD2-1
             WEND
             MS09=INT(MS09)
             GET #1,MS05+PRTENDR
             IF MS09<1 THEN
               MS09=0
               LSET RECFL10$=MKS$(0)
             END IF
             LSET RECFL11$=MKS$(MS09)
             PUT #1,MS05+PRTENDR
             MS04$="Ground forces reduced to"+STR$(MS09)+"!"
             CALL PRINTLINE(MS04$)
             CALL ADDNEWS(MS04$)
           END IF
           IF MSLD2<1 THEN EXIT SUB
           MS12=MS06(1)+MS06(2)+MS06(3)
           WHILE (PLNPROD(1)>0 OR MS06(2)>0 OR MS06(3)>0) AND MSLD2>0
             MS06(1)=MS06(1)-RND*2000
             MS06(2)=MS06(2)-RND*2000
             MS06(3)=MS06(3)-RND*2000
             MSLD2=MSLD2-1
           WEND
           FOR MSV14=1 TO 3
             IF MS06(MSV14)<0 THEN MS06(MSV14)=0
             IF MS07(MSV14)>MS06(MSV14)*10 THEN MS07(MSV14)=MS06(MSV14)*10
           NEXT MSV14
           MSV14=MS06(1)+MS06(2)+MS06(3)
           MS04$="Productivity reduced by"+STR$(MS12-MSV14)+" units to"+STR$(MSV14)+" units!"
           CALL PRINTLINE(MS04$)
           CALL ADDNEWS(MS04$)
           GET #1,MS05+PRTENDR
           LSET RECFL03$=MKS$(MS06(1))
           LSET RECFL04$=MKS$(MS06(2))
           LSET RECFL05$=MKS$(MS06(3))
           LSET RECFL06$=MKS$(MS07(1))
           LSET RECFL07$=MKS$(MS07(2))
           LSET RECFL08$=MKS$(MS07(3))
           PUT #1,MS05+PRTENDR
           IF MS06(1)=0 AND MS06(2)=0 AND MS06(3)=0 THEN
             GET #1,MS05+PRTENDR
             LSET RECFL13$=MKS$(0)
             PUT #1,MS05+PRTENDR
             GET #1,MSV03+PLRENDR
             LSET RECFL15$=MKS$(0)
             PUT #1,MSV03+PLRENDR
             MS04$="The planet was destroyed!!"
             CALL PRINTLINE(MS04$)
             CALL TUNE(3!)
             CALL ADDNEWS(MS04$)
           END IF
           IF MSLD2<1 THEN EXIT SUB
         END IF
MS11:
         IF MSLD2>0 THEN GOTO LMS02
       END IF
       CALL PRINTLINE("*** End of Report ***")
     END SUB
' ----------------------------------------------------------------------------
' MOVEPLANET - Engage planetary warp drive to relocate a planet
' ----------------------------------------------------------------------------
     SUB MOVEPLANET(MPID,MPS1,MPS2,MPFL) STATIC
       MPS2=0
       GET #1,MPS1+PLRENDR
       IF CVS(RECFL15$)=PLNENDR-PRTENDR THEN
         CALL PRINTLINE("")
         CALL PRINTLINE("No way! We don't want no trouble from no Xannor "+ALSFSTN$+"!")
         CALL PRINTLINE("(Xannoron Movers, We're MOVEers not FIGHTers.)")
         MPS2=1
         EXIT SUB
       END IF
       SECRECN=MPID+PLRENDR
       GET #1,SECRECN
       IF CVS(RECFL15$)>0 THEN
         CALL PRINTLINE("")
         CALL PRINTLINE("There is already a planet in that sector!")
         MPS2=1
       END IF
       GET #1,MPS1+PLRENDR
       MP01=CVS(RECFL15$)+PRTENDR
       LSET RECFL15$=MKS$(0)
       PUT #1,MPS1+PLRENDR
       GET #1,MP01
       MP02$=LEFT$(RECFL01$,CVS(RECFL13$))
       IF RND>.995 OR MPS2=1 THEN
         LSET RECFL13$=MKS$(0)
         LSET RECFL01$=MKS$(0)
         PUT #1,MP01
         CALL PRINTLINE("")
         CALL PRINTLINE("")
         CALL CPRINT("The stress was too much! PLANET "+MP02$+" EXPLODED!")
         CALL ADDNEWS(" *** Planet "+MP02$+" EXPLODED while being moved by "+PLRNAME$+"!!!")
         CALL TUNE(3!)
         GET #1,PLRRECN
         MP=CVS(RECFL07$)
         MA=2
         CALL SHUFFLE(MB,MP,MA)
         LSET RECFL07$=MKS$(CVS(RECFL07$)-MB)
         PUT #1,PLRRECN
         IF MB>0 THEN
           MC$=" lost"+STR$(MB)+" fighters in the explosion!"
           CALL PRINTLINE("You"+MC$)
           CALL ADDNEWS(PLRNAME$+MC$)
           MPS2=1
         END IF
         EXIT SUB
       END IF
       IF MP01-PRTENDR=1 THEN
         CALL PRINTLINE("")
         CALL PRINTLINE("The Wanderer vanishes from your sensors!")
         MP=SECENDR-PLRENDR
         MPS2=1
LMPLBL01:
         CALL RANDNUM(MB,MP)
         SECRECN=MB+PLRENDR
         GET #1,SECRECN
         IF CVS(RECFL15$)>0 THEN GOTO LMPLBL01
         GOTO LMPLBL02
       END IF
       IF MPFL THEN
         CALL PRINTLINE("")
         CALL PRINTLINE("")
         CALL PRINTLINE(MP02$+" moved! (Xannoron Movers, we move anyTHING, anyWHERE!)")
         CALL TUNE(4!)
       END IF
LMPLBL02:
       GET #1,SECRECN
       IF CVS(RECFL25$)<>0 THEN MPS2=1
       IF CVS(RECFL12$)<>0 THEN
         CURPORT=CVS(RECFL13$)
         CALL ONTEAM(CURPORT)
         IF NOT SAMETM THEN MPS2=1
         GET #1,SECRECN
       END IF
       LSET RECFL15$=MKS$(MP01-PRTENDR)
       PUT #1,SECRECN
       GET #1,PLRRECN
       LSET RECFL04$=MKS$(CVS(RECFL04$)-10)
       LSET RECFL06$=MKS$(MPID)
       PUT #1,PLRRECN
     END SUB
' ----------------------------------------------------------------------------
' TEAMINFO - Display the player's current team name and roster
' ----------------------------------------------------------------------------
     SUB TEAMINFO STATIC
       GET #1,PLRRECN
       SHRSV54=0
       TIVAR001=CVS(RECFL14$)
       IF TIVAR001=0 THEN
         CALL PRINTLINE("Team  : None")
         CALL PRINTLINE("")
         EXIT SUB
       END IF
       CALL GETTEAM(TIVAR001)
       CALL PRINTLINE("Team  :"+STR$(TIVAR001)+", "+SHRS59$)
       CALL PRINTLINE("")
       IF SHRSV54 THEN
         CALL PRINTLINE("You are the Captain of team"+STR$(TIVAR001)+"!")
         CALL PRINTLINE("")
         EXIT SUB
       END IF
       CURPORT=SHRSV55
       IF CURPORT>1 AND CURPORT<=PLRENDR THEN
         GET #1,CURPORT
         IF CVS(RECFL13$)>0 THEN TI$=LEFT$(RECFL01$,CVS(RECFL13$)) ELSE CURPORT=0
         IF CVS(RECFL14$)<>TIVAR001 THEN CURPORT=0
       END IF
       IF CURPORT<2 OR CURPORT>PLRENDR THEN
         SHRSV55=PLRRECN
         SHRSV54=-1
         GET #1,PLRENDR+TIVAR001
         LSET RECFL11$=MKS$(PLRRECN)
         PUT #1,PLRENDR+TIVAR001
         CALL PRINTLINE("Your team has no captain! You've been promoted to Captain!")
         CALL PRINTLINE("Congratulations Captain! See Team Menu for your new options!")
         CALL PRINTLINE("")
         EXIT SUB
       END IF
       GET #1,CURPORT
       CALL PRINTLINE("Your Team Captain is: "+TI$+"!")
       CALL PRINTLINE("")
     END SUB
' ----------------------------------------------------------------------------
' TIMELEFT - Display remaining session time to the player
' ----------------------------------------------------------------------------
     SUB TIMELEFT STATIC
       IF TL=VAL(TIMLFT$) THEN EXIT SUB
       TL=VAL(TIMLFT$)
       IF TL<6 THEN
         CALL PRINTLINE("")
         FGCOLOR=5
         BLINKFG=1
         IF LOCALMD THEN BEEP ELSE PRINT #3,CHR$(7);
         CALL CPRINT("Time Left:"+TIMLFT$)
         CALL PRINTLINE("")
       END IF
     END SUB
' ----------------------------------------------------------------------------
' CENTERLINE - Output a line centered within 80 columns
' ----------------------------------------------------------------------------
     SUB CENTERLINE(CT$) STATIC
       IF CT$="" THEN
         CALL PRINTLINE("")
         EXIT SUB
       END IF
       IF LEN(CT$)>78 THEN
         CALL PRINTLINE(CT$)
         EXIT SUB
       END IF
       CALL PRINTLINE(SPACE$((78-LEN(CT$))*.5)+CT$)
     END SUB
' ----------------------------------------------------------------------------
' COLLECT - Collect taxes or revenue from owned starports and planets
' ----------------------------------------------------------------------------
     SUB COLLECT(CL) STATIC
       CALL PRINTLINE("")
       GET #1,PLRRECN
       IF CVS(RECFL22$)<1 THEN
         BLINKFG=1
         CALL CPRINT("You don't OWN any ports!!!")
         EXIT SUB
       END IF
       IF CL THEN
         CALL SHOW("Sending out armored cargo ships to")
       ELSE
         CALL SHOW("Checking galactic bank statement for")
       END IF
       CALL PRINTLINE(" ports with credits...")
       CALL PRINTLINE("")
       CO#=0
       CO1=0
       CO2=0
       FOR CO3=1 TO PRTENDR-SECENDR
         GET #1,CO3+SECENDR
         IF CVS(RECFL16$)=PLRRECN THEN
           CO4=CVS(RECFL14$)
           CO1=CO1+1
           IF CO4 THEN
             CO2=CO2+1
             CO#=CO4+CO#
             CALL LEFTJUSTIFY("Sector:"+STR$(CVS(RECFL15$)),14!)
             CALL LEFTJUSTIFY(LEFT$(RECFL01$,CVS(RECFL13$)),25!)
             CALL LEFTJUSTIFY(" Credits:"+STR$(CO4),20!)
             CALL PRINTLINE(" Total:"+STR$(CO#))
             IF CL THEN
               LSET RECFL14$=MKS$(0)
               PUT #1,CO3+SECENDR
             END IF
           END IF
         END IF
       NEXT CO3
       IF CO# THEN CALL PRINTLINE("")
       CALL PRINTLINE("Total ports...:"+STR$(CO1))
       CALL PRINTLINE("With credits..:"+STR$(CO2))
       CALL PRINTLINE("Barren ports..:"+STR$(CO1-CO2))
       CALL PRINTLINE("Total credits.:"+STR$(CO#))
       CALL PRINTLINE("")
       IF CL THEN
         CALL PRINTLINE("You collected a total of"+STR$(CO#)+" credits.")
         GET #1,PLRRECN
         LSET RECFL22$=MKS$(CO1)
         LSET RECFL12$=MKS$(CVS(RECFL12$)+CO#)
         PUT #1,PLRRECN
       ELSE
         CALL PRINTLINE("You have"+STR$(CO#)+" credits in your port accounts.")
       END IF
     END SUB
' ----------------------------------------------------------------------------
' GOVERNOR - Planetary governor menu for managing planet production and defenses
' ----------------------------------------------------------------------------
     SUB GOVERNOR(GVN) STATIC
       GVN=0
       CALL PRODUCE(PLNRECN-PRTENDR)
       GET #1,PLNRECN
       GV1=CVS(RECFL10$)
       GV2=CVS(RECFL11$)
       GV3$=LEFT$(RECFL01$,CVS(RECFL13$))
       GV4=0
       IF INT(GV2)<=0 OR GV1=PLRRECN THEN EXIT SUB
       CALL ONTEAM(GV1)
       IF SAMETM THEN EXIT SUB
       IF GV1<>PLRRECN THEN
         CALL PRINTLINE("")
         IF GV1>1 AND GV1<=PLRENDR THEN
           GET #1,GV1
           GV4=CVS(RECFL03$)
         END IF
         IF GV4<>0 OR GV1=0 THEN
           CALL PRINTLINE("This planet has no governor! Hail to the new planetary governor!!")
           CALL TUNE(1!)
           CALL DELAY(2!)
           GET #1,PLNRECN
           GV1=GV2
           GV2=INT(RND*RND*GV2)
           CALL PRINTLINE("Due to the unrest caused by the lack of planetary govornment, ")
           CALL PRINTLINE("ground forces have been reduced to"+STR$(GV2)+" from"+STR$(GV1)+"!")
           LSET RECFL11$=MKS$(GV2)
           IF GV2>0 THEN LSET RECFL10$=MKS$(PLRRECN) ELSE LSET RECFL10$=MKS$(0)
           PUT #1,PLNRECN
           CALL DELAY(5!)
           EXIT SUB
         END IF
         CALL PRINTLINE("This is space traffic control at planet "+GV3$)
         CALL SHOW("Permission to land is ")
         BLINKFG=1
         FGCOLOR=3
         CALL CPRINT("DENIED!")
         GVN=1
         FGCOLOR=6
       END IF
     END SUB
' ----------------------------------------------------------------------------
' GROUNDWAR - Resolve ground troop invasion combat on a planet
' ----------------------------------------------------------------------------
     SUB GROUNDWAR(GW1,GW2) STATIC
       CALL PRINTLINE("")
       GW3=FGCOLOR
       GW1=0
       CALL PRODUCE(PLNRECN-PRTENDR)
       GET #1,PLNRECN
       GW4=INT(CVS(RECFL11$))
       GW5$=LEFT$(RECFL01$,CVS(RECFL13$))
       GET #1,PLRRECN
       LSET RECFL23$=MKS$(CVS(RECFL23$)-GW2)
       PUT #1,PLRRECN
       CALL ADDNEWS(" +++ "+PLRNAME$+" attacked planet "+GW5$+" with"+STR$(GW2)+" ground forces!")
       BLINKFG=1
       CALL CPRINT("Forces engaging!")
       CALL PRINTLINE("")
       CALL TUNE(2!)
       WHILE GW4>0 AND GW2>0
         IF RND>.4 THEN
           GW2=INT(GW2-RND*GW4)
           IF GW2<0 THEN GW2=0
           FGCOLOR=3
           CALL PRINTLINE("Your forces remaining  :"+STR$(GW2)+"!")
         ELSE
           GW4=INT(GW4-RND*GW2)
           IF GW4<0 THEN GW4=0
           FGCOLOR=4
           CALL PRINTLINE("Ground forces remaining:"+STR$(GW4)+"!")
           CALL TUNE(2!)
         END IF
       WEND
       FGCOLOR=GW3
       CALL PRINTLINE("")
       IF GW4<=0 THEN
         GW6$="Planetary defenses destroyed!"
         CALL CPRINT(GW6$)
         CALL ADDNEWS(" +++ "+GW6$)
         CALL TUNE(1!)
         IF GW2>0 THEN
           CALL PRINTLINE("")
           BLINKFG=1
           CALL CPRINT("You've captured the planet!")
           CALL ADDNEWS(" +++ "+PLRNAME$+" captured planet "+GW5$+"!")
           CALL TUNE(1!)
           GW4=PLRRECN
         ELSE
           GW4=0
           GW2=0
         END IF
         GET #1,PLNRECN
         LSET RECFL10$=MKS$(GW4)
         LSET RECFL11$=MKS$(INT(GW2))
         PUT #1,PLNRECN
         GW1=0
       ELSE
         GET #1,PLNRECN
         LSET RECFL11$=MKS$(INT(GW4))
         PUT #1,PLNRECN
         BLINKFG=1
         GW6$="Attack Failed! Ground Forces remaining:"+STR$(INT(GW4))+"!"
         CALL ADDNEWS(" +++ "+GW6$)
         CALL CPRINT(GW6$)
         GW1=1
       END IF
     END SUB
' ----------------------------------------------------------------------------
' ANTICLOAK - Activate anti-cloak scanner to reveal cloaked ships in sector
' ----------------------------------------------------------------------------
     SUB ANTICLOAK(ACLK) STATIC
       CALL PRINTLINE("Anti-Cloaking device activated!")
       CALL PRINTLINE("")
       FGCOLOR=2
       CALL CPRINT("Waves of electromagnetic disruption flood the galaxy...")
       CALL PRINTLINE("")
       CALL TUNE(2!)
       FGCOLOR=6
       AC01=0
       FOR AC02=2 TO PLRENDR
         IF PLRDATA(AC02,1)>0 THEN
           PLRDATA(AC02,1)=0
           GET #1,AC02
           IF CVS(RECFL03$)=0 THEN
             CALL CPRINT(LEFT$(RECFL01$,CVS(RECFL13$))+" is uncloaked!")
             CALL TUNE(1!)
             AC01=1
           END IF
         END IF
       NEXT AC02
       FGCOLOR=2
       IF AC01=0 THEN
         CALL PRINTLINE("")
         CALL PRINTLINE("Too bad noone was cloaked anyhow!")
       END IF
       CALL PRINTLINE("")
       CALL CPRINT("...the effect fades.")
       CALL TUNE(5!)
       AC03=-ACLK
       CALL ADDFTRS(AC03)
       FGCOLOR=3
     END SUB
' ----------------------------------------------------------------------------
' DELAY - Short timing delay loop
' ----------------------------------------------------------------------------
     SUB DELAY(DLYT) STATIC
       DLYT=TIMER+DLYT
       WHILE TIMER<DLYT
         IF INKEY$<>"" THEN EXIT SUB
         IF LOCALMD=0 THEN
           IF LOC(3)>0 THEN
             DL01$=INPUT$(1,#3)
             EXIT SUB
           END IF
         END IF
       WEND
     END SUB
' ----------------------------------------------------------------------------
' SOUNDSET - Initialize sound preference from configuration
' ----------------------------------------------------------------------------
     SUB SOUNDSET STATIC
       SS01$="Sound "
       SHRS62=NOT SHRS62
       IF LOCALMD THEN SHRSV48=SHRS62
       IF SHRS62 THEN
         CALL PRINTLINE(SS01$+"ON")
         CALL TUNE(1!)
       ELSE
         CALL PRINTLINE(SS01$+"OFF")
       END IF
     END SUB
' ----------------------------------------------------------------------------
' GETTEAM - Load team member record numbers into TEAMMBR()
' ----------------------------------------------------------------------------
     SUB GETTEAM(TMID) STATIC
       SHRSV08=-1
       FOR GT01=1 TO 4
         TEAMMBR(GT01)=0
       NEXT GT01
       IF TMID<1 OR TMID>50 THEN EXIT SUB
       GET #1,TMID+PLRENDR
       IF CVS(RECFL21$)=0 AND CVS(RECFL22$)=0 AND CVS(RECFL23$)=0 AND CVS(RECFL24$)=0 THEN EXIT SUB
       SHRSV08=0
       SHRS59$=LEFT$(RECFL01$,CVS(RECFL10$))
       SHRS60$=RECFL20$
       SHRSV55=CVS(RECFL11$)
       IF SHRSV55=PLRRECN THEN SHRSV54=-1
       TEAMMBR(1)=CVS(RECFL21$)
       TEAMMBR(2)=CVS(RECFL22$)
       TEAMMBR(3)=CVS(RECFL23$)
       TEAMMBR(4)=CVS(RECFL24$)
     END SUB
' ----------------------------------------------------------------------------
' ONTEAM - Check whether a given player is on the current player's team
' ----------------------------------------------------------------------------
     SUB ONTEAM(OTID) STATIC
       SAMETM=0
       IF OTID<2 OR OTID>PLRENDR OR PLRRECN<2 OR PLRRECN>PLRENDR THEN EXIT SUB
       IF OTID=PLRRECN THEN
         SAMETM=-1
         EXIT SUB
       END IF
       GET #1,PLRRECN
       OT01=CVS(RECFL14$)
       IF OT01=0 THEN EXIT SUB
       GET #1,OTID
       IF CVS(RECFL14$)=OT01 THEN SAMETM=-1
     END SUB
' ----------------------------------------------------------------------------
' FINDPLANET - Search for planets owned by the player or team
' ----------------------------------------------------------------------------
     SUB FINDPLANET STATIC
       FGCOLOR=2
       CALL PRINTLINE("")
       CALL PRINTLINE("Scanning...")
       CALL PRINTLINE("")
       FL01=1
       FGCOLOR=3
       FOR FL02=1 TO SECENDR-PLRENDR
         GET #1,FL02+PLRENDR
         IF CVS(RECFL15$) THEN
           GET #1,CVS(RECFL15$)+PRTENDR
           IF CVS(RECFL10$)=PLRRECN THEN
             CALL CPRINT("Planet: "+RECFL01$+" Sector:"+STR$(FL02))
             FL01=0
           END IF
         END IF
       NEXT FL02
       IF FL01 THEN
         BLINKFG=1
         CALL CPRINT("None found!")
       END IF
     END SUB
' ----------------------------------------------------------------------------
' XANNORFIRE - Resolve Xannor defensive counter-fire in sector
' ----------------------------------------------------------------------------
     SUB XANNORFIRE STATIC
       IF SHRS45D#<25000000 AND SHRS64=0 THEN EXIT SUB
       GET #1,SHRS63+PLRENDR
       IF CVS(RECFL12$)=0 OR CVS(RECFL13$)<>-1 THEN EXIT SUB
       CALL SHUFFLE(XF01,100!,3!)
       CALL PRINTLINE("")
       XF02$=PLRNAME$
       XF03=PLRRECN
       XF04=PLRDATA(PLRRECN,1)
       IF SHRS64 THEN PLRDATA(PLRRECN,1)=0
       PLRNAME$="The Xannor"
       PLRRECN=-1
       XF05=SECENDR-PLRENDR
       CALL RANDNUM(XF06,XF05)
       IF SHRS64 THEN XF06=CURSECT
       CALL CPRINT("The Xannor have launched"+STR$(XF01)+" missiles at sector"+STR$(XF06)+"!")
       CALL MISSILES(SHRS63,XF06,XF01)
       PLRRECN=XF03
       PLRNAME$=XF02$
       PLRDATA(PLRRECN,1)=XF04
       GET #1,PLRRECN
       IF CVS(RECFL03$)<>0 THEN SHRSV09=1
       CALL DELAY(4!)
       SHRS64=0
     END SUB
' ----------------------------------------------------------------------------
' LOCKOUT - Check daily lockout or dead-player reentry restriction
' ----------------------------------------------------------------------------
     SUB LOCKOUT STATIC
       CLOSE #5
       OPEN "lockout.dat" AS #5
       IF LOF(5)=0 THEN
         CLOSE #5
         EXIT SUB
       END IF
       CLOSE #5
       OPEN "Lockout.dat" FOR INPUT AS #5
       WHILE NOT EOF(5)
         LINE INPUT #5,LK01$
         CALL CAPIT(LK01$)
         IF ALSFSTN$+" "+ALSLSTN$=LK01$ THEN
           CALL PRINTLINE("")
           CALL CPRINT(CHR$(7)+"YOUR ACCESS TO THIS GAME HAS BEEN REVOKED!"+CHR$(7))
           CALL CPRINT("Please contact your sysop "+SHRST49$+" "+SHRSV50$+".")
           CALL DELAY(10!)
           CLOSE
           END
         END IF
       WEND
       CLOSE #5
     END SUB
' ----------------------------------------------------------------------------
' SHOWDAMAGE - Display combat damage taken to shields and fighters
' ----------------------------------------------------------------------------
     SUB SHOWDAMAGE(DMGA#,DMGT) STATIC
       WHILE DMGA#>0 AND DMGT>0
         IF DMGA#>100 AND DMGT>100 THEN SD01=100 ELSE SD01=1
         IF RND>=.5 THEN DMGA#=DMGA#-SD01 ELSE DMGT=DMGT-SD01
       WEND
       CALL PRINTLINE("Fighters remaining:"+STR$(DMGA#))
       CALL PRINTLINE("Shields reduced to:"+STR$(DMGT))
     END SUB
' ----------------------------------------------------------------------------
' SHOOTBACK - Resolve automated defensive return fire from ships/planets
' ----------------------------------------------------------------------------
     SUB SHOOTBACK STATIC
       IF MAXHLDS<2 OR MAXHLDS>PLRENDR OR MAXHLDS=PLRRECN THEN EXIT SUB
       GET #1,MAXHLDS
       SB01=CVS(RECFL16$)
       IF CVS(RECFL03$)<>0 OR SB01<1 THEN
         MAXHLDS=0
         EXIT SUB
       END IF
       SB02=PLRDATA(PLRRECN,1)
       PLRDATA(PLRRECN,1)=0
       SB03$=PLRNAME$
       SB04=PLRRECN
       PLRRECN=MAXHLDS
       PLRNAME$=LEFT$(RECFL01$,CVS(RECFL13$))
       SB05=CVS(RECFL06$)
       SB06=CURSECT
       IF SHRS45D#>0 THEN SB07=INT(SHRS45D#*.00001#)+1
       IF SB07>SB01 OR SB07=0 THEN SB07=INT(RND*SB01)+1
       GET #1,PLRRECN
       LSET RECFL16$=MKS$(SB01-SB07)
       PUT #1,PLRRECN
       CALL PRINTLINE("")
       SB08$=PLRNAME$+" shot back with"+STR$(SB07)+" missiles at "
       CALL CPRINT(SB08$+"you!")
       CALL ADDNEWS(SB08$+SB03$+"!")
       CALL MISSILES(SB05,SB06,SB07)
       MAXHLDS=0
       PLRRECN=SB04
       PLRDATA(PLRRECN,1)=SB02
       PLRNAME$=SB03$
       GET #1,PLRRECN
       IF CVS(RECFL03$)<>0 THEN SHRSV09=1
       CALL DELAY(4!)
     END SUB
' ----------------------------------------------------------------------------
' ESCAPEWARP - Emergency escape warp when a player's ship is crippled
' ----------------------------------------------------------------------------
     SUB ESCAPEWARP STATIC
       CALL PRINTLINE("")
       FGCOLOR=3
       CALL WARNLINE(" * EMERGENCY WARP ENGAGED! * ")
       CALL PRINTLINE("")
       CALL CPRINT("You enter a wormhole as your engines build up to emergency power!")
       CALL PRINTLINE("")
       FGCOLOR=6
       CALL CPRINT("     * Engine Temperature *")
       CALL CPRINT("[ Normal ][ Danger ][ Overheat ]")
       FGCOLOR=2
       CALL CPRINT(STRING$(32,"="))
       FGCOLOR=6
       CALL CSHOW("[")
       FGCOLOR=2
       F=0
       FOR G=1 TO RND*70+RND*70
         IF RND>.75 THEN
           F=F+1
           IF F<10 THEN FGCOLOR=2 ELSE IF F>=10 AND F<20 THEN FGCOLOR=3 ELSE FGCOLOR=1
           IF FGCOLOR=1 THEN BLINKFG=1
           CALL CSHOW("*")
           CALL DELAY(.33)
         END IF
         IF F>=31 THEN EXIT FOR
       NEXT G
       GET #1,PLRRECN
       SHRSV51=CVS(RECFL04$)
       EW=SECENDR-PLRENDR
       CALL RANDNUM(E1,EW)
       E2=E1
       IF RND>.95 THEN E1=SHRS63
       EW=SHRSV51
       E1=F*4+INT(RND*4)
       IF E1>SHRSV51 THEN E1=SHRSV51
       FGCOLOR=2
       CALL PRINTLINE("")
       CALL PRINTLINE("")
       IF F>=31 THEN
         E1=SHRSV51
         CALL WARNLINE("MELT DOWN!")
         FGCOLOR=1
         CALL PRINTLINE("")
         CALL CPRINT("Your engines are disabled!")
         CALL PRINTLINE("")
         CALL PRINTLINE("It will take a solar day to repair them.")
         FOR E3=1 TO 5
           CALL TUNE(5!)
         NEXT E3
         CALL PRINTLINE("")
         CALL PRINTLINE("You are stranded in sector"+STR$(E2)+".")
       ELSE
         CALL TUNE(1!)
         CALL PRINTLINE("You sigh in relief as you look at your scanner and find yourself in")
         CALL PRINTLINE("sector"+STR$(E2)+". However, it takes you"+STR$(E1)+" turns to recharge your engines!")
       END IF
       LSET RECFL06$=MKS$(E2)
       LSET RECFL04$=MKS$(SHRSV51-E1)
       PUT #1,PLRRECN
       PLRDATA(PLRRECN,0)=E2
     END SUB
' ----------------------------------------------------------------------------
' WARNLINE - Display a highlighted warning message line
' ----------------------------------------------------------------------------
     SUB WARNLINE(WN$) STATIC
       WL=FGCOLOR
       FGCOLOR=3
       BGCOLOR=1
       BLINKFG=1
       CALL CSHOW(WN$)
       BGCOLOR=0
       CALL PRINTLINE("")
       CALL TUNE(6!)
     END SUB
' ----------------------------------------------------------------------------
' CHECKREG - Verify registration key / registered sysop status
' ----------------------------------------------------------------------------
     SUB CHECKREG STATIC
       RG=1
       LOTPLAY=0
       CLOSE #4
       OPEN SHRST36$ AS #4 LEN=1
       IF LOF(4)=0 THEN RG=0
       CLOSE #4
       IF RG=0 THEN
         KILL SHRST36$
       ELSE
         OPEN SHRST36$ FOR INPUT AS #4
         LINE INPUT #4,R4$
         LINE INPUT #4,R5$
         LINE INPUT #4,R6$
         CLOSE #4
         CALL CAPIT(R4$)
         CALL CAPIT(R5$)
         RG1#=VAL(R6$)
         RG2#=21
         FOR RG3=1 TO LEN(R4$)
           RG2#=ASC(MID$(R4$,RG3,1))*3+RG2#
         NEXT RG3
         RG2#=INT(SQR(RG2#*PLRCRED#))
         FOR RG3=1 TO LEN(R5$)
           RG2#=ASC(MID$(R5$,RG3,1))*5+RG2#
         NEXT RG3
         RG2#=INT(SQR(RG2#*PLRCRED#*7))
         IF RG1#=RG2# THEN
           SHRSV35$=R4$
           SHRSV37$=R5$
           LOTPLAY=-1
         ELSE
           BEEP
           BEEP
           PRINT " * INVALID REGISTRATION KEY! *"
           BEEP
           BEEP
           CLOSE
           END
         END IF
       END IF
       IF LOTPLAY THEN
         SHRSV35$="Registered to "+SHRSV35$
         SHRSV37$="Registered by "+SHRSV37$
       ELSE
         IF SHRSV04 THEN
           CALL CENTERLINE("ONLY REGISTERED SYSOPS CAN RUN BETA TEST COPIES!")
           BEEP
           BEEP
           END
         ELSE
           SHRSV35$="UNREGISTERED EVALUATION COPY!"
           SHRSV37$="PLEASE ENCOURAGE YOUR SYSOP TO REGISTER THIS GAME."
           RG4=0
           RG5=0
           FOR RG3=1 TO LEN(SHRSV35$)
             RG4=ASC(MID$(SHRSV35$,RG3,1))+RG4
           NEXT RG3
           FOR RG3=1 TO LEN(SHRSV37$)
             RG5=ASC(MID$(SHRSV37$,RG3,1))+RG5
           NEXT RG3
           IF RG4<>2085 OR RG5<>3496 THEN
             CLOSE
             FOR RG3=1 TO 1 STEP 0
             NEXT RG3
           END IF
         END IF
       END IF
     END SUB
' ----------------------------------------------------------------------------
' XANNORHQ - Handle assault on the Xannor Headquarters sector
' ----------------------------------------------------------------------------
     SUB XANNORHQ STATIC
       FGCOLOR=7
       CLOSE #4
       OPEN "XannorHQ.TXT" FOR INPUT AS #4
       WHILE NOT EOF(4)
         LINE INPUT #4,XH1$
         CALL PRINTLINE(XH1$)
       WEND
       CLOSE #4
       CALL SHOW("[PAUSE]")
       CALL DELAY(99!)
       CALL PRINTLINE("")
       BLINKFG=1
       CALL CPRINT("Collect 1,000,000 credits bonus!")
       TYPAHD$=""
       XH2=1000000
       CALL ADDFTRS(XH2)
       FOR XH3=1 TO 3
         CALL TUNE(2!)
       NEXT XH3
       XH1$=STRING$(79,"*")
       XH4$="Congratulations go to "+PLRNAME$+" who defeated the Xannor HQ!!!"
       CALL ADDNEWS(XH1$)
       CALL ADDNEWS(XH4$)
       CALL ADDNEWS(XH1$)
       CALL SENDRADIO(-2!,-2!,XH1$)
       CALL SENDRADIO(-2!,-2!,XH4$)
       CALL SENDRADIO(-2!,-2!,XH1$)
       GET #1,PLRENDR+21
       LSET SHRSV13$=MKS$(PLRRECN)
       PUT #1,PLRENDR+21
     END SUB
' ----------------------------------------------------------------------------
' PLASMABOLT - Fire plasma bolt weapon from planetary citadel or ship
' ----------------------------------------------------------------------------
     SUB PLASMABOLT(PB1,PB2,PB3,PB4) STATIC
       IF PB4 THEN PB5$="The Mercenary" ELSE PB5$=PLRNAME$
       PB6#=PB3*2500000
       PB7=PB6#/50
       CALL PRINTLINE("")
       CALL SHOW("Loading course into targeting computer.")
       CALL PRINTLINE("")
       CALL TUNE(4!)
       CALL DELAY(1!)
       CALL PRINTLINE("Plasma bolts targeted... firing"+STR$(PB6#)+" megawatts!")
       CALL PRINTLINE("")
       CALL DELAY(1!)
       FOR PB8=1 TO PB3
         CALL PRINTLINE("Firing"+STR$(PB8)+"!")
         CALL TUNE(7!)
       NEXT PB8
       CALL PRINTLINE("")
       CALL PRINTLINE("* Tracking Report *")
       CALL PRINTLINE("")
PB9:
       IF PB1=PB2 THEN
         PB1=0
         PATHQUE%(PB1,1)=PB2
         PATHQUE%(PB2,1)=0
         P10=0
       ELSE
         CALL FINDPATH(PB1,PB2,0!)
       END IF
       P11=PB1
P12:
       IF PB1<>P11 THEN PB6#=PB6#-PB7
       P11=PATHQUE%(P11,1)
       IF P11=0 OR PB6#<1 THEN GOTO P13
       CALL PRINTLINE("Bolt entering sector"+STR$(P11)+"."+STR$(INT(PB6#))+" Megawatts remaining.")
       CALL DELAY(.5)
       IF P11=WORMHD1 OR P11=WORMHD2 THEN
         PB1=P11
         PB2=INT(RND*(SECENDR-PLRENDR)+1)
         CALL PRINTLINE("")
         CALL WARNLINE("The plasma bolt is deflected by a black hole in sector"+STR$(P11)+" to sector"+STR$(PB2)+"!")
         CALL PRINTLINE("")
         GOTO PB9
       END IF
       P14=P11+PLRENDR
       GET #1,P14
       P10=0
       IF CVS(RECFL25$)>0 OR CVS(RECFL12$)>0 OR CVS(RECFL15$)>0 OR CVS(RECFL08$)>0 THEN P10=1
       FOR P15=2 TO PLRENDR
         IF PLRDATA(P15,0)=P11 THEN
           P10=1
           EXIT FOR
         END IF
       NEXT P15
       IF P10=0 THEN GOTO P12
       IF CVS(RECFL12$)>0 THEN
         P16#=CVS(RECFL12$)
         P17=CVS(RECFL13$)
         P18$="The Xannor"
         IF P17=-2 THEN P18$="Mercenaries"
         IF P17>1 THEN
           GET #1,P17
           P18$=LEFT$(RECFL01$,CVS(RECFL13$))
         END IF
         IF P17=PLRRECN THEN P18$="YOU"
         CALL CPRINT("Sector:"+STR$(P11)+" defended by "+P18$+" with"+STR$(P16#)+" fighters.")
         BOLDFG1=1
         CALL TUNE(2!)
         P19#=0
         IF PB6#>0 THEN
           WHILE PB6#>0 AND P19#<P16#
             P19#=INT(PB6#/5000)+P19#+1
             PB6#=PB6#-RND*25000
           WEND
           IF PB6#<0 THEN PB6#=0
           IF P19#>P16# THEN P19#=P16#
           CALL PRINTLINE("The plasma bolts destroyed"+STR$(P19#)+" fighters!")
           P16#=P16#-P19#
           IF P19#>9 THEN
             P20$=PB5$+"'s plasma bolts destroyed"+STR$(P19#)+" fighters in sector"+STR$(P11)+"!"
             CALL ADDNEWS(P20$)
           END IF
           GET #1,P14
           LSET RECFL12$=MKS$(P16#)
           IF P16#=0 THEN
             LSET RECFL12$=MKS$(0)
             LSET RECFL13$=MKS$(0)
           END IF
           PUT #1,P14
           IF P16#=0 AND P11=SHRS63 THEN CALL XANNORHQ
           IF PB6#<1 THEN GOTO P13
         END IF
       END IF
P21:
       GET #1,P14
       P16#=CVS(RECFL25$)
       P22=CVS(RECFL15$)
       P10=0
       IF P16#>0 THEN
         CALL TUNE(5!)
         P20$=PB5$+"'s Plasma Bolts hit sector mines in sector"+STR$(P11)+"!"
         CALL ADDNEWS(P20$)
         PB01=0
         WHILE PB6#>0 AND PB01<P16#
           PB01=PB01+INT(PB6#*.000001#)+1
           PB6#=PB6#-RND*25000
         WEND
         IF PB6#<0 THEN PB6#=0
         IF PB01>P16# THEN PB01=P16#
         P20$=" plasma bolts destroyed"+STR$(PB01)+" mines in sector"+STR$(P11)+"!"
         CALL ADDNEWS(PB5$+"'s"+P20$)
         CALL CPRINT("The"+P20$)
         GET #1,P14
         LSET RECFL25$=MKS$(P16#-PB01)
         PUT #1,P14
         IF PB6#<1 THEN GOTO P13
       END IF
LPBL01:
       FOR P15=2 TO PLRENDR
         IF PLRDATA(P15,0)=P11 AND PB6#>0 THEN
           GET #1,P15
           P16#=CVS(RECFL07$)
           PBVA01=CVS(RECFL05$)
           PBVA02=FGCOLOR
           FGCOLOR=5
           CALL TUNE(2!)
           P19#=0
           WHILE PB6#>0 AND P19#<P16#
             P19#=INT(PB6#/5000)+P19#+1
             PB6#=PB6#-RND*25000
           WEND
           PBVA03=0
           WHILE PB6#>0 AND PBVA03<PBVA01
             PBVA03=PBVA03+INT(PB6#/10000)+1
             PB6#=PB6#-RND*25000
           WEND
           IF P19#>P16# THEN P19#=P16#
           IF PBVA03>PBVA01 THEN PBVA03=PBVA01
           P16#=P16#-P19#
           PBVA01=PBVA01-PBVA03
           GET #1,P15
           P20$=" plasma bolts hit "+LEFT$(RECFL01$,CVS(RECFL13$))+" in"+STR$(P11)+" reducing"
           CALL ADDNEWS(PB5$+"'s"+P20$)
           CALL CPRINT("The"+P20$)
           P20$="shields to"+STR$(PBVA01)+" units and destroying"+STR$(P19#)+" fighters!"
           CALL ADDNEWS(P20$)
           CALL CPRINT(P20$)
           FGCOLOR=PBVA02
           IF PBVA01<1 THEN
             CURPORT=P15
             GET #1,CURPORT
             IF CURPORT<>PLRRECN THEN P20$=LEFT$(RECFL01$,CVS(RECFL13$))+" was destroyed!" ELSE P20$="YOU were destroyed!"
             PBVA02=CVS(RECFL25$)
             LSET RECFL25$=MKS$(0)
             LSET RECFL15$=MKS$(0)
             PUT #1,CURPORT
             BLINKFG=1
             CALL CPRINT(P20$)
             IF PBVA02 THEN
               BLINKFG=1
               CALL CPRINT("*** WARNING, "+LEFT$(RECFL01$,CVS(RECFL13$))+" had sector mines!")
               GET #1,P14
               LSET RECFL25$=MKS$(CVS(RECFL25$)+PBVA02)
               PUT #1,P14
             END IF
             IF CURPORT<>PLRRECN THEN
               CALL TAKEPORTS(CURPORT,PLRRECN)
               CALL TUNE(3!)
               CALL SALVAGE(CURPORT,PLRRECN)
             ELSE
               SHRSV09=-1
               PLRDATA(PLRRECN,0)=0
             END IF
             IF PB6#>0 AND PBVA02>0 THEN GOTO P21
           ELSE
             GET #1,P15
             LSET RECFL05$=MKS$(PBVA01)
             LSET RECFL07$=MKS$(P16#)
             PUT #1,P15
           END IF
           IF PB6#<1 THEN GOTO P13
         END IF
       NEXT P15
       IF PB6#>0 AND P22 THEN
         REDIM PBVA04(3),PBVA05(3)
         CALL PRODUCE(P22)
         GET #1,P22+PRTENDR
         PBVA04(1)=CVS(RECFL03$)
         PBVA04(2)=CVS(RECFL04$)
         PBVA04(3)=CVS(RECFL05$)
         PBVA05(1)=CVS(RECFL06$)
         PBVA05(2)=CVS(RECFL07$)
         PBVA05(3)=CVS(RECFL08$)
         PBVA06$=LEFT$(RECFL01$,CVS(RECFL13$))
         PBVA07=CVS(RECFL11$)
         PBVA08=PBVA07
         P20$=" plasma bolts hit planet "+PBVA06$+" in sector"+STR$(P11)+"!"
         CALL PRINTLINE("The"+P20$)
         CALL ADDNEWS(PB5$+"'s"+P20$)
         CALL TUNE(2!)
         PBVA09=PBVA04(1)+PBVA04(2)+PBVA04(3)
         WHILE (PLNPROD(1)>0 OR PBVA04(2)>0 OR PBVA04(3)>0) AND PB6#>0
           PBVA10=PB6#*.000004#
           PBVA07=PBVA07-PBVA10
           PBVA04(1)=PBVA04(1)-PBVA10
           PBVA04(2)=PBVA04(2)-PBVA10
           PBVA04(3)=PBVA04(3)-PBVA10
           PB6#=PB6#-RND*25000
         WEND
         FOR PB8=1 TO 3
           IF PBVA04(PB8)<0 THEN PBVA04(PB8)=0
           IF PBVA05(PB8)>PBVA04(PB8)*10 THEN PBVA05(PB8)=PBVA04(PB8)*10
         NEXT PB8
         PB8=PBVA04(1)+PBVA04(2)+PBVA04(3)
         P20$="Productivity reduced by"+STR$(PBVA09-PB8)+" units to"+STR$(PB8)+" units!"
         CALL PRINTLINE(P20$)
         CALL ADDNEWS(P20$)
         GET #1,P22+PRTENDR
         LSET RECFL03$=MKS$(PBVA04(1))
         LSET RECFL04$=MKS$(PBVA04(2))
         LSET RECFL05$=MKS$(PBVA04(3))
         LSET RECFL06$=MKS$(PBVA05(1))
         LSET RECFL07$=MKS$(PBVA05(2))
         LSET RECFL08$=MKS$(PBVA05(3))
         PBVA07=INT(PBVA07)
         IF PBVA07<1 THEN
           PBVA07=0
           LSET RECFL10$=MKS$(0)
         END IF
         LSET RECFL11$=MKS$(PBVA07)
         PUT #1,P22+PRTENDR
         IF PBVA04(1)=0 AND PBVA04(2)=0 AND PBVA04(3)=0 THEN
           GET #1,P22+PRTENDR
           LSET RECFL13$=MKS$(0)
           PUT #1,P22+PRTENDR
           GET #1,P11+PLRENDR
           LSET RECFL15$=MKS$(0)
           PUT #1,P11+PLRENDR
           P20$="The planet was destroyed!!"
           CALL PRINTLINE(P20$)
           CALL TUNE(3!)
           CALL ADDNEWS(P20$)
         ELSE
           IF PBVA08 THEN
             P20$="Ground forces reduced by"+STR$(PBVA08-PBVA07)+" units to"+STR$(PBVA07)+"!"
             CALL PRINTLINE(P20$)
             CALL ADDNEWS(P20$)
           END IF
         END IF
         IF PB6#<1 THEN GOTO P13
       END IF
       IF PB6#>0 THEN GOTO P12
P13:
       CALL PRINTLINE("")
       CALL PRINTLINE("Plasma bolts dissipated.")
       CALL PRINTLINE("")
     END SUB
' ----------------------------------------------------------------------------
' OPENDATA - Open YTDATA.DAT and map the 137-byte record fields
' ----------------------------------------------------------------------------
33333 SUB OPENDATA STATIC
       ON ERROR GOTO 64010
       CLOSE #1
       OPEN "ytdata.dat" AS #1 LEN=137
       FIELD #1,41 AS RECFL01$,4 AS RECFL02$,4 AS RECFL03$,4 AS RECFL04$,4 AS RECFL05$,4 AS RECFL06$,4 AS RECFL07$,4 AS RECFL08$,4 AS RECFL09$,4 AS RECFL10$,4 AS RECFL11$,4 AS RECFL12$,4 AS RECFL13$, _
       4 AS RECFL14$,4 AS RECFL15$,4 AS RECFL16$,4 AS RECFL17$,4 AS SHRSV13$,4 AS RECFL21$,4 AS RECFL20$,4 AS RECFL22$,4 AS RECFL23$,4 AS RECFL24$,4 AS RECFL25$
       GET #1,1
       REALFST$=LEFT$(RECFL01$,CVS(RECFL02$))
       STARTYR=CVS(RECFL03$)
       SHRS61=CVS(RECFL04$)
       PLRENDR=CVS(RECFL05$)
       SECENDR=CVS(RECFL06$)
       PRTENDR=CVS(RECFL07$)
       LOCSCRN=CVS(RECFL13$)
       PLNENDR=CVS(RECFL15$)
       SHRSV57=CVS(RECFL17$)
       TURNSPD=CVS(SHRSV13$)
       SHRS63=CVS(RECFL22$)
       GENPRTS=CVS(RECFL23$)
       SHRSV53=CVS(RECFL25$)
       CALL TOUPPER(REALFST$)
       IF SHRS63=0 THEN
         LSET RECFL22$=MKS$(85)
         PUT #1,1
         SHRS63=85
       END IF
       IF TURNSPD<20 THEN TURNSPD=200
       IF REALFST$="" THEN REALFST$="ytscore.asc"
       IF LOCSCRN<-1 OR LOCSCRN>0 OR LOCALMD THEN LOCSCRN=-1
       IF SHRSV57<0 OR SHRSV57>9 THEN SHRSV57=3
       IF SHRSV53=0 THEN SHRSV53=100
       IF GENPRTS<5 OR GENPRTS>1000 THEN GENPRTS=1000
       IF SHRS61<100 OR SHRS61>2500 THEN SHRS61=500
       IF PLRDATA(1,0)=0 THEN
         FOR ODVA01=2 TO PLRENDR
           GET #1,ODVA01
           PLRDATA(ODVA01,0)=CVS(RECFL06$)
           PLRDATA(ODVA01,1)=CVS(RECFL24$)
           IF PLRDATA(ODVA01,1)<0 OR PLRDATA(ODVA01,1)>1 THEN
             PLRDATA(ODVA01,1)=1
             LSET RECFL24$=MKS$(1)
             PUT #1,ODVA01
           END IF
         NEXT ODVA01
         PLRDATA(1,0)=1
       END IF
       WORMHD1=INT(RND*(SECENDR-PLRENDR-2))+2
       WORMHD2=INT(RND*(SECENDR-PLRENDR-2))+2
     END SUB
' ----------------------------------------------------------------------------
' SOUNDFLIP - Toggle local PC speaker sound effects on or off
' ----------------------------------------------------------------------------
     SUB SOUNDFLIP STATIC
       SHRSV48=NOT SHRSV48
       IF LOCALMD THEN SHRS62=SHRSV48
       PRINT
       PRINT "Sound ";
       IF SHRSV48 THEN PRINT "ON" ELSE PRINT "OFF"
     END SUB
