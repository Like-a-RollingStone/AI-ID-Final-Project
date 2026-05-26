import {
  SF_COLOR_BORDER,
  SF_COLOR_CARD,
  SF_FONT_FAMILY_BODY,
  SF_FONT_BODY,
  SF_INPUT_HEIGHT,
  SF_RADIUS_BASE
} from '../theme/DesignTokens';
import { AppIcon } from './AppIcon';

@Component
export struct CustomPickerField {
  @Prop text: string = '';
  @Prop textColor: string = '#33312E';
  @Prop isEnabled: boolean = true;
  @Prop leadingIcon: string = '';
  onTap: () => void = () => {};

  private hasLeadingIcon(): boolean {
    return this.leadingIcon.trim().length > 0;
  }

  build() {
    Row({ space: 10 }) {
      if (this.hasLeadingIcon()) {
        AppIcon({
          name: this.leadingIcon,
          iconSize: 20,
          tone: this.isEnabled ? 'secondary' : 'secondary'
        })
      }

      Text(this.text)
        .layoutWeight(1)
        .fontSize(SF_FONT_BODY)
        .fontWeight(FontWeight.Regular)
        .fontFamily(SF_FONT_FAMILY_BODY)
        .fontColor(this.textColor)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
      .width('100%')
      .height(SF_INPUT_HEIGHT)
      .padding({
        left: 12,
        right: 12
      })
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Start)
      .backgroundColor(SF_COLOR_CARD)
      .borderRadius(SF_RADIUS_BASE)
      .border({
        width: 1,
        color: SF_COLOR_BORDER
      })
      .opacity(this.isEnabled ? 1 : 0.55)
      .onClick(() => {
        if (this.isEnabled) {
          this.onTap();
        }
      })
  }
}
