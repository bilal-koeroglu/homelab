# client01: Windows-Client in der Domäne

[Zurück zur Übersicht](README.md)

## Ziel

Ich wollte testen, ob meine Gruppenrichtlinie bei einem Benutzer wirklich ankommt. Dafür brauchte ich einen Windows-PC in der Domäne `lab.internal`.

## Das System

| Komponente | Details |
|---|---|
| Betriebssystem | Windows 11 Enterprise (Testversion, 90 Tage) |
| Plattform | VM unter Hyper-V auf meinem eigenen PC, Generation 2 mit TPM |
| Ressourcen | 2 Kerne, 4 GB RAM, 64 GB Festplatte (dynamisch) |
| Netzwerk | externer Switch, IP per DHCP |
| DNS-Server | 192.168.178.11 (`dc01`) |
| Ordner im AD | `Firma/Computer` |

## Umsetzung

**DNS:** Der Client muss `dc01` als DNS-Server benutzen. Der Router kennt `lab.internal` nicht, und ohne den richtigen DNS-Server findet der Client den Domänencontroller nicht.

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 192.168.178.11
nslookup lab.internal
```

**Beitritt:** Umbenennen und Beitreten gehen in einem Schritt. Das Kennwort wird dabei abgefragt und steht nicht im Befehl.

```powershell
Add-Computer -DomainName "lab.internal" -NewName "client01" -Credential "LAB\Administrator" -Restart
```

**Eigene OU:** Neue PCs landen im Container `Computers`, an den man keine Gruppenrichtlinie hängen kann. Deshalb habe ich die OU `Computer` angelegt und den Client dorthin verschoben.

```powershell
New-ADOrganizationalUnit -Name "Computer" -Path "OU=Firma,DC=lab,DC=internal"
Get-ADComputer -Identity client01 | Move-ADObject -TargetPath "OU=Computer,OU=Firma,DC=lab,DC=internal"
```

**Test:** Ich habe mich als Max Mustermann angemeldet. Systemsteuerung und Einstellungen sind gesperrt, und `gpresult /r` zeigt die Gruppenrichtlinie als angewendet.

## Entscheidungen

### Hyper-V auf meinem PC statt Proxmox

Auf dem Mini-PC waren nur noch 1,8 GB RAM und rund 20 GB Speicher frei. Das reicht für Windows 11 nicht.

### Externer Switch

Nur damit ist die VM direkt im Heimnetz und erreicht `dc01` auf dem Mini-PC.

## Probleme und Lösungen

| Problem | Ursache | Lösung |
|---|---|---|
| `lab.internal` wird nicht gefunden, obwohl der DNS-Server umgestellt ist | Der Router meldet sich zusätzlich über IPv6 als DNS-Server, und Windows hat ihn gefragt | IPv6 auf der Netzwerkkarte des Clients ausgeschaltet. Für das Lab reicht das, in einer Firma würde man DNS über IPv6 richtig verteilen |
| VM startet sehr langsam | Die virtuelle Festplatte lag auf einer HDD | Mit `Move-VMStorage` auf ein anderes Laufwerk verschoben |

## Was ich gelernt habe

- Findet ein Client die Domäne nicht, prüfe ich zuerst DNS.
- Ein lokales Konto gilt nur auf diesem PC. Für den Beitritt braucht man ein Konto aus der Domäne.
- Auch Computer haben im Active Directory ein eigenes Konto.
- Die Modellierung berechnet, welche Gruppenrichtlinien ankommen würden. `gpresult` zeigt, welche wirklich angekommen sind.
