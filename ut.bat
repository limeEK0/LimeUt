@echo off
chcp 65001 >nul
title Моя утилита v3.1
color 0A

:menu
cls
echo ==================================================
echo               ГЛАВНОЕ МЕНЮ УТИЛИТЫ
echo ==================================================
echo  [1] Узнать полные характеристики ПК
echo  [2] Сеть, пароли Wi-Fi, дата запуска и USB-порты
echo  [3] Мини-игра: Уклоняйся от # (управление A / D)
echo  [0] Выход
echo ==================================================
set "choice="
set /p choice="Выбери пункт: "

if "%choice%"=="1" goto sysinfo
if "%choice%"=="2" goto netusb
if "%choice%"=="3" goto minigame
if "%choice%"=="0" exit
goto menu

:sysinfo
cls
echo Собираю данные о системе, секунду...
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command "$cs=Get-CimInstance Win32_ComputerSystem; $os=Get-CimInstance Win32_OperatingSystem; $cpu=Get-CimInstance Win32_Processor; $mb=Get-CimInstance Win32_BaseBoard; $gpu=Get-CimInstance Win32_VideoController; $ram=Get-CimInstance Win32_PhysicalMemory; $disks=Get-CimInstance Win32_DiskDrive; $key=(Get-CimInstance SoftwareLicensingService).OA3xOriginalProductKey; if(-not $key){$key='Не вшит в BIOS (цифровая лицензия или KMS)'}; $ddr=@{20='DDR';21='DDR2';24='DDR3';26='DDR4';34='DDR5'}; $rt=($ram|ForEach-Object{if($ddr.ContainsKey([int]$_.SMBIOSMemoryType)){$ddr[[int]$_.SMBIOSMemoryType]}else{'Неизвестно'}}|Select-Object -Unique)-join '/'; $tr=[math]::Round(($ram|Measure-Object -Property Capacity -Sum).Sum/1GB,1); Write-Host '--- СИСТЕМА ---' -ForegroundColor Cyan; Write-Host ('Устройство:  '+$cs.Name); Write-Host ('Windows:     '+$os.Caption+' ('+$os.BuildNumber+')'); Write-Host ('Ключ:        '+$key); Write-Host ''; Write-Host '--- ЖЕЛЕЗО ---' -ForegroundColor Cyan; Write-Host ('Процессор:   '+($cpu.Name -join ', ').Trim()); Write-Host ('Материнка:   '+$mb.Manufacturer+' '+$mb.Product); Write-Host ('Видеокарта:  '+($gpu.Name -join ', ')); Write-Host ('Оперативка:  '+$tr+' ГБ ('+$rt+')'); Write-Host ''; Write-Host '--- ДИСКИ ---' -ForegroundColor Cyan; foreach($d in $disks){Write-Host ('Диск:        '+$d.Model+' ['+[math]::Round($d.Size/1GB,0)+' ГБ]')}; Write-Host ''; Write-Host '--- ПРИМЕЧАНИЕ ---' -ForegroundColor Yellow; Write-Host 'БП и пароль входа не считываются программно'"

echo.
echo ==================================================
pause
goto menu

:netusb
cls
echo Сканирую сети, пароли Wi-Fi, историю и порты...
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command "$os=Get-CimInstance Win32_OperatingSystem; $inst=$os.InstallDate.ToString('yyyy-MM-dd HH:mm:ss'); $localIp=(Get-NetIPAddress -AddressFamily IPv4 | Where-Object {$_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*'}).IPAddress -join ', '; try{$pubIp=(Invoke-RestMethod -Uri 'https://ipify.org' -TimeoutSec 3)}catch{$pubIp='Нет интернета'}; Write-Host '--- ДАТА ЗАПУСКА И IP ---' -ForegroundColor Cyan; Write-Host ('Первый запуск ОС: '+$inst); Write-Host ('Локальный IP:     '+$localIp); Write-Host ('Внешний IP:       '+$pubIp); Write-Host ''; Write-Host '--- ПАРОЛИ ОТ ВСЕХ WI-FI СЕТЕЙ ---' -ForegroundColor Cyan; $profiles=netsh wlan show profiles | Select-String ':\s+(.+)$' | ForEach-Object {$_.Matches.Groups[1].Value.Trim()}; if($profiles){foreach($p in $profiles){$info=netsh wlan show profile name=\"$p\" key=clear; $pass=($info | Select-String 'Содержимое ключа\s+:\s+(.+)$|Key Content\s+:\s+(.+)$'); if($pass){$val=($pass.Matches.Groups[1].Value+$pass.Matches.Groups[2].Value).Trim()}else{$val='[Открытая сеть / нет пароля]'}; Write-Host ('Сеть: '+$p+'  --->  Пароль: '+$val)}}else{Write-Host 'Сохраненных Wi-Fi сетей не найдено'}; Write-Host ''; Write-Host '--- ИСТОРИЯ USB-НАКОПИТЕЛЕЙ (ФЛЕШКИ / ДИСКИ) ---' -ForegroundColor Cyan; $usb=Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Enum\USBSTOR\*\*' -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FriendlyName -Unique; if($usb){foreach($u in $usb){Write-Host ('[USB] '+$u)}}else{Write-Host 'Флешки ранее не подключались'}; Write-Host ''; Write-Host '--- СЕТЕВЫЕ ПОРТЫ И АДАПТЕРЫ (КАБЕЛЬ / WI-FI) ---' -ForegroundColor Cyan; Get-NetAdapter | ForEach-Object {Write-Host ($_.Name+' ('+$_.InterfaceDescription+') -> Статус: '+$_.Status)}"

echo.
echo ==================================================
pause
goto menu

:minigame
cls
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Console]::CursorVisible=$false; $b=[char]124; $w=32; $h=18; $px=16; $score=0; $obs=@(); $alive=$true; while($alive){ while([Console]::KeyAvailable){ $k=[Console]::ReadKey($true); if(($k.Key -eq 'A' -or $k.Key -eq 'LeftArrow') -and $px -gt 0){$px--}; if(($k.Key -eq 'D' -or $k.Key -eq 'RightArrow') -and $px -lt ($w-1)){$px++}; if($k.Key -eq 'Escape'){$alive=$false} }; $newObs=@(); foreach($o in $obs){ $o.Y++; if($o.Y -eq ($h-1) -and $o.X -eq $px){$alive=$false}; if($o.Y -lt $h){$newObs+=$o} else {$score++} }; $obs=$newObs; $sc=[Math]::Min(85, 25 + [Math]::Floor($score/3)); if((Get-Random -Min 1 -Max 101) -le $sc){ $obs+=[PSCustomObject]@{X=(Get-Random -Min 0 -Max $w); Y=0} }; $buf='СЧЕТ: '+$score+'  '+$b+' A/D: ход '+$b+' ESC: выход'+\"`n+\"+('-'*$w)+\"+`n\"; for($y=0;$y -lt $h;$y++){ $chars=(' ' * $w).ToCharArray(); foreach($o in $obs){ if($o.Y -eq $y){$chars[$o.X]='#'} }; if($y -eq ($h-1)){$chars[$px]='A'}; $buf+=$b+(-join $chars)+$b+\"`n\" }; $buf+='+'+('-'*$w)+'+'; [Console]::SetCursorPosition(0,0); Write-Host $buf; $delay=[Math]::Max(25, 110 - [Math]::Floor($score*1.2)); Start-Sleep -Milliseconds $delay }; [Console]::CursorVisible=$true; Write-Host ''; Write-Host ('ИГРА ОКОНЧЕНА! Твой счет: '+$score) -ForegroundColor Red"
echo.
pause
goto menu
