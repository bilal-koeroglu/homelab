# Liest eine CSV-Liste ein und legt daraus AD-Benutzer an
$liste = Import-Csv -Path C:\Skripte\benutzer.csv -Delimiter ";"
$kennwort = Read-Host "Startkennwort" -AsSecureString

foreach ($person in $liste) {
    $name   = $person.Vorname + " " + $person.Nachname
    $login  = ($person.Vorname.Substring(0,1) + "." + $person.Nachname).ToLower()
    $gruppe = $person.Gruppe.Trim()

    if (Get-ADUser -Filter "SamAccountName -eq '$login'") {
        Write-Host "$login gibt es schon, wird übersprungen"
        continue
    }

    if (-not (Get-ADGroup -Filter "Name -eq '$gruppe'")) {
        Write-Host "Fehler bei $name, Gruppe $gruppe gibt es nicht" -ForegroundColor Red
        continue
    }

    try {
        New-ADUser -Name $name -GivenName $person.Vorname -Surname $person.Nachname -SamAccountName $login -UserPrincipalName "$login@lab.internal" -Path "OU=Benutzer,OU=Firma,DC=lab,DC=internal" -AccountPassword $kennwort -ChangePasswordAtLogon $true -Enabled $true -ErrorAction Stop
        Add-ADGroupMember -Identity $gruppe -Members $login -ErrorAction Stop

        Write-Host "$name wurde als $login angelegt" -ForegroundColor Green
    }
    catch {
        Write-Host "Fehler bei $name" -ForegroundColor Red
        Write-Host $_.Exception.Message
    }
}
