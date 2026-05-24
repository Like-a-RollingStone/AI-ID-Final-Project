import {
  SF_FONT_FAMILY_BODY,
  SF_COLOR_HIGH_BG,
  SF_COLOR_HIGH_TEXT,
  SF_COLOR_LOW_BG,
  SF_COLOR_LOW_TEXT,
  SF_COLOR_MEDIUM_BG,
  SF_COLOR_MEDIUM_TEXT,
  SF_FONT_TAG
} from '../theme/DesignTokens';

const PRIORITY_BADGE_RADIUS: number = 8;
const PRIORITY_BADGE_HEIGHT: number = 26;

@Component
export struct PriorityTag {
  @Prop priority: string = 'Medium';
  @Prop displayStyle: string = 'detail';

  private getPriorityKey(): string {
    const value = this.priority.toLowerCase();
    if (value.indexOf('high') >= 0) {
      return 'High';
    }
    if (value.indexOf('medium') >= 0) {
      return 'Medium';
    }
    if (value.indexOf('low') >= 0) {
      return 'Low';
    }
    return 'Low';
  }

  private getBackgroundColor(): string {
    const key = this.getPriorityKey();
    if (key === 'High') {
      return SF_COLOR_HIGH_BG;
    }
    if (key === 'Medium') {
      return SF_COLOR_MEDIUM_BG;
    }
    return SF_COLOR_LOW_BG;
  }

  private getTextColor(): string {
    const key = this.getPriorityKey();
    if (key === 'High') {
      return SF_COLOR_HIGH_TEXT;
    }
    if (key === 'Medium') {
      return SF_COLOR_MEDIUM_TEXT;
    }
    return SF_COLOR_LOW_TEXT;
  }

  private getDisplayText(): string {
    if (this.displayStyle === 'card') {
      return this.getPriorityKey().toUpperCase();
    }
    return this.priority;
  }

  build() {
    Text(this.getDisplayText())
      .height(PRIORITY_BADGE_HEIGHT)
      .fontSize(SF_FONT_TAG)
      .fontWeight(FontWeight.Medium)
      .fontFamily(SF_FONT_FAMILY_BODY)
      .fontColor(this.getTextColor())
      .padding({
        left: 10,
        right: 10
      })
      .backgroundColor(this.getBackgroundColor())
      .borderRadius(PRIORITY_BADGE_RADIUS)
  }
}
