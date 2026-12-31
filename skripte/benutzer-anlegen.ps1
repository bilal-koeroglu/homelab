# Liest eine CSV-Liste ein und legt daraus AD-Benutzer an
$liste = Import-Csv -Path C:\Skripte\benutzer.csv -Delimiter ";"
$kennwort = Read-Host "Startkennwort" -AsSecureString

foreach ($person in $liste) {
    $name  = $person.Vorname + " " + $person.Nachname
    $login = ($person.Vorname.Substring(0,1) + "." + $person.Nachname).ToLower()

    New-ADUser -Name $name -GivenName $person.Vorname -Surname $person.Nachname -SamAccountName $login -UserPrincipalName "$login@lab.internal" -Path "OU=Benutzer,OU=Firma,DC=lab,DC=internal" -AccountPassword $kennwort -ChangePasswordAtLogon $true -Enabled $true
    Add-ADGroupMember -Identity $person.Gruppe.Trim() -Members $login

    Write-Host "$name wurde als $login angelegt"
}
