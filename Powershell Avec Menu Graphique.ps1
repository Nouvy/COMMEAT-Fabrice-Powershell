Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# --- CONFIGURATION DE LA FENÊTRE (DESIGN MODERNE) ---
$form = New-Object System.Windows.Forms.Form
$form.Text = "Configuration Serveur"
$form.Size = New-Object System.Drawing.Size(400, 250)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedSingle
$form.MaximizeBox = $false
$form.MinimizeBox = $false
$form.BackColor = [System.Drawing.Color]::FromArgb(32, 32, 32) # Fond sombre moderne

# Police globale
$fontTitre = New-Object System.Drawing.Font("Segoe UI", 14, [System.Drawing.FontStyle]::Bold)
$fontBouton = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Regular)

# --- TITRE DE LA FENÊTRE ---
$labelTitre = New-Object System.Windows.Forms.Label
$labelTitre.Text = "Gestion des Rôles Serveur"
$labelTitre.Font = $fontTitre
$labelTitre.ForeColor = [System.Drawing.Color]::White
$labelTitre.Size = New-Object System.Drawing.Size(360, 40)
$labelTitre.Location = New-Object System.Drawing.Point(20, 20)
$labelTitre.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter
$form.Controls.Add($labelTitre)

# --- BOUTON DHCP ---
$buttonDhcp = New-Object System.Windows.Forms.Button
$buttonDhcp.Text = "Installer & Configurer le DHCP"
$buttonDhcp.Font = $fontBouton
$buttonDhcp.Size = New-Object System.Drawing.Size(340, 45)
$buttonDhcp.Location = New-Object System.Drawing.Point(20, 80)
$buttonDhcp.BackColor = [System.Drawing.Color]::FromArgb(0, 120, 212) # Bleu Windows
$buttonDhcp.ForeColor = [System.Drawing.Color]::White
$buttonDhcp.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$buttonDhcp.FlatAppearance.BorderSize = 0

# Logique DHCP d'origine (Intact)
$buttonDhcp.Add_Click({
    [string]$scopeName = 'IsitechLocal'
    [string]$start = '192.168.31.40'
    [string]$stop = '192.168.31.90'
    [string]$mask = '255.255.255.0'
    [int]$day = 8
    [string]$dns = [Microsoft.VisualBasic.Interaction]::InputBox(
        "Veuillez saisir le serveur DNS", "DHCP", "8.8.8.8"
    )
    [string]$domain = 'isitech.local'
    [string]$router = '192.168.31.254'

    Install-WindowsFeature -Name DHCP -IncludeManagementTools -Restart:$false -Verbose
    Set-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\ServerManager\Roles\12' -Name ConfigurationState -Value 2
    Add-DhcpServerv4Scope -Name $scopeName -StartRange $start -EndRange $stop -SubnetMask $mask -LeaseDuration (New-TimeSpan -Days $day) -State Active
    Set-DhcpServerv4OptionValue -DnsServer $dns -DnsDomain $domain -Router $router
})

# --- BOUTON ACTIVE DIRECTORY ---
$buttonAd = New-Object System.Windows.Forms.Button
$buttonAd.Text = "Installer & Configurer l'AD (Forest)"
$buttonAd.Font = $fontBouton
$buttonAd.Size = New-Object System.Drawing.Size(340, 45)
$buttonAd.Location = New-Object System.Drawing.Point(20, 140)
$buttonAd.BackColor = [System.Drawing.Color]::FromArgb(43, 43, 43) # Gris foncé contrasté
$buttonAd.ForeColor = [System.Drawing.Color]::White
$buttonAd.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$buttonAd.FlatAppearance.BorderSize = 1
$buttonAd.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(65, 65, 65)

# Logique AD d'origine (Intact)
$buttonAd.Add_Click({
    [string]$passwordNonCrypte = [Microsoft.VisualBasic.Interaction]::InputBox(
        "Veuillez saisir le serveur MDP AD", "AD", ""
    )
    $password = ConvertTo-SecureString $passwordNonCrypte -AsPlainText -Force
    Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools -Restart:$false -Verbose
    Install-ADDSForest `
        -DomainName 'isitech.local' `
        -DomainNetbiosName 'ISITECH' `
        -SafeModeAdministratorPassword $password `
        -InstallDns `
        -NoRebootOnCompletion:$false `
        -Force
})

# --- AJOUT DES ÉLÉMENTS ET AFFICHAGE ---
$form.Controls.Add($buttonDhcp)
$form.Controls.Add($buttonAd)

# Affichage propre de la fenêtre
[void]$form.ShowDialog()