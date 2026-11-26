#!/bin/bash

SERVER="localhost"
USER="root"
PASSWORD="KoNeCt@3313"
DATABASE="%"
PORT="3306"

LOG="/var/log/InnoDB_Altera.log"
echo `date` - INICIO>> $LOG
clear
echo -n Servidor [${SERVER}] : 	;read SERV;if [ "${SERV}x" != "x" ];then SERVER=${SERV};fi
echo -n Usuario [${USER}] : 	;read USU;if [ "${USU}x" != "x" ];then USER=${USU};fi
echo -n Senha [${PASSWORD}] : 	;read PASS;if [ "${PASS}x" != "x" ];then PASSWORD=${PASS};fi
echo -n Database [${DATABASE}] : 	;read DAT;if [ "${DAT}x" != "x" ];then DATABASE=${DAT};fi
echo -n Porta [${PORT}] : 		;read POR;if [ "${POR}x" != "x" ];then PORT=${POR};fi

MYSQL="mysql --skip-column-names -P ${PORT} -h${SERVER} -u${USER} -p${PASSWORD} -A "

if [ "${DATABASE}x" == "*x" ] || [ "${DATABASE}x" == "%x" ]
    then
    DATABASE=`$MYSQL -e "show databases" ` 2>&1 >> $LOG
fi
echo "$SERVER $USER $PASSWORD $DATABASE $PORT" >> $LOG

for data in $DATABASE
    do
    if [ "mysql" == ${data} ] || [ "information_schema" == ${data} ] || [ "performance_schema" == ${data} ]
	then
	continue
    fi

    TABS=`$MYSQL -e "SELECT TABLE_NAME FROM information_schema.TABLES WHERE TABLE_SCHEMA = '${data}' and ENGINE = 'myISAM'"` 2>&1 >> $LOG

    for i in $TABS
	do
        TAB=`$MYSQL -e "SELECT TABLE_NAME FROM information_schema.TABLES WHERE TABLE_SCHEMA = '${data}' and ENGINE = 'myISAM' and table_name='${i}'"` 2>&1 >> $LOG
	if [ ${TAB}x == ${i}x ]
	    then
    	    echo Alterando tabela ${data} / ${i}
	    echo `date`" - Alterando tabela ${data}.${i}" >> $LOG    	    
	    $MYSQL -e "alter table ${data}.${i} engine=INNODB" 2>&1 >> $LOG
	fi
    done
done
echo `date` - FINAL >> $LOG
