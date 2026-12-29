import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'
import { Backing } from '../game/Save'
export class Local implements Backing {
  private db: preferences.Preferences
  constructor(context: common.UIAbilityContext) {
    this.db = preferences.getPreferencesSync(context, { name: 'lantern_v2' })
  }
  read(key: string): string {
    const data = this.db.getSync(key,'')
    return typeof data === 'string' ? data : '#'
  }
  write(key: string, value: string): void {
    this.db.putSync(key, value)
  }
  async sync(): Promise<void> {
    await this.db.flush()
  }
}
