import {
  SF_BUTTON_HEIGHT,
  SF_COLOR_BORDER,
  SF_COLOR_CARD,
  SF_FONT_FAMILY_BODY,
  SF_COLOR_MUTED_SURFACE,
  SF_COLOR_MUTED_TEXT,
  SF_COLOR_PRIMARY_ACTION,
  SF_COLOR_PRIMARY_FOREGROUND,
  SF_FONT_BODY,
  SF_RADIUS_BASE
} from '../theme/DesignTokens';

@Component
export struct PrimaryButton {
  @Prop label: string = '';
  @Prop isEnabled: boolean = true;
  @Prop variant: string = 'primary';
  onAction: () => void = () => {};

  private getBackgroundColor(): string {
    if (!this.isEnabled) {
      return SF_COLOR_MUTED_SURFACE;
    }
    if (this.variant === 'secondary') {
      return SF_COLOR_CARD;
    }
    return SF_COLOR_PRIMARY_ACTION;
  }

  private getTextColor(): string {
    if (!this.isEnabled) {
      return SF_COLOR_MUTED_TEXT;
    }
    if (this.variant === 'secondary') {
      return SF_COLOR_PRIMARY_ACTION;
    }
    return SF_COLOR_PRIMARY_FOREGROUND;
  }

  private getBorderWidth(): number {
    if (this.variant === 'secondary') {
      return 2;
    }
    return 0;
  }

  build() {
    Button(this.label)
      .width('100%')
      .height(SF_BUTTON_HEIGHT)
      .enabled(this.isEnabled)
      .fontSize(SF_FONT_BODY)
      .fontWeight(FontWeight.Medium)
      .fontFamily(SF_FONT_FAMILY_BODY)
      .fontColor(this.getTextColor())
      .backgroundColor(this.getBackgroundColor())
      .borderRadius(SF_RADIUS_BASE)
      .border({
        width: this.getBorderWidth(),
        color: this.variant === 'secondary' ? SF_COLOR_PRIMARY_ACTION : SF_COLOR_BORDER
      })
      .onClick(() => {
        if (this.isEnabled) {
          this.onAction();
        }
      })
  }
}
