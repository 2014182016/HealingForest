using UnityEditor;
using DoumiLocalizationApi = Vulcanus.Doumi.Localization.DoumiLocalization;

namespace GameFramework.Editor.DoumiLocalization
{
    internal static class DoumiLocalizationRegistration
    {
        [InitializeOnLoadMethod]
        private static void Register()
        {
            // 다른 프로젝트 코드에서 설정한 Provider가 있으면 유지한다.
            if (DoumiLocalizationApi.Provider == null)
                DoumiLocalizationApi.Provider = new DoumiLocalizationProvider();
        }
    }
}
