# pressplay.ps1 <pid>...: 1.1.6 opens Unity's resolution dialog on every launch. Tick "Windowed" and press "Play!" with
# window messages aimed at that process's own dialog (never touches the user's mouse/keyboard or other windows).
param([Parameter(ValueFromRemainingArguments=$true)][int[]]$Pids)
Add-Type @'
using System; using System.Text; using System.Collections.Generic; using System.Runtime.InteropServices;
public static class Dlg {
  delegate bool E(IntPtr h, IntPtr l);
  [DllImport("user32")] static extern bool EnumWindows(E e, IntPtr l);
  [DllImport("user32")] static extern bool EnumChildWindows(IntPtr p, E e, IntPtr l);
  [DllImport("user32")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
  [DllImport("user32", CharSet=CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32", CharSet=CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  [DllImport("user32")] static extern IntPtr SendMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32")] static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  static string T(IntPtr h){ var s=new StringBuilder(256); GetWindowText(h,s,256); return s.ToString(); }
  static string C(IntPtr h){ var s=new StringBuilder(256); GetClassName(h,s,256); return s.ToString(); }
  public static bool Press(uint pid){
    bool done=false;
    EnumWindows((h,l)=>{ uint p; GetWindowThreadProcessId(h,out p);
      if(p!=pid || C(h)!="#32770" || !T(h).EndsWith("Configuration")) return true;
      var all=new List<IntPtr>(); EnumChildWindows(h,(c,x)=>{ all.Add(c); return true; }, IntPtr.Zero);
      foreach(var c in all) if(T(c)=="Windowed" && SendMessage(c,0xF0,IntPtr.Zero,IntPtr.Zero)==IntPtr.Zero) SendMessage(c,0xF5,IntPtr.Zero,IntPtr.Zero);
      foreach(var c in all) if(T(c).StartsWith("Play")) { PostMessage(c,0xF5,IntPtr.Zero,IntPtr.Zero); done=true; }
      return true; }, IntPtr.Zero);
    return done; }
}
'@
foreach ($p in $Pids) { for ($i = 0; $i -lt 40; $i++) { if ([Dlg]::Press($p)) { "pressed Play for $p"; break }; Start-Sleep -Milliseconds 250 } }
