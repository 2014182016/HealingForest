using GameFramework.Runtime.Framework;
using Vulcanus.Doumi.Localization;

namespace GameFramework.Editor.DoumiLocalization
{
    internal sealed class DoumiLocalizationProvider : IDoumiLocalizationProvider
    {
        public bool TryGet(string id, out string localizedText)
        {
            localizedText = LocalizationHelper.GetLocString(id);

            return !string.IsNullOrWhiteSpace(localizedText) &&
                localizedText != "ID Error" && localizedText != "Empty String";
        }
    }
}
