using System;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Text;
using UnityEditor;
using UnityEditor.Callbacks;
using UnityEngine;
using Debug = UnityEngine.Debug;

namespace GameFramework.Editor.LuaEditorMenu
{
    public static class LuaEditorMenu
    {
        private const string CodeWorkspaceFileExtension = "code-workspace";
        private const string LuaFileExtension = ".lua";

        [MenuItem("VEditor/Open Lua Editor", priority = 999999)]
        public static void OpenLuaEditor()
        {
            CheckAndRunLuaEditor(null, 1);
        }

        [OnOpenAsset(0)]
        public static bool OpenLuaAsset(int instanceId, int line)
        {
            var assetPath = AssetDatabase.GetAssetPath(instanceId);
            if (string.IsNullOrEmpty(assetPath) ||
                !string.Equals(Path.GetExtension(assetPath), LuaFileExtension, StringComparison.OrdinalIgnoreCase))
            {
                return false;
            }

            var absoluteAssetPath = Path.GetFullPath(Path.Combine(GetProjectRoot(), assetPath));
            return CheckAndRunLuaEditor(absoluteAssetPath, line);
        }

        private static bool CheckAndRunLuaEditor(string assetPath, int line)
        {
            var workspaceFile = FindCodeWorkspaceFile();
            if (string.IsNullOrEmpty(workspaceFile))
            {
                return false;
            }

            if (LuaEditor.TryOpenWorkspace(workspaceFile, assetPath, Math.Max(line, 1)))
            {
                return true;
            }

            Debug.LogError(
                $"Failed to open Lua Editor with Visual Studio Code. Workspace: '{workspaceFile}', Asset: '{assetPath ?? "<none>"}'.");
            return false;
        }

        private static string FindCodeWorkspaceFile()
        {
            var projectRoot = GetProjectRoot();
            var workspaceFiles = Directory.GetFiles(projectRoot, $"*.{CodeWorkspaceFileExtension}",
                    SearchOption.TopDirectoryOnly)
                .OrderBy(path => path, StringComparer.OrdinalIgnoreCase)
                .ToArray();

            if (workspaceFiles.Length == 0)
            {
                Debug.LogError($"Failed to find a .{CodeWorkspaceFileExtension} file in project root: '{projectRoot}'.");
                return null;
            }

            var projectName = new DirectoryInfo(projectRoot).Name;
            var expectedWorkspaceName = projectName + "." + CodeWorkspaceFileExtension;
            var projectWorkspace = workspaceFiles.FirstOrDefault(path =>
                string.Equals(Path.GetFileName(path), expectedWorkspaceName, StringComparison.OrdinalIgnoreCase));
            if (!string.IsNullOrEmpty(projectWorkspace))
            {
                return projectWorkspace;
            }

            if (workspaceFiles.Length == 1)
            {
                return workspaceFiles[0];
            }

            Debug.LogError(
                $"Multiple .{CodeWorkspaceFileExtension} files were found in '{projectRoot}', but none matches project name '{expectedWorkspaceName}'. " +
                $"Candidates: {string.Join(", ", workspaceFiles.Select(Path.GetFileName))}");
            return null;
        }

        private static string GetProjectRoot()
        {
            return Path.GetFullPath(Path.Combine(Application.dataPath, ".."));
        }
    }
    
    /// <summary>
    /// Lua Editor 관련(VSCode)
    /// </summary>
    public static class LuaEditor
    {
        private static string _vsCodeCliPath;

        public static bool TryOpenWorkspace(string workspacePath, string assetPath, int line)
        {
            if (!IsEditorInstalled())
            {
                Debug.LogError("Visual Studio Code CLI was not found. Install Visual Studio Code or add its 'code' command to PATH.");
                return false;
            }

            try
            {
                var arguments = new StringBuilder(512);
                arguments.Append("--reuse-window ");
                arguments.Append(QuoteArgument(workspacePath));

                if (!string.IsNullOrEmpty(assetPath))
                {
                    arguments.Append(" --goto ");
                    arguments.Append(QuoteArgument(assetPath + ":" + Math.Max(line, 1)));
                }

                var (code, so, se) = RunCodeCli(arguments.ToString(), TimeSpan.Zero);
                LogProcess("[code open Lua workspace]", code, so, se);
                return code == 0;
            }
            catch (Exception ex)
            {
                Debug.LogWarning($"Failed to launch Visual Studio Code. {ex}");
                return false;
            }
        }

        /// <summary>
        /// VSCode가 설치되어 있는가?
        /// </summary>
        private static bool IsEditorInstalled()
        {
            if (string.IsNullOrEmpty(_vsCodeCliPath))
                _vsCodeCliPath = FindVSCode();
            return !string.IsNullOrEmpty(_vsCodeCliPath);
        }

        private static string FindVSCode()
        {
            // 우선 PATH에 있는지 체크
            if (IsCommandAvailable("code", "--version"))
            {
                return "code"; // PATH에 있음
            }

            // 대표적인 사용자 설치 경로 (CLI는 code.cmd)
            // 예) %LocalAppData%\Programs\Microsoft VS Code\bin\code.cmd
            var candidates = new[]
            {
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                    @"Programs\Microsoft VS Code\Code.exe"),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                    @"Programs\Microsoft VS Code\bin\code.cmd"),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles),
                    @"Microsoft VS Code\bin\code.cmd"),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86),
                    @"Microsoft VS Code\bin\code.cmd"),
            };

            foreach (var cliPath in candidates)
            {
                if (File.Exists(cliPath))
                {
                    return cliPath;
                }
            }

            return "";
        }

        private static string QuoteArgument(string value)
        {
            if (value == null)
                return "\"\"";

            return "\"" + value.Replace("\"", "\\\"") + "\"";
        }

        private static bool IsCommandAvailable(string fileName, string versionArg)
        {
            try
            {
                var (exit, _, _) = RunCommand(fileName, versionArg, TimeSpan.FromSeconds(5));
                return exit == 0;
            }
            catch
            {
                return false;
            }
        }

        private static (int exitCode, string stdout, string stderr) RunCodeCli(string args, TimeSpan timeout)
        {
            // code가 PATH에만 있고 문자열 "code"인 경우도 지원
            var extension = Path.GetExtension(_vsCodeCliPath);
            if (string.Equals(_vsCodeCliPath, "code", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(extension, ".cmd", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(extension, ".bat", StringComparison.OrdinalIgnoreCase))
            {
                var cliCommand = string.Equals(_vsCodeCliPath, "code", StringComparison.OrdinalIgnoreCase)
                    ? "code"
                    : QuoteArgument(_vsCodeCliPath);
                return RunCommand("cmd.exe", "/d /s /c \"" + cliCommand + " " + args + "\"", timeout);
            }

            return RunCommand(_vsCodeCliPath, args, timeout);
        }

        private static (int exitCode, string stdout, string stderr) RunCommand(string fileName, string args,
            TimeSpan timeout)
        {
            var startInfo = new ProcessStartInfo
            {
                FileName = fileName,
                Arguments = args,
                UseShellExecute = false,
                RedirectStandardOutput = true,
                RedirectStandardError = true,
                CreateNoWindow = true,
                StandardOutputEncoding = Encoding.UTF8,
                StandardErrorEncoding = Encoding.UTF8,
            };

            using var proc = new Process();
            proc.StartInfo = startInfo;
            var so = new StringBuilder();
            var se = new StringBuilder();

            proc.OutputDataReceived += (_, e) =>
            {
                if (e.Data != null) so.AppendLine(e.Data);
            };
            proc.ErrorDataReceived += (_, e) =>
            {
                if (e.Data != null) se.AppendLine(e.Data);
            };

            proc.Start();
            proc.BeginOutputReadLine();
            proc.BeginErrorReadLine();

            if (timeout <= TimeSpan.Zero)
            {
                return (0, "", "");
            }

            if (!proc.WaitForExit((int) timeout.TotalMilliseconds))
            {
                try
                {
                    proc.Kill();
                }
                catch
                {
                    /* ignore */
                }

                throw new TimeoutException($"Timed out to run {fileName} {args}");
            }
            return (proc.ExitCode, so.ToString(), se.ToString());
        }

        private static void LogProcess(string tag, int exitCode, string stdout, string stderr)
        {
            // TODO(bsookim): 개발환경에서만 노출되게 개선이 필요함
            if (!string.IsNullOrWhiteSpace(stdout))
                Debug.Log($"{tag} stdout:\n{stdout}");
            if (!string.IsNullOrWhiteSpace(stderr))
                Debug.LogWarning($"{tag} stderr:\n{stderr}");

            if (exitCode != 0)
                Debug.LogWarning($"{tag} exit-code: {exitCode}");
        }
    }
}
