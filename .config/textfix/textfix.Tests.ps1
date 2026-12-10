BeforeAll { . "$PSScriptRoot\textfix.ps1" }

Describe 'Clear-ModelOutput' {
  It 'strips a wrapping code fence' {
    $f = '```'
    Clear-ModelOutput "$f`nHello there.`n$f" 'helo there' | Should -Be 'Hello there.'
  }
  It 'strips a lead-in line' {
    Clear-ModelOutput "Here is the corrected text:`nHello." 'helo' | Should -Be 'Hello.'
  }
  It 'strips wrapping quotes' {
    Clear-ModelOutput '"Hello."' 'helo' | Should -Be 'Hello.'
  }
  It 'keeps quotes the input had' {
    Clear-ModelOutput '"Hello."' '"helo"' | Should -Be '"Hello."'
  }
  It 'keeps the input trailing newline' {
    Clear-ModelOutput "Hello.`n`n" "helo`n" | Should -Be "Hello.`n"
  }
  It 'keeps a lead-in style first line the input had' {
    Clear-ModelOutput "Here is the agenda:`n- Item one" "here is the agenda:`n- item one" |
      Should -Be "Here is the agenda:`n- Item one"
  }
  It 'strips a lead-in followed by a code fence' {
    $f = '```'
    Clear-ModelOutput "Here is the corrected text:`n`n$f`nHello.`n$f" 'helo' | Should -Be 'Hello.'
  }
}

Describe 'Invoke-TextFix input wrapping' {
  It 'sends the selection to Claude inside <text> tags' {
    Mock Invoke-ClaudeFix { 'Fixed.' }
    Invoke-TextFix -Text 'can you fix this sentance for me' | Out-Null
    Should -Invoke Invoke-ClaudeFix -ParameterFilter { $Text -eq "<text>`ncan you fix this sentance for me`n</text>" }
  }
}

Describe 'Invoke-LocalFix parsing' {
  It 'returns the first choice content' {
    Mock Invoke-RestMethod { [pscustomobject]@{ choices = @([pscustomobject]@{ message = [pscustomobject]@{ content = 'Fixed.' } }) } }
    Invoke-LocalFix -Text 'x' -Prompt 'p' | Should -Be 'Fixed.'
  }
}

Describe 'Invoke-TextFix' {
  It 'uses Claude when it answers' {
    Mock Invoke-ClaudeFix { 'Fixed.' }
    Mock Invoke-LocalFix { 'Local.' }
    $r = Invoke-TextFix -Text 'fixd'
    $r.Text | Should -Be 'Fixed.'
    $r.Backend | Should -Be 'claude'
    Should -Invoke Invoke-LocalFix -Times 0
  }
  It 'falls back to local when Claude returns $null' {
    Mock Invoke-ClaudeFix { $null }
    Mock Invoke-LocalFix { 'Local.' }
    (Invoke-TextFix -Text 'fixd').Backend | Should -Be 'local'
  }
  It 'returns $null when both fail' {
    Mock Invoke-ClaudeFix { $null }
    Mock Invoke-LocalFix { $null }
    Invoke-TextFix -Text 'fixd' | Should -BeNullOrEmpty
  }
}

Describe 'Invoke-ClaudeFix' {
  It 'returns $null after the timeout on a hanging exe' {
    $fake = Join-Path $TestDrive 'hang.cmd'
    Set-Content $fake '@ping -n 30 127.0.0.1 >nul'
    $t = Measure-Command {
      Invoke-ClaudeFix -Text 'x' -Prompt 'p' -ClaudeExe $fake -TimeoutSec 2 | Should -BeNullOrEmpty
    }
    $t.TotalSeconds | Should -BeLessThan 6
  }
  It 'returns $null on non-zero exit' {
    $fake = Join-Path $TestDrive 'fail.cmd'
    Set-Content $fake '@echo boom & exit /b 1'
    Invoke-ClaudeFix -Text 'x' -Prompt 'p' -ClaudeExe $fake | Should -BeNullOrEmpty
  }
}

Describe 'Invoke-LocalFix' {
  It 'returns $null when the server is down' {
    Invoke-LocalFix -Text 'x' -Prompt 'p' -Url 'http://127.0.0.1:9/v1/chat/completions' -TimeoutSec 2 |
      Should -BeNullOrEmpty
  }
}
