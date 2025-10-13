# Windows Registered Info Modifier (Legacy Version)

Simple application to modify registered user information displayed in places like `winver.exe`.

This version was designed for use with Windows NT 4 and Windows 9x, as they do not support .net Framework 2.0. It functions perfectly fine on any 32-bit version of Windows afterwards, but not 64-bit, as it cannot write to the 64-bit Registry. For a version that can, [click here](https://www.github.com/smd89xx/reginfomod).

---

## System Requirements

- Running
	- Windows NT 4, Windows 95/98(SE)/ME, or later
	- An x86 processor
	- The Microsoft Visual Basic Virtual Machine, version 6.0
- Building
	- All listed prior
	- Microsoft Visual Studio 6.0

<hr>

## How 2 Build

1. Open workspace
1. Click  <code><u>F</u>ile → Ma<u>k</u>e reginfomod_legacy.exe...</code>
1. Navigate to your chosen save path

There should be a binary there if nothing went wrong.