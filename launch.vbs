Option Explicit
Dim fso, sh, dir, bat, q, rc
Set fso = CreateObject("Scripting.FileSystemObject")
Set sh  = CreateObject("WScript.Shell")
dir = fso.GetParentFolderName(WScript.ScriptFullName)
bat = fso.BuildPath(dir, "F.SOCIETY.bat")
If Not fso.FileExists(bat) Then
    MsgBox "F.SOCIETY.bat est introuvable a cote du lanceur.", 16, "F.SOCIETY"
    WScript.Quit 2
End If
sh.CurrentDirectory = dir
q = Chr(34)
rc = sh.Run(q & bat & q & " h", 0, True)
If rc <> 0 Then MsgBox "Le script s'est arrete. Code : " & rc, 16, "F.SOCIETY"
