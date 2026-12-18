using System;
using System.IO;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEngine;

public static class BuildScript
{
    public static void BuildAndroid()
    {
        Debug.Log("PC MASTER SIMULATOR: preparando compilacao Android...");

        // Gera a cena e configura o aplicativo antes de iniciar o build.
        AutoSceneSetup.Build();

        EditorUserBuildSettings.SwitchActiveBuildTarget(
            BuildTargetGroup.Android,
            BuildTarget.Android
        );

        PlayerSettings.companyName = "TOMÁS ESTÚDIO";
        PlayerSettings.productName = "PC MASTER SIMULATOR";
        PlayerSettings.applicationIdentifier = "com.tomasestudio.pcmaster.simulator";
        PlayerSettings.bundleVersion = "1.0.0";
        PlayerSettings.Android.minSdkVersion = AndroidSdkVersions.AndroidApiLevel26;
        PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;
        PlayerSettings.SetScriptingBackend(
            BuildTargetGroup.Android,
            ScriptingImplementation.IL2CPP
        );

        EditorUserBuildSettings.buildAppBundle = false;

        string outputPath = Environment.GetEnvironmentVariable("UNITY_BUILD_PATH");
        if (string.IsNullOrEmpty(outputPath))
            outputPath = "build/Android/PC-MASTER-SIMULATOR.apk";

        string directory = Path.GetDirectoryName(outputPath);
        if (!string.IsNullOrEmpty(directory))
            Directory.CreateDirectory(directory);

        string[] scenes = { "Assets/Scenes/Main.unity" };
        foreach (string scene in scenes)
        {
            if (!File.Exists(scene))
                throw new FileNotFoundException("Cena obrigatoria nao encontrada: " + scene);
        }

        BuildPlayerOptions options = new BuildPlayerOptions
        {
            scenes = scenes,
            locationPathName = outputPath,
            target = BuildTarget.Android,
            options = BuildOptions.None
        };

        BuildReport report = BuildPipeline.BuildPlayer(options);
        Debug.Log("Resultado do build: " + report.summary.result);
        Debug.Log("Erros: " + report.summary.totalErrors);
        Debug.Log("Tamanho: " + report.summary.totalSize + " bytes");

        if (report.summary.result != BuildResult.Succeeded)
            throw new Exception("Build Android falhou. Resultado: " + report.summary.result);

        if (!File.Exists(outputPath))
            throw new FileNotFoundException("Unity informou sucesso, mas o APK nao foi encontrado.", outputPath);

        Debug.Log("APK criado com sucesso: " + Path.GetFullPath(outputPath));
    }
}
