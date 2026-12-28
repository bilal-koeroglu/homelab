# debian01: Mein erster Debian-Server

[Zurück zur Übersicht](README.md)

## Ziel

Ich wollte einen eigenen Linux-Server aufbauen, der ohne grafische Oberfläche läuft, den ich von meinem PC aus verwalten kann und der einen Dienst im Heimnetz bereitstellt.

## Das System

| Komponente | Details |
|---|---|
| Betriebssystem | Debian 13 |
| Plattform | VM auf Proxmox VE |
| Ressourcen | 1 Kern, 1 GB RAM, 10 GB Festplatte |
| Netzwerk | Bridge `vmbr0`, 192.168.178.57 |
| Dienste | SSH, nginx, Samba |

## Umsetzung

**System und Benutzer:** Nach der Installation habe ich Debian aktualisiert und meinen Benutzer in die Gruppe `sudo` aufgenommen.

```bash
apt update && apt upgrade -y
apt install sudo -y
usermod -aG sudo bilal
```

**Verwaltung:** Ich verbinde mich per SSH aus der Windows PowerShell und brauche die Konsole in Proxmox dafür nicht mehr.

```powershell
ssh bilal@192.168.178.57
```

**SSH-Schlüssel:** Ich habe auf meinem PC ein Schlüsselpaar erzeugt und den öffentlichen Schlüssel auf dem Server in `~/.ssh/authorized_keys` eingetragen. Der private Schlüssel ist mit einer Passphrase geschützt.

```powershell
ssh-keygen -t ed25519
```

```bash
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys
```

**Passwort-Anmeldung abgeschaltet:** In `/etc/ssh/sshd_config.d/10-kein-passwort.conf` habe ich die SSH-Anmeldung per Passwort ausgeschaltet.

```
PasswordAuthentication no
```

```bash
sudo sshd -t
sudo systemctl reload ssh
```

Danach habe ich beides getestet. Mit Schlüssel komme ich rein, ohne Schlüssel lehnt der Server die Verbindung ab.

**Feste IP:** Im Router habe ich eine DHCP-Reservierung angelegt, damit der Server immer dieselbe Adresse bekommt.

**Webserver:** Ich habe nginx installiert und die Standardseite durch eine eigene ersetzt.

```bash
sudo apt install nginx -y
echo "<h1>Hallo von debian01</h1>" | sudo tee /var/www/html/index.html
```

Danach habe ich mit `systemctl status nginx` geprüft, ob der Dienst läuft. Die Seite ist im Heimnetz unter `http://192.168.178.57` erreichbar.

**Samba-Freigabe:** Ich habe Samba installiert und den Ordner `/srv/freigabe` für meinen Windows-PC freigegeben. Nur mein Benutzer hat Zugriff.

```
[freigabe]
   path = /srv/freigabe
   valid users = bilal
   read only = no
```

Getestet habe ich die Freigabe mit einer Textdatei. Ich habe sie im Windows-Explorer angelegt und danach auf dem Server gefunden.

**Snapshots:** Nach der Einrichtung des Webservers habe ich in Proxmox zwei Snapshots der VM erstellt.

**Backup:** Ich habe die VM zusätzlich auf einen USB-Stick gesichert. Wie ich die Rücksicherung getestet habe, steht in der [Übersicht](README.md#datensicherung).

## Entscheidungen

### Eigener Benutzer mit sudo statt root

So mache ich nicht versehentlich etwas kaputt. Adminrechte hole ich mir nur für die Befehle, die sie wirklich brauchen.

### SSH-Schlüssel statt Passwort

Ein Passwort kann leichter geknackt werden als ein Schlüssel. Mit dem Schlüssel kann sich nur anmelden, wer den privaten Teil hat, und der bleibt auf meinem PC.

### Eigene Datei statt Änderung an der sshd_config

Die Originaldatei bleibt unverändert, und ich sehe sofort, was ich selbst eingestellt habe.

### Feste IP im Router statt in Debian

Der Router vergibt die Adressen in meinem Netz. Mit der Reservierung bleibt alles an einer Stelle, und keine Adresse wird doppelt vergeben.

### nginx als erster Dienst

Ein Webserver stellt eine Webseite bereit. Damit konnte ich direkt im Browser testen, ob der Server von anderen Geräten aus erreichbar ist.

### Samba-Freigabe für den Zugriff aus Windows

So kann ich vom Windows-Explorer aus direkt auf Dateien in der VM zugreifen, ohne mich vorher per SSH zu verbinden.

## Probleme und Lösungen

| Problem | Ursache | Lösung |
|---|---|---|
| `Login incorrect` | Vermutlich Befehl statt Benutzername am Login-Prompt eingegeben | Zuerst mit dem Benutzernamen anmelden |
| `Unit ngninx.service could not be found` | Tippfehler im Dienstnamen | `systemctl status nginx` |
| Passwort wird bei SSH als falsch abgelehnt | Mit Proxmox (.10) statt `debian01` (.57) verbunden, dort gibt es den Benutzer nicht | Richtige IP-Adresse verwendet |
| nano meldet „Fehler beim Schreiben“ | Tippfehler im Pfad, `config.de` statt `config.d` | Pfad korrigiert |
| Datei wirkt auf dem Server leer | Windows hat die Endung ausgeblendet, die Datei hieß `.txt.txt` | Mit `ls -l` den richtigen Namen nachgesehen |

## Was ich gelernt habe

- Eine Bridge arbeitet wie ein virtueller Switch. Über `vmbr0` hängt die VM wie ein eigenes Gerät im Heimnetz.
- amd64 ist die 64-Bit-Architektur für AMD- und Intel-Prozessoren.
- Der private Schlüssel unterschreibt, der öffentliche prüft. Deshalb darf der öffentliche auf den Server.
- Rechte berechnen mit 4 (lesen), 2 (schreiben) und 1 (ausführen). `600` heißt, nur ich darf die Datei lesen und ändern.
- Beim Ändern von SSH eine Verbindung offen lassen, damit ich mich nicht aussperre.
- Fehlermeldungen genau lesen. Bei nginx stand der Tippfehler direkt in der Meldung.
