# Asterhall Circuits : charge ce mod en premier / loads this mod first.
#
# FR - Seul fichier modifié : Binaries\SETTINGS\GCMODSETTINGS.MXML. Le mod passe à la
#      fin de la liste, avec le plus grand numéro : c'est lui que le jeu lit en premier.
#      Les autres mods gardent leur ordre entre eux et restent activés ou désactivés.
#      Une copie datée du fichier est faite avant chaque changement.
# EN - Only file changed: Binaries\SETTINGS\GCMODSETTINGS.MXML. The mod moves to the end
#      of the list, with the highest number: the game reads that one first. The other
#      mods keep their order and stay on or off. A dated copy is made before each change.

$ErrorActionPreference = 'Stop'
$fr = [Globalization.CultureInfo]::CurrentUICulture.TwoLetterISOLanguageName -eq 'fr'
function T($french, $english) { if ($fr) { $french } else { $english } }
function Stop-With($message) { throw [InvalidOperationException]::new($message) }

$marker = 'MODELS\CUSTOM\CG_LOGIQUE\U_CG_ET_PLACEMENT.SCENE.MBIN'.Replace('\', [IO.Path]::DirectorySeparatorChar)
$utf8 = [Text.UTF8Encoding]::new($false, $true)

function Get-Under($base, [string[]]$parts) {
    foreach ($part in $parts) { $base = [IO.Path]::Combine($base, $part) }
    $base
}

function Test-Game($folder) { [IO.Directory]::Exists((Get-Under $folder 'GAMEDATA', 'MODS')) }

function Assert-GameClosed {
    if (Get-Process -Name 'NMS' -ErrorAction SilentlyContinue) {
        Stop-With (T "No Man's Sky est ouvert. Ferme le jeu, puis relance ce script." "No Man's Sky is running. Close the game, then run this script again.")
    }
}

# Le script est normalement dans GAMEDATA\MODS\<mod> : le jeu se trouve en remontant.
function Find-Game {
    $folder = $PSScriptRoot
    while ($folder) {
        if (Test-Game $folder) { return $folder }
        $folder = [IO.Path]::GetDirectoryName($folder)
    }
    $steam = foreach ($key in 'HKCU:\Software\Valve\Steam', 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam') {
        $values = Get-ItemProperty -Path $key -ErrorAction SilentlyContinue
        if ($values) { $values.SteamPath; $values.InstallPath }
    }
    foreach ($root in @($steam | Where-Object { $_ })) {
        $libraries = @($root)
        $list = Get-Under $root 'steamapps', 'libraryfolders.vdf'
        if ([IO.File]::Exists($list)) {
            $libraries += [regex]::Matches([IO.File]::ReadAllText($list), '"path"\s+"([^"]+)"') |
                ForEach-Object { $_.Groups[1].Value.Replace('\\', '\') }
        }
        foreach ($library in $libraries) {
            $game = Get-Under $library 'steamapps', 'common', "No Man's Sky"
            if (Test-Game $game) { return $game }
        }
    }
    Stop-With (T "Je ne trouve pas le dossier du jeu. Lance ce script depuis le dossier du mod, dans GAMEDATA\MODS." "The game folder was not found. Run this script from the mod's folder, in GAMEDATA\MODS.")
}

# Le mod se reconnaît à ses fichiers, même si son dossier a été renommé.
function Find-Mod($game) {
    $found = @([IO.Directory]::GetDirectories((Get-Under $game 'GAMEDATA', 'MODS')) |
        Where-Object { [IO.File]::Exists([IO.Path]::Combine($_, $marker)) } |
        ForEach-Object { [IO.Path]::GetFileName($_) })
    if ($found.Count -eq 0) {
        Stop-With (T "Le mod n'est pas installé dans GAMEDATA\MODS. Installe-le d'abord." "The mod is not installed in GAMEDATA\MODS. Install it first.")
    }
    if ($found.Count -gt 1) {
        Stop-With ((T "Le mod est installé en double. N'en garde qu'un :" "The mod is installed more than once. Keep only one:") + ' ' + ($found -join ' ; '))
    }
    $found[0]
}

# Découpe le fichier : début, une fiche par mod, fin. Tout doit être reconnu, sinon on ne touche à rien.
function Read-List([string]$text) {
    $entry = '\t\t<Property name="Data" value="GcModSettingsInfo" _index="\d+">\r?\n(?:\t\t\t[^\r\n]*\r?\n)+\t\t</Property>\r?\n'
    $whole = [regex]::Match($text, "\A(\uFEFF?<\?xml[^\r\n]*\r?\n<Data template=`"GcModSettings`">\r?\n\t<Property name=`"DisableAllMods`" value=`"\w+`" />\r?\n\t<Property name=`"Data`">\r?\n)((?:$entry)+)(\t</Property>\r?\n</Data>\s*)\z")
    if (-not $whole.Success) { return $null }
    $mods = @(foreach ($m in [regex]::Matches($whole.Groups[2].Value, $entry)) {
            $name = [regex]::Matches($m.Value, '(?m)^\t\t\t<Property name="Name" value="([^"]*)" />')
            $number = [regex]::Matches($m.Value, '(?m)^\t\t\t<Property name="ModPriority" value="(\d{1,9})" />')
            $on = [regex]::Matches($m.Value, '(?m)^\t\t\t<Property name="Enabled" value="(true|false)" />')
            if ($name.Count -ne 1 -or $number.Count -ne 1 -or $on.Count -ne 1) { return $null }
            [pscustomobject]@{
                Name   = [Net.WebUtility]::HtmlDecode($name[0].Groups[1].Value)
                Number = [int]$number[0].Groups[1].Value
                On     = $on[0].Groups[1].Value -eq 'true'
                Text   = $m.Value
            }
        })
    [pscustomobject]@{ Head = $whole.Groups[1].Value; Mods = $mods; Tail = $whole.Groups[3].Value }
}

function New-Entry($name) {
    $lines = @(
        "`t`t<Property name=`"Data`" value=`"GcModSettingsInfo`" _index=`"0`">"
        "`t`t`t<Property name=`"Name`" value=`"$([Security.SecurityElement]::Escape($name.ToUpperInvariant()))`" />"
        "`t`t`t<Property name=`"Author`" value=`"`" />"
        "`t`t`t<Property name=`"ID`" value=`"0`" />"
        "`t`t`t<Property name=`"AuthorID`" value=`"0`" />"
        "`t`t`t<Property name=`"LastUpdated`" value=`"0`" />"
        "`t`t`t<Property name=`"ModPriority`" value=`"0`" />"
        "`t`t`t<Property name=`"Enabled`" value=`"true`" />"
        "`t`t`t<Property name=`"EnabledVR`" value=`"true`" />"
        "`t`t`t<Property name=`"Dependencies`" />"
        "`t`t</Property>"
    )
    [pscustomobject]@{ Name = $name; Number = 0; On = $true; Text = ($lines -join "`r`n") + "`r`n" }
}

function Get-Rank($list, $name) {
    # Rang du mod dans l'ordre des numéros ; -1 s'il n'est pas dans la liste.
    $sorted = @($list.Mods | Sort-Object -Property Number)
    for ($i = 0; $i -lt $sorted.Count; $i++) { if ($sorted[$i].Name -eq $name) { return $i } }
    -1
}

function Test-First($list, $name) {
    $last = $list.Mods[-1]
    $last.Name -eq $name -and @($list.Mods | Where-Object { $_.Number -ge $last.Number }).Count -eq 1
}

# Place le mod au rang voulu, puis renumérote de 0 à n, comme le fait le jeu.
function Set-Rank($list, $name, [int]$rank) {
    $sorted = @(for ($i = 0; $i -lt $list.Mods.Count; $i++) { $list.Mods[$i] | Select-Object *, @{ n = 'At'; e = { $i } } }) |
        Sort-Object -Property Number, At
    $mine = @($sorted | Where-Object { $_.Name -eq $name })
    if ($mine.Count -eq 0) { $mine = @(New-Entry $name) }
    $others = @($sorted | Where-Object { $_.Name -ne $name })
    $rank = [Math]::Min($rank, $others.Count)
    $all = @($others | Select-Object -First $rank) + $mine[0] + @($others | Select-Object -Skip $rank)
    $body = for ($i = 0; $i -lt $all.Count; $i++) {
        $all[$i].Text -replace '(?<=GcModSettingsInfo" _index=")\d+', $i -replace '(?<=\t<Property name="ModPriority" value=")\d+', $i
    }
    $list.Head + ($body -join '') + $list.Tail
}

function Save-List([string]$file, [byte[]]$before, [string]$after, [string]$label) {
    if (-not (Read-List $after)) { throw 'Read-List' }
    $folder = Get-Under ([IO.Path]::GetDirectoryName($file)) 'Asterhall Circuits - copies'
    [void][IO.Directory]::CreateDirectory($folder)
    $copy = [IO.Path]::Combine($folder, "$label $([DateTime]::Now.ToString('yyyy-MM-dd HH-mm-ss')).MXML")
    [IO.File]::WriteAllBytes($copy, $before)
    $new = "$file.new"
    try {
        [IO.File]::WriteAllBytes($new, $utf8.GetBytes($after))
        Assert-GameClosed
        if ([Convert]::ToBase64String([IO.File]::ReadAllBytes($file)) -ne [Convert]::ToBase64String($before)) {
            Stop-With (T "Le fichier vient de changer. Rien n'a été modifié, relance le script." "The file has just changed. Nothing was modified, run the script again.")
        }
        [IO.File]::Replace($new, $file, [NullString]::Value)
    } finally {
        if ([IO.File]::Exists($new)) { [IO.File]::Delete($new) }
    }
    Write-Host ((T 'Copie du fichier précédent :' 'Copy of the previous file:') + " $copy") -ForegroundColor DarkGray
}

function Read-Settings($file) {
    $bytes = [IO.File]::ReadAllBytes($file)
    $list = $null
    try { $text = $utf8.GetString($bytes); $list = Read-List $text } catch [ArgumentException] { }
    if (-not $list) {
        Stop-With (T "GCMODSETTINGS.MXML n'a pas la forme attendue. Rien n'a été modifié. Lance le jeu une fois jusqu'au menu, ferme-le, puis réessaie." "GCMODSETTINGS.MXML does not look as expected. Nothing was modified. Start the game once up to the menu, close it, then try again.")
    }
    [pscustomobject]@{ Bytes = $bytes; Text = $text; List = $list }
}

function Undo-First($file, $name) {
    Assert-GameClosed
    $now = Read-Settings $file
    $folder = Get-Under ([IO.Path]::GetDirectoryName($file)) 'Asterhall Circuits - copies'
    $copy = if ([IO.Directory]::Exists($folder)) { [IO.Directory]::GetFiles($folder, 'avant - before *.MXML') | Sort-Object | Select-Object -Last 1 }
    if (-not $copy) {
        Stop-With (T "Aucun changement de ce script à annuler." "There is no change from this script to undo.")
    }
    $old = Read-Settings $copy
    if ((Set-Rank $old.List $name ([int]::MaxValue)) -ceq $now.Text) {
        $after = $old.Text # rien n'a changé depuis : on remet exactement l'ancien fichier
    } else {
        # D'autres mods ont pu changer depuis : seul celui-ci reprend sa place.
        $after = Set-Rank $now.List $name ([Math]::Max(0, (Get-Rank $old.List $name)))
    }
    if ($after -cne $now.Text) { Save-List $file $now.Bytes $after 'annulation - undo' }
    Write-Host (T "C'est annulé : le mod a repris son ancienne place." 'Undone: the mod is back at its previous place.') -ForegroundColor Green
}

$code = 0
try {
    Write-Host "`nAsterhall Circuits - $(T 'charger en premier' 'load first')`n" -ForegroundColor Cyan
    Assert-GameClosed
    $game = Find-Game
    $mod = Find-Mod $game
    $file = Get-Under $game 'Binaries', 'SETTINGS', 'GCMODSETTINGS.MXML'
    if (-not [IO.File]::Exists($file)) {
        Stop-With (T "Le jeu n'a pas encore créé sa liste de mods. Lance-le une fois jusqu'au menu, ferme-le, puis réessaie." 'The game has not created its mod list yet. Start it once up to the menu, close it, then try again.')
    }
    Write-Host "$(T 'Jeu' 'Game') : $game`nMod : $mod`n"
    $now = Read-Settings $file
    $mine = @($now.List.Mods | Where-Object { $_.Name -eq $mod })
    if ($mine.Count -gt 1) {
        Stop-With (T "Le mod apparaît deux fois dans la liste du jeu. Rien n'a été modifié." "The mod appears twice in the game's list. Nothing was modified.")
    }
    if (Test-First $now.List $mod) {
        Write-Host (T "Le mod est déjà chargé en premier : rien à faire." 'The mod is already loaded first: nothing to do.') -ForegroundColor Green
    } else {
        Save-List $file $now.Bytes (Set-Rank $now.List $mod ([int]::MaxValue)) 'avant - before'
        Write-Host (T "C'est fait : le mod sera chargé en premier. L'ordre des autres mods n'a pas changé." 'Done: the mod will load first. The order of the other mods has not changed.') -ForegroundColor Green
    }
    if ($now.List.Head -match 'DisableAllMods" value="true"') {
        Write-Host (T 'Attention : tous les mods sont désactivés dans le jeu.' 'Warning: all mods are turned off in the game.') -ForegroundColor Yellow
    } elseif ($mine.Count -and -not $mine[0].On) {
        Write-Host (T 'Attention : ce mod est désactivé dans le jeu.' 'Warning: this mod is turned off in the game.') -ForegroundColor Yellow
    }
    $answer = Read-Host (T "`nEntrée pour fermer, ou A puis Entrée pour annuler ce changement" "`nPress Enter to close, or U then Enter to undo this change")
    if ("$answer".Trim() -eq (T 'A' 'U')) {
        Undo-First $file $mod
        [void](Read-Host (T "`nEntrée pour fermer" "`nPress Enter to close"))
    }
} catch {
    $code = 1
    $problem = $_.Exception
    while ($problem.InnerException) { $problem = $problem.InnerException }
    if ($problem -is [UnauthorizedAccessException] -or $problem -is [IO.IOException]) {
        Write-Host (T "Windows a refusé l'accès au fichier. La liste des mods n'a pas été modifiée." 'Windows denied access to the file. The mod list was not modified.') -ForegroundColor Red
    } elseif ($problem -isnot [InvalidOperationException]) {
        Write-Host (T "Erreur inattendue." 'Unexpected error.') -ForegroundColor Red
    }
    Write-Host $problem.Message -ForegroundColor Red
    [void](Read-Host (T "`nEntrée pour fermer" "`nPress Enter to close"))
}
exit $code
