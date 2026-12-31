' ============================================================================
' YT-INIT.BAS - Yankee Trader Universe Initialization Program
'
' Creates YTDATA.DAT (50 players, 3000 randomized sectors with wormholes and
' verified warp connectivity, 1000 starports, 100 planet slots, Xannor HQ),
' initializes YTNEWS.DAT and YTNAME.DAT, then chains into YTMAINT.EXE.
' ============================================================================
     RANDOMIZE -TIMER
     DEF FNA=INT(RND*RANDMAXROLL)+1
     DIM WARPSECTORS%(3000,5)
     DATAFILENAM$="YTDATA.DAT"
     TOTALSPORTS=1000
     TOTALSECTOR=3000
     TOTALPLANET=100
     GOTO 140
' -- Prompt for single line of input
100  INPUT USERINPUTLN$
     RETURN
' -- Compute day number since game start year
110  CURDATETEXT$=DATE$
     CURYEARNUMB=VAL(RIGHT$(CURDATETEXT$,2))
     CURMONTHNUM=VAL(LEFT$(CURDATETEXT$,2))
     DAYOFYEARCT=VAL(MID$(CURDATETEXT$,4,2))
     IF CURYEARNUMB*.25=INT(CURYEARNUMB*.25) AND CURMONTHNUM>2 THEN DAYOFYEARCT=DAYOFYEARCT+1
     IF CURMONTHNUM=2 THEN
       DAYOFYEARCT=DAYOFYEARCT+31
     ELSE
       IF CURMONTHNUM=3 THEN
         DAYOFYEARCT=DAYOFYEARCT+59
       ELSE
         IF CURMONTHNUM=4 THEN
           DAYOFYEARCT=DAYOFYEARCT+90
         ELSE
           IF CURMONTHNUM=5 THEN
             DAYOFYEARCT=DAYOFYEARCT+120
           ELSE
             IF CURMONTHNUM=6 THEN
               DAYOFYEARCT=DAYOFYEARCT+151
             ELSE
               IF CURMONTHNUM=7 THEN
                 DAYOFYEARCT=DAYOFYEARCT+181
               ELSE
                 IF CURMONTHNUM=8 THEN
                   DAYOFYEARCT=DAYOFYEARCT+212
                 ELSE
                   IF CURMONTHNUM=9 THEN
                     DAYOFYEARCT=DAYOFYEARCT+243
                   ELSE
                     IF CURMONTHNUM=10 THEN
                       DAYOFYEARCT=DAYOFYEARCT+273
                     ELSE
                       IF CURMONTHNUM=11 THEN
                         DAYOFYEARCT=DAYOFYEARCT+304
                       ELSE
                         IF CURMONTHNUM=12 THEN DAYOFYEARCT=DAYOFYEARCT+334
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
     IF CURYEARNUMB<STARTYEARNO THEN CURYEARNUMB=CURYEARNUMB+100
     IF CURYEARNUMB<>STARTYEARNO THEN
       FOR TEMPSETTING=STARTYEARNO TO CURYEARNUMB-1
         DAYOFYEARCT=DAYOFYEARCT+365
         IF TEMPSETTING*.25=INT(TEMPSETTING*.25) THEN DAYOFYEARCT=DAYOFYEARCT+1
         IF CURYEARNUMB<>STARTYEARNO THEN 120
       NEXT TEMPSETTING
     END IF
120  RETURN
' -- Open YTDATA.DAT and read header configuration record
130  OPEN "R",#1,DATAFILENAM$,137
     FIELD #1,41 AS RECNAMEFLD$,4 AS RECFIELD02$,4 AS RECFIELD03$,4 AS RECFIELD04$,4 AS RECFIELD05$,4 AS RECFIELD06$,4 AS RECFIELD07$,4 AS RECFIELD08$,4 AS RECFIELD09$,4 AS RECFIELD10$, _
       4 AS RECFIELD11$,4 AS RECFIELD12$,4 AS RECFIELD13$,4 AS RECFIELD14$,4 AS RECFLD015$,4 AS RECFLD016$,4 AS RECFLD017$,4 AS RECFLD018$,4 AS RECFLD019$,4 AS RECFLD020$,4 AS RECFLD021$,4 AS RECFLD022$,4 AS RECFLD023$,4 AS RECFLD024$
     GET #1,1
     SCOREFILE$=LEFT$(RECNAMEFLD$,CVS(RECFIELD02$))
     STARTYEARNO=CVS(RECFIELD03$)
     TURNSPDAY=CVS(RECFIELD04$)
     PLAYEREND=CVS(RECFIELD05$)
     SECTOREND=CVS(RECFIELD06$)
     PORTRECND=CVS(RECFIELD07$)
     LOCALSCRN=CVS(RECFIELD13$)
     WARPINDEX=CVS(RECFLD015$)
     LOTTOPLAY=CVS(RECFLD017$)
     XANNORSEC=CVS(RECFLD021$)
     MAXHOLDSV=CVS(RECFLD022$)
     IF SCOREFILE$="" THEN SCOREFILE$="NUL"
     IF LOCALSCRN<-1 OR LOCALSCRN>0 THEN LOCALSCRN=-1
     IF LOTTOPLAY<1 THEN LOTTOPLAY=3
     IF MAXHOLDSV<6 OR MAXHOLDSV>250 THEN MAXHOLDSV=250
     RETURN
' -- Main initialization sequence
140  PRINT
     PRINT "            Yankee Trader Initialization Program"
     PRINT "                     By Alan Davenport"
     PRINT
     PRINT "This program will initialize Yankee Trader. You must run this program at"
     PRINT "least once when you start up the game. If this program is run on an"
     PRINT "existing game, the old game will be wiped out and be replaced by a new one."
     PRINT
     PRINT "Continue (Y/N)? ";
     GOSUB 100
     IF USERINPUTLN$<>"Y" AND USERINPUTLN$<>"y" THEN END
     PRINT
     PRINT "Creating main data file: YTDATA.DAT"
     OPEN "O",#1,"ytdata.dat"
     CLOSE #1
     GOSUB 130
     GET #1,1
     LSET RECFLD023$=MKS$(6324)
     STARTYEARNO=VAL(MID$(DATE$,9,2))
     LSET RECFIELD03$=MKS$(STARTYEARNO)
     PRINT
     PRINT "Starting year:";STR$(STARTYEARNO)
     PRINT "Starting player info:"
     TEMPSETTING=25
     PRINT "  # of fighters at start:";STR$(TEMPSETTING)
     LSET RECFIELD08$=MKS$(TEMPSETTING)
     TEMPSETTING=1005
     PRINT "  # of credits at start:";STR$(TEMPSETTING)
     LSET RECFIELD09$=MKS$(TEMPSETTING)
     TEMPSETTING=10
     PRINT "  # of cargo holds at start:";STR$(TEMPSETTING)
     LSET RECFIELD10$=MKS$(TEMPSETTING)
     TEMPSETTING=14
     PRINT "  # of days inactivity until an dead player is deleted:";STR$(TEMPSETTING)
     LSET RECFIELD11$=MKS$(TEMPSETTING)
     GOSUB 110
     TEMPSETTING=DAYOFYEARCT-1
     PRINT "  Last day maintenance run: Yesterday"
     LSET RECFIELD12$=MKS$(TEMPSETTING)
     TEMPSETTING=500
     PRINT "  # of turns per day:";STR$(TEMPSETTING)
     LSET RECFIELD04$=MKS$(TEMPSETTING)
     TEMPSETTING=5
     PRINT "  # of times per day a user may play the lottery:";STR$(TEMPSETTING)
     LSET RECFLD017$=MKS$(TEMPSETTING)
     TEMPSETTING=INT(RND*(TOTALSECTOR-7)+1)
     PRINT "  Xannor Headquarters placed in sector:";TEMPSETTING
     LSET RECFLD021$=MKS$(TEMPSETTING)
     XANNORSEC=TEMPSETTING
     PRINT "  Ports needed to initiate Genesis: 450"
     LSET RECFLD018$=MKS$(300)
     MAXHOLDSV=1000
     LSET RECFLD022$=MKS$(MAXHOLDSV)
     PRINT "  Maximum Cargo holds set to:";MAXHOLDSV
     PRINT "  Local screen on with remote callers: On"
     PRINT
     LSET RECFIELD13$=MKS$(-1)
     PRINT "If at any time you wish to change these settings, run YTCONFIG."
     PRINT
     PRINT "Please input filename for the Scoreboard Bulletin."
     PRINT "Include FULL PATH and NAME of file! ([ENTER] for YTSCORE.ASC) : "
     PRINT "-=> ";
     GOSUB 100
     SCOREFILE$=USERINPUTLN$
     IF SCOREFILE$="" THEN SCOREFILE$="YTSCORE.ASC"
     LSET RECNAMEFLD$=SCOREFILE$
     LSET RECFIELD02$=MKS$(LEN(SCOREFILE$))
     PRINT
     TEMPSETTING=50
     PLAYEREND=TEMPSETTING+1
     LSET RECFIELD05$=MKS$(PLAYEREND)
     PUT #1,1
     PRINT
     PRINT "Generating Player Records for";TEMPSETTING;"Players."
     FOR A=2 TO PLAYEREND
       LSET RECNAMEFLD$=SPACE$(41)
       LSET RECFIELD02$=MKS$(0)
       LSET RECFIELD03$=MKS$(0)
       LSET RECFIELD04$=MKS$(0)
       LSET RECFIELD05$=MKS$(0)
       LSET RECFIELD06$=MKS$(0)
       LSET RECFIELD07$=MKS$(0)
       LSET RECFIELD08$=MKS$(0)
       LSET RECFIELD09$=MKS$(0)
       LSET RECFIELD10$=MKS$(0)
       LSET RECFIELD11$=MKS$(0)
       LSET RECFIELD12$=MKS$(0)
       LSET RECFIELD13$=MKS$(0)
       LSET RECFIELD14$=MKS$(0)
       LSET RECFLD015$=MKS$(0)
       LSET RECFLD016$=MKS$(0)
       LSET RECFLD017$=MKS$(0)
       LSET RECFLD018$=MKS$(0)
       LSET RECFLD019$=MKS$(0)
       LSET RECFLD020$=MKS$(0)
       LSET RECFLD021$=MKS$(0)
       LSET RECFLD022$=MKS$(0)
       LSET RECFLD023$=MKS$(0)
       LSET RECFLD024$=MKS$(0)
       PUT #1,A
     NEXT A
     PRINT
     PRINT "Initializing sectors..."
     SECTOREND=PLAYEREND+TOTALSECTOR
     GET #1,1
     LSET RECFIELD06$=MKS$(SECTOREND)
     PUT #1,1
     FOR A=1 TO TOTALSECTOR
       WARPSECTORS%(A,0)=0
       WARPSECTORS%(A,1)=0
       WARPSECTORS%(A,2)=0
       WARPSECTORS%(A,3)=0
       WARPSECTORS%(A,4)=0
       WARPSECTORS%(A,5)=0
     NEXT A
     PRINT
     PRINT "Generating Randomized Universe... Please be patient..."
     FOR A=0 TO 5
       WARPSECTORS%(1,A)=A+1
       WARPSECTORS%(A+1,A)=1
     NEXT A
     PRINT
     PRINT "Wormholes (Long Warps).."
     PRINT
     FOR A=1 TO TOTALSECTOR
       FOR WARPINDEX=0 TO 5
         IF RND<=.4 THEN
           IF WARPINDEX<5 THEN
             RANDMAXROLL=10
             RANDMAXROLL=FNA
             IF TOTALSECTOR-10<A THEN RANDMAXROLL=-RANDMAXROLL
             IF WARPSECTORS%(A+RANDMAXROLL,WARPINDEX)>0 OR WARPSECTORS%(A,WARPINDEX)>0 THEN 160
             FOR CHECKEXISTINGWARPCONNECTIONSLOTIX=0 TO 5
               IF WARPSECTORS%(A+RANDMAXROLL,CHECKEXISTINGWARPCONNECTIONSLOTIX)=A OR WARPSECTORS%(A,CHECKEXISTINGWARPCONNECTIONSLOTIX)=A+RANDMAXROLL THEN 160
             NEXT CHECKEXISTINGWARPCONNECTIONSLOTIX
             WARPSECTORS%(A+RANDMAXROLL,WARPINDEX)=A
             WARPSECTORS%(A,WARPINDEX)=A+RANDMAXROLL
           END IF
         END IF
150      IF WARPINDEX=5 AND WARPSECTORS%(A,5)=0 THEN
24258       IF RND>=.985 THEN
             RANDMAXROLL=TOTALSECTOR
             RANDMAXROLL=FNA
             IF RANDMAXROLL=A THEN 150
             IF WARPSECTORS%(RANDMAXROLL,5)>0 THEN 160
             PRINT A;"-";RANDMAXROLL,
             WARPSECTORS%(RANDMAXROLL,5)=A
             WARPSECTORS%(A,5)=RANDMAXROLL
           END IF
         END IF
160    NEXT WARPINDEX
       SECTORHASATLEASTONEWARPCONNECTION=0
       FOR WARPINDEX=0 TO 5
         IF WARPSECTORS%(A,WARPINDEX)>0 THEN SECTORHASATLEASTONEWARPCONNECTION=1
       NEXT WARPINDEX
       IF SECTORHASATLEASTONEWARPCONNECTION=0 AND A>1 THEN A=A-1
     NEXT A
     DIM SECTORREACHABLEFROMSECTORONEFLAGS%(TOTALSECTOR+1)
     PRINT
     PRINT
     PRINT "Verifying warps.. linking isolated sectors."
     PRINT
     TEMPSETTING=1
     FOR VERIFYPATHCONNECTIVITYCHECKSECTOR=2 TO TOTALSECTOR
       LOCATE ,1
       PRINT "Verifying warp to sector";VERIFYPATHCONNECTIVITYCHECKSECTOR;
       CURRENTBFSVERIFICATIONDESTSECTNUM=VERIFYPATHCONNECTIVITYCHECKSECTOR
       IF NOT SECTORREACHABLEFROMSECTORONEFLAGS%(VERIFYPATHCONNECTIVITYCHECKSECTOR) THEN GOSUB 170
     NEXT VERIFYPATHCONNECTIVITYCHECKSECTOR
     PRINT
     PRINT
     PRINT " ** Warp verification complete!! **"
     PRINT
     PRINT " ** Building shortcuts back to sector 1"
     A=RND*400+8
     WHILE A<TOTALSECTOR
       IF WARPSECTORS%(A,5)=0 THEN WARPSECTORS%(A,5)=1
       A=RND*400+A
     WEND
     GOTO 210
' -- Breadth-first search to verify sector reachability from Sector 1
170  CURBFSND%=1
     BFSQHEAD%=1
     BFSQEND%=1
     REDIM BFSQUEU%(TOTALSECTOR+1,1)
     BFSQUEU%(1,1)=TEMPSETTING
     BFSQUEU%(TEMPSETTING,0)=-1
180  CURBFSND%=BFSQUEU%(BFSQHEAD%,1)
     NEXTSEC%=WARPSECTORS%(CURBFSND%,0)
     GOSUB 200
     NEXTSEC%=WARPSECTORS%(CURBFSND%,1)
     GOSUB 200
     NEXTSEC%=WARPSECTORS%(CURBFSND%,2)
     GOSUB 200
     NEXTSEC%=WARPSECTORS%(CURBFSND%,3)
     GOSUB 200
     NEXTSEC%=WARPSECTORS%(CURBFSND%,4)
     GOSUB 200
     NEXTSEC%=WARPSECTORS%(CURBFSND%,5)
     GOSUB 200
     BFSQHEAD%=BFSQHEAD%+1
     IF NOT (BFSQUEU%(CURRENTBFSVERIFICATIONDESTSECTNUM,0)<>0 OR BFSQHEAD%>BFSQEND%) THEN 180
     IF BFSQHEAD%>BFSQEND% THEN
       LOCATE ,1
       PRINT "*** Error - No Path to sector";STR$(VERIFYPATHCONNECTIVITYCHECKSECTOR);"!!"
       BFSQUEU%(TEMPSETTING,1)=0
190    RANDMAXROLL=INT((VERIFYPATHCONNECTIVITYCHECKSECTOR-1)*RND)+1
       IF WARPSECTORS%(RANDMAXROLL,5)<>0 THEN 190
       WARPSECTORS%(RANDMAXROLL,5)=VERIFYPATHCONNECTIVITYCHECKSECTOR
       WARPSECTORS%(VERIFYPATHCONNECTIVITYCHECKSECTOR,5)=RANDMAXROLL
       PRINT "Sector";VERIFYPATHCONNECTIVITYCHECKSECTOR;"has been linked to sector";RANDMAXROLL
       RETURN
     END IF
     RETURN
' -- Enqueue unvisited neighbor sector in BFS
200  IF BFSQUEU%(NEXTSEC%,0)<>0 THEN RETURN
     BFSQUEU%(NEXTSEC%,0)=CURBFSND%
     BFSQEND%=BFSQEND%+1
     BFSQUEU%(BFSQEND%,1)=NEXTSEC%
     SECTORREACHABLEFROMSECTORONEFLAGS%(NEXTSEC%)=-1
     RETURN
' -- Write verified sector table, generate ports, planets, and Xannor HQ
210  PRINT
     PRINT "Random sector data generated and verified. Writing..."
     FOR A=1 TO TOTALSECTOR
       GET #1,PLAYEREND+A
       LSET RECNAMEFLD$=SPACE$(41)
       LSET RECFIELD02$=MKS$(WARPSECTORS%(A,0))
       LSET RECFIELD03$=MKS$(WARPSECTORS%(A,1))
       LSET RECFIELD04$=MKS$(WARPSECTORS%(A,2))
       LSET RECFIELD05$=MKS$(WARPSECTORS%(A,3))
       LSET RECFIELD06$=MKS$(WARPSECTORS%(A,4))
       LSET RECFIELD07$=MKS$(WARPSECTORS%(A,5))
       LSET RECFIELD08$=MKS$(0)
       LSET RECFIELD09$=MKS$(0)
       LSET RECFIELD10$=MKS$(0)
       LSET RECFIELD11$=MKS$(0)
       LSET RECFIELD12$=MKS$(0)
       LSET RECFIELD13$=MKS$(0)
       LSET RECFIELD14$=MKS$(0)
       LSET RECFLD015$=MKS$(0)
       LSET RECFLD016$=MKS$(0)
       LSET RECFLD017$=MKS$(0)
       LSET RECFLD018$=MKS$(0)
       LSET RECFLD019$=MKS$(0)
       LSET RECFLD020$=MKS$(0)
       LSET RECFLD021$=MKS$(0)
       LSET RECFLD022$=MKS$(0)
       LSET RECFLD023$=MKS$(0)
       LSET RECFLD024$=MKS$(0)
       PUT #1,PLAYEREND+A
     NEXT A
     PRINT
     PRINT "Initializing ports..."
     FOR A=1 TO TOTALSECTOR
       WARPSECTORS%(A,1)=0
       WARPSECTORS%(A,2)=0
     NEXT A
     WARPSECTORS%(1,1)=1
     WARPSECTORS%(1,2)=1
     WARPSECTORS%(2,1)=3
     WARPSECTORS%(2,2)=1
     WARPSECTORS%(3,1)=5
     WARPSECTORS%(3,2)=1
     WARPSECTORS%(4,1)=7
     WARPSECTORS%(4,2)=1
     FOR A=5 TO TOTALSPORTS
220    RANDMAXROLL=TOTALSECTOR-1
       RANDMAXROLL=FNA+1
       IF WARPSECTORS%(RANDMAXROLL,2)>0 THEN 220
       WARPSECTORS%(A,1)=RANDMAXROLL
       WARPSECTORS%(RANDMAXROLL,2)=1
     NEXT A
     GOSUB 110
     CURRENTGAMEDAYNUM=DAYOFYEARCT
     PRINT
     PRINT "   They started producing 10 days ago..."
     PRINT
     PORTRECND=SECTOREND+TOTALSPORTS
     GET #1,1
     LSET RECFIELD07$=MKS$(PORTRECND)
     PUT #1,1
     LOCATE 25,1
     PRINT "Port #","Prod Ore","Prod Org","Prod Equ","Port Name"
     FOR A=1 TO TOTALSPORTS
       PRINT A,
       FOR COMMODITYPRODINDX=1 TO 3
         WARPSECTORS%(COMMODITYPRODINDX,3)=INT(RND*31767)+1000
         PRINT WARPSECTORS%(COMMODITYPRODINDX,3),
       NEXT COMMODITYPRODINDX
       FOR COMMODITYPRODINDX=4 TO 6
         WARPSECTORS%(COMMODITYPRODINDX,3)=-INT(RND*100)-1
       NEXT COMMODITYPRODINDX
       IF A=1 THEN
         USERINPUTLN$="Earth"
       ELSE
         GOSUB 230
       END IF
       PORTBUYSELLCLASST=INT(RND*3)+1
       PRINT USERINPUTLN$
       WARPSECTORS%(7-PORTBUYSELLCLASST,3)=-WARPSECTORS%(7-PORTBUYSELLCLASST,3)
       LSET RECNAMEFLD$=USERINPUTLN$
       LSET RECFIELD02$=MKS$(PORTBUYSELLCLASST)
       LSET RECFIELD03$=MKS$(CURRENTGAMEDAYNUM-10)
       LSET RECFIELD04$=MKS$(0)
       LSET RECFIELD05$=MKS$(0)
       LSET RECFIELD06$=MKS$(0)
       LSET RECFIELD07$=MKS$(WARPSECTORS%(1,3))
       LSET RECFIELD08$=MKS$(WARPSECTORS%(2,3))
       LSET RECFIELD09$=MKS$(WARPSECTORS%(3,3))
       LSET RECFIELD10$=MKS$(WARPSECTORS%(4,3))
       LSET RECFIELD11$=MKS$(WARPSECTORS%(5,3))
       LSET RECFIELD12$=MKS$(WARPSECTORS%(6,3))
       LSET RECFIELD13$=MKS$(LEN(USERINPUTLN$))
       LSET RECFLD015$=MKS$(WARPSECTORS%(A,1))
       LSET RECFLD016$=MKS$(0)
       LSET RECFLD017$=MKS$(0)
       LSET RECFIELD14$=MKS$(0)
       LSET RECFLD018$=MKS$(0)
       LSET RECFLD019$=MKS$(0)
       LSET RECFLD024$=MKS$(0)
       PUT #1,SECTOREND+A
       GET #1,WARPSECTORS%(A,1)+PLAYEREND
       LSET RECFIELD08$=MKS$(A)
       PUT #1,WARPSECTORS%(A,1)+PLAYEREND
     NEXT A
     LOCATE 25,1
     PRINT SPACE$(79)
     PRINT
     PRINT "Initializing planets..."
     TEMPSETTING=TOTALPLANET
     PRINT "   Maximum number of planets:"+STR$(TEMPSETTING)
     WARPINDEX=PORTRECND+TEMPSETTING
     GET #1,1
     LSET RECFLD015$=MKS$(WARPINDEX)
     PUT #1,1
     FOR A=1 TO TEMPSETTING
       LSET RECFIELD13$=MKS$(0)
       PUT #1,A+PORTRECND
     NEXT A
     PRINT
     PRINT "Initializing the Xannor..."
     GET #1,PLAYEREND+XANNORSEC
     LSET RECFIELD12$=MKS$(10000)
     LSET RECFIELD13$=MKS$(-1)
     PUT #1,PLAYEREND+XANNORSEC
     GET #1,PLAYEREND+1
     LSET RECFLD018$=MKS$(XANNORSEC)
     PUT #1,PLAYEREND+1
     PRINT
     PRINT "Setting up newspaper file."
     CLOSE #1
     OPEN "O",#1,"ytnews.dat"
     PRINT #1,TIME$+" "+DATE$+" **********************"
     PRINT #1,TIME$+" "+DATE$+" **********************"
     PRINT #1,TIME$+" "+DATE$+" **                  **"
     PRINT #1,TIME$+" "+DATE$+" ** Game Initialized **"
     PRINT #1,TIME$+" "+DATE$+" **                  **"
     PRINT #1,TIME$+" "+DATE$+" **********************"
     PRINT #1,TIME$+" "+DATE$+" **********************"
     CLOSE #1
     PRINT
     PRINT "Initializing the alias file (Matches real name to alias.)"
     CLOSE #1
     OPEN "YTNAME.DAT" FOR OUTPUT AS #1
     USERINPUTLN$="Dummy"
     PRINT #1,USERINPUTLN$;",";USERINPUTLN$;",";USERINPUTLN$;",";USERINPUTLN$
     CLOSE #1
     PRINT
     PRINT "Clearing YTRMSG.DAT  (Radio message file)"
     OPEN "YTrmsg.dat" FOR OUTPUT AS #1
     CLOSE
     KILL "YTrmsg.dat"
     CLOSE
     PRINT
     PRINT "Initialization completed sucessfully!"
     PRINT
     PRINT "<YT-INIT Normal Termination>"
     PRINT
     PRINT "Be SURE to run YTMAINT.EXE at LEAST ONCE per day EVERY DAY!"
     PRINT
     PRINT "Run YTCONFIG and change the default OPTIONS if you wish!"
     PRINT
     PRINT "Running initial maintenance..."
     PLAY "L64cgaL1p1p1p1"
     RUN "ytmaint.exe"
     END
' -- Random syllable-based starport name generator
230  IF LOADED=0 THEN
       FOR SYLCNT=1 TO 99999
         READ USERINPUTLN$
         IF USERINPUTLN$="***" THEN 240
       NEXT SYLCNT
240    SYLCNT=SYLCNT-1
       RESTORE
       LOADED=1
       REDIM SYLLAB$(SYLCNT)
       FOR SYLIDX=1 TO SYLCNT
         READ USERINPUTLN$
         IF LEN(USERINPUTLN$)>4 THEN
           MID$(USERINPUTLN$,1,1)=CHR$(ASC(LEFT$(USERINPUTLN$,1)) AND 223)
           USERINPUTLN$=" "+USERINPUTLN$
         END IF
         SYLLAB$(SYLIDX)=USERINPUTLN$
       NEXT SYLIDX
     END IF
     USERINPUTLN$=""
     FOR SYLIDX=1 TO INT(RND*RND*3)+2
       USERINPUTLN$=USERINPUTLN$+SYLLAB$(INT(RND*SYLCNT)+1)
     NEXT SYLIDX
     IF LEFT$(USERINPUTLN$,1)=" " THEN USERINPUTLN$=RIGHT$(USERINPUTLN$,LEN(USERINPUTLN$)-1)
     MID$(USERINPUTLN$,1,1)=CHR$(ASC(LEFT$(USERINPUTLN$,1)) AND 223)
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
