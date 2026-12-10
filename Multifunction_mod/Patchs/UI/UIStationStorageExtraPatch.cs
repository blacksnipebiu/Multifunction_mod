using HarmonyLib;
using static Multifunction_mod.Multifunction;

namespace Multifunction_mod.Patchs.UI
{
    /// <summary>
    /// 运输站额外储量：按 StationStoExtra 配置增加物流站的仓储格数。
    /// 注意：物流塔窗口（UIStationStorage）和总控面板（UIControlPanelStationStorage）
    /// 各自实现了一份 GetAdditionStorage，必须同时增强。总控面板会按它自己算出的上限
    /// 去设置 maxSlider.maxValue 并回写 SetStationStorage，只补丁物流塔窗口的话，
    /// 打开总控面板点选物流塔就会把上限清回原版值（星际物流塔满科技即 2 万）。
    /// </summary>
    public class UIStationStorageExtraPatch
    {
        public static bool Enable
        {
            get { return PatchToggle<UIStationStorageExtraPatch>.Enable; }
            set { PatchToggle<UIStationStorageExtraPatch>.Enable = value; }
        }

        [HarmonyPostfix]
        [HarmonyPatch(typeof(UIStationStorage), "GetAdditionStorage")]
        public static void UIStationStorage_GetAdditionStorage(UIStationStorage __instance, ref int __result)
        {
            __result += GetExtraStorage(__instance.station);
        }

        [HarmonyPostfix]
        [HarmonyPatch(typeof(UIControlPanelStationStorage), "GetAdditionStorage")]
        public static void UIControlPanelStationStorage_GetAdditionStorage(UIControlPanelStationStorage __instance, ref int __result)
        {
            __result += GetExtraStorage(__instance.station);
        }

        /// <summary>
        /// 与原版 GetAdditionStorage 保持同样的取整口径：星际物流塔每格 10000，行星物流塔每格 5000。
        /// 采集类站点不参与倍率，避免总控面板按较小上限回写时把采集器的储量压回原版值。
        /// </summary>
        private static int GetExtraStorage(StationComponent station)
        {
            if (station == null || station.isCollector)
                return 0;
            int basemax = station.isStellar ? 10000 : 5000;
            return StationStoExtra.Value * basemax;
        }
    }
}
