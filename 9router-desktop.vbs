' 9Router Desktop — hidden launcher
' Jalankan launcher.ps1 tanpa tetingkap terminal.
Option Explicit

Dim fso, sh, scriptDir, ps
Set fso = CreateObject("Scripting.FileSystemObject")
Set sh  = CreateObject("WScript.Shell")

scriptDir = fso.GetParentFolderName(WScript.ScriptFullName)
ps = """" & scriptDir & "\launcher.ps1"""

sh.Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File " & ps, 0, False
