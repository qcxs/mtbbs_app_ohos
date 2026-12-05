# 生成/刷新本机 pubspec_overrides.yaml（不入库）。
#
# 背景：pub 的 pubspec_overrides.yaml 会**整段替换** pubspec.yaml 的
# dependency_overrides（实测：只写两条 path 会把 go_router / cached_network_image
# 的钉版冲掉，鸿蒙编译直接报 material_ui 的 TargetPlatform 穷举错误）。
# 所以本机文件必须是"完整覆盖集合"，只把两个独立仓库换成 path 源。
#
# 用法（在宿主仓库根目录）：
#   pwsh -File scripts\local-overrides.ps1
#
# 每次修改 pubspec.yaml 的 dependency_overrides 后重跑一次。

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$pubspec = Join-Path $root 'pubspec.yaml'
$target = Join-Path $root 'pubspec_overrides.yaml'

$text = Get-Content $pubspec -Raw
# 取 dependency_overrides: 到下一个顶格非注释行（flutter:）之间的整段
$match = [regex]::Match($text, '(?ms)^dependency_overrides:\r?\n.*?(?=^[^\s#])')
if (-not $match.Success) { throw 'pubspec.yaml 里找不到 dependency_overrides:' }
$block = $match.Value

# 把 overrides 里的 flutter_qjs_next（git 源）换成 path 源
$gitEntry = '(?ms)^  {0}:\r?\n    git:\r?\n      url: [^\r\n]+\r?\n      ref: [^\r\n]+\r?\n'
$block = $block -replace ($gitEntry -f 'flutter_qjs_next'),
  "  flutter_qjs_next:`r`n    path: ../flutter_qjs_next_ohos`r`n"

# 去掉尾部被带进来的注释/空行（pubspec 里 overrides 段之后还有说明性注释）
$rows = $block -split "`r?`n"
while ($rows.Count -gt 1 -and ($rows[-1].Trim() -eq '' -or $rows[-1].TrimStart().StartsWith('#'))) {
  $rows = $rows[0..($rows.Count - 2)]
}
$block = ($rows -join "`r`n").TrimEnd() + "`r`n"

# file_picker_harmonyos 在 pubspec 里是普通 dependencies（不在 overrides 段），这里补一条 path 覆盖
$block += @(
  '',
  '  # 独立仓库：本机工作副本（正式依赖见 pubspec.yaml 的 dependencies）',
  '  file_picker_harmonyos:',
  '    path: ../file_picker_harmonyos',
  ''
) -join "`r`n"

$header = @(
  '# 本机开发用，不入库（见 .gitignore）。由 scripts/local-overrides.ps1 生成。',
  '#',
  '# pubspec_overrides.yaml 会整段替换 pubspec.yaml 的 dependency_overrides，',
  '# 因此这里保留完整覆盖集合，只把两个独立仓库指到本机工作副本。'
) -join "`r`n"

Set-Content -Path $target -Value ($header + "`r`n" + $block) -Encoding utf8
Write-Host "已生成 $target"
