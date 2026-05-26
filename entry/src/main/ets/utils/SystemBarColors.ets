import { common } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import {
  SF_COLOR_BACKGROUND,
  SF_COLOR_CARD,
  SF_COLOR_PRIMARY_TEXT
} from '../theme/DesignTokens';

const DOMAIN = 0x0000;

async function applySystemBarColors(
  context: common.UIAbilityContext,
  statusBarColor: string,
  navigationBarColor: string
): Promise<void> {
  try {
    const windowClass = await window.getLastWindow(context);
    windowClass.setWindowBackgroundColor(SF_COLOR_BACKGROUND);
    windowClass.setWindowSystemBarProperties({
      statusBarColor: statusBarColor,
      navigationBarColor: navigationBarColor,
      statusBarContentColor: SF_COLOR_PRIMARY_TEXT,
      navigationBarContentColor: SF_COLOR_PRIMARY_TEXT
    });
  } catch (err) {
    hilog.warn(DOMAIN, 'testTag', 'Failed to apply system bar colors. Cause: %{public}s', JSON.stringify(err));
  }
}

export function applyWarmSystemBars(context: common.UIAbilityContext): void {
  void applySystemBarColors(context, SF_COLOR_BACKGROUND, SF_COLOR_BACKGROUND);
}

export function applySecondaryPageSystemBars(context: common.UIAbilityContext): void {
  void applySystemBarColors(context, SF_COLOR_CARD, SF_COLOR_BACKGROUND);
}
