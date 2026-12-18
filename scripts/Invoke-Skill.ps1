<#
.SYNOPSIS
PowerShell runner for standalone skill repository api-legacy-monolith-strangler.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/api-legacy-monolith-strangler'
)

$ErrorActionPreference = 'Stop'
$SkillId = '050'
$SkillSlug = 'api-legacy-monolith-strangler'
$RepoUrl = 'https://github.com/vbc-official/api-legacy-monolith-strangler.git'

$RequiredInputs = @(
    @{ Field = 'Legacy Inventory'; Detail = 'Target endpoints/domains, database tables, shared sessions/auth, and coupling points.' },
    @{ Field = 'Edge Proxy'; Detail = 'API Gateway or reverse proxy (Envoy, Kong, Nginx, Cloudflare, AWS ALB) capable of path/header routing.' },
    @{ Field = 'Data Ownership Plan'; Detail = 'How the extracted service reads/writes data during transition (API bridge, CDC/Debezium, or shared DB with schema boundary).' },
    @{ Field = 'Parity Criteria'; Detail = 'Response diffing rules, latency/error budgets, and rollback triggers.' }
)
$Checklist = @(
    'Domain seam map and phased Strangler Fig cutover plan.',
    'Edge proxy routing config with instant rollback capability.',
    'Anti-Corruption Layer and single-writer data sync strategy.',
    'Shadow/canary parity report and legacy decommission checklist.'
)

$WorkflowSteps = @(
    @{ Step = 'Identify Seams and Select First Vertical Slice'; Actions = @('Map domain boundaries and dependencies; pick a cohesive, high-value, low-coupling slice (avoid starting with the most entangled core table).', 'Introduce an edge proxy in front of the monolith if one does not already exist, routing 100% of traffic to the monolith initially.') },
    @{ Step = 'Build Anti-Corruption Layer and Shared Auth Bridge'; Actions = @('Ensure the new service validates the exact same session/JWT tokens as the monolith so users experience seamless auth.', 'Isolate legacy data formats behind an ACL adapter so legacy column names and status codes do not pollute the new domain model.') },
    @{ Step = 'Synchronize Data Safely During Transition'; Actions = @('Start by syncing legacy DB writes to the new service''s datastore via CDC (Debezium) or outbox events.', 'Avoid uncontrolled bidirectional dual-writes; designate a single source of truth for each entity at every phase.') },
    @{ Step = 'Verify Parity with Shadow Traffic and Canary Cutover'; Actions = @('Mirror read traffic (shadow/dark traffic) to the new service asynchronously and diff status codes, payloads, and latencies against the monolith.', 'Shift live traffic gradually (1% -> 10% -> 50% -> 100%) using weighted routing or feature flags, keeping instant proxy rollback ready.') },
    @{ Step = 'Decommission Legacy Code and Data Paths'; Actions = @('Once 100% traffic is stable on the new service for the burn-in window, switch writes exclusively to the new service.', 'Remove dead routes, sync bridges, and deprecated tables from the monolith.') }
)
$Rules = @(
    'Never do a big-bang cutover without shadow read verification or canary percentage rollout.',
    'Maintain a single writer (source of truth) per table/entity at every migration stage to prevent split-brain data corruption.',
    'Every cutover step must have a tested < 1-minute rollback via proxy route or feature flag.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Incrementally Modernizing Legacy Monoliths via Strangler Fig Pattern'
            Category = 'Backend & API Architecture'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
