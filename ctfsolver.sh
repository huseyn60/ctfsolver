#!/bin/bash

# Rənglər
q="\e[31m" 
y="\e[32m" 
s="\e[0m"  

until [[ $platform == 1 || $platform == 2 || $platform == 3 || $platform == 4 ]]
do
echo -e "Platformanı seçin:
${y}1-TryHackMe
2-Vulnhub
3-HackTheBox${s}

Yadda saxlamadan davam etmək üçün 4 yazın.

${q}1 / 2 / 3 / 4${s} :"

read platform
done

case $platform in
	1)
		qeyd_yeri="/root/TryHackMe/lab"
		;;
	2)
		qeyd_yeri="/root/Vulnhub/lab"
		;;
	3)
		qeyd_yeri="/root/HackTheBox/lab"
		;;
esac

if [[ $platform == 4 ]]; then
	echo -e "[!] ${q}Qeydiyyat qovluğu seçilmədən davam edilir!!!${s}"
else
	echo -e "[?] ${y}Maşının (Hədəfin) adı nədir? :${s}" 
	read masin
	# Maşının adı ilə yeni bir qovluq yarat
	mkdir -p $qeyd_yeri/$masin
	sleep 1
	echo -e "[---!---] ${y}Qovluq yaradıldı:${s} ${q}$qeyd_yeri/$masin${s}"
fi

echo -e "[?] ${y}Hədəfin IP ünvanı nədir?${s} :"
read ip


while true
do
	if ping -q -c 2 -W 1 $ip > /dev/null; then
		echo -e "[*] ${y}Sistem aktivdir və əlçatandır!${s}"
		break
	else
		echo -e "[!] ${q}$ip hələ də qapalıdır və ya arada firewall (təhlükəsizlik divarı) var!${s}"
		sleep 2
	fi
done

if [[ $platform == 4 ]]; then
	echo -e "[---!---] ${y}Yadda saxlamadan ilk 1000 port skan edilir...${s}"
	nmap -Pn -n --top-ports 1000 -T4 $ip -sV
	sleep 2
	echo -e "[---!---] ${y}Hər ehtimala qarşı, bütün portlar skan edilir...${s}"
	nmap -Pn -n -p- -T4 -sV $ip
else
	echo -e "[---!---] ${y}İlk 1000 port skan edilir. Nəticələr bura qeyd olunacaq:${s} ${q}$qeyd_yeri/$masin/Top1000Ports${s}"
	sleep 2
	nmap -Pn -n -T4 --top-ports 1000 -oA $qeyd_yeri/$masin/Top1000Ports $ip -sV
	

	grep " 21/open" $qeyd_yeri/$masin/Top1000Ports.gnmap > /dev/null 
	if [ $? -eq 0 ]; then
		echo -e "[---!---] ${y}Port 21 AÇIQDIR. Anonim giriş yoxlanılır...${s}"
		FTP_Login=`ftp -inv $ip > $qeyd_yeri/$masin/anonymousftplogin.txt <<EOT
			user anonymous asd
			bin
			ls -la
			bye
EOT`
	fi
	
	grep "success" $qeyd_yeri/$masin/anonymousftplogin.txt > /dev/null
	if [ $? -eq 0 ]; then
		echo -e "[---!---] ${q}Anonim FTP Girişi Aşkar Edildi (Anonymous FTP Login)!!!!${s}"
	else
		echo -e "[---!---] ${y}Anonim giriş tapılmadı, mən sadəcə sadə bir scriptəm. Hər ehtimala qarşı özünüz də əllə yoxlayın.${s}"
	fi
	
	
	grep " 80/open" $qeyd_yeri/$masin/Top1000Ports.gnmap > /dev/null
	if [ $? -eq 0 ]; then
		echo -e "[---!---] ${y}Port 80 açıqdır. Dirsearch başladılır...${s} ${q}->> $qeyd_yeri/$masin/dirsearch80.txt${s}"
		dirsearch -u $ip -o $qeyd_yeri/$masin/dirsearch80.txt > /dev/null
	fi
	
	grep " 443/open" $qeyd_yeri/$masin/Top1000Ports.gnmap > /dev/null
	if [ $? -eq 0 ]; then
		echo -e "[---!---] ${y}Port 443 açıkdır. Dirsearch başladılır...${s} ${q}->> $qeyd_yeri/$masin/dirsearch443.txt${s}"
		dirsearch -u https://$ip -o $qeyd_yeri/$masin/dirsearch443.txt > /dev/null
	fi
	
	grep " 8080/open" $qeyd_yeri/$masin/Top1000Ports.gnmap > /dev/null
	if [ $? -eq 0 ]; then
		echo -e "[---!---] ${y}Port 8080 açıqdır. Dirsearch başladılır...${s} ${q}->> $qeyd_yeri/$masin/dirsearch8080.txt${s}"
		dirsearch -u $ip:8080 -o $qeyd_yeri/$masin/dirsearch8080.txt > /dev/null
	fi
	
	echo -e "[---!---] ${y}Hər ehtimala qarşı, bütün portları skan etmək lazımdır!${s}"
	sleep 2
	nmap -Pn -n -p- -T4 -oA $qeyd_yeri/$masin/FullPortScan $ip -sV
	sleep 2
	echo -e "[---!---] ${y}Tam skan bitdi. Nəticələr bura qeyd olundu:${s} ${q}$qeyd_yeri/$masin/FullPortScan${s}"
fi