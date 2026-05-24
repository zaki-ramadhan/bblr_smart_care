param(
  [Parameter(Mandatory = $true)]
  [string]$AccessToken,

  [string]$ProjectId = "bblr-smart-care",

  [string]$SeedFile = "firestore_seed.json"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Convert-ToFirestoreValue {
  param([Parameter(Mandatory = $true)]$Value)

  if ($null -eq $Value) {
    return @{ nullValue = $null }
  }

  if ($Value -is [bool]) {
    return @{ booleanValue = $Value }
  }

  if ($Value -is [int] -or $Value -is [long]) {
    return @{ integerValue = "$Value" }
  }

  if ($Value -is [double] -or $Value -is [decimal]) {
    return @{ doubleValue = [double]$Value }
  }

  if ($Value -is [string]) {
    if ($Value -match '^\d{4}-\d{2}-\d{2}T') {
      return @{ timestampValue = $Value }
    }
    return @{ stringValue = $Value }
  }

  if ($Value -is [System.Collections.IEnumerable] -and -not ($Value -is [string])) {
    $values = @()
    foreach ($item in $Value) {
      $values += ,(Convert-ToFirestoreValue -Value $item)
    }
    return @{ arrayValue = @{ values = $values } }
  }

  $fields = @{}
  foreach ($property in $Value.PSObject.Properties) {
    $fields[$property.Name] = Convert-ToFirestoreValue -Value $property.Value
  }
  return @{ mapValue = @{ fields = $fields } }
}

function Write-FirestoreDocument {
  param(
    [Parameter(Mandatory = $true)][string]$DocumentPath,
    [Parameter(Mandatory = $true)]$ObjectData
  )

  $fields = @{}
  foreach ($property in $ObjectData.PSObject.Properties) {
    if ($property.Name -eq 'id') {
      continue
    }
    $fields[$property.Name] = Convert-ToFirestoreValue -Value $property.Value
  }

  $body = @{ fields = $fields } | ConvertTo-Json -Depth 20
  $url = "https://firestore.googleapis.com/v1/projects/$ProjectId/databases/(default)/documents/$DocumentPath"

  Invoke-RestMethod `
    -Method Patch `
    -Uri $url `
    -Headers @{ Authorization = "Bearer $AccessToken" } `
    -ContentType "application/json" `
    -Body $body | Out-Null
}

$seedPath = Join-Path $PSScriptRoot "..\$SeedFile"
$seed = Get-Content $seedPath -Raw | ConvertFrom-Json

foreach ($user in $seed.users) {
  Write-FirestoreDocument -DocumentPath "users/$($user.id)" -ObjectData $user
}

foreach ($baby in $seed.babies) {
  $babyData = [pscustomobject]@{
    id = $baby.id
    name = $baby.name
    ageDays = $baby.ageDays
    categoryLabel = $baby.categoryLabel
    targetMinGainGram = $baby.targetMinGainGram
    targetMaxGainGram = $baby.targetMaxGainGram
    caregiverIds = $baby.caregiverIds
  }
  Write-FirestoreDocument -DocumentPath "babies/$($baby.id)" -ObjectData $babyData

  foreach ($entry in $baby.weight_entries) {
    $entryData = [pscustomobject]@{
      id = $entry.id
      babyId = $baby.id
      measuredAt = $entry.measuredAt
      weightGram = $entry.weightGram
      note = $entry.note
    }
    Write-FirestoreDocument `
      -DocumentPath "babies/$($baby.id)/weight_entries/$($entry.id)" `
      -ObjectData $entryData
  }

  $reminder = [pscustomobject]@{
    id = $baby.reminder_settings.id
    babyId = $baby.id
    hour = $baby.reminder_settings.hour
    minute = $baby.reminder_settings.minute
    timezone = $baby.reminder_settings.timezone
    enabled = $baby.reminder_settings.enabled
    repeatDaily = $baby.reminder_settings.repeatDaily
  }
  Write-FirestoreDocument `
    -DocumentPath "babies/$($baby.id)/reminder_settings/$($baby.reminder_settings.id)" `
    -ObjectData $reminder

  foreach ($alert in $baby.alerts) {
    $alertData = [pscustomobject]@{
      id = $alert.id
      title = $alert.title
      message = $alert.message
      severity = $alert.severity
      resolved = $alert.resolved
      createdAt = $alert.createdAt
    }
    Write-FirestoreDocument `
      -DocumentPath "babies/$($baby.id)/alerts/$($alert.id)" `
      -ObjectData $alertData
  }

  foreach ($notification in $baby.notification_inbox) {
    $notificationData = [pscustomobject]@{
      id = $notification.id
      title = $notification.title
      message = $notification.message
      channel = $notification.channel
      unread = $notification.unread
      createdAt = $notification.createdAt
    }
    Write-FirestoreDocument `
      -DocumentPath "babies/$($baby.id)/notification_inbox/$($notification.id)" `
      -ObjectData $notificationData
  }
}
