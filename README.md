# CTF Enumeration & Recon Automation Script

Bu skript, CTF (TryHackMe, HackTheBox, Vulnhub) platformalarında vaxt itkisinin qarşısını almaq və kəşfiyyat (reconnaissance/enumeration) mərhələsini avtomatlaşdırmaq üçün Bash dilində yazılmışdır.



- **Platforma Seçimi:** Platformaya uyğun olaraq `/root/` altında avtomatik qovluq strukturu yaradır.
- **Host Alive Kontrolü:** Hədəf maşının aktiv olub-olmadığını `ping` ilə yoxlayır.
- **Ağıllı Nmap Skanı:** İlk öncə top 1000 portu skan edir və nəticələri `.gnmap`, `.nmap` və `.xml` formatlarında qeyd edir. Arxa planda isə tam port skanını (`-p-`) başladır.
- **Avtomatik FTP Anonim Giriş Yoxlanışı:** Əgər 21-ci port açıqdırsa, avtomatik `anonymous` girişi sınayır və nəticəni fayla yazır.
- **Web Directory Busting:** Port 80, 443 və 8080 açıq olduqda avtomatik olaraq `dirsearch` alətini işə salır.


Skriptin tam funksional işləməsi üçün sisteminizdə aşağıdakı alətlərin quraşdırılması lazımdır:
- Nmap
- Dirsearch
- FTP Client

Quraşdırmaq üçün:
```bash
sudo apt update && sudo apt install nmap dirsearch ftp -y
