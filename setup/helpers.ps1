properties {
	$DotfilesPath = Split-Path -Path $PSScriptRoot -Parent
}

function Invoke-TaskAsAdmin($BuildFile, $TaskName) {
  $command = @(
    "-Command",
    "Invoke-psake",
    "-buildFile", "$BuildFile",
    "-taskList", "$TaskName"
  )
  Start-Process -Wait -Passthru -Verb runas -FilePath "pwsh" -WorkingDirectory . -ArgumentList $command
}

function Test-IsAdmin() {
	$Identity = [System.Security.Principal.WindowsIdentity]::GetCurrent()
	$Principal = (New-Object System.Security.Principal.WindowsPrincipal($Identity))
	$Principal.IsInRole("Administrators")
}


function Test-ModuleInstalled($Name) {
	$Module = Get-Module -Name $Name -ListAvailable
	return [bool]$Module
}

function New-Hardlink($LinkPath, $TargetPath) {
	$Link = Resolve-Path $LinkPath
	$Target = Resolve-Path $TargetPath

	if (Test-Path -Path $Link) {
		$FileName = Split-Path $Link -Leaf
		Rename-Item $Link -NewName "$FileName.orig"
	}

	Exec { cmd /c mklink /H "$($Link.Path)" "$($Target.Path)" }
}

function New-StartupShortcut($TargetPath) {
	$Startup = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\Startup"

	$WshShell = New-Object -ComObject WScript.Shell

	$Shortcut = $WshShell.CreateShortcut("$Startup\$($TargetPath.Name).lnk")
	$Shortcut.TargetPath = "$($TargetPath)"
	$Shortcut.Save()
}

function Invoke-InventoryParser($InventoryContents) {
  $Inventory = @{}
  $CurrentGroupName = ""
  $CurrentGroup = New-Object System.Collections.ArrayList
  foreach($Line in $InventoryContents) {
    if ($Line -eq "") { continue }
    elseif ($Line -match "^([\w]+)\]") {
      # Starting a new group
      if ($CurrentGroup.Count -ne 0) {
        $Inventory[$CurrentGroupName] = $CurrentGroup
      }
      $CurrentGroupName = $matches[1]
      $CurrentGroup = New-Object System.Collections.ArrayList
    }
    else {
      $Line -match '^([\w\.]+)'
      $PackageId = $Matches[1]
      $Category = "all"
      if ($Line -match '(?<key>[\w]+)=(?<val>[\w]+)') {
        # Assume the only key is category for now
        $Category = $Matches.val
      }
      $CurrentGroup.Add([pscustomobject]@{id=$PackageId; Category=$Category})
    }
  }
  $Inventory
}
