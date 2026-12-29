import { UIAbility } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

export default class EntryAbility extends UIAbility {
  onWindowStageCreate(stage: window.WindowStage): void {
    const main = stage.getMainWindowSync()
    main.setPreferredOrientation(window.Orientation.LANDSCAPE).catch((): void => {})
    main.setWindowSystemBarEnable([]).catch((): void => {})
    stage.loadContent('pages/Index', (error) => {
      if (error.code) {
        hilog.error(0x0000, 'Windowlight', 'Load page failed, code %{public}d', error.code);
      }
    });
  }

  onForeground(): void {
    AppStorage.setOrCreate('bridgeActive', true);
  }

  onBackground(): void {
    AppStorage.setOrCreate('bridgeActive', false);
  }
}
