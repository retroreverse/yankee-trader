' ============================================================================
' YT.BAS - Yankee Trader v3.6 Main Game Module
'
' Main command loop, navigation, starport trading, planet management and
' citadels, ship/fighter combat, team alliances, radio messaging, spy drones,
' sysop chat/hotkeys, terminal I/O, and error trapping.
' ============================================================================
     DIM BASEPRC(3),WARPTBL(6),SHIPTBL(30),PLNSTOK#(9),PLNPROD(9),PLRDATA(51,1),PLNBONP(9),PATHQUE%(3000,1),SPYLIST%(3,1),TEAMMBR(4)
     COMMON STARTYR,SHRSV01,DROPFLN$,BASEPRC(),SHRSV03,BGCOLOR,SHRSV04,WORMHD1,WORMHD2,BLINKFG,SHRSV05,SHRSV06,CURDAYN,CMDARGS$,SHRSV08,WARPTBL(),SHRSV09,SHIPTBL(),FGCOLOR,REALFST$,ALSFSTN$,SHRSV12, _
       RECFL01$,RECFL02$,RECFL03$,RECFL04$,RECFL05$,RECFL06$,RECFL07$,RECFL08$,RECFL09$,RECFL10$,RECFL11$,RECFL12$,RECFL13$,RECFL14$,RECFL15$,RECFL16$,RECFL17$,SHRSV13,SHRSV14,RECFL20$,RECFL21$, _
       RECFL22$,RECFL23$,RECFL24$,RECFL25$,SHRSV16,SHRSV17,SHRSV18,SHRSV19,SHRSV20,BOLDFG1,NXTTICK,PLNRECN,LOCALMD,ALSLSTN$,SCOREFL$,PLNENDR,SHRSV26,PLRENDR,SECENDR,PRTENDR,GENPRTS,SHRSV28,PLNSTOK#(), _
       CURPORT,PLNPROD(),SHRSV29,PLRDATA(),MAXHLDS,PLNBONP(),PLRRECN,PLRNAME$,CURSECT,TURNSPD,SHRSV33,SHRSV34,SHRSV35,SHRST36$,SHRSV37,LOTPLAY,PLRCRED#,PATHQUE%(),SECRECN,SHRSV41,SHRSV42,SHRSV43, _
       SHRSV44,SHRS45D#,LOCSCRN,SHRSV48,SPYLIST%(),SHRST49$,SHRSV50,SHRSV51,TEAMMBR(),TURNSLF,SHRSV53,SHRSV54,SHRSV55,ENDTIME,SHRSV57,SHRSV58,TIMELFT$,SAMETMF,SHRST59$,SHRST60$,SHRSV61,SHRSV62,SHRSV63,SHRSV64,TYPEAHD$
     BASEPRC(1)=20-RND*5+RND*5
     BASEPRC(2)=30-RND*7+RND*7
     BASEPRC(3)=40-RND*10+RND*10
     VERSTRG$="Version 3.6 * YT * Compiled 03/16/94"
     RANDOMIZE -TIMER
     KEY(4) ON
     KEY(5) ON
     KEY(8) ON
     KEY(9) ON
     KEY(10) ON
     ON KEY(4) GOSUB FLIPSFX
     ON KEY(5) GOSUB EXITPGM
     ON KEY(8) GOSUB SETLMT1
     ON KEY(9) GOSUB TOGLSCR
     ON KEY(10) GOSUB SYSCHAT
     ON ERROR GOTO ERRTRAP
     CALL STARTUP
3    INITFG=5
     TMPST1$=CHR$(13)
     SCOREFL$=CHR$(10)
     TMPST2$=CHR$(29)+" "+CHR$(29)
     K1$=CHR$(8)+" "+CHR$(8)
     CALL CAPIT(ALSFSTN$)
     CALL CAPIT(ALSLSTN$)
     DIM I1(4),MSG$(9),VL1#(7),I20(4)
     MSG$(1)="Ore.........."
     MSG$(2)="Organics....."
     MSG$(3)="Equipment...."
     MSG$(4)="Fighters....."
     MSG$(5)="Missiles....."
     MSG$(6)="Mines........"
     MSG$(7)="Credits......"
     MSG$(8)="Forces......."
     MSG$(9)="Plasma bolts."
     SHRST36$="YT.REG"
     PLRCRED#=111355062389
     GOTO 10000
60
     FGCOLOR=1
     CALL SHOWINFO
     GOSUB 70
     OS$="Generating ScoreBoard"
     GOSUB 100
     CALL SCOREBOARD(REALFST$)
     GOSUB 70
     NF=1
     LN1$=REALFST$
     GOSUB SHF
     IF NOT LOTPLAY THEN
       CALL WARNLINE("PLEASE HELP YOUR SYSOP REGISTER THIS GAME.")
       CALL DELAY(10!)
       GOSUB 70
     END IF
     OS$="Returning to "+DROPFLN$+"..."
     GOSUB 80
     CLOSE
     END
70
     CALL PRINTLINE("")
     RETURN
75
     GOSUB 70
     BOLDFG1=1
     BLINKFG=1
     TYPEAHD$=""
80
     S1$=OS$
     PF=0
     GOSUB CK
     RETURN
85   GOSUB 70
     GOTO 80
100
     S1$=OS$
     CALL TIMELEFT
     PF=1
     GOSUB CK
     RETURN
400
     GOSUB GI
     OS$=IB$
     RETURN
500
     GOSUB 400
     CALL TOUPPER(OS$)
     RETURN
600
     GOSUB 500
     IF OS$="" THEN RETURN
     IF INSTR(OS$,"E") THEN OS$=""
     RETURN
5000
     CALL FINDPATH(1!,2!,0!)
     IF SHRSV16 THEN CALL SENDANSI
     CALL STATUSBAR
     LN1$="YTOPEN.Asc"
     GOSUB SHF
     RETURN
10000
     NF=1
     CALL OPENDATA
     FGCOLOR=6
     GOSUB 70
     CALL TITLEPAGE(VERSTRG$)
     GOSUB 5000
     FGCOLOR=5
     OS$="Initializing..."
     GOSUB 85
     CALL DAYNUMBER(CURDAYN,STARTYR)
     M10=CURDAYN
     CALL LOCKOUT
     OS$="Welcome "+ALSFSTN$+"!"
     GOSUB 85
     OS$="Searching my records for your name."
     GOSUB 80
     GOSUB ALI
     PLRNAME$=ALSFSTN$+" "+ALSLSTN$
     FOR M20=2 TO PLRENDR
       GET #1,M20
       IF LEFT$(RECFL01$,CVS(RECFL13$))=PLRNAME$ THEN
         PLRRECN=M20
         FGCOLOR=2
         GOSUB 70
         CALL LOGONMSG(M10)
         GOTO 19000
       END IF
     NEXT M20
11000
     FGCOLOR=5
     OS$="Entering a new player..."
     GOSUB 85
     FOR PLRRECN=2 TO PLRENDR
       GET #1,PLRRECN
       IF CVS(RECFL13$)<1 THEN 11120
     NEXT PLRRECN
     OS$="I'm sorry but the game is full. Try again tomorrow."
     GOSUB 75
     CALL ADDNEWS("***"+DATE$+" "+PLRNAME$+": New player not allowed - game full.")
     END
11120 GET #1,1
     OS$="Notice: If your ship is dead and you have not played for"+STR$(CVS(RECFL11$))
     GOSUB 85
     OS$="days, it will be deleted to make room for someone else."
     GOSUB 80
     GOSUB 70
     CALL NEWSHIP(M10,PLRRECN)
     GET #1,PLRRECN
     LSET RECFL01$=PLRNAME$
     LSET RECFL13$=MKS$(LEN(PLRNAME$))
     LSET RECFL14$=MKS$(0)
     PUT #1,PLRRECN
     CALL ADDNEWS("-=*=- "+DATE$+" "+PLRNAME$+" New Player Entered -=*=-")
     GOSUB 28000
     GOTO 19000
15300 OS$="Your ship has been destroyed!"
     FGCOLOR=3
     GOSUB 75
     GET #1,PLRRECN
     CURPORT=PLRRECN
     CALL TUNE(3!)
     CALL TAKEPORTS(CURPORT,PLRRECN)
     CALL DELAY(5!)
     GOTO 60
19000
     GOSUB RDP
     IF CURSECT<1 THEN
       LSET RECFL06$=MKS$(1)
       PUT #1,PLRRECN
     END IF
19100 GOSUB RDP
     IF VL1#(0)>GENPRTS THEN
       LSET RECFL09$=MKS$(0)
       LSET RECFL10$=MKS$(0)
       LSET RECFL11$=MKS$(GENPRTS)
       LSET RECFL08$=MKS$(GENPRTS)
       PUT #1,PLRRECN
     END IF
     CALL STATUSBAR
     CALL SHOWINFO
     GOSUB 70
     OS$="[ Press any Key ]"
     GOSUB 100
     CALL DELAY(99!)
     GOSUB 70
19999 CALL READRADIO(PLRRECN,0!)
20000
     NTR=0
     GOSUB 21100
     GOSUB RDP
     IF CURSECT=WORMHD1 OR CURSECT=WORMHD2 THEN
       GOSUB 70
       CALL WARNLINE("A *-BLACK HOLE-* grabs you!")
       TYPEAHD$=""
       CALL ESCAPEWARP
       GOTO 20000
     END IF
     FGCOLOR=3
     GET #1,SECRECN
     M30=CVS(RECFL15$)
     SFT#=CVS(RECFL12$)
     M40=CVS(RECFL13$)
     WARPTBL(1)=CVS(RECFL02$)
     WARPTBL(2)=CVS(RECFL03$)
     WARPTBL(3)=CVS(RECFL04$)
     WARPTBL(4)=CVS(RECFL05$)
     WARPTBL(5)=CVS(RECFL06$)
     WARPTBL(6)=CVS(RECFL07$)
     IF CVS(RECFL25$)>0 AND M50=0 THEN
       CALL MINEFIELD
       IF SHRSV09 THEN 15300
       GOTO 20000
     END IF
     IF M40=PLRRECN OR SFT#=0 THEN 22000
     IF M40>0 THEN
       GET #1,M40
       IF CVS(RECFL14$)=M60 AND M60<>0 THEN 22000
     END IF
     OS$="You have to defeat the fighters before you can enter this sector."
     GOSUB 75
20200 GOSUB RDP
     FGCOLOR=3
     OS$="Fighters:"+STR$(FT2#)+" /"+STR$(SFT#)
     GOSUB 85
20210 OS$="Option? (A,B,D,I,Q,S,T,W,?=Help):? "
     GOSUB 100
     GOSUB 500
     IF OS$="" THEN OS$="?"
20235 IF OS$="S" THEN 20000
     IF OS$="I" THEN
       CALL SHOWINFO
       GOTO 20200
     END IF
     ON INSTR("AQBDWT",OS$) GOTO 20400,20500,20600,20800,20900,32800
     IF OS$<>"?" THEN
       OS$="Invalid command."
       GOSUB 75
       GOSUB 70
       GOTO 20210
     END IF
     GOSUB 70
     OS$="<Help>"
     GOSUB 80
     OS$="A - <A>ttack"
     GOSUB 85
     OS$="B - <B>ribe Fighters"
     GOSUB 80
     OS$="D - <D>rop a Mine"
     GOSUB 80
     OS$="I - <I>nformation about your ship"
     GOSUB 80
     OS$="Q - <Q>uit the game"
     GOSUB 80
     OS$="S - Display <S>ector"
     GOSUB 80
     OS$="T - <T>eam Menu"
     GOSUB 80
     OS$="W - Emergency <W>arp"
     GOSUB 80
     GOTO 20200
20400 OS$="<Attack>"
     GOSUB 80
     IF FT2#<1 THEN
       OS$="You don't have any fighters!"
       GOSUB 75
       GOTO 20200
     END IF
     OS$="Attack with how many fighters? "
     GOSUB 100
     GOSUB 600
     M70=VAL(OS$)
     IF M70>FT2# THEN
       OS$="You only have"+STR$(FT2#)+"!"
       GOSUB 75
       GOTO 20200
     END IF
20430 IF M70<1 THEN 20200
     GET #1,SECRECN
     M40=CVS(RECFL13$)
     CR2#=0
     SH2#=0
     NTR=0
     GOSUB RDP
     CALL TUNE(2!)
20431 IF M70-CR2#<SFT#-SH2# THEN M80=INT((M70-CR2#)/20) ELSE M80=INT((SFT#-SH2#)/20)
     IF M80<1 THEN M80=1
     IF (M70-CR2#)/(SFT#-SH2#)>10 AND NTR=0 THEN
       GOSUB RDP
       OS$="RADIO MESSAGE COMING IN!"
       GOSUB 85
       CALL TUNE(4!)
       OS$="This is the captain of the fighter group in sector"+STR$(CURSECT)
       GOSUB 85
       IF M40>1 THEN
         OS$="WE WISH TO SURRENDER!!!"
         GOSUB 75
         GOSUB 70
         PRM$="Will you accept our surrender? [Y]/N -=>"
         GOSUB YNP
       END IF
       IF M40=-1 THEN
         OS$="Whee fyte to the deeth hoo-man slyme!"
         GOSUB 80
         CALL TUNE(5!)
       END IF
       IF M40=-2 THEN
         OS$="We'll DIE before joining with a slyme like you "+ALSFSTN$+"!"
         GOSUB 80
         CALL TUNE(5!)
       END IF
       NTR=1
       IF OS$="Y" OR OS$="" THEN
         OS$=" We join your forces!"
         GOSUB 85
         CALL TUNE(1!)
         CALL ADDNEWS(STR$(SFT#-SH2#)+" fighters in sector"+STR$(CURSECT)+" surrendered to "+PLRNAME$)
         FT2#=FT2#-CR2#-SH2#+SFT#
         OS$=STR$(SFT#-SH2#)+" fighters surrendered!"
         SFT#=0
         GOSUB 80
         GOTO 20435
       END IF
     END IF
20433 IF RND+WARPS/10<.45 THEN CR2#=M80+CR2# ELSE SH2#=M80+SH2#
     IF M70>CR2# AND SH2#<SFT# THEN 20431
     FT2#=FT2#-CR2#
     SFT#=SFT#-SH2#
20435 GOSUB 70
     OS$=" You lost"+STR$(CR2#)+" fighter(s)"
     GOSUB 80
     OS$=" You destroyed"+STR$(SH2#)+" enemy fighters."
     GOSUB 80
     IF FT2#<1 AND SFT#>0 THEN
       OS$="Fighters gone! Enemy attacking your ship!"
       GOSUB 75
       GOSUB 70
       CALL SHOWDAMAGE(SFT#,M90)
     END IF
     GET #1,PLRRECN
     LSET RECFL05$=MKS$(M90)
     LSET RECFL07$=MKS$(FT2#)
     PUT #1,PLRRECN
     GET #1,SECRECN
     LSET RECFL12$=MKS$(SFT#)
     IF SFT#<1 THEN LSET RECFL13$=MKS$(0)
     PUT #1,SECRECN
     IF FT2#<1 AND M90<1 THEN 15300
     GOSUB 70
     IF SH2#>0 THEN
       GOSUB RDP
       CALL ADDNEWS(PLRNAME$+" destroyed"+STR$(SH2#)+" fighters belonging to "+CHB$)
       IF M40=-2 THEN IDX1=-1
       IF M40=-1 THEN
         GOSUB RDP
         IDX2=INT(SH2#/200)
         IF IDX2+TURNSLF>SHRSV61 THEN IDX2=SHRSV61-TURNSLF
         IF IDX2>=1 THEN
           TURNSLF=TURNSLF+IDX2
           LSET RECFL04$=MKS$(TURNSLF)
           PUT #1,PLRRECN
           STR1$=STR$(IDX2)+" turns bonus for destroying"+STR$(SH2#)+" Xannor!!"
           OS$="Collect"+STR1$
           BOLDFG1=1
           GOSUB 80
           CALL ADDNEWS(PLRNAME$+" collected"+STR1$)
           IF SFT#<1 THEN CALL SPECIALS(0!)
         END IF
       END IF
     END IF
     IF FT2#<1 AND M40=-2 AND RND<.5 AND M90<1 THEN 15300
     IF SFT#>0 THEN 20200
     OS$="You defeated all the fighters and have"+STR$(FT2#)+" left."
     GOSUB 80
     IF CURSECT=SHRSV63 AND M40=-1 THEN CALL XANNORHQ
     GOTO 21000
20500 GOSUB QUITCFM
     GOTO 20200
' -- Quit game confirmation
QUITCFM:
     OS$="<Quit>"
     FGCOLOR=7
     GOSUB 80
     PRM$="Are you sure (Y/N)? "
     GOSUB YNP
     IF OS$="Y" THEN 60
     RETURN
20600
     IF M40<>-2 THEN
       OS$="We don't accept no Bribes "+ALSFSTN$+"!"
       GOSUB 75
       IF SFT#>FT2# AND RND<.33 OR M40=-1 THEN
         M70=FT2#
         GOTO 20430
       ELSE
         GOTO 20000
       END IF
      END IF
     IF M30 THEN
       OS$="Scram "+ALSFSTN$+", This planet is OURS!"
       GOSUB 75
       GOTO 20000
     END IF
     IF RND<.05 OR FT2#<SFT# AND RND>.9 OR IDX1 THEN
       OS$="We just want your miserable life "+ALSFSTN$+"!"
       GOSUB 75
       M70=FT2#
       IF FT2#<1 AND M90<1 THEN 15300
       GOTO 20430
     END IF
     OS$="We MAY join up if you pay us enough "+ALSFSTN$+"!"
     GOSUB 85
     OS$="You have"+STR$(CREDAMT#)+" credits. How much do you offer? -+>"
     GOSUB 100
     GOSUB 600
     IF OS$="" THEN 20000
     IDX2=VAL(OS$)
     IF IDX2>CREDAMT# OR IDX2<RND*SFT#*2+SFT# THEN
       OS$="You insult us "+ALSFSTN$+"! Prepare to DIE!"
       GOSUB 75
       M70=FT2#
       IF FT2#<1 AND M90<1 THEN 15300
       GOTO 20430
     END IF
     OS$="Good Deal! We join up with you!"
     GOSUB 75
     CALL TUNE(1!)
     GET #1,SECRECN
     LSET RECFL13$=MKS$(0)
     LSET RECFL12$=MKS$(0)
     PUT #1,SECRECN
     GOSUB RDP
     LSET RECFL07$=MKS$(SFT#+FT2#)
     LSET RECFL12$=MKS$(CREDAMT#-IDX2)
     PUT #1,PLRRECN
     GOTO 20000
20800 GOSUB 24501
     GOTO 20000
20900
     GOSUB CHKTRNS
     IF NTR THEN 20000
     GOSUB 70
     BOLDFG1=1
     FGCOLOR=7
     OS$="This is a desperate move! Your engines will be drained and will take time"
     GOSUB 80
     BOLDFG1=1
     OS$="to recharge! You also risk a melt down! Are you sure you wish to do this?"
     GOSUB 80
     GOSUB 70
     BOLDFG1=1
     PRM$="[y/N] -=> "
     GOSUB YNP
     IF OS$="Y" THEN CALL ESCAPEWARP
     GOTO 20000
21000
     NTR=0
     GOSUB 21100
     GOTO 22000
21100
     CALL SENSORS(WARPTBL(),NTR,CHB$)
     RETURN
22000 LINCNT=0
     GOSUB RDP
     FGCOLOR=2
     GOSUB 70
     NTR=0
     OS$="Time:"+TIMELFT$+"Main Command (?=Help)? "
     GOSUB 100
     GOSUB 500
     IF OS$="X" THEN
       CALL SOUNDSET
       GOTO 21000
     END IF
     IF OS$="S" THEN
       NTR=1
       GOSUB 21100
       GOTO 21000
     END IF
     IF OS$="" THEN
       OS$="<Display>"
       GOSUB 85
       GOTO 21000
     END IF
     OS$=LEFT$(OS$,1)
     ON INSTR("W!+ABCFLMPQTD$GN",OS$) GOTO 20900,24605,24607,25000,24800,33640,24000,31000,23000,32850,22700,32800,24500,24900,24950,24975
     IF OS$="V" THEN
       CALL TITLEPAGE(VERSTRG$)
       GOTO 22000
     END IF
     IF OS$="I" THEN
       CALL SHOWINFO
       GOTO 22000
     END IF
     IF OS$="Z" THEN
       OS$="<Instructions>"
       GOSUB 80
       GOSUB 28000
       GOTO 22000
     END IF
     IF OS$<>"?" THEN
       OS$="Invalid command."
       GOSUB 75
       GOTO 22000
     END IF
     FGCOLOR=6
     OS$="<Help>"
     GOSUB 85
     GOSUB 70
     CALL LEFTJUSTIFY("[ENTER] - Re-display sector",40!)
     CALL PRINTLINE("$ - Take Credits from your ports")
     CALL LEFTJUSTIFY("! - Launch a Cruise Missile",40!)
     CALL PRINTLINE("A - <A>ttack a player's ship")
     CALL LEFTJUSTIFY("B - <B>uy a Port",40!)
     CALL PRINTLINE("C - Ship's <C>omputer")
     CALL LEFTJUSTIFY("D - <D>rop a Sector mine",40!)
     CALL PRINTLINE("F - Take or leave <F>ighters")
     CALL LEFTJUSTIFY("G - Initiate <G>enesis",40!)
     CALL PRINTLINE("I - <I>nfo on your ship")
     CALL LEFTJUSTIFY("L - <L>and on or create a planet",40!)
     CALL PRINTLINE("M - <M>ove to another sector")
     CALL LEFTJUSTIFY("N - Re<N>ame Port",40!)
     CALL PRINTLINE("P - Dock at a <P>ort (and trade)")
     CALL LEFTJUSTIFY("Q - <Q>uit game",40!)
     CALL PRINTLINE("S - <S>ensors")
     CALL LEFTJUSTIFY("T - <T>eam menu",40!)
     CALL PRINTLINE("V - <V>ersion Info")
     CALL LEFTJUSTIFY("W - Emergency <W>arp",40!)
     CALL PRINTLINE("X - Sound Effects On/Off")
     CALL LEFTJUSTIFY("Z - Instructions",40!)
     CALL PRINTLINE("+ - Fire Plasma Bolt")
     OS$="String commands by seperating them with a semicolons (;)."
     GOSUB 85
     OS$="To place an EXTRA 'hit enter' in a string, use an extra ';'."
     GOSUB 80
     OS$="Save a command string by placing a '/' at the end."
     GOSUB 80
     OS$="Then hit Control-R to [R]eplay the saved command."
     GOSUB 80
     OS$="You may repeat any command up to 20 times by putting"
     GOSUB 80
     OS$="a /R# at the end of your command. Replace the '#' with"
     GOSUB 80
     OS$="any number between 2 and 20. Example: your command/R20"
     GOSUB 80
     GOTO 22000
22700 GOSUB QUITCFM
     GOTO 22000
23000 GOSUB CHKTRNS
     IF NTR THEN 22000
     OS$="Warps lead to"
     FOR M20=1 TO 6
       IF WARPTBL(M20)<>0 THEN OS$=OS$+","+STR$(WARPTBL(M20))
     NEXT M20
     GOSUB 85
     GOSUB 70
23020 OS$="Move to which sector? "
     GOSUB 100
     GOSUB 600
     IF OS$="M" THEN 23020
     C10=VAL(OS$)
     IF C10<1 OR SECENDR-PLRENDR<C10 THEN 22000
     IF C10=CURSECT THEN
       OS$="That was quick! Felt like we didn't even move!"
       GOSUB 75
       GOTO 22000
     END IF
     FOR M20=1 TO 6
       IF WARPTBL(M20)=C10 THEN 23050
     NEXT M20
     OS$="You can't get there from here."
     GOSUB 75
     GOTO 22000
23050 GOSUB 70
     IF C20 THEN CALL SCANSECTOR(C10,NTR)
     IF NTR THEN
       GOSUB 70
       TYPEAHD$=""
       PRM$="Move into sector"+STR$(C10)+"? [y/N] "
       GOSUB YNP
       IF OS$<>"Y" THEN 22000
     END IF
     GOSUB TRN
     M50=0
     GET #1,PLRRECN
     LSET RECFL06$=MKS$(C10)
     PUT #1,PLRRECN
     PLRDATA(PLRRECN,0)=C10
     GOTO 20000
24000 OS$="<Drop/Take Fighters>"
     GOSUB 80
     GOSUB RDP
     IF CURSECT<8 THEN
       OS$="You can't leave fighters in the Union (sectors 1-7)"
       GOSUB 75
       GOTO 22000
     END IF
     GET #1,SECRECN
     VAL1=CVS(RECFL12$)
     IF VAL1>0 AND CVS(RECFL13$)<>PLRRECN THEN
       OS$="There are already fighters in this sector!"
       GOSUB 75
       GOTO 22000
     END IF
     OS$="You have"+STR$(VAL1+FT2#)+" fighters available."
     GOSUB 80
     OS$="Defend this sector with how many? "
     GOSUB 100
     GOSUB 600
     IF OS$="" THEN 22000
     M20=INT(VAL(OS$))
     IF M20<0 THEN 22000
     VAL2=VAL1-M20+FT2#
     IF VAL2<0 THEN
       OS$="You don't have that many!"
       GOSUB 75
       GOTO 22000
     END IF
     GET #1,SECRECN
     LSET RECFL12$=MKS$(M20)
     LSET RECFL13$=MKS$(PLRRECN)
     PUT #1,SECRECN
     GET #1,PLRRECN
     LSET RECFL07$=MKS$(VAL2)
     PUT #1,PLRRECN
     OS$="Done.  You have"+STR$(VAL2)+" fighters left."
     GOSUB 80
     CALL TUNE(4!)
     GOTO 22000
24500 GOSUB 24501
     GOTO 21000
24501 GOSUB RDP
     IDX2=CVS(RECFL25$)
     IF IDX2<0 THEN
       LSET RECFL25$=MKS$(0)
       PUT #1,PLRRECN
     END IF
     IF IDX2<1 THEN
       OS$="You don't HAVE any!"
       GOSUB 75
       RETURN
     END IF
     IF CURSECT<8 THEN
       OS$="The Union doesnt like the home 7 sectors mined!"
       GOSUB 75
       RETURN
     END IF
     GOSUB 70
     OS$="You have"+STR$(IDX2)+" mines. Drop how many? [0] -=>"
     GOSUB 100
     GOSUB 600
     C30=VAL(OS$)
     IF C30<1 OR C30>IDX2 THEN RETURN
     M50=1
     LSET RECFL25$=MKS$(IDX2-C30)
     PUT #1,PLRRECN
     GET #1,SECRECN
     LSET RECFL25$=MKS$(CVS(RECFL25$)+C30)
     PUT #1,SECRECN
     FGCOLOR=6
     GOSUB 70
     BOLDFG1=1
     BLINKFG=1
     OS$="Sector"+STR$(CURSECT)+" is now mined!"
     GOSUB 80
     CALL TUNE(4!)
     RETURN
24605 PNM$=" cruise missile "
     C40=0
     IDX2=C50
     GOTO 24610
24607 PNM$=" plasma bolt "
     C40=2
     IDX2=C60
24610 GOSUB 70
     GOSUB RDP
     GOSUB CHKTRNS
     IF NTR THEN 21000
     IF C40=0 AND C50<1 OR C40=2 AND C60<1 THEN
       OS$="You dont have any!"
       GOSUB 75
       GOTO 21000
     END IF
     OS$="You have"+STR$(IDX2)+". Send your"+PNM$+"to what sector? [ 1 to"+STR$(SECENDR-PLRENDR)+" ] ?"
     GOSUB 100
     GOSUB 600
     IF OS$="" THEN 21000
     VAL2=VAL(OS$)
     IF VAL2<1 OR SECENDR-PLRENDR<VAL2 THEN
       OS$="Invalid Sector number!"
       GOSUB 75
       GOTO 24610
     END IF
     OS$="Send how many? [0] ?"
     GOSUB 100
     GOSUB 600
     PRIDX=INT(VAL(OS$))
     IF PRIDX<1 THEN 21000
     IF C40=0 AND PRIDX>C50 OR C40=2 AND PRIDX>C60 THEN
       OS$="You dont have that many!"
       GOSUB 80
       GOTO 21000
     END IF
     GOSUB 70
     GOSUB TRN
     IF C40=0 THEN LSET RECFL16$=MKS$(C50-PRIDX)
     IF C40=2 THEN LSET RECFL20$=MKS$(C60-PRIDX)
     PUT #1,PLRRECN
     SHRSV09=0
     IF C40=2 THEN CALL PLASMABOLT(CURSECT,VAL2,PRIDX,0!) ELSE CALL MISSILES(CURSECT,VAL2,PRIDX)
     IF MAXHLDS THEN CALL SHOOTBACK
     IF SHRSV64 THEN CALL XANNORFIRE
     IF SHRSV09 THEN 15300
     GOTO 21000
24800
     GOSUB RDP
     GET #1,SECRECN
     PTYPE=CVS(RECFL08$)
     IF PTYPE=0 THEN
       OS$="No port here!"
       GOSUB 75
       GOTO 21000
     END IF
     IF PTYPE=1 THEN
       TRDAMT#=1000000
       PTYPE=PTYPE+SECENDR
       GOSUB 33150
       PNM$="Earth"
     ELSE
       GOSUB 33000
       GOSUB 33100
       PNM$=LEFT$(RECFL01$,CVS(RECFL13$))
       TRDAMT#=INT((PLNPROD(1)+PLNPROD(2)+PLNPROD(3))/10)+1
     END IF
     IF POWNER=PLRRECN THEN
       OS$="You already OWN this port "+ALSFSTN$+"!"
       GOSUB 75
       GOTO 21000
     END IF
     OS$="This port is for sale for"+STR$(TRDAMT#)+" credits. You have"+STR$(CREDAMT#)+" credits."
     GOSUB 85
     IF TRDAMT#>CREDAMT# THEN
       OS$="Come back when you can afford it!"
       GOSUB 75
       GOTO 21000
     END IF
     IF POWNER THEN
       GOSUB POWN
       GOSUB 70
       BOLDFG1=1
       OS$="You may buy it from "+NEWP$+" if you wish."
       GOSUB 80
       GOSUB 70
     END IF
     PRM$="Do you wish to buy it? [y/N]"
     GOSUB YNP
     IF OS$="Y" THEN
       GOSUB 70
       OS$="Sold!"
       BOLDFG1=1
       BLINKFG=1
       GOSUB 80
       GET #1,PTYPE
       IF POWNER THEN
         CMIDX=CVS(RECFL14$)
         GOSUB 70
         BOLDFG1=1
         OS$="Credits transferred to "+NEWP$+"'s account!"
         GOSUB 80
         GET #1,POWNER
         LSET RECFL12$=MKS$(CDBL(CMIDX)+CVS(RECFL12$)+TRDAMT#)
         LSET RECFL22$=MKS$(CVS(RECFL22$)-1)
         PUT #1,POWNER
         CMSTR$=PLRNAME$+" bought your port "+CHR$(34)+PNM$+CHR$(34)+" in"+STR$(CURSECT)+" for"+STR$(TRDAMT#)+" credits"
         CALL SENDRADIO(POWNER,-2!,CMSTR$)
         GET #1,PTYPE
       END IF
       IF PTYPE-SECENDR>1 THEN GOSUB RENAMEPORTP
       GET #1,PTYPE
       LSET RECFL16$=MKS$(PLRRECN)
       LSET RECFL14$=MKS$(0)
       PUT #1,PTYPE
       GOSUB RDP
       LSET RECFL12$=MKS$(CREDAMT#-TRDAMT#)
       LSET RECFL22$=MKS$(CVS(RECFL22$)+1)
       PUT #1,PLRRECN
       OS$="Congratulations "+ALSFSTN$+"! When others trade at your port their CREDITS"
       GOSUB 85
       OS$="will go into the port treasury for you to take out later!"
       GOSUB 80
     ELSE
       OS$="What a shame.. it's a nice port!"
       GOSUB 75
     END IF
     GOTO 21000
24900
     CALL COLLECT(1!)
     GOTO 21000
24950
     GOSUB RDP
     OS$="It has been written that one day a Trader Baron will rise up"
     GOSUB 85
     OS$="and wipe the universe clean of the evil that infests it."
     GOSUB 80
     GOSUB 70
     PRM$="Are you that Trader "+PLRNAME$+" [y/N]"
     GOSUB YNP
     IF TURNSPD>300 THEN
       OS$="*FUNCTION DISABLED*"
       GOSUB 75
       OS$="N"
     END IF
     IF OS$="Y" THEN
       IF PORTTRADECT<TURNSPD THEN
         OS$="You are not up to the challenge. You must own"+STR$(TURNSPD)+" ports before you are powerful"
         GOSUB 85
         OS$="enough to initiate Genesis. You are"+STR$(TURNSPD-PORTTRADECT)+" short of fulfilling the prophesy."
         GOSUB 80
         GOTO 22000
       ELSE
         GOSUB 70
         BOLDFG1=1
         OS$="...and so it was written, that one day a trader baron would emerge who"
         GOSUB 80
         BOLDFG1=1
         OS$="would wipe away the all of the evil in the universe....."
         GOSUB 80
         CLOSE #5
         OPEN "RMTINIT.TMP" FOR OUTPUT AS #5
         PRINT #5,COMMAND$
         CLOSE
         RUN "Rmt-init.exe"
       END IF
     ELSE
       OS$="Alas, today is not the day that the prophesy will be fullfilled."
       GOSUB 85
       GOTO 22000
     END IF
24975
     GOSUB RDP
     GET #1,SECRECN
     PTYPE=CVS(RECFL08$)
     IF PTYPE=0 THEN
       OS$="No port here!"
       GOSUB 75
       GOTO 21000
     END IF
     PTYPE=PTYPE+SECENDR
     GET #1,PTYPE
     IF CVS(RECFL16$)<>PLRRECN THEN
       OS$="This isn't your port!"
       GOSUB 75
       GOTO 21000
     END IF
     IF PTYPE-SECENDR=1 THEN
       OS$="Can't rename Earth!"
       GOSUB 75
       GOTO 21000
     END IF
     PNM$=LEFT$(RECFL01$,CVS(RECFL13$))
     GOSUB RENAMEPORTP
     GOTO 21000
25000 OS$="<Attack>"
     GOSUB 80
     GOSUB RDP
     IF FT2#<1 THEN
       OS$="You don't have any fighters."
       GOSUB 75
       GOTO 22000
     END IF
     NTR=0
     FOR PLRLOOP=2 TO PLRENDR
       IF PLRDATA(PLRLOOP,0)<>CURSECT OR PLRLOOP=PLRRECN OR PLRDATA(PLRLOOP,1)>0 THEN 25010
       CURPORT=PLRLOOP
       GET #1,CURPORT
       NEWP$=LEFT$(RECFL01$,CVS(RECFL13$))
       IF CVS(RECFL14$)>0 AND CVS(RECFL14$)=M60 THEN
         OS$="NOT attacking team member "+NEWP$+"!"
         GOSUB 80
         NTR=1
         GOTO 25010
       END IF
       NTR=1
       PRM$="Attack "+NEWP$+" (Y/N)[Y]? "
       GOSUB YNP
       IF OS$="Y" OR OS$="" THEN GOTO 25080
25010 NEXT PLRLOOP
     IF NTR THEN
       OS$="There are no other ships in this sector."
       GOSUB 80
     ELSE
       OS$="There's no one here!"
       GOSUB 75
     END IF
     GOTO 20000
25080 OS$="You have"+STR$(FT2#)+". Use how many fighters? [0] "
     GOSUB 100
     GOSUB 600
     SHIPFTRS#=VAL(OS$)
     IF SHIPFTRS#<1 OR CURPORT<1 THEN 22000
     GET #1,CURPORT
     SFT#=CVS(RECFL07$)
     GOSUB RDP
     CR2#=0
     SH2#=0
     IF SHIPFTRS#>FT2# THEN
       OS$="You only have"+STR$(FT2#)+"!"
       GOSUB 75
       GOTO 22000
     END IF
     FT2#=FT2#-SHIPFTRS#
     LSET RECFL07$=MKS$(FT2#)
     PUT #1,PLRRECN
     CALL TUNE(2!)
     WHILE CR2#<SHIPFTRS# AND SH2#<SFT#
       IF SHIPFTRS#-CR2#<SFT#-SH2# THEN M80=INT((SHIPFTRS#-CR2#)/20) ELSE M80=INT((SFT#-SH2#)/20)
       IF M80<1 THEN M80=1
       IF WARPS/10+RND<.45 THEN CR2#=M80+CR2# ELSE SH2#=M80+SH2#
     WEND
     IF SH2#>0 THEN CALL LOSTFTRS(SH2#,CURPORT,PLRRECN)
     GOSUB RDP
     SHIPFTRS#=SHIPFTRS#-CR2#
     SFT#=SFT#-SH2#
     LSET RECFL07$=MKS$(FT2#+SHIPFTRS#)
     PUT #1,PLRRECN
     GET #1,CURPORT
     LSET RECFL07$=MKS$(SFT#)
     DESTSECT=CVS(RECFL05$)
     PUT #1,CURPORT
     OS$="You lost"+STR$(CR2#)+" fighter(s),"+STR$(FT2#)+" remain."
     GOSUB 85
     OS$="You destroyed"+STR$(SH2#)+" enemy fighters,"+STR$(SFT#)+" remain."
     GOSUB 80
     IF SFT#>0 OR SHIPFTRS#<1 THEN 22000
     OS$="Fighters eliminated! Attacking the ship!"
     GOSUB 85
     IF DESTSECT>0 THEN CALL SHOWDAMAGE(SHIPFTRS#,DESTSECT)
     GET #1,CURPORT
     LSET RECFL05$=MKS$(DESTSECT)
     PUT #1,CURPORT
     GET #1,PLRRECN
     LSET RECFL07$=MKS$(FT2#+SHIPFTRS#)
     PUT #1,PLRRECN
     IF DESTSECT>0 THEN 22000
     CALL TUNE(3!)
     GET #1,CURPORT
     IDX2=CVS(RECFL25$)
     OS$=LEFT$(RECFL01$,CVS(RECFL13$))
     CALL TAKEPORTS(CURPORT,PLRRECN)
     CALL SALVAGE(CURPORT,PLRRECN)
     IF IDX2>0 THEN
       GET #1,SECRECN
       LSET RECFL25$=MKS$(CVS(RECFL25$)+IDX2)
       PUT #1,SECRECN
       OS$="  -  "+OS$+" had sector mines! They EXPLODED!"
       GOSUB 75
       CALL ADDNEWS(OS$)
       CALL MINEFIELD
       IF SHRSV09 THEN 15300
     END IF
     GOTO 22000
28000
     PRM$="Do you want instructions (Y/N) [N]? "
     GOSUB YNP
     IF OS$<>"Y" THEN RETURN
     LN1$="ytinstr.doc"
     GOSUB SHF
     RETURN
29000
     OS$="Moving planets costs 10 turns per sector."
     GOSUB 85
     NTR=0
     CALL SENSORS(WARPTBL(),NTR,CHB$)
     OS$="Move planet to what sector? "
     GOSUB 100
     GOSUB 600
     VAL2=INT(VAL(OS$))
     IF VAL2=CURSECT THEN
       OS$="Hey, look out the window dummy!"
       GOSUB 75
       GOTO 32360
     END IF
     IF VAL2<1 OR SECENDR-PLRENDR<VAL2 THEN
       OS$="Valid sector numbers are from 1 to"+STR$(SECENDR-PLRENDR)+"!"
       GOSUB 75
       GOTO 32360
     END IF
     C30=CURSECT
     VAL2=INT(VAL(OS$))
     GOSUB 70
     OS$="Working. "
     GOSUB 100
     NTR=1
     CALL FINDPATH(C30,VAL2,NTR)
     IF NTR THEN 32360
     OS$="The shortest path from sector"+STR$(C30)+" to sector"+STR$(VAL2)+" is:"
     GOSUB 80
     GOSUB 70
     OS$=STR$(C30)
     ATIDX=C30
     ATRES1=0
     GOSUB 100
29980 ATIDX=PATHQUE%(ATIDX,1)
     LINCNT=0
     IF ATIDX<>0 THEN
       OS$=STR$(ATIDX)
       IF PATHQUE%(ATIDX,1)<>0 THEN OS$=OS$+","
       GOSUB 100
       IF POS(0)>74 THEN GOSUB 70
       ATRES1=ATRES1+10
       GOTO 29980
     END IF
     GOSUB 70
     OS$="Distance is"+STR$(ATRES1/10)+" and will take"+STR$(ATRES1)+" turns."
     GOSUB 85
29982 GOSUB RDP
     IF ATRES1>TURNSLF THEN
       OS$="Not enough turns left to move the planet that far!"
       GOSUB 75
       GOTO 32360
     END IF
     OS$="You have"+STR$(TURNSLF)+" turns left."
     GOSUB 80
29984 PRM$="Move the planet? (Y/[N])"
     GOSUB YNP
     IF OS$="N" OR OS$="" OR OS$<>"Y" THEN 32360
     BOLDFG1=1
     BLINKFG=1
     OS$="Planet thrusters engaged."
     GOSUB 85
     ATIDX=C30
     LINCNT=0
     NTR=0
     ATCNT=0
     OS$="Moving to sector:"
     GOSUB 100
29990 ATIDX=PATHQUE%(ATIDX,1)
     IF ATIDX<>0 THEN
       OS$=STR$(ATIDX)
       GOSUB 100
       IF ATIDX=VAL2 THEN ATCNT=1
       CALL MOVEPLANET(ATIDX,C30,NTR,ATCNT)
       C30=ATIDX
       IF NTR THEN GOTO 20000 ELSE GOTO 29990
     END IF
     GOSUB RDP
     GOTO 20000
29900
     GET #1,PLNRECN
     VAL1=CVS(RECFL11$)
     GOSUB RDP
     FGCOLOR=6
     GOSUB 70
     OS$="Drop how many ground force units on the planet?"+STR$(VAL1+PLNDEF)+" Available ->"
     GOSUB 100
     GOSUB 600
     IF OS$="" THEN 32360
     M20=INT(VAL(OS$))
     VAL2=PLNDEF-M20+VAL1
     IF VAL2<0 OR M20<0 THEN
       OS$="Insuficient forces!"
       GOSUB 75
       GOTO 32360
     END IF
     GET #1,PLNRECN
     LSET RECFL11$=MKS$(M20)
     LSET RECFL10$=MKS$(0)
     IF M20>=1 THEN
       GOSUB 70
       BOLDFG1=1
       BLINKFG=1
       OS$="Ground force strength now at"+STR$(M20)+" units!"
       GOSUB 80
       LSET RECFL10$=MKS$(PLRRECN)
       CALL TUNE(4!)
     END IF
     PUT #1,PLNRECN
     GOSUB RDP
     LSET RECFL23$=MKS$(INT(VAL2))
     PUT #1,PLRRECN
     GOTO 32360
31000 OS$="<Land/Create planet>"
     GOSUB 85
     GOSUB RDP
     GET #1,SECRECN
     M20=CVS(RECFL15$)
     IF M20<>0 THEN
       FGCOLOR=6
       OS$="Landing..."
       GOSUB 85
       PLNRECN=M20+PRTENDR
       CALL GOVERNOR(NTR)
       IF NTR THEN
         GET #1,PLNRECN
         OS$="Sensors report ground forces of"+STR$(INT(CVS(RECFL11$)))+" units. You have"+STR$(PLNDEF)+"."
         GOSUB 85
         IF PLNDEF<1 THEN 20000
         OS$=""
         PRM$="Do you wish to try to force a landing? [y/N] "
         GOSUB YNP
         IF OS$="Y" THEN
           OS$="Use how many ground forces? You have"+STR$(PLNDEF)+". [0] "
           GOSUB 100
           GOSUB 600
           C30=INT(VAL(OS$))
           IF C30<1 OR C30>PLNDEF THEN 20000
           CALL GROUNDWAR(NTR,C30)
           IF NTR THEN 20000
         ELSE
           GOTO 20000
         END IF
       END IF
       GOTO 32310
     END IF
     OS$="There is no planet in this sector."
     GOSUB 85
     PIDX=25000
     OS$="Planets cost 25000 credits."
     GOSUB 80
32200 GOSUB RDP
     OS$="You have"+STR$(CREDAMT#)+" credits."
     GOSUB 80
     IF PIDX>CREDAMT# THEN
       OS$="You're too poor to buy one."
       GOSUB 75
       GOTO 20000
     END IF
     PRM$="Do you wish to buy a planet(Y/N) [N]? "
     GOSUB YNP
     IF OS$<>"Y" THEN 20000
     FOR M20=PRTENDR+2 TO PLNENDR
       GET #1,M20
       IF CVS(RECFL13$)=0 THEN
         PLNRECN=M20
         EXIT FOR
       END IF
       IF M20>=PLNENDR THEN
         OS$="I'm sorry, but all planets are taken."
         GOSUB 75
         OS$="One has to be destroyed before you can buy a planet."
         GOSUB 80
         GOTO 20000
       END IF
32210 NEXT M20
32220 GOSUB RNPL
     IF PNM2$="" THEN 20000
     GET #1,PLNRECN
     LSET RECFL03$=MKS$(1)
     LSET RECFL04$=MKS$(1)
     LSET RECFL05$=MKS$(1)
     LSET RECFL06$=MKS$(10)
     LSET RECFL07$=MKS$(10)
     LSET RECFL08$=MKS$(10)
     LSET RECFL24$=MKS$(0)
     LSET RECFL09$=MKS$(0)
     LSET RECFL10$=MKS$(PLRRECN)
     LSET RECFL11$=MKS$(1)
     LSET RECFL20$=MKS$(0)
     LSET RECFL22$=MKS$(0)
     LSET RECFL25$=MKS$(30)
     PUT #1,PLNRECN
     GET #1,SECRECN
     LSET RECFL15$=MKS$(PLNRECN-PRTENDR)
     PUT #1,SECRECN
     CALL DAYNUMBER(CURDAYN,STARTYR)
     PINDX=INT(TIMER/60)
     GET #1,PLNRECN
     LSET RECFL02$=MKS$(CURDAYN)
     LSET RECFL14$=MKS$(PINDX)
     PUT #1,PLNRECN
     CALL ADDFTRS(-PIDX)
     CALL ADDNEWS("  -  "+PLRNAME$+" made a planet: "+PNM2$)
     OS$="Planet "+CHR$(34)+PNM2$+CHR$(34)+" created with Genesis Device!"
     GOSUB 85
     CALL TUNE(4!)
     OS$="To increase productivity on your new planet, spend credits [$] on it."
     GOSUB 85
     GOTO 20000
32310 GOSUB 32315
     GOTO 32360
32315 GOSUB RDP
     CALL PRODUCE(PLNRECN-PRTENDR)
     GET #1,PLNRECN
     PSTR$=LEFT$(RECFL01$,CVS(RECFL13$))
     GOSUB 70
     OS$="Planet: "+PSTR$
     GOSUB 80
     OS$=" Item           Production     Amount    In Holds"
     GOSUB 85
     OS$="=============  ============   ========  =========="
     GOSUB 80
     FOR PVAL=1 TO 6
       CALL SHOW(MSG$(PVAL))
       CALL RIGHTJUST(STR$(INT(PLNPROD(PVAL))),13!)
       CALL RIGHTJUST(STR$(INT(PLNSTOK#(PVAL))),11!)
       CALL RIGHTJUST(STR$(VL1#(PVAL)),12!)
       GOSUB 70
     NEXT PVAL
     CALL SHOW(MSG$(7))
     CALL RIGHTJUST(STR$(INT(PLNSTOK#(7)*.009999999776482582#)),13!)
     CALL RIGHTJUST(STR$(INT(PLNSTOK#(7))),11!)
     CALL RIGHTJUST(STR$(CREDAMT#),12!)
     GOSUB 70
     CALL SHOW(MSG$(8))
     CALL RIGHTJUST(STR$(INT(PLNBONP(8)+PLNSTOK#(8)*.009999999776482582#)),13!)
     CALL RIGHTJUST(STR$(INT(PLNSTOK#(8))),11!)
     CALL RIGHTJUST(STR$(PLNDEF),12!)
     GOSUB 70
     CALL SHOW(MSG$(9))
     CALL RIGHTJUST(STR$(INT(PLNPROD(9))),13!)
     CALL RIGHTJUST(STR$(INT(PLNSTOK#(9))),11!)
     CALL RIGHTJUST(STR$(C60),12!)
     GOSUB 70
     RETURN
32360 LINCNT=0
     GOSUB RDP
     OS$="You have"+STR$(VL1#(0)-VL1#(1)-VL1#(2)-VL1#(3))+" free cargo holds."
     GOSUB 85
     GOSUB 70
     FGCOLOR=6
     NTR=0
     OS$="Time:"+TIMELFT$+"Planet command (?=help) [A]? "
     GOSUB RDP
     CALL PRODUCE(PLNRECN-PRTENDR)
     GOSUB 100
     GOSUB 500
     IF OS$="" THEN 32540
     IF OS$="I" THEN CALL SHOWINFO:GOTO 32360
     IF OS$="N" THEN GOSUB RNPL:GOTO 32360
     IF OS$="S" THEN
       NTR=1
       CALL SENSORS(WARPTBL(),NTR,CHB$)
       GOTO 32360
     END IF
     IF OS$="Q" THEN GOSUB QUITCFM:GOTO 32360
     IF OS$="D" THEN GOSUB 32315:GOTO 32360
     ON INSTR("F!MPC1234569LTAB$",OS$) GOTO 29900,29000,23000,32850,33640,32450,32450,32450,32450,32450,32450,32450,20000,32620,32540,32750,32760
     IF OS$<>"?" THEN
       OS$="Invalid command."
       GOSUB 75
       GOTO 32360
     END IF
     OS$="<Help>"
     GOSUB 85
     OS$="1 - Take Ore"
     GOSUB 85
     OS$="2 - Take Organics"
     GOSUB 80
     OS$="3 - Take Equipment"
     GOSUB 80
     OS$="4 - Take Fighters"
     GOSUB 80
     OS$="5 - Take Missiles"
     GOSUB 80
     OS$="6 - Take Mines"
     GOSUB 80
     OS$="9 - Take Plasma Bolts"
     GOSUB 80
     OS$="A - Take <A>ll (Default)"
     GOSUB 80
     OS$="B - Planet's <B>ank"
     GOSUB 80
     OS$="D - <D>isplay Planet"
     GOSUB 80
     OS$="F - Take/Leave Ground <F>orces"
     GOSUB 80
     OS$="L - <L>eave Planet"
     GOSUB 80
     OS$="N - Re-<N>ame Planet"
     GOSUB 80
     OS$="T - <T>ransfer Cargo to Planet"
     GOSUB 80
     OS$="! - Use Planet Thrusters"
     GOSUB 80
     OS$="$ - Raise Productivity"
     GOSUB 80
     GOTO 32360
32450 CMIDX=VAL(OS$)
     OS$="<Take "
     IF CMIDX=1 THEN OS$=OS$+"Ore>" ELSE IF CMIDX=2 THEN OS$=OS$+"Organics)" ELSE IF CMIDX=3 THEN OS$=OS$+"Equipment)" ELSE IF CMIDX=4 THEN OS$=OS$+"Fighters)" ELSE IF CMIDX=5 THEN OS$=OS$+"Missiles)" _
        ELSE IF CMIDX=6 THEN OS$=OS$+"Mines)" ELSE OS$=OS$+"Plasma Bolts>"
     GOSUB 85
     IDX2=VL1#(0)-VL1#(1)-VL1#(2)-VL1#(3)
     IF IDX2>INT(PLNSTOK#(CMIDX)) OR CMIDX>3 THEN IDX2=INT(PLNSTOK#(CMIDX))
     GOSUB 70
     OS$="How much ["+STR$(IDX2)+" ]? "
     GOSUB 100
     GOSUB 600
     IF OS$="" THEN C30=IDX2 ELSE C30=INT(VAL(OS$))
     IF C30>INT(PLNSTOK#(CMIDX)) OR C30<0 THEN OS$="They don't have that many.":GOSUB 75:GOTO 32360
     IF IDX2<C30 THEN
       OS$="You can't take that much!"
       GOSUB 75
       GOTO 32360
     END IF
     GOSUB RDP
     IF CMIDX=1 THEN LSET RECFL09$=MKS$(VL1#(CMIDX)+C30)
     IF CMIDX=2 THEN LSET RECFL10$=MKS$(VL1#(CMIDX)+C30)
     IF CMIDX=3 THEN LSET RECFL11$=MKS$(VL1#(CMIDX)+C30)
     IF CMIDX=4 THEN LSET RECFL07$=MKS$(VL1#(CMIDX)+C30)
     IF CMIDX=5 THEN LSET RECFL16$=MKS$(VL1#(CMIDX)+C30)
     IF CMIDX=6 THEN LSET RECFL25$=MKS$(VL1#(CMIDX)+C30)
     IF CMIDX=9 THEN LSET RECFL20$=MKS$(C60+C30)
     PUT #1,PLRRECN
     GET #1,PLNRECN
     IF CMIDX=1 THEN LSET RECFL06$=MKS$(PLNSTOK#(CMIDX)-C30)
     IF CMIDX=2 THEN LSET RECFL07$=MKS$(PLNSTOK#(CMIDX)-C30)
     IF CMIDX=3 THEN LSET RECFL08$=MKS$(PLNSTOK#(CMIDX)-C30)
     IF CMIDX=4 THEN LSET RECFL25$=MKS$(PLNSTOK#(CMIDX)-C30)
     IF CMIDX=5 THEN LSET RECFL09$=MKS$(PLNSTOK#(CMIDX)-C30)
     IF CMIDX=6 THEN LSET RECFL24$=MKS$(PLNSTOK#(CMIDX)-C30)
     IF CMIDX=9 THEN LSET RECFL20$=MKS$(PLNSTOK#(CMIDX)-C30)
     PUT #1,PLNRECN
     PLNSTOK#(CMIDX)=PLNSTOK#(CMIDX)-C30
     GOSUB RDP
     GOTO 32360
32540 OS$="<Take all>"
     GOSUB 85
     GOSUB RDP
     PAMT#=INT(PLNSTOK#(4))
     PNUM=INT(PLNSTOK#(5))
     PLVL=INT(PLNSTOK#(6))
     PMAX=INT(PLNSTOK#(9))
     LSET RECFL07$=MKS$(FT2#+PAMT#)
     LSET RECFL16$=MKS$(C50+PNUM)
     LSET RECFL25$=MKS$(PADD+PLVL)
     LSET RECFL20$=MKS$(C60+PMAX)
     PUT #1,PLRRECN
     OS$="Taking:"
     GOSUB 85
     OS$=MSG$(4)+STR$(PAMT#)
     GOSUB 85
     OS$=MSG$(5)+STR$(PNUM)
     GOSUB 80
     OS$=MSG$(6)+STR$(PLVL)
     GOSUB 80
     OS$=MSG$(9)+STR$(PMAX)
     GOSUB 80
     GET #1,PLNRECN
     LSET RECFL25$=MKS$(PLNSTOK#(4)-PAMT#)
     LSET RECFL09$=MKS$(PLNSTOK#(5)-PNUM)
     LSET RECFL24$=MKS$(PLNSTOK#(6)-PLVL)
     LSET RECFL20$=MKS$(PLNSTOK#(9)-PMAX)
     PUT #1,PLNRECN
     NTR=0
     FOR CMIDX=3 TO 1 STEP -1
       GOSUB RDP
       PSUB=VL1#(0)-VL1#(1)-VL1#(2)-VL1#(3)
       C30=INT(PLNSTOK#(CMIDX))
       IF PSUB<C30 THEN C30=PSUB
       IF CMIDX=3 THEN LSET RECFL11$=MKS$(VL1#(CMIDX)+C30)
       IF CMIDX=2 THEN LSET RECFL10$=MKS$(VL1#(CMIDX)+C30)
       IF CMIDX=1 THEN LSET RECFL09$=MKS$(VL1#(CMIDX)+C30)
       PUT #1,PLRRECN
       GET #1,PLNRECN
       IF CMIDX=3 THEN LSET RECFL08$=MKS$(PLNSTOK#(CMIDX)-C30)
       IF CMIDX=2 THEN LSET RECFL07$=MKS$(PLNSTOK#(CMIDX)-C30)
       IF CMIDX=1 THEN LSET RECFL06$=MKS$(PLNSTOK#(CMIDX)-C30)
       PUT #1,PLNRECN
       OS$=MSG$(CMIDX)+STR$(C30)
       GOSUB 80
     NEXT CMIDX
     GOTO 32360
32620 OS$="<Transfer items to planet>"
     GOSUB 85
     OS$="Transfer which item?"
     GOSUB 85
     OS$="[B] Plasma Bolts"
     GOSUB 85
     OS$="[C] Cargo"
     GOSUB 80
     OS$="[F] Fighters"
     GOSUB 80
     OS$="[S] Missiles"
     GOSUB 80
     OS$="[M] Mines"
     GOSUB 80
     GOSUB 70
     OS$="-=>"
     GOSUB 100
     GOSUB 500
     IF OS$="" OR INSTR("CSFMB",OS$)=0 THEN 32360
     NTR=0
     IF OS$="C" THEN
       GOSUB RDP
       CALL PRODUCE(PLNRECN-PRTENDR)
       IF VL1#(1)=0 AND VL1#(2)=0 AND VL1#(3)=0 THEN
         OS$="You don't have any cargo!"
         GOSUB 75
         GOTO 32360
       END IF
       GOSUB 70
       FOR IDX2=1 TO 3
         IF PLNPROD(IDX2)*10<VL1#(IDX2)+PLNSTOK#(IDX2) THEN
           C30=INT(VL1#(IDX2)+PLNSTOK#(IDX2))/10+1
           PLNPROD(IDX2)=C30
         END IF
         PLNSTOK#(IDX2)=PLNSTOK#(IDX2)+VL1#(IDX2)
         VL1#(IDX2)=0
       NEXT IDX2
       GET #1,PLRRECN
       LSET RECFL11$=MKS$(0)
       LSET RECFL10$=MKS$(0)
       LSET RECFL09$=MKS$(0)
       PUT #1,PLRRECN
       GET #1,PLNRECN
       LSET RECFL03$=MKS$(PLNPROD(1)-PLNBONP(1))
       LSET RECFL04$=MKS$(PLNPROD(2)-PLNBONP(2))
       LSET RECFL05$=MKS$(PLNPROD(3)-PLNBONP(3))
       LSET RECFL06$=MKS$(PLNSTOK#(1))
       LSET RECFL07$=MKS$(PLNSTOK#(2))
       LSET RECFL08$=MKS$(PLNSTOK#(3))
       PUT #1,PLNRECN
       OS$="Cargo transferred!!"
       GOSUB 80
     END IF
     IF OS$="B" THEN
       GET #1,PLRRECN
       LSET RECFL20$=MKS$(0)
       PUT #1,PLRRECN
       GET #1,PLNRECN
       LSET RECFL20$=MKS$(PLNSTOK#(9)+C60)
       PUT #1,PLNRECN
       GOSUB 70
       OS$="Plasma Bolts Transferred!"
       BLINKFG=1
       GOSUB 80
     END IF
     IF OS$="S" THEN
       GET #1,PLRRECN
       LSET RECFL16$=MKS$(0)
       PUT #1,PLRRECN
       GET #1,PLNRECN
       LSET RECFL09$=MKS$(PLNSTOK#(5)+C50)
       PUT #1,PLNRECN
       GOSUB 70
       OS$="Missiles Transferred!"
       BLINKFG=1
       GOSUB 80
     END IF
     IF OS$="F" THEN
       GOSUB 70
       OS$="You have"+STR$(FT2#)+" fighters. Transfer how many -=>"
       GOSUB 100
       GOSUB 600
       IF OS$="" THEN 32360
       C30=VAL(OS$)
       IF C30<0 OR C30>FT2# THEN 32360
       GET #1,PLRRECN
       LSET RECFL07$=MKS$(FT2#-C30)
       PUT #1,PLRRECN
       GET #1,PLNRECN
       LSET RECFL25$=MKS$(PLNSTOK#(4)+C30)
       PUT #1,PLNRECN
       GOSUB 70
       OS$="Fighters Transferred!"
       BLINKFG=1
       GOSUB 80
     END IF
     IF OS$="M" THEN
       GET #1,PLRRECN
       LSET RECFL25$=MKS$(0)
       PUT #1,PLRRECN
       GET #1,PLNRECN
       LSET RECFL24$=MKS$(PLNSTOK#(6)+PADD)
       PUT #1,PLNRECN
       GOSUB 70
       OS$="Mines Transferred!"
       BLINKFG=1
       GOSUB 80
     END IF
     GOSUB RDP
     CALL PRODUCE(PLNRECN-PRTENDR)
     IF NTR=1 THEN CALL TUNE(1!) ELSE CALL TUNE(4!)
     GOTO 32360
32750
     GET #1,PLNRECN
     PTOT#=CVS(RECFL22$)
     FGCOLOR=6
     OS$="Welcome to the intergalactic bank of "+PSTR$+"!"
     GOSUB 85
     GOSUB 70
     OS$="How many credits do you want in the account?"+STR$(PTOT#+CREDAMT#)+" Available ->"
     GOSUB 100
     GOSUB 600
     IF OS$="" THEN 32360
     CR2#=INT(VAL(OS$))
     IF CR2#<0 THEN
       OS$="We are a SAVINGS not a LOAN institution!"
       GOSUB 75
       GOTO 32360
     END IF
     PMOD#=CREDAMT#-CR2#+PTOT#
     IF PMOD#<0 THEN
       OS$="You don't have that many Credits!"
       GOSUB 75
       GOTO 32360
     END IF
     GET #1,PLNRECN
     LSET RECFL22$=MKS$(CR2#)
     PUT #1,PLNRECN
     CREDAMT#=PMOD#
     OS$=""
     IF CR2#>0 THEN OS$="You have"+STR$(CR2#)+" credits on deposit at 1% interest. "
     OS$=OS$+"Have a nice day!"
     GOSUB 85
     CALL TUNE(4!)
     PDAY=PTOT#-CR2#
     CALL ADDFTRS(PDAY)
     GOTO 32360
32760
     GOSUB RDP
     CALL PRODUCE(PLNRECN-PRTENDR)
     NTR=0
     OS$="Productivity is increased by 1 Unit of EQU, ORG  & ORE for each 250 credits."
     GOSUB 85
     OS$="You have"+STR$(CREDAMT#)+" Credits."
     GOSUB 85
     GOSUB 70
     OS$="Spend how much to raise productivity? -+> "
     GOSUB 100
     GOSUB 600
     PCRE#=INT(VAL(OS$))
     IF PCRE#<1 THEN
       GOTO 32360
     ELSEIF PCRE#>CREDAMT# THEN
       OS$="You dont have that many credits!"
       GOSUB 75
       GOTO 32360
     END IF
     PCRE#=PCRE#/250
     OS$="Productivity increased by"+STR$(PCRE#)+" units of ORE, ORG & EQU!"
     GOSUB 85
     CMIDX=PLNPROD(1)+PLNPROD(2)+PLNPROD(3)
     FOR IDX2=1 TO 3
       PLNPROD(IDX2)=PLNPROD(IDX2)+PCRE#
     NEXT IDX2
     IDX2=INT(PLNPROD(1)+PLNPROD(2)+PLNPROD(3))-INT(CMIDX)
     IF IDX2 THEN
       OS$="Also increased: Fighters:"+STR$(IDX2)
       NTR=1
       GOSUB 100
     END IF
     IDX2=INT((PLNPROD(1)+PLNPROD(2)+PLNPROD(3))/2500)-INT(CMIDX/2500)
     IF IDX2 THEN
       OS$=", Missiles:"+STR$(IDX2)
       GOSUB 100
     END IF
     IDX2=INT((PLNPROD(1)+PLNPROD(2)+PLNPROD(3))/25000)-INT(CMIDX/25000)
     IF IDX2 THEN
       OS$=", Mines:"+STR$(IDX2)
       GOSUB 100
     END IF
     IDX2=INT((PLNPROD(1)+PLNPROD(2)+PLNPROD(3))*.000004)-INT(CMIDX*.000004)
     IF IDX2 THEN
       OS$=", Plasma Bolts:"+STR$(IDX2)
       GOSUB 100
     END IF
     IF NTR THEN GOSUB 70
     PDAY=PCRE#*250
     CALL ADDFTRS(-PDAY)
     GET #1,PLNRECN
     LSET RECFL03$=MKS$(PLNPROD(1)-PLNBONP(1))
     LSET RECFL04$=MKS$(PLNPROD(2)-PLNBONP(2))
     LSET RECFL05$=MKS$(PLNPROD(3)-PLNBONP(3))
     LSET RECFL06$=MKS$(PLNSTOK#(1))
     LSET RECFL07$=MKS$(PLNSTOK#(2))
     LSET RECFL08$=MKS$(PLNSTOK#(3))
     PUT #1,PLNRECN
     GOSUB RDP
     GOTO 32360
' -- Rename owned planet
RNPL:
     PNM2$=""
     IF PLNRECN-PRTENDR=1 OR PLNRECN=PLNENDR OR PLNENDR-1=PLNRECN THEN
       OS$="You can't re-name this planet!"
       GOSUB 75
       RETURN
     END IF
     GOSUB 70
     OS$="What do you want to name this planet? -=>"
     GOSUB 100
     GOSUB 400
     CALL CAPIT(OS$)
     IF OS$="" THEN RETURN
     IF OS$="The Wanderer" OR OS$="Xannoron" OR OS$="Mercenary Base" THEN
       OS$="I Don't think so!"
       GOSUB 75
       RETURN
     END IF
     OS$=LEFT$(OS$,41)
     GOSUB 70
     PNM2$=OS$
     PRM$=CHR$(34)+PNM2$+CHR$(34)+" Is this OK? (Y/n) [Y] ?"
     GOSUB YNP
     IF OS$="N" THEN GOTO RNPL
     GET #1,PLNRECN
     LSET RECFL01$=PNM2$
     LSET RECFL13$=MKS$(LEN(PNM2$))
     PUT #1,PLNRECN
     RETURN
32800
     FGCOLOR=6
     GOSUB 70
     CALL TEAMINFO
     LINCNT=0
     GOSUB RDP
     OS$="1) Exit Team menu"
     GOSUB 85
     GET #1,PLRRECN
     IF M60=0 THEN
       OS$="2) Create a Team"
       GOSUB 80
       OS$="3) Join a Team"
       GOSUB 80
     END IF
     IF M60 THEN
       OS$="4) Quit a Team"
       GOSUB 80
       OS$="5) Search for Team Members & Resources"
       GOSUB 80
       OS$="6) Transfer Fighters to Defense Force"
       GOSUB 80
       IF SHRSV54 THEN
         OS$="7) Banish a Team Member"
         GOSUB 80
         OS$="8) Change Team Password"
         GOSUB 80
         OS$="9) Change Team Name"
         GOSUB 80
       END IF
     END IF
     NTR=0
     FGCOLOR=6
     GOSUB 70
     OS$="Time:"+TIMELFT$+"Team Command? "
     GOSUB 100
     GOSUB 400
     C30=VAL(OS$)
     IF C30>3 AND M60=0 OR C30>6 AND NOT SHRSV54 OR C30>1 AND C30<4 AND M60 OR C30<1 OR C30>10 THEN
       OS$="Invalid Choice!"
       GOSUB 75
       GOTO 32800
     END IF
     IF OS$="1" THEN 20000
     IF OS$="2" THEN
       OS$="Entering a New Team..."
       GOSUB 75
       FOR TEAMMEMBREAD=1 TO 50
         CALL GETTEAM(TEAMMEMBREAD)
         IF SHRSV08 THEN
           M60=TEAMMEMBREAD
           EXIT FOR
         END IF
       NEXT TEAMMEMBREAD
       GOSUB PICKTEAMNAME
       GET #1,PLRRECN
       LSET RECFL14$=MKS$(M60)
       PUT #1,PLRRECN
       GET #1,PLRENDR+M60
       LSET RECFL11$=MKS$(PLRRECN)
       LSET RECFL21$=MKS$(PLRRECN)
       LSET RECFL22$=MKS$(0)
       LSET RECFL23$=MKS$(0)
       LSET RECFL24$=MKS$(0)
       PUT #1,PLRENDR+M60
       GOSUB PICKTEAMPASS
       FGCOLOR=3
       CALL ADDNEWS(PLRNAME$+" Created Team"+STR$(M60)+" -=- "+TNAM$)
       OS$="Team number ["+STR$(M60)+" ] ["+TNAM$+"] CREATED!"
       GOSUB 75
       GOTO 32800
     END IF
32820 IF OS$="3" THEN
       GOSUB 70
       FOR TEAMMEMBREAD=1 TO 50
         CALL GETTEAM(TEAMMEMBREAD)
         IF NOT SHRSV08 THEN
           OS$=STR$(TEAMMEMBREAD)+"] "+SHRST59$
           GOSUB 80
         END IF
       NEXT TEAMMEMBREAD
       GOSUB 70
       OS$="Which team do you wish to join (0=quit)? "
       GOSUB 100
       GOSUB 600
       PDAY=INT(VAL(OS$))
       IF PDAY<1 THEN 32800
       CALL GETTEAM(PDAY)
       IF SHRSV08 THEN
         OS$="That team is dead!"
         GOSUB 75
         GOTO 32800
       END IF
       IF TEAMMBR(1)>0 AND TEAMMBR(2)>0 AND TEAMMBR(3)>0 AND TEAMMBR(4)>0 THEN
         OS$="The Team you picked is full!!"
         GOSUB 75
         GOTO 32800
       END IF
       GET #1,PLRENDR+PDAY
       OS$="Team #"+STR$(PDAY)+": "+SHRST59$
       GOSUB 80
       OS$="Please enter Password to Join Team? "
       GOSUB 100
       GOSUB 500
       IF OS$<>SHRST60$ THEN
         CALL TEAMLOG(OS$,0!,PDAY)
         OS$="Invalid Password entered!"
         GOSUB 75
         GOTO 32800
       END IF
       GET #1,PLRRECN
       LSET RECFL14$=MKS$(PDAY)
       PUT #1,PLRRECN
       FOR TEAMMEMBREAD=1 TO 4
         IF TEAMMBR(TEAMMEMBREAD)=0 THEN
           TEAMMBR(TEAMMEMBREAD)=PLRRECN
           EXIT FOR
         END IF
       NEXT TEAMMEMBREAD
       GET #1,PLRENDR+PDAY
       LSET RECFL21$=MKS$(TEAMMBR(1))
       LSET RECFL22$=MKS$(TEAMMBR(2))
       LSET RECFL23$=MKS$(TEAMMBR(3))
       LSET RECFL24$=MKS$(TEAMMBR(4))
       PUT #1,PLRENDR+PDAY
       M60=PDAY
       CALL ADDNEWS(PLRNAME$+" Joined Team"+STR$(PDAY))
       OS$="Your Team info has been recorded!  Have fun!"
       GOSUB 75
       CALL TEAMLOG(OS$,1!,PDAY)
       GOTO 32800
      END IF
     IF OS$="4" THEN
       PRM$="Are you sure you wish to quit your team? [N] "
       GOSUB YNP
       IF OS$="Y" THEN
         GET #1,PLRRECN
         T10=CVS(RECFL14$)
         LSET RECFL14$=MKS$(0)
         PUT #1,PLRRECN
         GET #1,PLRENDR+T10
         CALL GETTEAM(T10)
         IF TEAMMBR(1)=PLRRECN THEN LSET RECFL21$=MKS$(0)
         IF TEAMMBR(2)=PLRRECN THEN LSET RECFL22$=MKS$(0)
         IF TEAMMBR(3)=PLRRECN THEN LSET RECFL23$=MKS$(0)
         IF TEAMMBR(4)=PLRRECN THEN LSET RECFL24$=MKS$(0)
         PUT #1,PLRENDR+T10
         CALL GETTEAM(T10)
         IF SHRSV08 THEN
           GET #1,PLRENDR+T10
           LSET RECFL11$=MKS$(0)
           LSET RECFL20$=""
           LSET RECFL21$=MKS$(0)
           LSET RECFL22$=MKS$(0)
           LSET RECFL23$=MKS$(0)
           LSET RECFL24$=MKS$(0)
           PUT #1,PLRENDR+T10
         END IF
         FGCOLOR=6
         OS$="You have been removed from Team play"
         GOSUB 85
         CALL TEAMLOG(OS$,2!,T10)
         M60=0
       END IF
       GOTO 32800
     END IF
     IF OS$="5" THEN
       OS$="Locating Team Members, Planets & Defenses."
       GOSUB 85
       T20=0
       FOR TIDX=2 TO PLRENDR
         GET #1,TIDX
         IF CVS(RECFL14$)=M60 AND TIDX<>PLRRECN THEN
           OS$="Name                                     Sector"
           GOSUB 85
           OS$="====================                     ======"
           GOSUB 80
           OS$=RECFL01$+STR$(CVS(RECFL06$))
           GOSUB 80
           T20=1
           NTR=1
           FOR TEAMMEMBREAD=1 TO SECENDR-PLRENDR
             GET #1,TEAMMEMBREAD+PLRENDR
             IF CVS(RECFL12$)>0 AND CVS(RECFL13$)=TIDX THEN
               IF NTR THEN CALL SHOW("Defending;")
               NTR=0
               CALL SHOW(STR$(TEAMMEMBREAD))
             END IF
           NEXT TEAMMEMBREAD
           IF NTR=0 THEN GOSUB 70
           NTR=1
           FOR TEAMMEMBREAD=1 TO SECENDR-PLRENDR
             GET #1,TEAMMEMBREAD+PLRENDR
             IF CVS(RECFL15$)>0 THEN
               GET #1,CVS(RECFL15$)+PRTENDR
               IF CVS(RECFL10$)=TIDX THEN
                 IF NTR THEN CALL SHOW("Planets;")
                 NTR=0
                 CALL SHOW(STR$(TEAMMEMBREAD))
               END IF
             END IF
           NEXT TEAMMEMBREAD
           IF NTR=0 THEN GOSUB 70
         END IF
       NEXT TIDX
       IF T20=0 THEN
         OS$="None Found"
         GOSUB 80
       END IF
       GOTO 32800
     END IF
     IF OS$="6" THEN
       GOSUB RDP
       GET #1,SECRECN
       SFT#=CVS(RECFL12$)
       IF SFT#=0 THEN
         OS$="There IS no defense force here!"
         GOSUB 75
         GOTO 32800
       END IF
' -- Manage sector defense fighters
FTRS:
       OS$="You have"+STR$(FT2#)+" fighters."
       GOSUB 85
       OS$="There are"+STR$(SFT#)+" fighters here."
       GOSUB 85
       OS$="How many fighters do you wish to transfer? "
       GOSUB 100
       GOSUB 600
       T30=VAL(OS$)
       IF T30<1 THEN 32800
       IF T30>FT2# THEN
         OS$="You only have"+STR$(FT2#)+"!"
         GOSUB 75
         GOTO FTRS
       END IF
       GET #1,SECRECN
       LSET RECFL12$=MKS$(T30+SFT#)
       PUT #1,SECRECN
       GOSUB RDP
       LSET RECFL07$=MKS$(FT2#-T30)
       PUT #1,PLRRECN
       OS$="Fighters transferred!"
       GOSUB 75
       GOTO 32800
     END IF
     IF OS$="7" THEN
       GOSUB RDP
       CALL GETTEAM(M60)
       FOR TEAMMEMBREAD=1 TO 4
         IF TEAMMBR(TEAMMEMBREAD)>0 AND TEAMMBR(TEAMMEMBREAD)<>PLRRECN THEN
           GET #1,TEAMMBR(TEAMMEMBREAD)
           PRM$="Banish "+LEFT$(RECFL01$,CVS(RECFL13$))+" (Y/[N])? "
           GOSUB YNP
           IF OS$="Y" THEN GOTO CLRTMMBR
         END IF
       NEXT TEAMMEMBREAD
       OS$="End of List"
       GOSUB 80
       GOTO 32800
CLRTMMBR:
       GET #1,TEAMMBR(TEAMMEMBREAD)
       LSET RECFL14$=MKS$(0)
       PUT #1,TEAMMBR(TEAMMEMBREAD)
       TEAMMBR(TEAMMEMBREAD)=0
       GET #1,PLRENDR+M60
       LSET RECFL21$=MKS$(TEAMMBR(1))
       LSET RECFL22$=MKS$(TEAMMBR(2))
       LSET RECFL23$=MKS$(TEAMMBR(3))
       LSET RECFL24$=MKS$(TEAMMBR(4))
       PUT #1,PLRENDR+M60
       OS$="Done. Now change your Team Password!"
       GOSUB 75
     END IF
     IF OS$="8" THEN GOSUB PICKTEAMPASS
     IF OS$="9" THEN GOSUB PICKTEAMNAME
     GOTO 32800
SCANTMSC:
     TMFILTER$=""
     FOR PLRLOOP=2 TO PLRENDR
       IF PLRDATA(PLRLOOP,0)=CURSECT THEN
         CURPORT=PLRLOOP
         GET #1,CURPORT
         IF CVS(RECFL14$)<>M60 OR CURPORT=PLRRECN THEN GOTO NOTMMATE
         TMFILTER$="other "
         PRM$="Transfer to "+LEFT$(RECFL01$,CVS(RECFL13$))+" (Y/[N])? "
         GOSUB YNP
         IF OS$="Y" THEN RETURN
       END IF
NOTMMATE:
     NEXT PLRLOOP
     OS$="No "+TMFILTER$+"team mates in this sector!"
     GOSUB 75
     RETURN 32800
' -- Create new team: prompt for team name
PICKTEAMNAME:
     GOSUB 70
     OS$="Pick a name for your Team (41 chars. max)? "
     GOSUB 100
     GOSUB 400
     IF LEN(OS$)<3 THEN
       OS$="Team names MUST more than 2 letters!"
       GOSUB 75
       RETURN 32800
     END IF
     CALL CAPIT(OS$)
     OS$=LEFT$(OS$,41)
     TNAM$=OS$
     GET #1,PLRENDR+M60
     LSET RECFL01$=OS$
     LSET RECFL10$=MKS$(LEN(OS$))
     PUT #1,PLRENDR+M60
     RETURN
' -- Create new team: prompt for 4-character password
PICKTEAMPASS:
     GOSUB 70
     OS$="Please Pick a Password for your Team. (4 Chars.) :"
     GOSUB 100
     GOSUB 500
     IF LEN(OS$)<>4 THEN
       OS$="Password MUST be 4 characters!"
       GOSUB 75
       GOTO PICKTEAMPASS
     END IF
     SHRST60$=OS$
     OS$="REMEMBER YOUR TEAM PASSWORD SO OTHERS CAN JOIN! -+> "+SHRST60$
     GOSUB 75
     GET #1,PLRENDR+M60
     LSET RECFL20$=SHRST60$
     PUT #1,PLRENDR+M60
     RETURN
32850 OS$="<Port>"
     GOSUB 80
     FGCOLOR=3
32860 GOSUB CHKTRNS
     IF NTR THEN 20000
     GET #1,SECRECN
     TMNUM=CVS(RECFL08$)
     PTYPE=TMNUM+SECENDR
     IF TMNUM=0 THEN
       OS$="No port here!"
       GOSUB 75
       GOTO 20000
     END IF
     GOSUB 70
     OS$="Docking, "
     GOSUB 100
     GOSUB TRN
     GET #1,PTYPE
     IF CURSECT=1 THEN 33200
     GOSUB 33000
     GOSUB 33100
     TMAMT#=0
     FOR M20=1 TO 3
       IF I20(M20)<0 THEN GOSUB 33330
     NEXT M20
     FOR M20=1 TO 3
       IF I20(M20)>0 THEN GOSUB 33330
     NEXT M20
     IF TMAMT#=0 THEN
       FGCOLOR=6
       OS$="We don't want your goods and you can't buy ours "+ALSFSTN$+"!"
       GOSUB 75
     END IF
     GOSUB RDP
     OS$="You have"+STR$(CREDAMT#)+" credits and"+STR$(VL1#(0)-VL1#(1)-VL1#(2)-VL1#(3))+" empty cargo holds."
     GOSUB 85
     GOTO 20000
33000
     GET #1,SECRECN
     PTYPE=CVS(RECFL08$)+SECENDR
     CALL DAYNUMBER(CURDAYN,STARTYR)
     GET #1,PTYPE
     PLNSTOK#(1)=CVS(RECFL04$)
     PLNSTOK#(2)=CVS(RECFL05$)
     PLNSTOK#(3)=CVS(RECFL06$)
     PLNPROD(1)=CVS(RECFL07$)
     PLNPROD(2)=CVS(RECFL08$)
     PLNPROD(3)=CVS(RECFL09$)
     I20(1)=CVS(RECFL10$)
     I20(2)=CVS(RECFL11$)
     I20(3)=CVS(RECFL12$)
     TMCRE#=CVS(RECFL14$)
     POWNER=CVS(RECFL16$)
     M70=CURDAYN
     PINDX=TIMER/60
     CURDAYN=CURDAYN-CVS(RECFL03$)+(PINDX-CVS(RECFL17$))/1440
     IF CURDAYN>10 OR CURDAYN<0 THEN CURDAYN=10
     FOR M20=1 TO 3
       PLNSTOK#(M20)=PLNSTOK#(M20)+PLNPROD(M20)*CURDAYN
       IF PLNSTOK#(M20)/10>PLNPROD(M20) THEN PLNPROD(M20)=PLNSTOK#(M20)/10
       I1(M20)=INT(BASEPRC(M20)*(1-I20(M20)*PLNSTOK#(M20)/(PLNPROD(M20)*1000#))+.5)
       IF I1(M20)<1 THEN I1(M20)=1
     NEXT M20
     LSET RECFL03$=MKS$(M70)
     LSET RECFL04$=MKS$(PLNSTOK#(1))
     LSET RECFL05$=MKS$(PLNSTOK#(2))
     LSET RECFL06$=MKS$(PLNSTOK#(3))
     LSET RECFL07$=MKS$(PLNPROD(1))
     LSET RECFL08$=MKS$(PLNPROD(2))
     LSET RECFL09$=MKS$(PLNPROD(3))
     LSET RECFL17$=MKS$(PINDX)
     PUT #1,PTYPE
     RETURN
33100 LINCNT=0
     GOSUB POWN
     GOSUB RDP
     GET #1,PTYPE
     OS$="Commerce report for "+LEFT$(RECFL01$,CVS(RECFL13$))+": "+DATE$+" "+TIME$
     GOSUB 85
     OS$=" Items         Status      # units    in holds   Cost"
     GOSUB 85
     BOLDFG1=1
     OS$="=======       =========   =========   ========   ===="
     GOSUB 80
     FOR PVAL=1 TO 3
       OS$=MSG$(PVAL)
       IF I20(PVAL)<0 THEN
         OS$=OS$+"  Buying "
         FGCOLOR=3
       ELSE
         OS$=OS$+"  Selling"
         FGCOLOR=2
       END IF
       CALL SHOW(OS$)
       CALL RIGHTJUST(STR$(INT(PLNSTOK#(PVAL))),12!)
       CALL RIGHTJUST(STR$(VL1#(PVAL)),11!)
       CALL PRINTLINE("    "+STR$(I1(PVAL)))
     NEXT PVAL
     FGCOLOR=3
     RETURN
33150 CALL DAYNUMBER(CURDAYN,STARTYR)
     GET #1,SECENDR+1
     LINCNT=0
     FGCOLOR=3
     OS$="Commerce report for Earth: "+DATE$+" "+TIME$
     GOSUB 85
     POWNER=CVS(RECFL16$)
     TMCRE#=CVS(RECFL14$)
     GOSUB POWN
     TMIDX=1000
     TMCNT=250000
     I1(1)=INT(500-SHRSV41*500)
     I1(2)=INT(100-SHRSV42*100)
     TMFLG=500000
     TMVAL=INT((1-SHRSV43)*750)
     TMSEC=INT((1-SHRSV44)*50)
     LOTNUM=333000
     IF LOTBET=0 THEN CALL SPECIALS(1!) ELSE GOSUB 70
     LOTBET=1
     GOSUB RDP
     OS$="----------------------*--------*------------"
     GOSUB 80
     OS$="         ITEM         *  COST  * CAN AFFORD"
     GOSUB 80
     OS$="----------------------*--------*------------"
     GOSUB 80
     CALL LEFTJUSTIFY("[1] Cloak Energy",22!)
     CALL LEFTJUSTIFY("*"+STR$(TMIDX)+" ",9!)
     OS$="*"+STR$(INT(CREDAMT#/TMIDX))
     GOSUB 80
     CALL LEFTJUSTIFY("[2] Cargo Holds",22!)
     CALL LEFTJUSTIFY("*"+STR$(I1(1))+" ",9!)
     OS$="*"+STR$(INT(CREDAMT#/I1(1)))
     GOSUB 80
     CALL LEFTJUSTIFY("[3] Fighters",22!)
     CALL LEFTJUSTIFY("*"+STR$(I1(2))+" ",9!)
     OS$="*"+STR$(INT(CREDAMT#/I1(2)))
     GOSUB 80
     CALL LEFTJUSTIFY("[4] Play Lottery",22!)
     CALL LEFTJUSTIFY("* 5",9!)
     OS$="*"+STR$(INT(CREDAMT#/5))
     GOSUB 80
     CALL LEFTJUSTIFY("[5] Danger Scanner",22!)
     CALL LEFTJUSTIFY("*"+STR$(TMCNT)+" ",9!)
     OS$="*"+STR$(INT(CREDAMT#/TMCNT))
     GOSUB 80
     CALL LEFTJUSTIFY("[6] Anti-Cloak Device",22!)
     CALL LEFTJUSTIFY("*"+STR$(TMFLG)+" ",9!)
     OS$="*"+STR$(INT(CREDAMT#/TMFLG))
     GOSUB 80
     CALL LEFTJUSTIFY("[7] Ground Forces",22!)
     CALL LEFTJUSTIFY("*"+STR$(TMVAL)+" ",9!)
     OS$="*"+STR$(INT(CREDAMT#/TMVAL))
     GOSUB 80
     CALL LEFTJUSTIFY("[8] Shield Power",22!)
     CALL LEFTJUSTIFY("*"+STR$(TMSEC)+" ",9!)
     OS$="*"+STR$(INT(CREDAMT#/TMSEC))
     GOSUB 80
     CALL LEFTJUSTIFY("[9] Hire Spies (Each)",22!)
     CALL LEFTJUSTIFY("*"+STR$(LOTNUM)+" ",9!)
     OS$="*"+STR$(INT(CREDAMT#/LOTNUM))
     GOSUB 80
     OS$="----------------------*--------*------------"
     GOSUB 80
     RETURN
33200 GOSUB 33150
     OS$="[I] Ship Info -=*=- [0] Leave Port"
     GOSUB 85
     GOSUB 70
     OS$="Credits:"+STR$(CREDAMT#)+" -=*=- Buy Which Item? -=>"
     GOSUB 100
     GOSUB 500
     IF OS$="" THEN 33200
     C30=VAL(LEFT$(OS$,1))
     ON C30 GOTO 33297,33210,33250,33290,33310,33320,33323,33324,33325
     IF OS$="S" THEN
       NTR=1
       CALL SENSORS(WARPTBL(),NTR,CHB$)
       CALL DELAY(9!)
       GOTO 33200
     END IF
     IF OS$="I" THEN
       CALL SHOWINFO
       CALL DELAY(9!)
       GOTO 33200
     END IF
     LOTBET=0
     ON INSTR("LM0C",OS$) GOTO 31000,23000,20000,33640
     OS$="INAVLID CHOICE!"
     GOSUB 75
     GOTO 33200
33210 GOSUB 70
     IF CVS(RECFL08$)>=GENPRTS THEN
       OS$="You dont need any holds."
       GOSUB 75
       GOTO 33200
     END IF
     OS$="You need"+STR$(GENPRTS-CVS(RECFL08$))+" holds."
     GOSUB 85
     CMIDX=INT(CREDAMT#/I1(1))
     OS$="Buy how many holds? [0]? "
     GOSUB 100
     GOSUB 600
     C30=INT(VAL(OS$))
     IF C30<1 THEN 33200
     IF C30>CMIDX THEN 33329
     IF CVS(RECFL08$)+C30>GENPRTS THEN
       OS$="You don't need that many!"
       GOSUB 75
       GOTO 33200
     END IF
     LSET RECFL08$=MKS$(CVS(RECFL08$)+C30)
     CMIDX=I1(1)*C30
     GOTO 33328
33250 GOSUB 70
     CMIDX=INT(CREDAMT#/I1(2))
     OS$="Buy how many fighters? [0]? "
     GOSUB 100
     GOSUB 600
     C30=INT(VAL(OS$))
     IF C30<1 THEN 33200
     IF C30>CMIDX THEN 33329
     LSET RECFL07$=MKS$(CVS(RECFL07$)+C30)
     CMIDX=I1(2)*C30
     GOTO 33328
33290
     GOSUB RDP
     CMIDX=0
     IF CREDAMT#<5 THEN
       OS$="You can't afford a lottery ticket!"
       GOSUB 75
       GOTO 33292
     END IF
     CALL GAMBLE(NTR)
     IF NTR THEN 33292
     CALL SPECIALS(0!)
     FGCOLOR=1
     BOLDFG1=1
     OS$="Welcome to the Intergalactic Pick-6 Lottery!"
     GOSUB 80
33291 GOSUB 70
     BOLDFG1=1
     FGCOLOR=2
     OS$="Enter a 6 digit number for the lottery computer -+>"
     GOSUB 100
     GOSUB 400
     CALL LOTTERY(OS$,PLRRECN,NTR)
     IF NTR THEN 33291
     CMIDX=5
33292 CALL DELAY(3!)
     GOTO 33328
33297 GOSUB 70
     IDX2=INT(WARPS*100)
     OS$="Cloak energy is down by"+STR$(100-IDX2)+"%."
     GOSUB 80
     IF (100-IDX2)*TMIDX>CREDAMT# THEN PDAY=INT(CREDAMT#/TMIDX) ELSE PDAY=100-IDX2
     OS$="Buy how many points of Cloak Energy? (0 -"+STR$(100-IDX2)+") ["+STR$(PDAY)+" ] ?"
     GOSUB 100
     GOSUB 600
     C30=INT(VAL(OS$))
     IF OS$="" THEN C30=PDAY
     IF C30<1 THEN 33200
     IF C30+IDX2>100 THEN
       OS$="You can't have over 100% cloak!"
       GOSUB 75
       GOTO 33297
     END IF
     IF C30*TMIDX>CREDAMT# THEN 33329
     CMIDX=TMIDX*C30
     IDX2=INT(IDX2+C30)
     LSET RECFL24$=MKS$(IDX2/100)
     GOTO 33328
33310
     CMIDX=INT(CREDAMT#/TMCNT)
     IF C20 THEN
       OS$="You already HAVE a Danger Scanner!"
       GOSUB 75
       GOTO 33200
     END IF
     IF INT(CMIDX)<1 THEN
       OS$="You cannot afford a Danger Scanner!"
       GOSUB 75
       GOTO 33200
     END IF
     CMIDX=TMCNT
     LSET RECFL15$=MKS$(-1)
     GOSUB 70
     BOLDFG1=1
     OS$="Danger Scanner installed in your ship!"
     GOSUB 80
     GOTO 33328
33320
     GOSUB 70
     IF TMFLG>CREDAMT# THEN 33329
     PRM$="Anti-Cloaking Device works for this logon only. Buy one? [y/N]"
     GOSUB YNP
     IF OS$="Y" THEN
       GOSUB 70
       CALL ANTICLOAK(TMFLG)
       SHRSV01=-1
       GOSUB 70
       OS$="Hit [Enter]"
       GOSUB 100
       GOSUB 400
     END IF
     GOTO 33200
33323
     GOSUB 70
     CMIDX=INT(CREDAMT#/TMVAL)
     OS$="Buy how many ground force units? [0]? "
     GOSUB 100
     GOSUB 600
     C30=INT(VAL(OS$))
     IF C30<1 THEN 33200
     IF C30>CMIDX THEN 33329
     CMIDX=TMVAL*C30
     LSET RECFL23$=MKS$(INT(CVS(RECFL23$)+C30))
     GOTO 33328
33324
     GOSUB 70
     CMIDX=INT(CREDAMT#/TMSEC)
     OS$="Buy how much shield power? [0]? "
     GOSUB 100
     GOSUB 600
     C30=INT(VAL(OS$))
     IF C30<1 THEN 33200
     IF C30>CMIDX THEN 33329
     CMIDX=TMSEC*C30
     LSET RECFL05$=MKS$(INT(CVS(RECFL05$)+C30))
     GOTO 33328
33325
     GOSUB 70
     CMIDX=INT(CREDAMT#/LOTNUM)
     PNM$=""
     IF SPYCNT THEN
       OS$="You have"+STR$(SPYCNT)+" spies active already."
       BOLDFG1=1
       PNM$=" more"
       GOSUB 80
     END IF
     OS$="Hire how many"+PNM$+" spies? [0]? "
     GOSUB 100
     GOSUB 600
     C30=INT(VAL(OS$))
     IF C30<1 THEN 33200
     IF C30>CMIDX THEN 33329
     IF C30+SPYCNT>3 THEN
       OS$="Max spies allowed is 3!"
       GOSUB 75
       GOTO 33325
     END IF
     CMIDX=LOTNUM*C30
     GOSUB 70
     FOR TEAMMEMBREAD=1 TO C30
       PDAY=0
       WHILE PDAY=0
         OS$="Start spy #"+STR$(TEAMMEMBREAD+SPYCNT)+" in what sector?"
         GOSUB 100
         GOSUB 600
         PDAY=INT(VAL(OS$))
         IF SECENDR-PLRENDR<PDAY THEN PDAY=0
       WEND
       SPYLIST%(TEAMMEMBREAD+SPYCNT,0)=PDAY
     NEXT TEAMMEMBREAD
     SPYCNT=SPYCNT+C30
     GOSUB A
     GOSUB 70
     CALL PK
33328
     PUT #1,PLRRECN
     CALL ADDFTRS(-CMIDX)
     IF POWNER THEN
       IF POWNER=PLRRECN THEN CMIDX=INT(CMIDX*.01)
       GET #1,PTYPE
       LSET RECFL14$=MKS$(CVS(RECFL14$)+CMIDX)
       PUT #1,PTYPE
     END IF
     GOTO 33200
33329
     OS$="You do not have enough credits!"
     GOSUB 75
     GOTO 33200
33330 GOSUB RDP
     B=VL1#(0)-VL1#(1)-VL1#(2)-VL1#(3)
     IF INT(I20(M20))>0 THEN
       CMDARGS$="buy"
       C$="sell"
       VAL2=-1
     ELSE
       CMDARGS$="sell"
       C$="buy"
       VAL2=0
     END IF
     IF VAL2 THEN
       PINDX=B
       IF PINDX>INT(PLNSTOK#(M20)) THEN PINDX=INT(PLNSTOK#(M20))
       IF INT(I1(M20)*PINDX)>CREDAMT# THEN PINDX=INT(CREDAMT#/I1(M20))
     END IF
     IF VAL2=0 THEN
       PINDX=INT(PLNSTOK#(M20))
       IF PINDX>INT(VL1#(M20)) THEN PINDX=INT(VL1#(M20))
     END IF
     IF PINDX=0 THEN RETURN
     OS$="You have"+STR$(CREDAMT#)+" credits and"+STR$(B)+" empty cargo holds."
     GOSUB 85
     OS$="We are "+C$+"ing up to"+STR$(INT(PLNSTOK#(M20)))+".  You have"+STR$(VL1#(M20))+" in your holds."
     GOSUB 85
33400 TMAMT#=1
     OS$="How many holds of "
     IF M20=1 THEN
       OS$=OS$+"Ore"
     ELSEIF M20=2 THEN
         OS$=OS$+"Organics"
     ELSE
         OS$=OS$+"Equipment"
     END IF
     OS$=OS$+" do you want to "+CMDARGS$+" ["+STR$(PINDX)+" ]? "
     GOSUB 100
     GOSUB 500
     IF LEN(OS$)>4 THEN 33400
     IF OS$="" THEN D=PINDX ELSE D=INT(VAL(OS$))
     IF D<1 THEN RETURN
     IF D>PLNSTOK#(M20) THEN
       IF VAL2 THEN
         E$="don't have"
       ELSE
         E$="don't need"
       END IF
       OS$="We "+E$+" that much!"
       GOSUB 75
       RETURN
     END IF
     IF D>B AND VAL2 THEN
       OS$="You don't have enough cargo holds."
       GOSUB 75
       GOSUB 70
       GOTO 33400
     END IF
     IF D>PINDX THEN
       IF VAL2 THEN
         E$="can't afford"
       ELSE
         E$="don't have"
       END IF
       OS$="You "+E$+" that much!"
       GOSUB 75
       RETURN
     END IF
     IF D>INT(PLNSTOK#(M20)) AND VAL2 THEN
       OS$="We're not selling that many."
       GOSUB 80
       GOTO 33400
     END IF
     IF VAL2=0 AND D>INT(PLNSTOK#(M20)) THEN
       OS$="We don't want that many."
       GOSUB 75
       GOTO 33400
     END IF
     IF VAL2=0 AND D>VL1#(M20) THEN
       OS$="You don't have that much!"
       GOSUB 75
       GOTO 33400
     END IF
     OS$="Agreed,"+STR$(D)+" units."
     GOSUB 80
     IF VAL2 THEN
       OS$="We'll sell them for"
     ELSE
       OS$="We'll buy them for"
     END IF
     SPYSECT=INT(I1(M20)*D+.5)
     OS$=OS$+STR$(SPYSECT)+" credits."
     GOSUB 85
33490 PRM$="Do you agree? [Y/n] "
     GOSUB YNP
     IF OS$="N" THEN
       OS$="Never mind!"
       GOSUB 80
       RETURN
     END IF
     IF VAL2=0 THEN
       OS$="We'll take them!"
       GOSUB 80
     ELSE
       OS$="It's Yours!"
       GOSUB 80
       IF POWNER THEN
         IF POWNER=PLRRECN THEN IDX2=INT(SPYSECT*.01) ELSE IDX2=SPYSECT
         GET #1,PTYPE
         LSET RECFL14$=MKS$(CVS(RECFL14$)+IDX2)
         PUT #1,PTYPE
       END IF
     END IF
     ATIDX=SGN(I20(M20))
     SPYINDX=-(ATIDX*SPYSECT)
     CALL ADDFTRS(SPYINDX)
     GOSUB RDP
     VL1#(M20)=VL1#(M20)+ATIDX*D
     LSET RECFL09$=MKS$(VL1#(1))
     LSET RECFL10$=MKS$(VL1#(2))
     LSET RECFL11$=MKS$(VL1#(3))
     PUT #1,PLRRECN
     GET #1,PTYPE
     IF M20=1 THEN
       LSET RECFL04$=MKS$(PLNSTOK#(1)-D)
     ELSEIF M20=2 THEN
         LSET RECFL05$=MKS$(PLNSTOK#(2)-D)
     ELSE
         LSET RECFL06$=MKS$(PLNSTOK#(3)-D)
     END IF
     PUT #1,PTYPE
     RETURN
33640 FGCOLOR=1
     OS$="<Computer activated>"
     GOSUB 85
     CALL TUNE(4!)
     GOTO 33710
33650 LINCNT=0
     OS$=" Computer commands:"
     GOSUB 85
     GOSUB 70
     CALL LEFTJUSTIFY(" 1) Exit Computer",40!)
     OS$=" 2) Port Report"
     GOSUB 80
     CALL LEFTJUSTIFY(" 3) Autopilot",40!)
     OS$=" 4) Rank Teams & Players"
     GOSUB 80
     CALL LEFTJUSTIFY(" 5) Send Radio Message",40!)
     OS$=" 6) Radio Message Log"
     GOSUB 80
     CALL LEFTJUSTIFY(" 7) Set autopilot Sectors to Avoid",40!)
     OS$=" 8) Galactic Newspaper"
     GOSUB 80
     CALL LEFTJUSTIFY(" 9) Planet Report",40!)
     OS$="10) Path Finder"
     GOSUB 80
     CALL LEFTJUSTIFY("11) Fighter Finder (Yours)",40!)
     OS$="12) Port(s) Treasury Report"
     GOSUB 80
     CALL LEFTJUSTIFY("13) Planet Finder (Yours)",40!)
     OS$="14) Find Nearest Ports"
     GOSUB 80
     CALL LEFTJUSTIFY("15) Show Active Spies",40!)
     OS$="16) Find Port Pairs"
     GOSUB 80
     OS$="17) Check Profits of Adjacent Ports"
     GOSUB 80
33710 GOSUB RDP
     NTR=0
     GOSUB 70
     FGCOLOR=1
     OS$="Time:"+TIMELFT$+"Computer command (?=help)? "
     GOSUB 100
     GOSUB 500
     IF OS$="" THEN OS$="?"
     OS$=LEFT$(OS$,2)
     IF OS$="I" THEN CALL SHOWINFO:GOTO 33710
     IF OS$="17" THEN
       CALL PORTPAIRS(SECRECN)
       GOTO 33710
     END IF
     IF OS$="$" THEN
       CALL COLLECT(1!)
       GOTO 33710
     END IF
     IF OS$="S" THEN
       NTR=1
       CALL SENSORS(WARPTBL(),NTR,CHB$)
       GOTO 33710
     END IF
     IF OS$="Q" THEN GOSUB QUITCFM:GOTO 33710
     IF OS$="10" THEN 33820
     IF OS$="11" THEN 33985
     IF OS$="12" THEN
       CALL COLLECT(0!)
       GOTO 33710
     END IF
     IF OS$="13" THEN
       CALL FINDPLANET
       GOTO 33710
     END IF
     IF OS$="15" THEN
       GOSUB A
       GOTO 33710
     END IF
     IF OS$="16" THEN
       CALL PORTLIST
       GOTO 33710
     END IF
     IF OS$="14" THEN
       GOSUB RDP
       OS$="Show buying/selling [1] Equ, [2] Org, [3] Ore,"
       GOSUB 85
       OS$="[Y] Your Ports, [T] Team's Ports, [E] Enemy Ports"
       GOSUB 80
       OS$="[U] Un-owned Ports OR [A] All Ports ? -=> [A] "
       GOSUB 100
       GOSUB 500
       C30=INSTR("123ATYEU",OS$)
       IF OS$="" THEN C30=4
       IF C30<1 THEN 33710
       IF C30=5 AND M60=0 THEN
         OS$="You dont belong to a team!"
         GOSUB 75
         GOTO 33710
       END IF
       IF C30=6 AND PORTTRADECT=0 THEN
         OS$="You dont own any!"
         GOSUB 75
         GOTO 33710
       END IF
       IF C30<4 THEN
         GOSUB 70
         OS$="Find ports [B] Buying or [S] Selling "+MSG$(4-C30)+" -=> "
         GOSUB 100
         GOSUB 500
         IF OS$<>"B" AND OS$<>"S" THEN 33710
       END IF
       CALL DISPLAYSTARSYSTEM(C30,OS$)
       GOTO 33710
     END IF
     IF OS$="7" THEN
       NEWP$=""
       WHILE NEWP$=""
         OS$="You may set the autopilot to avoid up to 30 sectors"
         GOSUB 85
         OS$="Current sectors to avoid are:"
         GOSUB 85
         GOSUB 70
         FOR TEAMMEMBREAD=1 TO 10
           E$=STR$(TEAMMEMBREAD)+" ]  -=> "+STR$(SHIPTBL(TEAMMEMBREAD))
           IF TEAMMEMBREAD<10 THEN E$="[ "+E$ ELSE E$="["+E$
           OS$="["+STR$(TEAMMEMBREAD+20)+" ]  -=> "+STR$(SHIPTBL(TEAMMEMBREAD+20))
           CALL LEFTJUSTIFY(E$,20!)
           CALL LEFTJUSTIFY("["+STR$(TEAMMEMBREAD+10)+" ]  -=> "+STR$(SHIPTBL(TEAMMEMBREAD+10)),20!)
           GOSUB 80
         NEXT TEAMMEMBREAD
         GOSUB 70
         OS$="Enter the number of the slot to change [1 - 30]: "
         GOSUB 100
         GOSUB 600
         C30=VAL(OS$)
         IF C30<1 OR C30>30 THEN 33710
         GOSUB 70
         OS$="Enter the sector you wish to avoid [1 -"+STR$(SECENDR-PLRENDR)+"] (0 to clear): "
         GOSUB 100
         GOSUB 600
         VAL2=VAL(OS$)
         IF VAL2<0 OR SECENDR-PLRENDR<VAL2 THEN 33710
         PDAY=SHIPTBL(C30)
         SHIPTBL(C30)=VAL2
         OS$="Sector"+STR$(PDAY)+" "
         FGCOLOR=2
         IF VAL2<>0 THEN
           OS$="Sector"+STR$(VAL2)+" now locked out."
           GOSUB 85
         END IF
         IF PDAY<>0 AND PDAY<>VAL2 THEN
           OS$="Sector"+STR$(PDAY)+" now available."
           GOSUB 85
         END IF
         FGCOLOR=1
         GOTO 33710
       WEND
     END IF
     ON INSTR("+!LMP?123459",OS$) GOTO 24607,24605,31000,23000,32850,33650,33990,33780,33830,33900,33960,33980
     IF OS$="6" THEN
       NTR=1
       CALL READRADIO(PLRRECN,NTR)
       GOTO 33710
     END IF
33713 IF OS$="8" THEN
       NEWP$=""
       GOSUB 70
       WHILE NEWP$<>"T" AND NEWP$<>"Y"
         OS$="Do you want to read [T]oday's or [Y]esterday's news? [T/Y] -=> "
         GOSUB 100
         GOSUB 500
         NEWP$=OS$
       WEND
       IF OS$="T" THEN LN1$="ytnews.dat" ELSE LN1$="YTYNEWS.DAT"
       GOSUB SHF
       GOTO 33710
      END IF
     IF OS$="C" THEN
       OS$="Don't BREAK the 'ON' button!"
       GOSUB 85
       GOTO 33640
     END IF
     OS$="Does not compute"
     GOSUB 75
     GOTO 33710
33780 GOSUB 70
     OS$="Enter sector number port is in -=> "
     GOSUB 100
     GOSUB 400
     IF OS$="" THEN 33710
     C30=INT(VAL(OS$))
     IF SECENDR-PLRENDR<C30 OR C30<1 THEN
       OS$="Invalid sector number! Range is 1 -"+STR$(SECENDR-PLRENDR)
       GOSUB 75
       GOTO 33780
     END IF
     SECRECN=C30+PLRENDR
     GET #1,PLRENDR+C30
     SPT1=CVS(RECFL08$)
     SFT#=CVS(RECFL12$)
     CURPORT=CVS(RECFL13$)
     IDX2=0
     CALL ONTEAM(CURPORT)
     PLNRECN=M20+PRTENDR
     IF SPT1=0 OR SFT#>0 AND M60>0 AND NOT SAMETMF OR SFT#>0 AND M60=0 AND CURPORT<>PLRRECN THEN
       OS$="No information available."
       GOSUB 85
       GOTO 33710
     END IF
     IF SPT1<>1 THEN
       GOSUB 33000
       GOSUB 33100
       GOTO 33710
     END IF
     GOSUB 33150
     LOTBET=0
     GOTO 33710
33820 IDX2=9999
     GOSUB 70
     OS$="Enter start for path search? "
     GOSUB 100
     GOSUB 600
     IF OS$="" THEN 33710
     C30=INT(VAL(OS$))
33830 IF IDX2<>9999 THEN C30=CURSECT
     GOSUB 70
     OS$="What sector do you want to go to? "
     GOSUB 100
     GOSUB 600
     IF OS$="" THEN 33710
     VAL2=INT(VAL(OS$))
     IF VAL2<1 OR SECENDR-PLRENDR<VAL2 OR C30<1 OR SECENDR-PLRENDR<C30 THEN
       OS$="Valid sector numbers are from 1 to"+STR$(SECENDR-PLRENDR)+"!"
       GOSUB 75
       GOTO 33710
     END IF
     IF C30=VAL2 THEN
       OS$="Hey, look out the window dummy!"
       GOSUB 75
       GOTO 33710
     END IF
     GOSUB 70
     OS$="Working. "
     GOSUB 100
     NTR=1
     CALL FINDPATH(C30,VAL2,NTR)
     IF NTR THEN 33710
     OS$="The shortest path from sector"+STR$(C30)+" to sector"+STR$(VAL2)+" is:"
     GOSUB 80
     GOSUB 70
     OS$=STR$(C30)
     ATIDX=C30
     SPS1$="1"
     ATRES1=0
     GOSUB 100
33880 ATIDX=PATHQUE%(ATIDX,1)
     LINCNT=0
     IF ATIDX<>0 THEN
       OS$=STR$(ATIDX)
       IF PATHQUE%(ATIDX,1)<>0 THEN OS$=OS$+","
       GOSUB 100
       IF POS(0)>74 THEN GOSUB 70
       SPS1$=SPS1$+CHR$(13)+"M"+CHR$(13)+STR$(ATIDX)
       ATRES1=ATRES1+1
       GOTO 33880
     END IF
     GOSUB 70
     OS$="Course will take"+STR$(ATRES1)+" turns."
     GOSUB 85
     IF IDX2=9999 THEN IDX2=0:GOTO 33710
33882 GOSUB RDP
     IF ATRES1>TURNSLF THEN
       OS$="Not enough turns left to autopilot this course!"
       GOSUB 75
       GOTO 33890
     END IF
     OS$="You have"+STR$(TURNSLF)+" turns left."
     GOSUB 80
33884 PRM$="Enter course into autopilot? (Y/[N])"
     GOSUB YNP
     IF OS$="N" OR OS$="" THEN 33890
     IF OS$<>"Y" THEN TYPEAHD$="":GOTO 33884
     OS$="Autopilot Engaged."
     GOSUB 85
     OS$="Ctrl-X to Stop"
     GOSUB 85
     IF TYPEAHD$="" THEN TYPEAHD$=CHR$(13) ELSE TYPEAHD$=CHR$(13)+TYPEAHD$
     TYPEAHD$=SPS1$+TYPEAHD$
33890 GET #1,PLRENDR+CURSECT
     WARPTBL(1)=CVS(RECFL02$)
     WARPTBL(2)=CVS(RECFL03$)
     WARPTBL(3)=CVS(RECFL04$)
     WARPTBL(4)=CVS(RECFL05$)
     WARPTBL(5)=CVS(RECFL06$)
     WARPTBL(6)=CVS(RECFL07$)
     GOTO 33710
33900 FBUF$=""
     GOSUB 70
     OS$="Enter 'O' to see OLD scoreboard or press [ENTER] for UPDATED one. -=>"
     GOSUB 100
     GOSUB 500
     LINCNT=0
     GOSUB 70
     IF OS$<>"O" THEN
       OS$="P l a y e r  R a n k i n g s"
       GOSUB 100
       CALL SCOREBOARD(REALFST$)
       GOSUB 70
     END IF
     LN1$=REALFST$
     GOSUB SHF
     GOTO 33710
33960
     OS$="Warming up sub-space radio."
     GOSUB 85
     RADTO=0
     GOSUB 70
     OS$="Send a message to who? (search string) or 'ALL' or 'TEAM'? "
     GOSUB 100
     GOSUB 400
     IF OS$="" THEN 33710
     CALL CAPIT(OS$)
     RADIX=1
     IF OS$="Team" THEN
       GOSUB RDP
       IF M60=0 THEN
         OS$="You Don't belong to a team!"
         GOSUB 75
         GOTO 33710
       END IF
       CALL GETTEAM(M60)
       RADIX=4
       GOTO 33961
     END IF
     IF OS$="All" THEN
       OS$="This will be a broadcast message to ALL players"
       GOSUB 85
       TEAMMBR(1)=-2
       GOTO 33962
     END IF
     GOSUB 33968
     IF CURPORT=0 THEN 33710
     TEAMMBR(1)=CURPORT
33961 GOSUB 70
     FOR M20=1 TO RADIX
       IF TEAMMBR(M20) THEN
         GET #1,TEAMMBR(M20)
         OS$="Tuning in to "+LEFT$(RECFL01$,CVS(RECFL13$))+"'s frequency."
         GOSUB 80
       END IF
     NEXT M20
33962 OS$="   Due to the distances involved, messages are limited to 20 lines."
     GOSUB 85
     RDT1=0
     RDT2=0
     REDIM RDMS$(20)
     GOSUB 70
26020
     RDT1=RDT1+1
     LINCNT=0
     IF RDT1>20 THEN
       OS$="Message full!"
       GOSUB 75
       GOTO 26100
     END IF
     OS$=STR$(RDT1)+":"+RDMS$(RDT1)
     GOSUB 100
26030
     CALL CARRIER
     INCH1$=INKEY$
     IF LOCALMD<>1 THEN IF LOC(3)>0 THEN INCH1$=INPUT$(1,#3)
     IF CHR$(13)=INCH1$ AND LEN(RDMS$(RDT1))=0 THEN
       GOSUB 70
       GOTO 26100
     END IF
     IF CHR$(13)=INCH1$ THEN
       GOSUB 70
       RDT2=0
       GOTO 26020
     END IF
     IF CHR$(8)=INCH1$ OR CHR$(127)=INCH1$ THEN
       IF LEN(RDMS$(RDT1))>0 THEN
         IF LOCALMD=0 THEN PRINT #3,K1$;
         RDMS$(RDT1)=LEFT$(RDMS$(RDT1),LEN(RDMS$(RDT1))-1)
         LOCATE ,LEN(RDMS$(RDT1))+LEN(STR$(RDT1))+2
         PRINT " ";
         LOCATE ,LEN(RDMS$(RDT1))+LEN(STR$(RDT1))+2
       END IF
       GOTO 26030
     END IF
     IF INCH1$="" OR CHR$(127)<INCH1$ OR CHR$(32)>INCH1$ THEN 26030
     IF INCH1$=" " THEN RDT2=LEN(RDMS$(RDT1))+1
     RDMS$(RDT1)=RDMS$(RDT1)+INCH1$
     IF LEN(RDMS$(RDT1))>74 THEN
       PNM$=RDMS$(RDT1)
       IF RDT2=0 THEN RDT2=74
       LOCATE ,LEN(STR$(RDT1))+RDT2+1
       PRINT SPACE$(75-RDT2);
       IF LOCALMD<>1 THEN PRINT #3,STRING$(75-RDT2,8);SPACE$(75-RDT2)
       RDMS$(RDT1)=LEFT$(PNM$,RDT2)
       RDMS$(RDT1+1)=RIGHT$(PNM$,LEN(PNM$)-LEN(RDMS$(RDT1)))
       GOSUB 70
       RDT2=0
       GOTO 26020
     END IF
     CALL SHOW(INCH1$)
     GOTO 26030
26100
     GOSUB 70
     IF RDT1=1 THEN 26150
     OS$="[L] List [S] Send [A] Abort [C] Continue [E] Edit -=> "
     GOSUB 100
     GOSUB 500
     IF OS$="" THEN 26100
     GOSUB 70
     IF OS$="C" THEN
       RDT1=RDT1-1
       IF RDT1>0 AND RDMS$(RDT1)<>"" THEN
         RDT1=RDT1-1
         RDT2=LEN(RDMS$(RDT1))
       END IF
       GOTO 26020
     END IF
     IF OS$="L" THEN
       LINCNT=0
       FOR TEAMMEMBREAD=1 TO RDT1-1
         OS$=STR$(TEAMMEMBREAD)+":"+RDMS$(TEAMMEMBREAD)
         GOSUB 80
       NEXT TEAMMEMBREAD
       GOTO 26100
     END IF
     IF OS$="A" THEN
       PRM$="Are you sure? [y/N]"
       GOSUB YNP
       IF OS$<>"Y" THEN 26100 ELSE 26150
     END IF
     IF OS$="S" THEN
       IF TEAMMBR(1)=-2 THEN CALL ADDNEWS("  -  Message from: "+PLRNAME$)
       FOR M20=1 TO RADIX
         IF TEAMMBR(M20) THEN
           FOR TEAMMEMBREAD=1 TO RDT1-1
             IF TEAMMBR(M20)=-2 THEN CALL ADDNEWS("  -  "+RDMS$(TEAMMEMBREAD))
             CALL SENDRADIO(TEAMMBR(M20),PLRRECN,RDMS$(TEAMMEMBREAD))
           NEXT TEAMMEMBREAD
         END IF
       NEXT M20
       OS$="Transmission successful!"
       BOLDFG1=1
       BLINKFG=1
       GOSUB 80
       GOTO 26150
     END IF
     IF OS$="E" THEN
       OS$="Edit Which line? (1 -"+STR$(RDT1-1)+") -=> "
       GOSUB 100
       GOSUB 600
       IF OS$="" THEN 26100
       C30=INT(VAL(OS$))
       IF C30<1 OR RDT1-1<C30 THEN
         OS$="INVALID LINE NUMBER!"
         GOSUB 75
         GOTO 26100
       END IF
26110
     PNM$=RDMS$(C30)
       K2$=PNM$
       OS$="Line"+STR$(C30)+" reads:"
       GOSUB 85
       OS$=CHR$(34)+RDMS$(C30)+CHR$(34)
       GOSUB 85
       GOSUB 70
       OS$="Replace what section? -=> "
       GOSUB 100
       GOSUB 400
       IF OS$="" THEN 26100
       S20$=OS$
       IF INSTR(PNM$,OS$)=0 THEN
         OS$=CHR$(34)+S20$+CHR$(34)+" NOT FOUND in line"+STR$(C30)+"!"
         GOSUB 75
         GOTO 26110
       END IF
       GOSUB 70
       OS$="Replace it with what? -=> "
       GOSUB 100
       GOSUB 400
       S30$=OS$
       S40$=LEFT$(PNM$,INSTR(PNM$,S20$)-1)
       S50$=RIGHT$(PNM$,LEN(PNM$)-INSTR(PNM$,S20$)-LEN(S20$)+1)
       PNM$=LEFT$(S40$+S30$+S50$,74)
26120
     OS$="Line"+STR$(C30)+" now reads:"
       GOSUB 85
       OS$=CHR$(34)+PNM$+CHR$(34)
       GOSUB 85
       GOSUB 70
       PRM$="Is this OK? [Y/N]? -=> "
       GOSUB YNP
       IF OS$="Y" THEN
         RDMS$(C30)=PNM$
         OS$="Change Saved!"
         GOSUB 85
         GOTO 26100
       END IF
       IF OS$="N" THEN
         OS$="CANCELED!"
         GOSUB 75
         GOTO 26100
       END IF
       GOTO 26120
     END IF
     GOTO 26100
26150
     ERASE RDMS$
     GOTO 33710
33968
     E$=OS$
     CURPORT=0
     IF OS$="" THEN RETURN
     FOR M20=2 TO PLRENDR
       GET #1,M20
       IDX2=CVS(RECFL13$)
       IF INSTR(RECFL01$,E$)=0 OR IDX2=0 THEN 33969
       PRM$=LEFT$(RECFL01$,IDX2)+" [Y]? "
       GOSUB YNP
       IF OS$="" OR OS$="Y" THEN
         CURPORT=M20
         RETURN
       END IF
33969 NEXT M20
     OS$="Not found."
     GOSUB 80
     RETURN
33980 GOSUB CHKTRNS
     IF NTR THEN 33710
     OS$="What sector number is the planet in? "
     GOSUB 100
     GOSUB 600
     C30=INT(VAL(OS$))
     IF C30<1 THEN 33710
     IF SECENDR-PLRENDR<C30 THEN
       OS$="Valid sector numbers are from 1 to"+STR$(SECENDR-PLRENDR)+"."
       GOSUB 75
       GOTO 33980
     END IF
     SECRECN=C30+PLRENDR
     GET #1,SECRECN
     N10=CVS(RECFL15$)
     IF N10>0 AND PLNENDR-PRTENDR>=N10 THEN
       SFT#=CVS(RECFL12$)
       CURPORT=CVS(RECFL13$)
       CALL ONTEAM(CURPORT)
       N10=N10+PRTENDR
       PLNRECN=N10
       GET #1,N10
       IDX2=CVS(RECFL10$)
       CMIDX=CVS(RECFL11$)
       S60$=LEFT$(RECFL01$,CVS(RECFL13$))
       IF IDX2<>PLRRECN AND IDX2<>0 AND CMIDX<>0 AND (SFT#=0 OR SFT#>0 AND SAMETMF) THEN
         CALL ONTEAM(IDX2)
         IF NOT SAMETMF THEN
           OS$="Planet: "+S60$+" -*- Ground Forces:"+STR$(CMIDX)
           GOSUB 85
           GOTO 33710
         END IF
       END IF
     END IF
     IF N10=0 OR SFT#>0 AND M60>0 AND NOT SAMETMF OR SFT#>0 AND M60=0 AND CURPORT<>PLRRECN THEN
       GOSUB TRN
       OS$="No information available."
       GOSUB 85
       GOTO 33710
     END IF
     GOSUB 32315
     GOTO 33710
33985
     GOSUB 70
     OS$="Searching;"
     GOSUB 100
     NTR=1
     FOR TEAMMEMBREAD=1 TO SECENDR-PLRENDR
       GET #1,TEAMMEMBREAD+PLRENDR
       IF CVS(RECFL12$)>0 AND CVS(RECFL13$)=PLRRECN THEN
         IF NTR THEN
           GOSUB 70
           GOSUB 70
           CALL LEFTJUSTIFY(" Sector",10!)
           OS$="Amount"
           GOSUB 80
           OS$="--------*--------"
           GOSUB 80
         END IF
         NTR=0
         CALL LEFTJUSTIFY(STR$(TEAMMEMBREAD),9!)
         OS$=STR$(CVS(RECFL12$))
         GOSUB 80
         IF FBUF$="Q" THEN EXIT FOR
       END IF
     NEXT TEAMMEMBREAD
     IF NTR THEN CALL PRINTLINE(" NONE found!") ELSE GOSUB 70
     GOTO 33710
33990 OS$="<Computer deactivated>"
     GOSUB 85
     GOTO 20000
A:
     IF SPYCNT=0 THEN
       OS$="You do not have any spies!"
       GOSUB 75
       RETURN
     END IF
     GOSUB 70
     FOR TEAMMEMBREAD=1 TO SPYCNT
       BOLDFG1=1
       OS$="Spy #"+STR$(TEAMMEMBREAD)+" will hunt in sector"+STR$(SPYLIST%(TEAMMEMBREAD,0))+"."
       GOSUB 80
     NEXT TEAMMEMBREAD
     RETURN
' -- Refresh current player record from YTDATA.DAT
RDP:
     GET #1,PLRRECN
     CURSECT=CVS(RECFL06$)
     FT2#=CVS(RECFL07$)
     SECRECN=CURSECT+PLRENDR
     TURNSLF=CVS(RECFL04$)
     CREDAMT#=CVS(RECFL12$)
     C20=CVS(RECFL15$)
     C50=CVS(RECFL16$)
     PADD=CVS(RECFL25$)
     M60=CVS(RECFL14$)
     VL1#(0)=CVS(RECFL08$)
     VL1#(1)=CVS(RECFL09$)
     VL1#(2)=CVS(RECFL10$)
     VL1#(3)=CVS(RECFL11$)
     VL1#(4)=FT2#
     VL1#(5)=C50
     VL1#(6)=PADD
     VL1#(7)=CREDAMT#
     C60=CVS(RECFL20$)
     SHRS45D#=CVS(RECFL21$)
     PORTTRADECT=CVS(RECFL22$)
     PLNDEF=CVS(RECFL23$)
     WARPS=CVS(RECFL24$)
     IF NOT SHRSV01 THEN PLRDATA(PLRRECN,1)=WARPS
     M90=CVS(RECFL05$)
     RETURN
' -- Display text file with Ctrl-X abort support
SHF:
40000
     SAVFGCL=FGCOLOR
     FBUF$=""
     OS$="Cntl-X to Stop"
     GOSUB 85
     GOSUB 70
     CLOSE #4
     LINCNT=0
     OPEN LN1$ FOR INPUT AS #4
     WHILE NOT EOF(4) AND FBUF$<>"Q"
       FGCOLOR=2
       LINE INPUT #4,OS$
       IF LEFT$(OS$,4)="  - " THEN FGCOLOR=3
       IF LEFT$(OS$,4)=" ***" THEN FGCOLOR=4
       IF LEFT$(OS$,4)=" +++" THEN FGCOLOR=1
       IF LEFT$(OS$,3)="-=*" THEN FGCOLOR=7
       IF FGCOLOR<>2 THEN BOLDFG1=1
       GOSUB 80
     WEND
     CLOSE #4
     LINCNT=0
     FGCOLOR=SAVFGCL
     GOSUB 70
     RETURN
40001 OS$="*** GAME FILE ["+LN1$+"] NOT FOUND! ***"
     GOSUB 85
     CALL ADDNEWS(OS$)
     RETURN
' -- Consume one turn and update spy reports
TRN:
     CALL SPYREPORT(SPYCNT)
     GOSUB RDP
     TURNSLF=TURNSLF-1
     LSET RECFL04$=MKS$(TURNSLF)
     IF TURNSLF/25=INT(TURNSLF/25) AND NOT SHRSV01 THEN
       WARPS=WARPS-.01
       IF WARPS<0 THEN WARPS=0
       LSET RECFL24$=MKS$(WARPS)
       PLRDATA(PLRRECN,1)=WARPS
       SAVFGCL=FGCOLOR
       FGCOLOR=7
       OS$="Cloak at"+STR$(INT(WARPS*100))+"%"
       BOLDFG1=1
       GOSUB 100
       FGCOLOR=SAVFGCL
       IF WARPS=0 THEN CALL WARNLINE(" WARNING! CLOAK EXPIRED!") ELSE GOSUB 70
       GOSUB 70
     END IF
     PUT #1,PLRRECN
     IF TURNSLF<51 THEN
       FGCOLOR=3
       BOLDFG1=1
       BLINKFG=1
     END IF
     OS$="One Turn Deducted,"+STR$(TURNSLF)+" left."
     GOSUB 80
     IF RND>.99 THEN
       CALL XANNORFIRE
       IF SHRSV09 THEN 15300
       GET #1,PLRRECN
     END IF
     RETURN
' -- Verify player has turns remaining
CHKTRNS:
     GOSUB RDP
     NTR=0
     IF TURNSLF>0 THEN RETURN
     NTR=1
     OS$="Sorry but you have no turns left."
     GOSUB 75
     RETURN
' -- Yes/No prompt helper
YNP:
     CALL SHOW(PRM$)
     GOSUB 500
     OS$=LEFT$(OS$,1)
     IF OS$<>"Y" AND OS$<>"N" AND OS$>"" THEN
       BOLDFG1=1
       TYPEAHD$=""
       GOTO YNP
     END IF
     PRM$=""
     RETURN
' -- Display starport ownership status
POWN:
     OWNMS$="This port is owned by: "
     IF POWNER THEN
       IF POWNER>1 THEN
         IF POWNER=PLRRECN THEN
           OWNMS$=OWNMS$+"YOU, Credits:"+STR$(TMCRE#)
         ELSE
           GET #1,POWNER
           NEWP$=LEFT$(RECFL01$,CVS(RECFL13$))
           OWNMS$=OWNMS$+NEWP$
         END IF
         GOSUB 70
         CALL PRINTLINE(OWNMS$)
       END IF
     END IF
     RETURN
FLIPSFX:
     CALL SOUNDFLIP
     RETURN
RENAMEPORTP:
     NEWP$=""
     WHILE NEWP$=""
       OS$="This port is called: "+CHR$(34)+PNM$+CHR$(34)+"."
       GOSUB 85
       OS$="Press [ENTER] to keep same name."
       GOSUB 85
       OS$="Please enter a NAME for your port."
       GOSUB 85
       OS$="-=> "
       GOSUB 100
       GOSUB 400
       CALL CAPIT(OS$)
       OS$=LEFT$(OS$,41)
       NEWP$=OS$
       IF OS$="" THEN NEWP$=PNM$
       IF NEWP$<>"" THEN
         GOSUB 70
         PRM$=CHR$(34)+NEWP$+CHR$(34)+" Is this OK? [y/N]"
         GOSUB YNP
         IF OS$="Y" THEN
           LSET RECFL01$=NEWP$
           LSET RECFL13$=MKS$(LEN(NEWP$))
           PUT #1,PTYPE
           RETURN
         END IF
       END IF
       NEWP$=""
     WEND
     RETURN
36000
' -- Read a line of input from console or COM port with idle timeout
GI:
     NF=0
     IB$=""
     LINCNT=0
     FBUF$=""
     IDLET=INT(TIMER)+180
INPLP:
     IF TIMER>IDLET AND LOCALMD<>1 THEN
       OS$="USER FELL ASLEEP!"+CHR$(7)
       GOSUB 85
       CLOSE
       END
     END IF
     CALL CARRIER
     CALL UPDATETIME
     IF TIMER>ENDTIME THEN
       OS$=STRING$(3,7)+"TIME LIMIT EXCEEDED!"+STRING$(3,7)
       GOSUB 85
       CLOSE
       END
     END IF
     IF TYPEAHD$>"" THEN
       OS$=LEFT$(TYPEAHD$,1)
       TYPEAHD$=RIGHT$(TYPEAHD$,LEN(TYPEAHD$)-1)
     ELSE
       OS$=INKEY$
       IF LOCALMD<>1 THEN IF LOC(3)>0 THEN OS$=INPUT$(1,#3)
       IF CHR$(18)=OS$ THEN
         S1$=IB$
         PF=1
         GOSUB CK
         S1$=""
         IB$=LASTI$
         OS$=TMPST1$
       END IF
     END IF
     IF OS$=TMPST1$ THEN
       PF=0
       GOSUB 70
       GOTO INPPR
     END IF
     IF CHR$(8)=OS$ AND LEN(IB$)>0 THEN
       IB$=LEFT$(IB$,LEN(IB$)-1)
       IF LOCSCRN THEN PRINT TMPST2$;
       IF LOCALMD=0 THEN PRINT #3,K1$;
       GOTO INPLP
     END IF
     IF CHR$(32)>OS$ OR CHR$(127)<OS$ THEN GOTO INPLP
     IF LOCSCRN THEN PRINT OS$;
     IF LOCALMD=0 THEN PRINT #3,OS$;
     IB$=IB$+OS$
     S1$=OS$
     PF=1
     CALL CARRIER
     GOTO INPLP
INPPR:
     IF RIGHT$(IB$,1)="/" THEN
       IB$=LEFT$(IB$,LEN(IB$)-1)
       TYPEAHD$=""
       LASTI$=IB$
       OS$="Command Saved -+- Ctrl-R to Re-use -+- Ctrl-X to cancel."
       GOSUB 85
       CALL DELAY(1!)
     END IF
     CHTMP$=IB$
     CALL TOUPPER(CHTMP$)
     INLEN=INSTR(CHTMP$,"/R")
     IF INLEN>0 THEN
       IB$=LEFT$(IB$,INLEN-1)+";"
       INLEN=INT(VAL(RIGHT$(CHTMP$,LEN(CHTMP$)-INLEN-1)))
       CHTMP$=""
       IF INLEN>0 THEN
         IF INLEN>10 THEN INLEN=20
         FOR TEAMMEMBREAD=1 TO INLEN
           IF LEN(CHTMP$)>500 THEN
             EXIT FOR
           ELSE
             CHTMP$=IB$+CHTMP$
           END IF
         NEXT TEAMMEMBREAD
         IB$=LEFT$(CHTMP$,LEN(CHTMP$)-1)
         CHTMP$=""
         LASTI$=IB$
         BOLDFG1=1
         OS$="Command Repeated"+STR$(INLEN)+" times -+- Ctrl-R to Re-use -+- Ctrl-X to cancel."
         GOSUB 85
         CALL DELAY(1!)
       END IF
     END IF
     INLEN=INSTR(IB$,";")
     IF INLEN=0 THEN
       GOTO CLRAFL
     ELSE
       TYPEAHD$=TYPEAHD$+MID$(IB$,INLEN+1)
       IB$=LEFT$(IB$,INLEN-1)
       WHILE INSTR(TYPEAHD$,";")<>0
         MID$(TYPEAHD$,INSTR(TYPEAHD$,";"),1)=CHR$(13)
       WEND
       TYPEAHD$=TYPEAHD$+CHR$(13)
     END IF
CLRAFL:
     PF=0
     RETURN
36010
' -- Poll carrier detect and console/remote control keys
CK:
     CALL CARRIER
     INCH1$=INKEY$
     IF LOCALMD=0 THEN IF LOC(3)>0 THEN INCH1$=INPUT$(1,#3)
     IF CHR$(24)=INCH1$ THEN
       IB$=""
       TYPEAHD$=""
       FBUF$="Q"
     END IF
     IF CHR$(18)=INCH1$ AND LEN(TYPEAHD$)>0 THEN INCH1$=""
     IF CHR$(127)>=INCH1$ AND INCH1$>=" " OR INCH1$=TMPST1$ THEN TYPEAHD$=TYPEAHD$+INCH1$
     IF SHRSV16 THEN CALL SETCOLOR
     IF LOCSCRN THEN PRINT S1$;
     IF LOCALMD=0 THEN PRINT #3,S1$;
     CALL CARRIER
     IF PF=0 THEN
       IF LOCALMD=0 THEN PRINT #3,SCOREFL$
       IF LOCSCRN THEN PRINT
     END IF
     COLOR 7,0
     GOSUB PAGERP
     PF=0
     RETURN
' -- Pause output every 23 lines
PAGERP:
     LINCNT=LINCNT+1
     IF NF<>0 OR LINCNT<23 OR PF<>0 THEN RETURN
     PGFGCL=FGCOLOR
     LINCNT=0
     FGCOLOR=3
     BOLDFG1=1
     S1$="[ENTER] for more, [E] to end, or [NS] for Non-stop "
     PF=1
     GOSUB CK
     GOSUB GI
     CALL TOUPPER(IB$)
     FBUF$=IB$
     IF FBUF$="NS" THEN
       NF=1
       S1$="Ctrl-X to Stop"
       GOSUB CK
     END IF
     IF INSTR(FBUF$,"E")<>0 THEN FBUF$="Q"
     FGCOLOR=PGFGCL
     RETURN
36020
' -- Global ON ERROR handler and ERRORS.DOR logger
ERRTRAP:
     IF ERR=24 OR ERR=57 THEN RESUME
     PRINT "YT DEBUG Error Trap Entry ERL= ";ERL;"  ERR= ";ERR
     IF ERL=40000 THEN RESUME 40001
     IF ERR=5 OR ERR=6 OR ERR=13 OR ERR=15 THEN RESUME 20000
LOGERRDOR:
     CLOSE #4
     OS$="YTMerg2 1.15 Untrapped Error ERL="+STR$(ERL)+" ERR="+STR$(ERR)+" Date >"+DATE$+" "+TIME$
     GOSUB 80
     OPEN "ERRORS.DOR" FOR APPEND AS #4
     PRINT #4,OS$
     CLOSE #4
     GOTO EXITPGM
36050
' -- Sysop chat mode (pauses user session timer)
SYSCHAT:
     CHATREMT=ENDTIME-INT(TIMER)
     PF=0
     COLOR 30
     PRINT
     PRINT
     PRINT SHRST49$;" - Hit ESC to exit chat mode"
     GOSUB 70
     FGCOLOR=2
     BOLDFG1=1
     OS$="Hi "+ALSFSTN$+"!  This is "+SHRST49$+","
     GOSUB 80
     GOSUB 70
     CHATLN1$=""
     WHILE CHR$(27)<>CHATLN1$
       CHATLN1$=INKEY$
       IF CHATLN1$<>"" THEN FGCOLOR=6
       IF LOCALMD=0 THEN
         IF LOC(3)>0 THEN
           CHATLN1$=INPUT$(1,#3)
           FGCOLOR=3
         END IF
       END IF
       CALL CARRIER
       IF CHR$(13)=CHATLN1$ THEN
         CHATLN1$=""
         CALL PRINTLINE("")
       END IF
       IF CHR$(127)>=CHATLN1$ AND CHATLN1$>"" THEN
         IF ASC(CHATLN1$)=8 AND 0<POS(0) THEN
           PRINT TMPST2$;
           IF LOCALMD=0 THEN PRINT #3,K1$;
         ELSE
           BOLDFG1=1
           CALL SHOW(CHATLN1$)
           IF POS(0)>70 AND CHATLN1$=" " OR POS(0)>79 THEN
             CALL PRINTLINE("")
           END IF
         END IF
       END IF
     WEND
ENDCHT:
     ENDTIME=INT(TIMER)+CHATREMT
     IDLET=INT(TIMER)+240
     IB$=""
     TYPEAHD$=CHR$(13)
     RETURN
64002
' -- Toggle local console display for remote callers
TOGLSCR:
     IF LOCALMD=1 THEN RETURN
     LOCSCRN=NOT LOCSCRN
     IF LOCSCRN THEN
       CALL STATUSBAR
       LOCATE 24,1
       PRINT "SNOOP ON"
     ELSE
       LOCATE ,,0
       CLS
     END IF
     RETURN
SETLMT1:
     CALL SETLIMIT(ENDTIME)
     GOSUB CK
     RETURN
' -- Look up or register player alias in YTNAME.DAT
ALI:
     CALL GETNAME(ALSFSTN$,ALSLSTN$,ALSFND)
     IF ALSFND THEN RETURN
NEWALS:
     FGCOLOR=2
     OS$="You are a new player."
     GOSUB 85
     OS$="Enter the FULL alias you wish to use in the game."
     GOSUB 85
     OS$="Press [ENTER] to use your real name."
     GOSUB 85
     OS$="-+> "
     GOSUB 100
     GOSUB GI
     IF IB$="" THEN IB$=ALSFSTN$+" "+ALSLSTN$
     FOR TEAMMEMBREAD=1 TO LEN(IB$)
       IF MID$(IB$,TEAMMEMBREAD,1)="," THEN MID$(IB$,TEAMMEMBREAD,1)=" "
       IF MID$(IB$,TEAMMEMBREAD,1)=CHR$(34) THEN MID$(IB$,TEAMMEMBREAD,1)=" "
     NEXT TEAMMEMBREAD
     CALL CAPIT(IB$)
     IF IB$="" THEN GOTO NEWALS
     IF INSTR(IB$,"Sysop") OR INSTR(IB$,"Xannor") OR INSTR(IB$,"Mercenaries") THEN
       OS$="That ALIAS is NOT allowed. Please choose another."
       GOSUB 80
       GOTO NEWALS
     END IF
     IB$=LEFT$(IB$,40)
     IB$=IB$+" "
     NEWFNM$=LEFT$(IB$,INSTR(IB$," ")-1)
     NEWLNM$=RIGHT$(IB$,LEN(IB$)-LEN(NEWFNM$)-1)
     CALL CAPIT(NEWLNM$)
CHKALS:
     NEWFUL$=NEWFNM$+" "+NEWLNM$
     NEWFUL$=LEFT$(NEWFUL$,40)
     CALL FINDNAME(NEWFUL$,ALSFND)
     IF ALSFND=1 THEN
       OS$="I'm sorry "+ALSFSTN$+", but that Alias is already in use."
       GOSUB 80
       GOTO NEWALS
     END IF
     FGCOLOR=3
     GOSUB 70
     BOLDFG1=1
     OS$=ALSFSTN$+" "+ALSLSTN$+" a.k.a. "+NEWFUL$
     GOSUB 80
     GOSUB 70
     FGCOLOR=6
     OS$="Is this OK (Y/[N])? "
     GOSUB 100
     GOSUB 500
     IF OS$<>"Y" THEN GOTO NEWALS
     CALL PUTNAME(ALSFSTN$,ALSLSTN$,NEWFNM$,NEWLNM$)
     OS$="Your Alias has been recorded. Have fun!"
     GOSUB 75
     GOSUB 70
     ALSFSTN$=NEWFNM$
     ALSLSTN$=NEWLNM$
     RETURN
EXITPGM:
     END
