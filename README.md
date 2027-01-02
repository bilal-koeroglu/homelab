# Homelab

Mein privates Testlabor. Hier baue ich Schritt für Schritt eine kleine Serverumgebung auf und dokumentiere, was ich gemacht habe, warum und welche Probleme dabei aufgetreten sind.

**Stand:** Januar 2027, Etappe 2 läuft

## Überblick

```mermaid
graph TD
    Internet --- Router["Router<br/>192.168.178.1"]
    Router ---|LAN| PVE["Proxmox VE<br/>192.168.178.10"]
    Router -.-|WLAN| Laptop["Laptop<br/>Verwaltung im Browser"]
    PVE --- DEB["debian01 (Debian 13, nginx, Samba)<br/>192.168.178.57"]
    PVE --- DC["dc01 (Windows Server 2025, AD, DNS)<br/>192.168.178.11"]
    Router ---|LAN| PC["Mein PC<br/>Hyper-V"]
    PC --- CL["client01 (Windows 11)<br/>Mitglied in lab.internal"]
```

## Hardware

| Komponente | Ausstattung |
|---|---|
| Gerät | Mini-PC |
| CPU | Intel Core i3-6100T (2 Kerne, 4 Threads) |
| RAM | 8 GB |
| Speicher | 112 GB SSD |

## Netzwerk

| System | IP-Adresse | Status |
|---|---|---|
| Router / Gateway / DNS | 192.168.178.1 | in Betrieb |
| Proxmox VE | 192.168.178.10 | in Betrieb |
| debian01 | 192.168.178.57 | in Betrieb |
| dc01 | 192.168.178.11 | in Betrieb |
| client01 | per DHCP | bei Bedarf |

## Virtuelle Maschinen

### debian01

| Eigenschaft | Wert |
|---|---|
| Betriebssystem | Debian 13 |
| CPU / RAM / Festplatte | 1 Kern / 1 GB / 10 GB |
| Netzwerk | Bridge `vmbr0`, feste IP über den Router |
| Dienste | SSH, nginx, Samba |

Umsetzung, Entscheidungen und Probleme: [debian01.md](debian01.md)

### dc01

| Eigenschaft | Wert |
|---|---|
| Betriebssystem | Windows Server 2025 (Testversion) |
| CPU / RAM / Festplatte | 2 Kerne / 4 GB / 35 GB |
| Netzwerk | Bridge `vmbr0`, feste IP in Windows |
| Rollen | Active Directory, DNS, Dateifreigabe |
| Domäne | `lab.internal` |
| Skript | [Benutzer aus einer CSV-Liste anlegen](skripte/benutzer-anlegen.ps1) |

Umsetzung, Entscheidungen und Probleme: [dc01.md](dc01.md)

### client01

| Eigenschaft | Wert |
|---|---|
| Betriebssystem | Windows 11 Enterprise (Testversion) |
| CPU / RAM / Festplatte | 2 Kerne / 4 GB / 64 GB |
| Plattform | Hyper-V auf meinem eigenen PC |
| Aufgabe | Gruppenrichtlinien und Anmeldung testen |

Umsetzung, Entscheidungen und Probleme: [client01.md](client01.md)

## Datensicherung

Backups liegen auf einem USB-Stick, getrennt von der SSD des Servers. Den Stick habe ich mit ext4 formatiert und in Proxmox als Speicher nur für Backups eingerichtet.

Die Rücksicherung habe ich getestet. Dafür habe ich das Backup von `debian01` als zweite VM mit neuer MAC-Adresse wiederhergestellt und geprüft, ob die Webseite erreichbar ist. Danach habe ich die Test-VM wieder entfernt.

| Eigenschaft | Wert |
|---|---|
| Modus | Snapshot, die VM läuft weiter |
| Komprimierung | ZSTD |
| Größe | 1,16 GB bei 10 GB Festplatte |
| Dauer | 23 Sekunden |

## Entscheidungen

### Proxmox direkt auf der Hardware statt VMs unter Windows

Ein Typ-1-Hypervisor braucht selbst wenig RAM. Bei 8 GB bleibt so mehr für die VMs übrig.

### ext4 mit LVM statt ZFS

ZFS bietet mehr Funktionen, braucht aber mehr Arbeitsspeicher.

### Feste IP-Adressen

Proxmox und `dc01` haben eine statische IP außerhalb des DHCP-Bereichs. `debian01` bekommt vom Router immer dieselbe Adresse. So sind alle immer erreichbar, und es entsteht kein IP-Adresskonflikt.

### LAN statt WLAN

Die VMs hängen über die Bridge `vmbr0` im Netz und haben eigene MAC-Adressen. Über WLAN funktioniert das normalerweise nicht.

### Backup zusätzlich zu Snapshots

Snapshots liegen auf derselben SSD wie die VM. Geht die SSD kaputt, sind sie auch weg.

### No-Subscription-Repository

Für ein Testlabor ausreichend. Produktiv würde ich das Enterprise-Repository nehmen, weil die Pakete dort länger getestet sind und es Support gibt.

## Probleme und Lösungen

| Problem | Ursache | Lösung |
|---|---|---|
| Aktualisieren der Paketdatenbank schlägt fehl | Das voreingestellte Enterprise-Repository braucht ein Abo | Enterprise-Quellen deaktiviert, No-Subscription hinzugefügt |
| Weboberfläche nicht erreichbar | Port in der Adresse fehlte | Aufruf über `https://<IP>:8006` |

## Fahrplan

- [x] Proxmox VE installieren und aktualisieren
- [x] Debian-VM mit SSH-Zugang und Webserver
- [x] SSH-Login per Schlüssel
- [x] SSH-Anmeldung per Passwort abgeschaltet
- [x] Backup erstellt und Rücksicherung getestet
- [x] Samba-Freigabe für Windows-Clients
- [x] Domänencontroller mit Active Directory und DNS
- [x] Benutzer und Gruppen, von Hand und mit PowerShell
- [x] Erste Gruppenrichtlinie
- [x] Windows-Client in der Domäne
- [x] Freigabe mit Rechten über Gruppen
- [ ] Netzlaufwerk per Gruppenrichtlinie
- [ ] Azure und Entra ID
- [ ] Netzwerk mit OPNsense, VLANs und WireGuard
- [ ] Automatisierung mit Docker und Ansible

## Verlauf

| Datum | Was ist passiert |
|---|---|
| 24.12.2026 | Proxmox VE installiert und aktualisiert |
| 25.12.2026 | Debian-Server mit SSH und nginx aufgebaut |
| 26.12.2026 | SSH-Login per Schlüssel eingerichtet |
| 27.12.2026 | SSH-Anmeldung per Passwort abgeschaltet, Backup und Rücksicherung getestet |
| 28.12.2026 | Samba-Freigabe für Windows eingerichtet, Etappe 1 abgeschlossen |
| 29.12.2026 | Windows Server 2025 als VM installiert |
| 30.12.2026 | Domäne `lab.internal` aufgebaut |
| 31.12.2026 | OUs, Benutzer und Gruppe angelegt, erstes PowerShell-Skript geschrieben |
| 01.01.2027 | Erste Gruppenrichtlinie angelegt und geprüft, Windows-Client vorbereitet |
| 02.01.2027 | Windows-Client in die Domäne aufgenommen, Gruppenrichtlinie getestet, Freigabe für die Buchhaltung eingerichtet |
