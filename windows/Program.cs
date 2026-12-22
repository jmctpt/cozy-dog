using System.Drawing;
using System.IO;
using System.Windows.Forms;
using Microsoft.Web.WebView2.Core;
using Microsoft.Web.WebView2.WinForms;

namespace CaozinhoCozy;

static class Program
{
    [STAThread]
    static void Main()
    {
        ApplicationConfiguration.Initialize();
        Application.Run(new MainForm());
    }
}

sealed class MainForm : Form
{
    private readonly WebView2 _webView = new() { Dock = DockStyle.Fill };

    public MainForm()
    {
        Text = "Cãozinho Cozy";
        Width = 1040;
        Height = 780;
        MinimumSize = new Size(480, 600);
        StartPosition = FormStartPosition.CenterScreen;
        BackColor = Color.FromArgb(246, 239, 226);

        var iconPath = Path.Combine(AppContext.BaseDirectory, "app.ico");
        if (File.Exists(iconPath))
        {
            Icon = new Icon(iconPath);
        }

        Controls.Add(_webView);
        Load += async (_, _) => await InitWebViewAsync();
    }

    private async Task InitWebViewAsync()
    {
        var userDataDir = Path.Combine(
            Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
            "CaozinhoCozy",
            "WebView2"
        );
        var env = await CoreWebView2Environment.CreateAsync(null, userDataDir);
        await _webView.EnsureCoreWebView2Async(env);

        var wwwDir = Path.Combine(AppContext.BaseDirectory, "www");
        _webView.CoreWebView2.SetVirtualHostNameToFolderMapping(
            "caozinho.local",
            wwwDir,
            CoreWebView2HostResourceAccessKind.Allow
        );

        _webView.Source = new Uri("https://caozinho.local/index.html");
    }
}
