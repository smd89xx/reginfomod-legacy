VERSION 5.00
Begin VB.Form maindlg 
   BorderStyle     =   1  'Fixed Single
   Caption         =   "Windows Registered User Info Modifier"
   ClientHeight    =   1800
   ClientLeft      =   45
   ClientTop       =   435
   ClientWidth     =   6960
   Icon            =   "maindlg.frx":0000
   LinkTopic       =   "Form1"
   MaxButton       =   0   'False
   ScaleHeight     =   1800
   ScaleWidth      =   6960
   StartUpPosition =   3  'Windows Default
   Begin VB.CommandButton cmdWrite 
      Caption         =   "&Store Updated Info"
      Height          =   375
      Left            =   3480
      TabIndex        =   5
      Top             =   1320
      Width           =   2055
   End
   Begin VB.CommandButton cmdRestore 
      Caption         =   "&Get Currently Stored Info"
      Height          =   375
      Left            =   1320
      TabIndex        =   4
      Top             =   1320
      Width           =   2055
   End
   Begin VB.TextBox orgInput 
      Height          =   285
      Index           =   1
      Left            =   120
      TabIndex        =   3
      Text            =   "string.org.name"
      Top             =   960
      Width           =   6735
   End
   Begin VB.TextBox usrInput 
      Height          =   285
      Index           =   0
      Left            =   120
      TabIndex        =   1
      Text            =   "string.usr.name"
      Top             =   360
      Width           =   6735
   End
   Begin VB.Label Label1 
      Caption         =   "Registered Organization:"
      Height          =   255
      Index           =   1
      Left            =   120
      TabIndex        =   2
      Top             =   720
      Width           =   1815
   End
   Begin VB.Label Label1 
      Caption         =   "Registered Owner:"
      Height          =   255
      Index           =   0
      Left            =   120
      TabIndex        =   0
      Top             =   120
      Width           =   1335
   End
End
Attribute VB_Name = "maindlg"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
Dim BaseKey As String
Dim msxml As New MSXML2.DOMDocument
Dim wsh As Object
Dim RegOrgKey As String
Dim RegUsrKey As String
Private Type OSVERSIONINFO
    dwOSVersionInfoSize As Long
    dwMajorVersion As Long
    dwMinorVersion As Long
    dwBuildNumber As Long
    dwPlatformId As Long
    szCSDVersion As String * 128
End Type
Private Declare Function GetVersionEx Lib "kernel32" Alias "GetVersionExA" (lpVersionInformation As OSVERSIONINFO) As Long
Dim ShouldWarn As Boolean
Private Sub cmdRestore_Click()
    On Error GoTo Perms
    If ShouldWarn Then
        DialogResult = MsgBox(msxml.selectSingleNode("/rinmod/msgtbl/body/confcz").Text, vbExclamation + vbYesNo, msxml.selectSingleNode("/rinmod/msgtbl/title/conf").Text)
        If DialogResult = vbNo Then
            Exit Sub
        End If
    End If
    usrInput(0).Text = wsh.RegRead(RegUsrKey)
    orgInput(1).Text = wsh.RegRead(RegOrgKey)
    wsh.RegWrite RegUsrKey, usrInput(0).Text, "REG_SZ"
    If ShouldWarn Then
        MsgBox msxml.selectSingleNode("/rinmod/msgtbl/body/io").Text, vbInformation, msxml.selectSingleNode("/rinmod/msgtbl/title/io").Text
    End If
    Exit Sub
Perms:
    MsgBox msxml.selectSingleNode("/rinmod/msgtbl/body/accerr").Text, vbCritical, msxml.selectSingleNode("/rinmod/msgtbl/title/accerr").Text
    cmdRestore.Enabled = False
    cmdWrite.Enabled = False
    usrInput(0).Enabled = False
    orgInput(1).Enabled = False
    Exit Sub
End Sub

Private Sub cmdWrite_Click()
    DialogResult = MsgBox(msxml.selectSingleNode("/rinmod/msgtbl/body/confhklm").Text, vbExclamation + vbYesNo, msxml.selectSingleNode("/rinmod/msgtbl/title/conf").Text)
    If DialogResult = vbNo Then
        Exit Sub
    End If
    If Len(usrInput(0).Text) > 52 Or Len(orgInput(1).Text) > 52 Then
        DialogResult = MsgBox(msxml.selectSingleNode("/rinmod/msgtbl/body/conf52").Text, vbExclamation + vbYesNo, msxml.selectSingleNode("/rinmod/msgtbl/title/conf").Text)
        If DialogResult = vbNo Then
            Exit Sub
        End If
    End If
    wsh.RegWrite RegUsrKey, usrInput(0).Text, "REG_SZ"
    wsh.RegWrite RegOrgKey, orgInput(1).Text, "REG_SZ"
    MsgBox msxml.selectSingleNode("/rinmod/msgtbl/body/io").Text, vbInformation, msxml.selectSingleNode("/rinmod/msgtbl/title/io").Text
End Sub

Private Sub Form_Load()
    msxml.Load "config.xml"
    Set wsh = CreateObject("WScript.Shell")
    Dim osinfo As OSVERSIONINFO
    osinfo.dwOSVersionInfoSize = Len(osinfo)
    GetVersionEx osinfo
    Dim KeyBase As String
    KeyBase = msxml.selectSingleNode("rinmod/reg/keys/nt").Text
    If osinfo.dwMajorVersion = 4 And Not osinfo.dwBuildNumber = 1381 Then
        KeyBase = msxml.selectSingleNode("rinmod/reg/keys/w9x").Text
    ElseIf osinfo.dwMajorVersion > 4 Then
        Dim ProcArch As String
        ProcArch = Environ("WinDir")
        Dim fso As Object
        Set fso = CreateObject("Scripting.FileSystemObject")
        If fso.FolderExists(ProcArch & "\SysWOW64") Then
            MsgBox msxml.selectSingleNode("/rinmod/msgtbl/body/version").Text, vbInformation, msxml.selectSingleNode("/rinmod/msgtbl/title/version").Text
        End If
    End If
    RegOrgKey = KeyBase & msxml.selectSingleNode("rinmod/reg/values/org").Text
    RegUsrKey = KeyBase & msxml.selectSingleNode("rinmod/reg/values/usr").Text
    ShouldWarn = False
    Call cmdRestore_Click
    ShouldWarn = True
End Sub
