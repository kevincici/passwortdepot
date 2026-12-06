// Passwortdepot-Starter (Windows)
// Startet bei Bedarf den lokalen Dienst (dienst\server.js) unsichtbar und öffnet das Passwortdepot
// als eigenes App-Fenster (Edge oder Chrome im App-Modus). Das Symbol steckt in dieser .exe,
// damit Startmenü und Taskleiste es zuverlässig anzeigen.
// Bauen: csc.exe /target:winexe /win32icon:passwortdepot.ico /out:Passwortdepot.exe Passwortdepot.cs
using System;
using System.Diagnostics;
using System.IO;
using System.Net.Sockets;
using System.Threading;
using System.Windows.Forms;

static class Starter
{
    const int Port = 47811;
    const string Url = "http://127.0.0.1:47811/";

    static bool ServiceUp()
    {
        try { using (var c = new TcpClient()) { var r = c.BeginConnect("127.0.0.1", Port, null, null); return r.AsyncWaitHandle.WaitOne(300) && c.Connected; } }
        catch { return false; }
    }

    [STAThread]
    static void Main()
    {
        string dir = AppDomain.CurrentDomain.BaseDirectory;
        string server = Path.Combine(dir, "dienst", "server.js");

        if (!ServiceUp())
        {
            if (!File.Exists(server))
            {
                MessageBox.Show("Der Passwortdepot-Dienst wurde nicht gefunden:\n" + server, "Passwortdepot", MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }
            try
            {
                var psi = new ProcessStartInfo("node", "\"" + server + "\"") { UseShellExecute = false, CreateNoWindow = true, WindowStyle = ProcessWindowStyle.Hidden, WorkingDirectory = Path.GetDirectoryName(server) };
                Process.Start(psi);
            }
            catch (Exception e)
            {
                MessageBox.Show("Der Dienst konnte nicht gestartet werden (ist Node.js installiert?).\n\n" + e.Message, "Passwortdepot", MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }
            for (int i = 0; i < 30 && !ServiceUp(); i++) Thread.Sleep(100);
        }

        string pf = Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles);
        string pf86 = Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86);
        string lad = Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);
        string[] browsers = {
            Path.Combine(pf86, @"Microsoft\Edge\Application\msedge.exe"),
            Path.Combine(pf, @"Microsoft\Edge\Application\msedge.exe"),
            Path.Combine(pf, @"Google\Chrome\Application\chrome.exe"),
            Path.Combine(pf86, @"Google\Chrome\Application\chrome.exe"),
            Path.Combine(lad, @"Google\Chrome\Application\chrome.exe")
        };
        foreach (var b in browsers)
        {
            if (File.Exists(b))
            {
                Process.Start(new ProcessStartInfo(b, "--app=" + Url + " --window-size=1280,860") { UseShellExecute = false });
                return;
            }
        }
        Process.Start(new ProcessStartInfo(Url) { UseShellExecute = true });
    }
}
