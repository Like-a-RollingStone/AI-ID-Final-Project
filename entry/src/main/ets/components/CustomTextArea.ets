import {
  SF_COLOR_BORDER,
  SF_COLOR_CARD,
  SF_FONT_FAMILY_BODY,
  SF_COLOR_MUTED_TEXT,
  SF_COLOR_PRIMARY_TEXT,
  SF_FONT_BODY,
  SF_RADIUS_BASE
} from '../theme/DesignTokens';

const CUSTOM_TEXTAREA_PLACEHOLDER_COLOR: string = 'rgba(51, 49, 46, 0.5)';
const CUSTOM_TEXTAREA_ERROR_COLOR: string = '#D95C5C';
const CUSTOM_TEXTAREA_HEIGHT: number = 122;

@Component
export struct CustomTextArea {
  @Prop value: string = '';
  @Prop placeholder: string = '';
  @Prop isEnabled: boolean = true;
  @Prop hasError: boolean = false;
  onChange: (value: string) => void = (_value: string) => {};

  private getBorderColor(): string {
    return this.hasError ? CUSTOM_TEXTAREA_ERROR_COLOR : SF_COLOR_BORDER;
  }

  private getTextColor(): string {
    return this.isEnabled ? SF_COLOR_PRIMARY_TEXT : SF_COLOR_MUTED_TEXT;
  }

  build() {
    TextArea({
      placeholder: this.placeholder,
      text: this.value
    })
      .width('100%')
      .height(CUSTOM_TEXTAREA_HEIGHT)
      .fontSize(SF_FONT_BODY)
      .fontWeight(FontWeight.Regular)
      .fontFamily(SF_FONT_FAMILY_BODY)
      .fontColor(this.getTextColor())
      .textAlign(TextAlign.Start)
      .placeholderColor(CUSTOM_TEXTAREA_PLACEHOLDER_COLOR)
      .backgroundColor(SF_COLOR_CARD)
      .borderRadius(SF_RADIUS_BASE)
      .border({
        width: 1,
        color: this.getBorderColor()
      })
      .padding({
        left: 12,
        right: 12,
        top: 8,
        bottom: 12
      })
      .align(Alignment.TopStart)
      .opacity(this.isEnabled ? 1 : 0.55)
      .onChange((value: string) => {
        if (this.isEnabled) {
          this.onChange(value);
        }
      })
  }
}
