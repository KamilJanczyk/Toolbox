function Get-TabNmapXaml {
    return @'
            <TabItem Name="tabNmap" Header="Skaner Sieci (Nmap)">
                <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
                    <Grid Margin="14" Background="#FFFFFF">
                        <Grid.RowDefinitions>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="*"/>
                        </Grid.RowDefinitions>

                        <!-- Sekcja celow skanowania -->
                        <GroupBox Grid.Row="0" Header="Cele skanowania i zakres portow" Margin="0,0,0,8">
                            <Grid>
                                <Grid.RowDefinitions>
                                    <RowDefinition Height="Auto"/>
                                    <RowDefinition Height="Auto"/>
                                </Grid.RowDefinitions>
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="2*"/>
                                    <ColumnDefinition Width="12"/>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="12"/>
                                    <ColumnDefinition Width="*"/>
                                </Grid.ColumnDefinitions>

                                <StackPanel Grid.Row="0" Grid.Column="0">
                                    <TextBlock Text="Cel (IP, CIDR, zakres, host lub domena):" FontWeight="SemiBold" Margin="0,0,0,4"/>
                                    <Grid>
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="*"/>
                                            <ColumnDefinition Width="6"/>
                                            <ColumnDefinition Width="Auto"/>
                                        </Grid.ColumnDefinitions>
                                        <TextBox Grid.Column="0" Name="txtNmapTarget" Text="192.168.1.0/24"/>
                                        <Button Grid.Column="2" Name="btnNmapDetectSubnet" Content="Wykryj podsiec" Style="{StaticResource SecondaryButton}" Height="32"/>
                                    </Grid>
                                </StackPanel>

                                <StackPanel Grid.Row="0" Grid.Column="2">
                                    <TextBlock Text="Porty (-p, opcjonalnie):" FontWeight="SemiBold" Margin="0,0,0,4"/>
                                    <TextBox Name="txtNmapPorts" ToolTip="Np. 22,80,443,3389 lub 1-1024"/>
                                </StackPanel>

                                <StackPanel Grid.Row="0" Grid.Column="4">
                                    <TextBlock Text="Wyklucz hosty (--exclude):" FontWeight="SemiBold" Margin="0,0,0,4"/>
                                    <TextBox Name="txtNmapExclude" ToolTip="Np. 192.168.1.1"/>
                                </StackPanel>
                            </Grid>
                        </GroupBox>

                        <!-- Profil i opcje skanowania -->
                        <Grid Grid.Row="1" Margin="0,0,0,8">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="12"/>
                                <ColumnDefinition Width="*"/>
                            </Grid.ColumnDefinitions>

                            <GroupBox Grid.Column="0" Header="Profil i wydajnosc" Margin="0">
                                <StackPanel>
                                    <TextBlock Text="Profil skanowania:" FontWeight="SemiBold" Margin="0,0,0,4"/>
                                    <ComboBox Name="cmbNmapProfile" SelectedIndex="2" Height="30" Background="#FFFFFF" Foreground="#0F172A" FontSize="12" BorderBrush="#94A3B8" Margin="0,0,0,8">
                                        <ComboBoxItem Content="Ping Sweep - odkrywanie aktywnych hostow (-sn)"/>
                                        <ComboBoxItem Content="Szybki skan Top 100 portow (-F)"/>
                                        <ComboBoxItem Content="Standardowy skan TCP Connect (-sT)"/>
                                        <ComboBoxItem Content="SYN Stealth Scan (-sS, wymaga Admin/Npcap)"/>
                                        <ComboBoxItem Content="Wykrywanie uslug i wersji (-sV)"/>
                                        <ComboBoxItem Content="Wykrywanie systemu OS + Traceroute (-O --traceroute)"/>
                                        <ComboBoxItem Content="Pelny skan wszystkich portow 1-65535 (-p-)"/>
                                        <ComboBoxItem Content="Audyt podatnosci NSE (--script vuln,safe -sV)"/>
                                        <ComboBoxItem Content="Skan UDP Top 50 portow (-sU --top-ports 50)"/>
                                    </ComboBox>

                                    <Grid>
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="*"/>
                                            <ColumnDefinition Width="10"/>
                                            <ColumnDefinition Width="*"/>
                                        </Grid.ColumnDefinitions>
                                        <StackPanel Grid.Column="0">
                                            <TextBlock Text="Agresywnosc / Timing:" FontWeight="SemiBold" Margin="0,0,0,4"/>
                                            <ComboBox Name="cmbNmapTiming" SelectedIndex="1" Height="30" Background="#FFFFFF" Foreground="#0F172A" FontSize="12" BorderBrush="#94A3B8">
                                                <ComboBoxItem Content="T3 - Normalny (domyslny)"/>
                                                <ComboBoxItem Content="T4 - Agresywny (szybki LAN)"/>
                                                <ComboBoxItem Content="T2 - Uprzejmy (niski ruch)"/>
                                                <ComboBoxItem Content="T1 - Skryty (wolny)"/>
                                                <ComboBoxItem Content="T5 - Maksymalna predkosc"/>
                                            </ComboBox>
                                        </StackPanel>
                                        <StackPanel Grid.Column="2">
                                            <TextBlock Text="Dodatkowe flagi CLI:" FontWeight="SemiBold" Margin="0,0,0,4"/>
                                            <TextBox Name="txtNmapExtraArgs" Height="30" ToolTip="Np. --reason --packet-trace"/>
                                        </StackPanel>
                                    </Grid>
                                </StackPanel>
                            </GroupBox>

                            <GroupBox Grid.Column="2" Header="Opcje zaawansowane (NSE i detekcja)" Margin="0">
                                <UniformGrid Columns="2" VerticalAlignment="Top">
                                    <CheckBox Name="chkNmapServiceVersion" Content="Wersje uslug (-sV)" Margin="0,4,8,4"/>
                                    <CheckBox Name="chkNmapOsDetect" Content="System OS (-O)" Margin="0,4,0,4"/>
                                    <CheckBox Name="chkNmapSkipPing" Content="Pomin ping (-Pn)" Margin="0,4,8,4"/>
                                    <CheckBox Name="chkNmapDefaultScripts" Content="Skrypty NSE (-sC)" Margin="0,4,0,4"/>
                                    <CheckBox Name="chkNmapNoDns" Content="Bez DNS (-n)" IsChecked="True" Margin="0,4,8,4"/>
                                    <CheckBox Name="chkNmapOpenOnly" Content="Tylko otwarte (--open)" IsChecked="True" Margin="0,4,0,4"/>
                                </UniformGrid>
                            </GroupBox>
                        </Grid>

                        <!-- Podglad komendy -->
                        <Grid Grid.Row="2" Margin="0,0,0,8">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="Auto"/>
                                <ColumnDefinition Width="8"/>
                                <ColumnDefinition Width="*"/>
                            </Grid.ColumnDefinitions>
                            <TextBlock Grid.Column="0" Text="Podglad polecenia:" FontWeight="SemiBold" VerticalAlignment="Center"/>
                            <TextBox Grid.Column="2" Name="txtNmapCmdPreview" IsReadOnly="True" Background="#F8FAFC" FontFamily="Consolas" FontSize="12" Height="28"/>
                        </Grid>

                        <!-- Pasek postepu i przyciski akcji -->
                        <Grid Grid.Row="3" Margin="0,0,0,8">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="12"/>
                                <ColumnDefinition Width="Auto"/>
                            </Grid.ColumnDefinitions>
                            <StackPanel Grid.Column="0" VerticalAlignment="Center">
                                <DockPanel Margin="0,0,0,3">
                                    <TextBlock Text="Postep skanowania Nmap:" FontSize="12" FontWeight="SemiBold" DockPanel.Dock="Left"/>
                                    <TextBlock Name="lblNmapStatus" Text="Gotowy" FontSize="12" Foreground="#64748B" HorizontalAlignment="Right"/>
                                </DockPanel>
                                <ProgressBar Name="pbNmapProgress" Height="14" Minimum="0" Maximum="100" Value="0" Background="#E2E8F0" Foreground="#2563EB" BorderThickness="0"/>
                            </StackPanel>

                            <StackPanel Grid.Column="2" Orientation="Horizontal" VerticalAlignment="Center">
                                <Button Name="btnNmapEnsure" Content="Sprawdz / Instaluj Nmap" Style="{StaticResource SecondaryButton}" Margin="0,0,6,0"/>
                                <Button Name="btnNmapExport" Content="Eksportuj raport..." Style="{StaticResource SecondaryButton}" Margin="0,0,6,0"/>
                                <Button Name="btnNmapStop" Content="Zatrzymaj" Style="{StaticResource SecondaryButton}" Background="#FEE2E2" BorderBrush="#EF4444" Foreground="#991B1B" IsEnabled="False" Margin="0,0,6,0"/>
                                <Button Name="btnNmapStart" Content="Uruchom skan Nmap" Style="{StaticResource PrimaryButton}"/>
                            </StackPanel>
                        </Grid>

                        <!-- Wynik skanowania Nmap -->
                        <GroupBox Grid.Row="5" Header="Wynik skanowania (Nmap Output)" Margin="0">
                            <TextBox Name="txtNmapOutput" Background="#0F172A" Foreground="#E2E8F0"
                                     FontFamily="Consolas" FontSize="12" IsReadOnly="True"
                                     AcceptsReturn="True" TextWrapping="NoWrap"
                                     VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Auto"
                                     MinHeight="210" Height="Auto" BorderThickness="0" Padding="8"/>
                        </GroupBox>
                    </Grid>
                </ScrollViewer>
            </TabItem>
'@
}

function Initialize-TabNmap {
    $txtNmapTarget = $window.FindName("txtNmapTarget")
    $btnNmapDetectSubnet = $window.FindName("btnNmapDetectSubnet")
    $txtNmapPorts = $window.FindName("txtNmapPorts")
    $txtNmapExclude = $window.FindName("txtNmapExclude")
    $cmbNmapProfile = $window.FindName("cmbNmapProfile")
    $cmbNmapTiming = $window.FindName("cmbNmapTiming")
    $txtNmapExtraArgs = $window.FindName("txtNmapExtraArgs")
    $chkNmapServiceVersion = $window.FindName("chkNmapServiceVersion")
    $chkNmapOsDetect = $window.FindName("chkNmapOsDetect")
    $chkNmapSkipPing = $window.FindName("chkNmapSkipPing")
    $chkNmapDefaultScripts = $window.FindName("chkNmapDefaultScripts")
    $chkNmapNoDns = $window.FindName("chkNmapNoDns")
    $chkNmapOpenOnly = $window.FindName("chkNmapOpenOnly")
    $txtNmapCmdPreview = $window.FindName("txtNmapCmdPreview")
    $lblNmapStatus = $window.FindName("lblNmapStatus")
    $pbNmapProgress = $window.FindName("pbNmapProgress")
    $btnNmapEnsure = $window.FindName("btnNmapEnsure")
    $btnNmapExport = $window.FindName("btnNmapExport")
    $btnNmapStop = $window.FindName("btnNmapStop")
    $btnNmapStart = $window.FindName("btnNmapStart")
    $txtNmapOutput = $window.FindName("txtNmapOutput")

    $script:nmapProcess = $null
    $script:nmapStopRequested = $false
    $script:nmapLastXmlPath = $null

    function Get-LocalSubnetCidr {
        try {
            $cfg = Get-NetIPConfiguration -ErrorAction SilentlyContinue | Where-Object { $_.IPv4DefaultGateway -and $_.IPv4Address } | Select-Object -First 1
            if ($cfg -and $cfg.IPv4Address) {
                $ipStr = $cfg.IPv4Address.IPAddress
                $prefix = [int]$cfg.IPv4Address.PrefixLength
                $ipBytes = [System.Net.IPAddress]::Parse($ipStr).GetAddressBytes()
                $maskInt = if ($prefix -eq 0) { [uint32]0 } else { [uint32]::MaxValue -shl (32 - $prefix) }
                $ipInt = ([uint32]$ipBytes[0] -shl 24) -bor ([uint32]$ipBytes[1] -shl 16) -bor ([uint32]$ipBytes[2] -shl 8) -bor [uint32]$ipBytes[3]
                $netInt = $ipInt -band $maskInt
                $netIp = "{0}.{1}.{2}.{3}/{4}" -f (($netInt -shr 24) -band 0xFF), (($netInt -shr 16) -band 0xFF), (($netInt -shr 8) -band 0xFF), ($netInt -band 0xFF), $prefix
                return $netIp
            }
        } catch {}
        return "192.168.1.0/24"
    }

    function Build-NmapArguments {
        param([string]$XmlOutPath = "")

        $args = [System.Collections.Generic.List[string]]::new()
        $profileIdx = $cmbNmapProfile.SelectedIndex
        switch ($profileIdx) {
            0 { [void]$args.Add("-sn") }
            1 { [void]$args.Add("-F") }
            2 { [void]$args.Add("-sT") }
            3 { [void]$args.Add("-sS") }
            4 { [void]$args.Add("-sV"); [void]$args.Add("--version-intensity"); [void]$args.Add("5") }
            5 { [void]$args.Add("-O"); [void]$args.Add("--traceroute") }
            6 { [void]$args.Add("-p-") }
            7 { [void]$args.Add("--script"); [void]$args.Add("vuln,safe"); [void]$args.Add("-sV") }
            8 { [void]$args.Add("-sU"); [void]$args.Add("--top-ports"); [void]$args.Add("50") }
        }

        if ($cmbNmapTiming.Text -match '^(T[1-5])') {
            [void]$args.Add("-$($matches[1])")
        }

        if ($chkNmapServiceVersion.IsChecked -and -not $args.Contains("-sV")) { [void]$args.Add("-sV") }
        if ($chkNmapOsDetect.IsChecked -and -not $args.Contains("-O")) { [void]$args.Add("-O") }
        if ($chkNmapSkipPing.IsChecked) { [void]$args.Add("-Pn") }
        if ($chkNmapDefaultScripts.IsChecked -and -not $args.Contains("-sC")) { [void]$args.Add("-sC") }
        if ($chkNmapNoDns.IsChecked) { [void]$args.Add("-n") }
        if ($chkNmapOpenOnly.IsChecked) { [void]$args.Add("--open") }

        $portsText = $txtNmapPorts.Text.Trim()
        if (-not [string]::IsNullOrWhiteSpace($portsText) -and -not $args.Contains("-sn")) {
            [void]$args.Add("-p")
            [void]$args.Add($portsText)
        }

        $exclText = $txtNmapExclude.Text.Trim()
        if (-not [string]::IsNullOrWhiteSpace($exclText)) {
            [void]$args.Add("--exclude")
            [void]$args.Add($exclText)
        }

        $extraText = $txtNmapExtraArgs.Text.Trim()
        if (-not [string]::IsNullOrWhiteSpace($extraText)) {
            foreach ($tok in ($extraText -split '\s+')) {
                if (-not [string]::IsNullOrWhiteSpace($tok)) { [void]$args.Add($tok) }
            }
        }

        [void]$args.Add("--stats-every")
        [void]$args.Add("2s")

        if (-not [string]::IsNullOrWhiteSpace($XmlOutPath)) {
            [void]$args.Add("-oX")
            [void]$args.Add($XmlOutPath)
        }

        $targetText = $txtNmapTarget.Text.Trim()
        if (-not [string]::IsNullOrWhiteSpace($targetText)) {
            foreach ($t in ($targetText -split '\s+')) {
                if (-not [string]::IsNullOrWhiteSpace($t)) { [void]$args.Add($t) }
            }
        }

        return $args
    }

    function Update-NmapPreview {
        $previewArgs = Build-NmapArguments
        $txtNmapCmdPreview.Text = "nmap " + ($previewArgs -join " ")
    }

    $detectedCidr = Get-LocalSubnetCidr
    $txtNmapTarget.Text = $detectedCidr
    Update-NmapPreview

    $btnNmapDetectSubnet.Add_Click({
        $cidr = Get-LocalSubnetCidr
        $txtNmapTarget.Text = $cidr
        Update-NmapPreview
        Write-Log "Wykryto lokalna podsiec Nmap: $cidr" "INFO"
    })

    foreach ($ctrl in @($txtNmapTarget, $txtNmapPorts, $txtNmapExclude, $txtNmapExtraArgs)) {
        $ctrl.Add_TextChanged({ Update-NmapPreview })
    }
    foreach ($cmb in @($cmbNmapProfile, $cmbNmapTiming)) {
        $cmb.Add_SelectionChanged({ Update-NmapPreview })
    }
    foreach ($chk in @($chkNmapServiceVersion, $chkNmapOsDetect, $chkNmapSkipPing, $chkNmapDefaultScripts, $chkNmapNoDns, $chkNmapOpenOnly)) {
        $chk.Add_Checked({ Update-NmapPreview })
        $chk.Add_Unchecked({ Update-NmapPreview })
    }

    $btnNmapEnsure.Add_Click({
        $nmapExe = Ensure-Nmap -LogCallback ${function:Write-Log}
        if ($nmapExe) {
            $verLine = (& $nmapExe --version 2>$null | Select-Object -First 1)
            Write-Log "Nmap gotowy: $nmapExe ($verLine)" "OK"
            $lblNmapStatus.Text = "Nmap dostepny"
        }
    })

    $btnNmapExport.Add_Click({
        if ([string]::IsNullOrWhiteSpace($txtNmapOutput.Text)) {
            Write-Log "Brak wynikow skanowania do eksportu." "WARN"
            return
        }
        $dlg = New-Object System.Windows.Forms.SaveFileDialog
        $dlg.Title = "Zapisz raport skanowania Nmap"
        $dlg.Filter = "Raport tekstowy (*.txt)|*.txt|Raport XML Nmap (*.xml)|*.xml"
        $dlg.FileName = "nmap_scan_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
        if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            if ($dlg.FileName.EndsWith(".xml") -and $script:nmapLastXmlPath -and (Test-Path $script:nmapLastXmlPath)) {
                Copy-Item -LiteralPath $script:nmapLastXmlPath -Destination $dlg.FileName -Force
                Write-Log "Wyeksportowano raport XML Nmap: $($dlg.FileName)" "OK"
            } else {
                [System.IO.File]::WriteAllText($dlg.FileName, $txtNmapOutput.Text, (New-Object System.Text.UTF8Encoding($false)))
                Write-Log "Wyeksportowano raport tekstowy Nmap: $($dlg.FileName)" "OK"
            }
        }
    })

    $btnNmapStop.Add_Click({
        $script:nmapStopRequested = $true
        if ($script:nmapProcess -and -not $script:nmapProcess.HasExited) {
            try {
                $script:nmapProcess.Kill()
                Write-Log "Zatrzymano aktywny proces Nmap." "WARN"
            } catch {}
        }
    })

    $btnNmapStart.Add_Click({
        $targetRaw = $txtNmapTarget.Text.Trim()
        if ([string]::IsNullOrWhiteSpace($targetRaw)) {
            Write-Log "Podaj cel skanowania Nmap (IP, CIDR lub host)." "WARN"
            return
        }

        foreach ($fieldVal in @($targetRaw, $txtNmapPorts.Text, $txtNmapExclude.Text, $txtNmapExtraArgs.Text)) {
            if ($fieldVal -match '[;&|><`$]') {
                Write-Log "Wykryto niedozwolone znaki powloki w parametrach skanu." "ERROR"
                return
            }
        }

        $nmapExe = Ensure-Nmap -LogCallback ${function:Write-Log}
        if (-not $nmapExe) { return }

        if (($cmbNmapProfile.SelectedIndex -in @(3, 5, 8)) -and -not (Test-IsAdmin)) {
            Write-Log "Wybrany tryb Nmap (-sS / -O / -sU) wymaga uprawnien Administratora oraz sterownika Npcap." "WARN"
        }

        $xmlPath = Join-Path $env:TEMP "toolbox_nmap_$([Guid]::NewGuid().ToString('N')).xml"
        $script:nmapLastXmlPath = $xmlPath
        $nmapArgs = Build-NmapArguments -XmlOutPath $xmlPath

        $txtNmapOutput.Clear()
        $pbNmapProgress.Value = 0
        $lblNmapStatus.Text = "Skanowanie w toku..."
        $btnNmapStart.IsEnabled = $false
        $btnNmapStop.IsEnabled = $true
        $script:nmapStopRequested = $false

        Write-Log "Uruchamianie Nmap: nmap $($nmapArgs -join ' ')" "INFO"

        $quoted = foreach ($a in $nmapArgs) {
            if ($a -match '\s') { "`"$a`"" } else { $a }
        }

        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = "cmd.exe"
        $psi.Arguments = "/c ""`"$nmapExe`" $($quoted -join ' ') 2>&1"""
        $psi.RedirectStandardOutput = $true
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true

        try {
            $script:nmapProcess = [System.Diagnostics.Process]::Start($psi)
            while (-not $script:nmapProcess.StandardOutput.EndOfStream) {
                $line = $script:nmapProcess.StandardOutput.ReadLine()
                if ($null -ne $line) {
                    if ($line -match 'About\s+([0-9\.]+)%\s+done') {
                        $pct = [double]$matches[1]
                        $pbNmapProgress.Value = $pct
                        $lblNmapStatus.Text = "$pct %"
                    } else {
                        $txtNmapOutput.AppendText("$line`r`n")
                        $txtNmapOutput.ScrollToEnd()
                    }
                }
                $window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
                if ($script:nmapStopRequested) { break }
            }
            $script:nmapProcess.WaitForExit()

            if ($script:nmapStopRequested) {
                $lblNmapStatus.Text = "Zatrzymano"
                Write-Log "Skanowanie Nmap przerwane przez uzytkownika." "WARN"
            } elseif ($script:nmapProcess.ExitCode -eq 0) {
                $pbNmapProgress.Value = 100
                $lblNmapStatus.Text = "Zakonczono (100%)"
                if (Test-Path $xmlPath) {
                    try {
                        [xml]$xDoc = Get-Content -LiteralPath $xmlPath -Raw -Encoding UTF8
                        $hostsUp = @($xDoc.nmaprun.host | Where-Object { $_.status.state -eq 'up' })
                        $openPortsCount = 0
                        foreach ($h in $hostsUp) {
                            $openPortsCount += @($h.ports.port | Where-Object { $_.state.state -eq 'open' }).Count
                        }
                        Write-Log "Nmap zakonczony pomyslnie. Aktywnych hostow: $($hostsUp.Count), otwartych portow: $openPortsCount." "OK"
                    } catch {
                        Write-Log "Nmap zakonczony pomyslnie." "OK"
                    }
                } else {
                    Write-Log "Nmap zakonczony pomyslnie." "OK"
                }
            } else {
                $lblNmapStatus.Text = "Blad ($($script:nmapProcess.ExitCode))"
                Write-Log "Nmap zakonczyl prace z kodem: $($script:nmapProcess.ExitCode)" "ERROR"
            }
        } catch {
            Write-Log "Blad uruchamiania Nmap: $($_.Exception.Message)" "ERROR"
            $lblNmapStatus.Text = "Blad"
        } finally {
            $btnNmapStart.IsEnabled = $true
            $btnNmapStop.IsEnabled = $false
            $script:nmapProcess = $null
        }
    })
}
