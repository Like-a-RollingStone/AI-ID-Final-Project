import {
  SF_FONT_FAMILY_BODY,
  SF_COLOR_HIGH_BG,
  SF_COLOR_HIGH_TEXT,
  SF_COLOR_LOW_BG,
  SF_COLOR_LOW_TEXT,
  SF_COLOR_MEDIUM_BG,
  SF_COLOR_MEDIUM_TEXT,
  SF_FONT_TAG_SYSTEM
} from '../theme/DesignTokens';

const PRIORITY_BADGE_RADIUS: number = 8;
const PRIORITY_BADGE_HEIGHT: number = 26;
const TASK_CARD_PRIORITY_BADGE_RADIUS: number = 4;
const TASK_CARD_PRIORITY_BADGE_HEIGHT: number = 21;

@Component
export struct PriorityTag {
  @Prop priority: string = 'Medium';
  @Prop context: string = 'default';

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
    if (this.context === 'taskCard') {
      if (key === 'High') {
        return '#F8E7E3';
      }
      if (key === 'Medium') {
        return '#F3EBE1';
      }
      return '#EBF0EC';
    }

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
    if (this.context === 'taskCard') {
      if (key === 'High') {
        return '#A84A36';
      }
      if (key === 'Medium') {
        return '#9C6C38';
      }
      return '#4C6B50';
    }

    if (key === 'High') {
      return SF_COLOR_HIGH_TEXT;
    }
    if (key === 'Medium') {
      return SF_COLOR_MEDIUM_TEXT;
    }
    return SF_COLOR_LOW_TEXT;
  }

  private getDisplayText(): string {
    return this.getPriorityKey().toUpperCase();
  }

  private getFontSize(): number {
    return this.context === 'taskCard' ? SF_FONT_TAG_SYSTEM : SF_FONT_TAG_SYSTEM;
  }

  private getHeight(): number {
    return this.context === 'taskCard' ? TASK_CARD_PRIORITY_BADGE_HEIGHT : PRIORITY_BADGE_HEIGHT;
  }

  private getRadius(): number {
    return this.context === 'taskCard' ? TASK_CARD_PRIORITY_BADGE_RADIUS : PRIORITY_BADGE_RADIUS;
  }

  private getHorizontalPadding(): number {
    return this.context === 'taskCard' ? 8 : 10;
  }

  build() {
    Text(this.getDisplayText())
      .height(this.getHeight())
      .fontSize(this.getFontSize())
      .fontWeight(FontWeight.Medium)
      .fontFamily(SF_FONT_FAMILY_BODY)
      .fontColor(this.getTextColor())
      .padding({
        left: this.getHorizontalPadding(),
        right: this.getHorizontalPadding()
      })
      .backgroundColor(this.getBackgroundColor())
      .borderRadius(this.getRadius())
  }
}
