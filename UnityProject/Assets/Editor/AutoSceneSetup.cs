using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;
using System.IO;

[InitializeOnLoad]
public static class AutoSceneSetup
{
    static AutoSceneSetup()
    {
        EditorApplication.delayCall += EnsureMainScene;
    }

    static void EnsureMainScene()
    {
        if (!File.Exists("Assets/Scenes/Main.unity")) Build();
    }

    [MenuItem("PC Master/Generate Main Scene")]
    public static void Build()
    {
        if (!Directory.Exists("Assets/Scenes")) Directory.CreateDirectory("Assets/Scenes");
        var scene=EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Single);
        var root=new GameObject("PC MASTER SIMULATOR");
        root.AddComponent<GameBootstrap>();
        EditorSceneManager.SaveScene(scene,"Assets/Scenes/Main.unity");
        EditorBuildSettings.scenes=new[]{new EditorBuildSettingsScene("Assets/Scenes/Main.unity",true)};
        PlayerSettings.companyName="TOMÁS ESTÚDIO";
        PlayerSettings.productName="PC MASTER SIMULATOR";
        PlayerSettings.applicationIdentifier="com.tomasestudio.pcmaster.simulator";
        PlayerSettings.defaultInterfaceOrientation=UIOrientation.LandscapeLeft;
        PlayerSettings.SetScriptingBackend(BuildTargetGroup.Android,ScriptingImplementation.IL2CPP);
        PlayerSettings.Android.minSdkVersion=AndroidSdkVersions.AndroidApiLevel26;
        AssetDatabase.SaveAssets();
        Debug.Log("PC MASTER: cena inicial gerada e Android configurado.");
    }
}
