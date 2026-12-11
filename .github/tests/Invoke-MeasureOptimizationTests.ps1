[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$CaseFile,

    [string]$Server,
    [string]$Database,
    [string]$AdomdDllPath = $env:ADOMD_DLL_PATH,
    [string]$ReportPath,
    [switch]$ValidateOnly,
    [switch]$Quick,
    [int]$WarmupCount = 1,
    [int]$RepeatCount = 5
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Assert-CaseManifest {
    param([Parameter(Mandatory = $true)]$Manifest)

    if ($Manifest.schemaVersion -ne 1) {
        throw "Unsupported or missing schemaVersion in the measure optimization manifest."
    }

    $cases = @($Manifest.cases)
    if ($cases.Count -eq 0) {
        throw "The measure optimization manifest must contain at least one case."
    }

    $caseNames = @{}
    foreach ($case in $cases) {
        foreach ($property in @(
            'name',
            'measure',
            'baselineExpression',
            'optimizedExpression',
            'dimensions',
            'filters',
            'absoluteTolerance',
            'relativeTolerance'
        )) {
            if ($null -eq $case.PSObject.Properties[$property]) {
                throw "Case '$($case.name)' is missing required property '$property'."
            }
        }

        if ([string]::IsNullOrWhiteSpace([string]$case.name) -or
            [string]::IsNullOrWhiteSpace([string]$case.measure)) {
            throw "Each case must have a non-empty name and measure."
        }
        if ($caseNames.ContainsKey([string]$case.name)) {
            throw "Duplicate case name '$($case.name)'."
        }
        $caseNames[[string]$case.name] = $true

        foreach ($expressionProperty in @('baselineExpression', 'optimizedExpression')) {
            if ([string]::IsNullOrWhiteSpace([string]$case.$expressionProperty)) {
                throw "Case '$($case.name)' has an empty $expressionProperty."
            }
        }

        foreach ($dimension in @($case.dimensions)) {
            if ([string]$dimension -notmatch "^'[^']+'\[[^\]]+\]$") {
                throw "Case '$($case.name)' has an invalid dimension reference '$dimension'. Use a quoted table and column, such as 'Calendar'[Year]."
            }
        }
        foreach ($filter in @($case.filters)) {
            if ([string]::IsNullOrWhiteSpace([string]$filter)) {
                throw "Case '$($case.name)' contains an empty filter expression."
            }
        }

        foreach ($toleranceProperty in @('absoluteTolerance', 'relativeTolerance')) {
            $tolerance = 0.0
            if (-not [double]::TryParse(
                [string]$case.$toleranceProperty,
                [Globalization.NumberStyles]::Float,
                [Globalization.CultureInfo]::InvariantCulture,
                [ref]$tolerance
            ) -or $tolerance -lt 0) {
                throw "Case '$($case.name)' has an invalid non-negative $toleranceProperty."
            }
        }
    }

    return $cases
}

function New-MeasureQuery {
    param(
        [Parameter(Mandatory = $true)]$Case,
        [Parameter(Mandatory = $true)]
        [ValidateSet('Compare', 'Baseline', 'Optimized')]
        [string]$Variant
    )

    $arguments = @()
    $arguments += @($Case.dimensions)
    $arguments += @($Case.filters)

    if ($Variant -eq 'Compare') {
        $definitions = @"
DEFINE
    MEASURE 'Medidas'[__optimization_test_baseline] = $($Case.baselineExpression)
    MEASURE 'Medidas'[__optimization_test_optimized] = $($Case.optimizedExpression)
"@
        $arguments += @(
            '"__Baseline", [__optimization_test_baseline]',
            '"__Optimized", [__optimization_test_optimized]'
        )
    }
    else {
        $expression = if ($Variant -eq 'Baseline') {
            $Case.baselineExpression
        }
        else {
            $Case.optimizedExpression
        }
        $definitions = @"
DEFINE
    MEASURE 'Medidas'[__optimization_test_value] = $expression
"@
        $arguments += '"__Value", [__optimization_test_value]'
    }

    $argumentText = $arguments -join ",`r`n    "
    return @"
$definitions
EVALUATE
SUMMARIZECOLUMNS(
    $argumentText
)
"@
}

function Invoke-DaxQuery {
    param(
        [Parameter(Mandatory = $true)]$Connection,
        [Parameter(Mandatory = $true)][string]$Query,
        [Parameter(Mandatory = $true)][int]$DimensionCount,
        [Parameter(Mandatory = $true)][int]$ValueColumnCount
    )

    $rows = [System.Collections.Generic.List[object]]::new()
    $command = $Connection.CreateCommand()
    $command.CommandText = $Query
    $stopwatch = [Diagnostics.Stopwatch]::StartNew()
    $reader = $null
    try {
        $reader = $command.ExecuteReader()
        while ($reader.Read()) {
            $dimensions = @()
            for ($index = 0; $index -lt $DimensionCount; $index++) {
                $value = $reader.GetValue($index)
                $dimensions += $(if ($value -is [DBNull]) { $null } else { $value })
            }

            $values = @()
            for ($index = 0; $index -lt $ValueColumnCount; $index++) {
                $value = $reader.GetValue($DimensionCount + $index)
                $values += $(if ($value -is [DBNull]) { $null } else { $value })
            }

            $rows.Add([pscustomobject]@{
                Dimensions = $dimensions
                Values     = $values
            })
        }
    }
    finally {
        if ($null -ne $reader) {
            $reader.Dispose()
        }
        $command.Dispose()
        $stopwatch.Stop()
    }

    return [pscustomobject]@{
        Rows      = $rows.ToArray()
        ElapsedMs = $stopwatch.Elapsed.TotalMilliseconds
    }
}

function Get-RowKey {
    param([object[]]$Values)

    $parts = foreach ($value in $Values) {
        $text = if ($null -eq $value) {
            '<BLANK>'
        }
        else {
            [Convert]::ToString($value, [Globalization.CultureInfo]::InvariantCulture)
        }
        '{0}:{1}' -f $text.Length, $text
    }
    return [string]::Join('', [string[]]$parts)
}

function Format-DimensionContext {
    param(
        [string[]]$ColumnNames,
        [object[]]$Values
    )

    $parts = for ($index = 0; $index -lt $ColumnNames.Count; $index++) {
        $value = if ($null -eq $Values[$index]) {
            '<BLANK>'
        }
        else {
            [Convert]::ToString($Values[$index], [Globalization.CultureInfo]::InvariantCulture)
        }
        '{0}={1}' -f $ColumnNames[$index], $value
    }
    return [string]::Join('; ', [string[]]$parts)
}

function Test-NumericValue {
    param($Value)

    if ($null -eq $Value) {
        return $false
    }
    return @(
        [byte], [sbyte], [int16], [uint16], [int32], [uint32],
        [int64], [uint64], [single], [double], [decimal]
    ) -contains $Value.GetType()
}

function Get-Median {
    param([double[]]$Values)

    $sorted = @($Values | Sort-Object)
    $middle = [int][Math]::Floor($sorted.Count / 2)
    if ($sorted.Count % 2 -eq 0) {
        return ($sorted[$middle - 1] + $sorted[$middle]) / 2
    }
    return $sorted[$middle]
}

function Format-Number {
    param($Value)

    if ($null -eq $Value) {
        return 'n/a'
    }
    return ([double]$Value).ToString('0.###', [Globalization.CultureInfo]::InvariantCulture)
}

if (-not (Test-Path -LiteralPath $CaseFile -PathType Leaf)) {
    throw "Case file not found: $CaseFile"
}
if ($WarmupCount -lt 0 -or $RepeatCount -lt 1) {
    throw 'WarmupCount must be non-negative and RepeatCount must be at least 1.'
}

$manifest = Get-Content -LiteralPath $CaseFile -Raw -Encoding UTF8 | ConvertFrom-Json
$cases = @(Assert-CaseManifest -Manifest $manifest)
if ($ValidateOnly) {
    Write-Output "Manifest valid: $($cases.Count) case(s)."
    return
}

if ([string]::IsNullOrWhiteSpace($Server) -or [string]::IsNullOrWhiteSpace($Database)) {
    throw 'Server and Database are required unless -ValidateOnly is specified.'
}
if ([string]::IsNullOrWhiteSpace($AdomdDllPath) -or
    -not (Test-Path -LiteralPath $AdomdDllPath -PathType Leaf)) {
    throw 'Provide the path to Microsoft.AnalysisServices.AdomdClient.dll with -AdomdDllPath or ADOMD_DLL_PATH.'
}

Add-Type -Path (Resolve-Path -LiteralPath $AdomdDllPath).Path
$connectionString = "Data Source=$Server;Initial Catalog=$Database;Integrated Security=SSPI;"
$connection = [Microsoft.AnalysisServices.AdomdClient.AdomdConnection]::new($connectionString)
$caseResults = [System.Collections.Generic.List[object]]::new()
$allPassed = $true

try {
    $connection.Open()
    foreach ($case in $cases) {
        $dimensionCount = @($case.dimensions).Count
        $comparison = Invoke-DaxQuery `
            -Connection $connection `
            -Query (New-MeasureQuery -Case $case -Variant Compare) `
            -DimensionCount $dimensionCount `
            -ValueColumnCount 2
        if ($comparison.Rows.Count -eq 0) {
            throw "Case '$($case.name)' returned no groups; choose a filter context with at least one result."
        }

        $baselineRows = @{}
        $optimizedRows = @{}
        $groupDimensions = @{}
        foreach ($row in $comparison.Rows) {
            $key = Get-RowKey -Values $row.Dimensions
            $baselineRows[$key] = $row.Values[0]
            $optimizedRows[$key] = $row.Values[1]
            $groupDimensions[$key] = $row.Dimensions
        }

        $baselineTimes = [System.Collections.Generic.List[double]]::new()
        $optimizedTimes = [System.Collections.Generic.List[double]]::new()
        if (-not $Quick) {
            $baselineExpressionQuery = New-MeasureQuery -Case $case -Variant Baseline
            $optimizedExpressionQuery = New-MeasureQuery -Case $case -Variant Optimized
            for ($warmup = 0; $warmup -lt $WarmupCount; $warmup++) {
                Invoke-DaxQuery -Connection $connection -Query $baselineExpressionQuery `
                    -DimensionCount $dimensionCount -ValueColumnCount 1 | Out-Null
                Invoke-DaxQuery -Connection $connection -Query $optimizedExpressionQuery `
                    -DimensionCount $dimensionCount -ValueColumnCount 1 | Out-Null
            }

            for ($run = 0; $run -lt $RepeatCount; $run++) {
                $queries = if ($run % 2 -eq 0) {
                    @(
                        @{ Variant = 'Baseline'; Query = $baselineExpressionQuery },
                        @{ Variant = 'Optimized'; Query = $optimizedExpressionQuery }
                    )
                }
                else {
                    @(
                        @{ Variant = 'Optimized'; Query = $optimizedExpressionQuery },
                        @{ Variant = 'Baseline'; Query = $baselineExpressionQuery }
                    )
                }

                foreach ($query in $queries) {
                    $timing = Invoke-DaxQuery -Connection $connection -Query $query.Query `
                        -DimensionCount $dimensionCount -ValueColumnCount 1
                    if ($query.Variant -eq 'Baseline') {
                        $baselineTimes.Add($timing.ElapsedMs)
                    }
                    else {
                        $optimizedTimes.Add($timing.ElapsedMs)
                    }
                }
            }
        }

        $absoluteTolerance = [double]$case.absoluteTolerance
        $relativeTolerance = [double]$case.relativeTolerance
        $differences = [System.Collections.Generic.List[object]]::new()
        $allKeys = @($baselineRows.Keys) + @($optimizedRows.Keys) | Sort-Object -Unique
        $maxAbsoluteDifference = 0.0

        foreach ($key in $allKeys) {
            $hasBaseline = $baselineRows.ContainsKey($key)
            $hasOptimized = $optimizedRows.ContainsKey($key)
            $dimensionValues = if ($groupDimensions.ContainsKey($key)) {
                $groupDimensions[$key]
            }
            else {
                @()
            }
            $dimensionContext = Format-DimensionContext `
                -ColumnNames @($case.dimensions) `
                -Values $dimensionValues
            if (-not $hasBaseline -or -not $hasOptimized) {
                $differences.Add([pscustomobject]@{
                    Dimensions = $dimensionContext
                    Baseline   = if ($hasBaseline) { $baselineRows[$key] } else { '<missing>' }
                    Optimized  = if ($hasOptimized) { $optimizedRows[$key] } else { '<missing>' }
                    Difference = 'row missing'
                })
                continue
            }

            $baselineValue = $baselineRows[$key]
            $optimizedValue = $optimizedRows[$key]
            if ($null -eq $baselineValue -or $null -eq $optimizedValue) {
                if ($null -ne $baselineValue -or $null -ne $optimizedValue) {
                    $differences.Add([pscustomobject]@{
                        Dimensions = $dimensionContext
                        Baseline   = $baselineValue
                        Optimized  = $optimizedValue
                        Difference = 'blank mismatch'
                    })
                }
                continue
            }

            if ((Test-NumericValue -Value $baselineValue) -and (Test-NumericValue -Value $optimizedValue)) {
                $absoluteDifference = [Math]::Abs(
                    [double]$baselineValue - [double]$optimizedValue
                )
                $maxAbsoluteDifference = [Math]::Max($maxAbsoluteDifference, $absoluteDifference)
                $allowedDifference = [Math]::Max(
                    $absoluteTolerance,
                    $relativeTolerance * [Math]::Max(
                        [Math]::Abs([double]$baselineValue),
                        [Math]::Abs([double]$optimizedValue)
                    )
                )
                if ($absoluteDifference -gt $allowedDifference) {
                    $differences.Add([pscustomobject]@{
                        Dimensions  = $dimensionContext
                        Baseline    = $baselineValue
                        Optimized   = $optimizedValue
                        Difference  = $absoluteDifference
                    })
                }
            }
            elseif ([string]$baselineValue -cne [string]$optimizedValue) {
                $differences.Add([pscustomobject]@{
                    Dimensions = $dimensionContext
                    Baseline   = $baselineValue
                    Optimized  = $optimizedValue
                    Difference = 'value mismatch'
                })
            }
        }

        $baselineMedian = if ($Quick) {
            $null
        }
        else {
            Get-Median -Values $baselineTimes.ToArray()
        }
        $optimizedMedian = if ($Quick) {
            $null
        }
        else {
            Get-Median -Values $optimizedTimes.ToArray()
        }
        $clientChangePercent = if ($null -ne $baselineMedian -and $baselineMedian -gt 0) {
            (($baselineMedian - $optimizedMedian) / $baselineMedian) * 100
        }
        else {
            $null
        }
        $passed = $differences.Count -eq 0
        if (-not $passed) {
            $allPassed = $false
        }

        $caseResults.Add([pscustomobject]@{
            Name                  = $case.name
            Measure               = $case.measure
            GroupingDimensions    = @($case.dimensions) -join ', '
            Filters               = if (@($case.filters).Count -eq 0) { 'none' } else { @($case.filters) -join '; ' }
            GroupCount            = $allKeys.Count
            Passed                = $passed
            MaxAbsoluteDifference = $maxAbsoluteDifference
            PerformanceMeasured   = -not [bool]$Quick
            BaselineMedianMs      = $baselineMedian
            OptimizedMedianMs     = $optimizedMedian
            ClientChangePercent   = $clientChangePercent
            Differences           = $differences.ToArray()
        })
    }
}
finally {
    if ($connection.State -ne [System.Data.ConnectionState]::Closed) {
        $connection.Close()
    }
    $connection.Dispose()
}

$reportLines = [System.Collections.Generic.List[string]]::new()
$reportLines.Add('# DAX measure optimization results')
$reportLines.Add('')
$reportLines.Add(('Mode: {0}' -f $(if ($Quick) { 'Quick — value equivalence only; performance not measured.' } else { 'Benchmark — value equivalence and client-observed timing.' })))
$reportLines.Add('')
$reportLines.Add('Numeric equivalence is checked per output group with the configured absolute/relative tolerance. Median timings are client-observed query latency, including result retrieval; they are not Server Timings and are not proof of an engine-level performance gain.')
$reportLines.Add('')
$reportLines.Add('| Measure | Case | Dimensions | Filters | Groups | Values | Max absolute delta | Baseline median (ms) | Optimized median (ms) | Client latency change |')
$reportLines.Add('|---|---|---|---|---:|---|---:|---:|---:|---:|')
foreach ($result in $caseResults) {
    $valueStatus = if ($result.Passed) { 'PASS' } else { 'FAIL' }
    $dimensions = $result.GroupingDimensions.Replace('|', '\|').Replace("`r", ' ').Replace("`n", ' ')
    $filters = $result.Filters.Replace('|', '\|').Replace("`r", ' ').Replace("`n", ' ')
    $latencyChange = if ($null -eq $result.ClientChangePercent) {
        'n/a'
    }
    else {
        '{0}%' -f (Format-Number -Value $result.ClientChangePercent)
    }
    $reportLines.Add(
        ('| {0} | {1} | {2} | {3} | {4} | {5} | {6} | {7} | {8} | {9} |' -f
        $result.Measure,
        $result.Name,
        $dimensions,
        $filters,
        $result.GroupCount,
        $valueStatus,
        (Format-Number -Value $result.MaxAbsoluteDifference),
        $(if ($result.PerformanceMeasured) { Format-Number -Value $result.BaselineMedianMs } else { 'not measured' }),
        $(if ($result.PerformanceMeasured) { Format-Number -Value $result.OptimizedMedianMs } else { 'not measured' }),
        $latencyChange)
    )

    foreach ($difference in @($result.Differences | Select-Object -First 20)) {
        $reportLines.Add(
            ('- **Mismatch ({0}):** baseline=`{1}`, optimized=`{2}`, delta=`{3}`' -f
                $difference.Dimensions,
                $difference.Baseline,
                $difference.Optimized,
                $difference.Difference)
        )
    }
}
$reportLines.Add('')
$reportLines.Add(('Overall value-equivalence result: **{0}**' -f $(if ($allPassed) { 'PASS' } else { 'FAIL' })))
$reportText = $reportLines -join [Environment]::NewLine
Write-Output $reportText

if (-not [string]::IsNullOrWhiteSpace($ReportPath)) {
    $reportDirectory = Split-Path -Parent $ReportPath
    if (-not [string]::IsNullOrWhiteSpace($reportDirectory) -and
        -not (Test-Path -LiteralPath $reportDirectory -PathType Container)) {
        New-Item -ItemType Directory -Path $reportDirectory -Force | Out-Null
    }
    Set-Content -LiteralPath $ReportPath -Value $reportText -Encoding UTF8
}

if (-not $allPassed) {
    exit 1
}
