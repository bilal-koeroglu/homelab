# Homelab

Mein privates Testlabor. Hier baue ich Schritt für Schritt eine kleine Serverumgebung auf und dokumentiere, was ich gemacht habe, warum und welche Probleme dabei aufgetreten sind.

**Stand:** Dezember 2026, Etappe 1 läuft

## Überblick

```mermaid
graph TD
    Internet --- Router["Router<br/>192.168.178.1"]
    Router ---|LAN| PVE["Proxmox VE<br/>192.168.178.10"]
    Router -.-|WLAN| Laptop["Laptop<br/>Verwaltung im Browser"]
    PVE -.- DC["Domänencontroller (geplant)<br/>192.168.178.11"]
    PVE -.- DEB["Debian-VM (geplant)<br/>192.168.178.12"]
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
| Domänencontroller | 192.168.178.11 | geplant |
| Debian-VM | 192.168.178.12 | geplant |

## Entscheidungen

### Proxmox direkt auf der Hardware statt VMs unter Windows

Ein Typ-1-Hypervisor braucht selbst wenig RAM. Bei 8 GB bleibt so mehr für die VMs übrig.

### ext4 mit LVM statt ZFS

ZFS bietet mehr Funktionen, braucht aber mehr Arbeitsspeicher.

### Feste IP außerhalb des DHCP-Bereichs

Der Server ist immer unter derselben Adresse erreichbar, und es entsteht kein IP-Adresskonflikt.

### LAN statt WLAN

Die VMs hängen über die Bridge `vmbr0` im Netz und haben eigene MAC-Adressen. Über WLAN funktioniert das normalerweise nicht.

### No-Subscription-Repository

Für ein Testlabor ausreichend. Produktiv würde ich das Enterprise-Repository nehmen, weil die Pakete dort länger getestet sind und es Support gibt.

## Probleme und Lösungen

| Problem | Ursache | Lösung |
|---|---|---|
| Aktualisieren der Paketdatenbank schlägt fehl | Das voreingestellte Enterprise-Repository braucht ein Abo | Enterprise-Quellen deaktiviert, No-Subscription hinzugefügt |
| Weboberfläche nicht erreichbar | Port in der Adresse fehlte | Aufruf über `https://<IP>:8006` |

## Fahrplan

- [x] Proxmox VE installieren und aktualisieren
- [ ] Debian-VM mit SSH-Login per Schlüssel
- [ ] Backup erstellen und Rücksicherung testen
- [ ] Active Directory und PowerShell-Skripte
- [ ] Netzwerk mit OPNsense, VLANs und WireGuard
- [ ] Azure und Entra ID
- [ ] Automatisierung mit Docker und Ansible
