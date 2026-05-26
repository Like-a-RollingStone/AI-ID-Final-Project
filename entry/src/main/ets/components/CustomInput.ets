import {
  SF_COLOR_BORDER,
  SF_COLOR_CARD,
  SF_FONT_FAMILY_BODY,
  SF_COLOR_MUTED_TEXT,
  SF_COLOR_PRIMARY_TEXT,
  SF_FONT_BODY,
  SF_INPUT_HEIGHT,
  SF_RADIUS_BASE
} from '../theme/DesignTokens';
import { AppIcon } from './AppIcon';

const CUSTOM_INPUT_PLACEHOLDER_COLOR: string = 'rgba(51, 49, 46, 0.5)';
const CUSTOM_INPUT_ERROR_COLOR: string = '#D95C5C';

@Component
export struct CustomInput {
  @Prop value: string = '';
  @Prop placeholder: string = '';
  @Prop isEnabled: boolean = true;
  @Prop hasError: boolean = false;
  @Prop leadingIcon: string = '';
  onChange: (value: string) => void = (_value: string) => {};

  private getBorderColor(): string {
    return this.hasError ? CUSTOM_INPUT_ERROR_COLOR : SF_COLOR_BORDER;
  }

  private getTextColor(): string {
    return this.isEnabled ? SF_COLOR_PRIMARY_TEXT : SF_COLOR_MUTED_TEXT;
  }

  private hasLeadingIcon(): boolean {
    return this.leadingIcon.trim().length > 0;
  }

  build() {
    Row({ space: 10 }) {
      if (this.hasLeadingIcon()) {
        AppIcon({
          name: this.leadingIcon,
          iconSize: 20,
          tone: 'secondary'
        })
      }

      TextInput({
        placeholder: this.placeholder,
        text: this.value
      })
        .layoutWeight(1)
        .height('100%')
        .fontSize(SF_FONT_BODY)
        .fontWeight(FontWeight.Regular)
        .fontFamily(SF_FONT_FAMILY_BODY)
        .fontColor(this.getTextColor())
        .placeholderColor(CUSTOM_INPUT_PLACEHOLDER_COLOR)
        .backgroundColor(SF_COLOR_CARD)
        .border({
          width: 0
        })
        .padding(0)
        .opacity(this.isEnabled ? 1 : 0.55)
        .onChange((value: string) => {
          if (this.isEnabled) {
            this.onChange(value);
          }
        })
    }
      .width('100%')
      .height(SF_INPUT_HEIGHT)
      .backgroundColor(SF_COLOR_CARD)
      .borderRadius(SF_RADIUS_BASE)
      .border({
        width: 1,
        color: this.getBorderColor()
      })
      .padding({
        left: 12,
        right: 12
      })
      .alignItems(VerticalAlign.Center)
      .opacity(this.isEnabled ? 1 : 0.55)
  }
}
