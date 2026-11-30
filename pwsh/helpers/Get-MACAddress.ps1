function Get-MACAddress {
  <#
  .SYNOPSIS
  Gets the MAC address for a specified IP address

  .PARAMETER IPAddress
  The IP address to retrieve the MAC address for

  .PARAMETER NoPing
  If the MAC address can't be found in the ARP cache, don't ping the address
  #>
  [CmdletBinding()]
  param(
    [Parameter(Mandatory, Position=0)]
    [string] $IPAddress,
    [Parameter()]
    [switch] $NoPing
  )

  $Neighbor = Get-NetNeighbor -IPAddress $IPAddress -ErrorAction SilentlyContinue

  if ((-not $Neighbor) -and (-not $NoPing)) {
    Test-NetConnection -ComputerName $IPAddress -InformationLevel Quiet
    $Neighbor = Get-NetNeighbor -IPAddress $IPAddress -ErrorAction SilentlyContinue
  }

  return $Neighbor.LinkLayerAddress

}

