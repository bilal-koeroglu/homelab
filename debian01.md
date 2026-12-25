# debian01: Debian-Server mit SSH und nginx

Mein erster eigener Linux-Server im Homelab. Debian 13 läuft als virtuelle Maschine auf Proxmox, wird per SSH verwaltet und stellt mit nginx eine Webseite im Heimnetz bereit.

[Zurück zur Übersicht](README.md)

## Übersicht

| Komponente | Details |
|---|---|
| Betriebssystem | Debian 13 (VM auf Proxmox VE) |
| Hostname | `debian01` |
| Ressourcen | 1 Kern, 1 GB RAM, 10 GB Festplatte |
| Netzwerk | Bridge `vmbr0`, feste IPv4-Adresse per DHCP-Reservierung im Router |
| Verwaltung | SSH aus der Windows PowerShell |
| Webserver | nginx |

`<benutzer>` und `<server-ip>` sind Platzhalter und müssen durch eigene Werte ersetzt werden.

## Einrichtung

### 1. System aktualisieren und sudo einrichten

Als `root`:

```bash
apt update && apt upgrade -y
apt install sudo -y
usermod -aG sudo <benutzer>
```

Nach erneuter Anmeldung als normaler Benutzer testen. Die Ausgabe muss `root` sein:

```bash
sudo whoami
```

### 2. Per SSH verbinden

IP-Adresse auf dem Server anzeigen:

```bash
ip a
```

Vom PC aus verbinden:

```powershell
ssh <benutzer>@<server-ip>
```

### 3. Feste IP-Adresse vergeben

Im Router ist eingestellt, dass der Server immer dieselbe IPv4-Adresse bekommt. Der Server bezieht sie weiterhin per DHCP, an der VM selbst ist keine Änderung nötig.

### 4. nginx installieren

```bash
sudo apt install nginx -y
systemctl status nginx
```

Der Dienst muss als `active (running)` und `enabled` angezeigt werden.

### 5. Eigene Startseite anlegen

```bash
echo "<h1>Hallo von debian01</h1>" | sudo tee /var/www/html/index.html
```

Die Seite ist danach im Heimnetz unter `http://<server-ip>` erreichbar.

## Fehler und Lösungen

| Fehler | Ursache | Lösung |
|---|---|---|
| `Login incorrect` | Vermutlich Befehl statt Benutzername am Login-Prompt eingegeben | Zuerst mit dem Benutzernamen anmelden |
| `Unit ngninx.service could not be found` | Tippfehler im Dienstnamen | `systemctl status nginx` |

## Nächste Schritte

- [ ] SSH-Anmeldung mit Schlüssel statt Passwort
- [ ] Samba-Freigabe für Windows-Clients
