' ============================================================================
' YT-SUB2.BAS - Yankee Trader Secondary Subroutines Module
'
' Linked with YT.BAS and YT-SUB.BAS into YT.EXE. Provides trade pair profit
' calculators, planet production updates, ship status display, team radio logs,
' danger scanner, spy drone reports, keyboard buffer flushing, and port lists.
' ============================================================================
     DIM SHARED BASEPRCE(3),WARPTBLE(6),SHIPTBLE(30),PLNSTOK#(9),PLNPROD(9),PLRDATA(51,1),PLNBONP(9),PATHQUE%(3000,1),SPYLIST%(3,1),TEAMMBR(4)
     COMMON SHARED STARTYR,SHRSV01,SHRSV02,BASEPRCE(),SHRSV03,BGCOLOR,SHRSV04,WORMHD1,WORMHD2,BLINKFG,SHRSV05,SHRSV06,CURDAYN,SHRS07,SHRS08,WARPTBLE(),SHRS09,SHIPTBLE(),FGCOLR,SHRS10,SHRS11,SHRS12, _
       RFLD01$,RFLD02$,RFLD03$,RFLD04$,RFLD05$,RFLD06$,RFLD07$,RFLD08$,RFLD09$,RFLD10$,RFLD11$,RFLD12$,RFLD13$,RFLD14$,RFLD15$,RFLD16$,RFLD17$,SHRS13,SHRS14,RFLD20$,SHRS15,RFLD22$,RFLD23$,RFLD24$, _
       RFLD25$,SHRS16,SHRS17,SHRS18,SHRS19,SHRS20,BOLDFG,SHRS21,SHRS22,LOCMOD,SHRS23,SHRS24,SHRS25,SHRS26,PLREND,SECEND,PRTEND,SHRS27,SHRS28,PLNSTOK#(),CURPRT,PLNPROD(),SHRS29,PLRDATA(),SHRS30, _
       PLNBONP(),PLRREC,PLRNAM$,SHRS31,SHRS32,SHRS33,SHRS34,SHRS35,SHRS36,SHRS37,SHRS38,SHRS39,SHRS40,PATHQUE%(),SECREC,SHRS41,SHRS42,SHRS43,SHRS44,SHRS45,SHRS46,SHRS47,SHRS48,SPYLIST%(),SHRS49, _
       SHRS50,SHRS51,TEAMMBR(),SHRS52,SHRS53,SHRS54,SHRS55,SHRS56,SHRS57,SHRS58,TIMLFT$,SAMETM,SHRS59,SHRS60,SHRS61,SHRS62,SHRS63,SHRS64,SHRS65
     BASEPRCE(1)=20-RND*5+RND*5
     BASEPRCE(2)=30-RND*7+RND*7
     BASEPRCE(3)=40-RND*10+RND*10
' ----------------------------------------------------------------------------
' PORTPAIRS - Compute two-way trade profits to ports in adjacent sectors
' ----------------------------------------------------------------------------
     SUB PORTPAIRS STATIC
       PAIRCT=0
       FGCOLR=7
       CALL PRINTLINE("")
       CALL CPRINT("Profits of a two way trade to ports in adjacent sectors.")
       CALL PRINTLINE("")
       GET #1,SECREC
       CURPRT=CVS(RFLD08$)
       IF CURPRT=0 OR CURPRT=1 THEN
         CALL CPRINT("NO trading port in your sector!")
         EXIT SUB
       END IF
       REDIM ADJSCS%(5)
       ADJSCS%(0)=CVS(RFLD02$)
       ADJSCS%(1)=CVS(RFLD03$)
       ADJSCS%(2)=CVS(RFLD04$)
       ADJSCS%(3)=CVS(RFLD05$)
       ADJSCS%(4)=CVS(RFLD06$)
       ADJSCS%(5)=CVS(RFLD07$)
       GET #1,CURPRT+SECEND
       P1TYPE=CVS(RFLD02$)
       REDIM P1STOK(3),P1PROD(3),P1MODS(3),P1PRCS(3)
       P1STOK(1)=CVS(RFLD04$)
       P1STOK(2)=CVS(RFLD05$)
       P1STOK(3)=CVS(RFLD06$)
       P1PROD(1)=CVS(RFLD07$)
       P1PROD(2)=CVS(RFLD08$)
       P1PROD(3)=CVS(RFLD09$)
       P1STOK(1)=CVS(RFLD04$)
       P1STOK(2)=CVS(RFLD05$)
       P1STOK(3)=CVS(RFLD06$)
       P1PROD(1)=CVS(RFLD07$)
       P1PROD(2)=CVS(RFLD08$)
       P1PROD(3)=CVS(RFLD09$)
       P1MODS(1)=CVS(RFLD10$)
       P1MODS(2)=CVS(RFLD11$)
       P1MODS(3)=CVS(RFLD12$)
       CALL DAYNUMBER(CURDAYN,STARTYR)
       SAVDAY=CURDAYN
       CURMIN=TIMER/60
       CURDAYN=CURDAYN-CVS(RFLD03$)+(CURMIN-CVS(RFLD17$))/1440
       IF CURDAYN>10 OR CURDAYN<0 THEN CURDAYN=10
       FOR COMIDX=1 TO 3
         P1STOK(COMIDX)=P1STOK(COMIDX)+P1PROD(COMIDX)*CURDAYN
         IF P1STOK(COMIDX)/10>P1PROD(COMIDX) THEN P1PROD(COMIDX)=P1STOK(COMIDX)/10
         P1PRCS(COMIDX)=INT(BASEPRCE(COMIDX)*(1-P1MODS(COMIDX)*P1STOK(COMIDX)/(P1PROD(COMIDX)*1000))+.5)
         IF P1PRCS(COMIDX)<1 THEN P1PRCS(COMIDX)=1
       NEXT COMIDX
       IF P1TYPE=1 THEN T1$="Equ -> " ELSE IF P1TYPE=2 THEN T1$="Org -> " ELSE T1$="Ore -> "
       FOR WI=0 TO 5
         IF ADJSCS%(WI)>1 THEN
           GET #1,ADJSCS%(WI)+PLREND
           P2N=CVS(RFLD08$)
           IF P2N<>0 THEN
             GET #1,P2N+SECEND
             P2T=CVS(RFLD02$)
             IF P1TYPE<>P2T THEN
               REDIM P1STOK(3),P1PROD(3),P1MODS(3),P2P(3)
               P1STOK(1)=CVS(RFLD04$)
               P1STOK(2)=CVS(RFLD05$)
               P1STOK(3)=CVS(RFLD06$)
               P1PROD(1)=CVS(RFLD07$)
               P1PROD(2)=CVS(RFLD08$)
               P1PROD(3)=CVS(RFLD09$)
               P1MODS(1)=CVS(RFLD10$)
               P1MODS(2)=CVS(RFLD11$)
               P1MODS(3)=CVS(RFLD12$)
               CALL DAYNUMBER(CURDAYN,STARTYR)
               SAVDAY=CURDAYN
               CURMIN=TIMER/60
               CURDAYN=CURDAYN-CVS(RFLD03$)+(CURMIN-CVS(RFLD17$))/1440
               IF CURDAYN>10 OR CURDAYN<0 THEN CURDAYN=10
               FOR COMIDX=1 TO 3
                 P1STOK(COMIDX)=P1STOK(COMIDX)+P1PROD(COMIDX)*CURDAYN
                 IF P1STOK(COMIDX)/10>P1PROD(COMIDX) THEN P1PROD(COMIDX)=P1STOK(COMIDX)/10
                 P2P(COMIDX)=INT(BASEPRCE(COMIDX)*(1-P1MODS(COMIDX)*P1STOK(COMIDX)/(P1PROD(COMIDX)*1000))+.5)
                 IF P2P(COMIDX)<1 THEN P2P(COMIDX)=1
               NEXT COMIDX
               PRF=PRF+1
               HLD=ABS(P1PRCS(4-P1TYPE)-P2P(4-P1TYPE))+ABS(P1PRCS(4-P2T)-P2P(4-P2T))
               IF P2T=1 THEN T2S$="Equ" ELSE IF P2T=2 THEN T2S$="Org" ELSE T2S$="Ore"
               IF P1TYPE=1 AND P2T=2 OR P2T=1 AND P1TYPE=2 THEN FGCOLR=3
               IF P1TYPE=1 AND P2T=3 OR P2T=1 AND P1TYPE=3 THEN FGCOLR=2
               IF P1TYPE=2 AND P2T=3 OR P2T=2 AND P1TYPE=3 THEN FGCOLR=1
               LN1$=RIGHT$("  "+STR$(SECREC-PLREND),4)+","+RIGHT$("  "+STR$(ADJSCS%(WI)),4)+" "+T1$+T2S$+" @ "
               LN1$=LN1$+"Profit of"+LEFT$(STR$(HLD)+"   ",4)
               CALL CPRINT(LN1$)
               PAIRCT=1
             END IF
           END IF
         END IF
       NEXT WI
       IF PAIRCT=0 THEN CALL CPRINT("No ports you can trade with in adjacent sectors!")
     END SUB
' ----------------------------------------------------------------------------
' PRODUCE - Update planet commodity, population, and defense production
' ----------------------------------------------------------------------------
     SUB PRODUCE(PLANETRECNUMBER) STATIC
       CALL DAYNUMBER(CURDAYN,STARTYR)
       GET #1,PLANETRECNUMBER+PRTEND
       PLNPROD(1)=CVS(RFLD03$)
       PLNPROD(2)=CVS(RFLD04$)
       PLNPROD(3)=CVS(RFLD05$)
       PLNSTOK#(1)=CVS(RFLD06$)
       PLNSTOK#(2)=CVS(RFLD07$)
       PLNSTOK#(3)=CVS(RFLD08$)
       PLNSTOK#(4)=CVS(RFLD25$)
       PLNSTOK#(5)=CVS(RFLD09$)
       PLNSTOK#(6)=CVS(RFLD24$)
       PLNSTOK#(7)=CVS(RFLD22$)
       PLNSTOK#(8)=CVS(RFLD11$)
       PLNSTOK#(9)=CVS(RFLD20$)
       PLNPROD(4)=INT(PLNPROD(1)+PLNPROD(2)+PLNPROD(3))
       PLNPROD(5)=INT((PLNPROD(1)+PLNPROD(2)+PLNPROD(3))/2500)
       PLNPROD(6)=INT((PLNPROD(1)+PLNPROD(2)+PLNPROD(3))/25000)
       PLNPROD(9)=INT((PLNPROD(1)+PLNPROD(2)+PLNPROD(3))*.00001)
       CURRENTDAYCOUNT=CURDAYN
       CURRENTMINOFDY=TIMER/60
       CURDAYN=CURDAYN-CVS(RFLD02$)+(CURRENTMINOFDY-CVS(RFLD14$))/1440
       IF CURDAYN>10 OR CURDAYN<0 THEN CURDAYN=10
       PLNBONP(1)=PLNSTOK#(7)/10000
       PLNBONP(2)=PLNSTOK#(7)/20000
       PLNBONP(3)=PLNSTOK#(7)/30000
       PLNBONP(4)=PLNSTOK#(7)/500
       PLNBONP(5)=PLNSTOK#(7)*.00001#
       PLNBONP(6)=PLNSTOK#(7)*.000004#
       PLNBONP(8)=PLNSTOK#(7)/10000
       PLNBONP(9)=PLNSTOK#(7)*4D-08
       PLNSTOK#(7)=INT(PLNSTOK#(7)+PLNSTOK#(7)*(CURDAYN*.01))
       PLNSTOK#(8)=INT(PLNSTOK#(8)+PLNSTOK#(8)*CURDAYN*.009999999776482582#+PLNBONP(8)*CURDAYN)
       FOR COMMODITYLOOPIN=1 TO 3
         PLNPROD(COMMODITYLOOPIN)=PLNPROD(COMMODITYLOOPIN)+PLNPROD(COMMODITYLOOPIN)*CURDAYN*.01
       NEXT COMMODITYLOOPIN
       FOR COMMODITYLOOPIN=1 TO 6
         PLNPROD(COMMODITYLOOPIN)=PLNPROD(COMMODITYLOOPIN)+PLNBONP(COMMODITYLOOPIN)
         PLNSTOK#(COMMODITYLOOPIN)=PLNSTOK#(COMMODITYLOOPIN)+PLNPROD(COMMODITYLOOPIN)*CURDAYN
         IF PLNSTOK#(COMMODITYLOOPIN)>PLNPROD(COMMODITYLOOPIN)*10 AND COMMODITYLOOPIN<4 THEN PLNPROD(COMMODITYLOOPIN)=PLNSTOK#(COMMODITYLOOPIN)/10+PLNBONP(COMMODITYLOOPIN)
       NEXT COMMODITYLOOPIN
       PLNPROD(9)=PLNPROD(9)+PLNBONP(9)
       PLNSTOK#(9)=PLNSTOK#(9)+PLNPROD(9)*CURDAYN
       LSET RFLD02$=MKS$(CURRENTDAYCOUNT)
       LSET RFLD03$=MKS$(PLNPROD(1)-PLNBONP(1))
       LSET RFLD04$=MKS$(PLNPROD(2)-PLNBONP(2))
       LSET RFLD05$=MKS$(PLNPROD(3)-PLNBONP(3))
       LSET RFLD06$=MKS$(PLNSTOK#(1))
       LSET RFLD07$=MKS$(PLNSTOK#(2))
       LSET RFLD08$=MKS$(PLNSTOK#(3))
       LSET RFLD09$=MKS$(PLNSTOK#(5))
       LSET RFLD11$=MKS$(PLNSTOK#(8))
       LSET RFLD14$=MKS$(CURRENTMINOFDY)
       LSET RFLD20$=MKS$(PLNSTOK#(9))
       LSET RFLD22$=MKS$(PLNSTOK#(7))
       LSET RFLD24$=MKS$(PLNSTOK#(6))
       LSET RFLD25$=MKS$(PLNSTOK#(4))
       PUT #1,PLANETRECNUMBER+PRTEND
     END SUB
' ----------------------------------------------------------------------------
' SHOWINFO - Display player ship status, cargo, weapons, and team info
' ----------------------------------------------------------------------------
     SUB SHOWINFO STATIC
       CALL UPDATETIME
       SAVEDFOREGRNDCL=FGCOLR
       FGCOLR=2
       CALL PRINTLINE("")
       CALL LEFTJUSTIFY("",20!)
       CALL PRINTLINE("[ Info ]")
       CALL PRINTLINE("")
       CALL PRINTLINE("Name  : "+PLRNAM$)
       CALL PRINTLINE("Time  :"+TIMLFT$)
       CALL TEAMINFO
       GET #1,PLRREC
       STATDISPLAYVALU#=CVS(RFLD12$)
       CALL PRINTLINE(CHR$(201)+STRING$(25,205)+CHR$(203)+STRING$(22,205)+CHR$(187))
       CALL LEFTJUSTIFY(CHR$(186)+" Credits.. :"+STR$(STATDISPLAYVALU#),26!)
       CALL LEFTJUSTIFY(CHR$(186)+" Sector....... :"+STR$(CVS(RFLD06$)),23!)
       CALL PRINTLINE(CHR$(186))
       CALL LEFTJUSTIFY(CHR$(186)+" Turns.... :"+STR$(CVS(RFLD04$)),26!)
       CALL LEFTJUSTIFY(CHR$(186)+" Holds........ :"+STR$(CVS(RFLD08$)),23!)
       CALL PRINTLINE(CHR$(186))
       STATDISPLAYVALU#=CVS(RFLD07$)
       CALL LEFTJUSTIFY(CHR$(186)+" Fighters. :"+STR$(STATDISPLAYVALU#),26!)
       CARGOHOLDAMOUNT=CVS(RFLD09$)
       CALL LEFTJUSTIFY(CHR$(186)+" Ore.......... :",17!)
       IF CARGOHOLDAMOUNT THEN
         BOLDFG=1
         FGCOLR=7
         BGCOLOR=4
       END IF
       CALL LEFTJUSTIFY(STR$(CARGOHOLDAMOUNT),6!)
       FGCOLR=2
       BGCOLOR=0
       CALL PRINTLINE(CHR$(186))
       CALL LEFTJUSTIFY(CHR$(186)+" Mines.... :"+STR$(CVS(RFLD25$)),26!)
       CARGOHOLDAMOUNT=CVS(RFLD10$)
       CALL LEFTJUSTIFY(CHR$(186)+" Organics..... :",17!)
       IF CARGOHOLDAMOUNT THEN
         BOLDFG=1
         FGCOLR=7
         BGCOLOR=4
       END IF
       CALL LEFTJUSTIFY(STR$(CARGOHOLDAMOUNT),6!)
       FGCOLR=2
       BGCOLOR=0
       CALL PRINTLINE(CHR$(186))
       CALL LEFTJUSTIFY(CHR$(186)+" Missiles. :"+STR$(CVS(RFLD16$)),26!)
       CARGOHOLDAMOUNT=CVS(RFLD11$)
       CALL LEFTJUSTIFY(CHR$(186)+" Equipment.... :",17!)
       IF CARGOHOLDAMOUNT THEN
         BOLDFG=1
         FGCOLR=7
         BGCOLOR=4
       END IF
       CALL LEFTJUSTIFY(STR$(CARGOHOLDAMOUNT),6!)
       FGCOLR=2
       BGCOLOR=0
       CALL PRINTLINE(CHR$(186))
       IF CVS(RFLD15$)=0 THEN A$=" NONE" ELSE A$=" Installed"
       CALL LEFTJUSTIFY(CHR$(186)+" Scanner.. :"+A$,26!)
       CALL LEFTJUSTIFY(CHR$(186)+" Ports Owned.. :"+STR$(CVS(RFLD22$)),23!)
       CALL PRINTLINE(CHR$(186))
       STATDISPLAYVALU#=CVS(RFLD05$)
       CALL LEFTJUSTIFY(CHR$(186)+" Shields.. :"+STR$(STATDISPLAYVALU#),26!)
       IF SHRSV01 THEN B$=" FAIL" ELSE B$=STR$(INT(CVS(RFLD24$)*100))+"%"
       CALL LEFTJUSTIFY(CHR$(186)+" Cloak Energy. :"+B$,23!)
       CALL PRINTLINE(CHR$(186))
       CALL LEFTJUSTIFY(CHR$(186)+" Forces... :"+STR$(CVS(RFLD23$)),26!)
       CALL LEFTJUSTIFY(CHR$(186)+" Plasma Bolts. :"+STR$(CVS(RFLD20$)),23!)
       CALL PRINTLINE(CHR$(186))
       CALL PRINTLINE(CHR$(200)+STRING$(25,205)+CHR$(202)+STRING$(22,205)+CHR$(188))
       FGCOLR=SAVEDFOREGRNDCL
     END SUB
' ----------------------------------------------------------------------------
' TEAMLOG - Broadcast team membership/password events to teammates via radio
' ----------------------------------------------------------------------------
     SUB TEAMLOG(PW$,EV,TM) STATIC
       IF EV=2 THEN MS$=" *** "+PLRNAM$+" QUIT your team on "+DATE$+" at "+TIME$+"!"
       IF EV=1 THEN MS$=" *** "+PLRNAM$+" joined your team on "+DATE$+" at "+TIME$+"!"
       IF EV=0 THEN MS$=" *** "+PLRNAM$+" entered invalid password for your team: "+PW$+"!"
       CALL GETTEAM(TM)
       FOR TEAMIDX=1 TO 4
         IF TEAMMBR(TEAMIDX) AND TEAMMBR(TEAMIDX)<>PLRREC THEN CALL SENDRADIO(TEAMMBR(TEAMIDX),-2!,MS$)
       NEXT TEAMIDX
     END SUB
' ----------------------------------------------------------------------------
' SCANSECTOR - Danger scanner check for mines, anomalies, and hostile fighters
' ----------------------------------------------------------------------------
     SUB SCANSECTOR(TARGSEC,HAZFLAG) STATIC
       HAZFLAG=0
       IF TARGSEC<1 OR SECEND-PLREND<TARGSEC THEN EXIT SUB
       SAVCOLR=FGCOLR
       FGCOLR=3
       BGCOLOR=4
       GET #1,TARGSEC+PLREND
       IF TARGSEC=WORMHD1 OR TARGSEC=WORMHD2 THEN
         GOSUB WARNBOX
         CALL CPRINT("** Space-time disruption! **")
         HAZFLAG=1
       END IF
       IF CVS(RFLD25$) THEN
         GOSUB WARNBOX
         CALL CPRINT("**"+STR$(CVS(RFLD25$))+" SECTOR MINES! **")
         HAZFLAG=1
       END IF
       IF CVS(RFLD12$)>0 THEN
         FTRCNT#=CVS(RFLD12$)
         FTRMSG$="***"+STR$(FTRCNT#)+" Fighters Belonging to "
         C=CVS(RFLD13$)
         IF C=-1 THEN
           FTRMSG$=FTRMSG$+"The Xannor"
         ELSEIF C=-2 THEN
             FTRMSG$=FTRMSG$+"Mercenaries"
         ELSE
             GET #1,C
             FTRMSG$=FTRMSG$+LEFT$(RFLD01$,CVS(RFLD13$))
             IF CVS(RFLD14$) THEN
               TI=CVS(RFLD14$)
               IF TI THEN CALL ONTEAM(C)
               FTRMSG$=FTRMSG$+" * Team ["+RIGHT$(STR$(TI),LEN(STR$(TI))-1)+"]"
               GET #1,PLREND+TI
               IF CVS(RFLD10$)>0 THEN FTRMSG$=FTRMSG$+" ["+LEFT$(RFLD01$,CVS(RFLD10$))+"]"
             END IF
         END IF
         IF C<0 OR C>1 AND C<=PLREND AND C<>PLRREC AND NOT SAMETM THEN
           GOSUB WARNBOX
           HAZFLAG=1
           CALL CPRINT(FTRMSG$)
         END IF
       END IF
       GET #1,PLRREC
       IF HAZFLAG THEN
         CALL PRINTLINE("")
         BLINKFG=1
         CALL CPRINT("*** WARP DRIVE DEACTIVATED ***")
       END IF
       FGCOLR=SAVCOLR
       BGCOLOR=0
       EXIT SUB
WARNBOX:
       IF HAZFLAG THEN RETURN
       CALL TUNE(8!)
       CALL PRINTLINE("")
       BLINKFG=1
       CALL CSHOW("*** WARNING! ***")
       CALL CPRINT(" Danger Scanner has detected the following in sector"+STR$(TARGSEC)+"!")
       CALL PRINTLINE("")
       RETURN
     END SUB
' ----------------------------------------------------------------------------
' SPYREPORT - Display intelligence gathered by deployed spy drones
' ----------------------------------------------------------------------------
     SUB SPYREPORT(NSPYS) STATIC
       IF NSPYS=0 THEN EXIT SUB
       SAVFG=FGCOLR
       FOR SPYIX=1 TO NSPYS
         FGCOLR=7
         SPSEC=SPYLIST%(SPYIX,0)
         IF SPYLIST%(SPYIX,1)=SPSEC AND SPYLIST%(SPYIX,1)<>0 THEN GOTO NXSPY
         SHDRW=0
         GET #1,SPSEC+PLREND
         IF SPSEC=WORMHD1 OR SPSEC=WORMHD2 THEN
           GOSUB SPYHED
           CALL WARNLINE("** Space-time disruption detected! **")
         END IF
         IF CVS(RFLD25$) THEN
           GOSUB SPYHED
           CALL WARNLINE("** WARNING! SECTOR HAS"+STR$(CVS(RFLD25$))+" MINES! **")
         END IF
         PLNID1=CVS(RFLD15$)
         IF PLNID1>0 THEN
           CALL PRODUCE(PLNID1)
           GET #1,PLNID1+PRTEND
           GOSUB SPYHED
           CALL CPRINT("Planet: "+LEFT$(RFLD01$,CVS(RFLD13$))+" * "+"Forces:"+STR$(INT(CVS(RFLD11$))))
           GET #1,SPSEC+PLREND
         END IF
SHLP:
         FHDR=-1
         FOR PLIX=2 TO PLREND
           IF PLIX<>PLRREC AND PLRDATA(PLIX,0)=SPSEC THEN
             DECL=0
             IF PLRDATA(PLIX,1)<RND AND PLRDATA(PLIX,1)<>0 THEN
               GOSUB SPYHED
               CALL CPRINT("The spy detected the shimmering of a cloaking device!")
               PLRDATA(PLIX,1)=0
               DECL=1
               CALL TUNE(4!)
             END IF
             IF PLRDATA(PLIX,1)=0 OR DECL THEN
               GOSUB SPYHED
               IF FHDR THEN CALL CPRINT("Other Ships: ")
               FHDR=0
               GET #1,PLIX
               SHPCT=SHPCT+1
               SHPLN$="    "+LEFT$(RFLD01$,CVS(RFLD13$))
               IF CVS(RFLD14$)>0 THEN SHPLN$=SHPLN$+" - Team:"+STR$(CVS(RFLD14$))
               SHFT#=CVS(RFLD07$)
               SHPLN$=SHPLN$+" - Fighters:"+STR$(SHFT#)+" - Shields:"+STR$(CVS(RFLD05$))
               BOLDFG=1
               CALL PRINTLINE(SHPLN$)
             END IF
           END IF
         NEXT PLIX
         GET #1,SPSEC+PLREND
         IF CVS(RFLD12$)=0 OR CVS(RFLD13$)=PLRREC THEN GOTO NXSPY
         FTCT=CVS(RFLD13$)
         GET #1,SPSEC+PLREND
         GOSUB SPYHED
         CALL CSHOW("Fighters in sector:")
         SHFT#=CVS(RFLD12$)
         SHPLN$=STR$(SHFT#)+" (Belong to "
         BOLDFG=1
         IF FTCT=-1 THEN
           FTLN$="The Xannor"
           CALL PRINTLINE(SHPLN$+FTLN$+")")
         ELSEIF FTCT=-2 THEN
             FTLN$="Mercenaries"
             CALL PRINTLINE(SHPLN$+FTLN$+")")
         ELSE
             GET #1,FTCT
             FTLN$=LEFT$(RFLD01$,CVS(RFLD13$))
             IF CVS(RFLD14$) THEN
               FOWN=CVS(RFLD14$)
               SHPCT=SHPCT+1
               FTLN$=FTLN$+" Team ["+RIGHT$(STR$(FOWN),LEN(STR$(FOWN))-1)+"]"
               GET #1,PLREND+FOWN
               IF CVS(RFLD10$)>0 THEN FTLN$=FTLN$+" ["+LEFT$(RFLD01$,CVS(RFLD10$))+"]"
             END IF
             CALL PRINTLINE(SHPLN$+FTLN$+")")
         END IF
NXSPY:
         IF SHDRW THEN
           CALL PRINTLINE("")
           CALL FLUSHKEYS
           CALL PK
         END IF
         GET #1,SPSEC+PLREND
         SPSEC=0
         REDIM PTNO%(5)
         PTNO%(0)=CVS(RFLD02$)
         PTNO%(1)=CVS(RFLD03$)
         PTNO%(2)=CVS(RFLD04$)
         PTNO%(3)=CVS(RFLD05$)
         PTNO%(4)=CVS(RFLD06$)
         PTNO%(5)=CVS(RFLD07$)
         WHILE SPSEC=0
           SPSEC=PTNO%(INT(RND*6))
         WEND
         ERASE PTNO%
         SPYLIST%(SPYIX,0)=SPSEC
       NEXT SPYIX
       FGCOLR=PTSL
       EXIT SUB
SPYHED:
       CALL PRINTLINE("")
       IF SHDRW THEN RETURN
       SHDRW=1
       SPYLIST%(SPYIX,1)=SPSEC
       CALL TUNE(9!)
       PTLN$=STR$(SPYIX)
       MID$(PTLN$,1,1)="#"
       CALL CPRINT("*** RADIO MESSAGE FROM SPY "+PTLN$+"! The following was found in sector"+STR$(SPSEC)+":")
       CALL PRINTLINE("")
       RETURN
     END SUB
' ----------------------------------------------------------------------------
' FLUSHKEYS - Drain pending local keyboard and remote COM port input
' ----------------------------------------------------------------------------
     SUB FLUSHKEYS STATIC
       WHILE INKEY$>""
         CH1$=INKEY$
       WEND
       IF LOCMOD=0 THEN
         WHILE LOC(3)>0
           CH1$=INPUT$(1,#3)
         WEND
       END IF
     END SUB
' ----------------------------------------------------------------------------
' PK - Pause and wait for any keypress (local or remote)
' ----------------------------------------------------------------------------
     SUB PK STATIC
       SAV=FGCOLR
       FGCOLR=3
       CALL CSHOW("*[ Press any Key ]*")
       CALL DELAY(33!)
       LOCATE ,1
       IF LOCMOD=0 THEN PRINT #3,CHR$(13);
       CALL SHOW(SPACE$(19))
       IF LOCMOD=0 THEN PRINT #3,CHR$(13);
       LOCATE ,1
       FGCOLR=SAV
     END SUB
' ----------------------------------------------------------------------------
' PORTLIST - List profitable adjacent starport trade pairs across the galaxy
' ----------------------------------------------------------------------------
     SUB PORTLIST STATIC
       PCT=0
       CALL PRINTLINE("")
       FOR SEC=2 TO SECEND-PLREND
         GET #1,SEC+PLREND
         CURPRT=CVS(RFLD08$)
         REDIM WRP%(5)
         WRP%(0)=CVS(RFLD02$)
         WRP%(1)=CVS(RFLD03$)
         WRP%(2)=CVS(RFLD04$)
         WRP%(3)=CVS(RFLD05$)
         WRP%(4)=CVS(RFLD06$)
         WRP%(5)=CVS(RFLD07$)
         IF CURPRT>0 THEN
           GET #1,CURPRT+SECEND
           C1=CVS(RFLD02$)
           REDIM SK(3),PR(3),MD(3),P1M(3)
           SK(1)=CVS(RFLD04$)
           SK(2)=CVS(RFLD05$)
           SK(3)=CVS(RFLD06$)
           PR(1)=CVS(RFLD07$)
           PR(2)=CVS(RFLD08$)
           PR(3)=CVS(RFLD09$)
           SK(1)=CVS(RFLD04$)
           SK(2)=CVS(RFLD05$)
           SK(3)=CVS(RFLD06$)
           PR(1)=CVS(RFLD07$)
           PR(2)=CVS(RFLD08$)
           PR(3)=CVS(RFLD09$)
           MD(1)=CVS(RFLD10$)
           MD(2)=CVS(RFLD11$)
           MD(3)=CVS(RFLD12$)
           CALL DAYNUMBER(CURDAYN,STARTYR)
           DY1=CURDAYN
           MN1=TIMER/60
           CURDAYN=CURDAYN-CVS(RFLD03$)+(MN1-CVS(RFLD17$))/1440
           IF CURDAYN>10 OR CURDAYN<0 THEN CURDAYN=10
           FOR CIX=1 TO 3
             SK(CIX)=SK(CIX)+PR(CIX)*CURDAYN
             IF SK(CIX)/10>PR(CIX) THEN PR(CIX)=SK(CIX)/10
             P1M(CIX)=INT(BASEPRCE(CIX)*(1-MD(CIX)*SK(CIX)/(PR(CIX)*1000))+.5)
             IF P1M(CIX)<1 THEN P1M(CIX)=1
           NEXT CIX
           IF C1=1 THEN C1S$="Equ -> " ELSE IF C1=2 THEN C1S$="Org -> " ELSE C1S$="Ore -> "
           FOR WIX=0 TO 5
             IF WRP%(WIX)>1 THEN
               GET #1,WRP%(WIX)+PLREND
               PN2=CVS(RFLD08$)
               IF PN2<>0 AND WRP%(WIX)>SEC THEN
                 GET #1,PN2+SECEND
                 C2T=CVS(RFLD02$)
                 IF C1<>C2T THEN
                   REDIM SK(3),PR(3),MD(3),P2M(3)
                   SK(1)=CVS(RFLD04$)
                   SK(2)=CVS(RFLD05$)
                   SK(3)=CVS(RFLD06$)
                   PR(1)=CVS(RFLD07$)
                   PR(2)=CVS(RFLD08$)
                   PR(3)=CVS(RFLD09$)
                   MD(1)=CVS(RFLD10$)
                   MD(2)=CVS(RFLD11$)
                   MD(3)=CVS(RFLD12$)
                   CALL DAYNUMBER(CURDAYN,STARTYR)
                   DY1=CURDAYN
                   MN1=TIMER/60
                   CURDAYN=CURDAYN-CVS(RFLD03$)+(MN1-CVS(RFLD17$))/1440
                   IF CURDAYN>10 OR CURDAYN<0 THEN CURDAYN=10
                   FOR CIX=1 TO 3
                     SK(CIX)=SK(CIX)+PR(CIX)*CURDAYN
                     IF SK(CIX)/10>PR(CIX) THEN PR(CIX)=SK(CIX)/10
                     P2M(CIX)=INT(BASEPRCE(CIX)*(1-MD(CIX)*SK(CIX)/(PR(CIX)*1000))+.5)
                     IF P2M(CIX)<1 THEN P2M(CIX)=1
                   NEXT CIX
                   PCT=PCT+1
                   PFT=ABS(P1M(4-C1)-P2M(4-C1))+ABS(P1M(4-C2T)-P2M(4-C2T))
                   IF C2T=1 THEN C2S$="Equ" ELSE IF C2T=2 THEN C2S$="Org" ELSE C2S$="Ore"
                   IF C1=1 AND C2T=2 OR C2T=1 AND C1=2 THEN FGCOLR=3
                   IF C1=1 AND C2T=3 OR C2T=1 AND C1=3 THEN FGCOLR=2
                   IF C1=2 AND C2T=3 OR C2T=2 AND C1=3 THEN FGCOLR=1
                   ROW$=RIGHT$("  "+STR$(SEC),4)+","+RIGHT$("  "+STR$(WRP%(WIX)),4)+" "+C1S$+C2S$+" @ "
                   ROW$=ROW$+"Profit of"+LEFT$(STR$(PFT)+"   ",4)
                   CALL CSHOW(ROW$)
                   FGCOLR=6
                   IF PCT MOD 2=0 THEN CALL PRINTLINE("") ELSE CALL CSHOW(" º ")
                   IF PCT MOD 44=0 THEN
                     ANS$=""
                     WHILE ANS$<>"Y" AND ANS$<>"N"
                       ANS$=""
                       CALL SHOW("More? [Y/n] ")
                       WHILE ANS$=""
                         CALL CARRIER
                         ANS$=INKEY$
                         IF LOCMOD=0 THEN IF NOT EOF(3) THEN ANS$=INPUT$(1,#3)
                         IF CHR$(13)=ANS$ THEN ANS$="Y"
                       WEND
                       CALL TOUPPER(ANS$)
                       CALL PRINTLINE(ANS$)
                     WEND
                     IF ANS$="N" THEN EXIT SUB
                   END IF
                 END IF
               END IF
             END IF
           NEXT WIX
         END IF
       NEXT SEC
       FGCOLR=7
       CALL CPRINT(" *-[ End of List ]-*")
     END SUB
