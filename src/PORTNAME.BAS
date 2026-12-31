' ============================================================================
' PORTNAME.BAS - Yankee Trader Remote Port Rename Utility
'
' Replaces all starport names (except Earth) in YTDATA.DAT with freshly
' generated random syllable-based names without altering any other game state.
' ============================================================================
     RANDOMIZE -TIMER
     GOSUB 100
     GOSUB 110
     TOTALPORTCOUNT=LASTPORTRECNUM-PORTBASEOFFSET
     PRINT
     PRINT "          Yankee Trader Remote Port Rename Program"
     PRINT "                     By Alan Davenport"
     PRINT
     PRINT
     PRINT "This program will apply new, random port names to an existing game without"
     PRINT "effecting any other setting. Do you wish to continue? [y/N] -=> ";
     INPUT CONFIRMCHOICE$
     IF CONFIRMCHOICE$="" THEN END
     CONFIRMCHOICE$=LEFT$(CONFIRMCHOICE$,1)
     CONFIRMCHOICE$=CHR$(ASC(CONFIRMCHOICE$) AND 223)
     IF CONFIRMCHOICE$<>"Y" THEN
       PRINT
       PRINT "Aborted!"
       CLOSE
       END
     END IF
     CLOSE #1
     GOSUB 100
     PRINT
     PRINT
     PRINT "Renaming ports..."
     FOR PORTLOOPVAL=1 TO TOTALPORTCOUNT
       IF PORTLOOPVAL=1 THEN
         PNM$="Earth"
       ELSE
         GOSUB 120
       END IF
       PRINT PORTLOOPVAL;PNM$
       GET #1,PORTBASEOFFSET+PORTLOOPVAL
       LSET FLD$=PNM$
       LSET FLEN$=MKS$(LEN(PNM$))
       PUT #1,PORTBASEOFFSET+PORTLOOPVAL
     NEXT PORTLOOPVAL
     PRINT
     PRINT "New, random names applied to all ports!"
     CLOSE
     PLAY "t128l64agagfgfgcece"
     END
' ----------------------------------------------------------------------------
' 100 - Open YTDATA.DAT and map the 137-byte record buffer
' ----------------------------------------------------------------------------
100  CLOSE #1
     OPEN "ytdata.dat" AS #1 LEN=137
     FIELD #1,41 AS FLD$,4 AS PORTRECFIELD02$,4 AS PORTRECFIELD03$,4 AS PORTRECFIELD04$,4 AS PORTRECFIELD05$,4 AS PORTSTARTFIELD$,4 AS PORTLIMITFIELD$,4 AS PORTRECFIELD08$,4 AS PORTRECFIELD09$, _
       4 AS PORTRECFIELD10$,4 AS PORTRECFIELD11$,4 AS PORTRECFIELD12$,4 AS FLEN$,4 AS PORTRECFIELD14$,4 AS PORTRECFIELD15$,4 AS PORTRECFIELD16$,4 AS PORTRECFLD017$,4 AS PORTRECFLD018$, _
       4 AS PORTRECFLD019$,4 AS PORTRECFLD020$,4 AS PORTRECFLD021$,4 AS PORTRECFLD022$,4 AS PORTRECFLD023$,4 AS PORTRECFLD024$
     RETURN
' ----------------------------------------------------------------------------
' 110 - Read header record 1 to locate the port record range
' ----------------------------------------------------------------------------
110  IF LOF(1)=0 THEN
       PRINT
       PRINT
       PRINT CHR$(7)+"ERROR! DATA FILES NOT FOUND!!!!!!!!!!!!!!!!!!!!!!!!"+CHR$(7)
       CLOSE
       KILL "YTDATA.DAT"
       END
     END IF
     GET #1,1
     PORTBASEOFFSET=CVS(PORTSTARTFIELD$)
     LASTPORTRECNUM=CVS(PORTLIMITFIELD$)
     RETURN
' ----------------------------------------------------------------------------
' 120 - Generate a random port name from the DATA syllable table
' ----------------------------------------------------------------------------
120  IF LOADED=0 THEN
       FOR SYLCNT=1 TO 99999
         READ PNM$
         IF PNM$="***" THEN 130
       NEXT SYLCNT
130    SYLCNT=SYLCNT-1
       RESTORE
       LOADED=1
       REDIM SYLLAB$(SYLCNT)
       FOR SYLIDX=1 TO SYLCNT
         READ PNM$
         IF LEN(PNM$)>4 THEN
           MID$(PNM$,1,1)=CHR$(ASC(LEFT$(PNM$,1)) AND 223)
           PNM$=" "+PNM$
         END IF
         SYLLAB$(SYLIDX)=PNM$
       NEXT SYLIDX
     END IF
     PNM$=""
     FOR SYLIDX=1 TO INT(RND*RND*3)+2
       PNM$=PNM$+SYLLAB$(INT(RND*SYLCNT)+1)
     NEXT SYLIDX
     IF LEFT$(PNM$,1)=" " THEN PNM$=RIGHT$(PNM$,LEN(PNM$)-1)
     MID$(PNM$,1,1)=CHR$(ASC(LEFT$(PNM$,1)) AND 223)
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
