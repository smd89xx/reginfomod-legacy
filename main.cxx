#include <iostream>
#include <windows.h>
#include "resource.h"
#include <shellapi.h>

using namespace std;

#define IDX_USER	1
#define IDX_ORG		2

int main(int argc, char** argv)
{
	DWORD dwMajorVersion;
	DWORD dwBuild;
	DWORD dwRawVersion = GetVersion();
	dwMajorVersion = (DWORD)(LOBYTE(LOWORD(dwRawVersion)));
	dwBuild = (DWORD)(HIWORD(dwRawVersion));
	if (dwMajorVersion != 4)
	{
		char abortMsg[246];
		LoadString(GetModuleHandle(NULL),IDS_ABORTL1,abortMsg,sizeof(abortMsg));
		char redirect[58];
		LoadString(GetModuleHandle(NULL),IDS_REDIRECT,redirect,sizeof(redirect));
		MessageBox(NULL,abortMsg,"Invalid Version",MB_OK+MB_ICONSTOP);
		ShellExecute(NULL,"open",redirect,NULL,NULL,SW_SHOWNORMAL);
		exit(1);
	}
	if (argc < 3)
	{
		char argsStr[125];
		LoadString(GetModuleHandle(NULL),IDS_MOREARGS,argsStr,sizeof(argsStr));
		cerr << argsStr << endl;
		exit(1);
	}
	char regKey[48];
	LoadString(GetModuleHandle(NULL),IDS_USRNT,regKey,sizeof(regKey));
	if (dwBuild != 1381)
	{
		LoadString(GetModuleHandle(NULL),IDS_USR9X,regKey,sizeof(regKey));
	}
	HKEY phkRegKey;
	char usrValName[16];
	LoadString(GetModuleHandle(NULL),IDS_VALUSR,usrValName,sizeof(usrValName));
	char orgValName[23];
	LoadString(GetModuleHandle(NULL),IDS_VALORG,orgValName,sizeof(orgValName));
	RegOpenKeyEx(HKEY_LOCAL_MACHINE,regKey,0,KEY_SET_VALUE,&phkRegKey);
	DWORD inpUsrSz = 0;
	DWORD inpOrgSz = 0;
	while (true)
	{
		if (argv[IDX_USER][inpUsrSz] == '\0')
		{
			inpUsrSz++;
			break;
		}
		inpUsrSz++;
	}
	while (true)
	{
		if (argv[IDX_ORG][inpOrgSz] == '\0')
		{
			inpOrgSz++;
			break;
		}
		inpOrgSz++;
	}
	RegSetValueEx(phkRegKey,usrValName,0,REG_SZ,(const unsigned char*)argv[IDX_USER],inpUsrSz+1);
	RegSetValueEx(phkRegKey,orgValName,0,REG_SZ,(const unsigned char*)argv[IDX_ORG],inpOrgSz+1);
	char confStr[49];
	LoadString(GetModuleHandle(NULL),IDS_FINALIZE,confStr,sizeof(confStr));
	cout << confStr << endl;
	return 0;
}