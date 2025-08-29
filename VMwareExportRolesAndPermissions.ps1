# Load VMware PowerCLI module
Import-Module VMware.PowerCLI

# Disable certificate check (optional)
Set-PowerCLIConfiguration -InvalidCertificateAction Ignore -Confirm:$false

# Prompt for vCenter info and credentials
$vcenter = "demucsvcsa01.demuc01.zeiss.org"
$credential = Get-Credential -Message "Enter credentials for vCenter"

# Connect to vCenter
Connect-VIServer -Server $vcenter -Credential $credential

# Get all permissions
$permissions = Get-VIPermission

# Create array to hold results
$userRights = @()

# Loop through each permission
foreach ($perm in $permissions) {
    $user = $perm.Principal
    $role = $perm.Role
    $entity = $perm.Entity
    $propagate = $perm.Propagate

    # Get privileges assigned to the role
    $privileges = Get-VIPrivilege -Role $role -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Id

    # Create a record
    $userRights += [PSCustomObject]@{
        User         = $user
        Role         = $role
        Entity       = $entity.Name
        EntityType   = $entity.GetType().Name
        Propagates   = $propagate
        Privileges   = ($privileges -join ', ')
    }
}

# Export to CSV
$outputPath = "C:\temp\VMware_User_Roles_and_Privileges.csv"
$userRights | Sort-Object User | Export-Csv -Path $outputPath -NoTypeInformation

Write-Host "`nReport saved to: $outputPath" -ForegroundColor Green

# Disconnect from vCenter
Disconnect-VIServer -Server $vcenter -Confirm:$false
 