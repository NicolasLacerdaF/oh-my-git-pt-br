param(
    [string]$Jogo,
    [string]$Destino
)

$ErrorActionPreference = 'Stop'

function Selecionar-Pasta([string]$Mensagem) {
    Add-Type -AssemblyName System.Windows.Forms
    $dialogo = New-Object System.Windows.Forms.FolderBrowserDialog
    try {
        $dialogo.Description = $Mensagem
        if ($dialogo.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
            throw 'Seleção cancelada.'
        }
        return $dialogo.SelectedPath
    } finally {
        $dialogo.Dispose()
    }
}

if (!$Jogo) {
    $Jogo = Selecionar-Pasta 'Selecione a pasta extraída do Oh My Git! original.'
}
$origem = (Resolve-Path -LiteralPath $Jogo).Path
$exe = Join-Path $origem 'oh-my-git.exe'
$pck = Join-Path $origem 'oh-my-git.pck'
$deps = Join-Path $origem 'dependencies'
$hashExe = '0FCC17A2597C198B1FDF79E9741365EF402FA7EAC4636A62670983C71BADF8A3'
$hashPck = '76478F64DE103A8F7342FA31F9FDE2A1E8D46DA6411D20B5E7E6AB8BC22F200E'

if (!(Test-Path -LiteralPath $exe -PathType Leaf) -or !(Test-Path -LiteralPath $pck -PathType Leaf)) {
    throw 'Selecione a pasta que contém oh-my-git.exe e oh-my-git.pck.'
}
if ((Get-FileHash -LiteralPath $exe).Hash -ne $hashExe -or (Get-FileHash -LiteralPath $pck).Hash -ne $hashPck) {
    throw 'A versão não corresponde ao Oh My Git! 0.6.5 para Windows. Baixe a versão oficial.'
}
foreach ($arquivo in @('windows\git\usr\bin\perl.exe', 'windows\git\usr\bin\bash.exe')) {
    if (!(Test-Path -LiteralPath (Join-Path $deps $arquivo) -PathType Leaf)) {
        throw 'A pasta dependencies veio incompleta. Extraia novamente o jogo original.'
    }
}

if (!$Destino) {
    $pai = Selecionar-Pasta 'Escolha onde criar a nova pasta Oh-My-Git-PT-BR.'
    $Destino = Join-Path $pai 'Oh-My-Git-PT-BR'
}
$saida = [IO.Path]::GetFullPath($Destino)
$pai = (Resolve-Path -LiteralPath (Split-Path -Parent $saida)).Path
$saida = Join-Path $pai (Split-Path -Leaf $saida)
if ($saida.Equals($origem, [StringComparison]::OrdinalIgnoreCase) -or
    $saida.StartsWith($origem.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)) {
    throw 'Escolha uma pasta nova fora do diretório original.'
}
if (Test-Path -LiteralPath $saida) {
    throw 'A pasta de destino já existe. Escolha outro local para preservar a instalação existente.'
}

$patch = Join-Path $PSScriptRoot 'patch'
$arquivos = @('oh-my-git-pt-BR.pck', 'editor-local.gd', 'modo-tela.gd', 'override.cfg')
foreach ($nome in $arquivos) {
    if (!(Test-Path -LiteralPath (Join-Path $patch $nome) -PathType Leaf)) {
        throw "Arquivo da adaptação ausente: $nome"
    }
}
$temporaria = Join-Path $pai ('.oh-my-git-pt-br-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $temporaria | Out-Null

try {
    Write-Host 'Copiando o jogo original e a tradução...'
    Copy-Item -LiteralPath $exe -Destination (Join-Path $temporaria 'oh-my-git-pt-BR.exe')
    Copy-Item -LiteralPath $deps -Destination $temporaria -Recurse
    foreach ($nome in $arquivos) {
        Copy-Item -LiteralPath (Join-Path $patch $nome) -Destination $temporaria
    }
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'LICENSE.md') -Destination $temporaria
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'docs\INSTALACAO.md') -Destination (Join-Path $temporaria 'LEIA-ME.md')
    if ((Get-FileHash -LiteralPath (Join-Path $temporaria 'oh-my-git-pt-BR.pck')).Hash -ne
        (Get-FileHash -LiteralPath (Join-Path $patch 'oh-my-git-pt-BR.pck')).Hash) {
        throw 'Falha na verificação da cópia do pacote.'
    }
    if (Test-Path -LiteralPath $saida) { throw 'O destino passou a existir durante a instalação.' }
    Move-Item -LiteralPath $temporaria -Destination $saida
    Write-Host ('Instalação concluída. Abra ' + (Join-Path $saida 'oh-my-git-pt-BR.exe')) -ForegroundColor Green
} catch {
    Write-Host "A instalação não foi finalizada. Arquivos temporários em $temporaria." -ForegroundColor Yellow
    throw
}
