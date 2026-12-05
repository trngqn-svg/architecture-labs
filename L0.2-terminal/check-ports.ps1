# check-ports.ps1 – Kiểm tra các port có đang bị chiếm không, và bởi process nào.
# Cách chạy:
#   .\check-ports.ps1                    (kiểm tra 5432, 9092, 8080)
#   .\check-ports.ps1 -Ports 3000, 8080  (kiểm tra port tùy chọn)

param(
    [int[]]$Ports = @(5432, 9092, 8080)
)

$busyCount = 0

foreach ($port in $Ports) {
    $owningPids = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique

    if (-not $owningPids) {
        Write-Host "[FREE] Port $port đang trống"
        continue
    }

    $busyCount++

    foreach ($processId in $owningPids) {
        $process = Get-Process -Id $processId -ErrorAction SilentlyContinue
        if ($process) {
            Write-Host "[BUSY] Port $port bị chiếm bởi $($process.ProcessName) (PID $processId)"
        } else {
            Write-Host "[BUSY] Port $port bị chiếm bởi process không còn tồn tại (PID $processId)"
        }
    }
}

# TODO 6: Kết thúc script với exit code 1 nếu có port bị chiếm, ngược lại 0.
#   Gợi ý: exit <số>
if ($busyCount -gt 0) { exit 1 } else { exit 0 }