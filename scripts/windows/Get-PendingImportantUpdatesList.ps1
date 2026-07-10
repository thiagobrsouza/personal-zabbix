try {
    $Session  = New-Object -ComObject Microsoft.Update.Session
    $Searcher = $Session.CreateUpdateSearcher()
    $Result   = $Searcher.Search("IsInstalled=0 and IsHidden=0 and Type='Software'")

    $Important = $Result.Updates | Where-Object {
        ($_.MsrcSeverity -eq 'Critical' -or $_.MsrcSeverity -eq 'Important' -or $_.AutoSelectOnWebSites -eq $true) -and
        (($_.Categories | Where-Object { $_.Name -eq 'Definition Updates' }).Count -eq 0)
    }

    if ($Important.Count -eq 0) {
        Write-Output "Nenhuma atualização importante pendente"
    } else {
        ($Important | Select-Object -ExpandProperty Title) -join "`n"
    }
}
catch {
    Write-Output "ERRO ao consultar Windows Update: $($_.Exception.Message)"
}