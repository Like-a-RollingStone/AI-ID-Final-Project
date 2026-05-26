import {
  SF_FONT_FAMILY_BODY,
  SF_COLOR_MUTED_SURFACE,
  SF_COLOR_MUTED_TEXT,
  SF_COLOR_PRIMARY_ACTION,
  SF_COLOR_PRIMARY_FOREGROUND,
  SF_COLOR_PRIMARY_TEXT,
  SF_RADIUS_PILL
} from '../theme/DesignTokens';

@Component
export struct CategoryChip {
  @Prop label: string = '';
  @Prop isSelected: boolean = false;
  @Prop compact: boolean = false;
  @Prop tone: string = 'default';
  onSelect: () => void = () => {};

  private getBackgroundColor(): string {
    if (this.tone === 'filter') {
      return this.isSelected ? SF_COLOR_PRIMARY_TEXT : SF_COLOR_MUTED_SURFACE;
    }
    return this.isSelected ? SF_COLOR_PRIMARY_ACTION : SF_COLOR_MUTED_SURFACE;
  }

  private getTextColor(): string {
    if (this.tone === 'filter') {
      return this.isSelected ? SF_COLOR_PRIMARY_FOREGROUND : SF_COLOR_MUTED_TEXT;
    }
    return this.isSelected ? SF_COLOR_PRIMARY_FOREGROUND : SF_COLOR_MUTED_TEXT;
  }

  build() {
    Text(this.label)
      .height(this.compact ? 34 : 36)
      .fontSize(this.compact ? 13 : 14)
      .fontWeight(FontWeight.Medium)
      .fontFamily(SF_FONT_FAMILY_BODY)
      .fontColor(this.getTextColor())
      .textAlign(TextAlign.Center)
      .padding({
        left: this.compact ? 14 : 16,
        right: this.compact ? 14 : 16
      })
      .backgroundColor(this.getBackgroundColor())
      .borderRadius(SF_RADIUS_PILL)
      .animation({
        duration: 180,
        curve: Curve.EaseInOut
      })
      .onClick(() => {
        this.onSelect();
      })
  }
}
