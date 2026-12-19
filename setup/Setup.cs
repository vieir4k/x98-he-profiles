using System;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Reflection;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Forms;

[assembly: AssemblyTitle("X98 HE Profiles Setup")]
[assembly: AssemblyProduct("X98 HE Profiles")]
[assembly: AssemblyDescription("Installer for the X98 HE Profiles modification")]

internal sealed class Setup : Form
{
    private const string Product = "X98 HE Profiles";
    private const string DriverName = "Attack Shark Driver v4";
    private const string PatchScript = "Instalar-Perfis.ps1";
    private static readonly string DefaultPath = Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
        "Programs", DriverName, "resources", "app");

    private readonly TextBox folder = new TextBox();
    private readonly Button browse = new Button { Text = "Procurar…", AutoSize = true };
    private readonly Button install = new Button { Text = "Instalar ou atualizar", AutoSize = true };
    private readonly Button restore = new Button { Text = "Restaurar driver original", AutoSize = true };
    private readonly Label status = new Label { AutoSize = true, MaximumSize = new Size(470, 0) };
    private bool busy;

    [STAThread]
    private static int Main(string[] args)
    {
        if (args.Length != 0)
        {
            if (args.Length != 2 || (args[0] != "--install" && args[0] != "--restore" && args[0] != "--recover")) return 2;
            try
            {
                ApplyPatch(args[1], args[0] == "--restore", args[0] == "--recover");
                return 0;
            }
            catch (Exception error)
            {
                Console.Error.WriteLine(error.Message);
                return 1;
            }
        }

        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);
        Application.Run(new Setup());
        return 0;
    }

    private Setup()
    {
        Text = Product + " · Instalador";
        ClientSize = new Size(540, 302);
        MinimumSize = new Size(540, 340);
        StartPosition = FormStartPosition.CenterScreen;
        MaximizeBox = false;
        AutoScaleMode = AutoScaleMode.Dpi;
        Font = new Font("Segoe UI", 10);

        var layout = new TableLayoutPanel
        {
            ColumnCount = 1, Dock = DockStyle.Fill, Padding = new Padding(20), AutoScroll = true
        };
        layout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        var title = new Label { Text = Product, AutoSize = true, Font = new Font(Font.FontFamily, 21, FontStyle.Bold) };
        var subtitle = new Label
        {
            Text = "Modificação para o X98 HE (ID 2964)\nRequer o Attack Shark Driver v4 oficial, versão 3.1.12.",
            AutoSize = true, Margin = new Padding(3, 4, 3, 18)
        };
        var folderLabel = new Label { Text = "Pasta do driver (resources\\app)", AutoSize = true };
        var destination = new TableLayoutPanel { ColumnCount = 2, Dock = DockStyle.Top, AutoSize = true };
        destination.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));
        destination.ColumnStyles.Add(new ColumnStyle(SizeType.AutoSize));
        folder.Text = DefaultPath;
        folder.Dock = DockStyle.Fill;
        folder.AccessibleName = folderLabel.Text;
        destination.Controls.Add(folder, 0, 0);
        destination.Controls.Add(browse, 1, 0);

        var actions = new FlowLayoutPanel { Dock = DockStyle.Top, AutoSize = true, Margin = new Padding(0, 14, 0, 5) };
        foreach (var button in new[] { install, restore })
        {
            button.Padding = new Padding(9, 4, 9, 4);
            actions.Controls.Add(button);
        }
        install.FlatStyle = FlatStyle.Flat;
        install.FlatAppearance.BorderColor = Color.FromArgb(174, 133, 18);
        install.BackColor = Color.FromArgb(255, 211, 54);
        install.ForeColor = Color.FromArgb(26, 23, 14);
        status.Text = "Feche o driver, inclusive na bandeja do Windows, antes de continuar.";
        foreach (Control control in new Control[] { title, subtitle, folderLabel, destination, actions, status })
            layout.Controls.Add(control);
        Controls.Add(layout);
        AcceptButton = install;
        browse.Click += (sender, args) => ChooseFolder();
        install.Click += async (sender, args) => await RunAsync(false);
        restore.Click += async (sender, args) =>
        {
            var confirm = MessageBox.Show(this, "Restaurar os arquivos originais do driver nesta pasta?",
                Product, MessageBoxButtons.YesNo, MessageBoxIcon.Question, MessageBoxDefaultButton.Button2);
            if (confirm == DialogResult.Yes) await RunAsync(true);
        };
        FormClosing += (sender, args) => { if (busy) args.Cancel = true; };
    }

    private void ChooseFolder()
    {
        using (var dialog = new FolderBrowserDialog { Description = "Selecione a pasta resources\\app do driver." })
        {
            if (Directory.Exists(folder.Text)) dialog.SelectedPath = folder.Text;
            if (dialog.ShowDialog(this) == DialogResult.OK) folder.Text = dialog.SelectedPath;
        }
    }

    private async Task RunAsync(bool removing)
    {
        var appRoot = folder.Text;
        busy = true;
        folder.Enabled = browse.Enabled = install.Enabled = restore.Enabled = false;
        status.Text = removing ? "Restaurando os arquivos originais…" : "Verificando a versão e instalando…";
        try
        {
            await Task.Run(() => ApplyPatch(appRoot, removing));
            status.Text = removing ? "Driver original restaurado. Abra o Attack Shark Driver novamente."
                : "Instalação concluída. Abra o Attack Shark Driver novamente.";
        }
        catch (Exception error)
        {
            status.Text = "A operação não foi concluída.";
            MessageBox.Show(this, error.Message, Product, MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
        finally
        {
            busy = false;
            folder.Enabled = browse.Enabled = install.Enabled = restore.Enabled = true;
        }
    }

    private static void ApplyPatch(string appRoot, bool removing, bool recovering = false)
    {
        var target = Path.GetFullPath(appRoot.Trim());
        if (!File.Exists(Path.Combine(target, "dist", "index.html")))
            throw new InvalidOperationException("Pasta do driver não encontrada. Instale o driver oficial ou selecione a pasta resources\\app.");
        if (File.Exists(Path.Combine(target, "..", "..", DriverName + ".exe")))
        {
            var drivers = Process.GetProcessesByName(DriverName);
            foreach (var driver in drivers) driver.Dispose();
            if (drivers.Length != 0)
                throw new InvalidOperationException("Feche o Attack Shark Driver, inclusive na bandeja do Windows, e tente novamente.");
        }

        using (var gate = new Mutex(false, "Local\\X98HEProfilesSetup"))
        {
            try
            {
                if (!gate.WaitOne(0)) throw new InvalidOperationException("Já existe uma instalação do X98 HE Profiles em andamento.");
            }
            catch (AbandonedMutexException) { }
            try { RunPatch(target, removing, recovering); }
            finally { gate.ReleaseMutex(); }
        }
    }

    private static void RunPatch(string target, bool removing, bool recovering)
    {
        var directory = Directory.CreateDirectory(Path.Combine(Path.GetTempPath(), "x98-setup-" + Guid.NewGuid().ToString("N")));
        try
        {
            foreach (var file in new[] { PatchScript, "Driver-Transaction.ps1", "Release.psd1", "perfis.mjs", "interface.css", "X98-Visuals.zip", "Attack-Shark.svg", "Indicadores-Windows.cs", "Patch-SHA256.psd1" })
            {
                var path = Path.Combine(directory.FullName, file);
                using (var resource = Assembly.GetExecutingAssembly().GetManifestResourceStream(file))
                using (var output = File.Create(path)) resource.CopyTo(output);
            }

            var executable = Path.Combine(Environment.SystemDirectory, "WindowsPowerShell", "v1.0", "powershell.exe");
            var arguments = "-NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"" +
                Path.Combine(directory.FullName, PatchScript) + "\" -AppRoot \"" + target.TrimEnd('\\') + "\"" +
                (removing ? " -Remover" : recovering ? " -Recuperar" : "");
            var startInfo = new ProcessStartInfo(executable, arguments)
            {
                UseShellExecute = false, CreateNoWindow = true, RedirectStandardError = true,
                StandardErrorEncoding = System.Text.Encoding.UTF8
            };
            startInfo.EnvironmentVariables["PSModulePath"] = Path.Combine(Path.GetDirectoryName(executable), "Modules");
            using (var result = Process.Start(startInfo))
            {
                var details = result.StandardError.ReadToEnd();
                result.WaitForExit();
                if (result.ExitCode != 0)
                    throw new InvalidOperationException("Confira se o driver oficial é a versão 3.1.12." +
                        (string.IsNullOrWhiteSpace(details) ? "" : "\n\n" + details.Trim()));
            }
        }
        finally
        {
            foreach (var file in directory.GetFiles()) file.Delete();
            directory.Delete();
        }
    }
}
