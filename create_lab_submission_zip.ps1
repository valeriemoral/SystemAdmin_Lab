# Script to create ready-to-submit ZIP for System Administration Lab
# Filename: create_lab_submission_zip.ps1

# 1. Create folder for submission
$submissionFolder = "C:\Scripts_Lab_Submission"
if (-Not (Test-Path $submissionFolder)) {
    New-Item -ItemType Directory -Path $submissionFolder
}

# 2. Create Bash backup script
$bashScript = @'
#!/bin/bash
# Bash Script: Backup /home directory
BACKUP_DIR="/home/$(whoami)/backups"
mkdir -p "$BACKUP_DIR"
DATE=$(date +%Y-%m-%d_%H-%M-%S")
tar -czf "$BACKUP_DIR/home_backup_$DATE.tar.gz" /home
find "$BACKUP_DIR" -type f -name "*.tar.gz" -mtime +7 -exec rm {} \;
echo "Backup completed successfully!"
'@
$bashPath = Join-Path $submissionFolder "backup_home_v2.sh"
$bashScript | Out-File -FilePath $bashPath -Encoding UTF8

# 3. Create PowerShell CPU logger script
$cpuScript = @'
# PowerShell Script: CPU Logger
$logFolder = "C:\Logs"
if (-Not (Test-Path $logFolder)) { New-Item -ItemType Directory -Path $logFolder }
$logFile = "$logFolder\CPU_Usage.txt"
while ($true) {
    $cpu = Get-CimInstance Win32_Processor | Measure-Object -Property LoadPercentage -Average | Select-Object -ExpandProperty Average
    $time = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "$time - CPU Usage: $cpu%" | Out-File -FilePath $logFile -Append
    Start-Sleep -Seconds 5
}
'@
$cpuPath = Join-Path $submissionFolder "cpu_logger_v2.ps1"
$cpuScript | Out-File -FilePath $cpuPath -Encoding UTF8

# 4. Create PowerShell ping script
$pingScript = @'
$computers = Get-Content ".\computers_list.txt"
$logFile = ".\ping_results.txt"
foreach ($computer in $computers) {
    $ping = Test-Connection -ComputerName $computer -Count 2 -Quiet
    $time = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    if ($ping) { "$time - $computer is reachable" | Out-File -FilePath $logFile -Append }
    else { "$time - $computer is NOT reachable" | Out-File -FilePath $logFile -Append }
}
Write-Output "Ping check completed! See ping_results.txt"
'@
$pingPath = Join-Path $submissionFolder "ping_computers_v2.ps1"
$pingScript | Out-File -FilePath $pingPath -Encoding UTF8

# 5. Create example computers list
$computersList = @"
192.168.1.1
google.com
192.168.1.5
"@
$computersPath = Join-Path $submissionFolder "computers_list.txt"
$computersList | Out-File -FilePath $computersPath -Encoding UTF8

# 6. Create README.txt
$readme = @"
Scripts for System Administration and Maintenance Lab

1. backup_home_v2.sh - Bash script to backup /home and delete old backups.
   Run in Linux terminal: ./backup_home_v2.sh

2. cpu_logger_v2.ps1 - PowerShell script to log CPU usage every 5 seconds.
   Run in PowerShell: .\cpu_logger_v2.ps1

3. ping_computers_v2.ps1 - PowerShell script to ping multiple computers.
   Uses computers_list.txt as input.
   Run in PowerShell: .\ping_computers_v2.ps1

4. computers_list.txt - List of IP addresses or hostnames to ping.
"@
$readmePath = Join-Path $submissionFolder "README.txt"
$readme | Out-File -FilePath $readmePath -Encoding UTF8

# 7. Create ZIP file
$zipPath = "C:\System_Admin_Lab_Submission.zip"
if (Test-Path $zipPath) { Remove-Item $zipPath }
Compress-Archive -Path $submissionFolder\* -DestinationPath $zipPath

Write-Output "✅ ZIP created successfully at $zipPath"
