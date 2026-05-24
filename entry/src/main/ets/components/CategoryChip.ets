import {
  SF_FONT_FAMILY_BODY,
  SF_COLOR_MUTED_SURFACE,
  SF_COLOR_MUTED_TEXT,
  SF_COLOR_PRIMARY_ACTION,
  SF_COLOR_PRIMARY_FOREGROUND,
  SF_FONT_META,
  SF_RADIUS_PILL
} from '../theme/DesignTokens';

@Component
export struct CategoryChip {
  @Prop label: string = '';
  @Prop isSelected: boolean = false;
  onSelect: () => void = () => {};

  private getBackgroundColor(): string {
    return this.isSelected ? SF_COLOR_PRIMARY_ACTION : SF_COLOR_MUTED_SURFACE;
  }

  private getTextColor(): string {
    return this.isSelected ? SF_COLOR_PRIMARY_FOREGROUND : SF_COLOR_MUTED_TEXT;
  }

  build() {
    Text(this.label)
      .height(36)
      .fontSize(SF_FONT_META)
      .fontWeight(FontWeight.Medium)
      .fontFamily(SF_FONT_FAMILY_BODY)
      .fontColor(this.getTextColor())
      .textAlign(TextAlign.Center)
      .padding({
        left: 16,
        right: 16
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
