param([string]$Imagem, [switch]$Texto)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Runtime.WindowsRuntime

function Aguardar($operacao, [Type]$tipo) {
    $metodo = [System.WindowsRuntimeSystemExtensions].GetMethods() |
        Where-Object {
            $_.Name -eq 'AsTask' -and $_.IsGenericMethod -and
            $_.GetParameters().Count -eq 1 -and
            $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
        } | Select-Object -First 1
    $tarefa = $metodo.MakeGenericMethod($tipo).Invoke($null, @($operacao))
    $tarefa.GetAwaiter().GetResult()
}
try {
    if (-not $Imagem) {
        $dialogo = New-Object System.Windows.Forms.OpenFileDialog
        $dialogo.Title = 'Escolha uma captura do menu do Ragdoll Beasts'
        $dialogo.Filter = 'Capturas de tela|*.png;*.jpg;*.jpeg;*.bmp'
        if ($dialogo.ShowDialog() -ne 'OK') { return }
        $Imagem = $dialogo.FileName
    }
    $motor = [Windows.Media.Ocr.OcrEngine,Windows.Foundation,ContentType=WindowsRuntime]::TryCreateFromUserProfileLanguages()
    if (-not $motor) { throw 'O Windows precisa de um idioma com reconhecimento de texto instalado.' }
    $arquivoTipo = [Windows.Storage.StorageFile,Windows.Storage,ContentType=WindowsRuntime]
    $arquivo = Aguardar ($arquivoTipo::GetFileFromPathAsync((Resolve-Path -LiteralPath $Imagem).Path)) $arquivoTipo
    $fluxo = Aguardar ($arquivo.OpenReadAsync()) ([Windows.Storage.Streams.IRandomAccessStreamWithContentType,Windows.Storage.Streams,ContentType=WindowsRuntime])
    $decoderTipo = [Windows.Graphics.Imaging.BitmapDecoder,Windows.Graphics.Imaging,ContentType=WindowsRuntime]
    $decoder = Aguardar ($decoderTipo::CreateAsync($fluxo)) $decoderTipo
    $bitmap = Aguardar ($decoder.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap,Windows.Graphics.Imaging,ContentType=WindowsRuntime])
    $resultado = Aguardar ($motor.RecognizeAsync($bitmap)) ([Windows.Media.Ocr.OcrResult,Windows.Foundation,ContentType=WindowsRuntime])
    $grupos = [ordered]@{
        'Poses e articulacoes' = '\b(poses?|joints?|bones?|rigs?|rotation|rotate|articula\w*|rota[ct]\w*|girar)\b'
        'Edicao de movimento' = '\b(key\s*frames?|timeline|animation editor|editor de anima\w*|linha do tempo|gravar pose|record pose)\b'
        'Animacoes e gestos' = '\b(animat\w*|anima[çc]\w*|emotes?|gestos?)\b'
        'Comandos e administracao' = '\b(admin\w*|commands?|comandos?|console)\b'
    }
    $linhas = @($resultado.Lines | ForEach-Object { $_.Text })
    $relatorio = @("Texto encontrado no menu", "")
    $total = 0
    foreach ($grupo in $grupos.Keys) {
        $achados = @($linhas | Where-Object { $_ -match $grupos[$grupo] } | Select-Object -Unique)
        if ($achados.Count) {
            $relatorio += $grupo
            $relatorio += @($achados | ForEach-Object { "  $_" })
            $relatorio += ''
            $total += $achados.Count
        }
    }
    if (-not $total) { $relatorio += 'Nenhuma palavra-chave reconhecida. Tente uma captura mais proxima do menu.' }
    $relatorio += @('', 'Transcricao completa', ($linhas -join [Environment]::NewLine))
    $mensagem = $relatorio -join [Environment]::NewLine
    if ($Texto) { $mensagem; return }
    $janela = New-Object System.Windows.Forms.Form
    $janela.Text = 'Analisador de menu'
    $janela.Width = 680
    $janela.Height = 520
    $campo = New-Object System.Windows.Forms.TextBox
    $campo.Multiline = $true
    $campo.ReadOnly = $true
    $campo.ScrollBars = 'Vertical'
    $campo.Dock = 'Fill'
    $campo.Text = $mensagem
    $janela.Controls.Add($campo)
    [void]$janela.ShowDialog()
} catch {
    if ($Texto) { throw }
    [void][System.Windows.Forms.MessageBox]::Show($_.Exception.Message,'Erro ao analisar a imagem')
} finally {
    if ($bitmap) { $bitmap.Dispose() }
    if ($fluxo) { $fluxo.Dispose() }
}
