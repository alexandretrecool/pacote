#!/bin/bash

sed -i 's/mirrorlist/#mirrorlist/g' /etc/yum.repos.d/CentOS-Linux-* &&\
sed -i 's|#baseurl=http://mirror.centos.org|baseurl=http://vault.centos.org|g' /etc/yum.repos.d/CentOS-Linux-*

#diretorio temporario
INST="/root/install"
HOST="server21"


ARQ=`ifconfig |grep inet|grep netmask|grep -v "127.0.0" |awk '{print $2}'`

if [ "${ARQ}x" == x ]
    then
    ARQ="192.168.12.133"
fi

while [ true ] 
    do 
    clear
    echo
    echo "Qual o IP do servidor ? "
    echo
    count=0
    IPS=""
    for i in $ARQ
	do
	count=$((count+1))
        echo "[${count}] $i "
	IPS="${IPS} $i"
    done
    read ip
    if [ ${ip}x != x ]
	then
	ip=$((ip+1))
	IP=`echo "${IPS}"|cut -d" " -f${ip}`
    fi
    if [ "${IP}x" == x ]
	then
	continue
    fi
    break

done
if [ "${IP}x" == x ]
    then
    IP="192.168.12.103"
fi

IP_SERVER=${IP}



mkdir ${INST}
#descompacta no temporario
tar -xzpvf install.tgz --directory=${INST}

#read

#atualiza sistema
yum -y update


#read

#instala pacotes
yum -y install epel-release
yum -y install epel-rpm-macros

#read

#instala ftp
yum -y install ftp

#read

yum -y install glibc-devel.i686
yum -y install konsole
yum -y install mc

#read

yum -y install xterm
dnf -y install mariadb-server
yum -y install unixODBC.i686

#read

yum -y install traceroute
yum -y install openssl-libs.i686
yum -y install openssl-devel.i686

#read

yum -y install libstdc++.i686
yum -y install php php-cli php-common php-fpm php-gd php-intl php-json php-mbstring php-mysqlnd php-odbc.x86_64 php-pdo.x86_64 php-soap php-xml

rpm -ivh ${INST}/libiodbc-3.52.7-7.el7.i686.rpm

#read

tar -xzpvf ${INST}/unixodbc.tgz --directory=/


#read

yum -y install ntpstat

#instala mediator
mkdir /opt/Mediator.15
ln -s /opt/Mediator.15/ /opt/Mediator
cp ${INST}/mediator.15 /opt/Mediator.15/mediator
chown -R mysql.mysql /opt/Mediator.15
chmod 550 /opt/Mediator.15/mediator

#read


#instala medserver
yum -y install libnsl2.i686
ln -s /lib/libnsl.so.2 /lib/libnsl.so.1
ln -s  /usr/lib/libncurses.so.6 /usr/lib/libncurses.so.5
yum -y install slang.i686
yum -y install libX11.i686

tar -xzpvf ${INST}/medserver.tgz --directory=/

#read


#instala servicos
cp ${INST}/medinit.service /lib/systemd/system
cp ${INST}/medserver.service /lib/systemd/system


#copia arquivo essenciais
cp -f ${INST}/odbc.ini /etc
cp -f ${INST}/odbcinst.ini /etc
cp -f ${INST}/lib* /usr/lib
cp -f ${INST}/consoft.png /usr/share/pixmaps/system-logo-white.png

cat << EOF > /etc/odbc.ini
[cec]
Description     = Acesso CEC Via Linux
Driver          = /usr/lib/libmyodbc8a.so
Server          = localhost
User            = 
Password        =
Database        = cec
EOF

#read


#inicia servicos
systemctl start mariadb
systemctl enable mariadb
systemctl start medinit
systemctl enable medinit
systemctl start medserver
systemctl enable medserver
systemctl start httpd
systemctl enable httpd
systemctl enable --now cockpit.socket


#read


#senha no mariadb
mysqladmin password 'KoNeCt@3313'

#read


#Ajuste no mycnf
#NUMERO DE PROCESSADORES -4
PROCESSADOR=`cat /proc/cpuinfo |grep processor|tail -n1|awk -F: '{print $2-3}'`
# 80% DA MEMORIA TOTAL
MEMORIA=`free|grep Mem:|awk '{print int($2/1024/1024*.8)}'`
cat << EOF > /etc/my.cnf.d/mariadb-server.cnf
# **** GERADO AUTOMATICAMENTE PELO INSTALADOR  *******
[server]

[mysqld]
datadir=/var/lib/mysql
socket=/var/lib/mysql/mysql.sock
log-error=/var/log/mariadb/mariadb.log
pid-file=/run/mariadb/mariadb.pid
sql_mode=NO_ENGINE_SUBSTITUTION


#
# * Galera-related settings
#
[galera]
# Mandatory settings
#wsrep_on=ON
#wsrep_provider=
#wsrep_cluster_address=
#binlog_format=row
#default_storage_engine=InnoDB
#innodb_autoinc_lock_mode=2
#
# Allow server to accept connections on all interfaces.
#
#bind-address=0.0.0.0
#
# Optional setting
#wsrep_slave_threads=1
#innodb_flush_log_at_trx_commit=0

# this is only for embedded server
[embedded]

[mariadb]
#replicacao
#log-bin=Cell-bin
#binlog-do-db=cec
#server-id=1
#log_bin_trust_function_creators=1


max_allowed_packet              = 256M
max_connect_errors              = 1000000
skip_external_locking
tmpdir                          = /tmp
user                            = mysql

default_storage_engine          = InnoDB
#innodb_buffer_pool_instances    = 80     # Use 1 instance per 1GB of InnoDB pool size
#innodb_buffer_pool_size         = 80G   # Use up to 70-80% of RAM
innodb_buffer_pool_instances    = ${MEMORIA}     # Use 1 instance per 1GB of InnoDB pool size
innodb_buffer_pool_size         = ${MEMORIA}G   # Use up to 70-80% of RAM
innodb_file_per_table           = 1
innodb_flush_log_at_trx_commit  = 0
innodb_flush_method             = O_DIRECT
innodb_log_buffer_size          = 1G
innodb_log_file_size            = 4G
innodb_stats_on_metadata        = 0

#innodb_temp_data_file_path     = ibtmp1:64M:autoextend:max:20G # Control the maximum size for the ibtmp1 file
#innodb_thread_concurrency       = 28     # Optional: Set to the number of CPUs on your system (minus 1 or 2) to better
innodb_thread_concurrency       = ${PROCESSADOR}     # Optional: Set to the number of CPUs on your system (minus 1 or 2) to better
                                        # contain CPU usage. E.g. if your system has 8 CPUs, try 6 or 7 and check
                                        # the overall load produced by MySQL/MariaDB.
innodb_read_io_threads          = 64
innodb_write_io_threads         = 64
#innodb_io_capacity             = 1000  # Max is 2000

# === MyISAM Settings ===
# The following 3 options are ONLY supported by MariaDB & up to MySQL 5.7
# Do NOT un-comment on MySQL 8.x+
#query_cache_limit              = 4M    # UPD
#query_cache_size               = 64M   # UPD
#query_cache_type               = 1     # Enabled by default

key_buffer_size                 = 500M   # UPD

low_priority_updates            = 1
concurrent_insert               = 2

# === Connection Settings ===
max_connections                 = 2000   # UPD - Important: high no. of connections = high RAM consumption

back_log                        = 512
thread_cache_size               = 100
thread_stack                    = 192K

interactive_timeout             = 14400
wait_timeout                    = 14400

# For MySQL 5.7+ only (disabled by default)
#max_execution_time             = 30000 # Set a timeout limit for SELECT statements (value in milliseconds).
                                        # This option may be useful to address aggressive crawling on large sites,
                                        # but it can also cause issues (e.g. with backups). So use with extreme caution and test!
                                        # More info at: https://dev.mysql.com/doc/refman/5.7/en/server-system-variables.html#sysvar_max_execution_time

# For MariaDB 10.1.1+ only (disabled by default)
#max_statement_time             = 30    # The equivalent of "max_execution_time" in MySQL 5.7+ (set above)
                                        # The variable is of type double, thus you can use subsecond timeout.
                                        # For example you can use value 0.01 for 10 milliseconds timeout.
                                        # More info at: https://mariadb.com/kb/en/aborting-statements/

# === Buffer Settings ===
innodb_sort_buffer_size         = 128M    # UPD
join_buffer_size                = 256M    # UPD
read_buffer_size                = 256M    # UPD
read_rnd_buffer_size            = 256M    # UPD
sort_buffer_size                = 256M    # UPD

# === Table Settings ===
# In systemd managed systems like Ubuntu 16.04+ or CentOS 7+, you need to perform an extra action for table_open_cache & open_files_limit
# to be overriden (also see comment next to open_files_limit).
# E.g. for MySQL 5.7, please check: https://dev.mysql.com/doc/refman/5.7/en/using-systemd.html
# and for MariaDB check: https://mariadb.com/kb/en/library/systemd/
table_definition_cache          = 80000 # UPD
table_open_cache                = 80000 # UPD
open_files_limit                = 120000 # UPD - This can be 2x to 3x the table_open_cache value or match the system's
                                        # open files limit usually set in /etc/sysctl.conf or /etc/security/limits.conf
                                        # In systemd managed systems this limit must also be set in:
                                        # /etc/systemd/system/mysqld.service.d/override.conf (for MySQL 5.7+) and
                                        # /etc/systemd/system/mariadb.service.d/override.conf (for MariaDB)

max_heap_table_size             = 512M
tmp_table_size                  = 10G

# === Search Settings ===
ft_min_word_len                 = 3     # Minimum length of words to be indexed for search results

# === Logging ===
log_error                       = /var/lib/mysql/mysql_error.log
log_queries_not_using_indexes   = 0
long_query_time                 = 5
slow_query_log                  = 1     # Disabled for production
slow_query_log_file             = /var/lib/mysql/mysql_slow.log

[mysqldump]
quick
quote_names
max_allowed_packet              = 1G

EOF




#sed -e "s/mariadb.pid/mariadb.pid\nsql_mode=NO_ENGINE_SUBSTITUTION/g" /etc/my.cnf.d/mariadb-server.cnf >/etc/my.cnf.d/mariadb-server.cnf.tmp
#mv /etc/my.cnf.d/mariadb-server.cnf /etc/my.cnf.d/mariadb-server.cnf.seg
#mv /etc/my.cnf.d/mariadb-server.cnf.tmp /etc/my.cnf.d/mariadb-server.cnf



#read




#ajusta http
cat << EOF > /var/www/html/index.html
<HTML>
<HEAD></HEAD>
<BODY></BODY>
</HTML>
EOF


#read

#downloads
DIR=`pwd`
tar -xzpvf ${INST}/AtualizaCec.tgz --directory=${INST}
cd ${INST}/AtualizaCec
./instala.sh
cd ${DIR}

#ajusta selinix

#read

sed -e "s/SELINUX=enforcing/SELINUX=permissive/g" /etc/selinux/config > /etc/selinux/config.tmp
mv /etc/selinux/config /etc/selinux/config.seg
mv /etc/selinux/config.tmp /etc/selinux/config
echo "vm.swappiness = 1" >> /etc/sysctl.conf



#ssh
echo "Port 5363">>/etc/ssh/sshd_config
echo "Port 5363">>/etc/ssh/ssh_config
echo "Banner /etc/ssh/ssh_config.d/consoft.txt" >> /etc/ssh/sshd_config
cat << EOF > /etc/ssh/ssh_config.d/consoft.txt
******* CONSOFT INFORMATICA *******

ALERT! You are entering into a secured area! Your IP, Login Time, Username has been noted and has been sent to the server administrator!
This service is restricted to authorized users only. All activities on this system are logged.
Unauthorized access will be fully investigated and reported to the appropriate law enforcement agencies.

ALERTA! Você está entrando em uma área segura! Seu IP, hora de login, nome de usuário foram anotados e enviados para o administrador do servidor!
Este serviço é restrito apenas a usuários autorizados. Todas as atividades neste sistema são registradas.
O acesso não autorizado será totalmente investigado e relatado aos órgãos responsáveis pela aplicação da lei.

¡ALERTA! ¡Estás entrando en un área segura! Su IP, hora de inicio de sesión, nombre de usuario se ha anotado y se ha enviado al administrador del servidor.
Este servicio está restringido solo a usuarios autorizados. Todas las actividades de este sistema se registran.
El acceso no autorizado se investigará a fondo y se informará a las agencias de aplicación de la ley correspondientes.

EOF

sed -e "s/PermitRootLogin yes/PermitRootLogin no/g" /etc/ssh/sshd_config > /etc/ssh/sshd_config.tmp
mv /etc/ssh/sshd_config /etc/ssh/sshd_config.seg
mv /etc/ssh/sshd_config.tmp /etc/ssh/sshd_config



#read




#abrir portas firewall
firewall-cmd --zone=public --permanent --add-port=6600/tcp
firewall-cmd --zone=public --permanent --add-port=80/tcp
firewall-cmd --zone=public --permanent --add-port=443/tcp
firewall-cmd --zone=public --permanent --add-port=5363/tcp
firewall-cmd --zone=public --permanent --add-port=6599/tcp
firewall-cmd --zone=public --permanent --add-port=6599/udp

#mysql exemplo
#firewall-cmd --zone=work --permanent --add-source=10.10.10.254
#firewall-cmd --zone=work --permanent --add-port=3306/tcp
#ver zonas
#sudo firewall-cmd --get-active-zones

service firewalld restart

#read


#desativar crypt
sed -e "s/discard/noauto/g" /etc/crypttab > /etc/crypttab.tmp
mv /etc/crypttab.tmp /etc/crypttab

LUKS=`grep luks /etc/fstab`
if [ "${LUKS}x" != "x" ]
    then
    grep -v luks /etc/fstab > /etc/fstab.tmp
    echo "/dev/mapper/sist /home/sist xfs defaults,noauto,x-systemd.device-timeout=0 0 0"
    mv /etc/fstab.tmp /etc/fstab
    cp ${INST}/monta /etc
fi


#relogio
TIME=""
while [ ${TIME}x != "1x" ] && [ ${TIME}x != "2x" ] &&   [ ${TIME}x != "3x" ]
    do
    clear
    echo
    echo "Ajustar TimeZone para: "
    echo
    echo "[1] Paraguay"
    echo "[2] Brasil"
    echo "[3] UTC"
    read TIME
done
rm -f /etc/localtime
if [ $TIME == 1 ]
    then
    ln -s /usr/share/zoneinfo/America/Asuncion /etc/localtime
fi
if [ $TIME == 2 ]
    then
    ln -s /usr/share/zoneinfo/America/Sao_Paulo /etc/localtime
fi
if [ $TIME == 3 ]
    then
    ln -s /usr/share/zoneinfo/GMT /etc/localtime
fi


systemctl enable chronyd
systemctl start chronyd
mkdir /etc/executaveis

echo "#ajustarr relogio a cada hora">> /etc/crontab
echo "00 * * * * root /etc/executaveis/ajustar.relogio.ntp" >> /etc/crontab

cat << EOF > /etc/executaveis/ajustar.relogio.ntp
#!/bin/bash
service chronyd stop
sleep 3
service chronyd start
sleep 10
/bin/ntpstat
EOF

chmod +x /etc/executaveis/ajustar.relogio.ntp




#downloads

clear
echo
echo
echo "Instalando Downloads do CEC"
echo
echo

cp ${INST}/AtualizaCec/downloads.pwd /etc/httpd
cp ${INST}/AtualizaCec/downloads.conf /etc/httpd/conf.d
mkdir /var/www/html/downloads
sed "s/192.168.12.103/${IP}/g" ${INST}/AtualizaCec/cec.bat > /var/www/html/downloads/cec.bat
cp ${INST}/AtualizaCec/wget.exe /var/www/html/downloads
chown apache.apache /var/www/html/downloads
chkconfig httpd on
service httpd restart

cat /etc/hosts|grep -v server21|grep -v gateway > /etc/hosts.tmp
echo "${IP} server ${HOST} ${HOST}.consoft.com.py">>/etc/hosts.tmp
echo `route -n|grep "UG"|awk '{print $2}'`" gateway gw gateway.consoft.com.py">>/etc/hosts.tmp
mv /etc/hosts /etc/hosts.seg
mv /etc/hosts.tmp /etc/hosts

echo "${HOST}.consoft.com.py">/etc/hostname

clear
echo
echo
echo
echo Remova o Pendrive e tecle algo para continuar ...
echo
read


reboot
