#Requires -Version 7.4
# The owner runs this before signing a phase. It prints facts; it stages nothing and commits nothing.
param([Parameter(Mandatory)][int]$Phase, [Parameter(Mandatory)][string]$RepoPath)
Set-Location $RepoPath
"1. Signed baselines";            git verify-tag intent-v1; git verify-tag "test-freeze-$Phase"
"2. Tests unchanged since freeze (must print nothing)"; git diff --stat "test-freeze-$Phase" -- tests/ templates/tests.catalogue.csv
"3. Protected paths unchanged (must print nothing)";    git status --porcelain -- .claude/ rules/ templates/INTENT.txt CLAUDE.md
"4. Gate recomputed here, by you"; Invoke-Build Done
"5. Chain against the last signed head"; Invoke-Build VerifyChain
"6. What is staged, by path";      git diff --cached --stat
"7. Anything not staged or untracked (review each)"; git status --porcelain
"8. Open blocks (must be none)";   Import-Csv ./known-blocks.csv | Where-Object { -not $_.outcome } | Format-Table time, label, action
"Sign only if 2, 3 and 8 print nothing and 4 and 5 pass. Then: git commit -S; git tag -s phase-$Phase; git push --follow-tags"
