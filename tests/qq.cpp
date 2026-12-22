#include <windows.h>
#include <uiautomation.h>
#include <cstdio>
#include <cwchar>
#include <cmath>
#include <algorithm>
#include <cstdlib>
static HWND player; static int area; static DWORD pid;
static BOOL CALLBACK findwin(HWND w, LPARAM){
 DWORD p=0;GetWindowThreadProcessId(w,&p);
 if(p!=pid||!IsWindowVisible(w)||IsIconic(w))return 1;
 RECT r;GetWindowRect(w,&r);int a=(r.right-r.left)*(r.bottom-r.top);
 if(a>area){player=w;area=a;}return 1;
}
int main(int argc,char** argv){
 if(argc!=3)return 1;
 SetProcessDPIAware();pid=atoi(argv[1]);
 EnumWindows(findwin,0); if(!player)return 2;
 RECT win;GetWindowRect(player,&win);
 int width=win.right-win.left, height=win.bottom-win.top;
 if(width<700||height<370)return 3;
 printf("AUDIT QQ area=%dx%d\n",width,height);
 CoInitializeEx(nullptr,COINIT_MULTITHREADED); IUIAutomation *api=nullptr;
 if(FAILED(CoCreateInstance(__uuidof(CUIAutomation),nullptr,CLSCTX_INPROC_SERVER,IID_PPV_ARGS(&api))))return 4;
 IUIAutomationElement *root=nullptr;api->ElementFromHandle(player,&root);if(!root)return 5;
 IUIAutomationCondition *all=nullptr;api->CreateTrueCondition(&all);
 IUIAutomationElementArray *list=nullptr;root->FindAll(TreeScope_Descendants,all,&list);if(!list)return 6;
 int n=0;list->get_Length(&n);printf("AUDIT QQ elements=%d\n",n);
 int x=0,y=0,w=0,h=0;
 for(int i=0;i<n&&i<1500;i++){
  IUIAutomationElement *e=nullptr;list->GetElement(i,&e);if(!e)continue;
  RECT r={0};e->get_CurrentBoundingRectangle(&r);
  BOOL off=1;e->get_CurrentIsOffscreen(&off);
  int type=0;e->get_CurrentControlType(&type);int len=r.right-r.left,tall=r.bottom-r.top;
  if(off||len<=0||tall<=0||r.top<win.bottom-112)continue;
  BSTR name=nullptr;e->get_CurrentName(&name);
  int tag=0;if(name){if(wcsstr(name,L"进度"))tag=1;else if(wcsstr(name,L"暂停"))tag=2;else if(wcsstr(name,L"播放"))tag=3;else if(wcsstr(name,L"下一首"))tag=4;else if(wcsstr(name,L"音量"))tag=5;else if(wcsstr(name,L"Orbit"))tag=6;else if(wcsstr(name,L":"))tag=7;}
  if(!strcmp(argv[2],"scan"))printf("AUDIT qqctrl type=%d tag=%d x=%ld yFromBottom=%ld w=%d h=%d\n",type,tag,r.left-win.left,win.bottom-r.top,len,tall);
  if(type==UIA_PaneControlTypeId && tall>=12 && tall<=25 && len>width*.12 && len<width*.23 && win.bottom-r.top>=28 && win.bottom-r.top<=48 && r.left-win.left>width*.45 && r.right-win.left<width*.75){
   x=r.left;y=r.top;w=len;h=tall;
  }
  if((type==UIA_SliderControlTypeId||type==UIA_ProgressBarControlTypeId||tag==1)&&len>width*.25&&tall<42){
   x=r.left;y=r.top;w=len;h=tall;
  }
 }
 if(!strcmp(argv[2],"scan"))return 0;
 if(!w){printf("AUDIT no normal seek bar found\n");return 7;}
 SetForegroundWindow(player);Sleep(220);
 auto a=atof(argv[2]);
 int px=x+int(w*a),py=y+h/2;
 RECT changed;GetWindowRect(player,&changed);
 if(!EqualRect(&win,&changed)||a<=.02||a>=.98)return 8;
 POINT pt={px,py}; DWORD dest=0;GetWindowThreadProcessId(WindowFromPoint(pt),&dest);
 if(dest!=pid){printf("AUDIT QQ not foreground\n");return 9;}
 SetCursorPos(px,py);Sleep(100);
 mouse_event(MOUSEEVENTF_LEFTDOWN,0,0,0,0);Sleep(100);mouse_event(MOUSEEVENTF_LEFTUP,0,0,0,0);Sleep(100);SetCursorPos(win.left+width/2,win.top+height/2);
 printf("AUDIT QQ progress bar clicked %d %d\n",px-win.left,py-win.top);
 return 0;
}