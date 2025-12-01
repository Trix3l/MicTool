' Tutore MicTool Launcher
Set oShell = CreateObject("WScript.Shell")
Set oFSO = CreateObject("Scripting.FileSystemObject")

' Get script directory
scriptPath = WScript.ScriptFullName
scriptDir = oFSO.GetParentFolderName(scriptPath) & "\"

' Check if running as admin
Function IsAdmin()
    On Error Resume Next
    oShell.RegRead "HKEY_USERS\S-1-5-19\Environment\TEMP"
    IsAdmin = (Err.Number = 0)
    On Error GoTo 0
End Function

' Request admin if needed
If Not IsAdmin() Then
    On Error Resume Next
    oShell.Run "powershell -Command ""Start-Process wscript.exe -ArgumentList '""" & Chr(34) & scriptPath & Chr(34) & """' -Verb RunAs""", 0, False
    On Error GoTo 0
    WScript.Quit
End If

' Check if HTA exists
htaPath = scriptDir & "MicTool.hta"
If Not oFSO.FileExists(htaPath) Then
    MsgBox "Nie znaleziono pliku MicTool.hta!" & vbCrLf & "Sciezka: " & htaPath, vbCritical, "Blad"
    WScript.Quit
End If

' Set working directory to script folder
oShell.CurrentDirectory = scriptDir

' Run HTA with full path - use window style 1 (normal window)
On Error Resume Next
oShell.Run "mshta.exe """ & htaPath & """", 1, False
If Err.Number <> 0 Then
    MsgBox "Błąd uruchamiania HTA: " & Err.Description & vbCrLf & "Sciezka: " & htaPath, vbCritical, "Blad"
End If
On Error GoTo 0

