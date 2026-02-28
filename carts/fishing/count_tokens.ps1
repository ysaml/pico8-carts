$codeDir = Join-Path $PSScriptRoot "code"
$files = Get-ChildItem -Path $codeDir -Filter "*.lua" | Sort-Object Name

$keywords = @('function','if','then','for','while','do','in','return','local',
              'not','and','or','true','false','nil','repeat','until','break','goto')
$halfKw = @('end','else','elseif')

function Count-Tokens([string]$code) {
    [double]$tokens = 0
    $i = 0
    $n = $code.Length
    while ($i -lt $n) {
        $c = $code[$i]
        # whitespace
        if ($c -match '\s') { $i++; continue }
        # comments
        if ($c -eq '-' -and ($i+1) -lt $n -and $code[$i+1] -eq '-') {
            if (($i+3) -lt $n -and $code[$i+2] -eq '[' -and $code[$i+3] -eq '[') {
                $end = $code.IndexOf(']]', $i+4)
                $i = if ($end -ge 0) { $end + 2 } else { $n }
            } else {
                $end = $code.IndexOf("`n", $i)
                $i = if ($end -ge 0) { $end } else { $n }
            }
            continue
        }
        # multiline string [[...]]
        if ($c -eq '[' -and ($i+1) -lt $n -and $code[$i+1] -eq '[') {
            $end = $code.IndexOf(']]', $i+2)
            $tokens += 1
            $i = if ($end -ge 0) { $end + 2 } else { $n }
            continue
        }
        # strings
        if ($c -eq '"' -or $c -eq "'") {
            $j = $i + 1
            while ($j -lt $n -and $code[$j] -ne $c) {
                if ($code[$j] -eq '\') { $j++ }
                $j++
            }
            $tokens += 1
            $i = $j + 1
            continue
        }
        # numbers
        if ($c -match '[0-9]' -or ($c -eq '.' -and ($i+1) -lt $n -and $code[$i+1] -match '[0-9]')) {
            $j = $i
            if (($j+1) -lt $n -and $code[$j] -eq '0' -and $code[$j+1] -match '[xXbB]') {
                $j += 2
                while ($j -lt $n -and $code[$j] -match '[0-9a-fA-F_.]') { $j++ }
            } else {
                while ($j -lt $n -and $code[$j] -match '[0-9.]') { $j++ }
            }
            $tokens += 1
            $i = $j
            continue
        }
        # identifiers/keywords
        if ($c -match '[a-zA-Z_]') {
            $j = $i
            while ($j -lt $n -and $code[$j] -match '[a-zA-Z0-9_]') { $j++ }
            $word = $code.Substring($i, $j - $i)
            if ($halfKw -contains $word) {
                $tokens += 0.5
            } else {
                $tokens += 1
            }
            $i = $j
            continue
        }
        # brackets
        if ($c -match '[\(\)\{\}\[\]]') {
            $tokens += 0.5
            $i++
            continue
        }
        # dot: check for .. or ... vs member access (free)
        if ($c -eq '.') {
            if (($i+1) -lt $n -and $code[$i+1] -eq '.') {
                if (($i+2) -lt $n -and $code[$i+2] -eq '.') {
                    $tokens += 1; $i += 3
                } else {
                    $tokens += 1; $i += 2
                }
            } else {
                # member access - free
                $i++
            }
            continue
        }
        # colon (method call - free)
        if ($c -eq ':') { $i++; continue }
        # compound operators (2-char)
        if (($i+1) -lt $n) {
            $two = $code.Substring($i, 2)
            if ($two -in '==','~=','!=','<=','>=','+=','-=','*=','/=','%=','^=','<<','>>') {
                $tokens += 1; $i += 2; continue
            }
        }
        # single operators and punctuation  
        if ($c -match '[\+\-\*/%\^#<>=~&\|,;?]') {
            $tokens += 1; $i++; continue
        }
        # high unicode chars (PICO-8 glyphs)
        if ([int][char]$c -gt 127) {
            $tokens += 1; $i++; continue
        }
        $i++
    }
    return $tokens
}

$total = 0.0
foreach ($f in $files) {
    $code = Get-Content -Path $f.FullName -Raw -Encoding UTF8
    if (-not $code) { $code = "" }
    $t = Count-Tokens $code
    Write-Host ("  {0,-30} {1,7:F1} tokens" -f $f.Name, $t)
    $total += $t
}
Write-Host ""
Write-Host ("  {0,-30} {1,7:F1} tokens" -f "TOTAL", $total)
Write-Host ("  {0,-30} {1,7} tokens" -f "Limit", 8192)
Write-Host ("  {0,-30} {1,+7:F1}" -f "Over/Under", ($total - 8192))
