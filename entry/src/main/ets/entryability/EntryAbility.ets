import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { font, window } from '@kit.ArkUI';

const DOMAIN = 0x0000;
const STUDY_FLOW_BACKGROUND: string = '#F5F4F0';
const STUDY_FLOW_SYSTEM_TEXT: string = '#33312E';

export default class EntryAbility extends UIAbility {
  private registerAppFonts(): void {
    font.registerFont({
      familyName: 'StudyFlowNewsreaderDisplay',
      familySrc: $rawfile('fonts/newsreader_72pt_medium.ttf')
    });
    font.registerFont({
      familyName: 'StudyFlowNewsreaderDisplayStrong',
      familySrc: $rawfile('fonts/newsreader_72pt_semibold.ttf')
    });
    font.registerFont({
      familyName: 'StudyFlowNewsreaderItalic',
      familySrc: $rawfile('fonts/newsreader_italic.ttf')
    });
    font.registerFont({
      familyName: 'StudyFlowInter',
      familySrc: $rawfile('fonts/inter.ttf')
    });
  }

  private applyWindowColors(windowStage: window.WindowStage): void {
    try {
      const windowClass = windowStage.getMainWindowSync();
      windowClass.setWindowBackgroundColor(STUDY_FLOW_BACKGROUND);
      windowClass.setWindowSystemBarProperties({
        statusBarColor: STUDY_FLOW_BACKGROUND,
        navigationBarColor: STUDY_FLOW_BACKGROUND,
        statusBarContentColor: STUDY_FLOW_SYSTEM_TEXT,
        navigationBarContentColor: STUDY_FLOW_SYSTEM_TEXT
      });
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to apply window colors. Cause: %{public}s', JSON.stringify(err));
    }
  }

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');
    this.applyWindowColors(windowStage);

    windowStage.loadContent('pages/DashboardPage', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      this.registerAppFonts();
      this.applyWindowColors(windowStage);
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }
}
