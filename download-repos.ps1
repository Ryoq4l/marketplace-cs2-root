$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$repos = @(
  @{ Url = 'https://github.com/Ryoq4l/marketplace-auth.git';    Path = 'marketplace-auth' },
  @{ Url = 'https://github.com/Ryoq4l/marketplace-catalog.git'; Path = 'marketplace-catalog' },
  @{ Url = 'https://github.com/Ryoq4l/marketplace-common.git';  Path = 'marketplace-common' },
  @{ Url = 'https://github.com/Ryoq4l/marketplace-eureka.git';  Path = 'marketplace-eureka' },
  @{ Url = 'https://github.com/Ryoq4l/marketplace-gateway.git'; Path = 'marketplace-gateway' },
  @{ Url = 'https://github.com/Ryoq4l/marketplace-infra.git';   Path = 'marketplace-infra' },
  @{ Url = 'https://github.com/Ryoq4l/marketplace-order.git';   Path = 'marketplace-order' },
  @{ Url = 'https://github.com/Ryoq4l/marketplace-wallet.git';  Path = 'marketplace-wallet' },
  @{ Url = 'https://github.com/Ryoq4l/skin-market-frontend.git'; Path = 'frontend\marketplace-web' }
)

foreach ($repo in $repos) {
  $target = Join-Path $root $repo.Path
  if (Test-Path (Join-Path $target '.git')) {
    Write-Host "Updating $($repo.Path)"
    git -C $target pull --ff-only
  } elseif (Test-Path $target) {
    Write-Host "Skipping $($repo.Path): directory exists and is not a git repository"
  } else {
    $parent = Split-Path -Parent $target
    if (-not (Test-Path $parent)) {
      New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    Write-Host "Cloning $($repo.Path)"
    git clone $repo.Url $target
  }
}
