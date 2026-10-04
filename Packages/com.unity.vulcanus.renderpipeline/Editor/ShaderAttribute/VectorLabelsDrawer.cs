using UnityEngine;
using UnityEditor;

public class VectorLabelsDrawer : MaterialPropertyDrawer
{
    private string[] customLabels;

    public VectorLabelsDrawer(string x, string y, string z, string w)
    {
        customLabels = new string[] { x, y, z, w };
    }

    public override float GetPropertyHeight(MaterialProperty prop, string label, MaterialEditor editor)
    {
        var count = 0;
        for (var i = 0; i < customLabels.Length; ++i)
        {
            if (string.IsNullOrEmpty(customLabels[i]) == true)
                continue;
            count++;
        }
        return EditorGUIUtility.singleLineHeight * (count + 1) + EditorGUIUtility.standardVerticalSpacing * count;
    }

    public override void OnGUI(Rect position, MaterialProperty prop, string label, MaterialEditor editor)
    {
        if (prop.type != MaterialProperty.PropType.Vector) return;

        Vector4 vec = prop.vectorValue;
        float[] values = new float[] { vec.x, vec.y, vec.z, vec.w };

        float lineHeight = EditorGUIUtility.singleLineHeight;
        float spacing = EditorGUIUtility.standardVerticalSpacing;

        EditorGUI.BeginChangeCheck();

        // 메인 라벨
        Rect lineRect = new Rect(position.x, position.y, position.width, lineHeight);
        EditorGUI.LabelField(lineRect, $"{label} (Vector4)", EditorStyles.boldLabel);

        EditorGUI.indentLevel++;
        //var labelWidth = EditorGUIUtility.labelWidth;
        //EditorGUIUtility.labelWidth = 100;
        for (int i = 0; i < 4; i++)
        {
            if (string.IsNullOrEmpty(customLabels[i]) == true)
                continue;
            lineRect.y += lineHeight + spacing;
            values[i] = EditorGUI.FloatField(lineRect, customLabels[i], values[i]);
        }
        //EditorGUIUtility.labelWidth = labelWidth;
        EditorGUI.indentLevel--;

        if (EditorGUI.EndChangeCheck())
            prop.vectorValue = new Vector4(values[0], values[1], values[2], values[3]);
    }
}